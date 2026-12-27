# A small modelling kit shared by the room scripts. Run any room with `python3 <room>.py` where bpy is installed.
# Everything is written in game axes: X right, Y up, Z toward the player.
import math, random
from math import tau, pi, sin, cos, sqrt
from pathlib import Path
import bpy
import numpy as np

ART = Path(__file__).resolve().parents[1]/'Game'/'art'


def rgb(code):
    """'#e8b04a' (sRGB) to linear floats."""
    if not isinstance(code, str):
        return np.array(code, float)
    code = code.lstrip('#')
    v = [int(code[i:i+2], 16)/255 for i in (0, 2, 4)]
    return np.array([c/12.92 if c <= .04045 else ((c+.055)/1.055)**2.4 for c in v])


def mix(a, b, t):
    a, b = rgb(a), rgb(b)
    t = np.clip(np.asarray(t, float), 0, 1)
    return a+(b-a)*t[..., None] if t.ndim else a+(b-a)*t


def ease(a, b, x):
    t = np.clip((np.asarray(x, float)-a)/(b-a), 0, 1)
    return t*t*(3-2*t)


LEVEL = [1.]


class coarse:
    """`with coarse(.5):` makes round things out of half as many pieces, for whatever stands far away."""

    def __init__(self, k):
        self.k = k

    def __enter__(self):
        LEVEL.append(LEVEL[-1]*self.k)

    def __exit__(self, *_):
        LEVEL.pop()


def lod(n, least=6):
    return max(least, int(round(n*LEVEL[-1])))


class Shape:
    """A bundle of surfaces, each with one finish. Transforms return a new bundle."""

    def __init__(self, parts=()):
        self.parts = list(parts)

    def __add__(self, other):
        return Shape(self.parts+other.parts)

    def map(self, fn, flip=False):
        return Shape([(k, fn(v), [tuple(reversed(q)) for q in f] if flip else f, c, s) for k, v, f, c, s in self.parts])

    def move(self, x=0., y=0., z=0.):
        d = np.array([x, y, z], float)
        return self.map(lambda v: v+d)

    def size(self, x, y=None, z=None):
        y = x if y is None else y
        z = x if z is None else z
        d = np.array([x, y, z], float)
        return self.map(lambda v: v*d, x*y*z < 0)

    def turn(self, x=0., y=0., z=0.):
        """Rotate about X, then Y, then Z (radians)."""
        cx, sx, cy, sy, cz, sz = cos(x), sin(x), cos(y), sin(y), cos(z), sin(z)
        rx = np.array([[1, 0, 0], [0, cx, -sx], [0, sx, cx]])
        ry = np.array([[cy, 0, sy], [0, 1, 0], [-sy, 0, cy]])
        rz = np.array([[cz, -sz, 0], [sz, cz, 0], [0, 0, 1]])
        m = rz@ry@rx
        return self.map(lambda v: v@m.T)

    def tint(self, fn):
        """fn(vertices, colours) -> colours"""
        return Shape([(k, v, f, fn(v, c), s) for k, v, f, c, s in self.parts])

    def finish(self, name):
        return Shape([(name, v, f, c, s) for _, v, f, c, s in self.parts])

    def flip(self):
        """Turn a surface inside out, for walls seen from within."""
        return Shape([(k, v, [tuple(reversed(q)) for q in f], c, s) for k, v, f, c, s in self.parts])

    def aim(self, at, forward, up):
        """Point local +Z along `forward` with local +Y near `up`, and move to `at`."""
        z = np.array(forward, float); z /= np.linalg.norm(z)
        x = np.cross(np.array(up, float), z); x /= np.linalg.norm(x)
        m = np.stack([x, np.cross(z, x), z], 1)
        d = np.array(at, float)
        return self.map(lambda v: v@m.T+d)

    def bend(self, fn):
        """fn(vertices) -> vertices"""
        return self.map(fn)


def group(items):
    out = Shape()
    for item in items:
        out.parts += item.parts
    return out


def paint(v, colour):
    if callable(colour):
        return np.asarray(colour(v), float)
    return np.tile(rgb(colour), (len(v), 1))


def make(finish, v, f, colour, smooth=True):
    v = np.asarray(v, float).reshape(-1, 3)
    return Shape([(finish, v, f, paint(v, colour), smooth)])


def grid(finish, fn, nu, nv, colour, close_u=False, close_v=False, smooth=True):
    """Surface from fn(u, v) -> xyz with u, v in 0..1."""
    cu, cv = nu if close_u else nu+1, nv if close_v else nv+1
    v = [fn(i/nu, j/nv) for j in range(cv) for i in range(cu)]
    f = []
    for j in range(nv):
        for i in range(nu):
            a, b = i, (i+1) % cu
            c, d = j*cu, ((j+1) % cv)*cu
            f.append((c+a, c+b, d+b, d+a))
    return make(finish, v, f, colour, smooth)


def lathe(finish, profile, colour, n=32, flutes=0, depth=0., arc=tau, start=0., cap=True, flute_range=None):
    """Turn (radius, height) pairs around Y. Colour may be one value or one per profile point."""
    closed = arc >= tau-1e-6
    n = n if flutes else lod(n)
    m = n if closed else n+1
    v, c = [], []
    per_row = isinstance(colour, (list, tuple)) and not isinstance(colour, str) and len(colour) == len(profile) and not isinstance(colour[0], (int, float))
    for j, (r, y) in enumerate(profile):
        cut = depth if flute_range is None or flute_range[0] <= y <= flute_range[1] else 0.
        for i in range(m):
            a = start+arc*i/n
            k = r*(1-cut*(.5-.5*cos(a*flutes))) if flutes else r
            v.append((k*cos(a), y, -k*sin(a)))
        if per_row:
            c += [rgb(colour[j])]*m
    f = []
    for j in range(len(profile)-1):
        for i in range(n):
            a, b = i, (i+1) % m
            f.append((j*m+a, j*m+b, (j+1)*m+b, (j+1)*m+a))
    if cap and closed:
        if profile[0][0] > 1e-4:
            f.append(tuple(reversed(range(m))))
        if profile[-1][0] > 1e-4:
            f.append(tuple(range((len(profile)-1)*m, len(profile)*m)))
    v = np.array(v, float)
    s = make(finish, v, f, '#ffffff' if per_row else colour)
    if per_row:
        k, a, b, _, d = s.parts[0]
        s.parts[0] = (k, a, b, np.array(c), d)
    return s


def frames(path, closed):
    """Tangents and a twist-free pair of side vectors along a polyline."""
    p = np.asarray(path, float)
    if closed:
        t = np.roll(p, -1, 0)-np.roll(p, 1, 0)
    else:
        t = np.gradient(p, axis=0)
    t /= np.linalg.norm(t, axis=1)[:, None]+1e-12
    up = np.array([0, 1., 0]) if abs(t[0][1]) < .9 else np.array([1., 0, 0])
    a = np.cross(up, t[0]); a /= np.linalg.norm(a)
    side = []
    for i in range(len(p)):
        a = a-t[i]*np.dot(a, t[i]); a /= np.linalg.norm(a)+1e-12
        side.append(a.copy())
    side = np.array(side)
    return p, t, side, np.cross(t, side)


def smooth_path(points, n):
    """Catmull-Rom through the points."""
    p = np.asarray(points, float)
    p = np.vstack([2*p[0]-p[1], p, 2*p[-1]-p[-2]])
    out = []
    spans = len(p)-3
    for k in range(n+1):
        x = min(k/n*spans, spans-1e-9); i = int(x); t = x-i
        a, b, c, d = p[i:i+4]
        out.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return np.array(out)


def tube(finish, path, radius, colour, n=10, closed=False, cap=True):
    p, t, a, b = frames(path, closed)
    n = min(n, lod(n))
    r = np.broadcast_to(np.asarray(radius, float), (len(p),))
    v = []
    for i in range(len(p)):
        for k in range(n):
            w = tau*k/n
            v.append(p[i]+(a[i]*cos(w)+b[i]*sin(w))*r[i])
    f = []
    rows = len(p) if closed else len(p)-1
    for i in range(rows):
        j = (i+1) % len(p)
        for k in range(n):
            q = (k+1) % n
            f.append((i*n+k, i*n+q, j*n+q, j*n+k))
    if cap and not closed:
        f.append(tuple(reversed(range(n))))
        f.append(tuple(range((len(p)-1)*n, len(p)*n)))
    return make(finish, v, f, colour)


def rail(finish, path, profile, normal, colour, closed=False):
    """Sweep a moulding along a flat path. Profile is (outward in the plane, out of the plane)."""
    p = np.asarray(path, float); nrm = np.asarray(normal, float); nrm = nrm/np.linalg.norm(nrm)
    t = np.roll(p, -1, 0)-np.roll(p, 1, 0) if closed else np.gradient(p, axis=0)
    t /= np.linalg.norm(t, axis=1)[:, None]
    out = np.cross(t, nrm)
    m = len(profile)
    v = [p[i]+out[i]*a+nrm*b for i in range(len(p)) for a, b in profile]
    f = []
    for i in range(len(p) if closed else len(p)-1):
        j = (i+1) % len(p)
        for k in range(m-1):
            f.append((i*m+k, i*m+k+1, j*m+k+1, j*m+k))
    return make(finish, v, f, colour)


def box(finish, w, h, d, colour, bevel=.02):
    """A block with chamfered edges, centred on the origin."""
    x, y, z = w/2, h/2, d/2
    e = min(bevel, x*.49, y*.49, z*.49)
    v, idx = [], {}
    for sx in (-1, 1):
        for sy in (-1, 1):
            for sz in (-1, 1):
                for axis, q in enumerate([(x, y-e, z-e), (x-e, y, z-e), (x-e, y-e, z)]):
                    idx[(sx, sy, sz, axis)] = len(v)
                    v.append((sx*q[0], sy*q[1], sz*q[2]))
    f = []

    def quad(a, b, c, d2):
        # orient outward
        q = [np.array(v[i]) for i in (a, b, c, d2)]
        n = np.cross(q[1]-q[0], q[2]-q[0])
        f.append((a, b, c, d2) if np.dot(n, sum(q)) > 0 else (d2, c, b, a))
    for s in (-1, 1):
        quad(idx[(s, -1, -1, 0)], idx[(s, 1, -1, 0)], idx[(s, 1, 1, 0)], idx[(s, -1, 1, 0)])
        quad(idx[(-1, s, -1, 1)], idx[(1, s, -1, 1)], idx[(1, s, 1, 1)], idx[(-1, s, 1, 1)])
        quad(idx[(-1, -1, s, 2)], idx[(1, -1, s, 2)], idx[(1, 1, s, 2)], idx[(-1, 1, s, 2)])
        for r in (-1, 1):
            quad(idx[(s, r, -1, 0)], idx[(s, r, 1, 0)], idx[(s, r, 1, 1)], idx[(s, r, -1, 1)])
            quad(idx[(s, -1, r, 0)], idx[(s, 1, r, 0)], idx[(s, 1, r, 2)], idx[(s, -1, r, 2)])
            quad(idx[(-1, s, r, 1)], idx[(1, s, r, 1)], idx[(1, s, r, 2)], idx[(-1, s, r, 2)])
            for u in (-1, 1):
                a, b, c = (idx[(s, r, u, k)] for k in range(3))
                q = [np.array(v[i]) for i in (a, b, c)]
                f.append((a, b, c) if np.dot(np.cross(q[1]-q[0], q[2]-q[0]), sum(q)) > 0 else (c, b, a))
    return make(finish, v, f, colour)


def ball(finish, rx, ry, rz, colour, n=24, m=14, low=-1., high=1.):
    """Ellipsoid, or a slice of one between two latitudes (-1 bottom, 1 top)."""
    n, m = lod(n), min(m, lod(m, 5))
    rows = [low+(high-low)*j/m for j in range(m+1)]
    v = []
    for t in rows:
        a = t*pi/2
        for i in range(n):
            w = tau*i/n
            v.append((rx*cos(a)*cos(w), ry*sin(a), -rz*cos(a)*sin(w)))
    f = [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(m) for i in range(n)]
    return make(finish, v, f, colour)


def ring(finish, radius, thick, colour, n=48, m=8, flat=1.):
    """Torus lying flat (axis Y)."""
    n, m = lod(n, 10), min(m, lod(m, 5))
    return grid(finish, lambda u, w: ((radius+thick*cos(tau*w))*cos(tau*u), thick*flat*sin(tau*w), -(radius+thick*cos(tau*w))*sin(tau*u)), n, m, colour, True, True)


def crystal(finish, height, radius, base, tip, sides=6, seed=0, shoulder=.72):
    """A faceted point growing up from the origin."""
    r = random.Random(seed)
    ring0 = [(cos(tau*i/sides+r.uniform(-.12, .12))*radius*r.uniform(.82, 1.1), sin(tau*i/sides)*radius*r.uniform(.82, 1.1)) for i in range(sides)]
    v, f, c = [], [], []
    top = np.array([r.uniform(-.25, .25)*radius, height, r.uniform(-.25, .25)*radius])
    lo, hi = rgb(base), rgb(tip)
    for i in range(sides):
        a, b = ring0[i], ring0[(i+1) % sides]
        ha, hb = height*shoulder*r.uniform(.9, 1.1), 0
        hb = height*(shoulder+.09*sin((i+1)*2.4)); ha = height*(shoulder+.09*sin(i*2.4))
        k = len(v)
        quad = [(a[0]*.86, 0, a[1]*.86), (b[0]*.86, 0, b[1]*.86), (b[0], hb, b[1]), (a[0], ha, a[1])]
        shade = r.uniform(.78, 1.2)
        v += quad; f.append((k+3, k+2, k+1, k)); c += [lo*shade, lo*shade, hi*shade, hi*shade]
        k = len(v)
        shade = r.uniform(.85, 1.35)
        v += [(a[0], ha, a[1]), (b[0], hb, b[1]), tuple(top)]; f.append((k+2, k+1, k)); c += [hi*shade]*3
    s = make(finish, v, f, '#ffffff', False)
    k, a, b, _, d = s.parts[0]
    s.parts[0] = (k, a, b, np.array(c), d)
    return s


def plate(finish, outline, depth, colour, dome=0., inset=.0):
    """Extrude a flat outline (x, y) toward +Z, with an optional raised, inset face."""
    p = np.asarray(outline, float)
    n = len(p)
    area = .5*np.sum(p[:, 0]*np.roll(p[:, 1], -1)-np.roll(p[:, 0], -1)*p[:, 1])
    if area < 0:
        p = p[::-1]
    v = [(x, y, 0) for x, y in p]+[(x, y, depth) for x, y in p]
    f = [(i, (i+1) % n, n+(i+1) % n, n+i) for i in range(n)]
    if inset > 0:
        e0 = p-np.roll(p, 1, 0); e1 = np.roll(p, -1, 0)-p
        n0 = np.c_[-e0[:, 1], e0[:, 0]]; n1 = np.c_[-e1[:, 1], e1[:, 0]]
        n0 /= np.linalg.norm(n0, axis=1)[:, None]+1e-9; n1 /= np.linalg.norm(n1, axis=1)[:, None]+1e-9
        b = n0+n1; b /= np.linalg.norm(b, axis=1)[:, None]+1e-9
        k = np.clip(1/np.maximum(.35, np.sum(b*n0, axis=1)), 1, 2)
        q = p+b*(inset*k)[:, None]
        v += [(x, y, depth+dome) for x, y in q]
        f += [(n+i, n+(i+1) % n, 2*n+(i+1) % n, 2*n+i) for i in range(n)]
        f.append(tuple(range(2*n, 3*n)))
    else:
        f.append(tuple(range(n, 2*n)))
    f.append(tuple(reversed(range(n))))
    return make(finish, v, f, colour)


def spike(finish, length, width, height, colour, wave=0., n=10, tail=.0):
    """A carved sun ray pointing up +Y, ridged along the middle, lying on the XY plane and rising toward +Z."""
    v, f = [], []
    for j in range(n+1):
        t = j/n
        half = width*(1-t)**.85*(.55+.45*sin(pi*min(1, t*2.2+.22))) if tail else width*(1-t)
        x = wave*sin(t*tau*1.05)*(t**.6)
        y = length*t
        v += [(x-half, y, 0), (x, y, height*(1-t*.75)), (x+half, y, 0)]
    for j in range(n):
        a = j*3
        f += [(a, a+1, a+4, a+3), (a+1, a+2, a+5, a+4)]
    return make(finish, v, f, colour, True)


def leaf(finish, length, width, colour, curl=.5, fold=.22, n=8, tip=1.35):
    """A blade growing along +Z from the origin, arching up then over."""
    def at(u, v):
        x = (u*2-1)
        w = width*(sin(pi*v**.72)**.9)*(1-.15*v)
        if v >= 1:
            w = 0
        a = curl*v**tip
        z = length*(sin(a)/a if a > 1e-4 else 1)*v
        y = -length*((1-cos(a))/a if a > 1e-4 else 0)*v
        return (x*w, y+abs(x)*w*fold*2-.0, z)
    return grid(finish, at, 4, n, colour)


def rose(finish, r, inner, outer, seed=0, petals=17):
    """Overlapping cupped petals around a tight bud, opening upward."""
    rng = random.Random(seed)
    out = Shape()
    for i in range(petals):
        t = i/(petals-1)
        a = i*2.399963+rng.uniform(-.12, .12)
        lean = .16+1.02*t**1.25
        w, h = r*(.34+.44*t), r*(.62+.36*t)
        def at(u, v, w=w, h=h, lean=lean, t=t):
            x = u*2-1
            reach = .10*r+.36*r*t
            wide = w*(sin(pi*min(1., .16+v*.72))**.7)
            cup = lean*(.35+.85*v**1.6)
            y = h*v*cos(cup*.72)
            z = reach+h*v*sin(cup*.9)-.42*w*x*x*(1-.45*v)
            return (x*wide, y+.03*r*sin(x*5+i)*v, z)
        c = mix(inner, outer, t)
        out += grid(finish, at, 6, 5, lambda v, c=c, h=h: c*(.55+.60*ease(0, h, v[:, 1]))[:, None]).turn(y=a)
    return out


def vine(finish, path, r0, r1, colour, thorn, n=48, seed=0, spacing=.17, size=1.):
    """A bramble: a tapering stem with hooked thorns."""
    rng = random.Random(seed)
    p = smooth_path(path, n)
    rad = np.linspace(r0, r1, len(p))*np.array([1+.12*sin(i*1.3+seed) for i in range(len(p))])
    out = tube(finish, p, rad, colour, 8)
    _, t, a, b = frames(p, False)
    gone = 0.
    for i in range(1, len(p)-1):
        gone += np.linalg.norm(p[i]-p[i-1])
        if gone < spacing:
            continue
        gone = rng.uniform(-.04, .04)
        w = rng.uniform(0, tau)
        d = a[i]*cos(w)+b[i]*sin(w)
        h = rad[i]*rng.uniform(2.1, 3.4)*size
        q = [p[i]+d*rad[i]*.6, p[i]+d*(rad[i]+h*.5)+t[i]*h*.12, p[i]+d*(rad[i]+h)+t[i]*h*.42]
        out += tube(finish, q, [rad[i]*.62, rad[i]*.30, .001], thorn, 5)
    return out


class Room:
    """Collects shapes per node and finish, bakes soft occlusion and writes one GLB."""

    def __init__(self, name):
        self.name, self.nodes, self.data = name, {name: ((0, 0, 0), None)}, {}

    def node(self, name, at=(0, 0, 0), parent=None):
        self.nodes[name] = (tuple(at), parent or self.name)
        return name

    def put(self, shape, node=None):
        node = node or self.name
        for finish, v, f, c, s in shape.parts:
            self.data.setdefault((node, finish), []).append((v, f, c, s))
        return self

    def pivot(self, node):
        at, parent = self.nodes[node]
        base = np.zeros(3) if parent is None else self.pivot(parent)
        return base+np.array(at, float)

    def write(self, file, reach=1.3, samples=48, sharp=80., bake=True, no_bake=('Glow', 'Glass', 'Beam', 'Flame')):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        scene = bpy.context.scene
        empties = {}
        for name, (at, parent) in self.nodes.items():
            o = bpy.data.objects.new(name, None)
            scene.collection.objects.link(o)
            o.location = (at[0], -at[2], at[1])
            empties[name] = o
            if parent:
                o.parent = empties[parent]
        meshes, tris = [], 0
        for (node, finish), chunks in self.data.items():
            v = np.concatenate([a for a, *_ in chunks]); c = np.concatenate([a for _, _, a, _ in chunks])
            faces, flat, base = [], [], 0
            for a, f, _, s in chunks:
                faces += [tuple(i+base for i in q) for q in f]; flat += [s]*len(f); base += len(a)
            me = bpy.data.meshes.new(node+finish)
            me.from_pydata(np.c_[v[:, 0], -v[:, 2], v[:, 1]], [], faces)
            me.polygons.foreach_set('use_smooth', flat)
            tone = me.color_attributes.new('Tone', 'FLOAT_COLOR', 'POINT')
            tone.data.foreach_set('color', np.c_[c, np.ones(len(c))].ravel())
            mat = bpy.data.materials.get(finish) or bpy.data.materials.new(finish)
            me.materials.append(mat)
            me.validate()
            me.set_sharp_from_angle(angle=math.radians(sharp))
            o = bpy.data.objects.new(node+'_'+finish, me)
            scene.collection.objects.link(o); o.parent = empties[node]
            tris += sum(len(q)-2 for q in faces)
            meshes.append((o, me, finish))
        if bake:
            self.occlude(scene, [m for m in meshes if m[2] not in no_bake], reach, samples)
        for o, me, finish in meshes:
            n = len(me.vertices)
            c = np.empty(n*4); me.color_attributes['Tone'].data.foreach_get('color', c); c = c.reshape(-1, 4)
            ao = me.attributes.get('AO')
            if ao:
                a = np.empty(n*4); ao.data.foreach_get('color', a); c[:, 3] = np.clip(a.reshape(-1, 4)[:, 0], .02, 1)
                me.color_attributes.remove(me.color_attributes['AO'])
            # Stored as square roots so dark tones survive 8-bit colour; the shader squares them back.
            c[:, :3] = np.sqrt(np.clip(c[:, :3], 0, 1))
            me.color_attributes['Tone'].data.foreach_set('color', c.ravel())
            me.color_attributes.active_color = me.color_attributes['Tone']
        bpy.ops.object.select_all(action='SELECT')
        out = ART/file
        bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', use_selection=True, export_yup=True, export_animations=False,
                                  export_vertex_color='NAME', export_vertex_color_name='Tone', export_all_vertex_colors=False, export_texcoords=False)
        print('%s: %d parts, %dk triangles, %d KB' % (file, len(meshes), tris//1000, out.stat().st_size//1024))

    def occlude(self, scene, meshes, reach, samples):
        """Soft contact shading baked into the vertex colours' alpha."""
        scene.render.engine = 'CYCLES'
        scene.cycles.device = 'CPU'
        scene.cycles.samples = samples
        scene.cycles.use_denoising = False
        world = bpy.data.worlds.new('World'); scene.world = world
        world.light_settings.distance = reach
        bpy.ops.object.select_all(action='DESELECT')
        for o, me, _ in meshes:
            ao = me.color_attributes.new('AO', 'FLOAT_COLOR', 'POINT')
            me.color_attributes.active_color = ao
            me.color_attributes.render_color_index = me.color_attributes.find('AO')
            o.select_set(True)
        bpy.context.view_layer.objects.active = meshes[0][0]
        bpy.ops.object.bake(type='AO', target='VERTEX_COLORS')
