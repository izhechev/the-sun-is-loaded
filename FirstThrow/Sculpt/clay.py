# Sculpting for the monsters. Four steps, from big to small:
#   Clay     solid shapes that are added, cut and blended on a grid
#   Hide     its surface: a million small faces that take folds, craters, veins and paint
#   lighten  a copy with a few thousand faces, unwrapped
#   Figure   the parts of one monster; it bakes the fine surface into textures and writes the GLB
# Needs numba, scikit-image, scipy, fast-simplification, xatlas and opencv next to bpy.
# Everything is in game axes: X right, Y up, Z toward the player.
import math, time
from math import tau, pi, sin, cos, sqrt
import bpy
import cv2
import fast_simplification
import numpy as np
import xatlas
from PIL import Image
from pathlib import Path
from numba import njit, prange
from scipy import sparse
from scipy.spatial import cKDTree
from skimage.measure import marching_cubes
from kit import ART, rgb, mix, ease, smooth_path, frames

ADD, CUT, KEEP = 0, 1, 2

# How Godot should load a baked texture: lightly packed, or untouched if it holds the bend of a surface, and with smaller copies for the distance.
IMPORT = '''[remap]

importer="texture"
type="CompressedTexture2D"

[deps]

source_file="res://art/%s"

[params]

compress/mode=%d
compress/lossy_quality=0.92
compress/normal_map=%d
mipmaps/generate=true
mipmaps/limit=-1
process/fix_alpha_border=false
process/premult_alpha=false
detect_3d/compress_to=0
'''
fast = dict(parallel=True, fastmath=True, cache=True)


# ---------------------------------------------------------------- solid shapes

@njit(inline='always', fastmath=True)
def _join(a, b, k, op):
    """Blend two distances. k is the width of the soft seam."""
    if op == 0:
        h = max(k-abs(a-b), 0.)/k if k > 0 else 0.
        return min(a, b)-h*h*k*.25
    if op == 1:
        b = -b
    h = max(k-abs(a-b), 0.)/k if k > 0 else 0.
    return max(a, b)+h*h*k*.25


@njit(**fast)
def _egg(d, o, s, c, m, r, k, op):
    for i in prange(d.shape[0]):
        x = o[0]+i*s-c[0]
        for j in range(d.shape[1]):
            y = o[1]+j*s-c[1]
            for l in range(d.shape[2]):
                z = o[2]+l*s-c[2]
                u = m[0, 0]*x+m[0, 1]*y+m[0, 2]*z
                v = m[1, 0]*x+m[1, 1]*y+m[1, 2]*z
                w = m[2, 0]*x+m[2, 1]*y+m[2, 2]*z
                a = math.sqrt((u/r[0])**2+(v/r[1])**2+(w/r[2])**2)
                b = math.sqrt((u/r[0]**2)**2+(v/r[1]**2)**2+(w/r[2]**2)**2)
                h = a*(a-1.)/max(b, 1e-6) if a > .05 else -min(r[0], r[1], r[2])
                d[i, j, l] = _join(d[i, j, l], h, k, op)


@njit(**fast)
def _block(d, o, s, c, m, r, e, k, op):
    for i in prange(d.shape[0]):
        x = o[0]+i*s-c[0]
        for j in range(d.shape[1]):
            y = o[1]+j*s-c[1]
            for l in range(d.shape[2]):
                z = o[2]+l*s-c[2]
                u = abs(m[0, 0]*x+m[0, 1]*y+m[0, 2]*z)-r[0]+e
                v = abs(m[1, 0]*x+m[1, 1]*y+m[1, 2]*z)-r[1]+e
                w = abs(m[2, 0]*x+m[2, 1]*y+m[2, 2]*z)-r[2]+e
                h = math.sqrt(max(u, 0.)**2+max(v, 0.)**2+max(w, 0.)**2)+min(max(u, v, w), 0.)-e
                d[i, j, l] = _join(d[i, j, l], h, k, op)


@njit(**fast)
def _rope(d, o, s, p, r, k, op):
    n = len(p)-1
    for i in prange(d.shape[0]):
        x = o[0]+i*s
        for j in range(d.shape[1]):
            y = o[1]+j*s
            for l in range(d.shape[2]):
                z = o[2]+l*s
                h = 1e9
                for q in range(n):
                    ax, ay, az = p[q, 0], p[q, 1], p[q, 2]
                    bx, by, bz = p[q+1, 0]-ax, p[q+1, 1]-ay, p[q+1, 2]-az
                    t = ((x-ax)*bx+(y-ay)*by+(z-az)*bz)/(bx*bx+by*by+bz*bz+1e-12)
                    t = min(1., max(0., t))
                    g = math.sqrt((x-ax-bx*t)**2+(y-ay-by*t)**2+(z-az-bz*t)**2)-(r[q]+(r[q+1]-r[q])*t)
                    h = min(h, g)
                d[i, j, l] = _join(d[i, j, l], h, k, op)


@njit(**fast)
def _merge(d, h, k, op):
    for i in prange(d.shape[0]):
        for j in range(d.shape[1]):
            for l in range(d.shape[2]):
                d[i, j, l] = _join(d[i, j, l], h[i, j, l], k, op)


def turned(x=0., y=0., z=0.):
    """World to local for something turned about X, then Y, then Z."""
    cx, sx, cy, sy, cz, sz = cos(x), sin(x), cos(y), sin(y), cos(z), sin(z)
    m = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])@np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])@np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
    return m.T


def facing(forward, up=(0, 1, 0)):
    """World to local for something whose +Z looks along `forward`."""
    z = np.array(forward, float); z /= np.linalg.norm(z)
    x = np.cross(np.array(up, float), z); x /= np.linalg.norm(x)
    return np.stack([x, np.cross(z, x), z])


class Clay:
    def __init__(self, low, high, step):
        self.low, self.step = np.array(low, float), step
        self.size = tuple(int(math.ceil((b-a)/step))+1 for a, b in zip(low, high))
        self.far = 12*step
        self.d = np.full(self.size, self.far, np.float32)

    def part(self, low, high, pad):
        """The slice of the grid between two corners."""
        a = np.clip(np.floor((np.array(low, float)-pad-self.low)/self.step).astype(int), 0, np.array(self.size)-1)
        b = np.clip(np.ceil((np.array(high, float)+pad-self.low)/self.step).astype(int)+1, 1, self.size)
        return self.d[a[0]:b[0], a[1]:b[1], a[2]:b[2]], self.low+a*self.step

    def pad(self, k, op):
        return k+4*self.step if op != KEEP else 1e9

    def egg(self, at, radii, turn=None, k=0., op=ADD):
        at, r = np.array(at, float), np.broadcast_to(np.asarray(radii, float), (3,)).copy()
        m = np.eye(3) if turn is None else np.asarray(turn, float)
        ext = np.abs(m.T)@r
        d, o = self.part(at-ext, at+ext, self.pad(k, op))
        _egg(d, o, self.step, at, m, r, k, op)
        return self

    def block(self, at, half, turn=None, edge=0., k=0., op=ADD):
        at, r = np.array(at, float), np.array(half, float)
        m = np.eye(3) if turn is None else np.asarray(turn, float)
        ext = np.abs(m.T)@r
        d, o = self.part(at-ext, at+ext, self.pad(k, op))
        _block(d, o, self.step, at, m, r, edge, k, op)
        return self

    def rope(self, points, radii, k=0., op=ADD, n=0):
        p = np.array(points, float)
        r = np.broadcast_to(np.asarray(radii, float), (len(p),)).copy()
        if n:
            q = smooth_path(p, n)
            r = np.interp(np.linspace(0, 1, n+1), np.linspace(0, 1, len(r)), r); p = q
        d, o = self.part(p.min(0)-r.max(), p.max(0)+r.max(), self.pad(k, op))
        _rope(d, o, self.step, p, r, k, op)
        return self

    def field(self, fn, k=0., op=ADD, low=None, high=None):
        """Any distance fn(x, y, z), worked out on part of the grid."""
        d, o = self.part(self.low if low is None else low, self.low+np.array(self.size)*self.step if high is None else high, 0.)
        x, y, z = (np.float32(o[i]+np.arange(d.shape[i])*self.step) for i in range(3))
        h = np.broadcast_to(np.asarray(fn(x[:, None, None], y[None, :, None], z[None, None, :]), np.float32), d.shape)
        _merge(d, h, k, op)
        return self

    def swell(self, fn, low=None, high=None):
        """Grow the solid by fn(x, y, z)."""
        d, o = self.part(self.low if low is None else low, self.low+np.array(self.size)*self.step if high is None else high, 0.)
        x, y, z = (np.float32(o[i]+np.arange(d.shape[i])*self.step) for i in range(3))
        d -= np.asarray(fn(x[:, None, None], y[None, :, None], z[None, None, :]), np.float32)
        return self

    def copy(self):
        c = object.__new__(Clay); c.__dict__.update(self.__dict__); c.d = self.d.copy()
        return c

    def join(self, other, k=0., op=ADD):
        _merge(self.d, other.d, k, op)
        return self

    def hide(self, keep=1):
        """Skin the clay. Crumbs are dropped, the `keep` biggest pieces stay."""
        d = np.pad(self.d, 1, constant_values=self.far)
        v, f, _, _ = marching_cubes(d, 0., spacing=(self.step,)*3)
        h = Hide(v+self.low-self.step, f[:, ::-1])
        if h.volume() < 0:
            h.f = h.f[:, ::-1]
        return h.biggest(keep) if keep else h


# ---------------------------------------------------------------- noise, worked out at points

@njit(inline='always')
def _dice(i, j, k, s):
    n = (i*374761393+j*668265263+k*1274126177+s*974634777) & 0xffffffff
    n = ((n ^ (n >> 13))*1274126177) & 0xffffffff
    n = ((n ^ (n >> 15))*668265263) & 0xffffffff
    return n ^ (n >> 16)


@njit(inline='always', fastmath=True)
def _slope(h, x, y, z):
    h = h & 15
    u = x if h < 8 else y
    v = y if h < 4 else (x if h == 12 or h == 14 else z)
    return (u if h & 1 == 0 else -u)+(v if h & 2 == 0 else -v)


@njit(inline='always', fastmath=True)
def _noise(x, y, z, s):
    i, j, k = int(math.floor(x)), int(math.floor(y)), int(math.floor(z))
    x -= i; y -= j; z -= k
    u, v, w = x*x*x*(x*(x*6-15)+10), y*y*y*(y*(y*6-15)+10), z*z*z*(z*(z*6-15)+10)
    out = 0.
    for a in range(2):
        for b in range(2):
            for c in range(2):
                g = _slope(_dice(i+a, j+b, k+c, s), x-a, y-b, z-c)
                out += g*(u if a else 1-u)*(v if b else 1-v)*(w if c else 1-w)
    return out


@njit(**fast)
def _fbm(p, f, octaves, gain, s, ridged):
    out = np.empty(len(p), np.float32)
    for q in prange(len(p)):
        a, g, total, big = 1., f, 0., 0.
        for o in range(octaves):
            n = _noise(p[q, 0]*g+o*17.3, p[q, 1]*g+o*5.1, p[q, 2]*g+o*9.7, s+o)
            total += a*((1.-2.*abs(n)) if ridged else n)
            big += a; a *= gain; g *= 2.03
        out[q] = total/big
    return out


def noise(p, size, octaves=1, gain=.5, seed=0):
    """Soft lumps about `size` across, from -1 to 1."""
    return _fbm(np.asarray(p, np.float64), 1/size, octaves, gain, seed, False)


def ridges(p, size, octaves=3, gain=.5, seed=0):
    """Sharp crests, from -1 to 1."""
    return _fbm(np.asarray(p, np.float64), 1/size, octaves, gain, seed, True)


@njit(**fast)
def _cells(p, f, s, jitter):
    n = len(p)
    a, b, name = np.empty(n, np.float32), np.empty(n, np.float32), np.empty(n, np.float32)
    at = np.empty((n, 3), np.float32)
    for q in prange(n):
        x, y, z = p[q, 0]*f, p[q, 1]*f, p[q, 2]*f
        i, j, k = int(math.floor(x)), int(math.floor(y)), int(math.floor(z))
        near, next_, who = 1e9, 1e9, 0
        cx = cy = cz = 0.
        for di in range(-1, 2):
            for dj in range(-1, 2):
                for dk in range(-1, 2):
                    h = _dice(i+di, j+dj, k+dk, s)
                    u = i+di+.5+jitter*((h & 1023)/1023.-.5)
                    v = j+dj+.5+jitter*(((h >> 10) & 1023)/1023.-.5)
                    w = k+dk+.5+jitter*(((h >> 20) & 1023)/1023.-.5)
                    g = (x-u)**2+(y-v)**2+(z-w)**2
                    if g < near:
                        next_, near, who = near, g, _dice(i+di, j+dj, k+dk, s+91)
                        cx, cy, cz = u, v, w
                    elif g < next_:
                        next_ = g
        a[q], b[q], name[q] = math.sqrt(near)/f, math.sqrt(next_)/f, (who & 0xffff)/65535.
        at[q, 0], at[q, 1], at[q, 2] = cx/f, cy/f, cz/f
    return a, b, name, at


def cells(p, size, seed=0, jitter=1.):
    """Cracked mud: distance to the nearest centre, to the next one, a number per cell and the centre."""
    return _cells(np.asarray(p, np.float64), 1/size, seed, jitter)


@njit(**fast)
def _pits(p, f, s, share, least, most):
    out = np.zeros(len(p), np.float32)
    for q in prange(len(p)):
        x, y, z = p[q, 0]*f, p[q, 1]*f, p[q, 2]*f
        i, j, k = int(math.floor(x)), int(math.floor(y)), int(math.floor(z))
        h = 0.
        for di in range(-1, 2):
            for dj in range(-1, 2):
                for dk in range(-1, 2):
                    g = _dice(i+di, j+dj, k+dk, s)
                    if (g & 255)/255. > share:
                        continue
                    e = _dice(i+di, j+dj, k+dk, s+53)
                    u, v, w = i+di+.5+.7*((e & 1023)/1023.-.5), j+dj+.5+.7*(((e >> 10) & 1023)/1023.-.5), k+dk+.5+.7*(((e >> 20) & 1023)/1023.-.5)
                    r = least+(most-least)*((g >> 8) & 255)/255.
                    t = math.sqrt((x-u)**2+(y-v)**2+(z-w)**2)/r
                    if t < 2.:
                        h += r*(.42*math.exp(-((t-1.02)/.24)**2)-(.62*(1-(t/.96)**3) if t < .96 else 0.))
        out[q] = h/f
    return out


def pits(p, size, seed=0, share=.6, least=.18, most=.46):
    """Craters with raised rims: `share` of the cells have one."""
    return _pits(np.asarray(p, np.float64), 1/size, seed, share, least, most)


@njit(**fast)
def _lines(v, p, r, name):
    """For every vertex: how far it is from a set of thick lines, in line widths, and how far along."""
    best = np.full(len(v), 99., np.float32)
    along = np.zeros(len(v), np.float32)
    for q in prange(len(v)):
        for i in range(len(p)-1):
            if name[i] != name[i+1]:
                continue
            ax, ay, az = p[i, 0], p[i, 1], p[i, 2]
            bx, by, bz = p[i+1, 0]-ax, p[i+1, 1]-ay, p[i+1, 2]-az
            t = ((v[q, 0]-ax)*bx+(v[q, 1]-ay)*by+(v[q, 2]-az)*bz)/(bx*bx+by*by+bz*bz+1e-12)
            t = min(1., max(0., t))
            g = math.sqrt((v[q, 0]-ax-bx*t)**2+(v[q, 1]-ay-by*t)**2+(v[q, 2]-az-bz*t)**2)/(r[i]+(r[i+1]-r[i])*t+1e-9)
            if g < best[q]:
                best[q], along[q] = g, i+t
    return best, along


def lines(v, paths, radii):
    """Distance to a bundle of paths, measured in their own thickness."""
    p, r, name = [], [], []
    for i, (path, rad) in enumerate(zip(paths, radii)):
        path = np.asarray(path, float)
        p.append(path); r.append(np.broadcast_to(np.asarray(rad, float), (len(path),))); name += [i]*len(path)
    return _lines(np.asarray(v, np.float64), np.concatenate(p), np.concatenate(r).astype(float), np.array(name))


# ---------------------------------------------------------------- the surface

@njit(cache=True, fastmath=True)
def _normals(v, f):
    n = np.zeros((len(v), 3))
    for q in range(len(f)):
        a, b, c = f[q, 0], f[q, 1], f[q, 2]
        ux, uy, uz = v[b, 0]-v[a, 0], v[b, 1]-v[a, 1], v[b, 2]-v[a, 2]
        wx, wy, wz = v[c, 0]-v[a, 0], v[c, 1]-v[a, 1], v[c, 2]-v[a, 2]
        x, y, z = uy*wz-uz*wy, uz*wx-ux*wz, ux*wy-uy*wx
        for i in (a, b, c):
            n[i, 0] += x; n[i, 1] += y; n[i, 2] += z
    for i in range(len(n)):
        l = math.sqrt(n[i, 0]**2+n[i, 1]**2+n[i, 2]**2)+1e-20
        n[i, 0] /= l; n[i, 1] /= l; n[i, 2] /= l
    return n


class Hide:
    def __init__(self, v, f):
        self.v, self.f = np.asarray(v, np.float64), np.ascontiguousarray(np.asarray(f, np.int64))
        self.tone = None    # colour per vertex, linear
        self.extra = {}     # other values per vertex
        self._web = None

    def volume(self):
        a, b, c = (self.v[self.f[:, i]] for i in range(3))
        return np.einsum('ij,ij->i', a, np.cross(b, c)).sum()/6

    def web(self):
        """Averages every vertex with its neighbours."""
        if self._web is None:
            e = np.concatenate([self.f[:, [0, 1]], self.f[:, [1, 2]], self.f[:, [2, 0]]])
            e = np.concatenate([e, e[:, ::-1]])
            m = sparse.coo_matrix((np.ones(len(e), np.float32), (e[:, 0], e[:, 1])), (len(self.v),)*2).tocsr()
            m.data[:] = 1.
            m = sparse.diags(1./np.maximum(np.asarray(m.sum(1)).ravel(), 1.)).astype(np.float32)@m
            self._web = m
        return self._web

    def soften(self, x, n=1, strength=.5):
        """Spread values over the surface."""
        w, x = self.web(), np.asarray(x, np.float64)
        for _ in range(n):
            x = x+(w@x-x)*strength
        return x

    def smooth(self, n=1, strength=.5, where=None):
        """Relax the shape. A second, opposite pass keeps it from shrinking."""
        w = self.web()
        k = 1. if where is None else np.asarray(where)[:, None]
        for _ in range(n):
            self.v = self.v+(w@self.v-self.v)*strength*k
            self.v = self.v-(w@self.v-self.v)*strength*1.02*k
        return self

    def melt(self, n=1, strength=.5, where=None):
        w = self.web()
        k = 1. if where is None else np.asarray(where)[:, None]
        for _ in range(n):
            self.v = self.v+(w@self.v-self.v)*strength*k
        return self

    def normal(self):
        return _normals(self.v, self.f)

    def push(self, h):
        self.v = self.v+self.normal()*np.asarray(h, float)[:, None]
        return self

    def height(self, n=12):
        """How far each point stands above the softened surface: ridges are positive, folds negative."""
        s = self.v
        w = self.web()
        for _ in range(n):
            s = w@s
        return np.einsum('ij,ij->i', self.v-s, self.normal())

    def split(self):
        """Four faces for every face."""
        f, n = self.f, len(self.v)
        e = np.sort(np.concatenate([f[:, [0, 1]], f[:, [1, 2]], f[:, [2, 0]]]), 1)
        key = e[:, 0]*n+e[:, 1]
        u, back = np.unique(key, return_inverse=True)
        a, b = u//n, u % n
        ab, bc, ca = (back[i*len(f):(i+1)*len(f)]+n for i in range(3))
        half = lambda x: np.concatenate([x, .5*(x[a]+x[b])])
        self.v = half(self.v)
        if self.tone is not None:
            self.tone = half(self.tone)
        self.extra = {k: half(x) for k, x in self.extra.items()}
        self.f = np.ascontiguousarray(np.concatenate([np.stack(q, 1) for q in ((f[:, 0], ab, ca), (f[:, 1], bc, ab), (f[:, 2], ca, bc), (ab, bc, ca))]))
        self._web = None
        return self

    def pick(self, faces):
        """Keep some of the faces."""
        f = self.f[faces]
        used = np.zeros(len(self.v), bool); used[f.ravel()] = True
        new = np.cumsum(used)-1
        h = Hide(self.v[used], new[f])
        h.tone = None if self.tone is None else self.tone[used]
        h.extra = {k: x[used] for k, x in self.extra.items()}
        return h

    def biggest(self, keep=1):
        g = sparse.coo_matrix((np.ones(len(self.f)*2), (self.f[:, [0, 1]].ravel(), self.f[:, [1, 2]].ravel())), (len(self.v),)*2)
        n, name = sparse.csgraph.connected_components(g, directed=False)
        if n <= keep:
            return self
        top = np.argsort(-np.bincount(name[self.f[:, 0]], minlength=n))[:keep]
        return self.pick(np.isin(name[self.f[:, 0]], top))

    def __add__(self, other):
        h = Hide(np.concatenate([self.v, other.v]), np.concatenate([self.f, other.f+len(self.v)]))
        if self.tone is not None:
            h.tone = np.concatenate([self.tone, other.tone])
        h.extra = {k: np.concatenate([x, other.extra[k]]) for k, x in self.extra.items() if k in other.extra}
        return h

    def moved(self, fn):
        h = Hide(fn(self.v), self.f); h.tone = self.tone; h.extra = dict(self.extra); h._web = self._web
        return h

    def mirrored(self):
        h = Hide(self.v*np.array([-1., 1., 1.]), self.f[:, ::-1]); h.tone = self.tone; h.extra = dict(self.extra)
        return h


def swept(path, radii, sides=24, oval=1., twist=0., tip=True):
    """A solid stem along a path: teeth, claws, spines, strings. Closed at both ends."""
    p, t, a, b = frames(path, False)
    r = np.broadcast_to(np.asarray(radii, float), (len(p),))
    w = tau*np.arange(sides)/sides
    rows = [p[i]+(np.outer(np.cos(w+twist*i), a[i])+np.outer(np.sin(w+twist*i), b[i])*oval)*r[i] for i in range(len(p))]
    v = np.concatenate(rows+[p[:1], p[-1:]])
    m, n = len(p), sides
    k = np.arange(n); q = (k+1) % n
    f = [np.stack([i*n+k, i*n+q, (i+1)*n+q], 1) for i in range(m-1)]+[np.stack([i*n+k, (i+1)*n+q, (i+1)*n+k], 1) for i in range(m-1)]
    f += [np.stack([np.full(n, m*n), q, k], 1), np.stack([np.full(n, m*n+1), (m-1)*n+k, (m-1)*n+q], 1)]
    h = Hide(v, np.concatenate(f))
    if h.volume() < 0:
        h.f = np.ascontiguousarray(h.f[:, ::-1])
    h.extra['along'] = np.concatenate([np.repeat(np.linspace(0, 1, m), n), [0., 1.]])
    h.extra['round'] = np.concatenate([np.tile(np.arange(n)/n, m), [0., 0.]])
    return h


def lighten(h, faces, hold=7.):
    """The same shape with about `faces` triangles."""
    if len(h.f) <= faces:
        return Hide(h.v.copy(), h.f.copy())
    v, f = fast_simplification.simplify(h.v.astype(np.float32), h.f.astype(np.int32), target_count=int(faces), agg=hold)
    return Hide(v, f)


# ---------------------------------------------------------------- into Blender

def blend(v):
    return np.c_[v[:, 0], -v[:, 2], v[:, 1]]


def mesh_of(name, v, f, uv=None, corners=None, smooth=True):
    me = bpy.data.meshes.new(name)
    me.vertices.add(len(v)); me.vertices.foreach_set('co', blend(v).astype(np.float32).ravel())
    me.loops.add(len(f)*3); me.loops.foreach_set('vertex_index', np.asarray(f, np.int32).ravel())
    me.polygons.add(len(f)); me.polygons.foreach_set('loop_start', np.arange(0, len(f)*3, 3, dtype=np.int32))
    me.update(calc_edges=True)
    if uv is not None:
        me.uv_layers.new(name='UVMap').data.foreach_set('uv', np.asarray(uv, np.float32)[np.asarray(f).ravel()].ravel())
    if smooth:
        me.shade_smooth()
    return me


def add(name, me, parent=None):
    o = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(o)
    o.parent = parent
    return o


def colours(me, name, c):
    c = np.asarray(c, np.float32)
    c = np.c_[c, np.ones(len(c), np.float32)] if c.shape[1] == 3 else c
    a = me.color_attributes.new(name, 'FLOAT_COLOR', 'POINT')
    a.data.foreach_set('color', c.ravel())
    return a


def fresh(samples=16):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    s.render.engine = 'CYCLES'; s.cycles.device = 'CPU'; s.cycles.samples = samples; s.cycles.use_denoising = False
    s.world = bpy.data.worlds.new('World')
    return s


def shaded(hides, reach=.6, samples=24, soft=3):
    """How open each vertex is to the sky, for a group of hides that shade each other."""
    s = fresh(samples)
    s.world.light_settings.distance = reach
    parts = []
    for i, h in enumerate(hides):
        me = mesh_of('h%d' % i, h.v, h.f)
        me.color_attributes.active_color = colours(me, 'AO', np.ones((len(h.v), 3)))
        parts.append(add('h%d' % i, me))
    bpy.ops.object.select_all(action='DESELECT')
    for o in parts:
        o.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.bake(type='AO', target='VERTEX_COLORS')
    out = []
    for h, o in zip(hides, parts):
        a = np.empty(len(h.v)*4, np.float32); o.data.color_attributes['AO'].data.foreach_get('color', a)
        out.append(np.clip(h.soften(a.reshape(-1, 4)[:, 0], soft), 0, 1))
    return out


class Figure:
    """One monster: named parts with a fine and a light surface, one set of textures, one GLB."""

    def __init__(self, name, size=1024):
        self.name, self.size, self.nodes, self.parts, self.t0 = name, size, {name: ((0, 0, 0), None)}, [], time.time()
        self.folder = ART/'hides'            # where its pictures go

    def node(self, name, at=(0, 0, 0), parent=None):
        self.nodes[name] = (tuple(float(x) for x in at), parent or self.name)
        return name

    def put(self, node, high, low, finish='Hide', scale=1., vertex=None, reach=.03, copies=(), at=(0, 0, 0), first=(None, False)):
        """`vertex(v)` gives the light copy its vertex colours. `scale` buys it more or less of the texture.
        `at` is where the node sits, if the surface was made in place. `copies` are other nodes that show
        the same surface: (node, fn, flipped), and `first` is (fn, flipped) for this one."""
        assert high.tone is not None, node
        self.parts.append(dict(node=node, high=high, low=low, finish=finish, scale=scale, vertex=vertex, reach=reach, copies=copies, at=np.array(at, float), first=first))

    def say(self, *words):
        print('%5.0fs ' % (time.time()-self.t0), *words, flush=True)

    def unwrap(self, padding=5):
        a = xatlas.Atlas()
        for p in self.parts:
            l = p['low']
            a.add_mesh((l.v*p['scale']).astype(np.float32), l.f.astype(np.uint32), l.normal().astype(np.float32))
        c, k = xatlas.ChartOptions(), xatlas.PackOptions()
        c.max_cost = 9.; c.normal_seam_weight = 0.; c.normal_deviation_weight = .7; c.straightness_weight = 4.; c.roundness_weight = .02; c.max_iterations = 4
        k.padding = padding; k.resolution = self.size; k.bilinear = True; k.rotate_charts = True; k.bruteForce = False
        a.generate(c, k)
        for i, p in enumerate(self.parts):
            back, f, uv = a[i]
            p['uv'], p['f'], p['back'] = uv, f.astype(np.int64), back.astype(np.int64)
        self.say('unwrapped: %d charts, %d pages, %.0f%% used, %d x %d' % (a.chart_count, a.atlas_count, 100*float(np.max(a.utilization)), a.width, a.height))
        assert a.atlas_count == 1, 'does not fit on one page'

    def bake(self, extras=('open', 'shut', 'fire'), bent=True):
        """tone.rgb with fire in alpha, and relief: the bend of the surface in two channels, how open it is in the other two."""
        s = fresh(1)
        b = s.render.bake
        b.use_selected_to_active = True; b.margin = 10; b.margin_type = 'EXTEND'; b.use_clear = False
        images = {}
        for key in ('bend', 'tone', 'more'):
            im = bpy.data.images.new(key, self.size, self.size, alpha=False, float_buffer=True)
            im.colorspace_settings.name = 'Non-Color'
            im.pixels.foreach_set(np.tile(np.array([.5, .5, 1., 1.] if key == 'bend' else [0., 0., 0., 1.], np.float32), self.size*self.size))
            images[key] = im
        paper = bpy.data.materials.new('paper'); paper.use_nodes = True
        slot = paper.node_tree.nodes.new('ShaderNodeTexImage'); paper.node_tree.nodes.active = slot
        glow = bpy.data.materials.new('glow'); glow.use_nodes = True
        t = glow.node_tree; t.nodes.clear()
        source, lamp, end = t.nodes.new('ShaderNodeAttribute'), t.nodes.new('ShaderNodeEmission'), t.nodes.new('ShaderNodeOutputMaterial')
        t.links.new(source.outputs['Color'], lamp.inputs['Color']); t.links.new(lamp.outputs[0], end.inputs['Surface'])
        for p in self.parts:
            h = p['high']
            me = mesh_of('high', h.v, h.f)
            colours(me, 'tone', np.clip(h.tone, 0, 4)); colours(me, 'more', np.stack([np.asarray(h.extra.get(k, np.zeros(len(h.v))), float) for k in (tuple(extras)+('', ''))[:3]], 1))
            me.materials.append(glow)
            hi = add('high', me)
            lv = p['low'].v[p['back']]
            lm = mesh_of('low', lv, p['f'], p['uv'])
            lm.normals_split_custom_set_from_vertices(blend(p['low'].normal()[p['back']]).astype(np.float32))
            lm.materials.append(paper)
            lo = add('low', lm)
            bpy.ops.object.select_all(action='DESELECT')
            hi.select_set(True); lo.select_set(True); bpy.context.view_layer.objects.active = lo
            b.cage_extrusion = p['reach']; b.max_ray_distance = p['reach']*2.2
            for key in ('bend', 'tone', 'more') if bent else ('tone', 'more'):
                slot.image = images[key]
                if key != 'bend':
                    source.attribute_name = key
                s.cycles.samples = 4 if key == 'bend' else 2
                bpy.ops.object.bake(type='NORMAL' if key == 'bend' else 'EMIT')
            bpy.data.objects.remove(hi); bpy.data.objects.remove(lo); bpy.data.meshes.remove(me); bpy.data.meshes.remove(lm)
        out = {}
        for key, im in images.items():
            a = np.empty(self.size*self.size*4, np.float32); im.pixels.foreach_get(a)
            out[key] = a.reshape(self.size, self.size, 4)[::-1]
        self.say('baked')
        self.maps = out
        return out

    def save_maps(self, plain=False):
        """Colour goes into a WebP, or three plain numbers if `plain`. The relief has to stay exact, so that one is lossless and rounded a little to save space."""
        folder = self.folder; folder.mkdir(exist_ok=True)
        near = lambda x, step=1: np.clip(np.round(x*255/step)*step, 0, 255).astype(np.uint8)
        bent = lambda x: np.clip(128+np.round((x*255-127.5)/2)*2, 0, 255).astype(np.uint8)
        tone, more, bend = self.maps['tone'], self.maps['more'], self.maps['bend']
        c = np.clip(tone[..., :3], 0, 1)
        if not plain:
            c = np.where(c <= .0031308, c*12.92, 1.055*np.maximum(c, 1e-9)**(1/2.4)-.055)
        # WebP forgets the colour of a see-through pixel, so alpha never reaches zero: it holds 1 minus the fire.
        pictures = {'tone': (np.dstack([near(c), near(1-.99*more[..., 2])]), dict(quality=92, method=6)),
                    'relief': (np.dstack([bent(bend[..., 0]), bent(bend[..., 1]), near(more[..., 0], 4), np.maximum(near(more[..., 1], 4), 4)]), dict(lossless=True, quality=90, method=5))}
        for key, (a, how) in pictures.items():
            file = folder/('%s_%s.webp' % (self.name.lower(), key))
            Image.fromarray(a).save(file, 'WEBP', exact=True, **how)
            note = Path(str(file)+'.import')
            if not note.exists():
                note.write_text(IMPORT % (file.relative_to(ART).as_posix(), 0 if key == 'relief' else 1, 2 if key == 'relief' else 0))
            self.say('%s %d KB' % (file.name, file.stat().st_size//1024))

    def polish(self, n=6):
        """For smooth skins: the light copies take over the soft bend of the fine surface, so a mirrored window on them has no kinks."""
        for p in self.parts:
            h = p['high']
            m = h.soften(h.normal(), n)
            _, i = cKDTree(h.v).query(p['low'].v)
            p['bend'] = m[i]/np.linalg.norm(m[i], axis=1)[:, None]

    def save_skin(self, plain=False):
        """Two pictures for bubble.gdshader and gel.gdshader: the colour, and three numbers (light, glow and one mask)."""
        folder = self.folder; folder.mkdir(exist_ok=True)
        near = lambda x: np.clip(np.round(x*255), 0, 255).astype(np.uint8)
        c = np.clip(self.maps['tone'][..., :3], 0, 1)
        if not plain:
            c = np.where(c <= .0031308, c*12.92, 1.055*np.maximum(c, 1e-9)**(1/2.4)-.055)
        for key, a in (('tone', c), ('shade', self.maps['more'][..., :3])):
            file = folder/('%s_%s.webp' % (self.name.lower(), key))
            Image.fromarray(near(a)).save(file, 'WEBP', quality=93, method=6)
            note = Path(str(file)+'.import')
            if not note.exists():
                note.write_text(IMPORT % (file.relative_to(ART).as_posix(), 1, 0))
            self.say('%s %d KB' % (file.name, file.stat().st_size//1024))

    def pivot(self, node):
        at, parent = self.nodes[node]
        return np.array(at)+(0 if parent is None else self.pivot(parent))

    def write(self, file, more=()):
        """`more` are plain parts from kit.py that keep their own finish: (node, Shape)."""
        s = fresh(1)
        empties = {}
        for name, (at, parent) in self.nodes.items():
            o = bpy.data.objects.new(name, None); s.collection.objects.link(o)
            o.location = (at[0], -at[2], at[1]); empties[name] = o
            if parent:
                o.parent = empties[parent]
        total = 0
        for p in self.parts:
            v, n = p['low'].v[p['back']], p.get('bend', p['low'].normal())[p['back']]
            c = np.ones((len(v), 4), np.float32) if p['vertex'] is None else np.asarray(p['vertex'](v), np.float32)
            for node, fn, flip in ((p['node'],)+tuple(p['first']),)+tuple(p['copies']):
                q, m, f = v-p['at'], n, p['f']
                if fn is not None:
                    q = fn(v); m = fn(v+n*1e-3)-q; m /= np.maximum(np.linalg.norm(m, axis=1), 1e-9)[:, None]
                if flip:
                    f = f[:, ::-1]
                me = mesh_of(node+p['finish'], q, f, p['uv'])
                me.normals_split_custom_set_from_vertices(blend(m).astype(np.float32))
                colours(me, 'Tone', c)
                me.color_attributes.active_color = me.color_attributes['Tone']
                me.materials.append(bpy.data.materials.get(p['finish']) or bpy.data.materials.new(p['finish']))
                add(node+'_'+p['finish'], me, empties[node])
                total += len(f)
        for node, shape in more:
            for i, (finish, v, faces, c, soft) in enumerate(shape.parts):
                me = bpy.data.meshes.new(node+finish)
                me.from_pydata(blend(np.asarray(v, float)), [], faces)
                me.polygons.foreach_set('use_smooth', [soft]*len(faces))
                me.set_sharp_from_angle(angle=math.radians(38.))
                k = np.c_[np.sqrt(np.clip(c, 0, 1)), np.ones(len(c))]
                colours(me, 'Tone', k); me.color_attributes.active_color = me.color_attributes['Tone']
                me.materials.append(bpy.data.materials.get(finish) or bpy.data.materials.new(finish))
                add('%s_%s%s' % (node, finish, i or ''), me, empties[node])
                total += sum(len(q)-2 for q in faces)
        bpy.ops.object.select_all(action='SELECT')
        out = ART/file
        bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', use_selection=True, export_yup=True, export_animations=False,
                                  export_vertex_color='NAME', export_vertex_color_name='Tone', export_all_vertex_colors=False, export_texcoords=True, export_normals=True)
        self.say('%s: %d parts, %dk triangles, %d KB' % (file, len(self.parts), total//1000, out.stat().st_size//1024))


# ---------------------------------------------------------------- what can be seen at all

@njit(fastmath=True, cache=True)
def _draw(x, y, z, f, w, depth, name, first):
    for q in range(len(f)):
        a, b, c = f[q, 0], f[q, 1], f[q, 2]
        area = (x[b]-x[a])*(y[c]-y[a])-(x[c]-x[a])*(y[b]-y[a])
        if area <= 0:
            continue
        x0, x1 = int(max(0., min(x[a], x[b], x[c]))), int(min(w-1., max(x[a], x[b], x[c])+1.))
        y0, y1 = int(max(0., min(y[a], y[b], y[c]))), int(min(w-1., max(y[a], y[b], y[c])+1.))
        for j in range(y0, y1+1):
            for i in range(x0, x1+1):
                u = (x[b]-i)*(y[c]-j)-(x[c]-i)*(y[b]-j)
                v = (x[c]-i)*(y[a]-j)-(x[a]-i)*(y[c]-j)
                k = area-u-v
                if u < 0 or v < 0 or k < 0:
                    continue
                g = (u*z[a]+v*z[b]+k*z[c])/area
                if g > depth[j, i]:
                    depth[j, i] = g; name[j, i] = first+q


def seen(poses, size=1100, wide=1.15, tall=.62, rows=5, columns=9, spread=2):
    """`poses` is a list of poses, each a list of (vertices, faces). Which faces does a player in front ever see?"""
    n = [len(f) for _, f in poses[0]]
    hit = np.zeros(sum(n)+1, bool)
    first = np.concatenate([[0], np.cumsum(n)])
    for pose in poses:
        reach = max(np.abs(v).max() for v, _ in pose)*1.45
        for pitch in np.linspace(-tall, tall, rows):
            for yaw in np.linspace(-wide, wide, columns):
                cy, sy, cp, sp = cos(yaw), sin(yaw), cos(pitch), sin(pitch)
                depth = np.full((size, size), -1e9); name = np.full((size, size), len(hit)-1, np.int64)
                for i, (v, f) in enumerate(pose):
                    x = v[:, 0]*cy-v[:, 2]*sy; d = v[:, 0]*sy+v[:, 2]*cy
                    y = v[:, 1]*cp-d*sp; z = v[:, 1]*sp+d*cp
                    _draw((x/reach+1)*size/2, (y/reach+1)*size/2, z, f, size, depth, name, first[i])
                hit[np.unique(name)] = True
    out = []
    for i, (v, f) in enumerate(poses[0]):
        k = hit[first[i]:first[i+1]]
        for _ in range(spread):
            p = np.zeros(len(v), bool); p[f[k].ravel()] = True
            k = p[f].any(1)
        out.append(k)
    return out
