# Dough: clay that remembers what colour every piece of it had. A monster is a list of fat pieces, each with a colour,
# and the paint finds out by itself which piece each point of the finished surface came from.
# A colour is '#rrggbb', a list of (height, colour) that runs from below to above, or a function of the points.
from bubble import *

INK, IVORY, WINE, TONGUE, GUM = '#160b3a', '#fffaf0', '#4a0830', '#ff5a88', '#ee3a6a'


@njit(parallel=True, cache=True)
def _along(v, p, r):
    out = np.empty(len(v), np.float32)
    for i in prange(len(v)):
        best = 1e9
        for j in range(len(p)-1):
            ax, ay, az = p[j]; bx, by, bz = p[j+1]
            dx, dy, dz = bx-ax, by-ay, bz-az
            l = dx*dx+dy*dy+dz*dz+1e-12
            t = min(1., max(0., ((v[i, 0]-ax)*dx+(v[i, 1]-ay)*dy+(v[i, 2]-az)*dz)/l))
            qx, qy, qz = v[i, 0]-ax-t*dx, v[i, 1]-ay-t*dy, v[i, 2]-az-t*dz
            best = min(best, sqrt(qx*qx+qy*qy+qz*qz)-(r[j]+(r[j+1]-r[j])*t))
        out[i] = best
    return out


def tint(colour, v):
    if callable(colour):
        return colour(v)
    if isinstance(colour, str):
        return np.tile(rgb(colour), (len(v), 1))
    return run(v, colour)


class Dough:
    def __init__(self, low, high, step=.0125, seam=.012):
        self.clay, self.pieces, self.seam = Clay(low, high, step), [], seam

    def _keep(self, far, op, colour, glow, mask):
        self.pieces.append((far, op, colour, glow, mask))
        return self

    def egg(self, at, radii, colour, k=.04, turn=None, op=ADD, glow=0., mask=0.):
        at, r = np.array(at, float), np.broadcast_to(np.asarray(radii, float), (3,)).copy()
        m = np.eye(3) if turn is None else np.asarray(turn, float)
        self.clay.egg(at, r, m, k=k, op=op)

        def far(v):
            q = (v-at)@m.T
            a, b = np.linalg.norm(q/r, axis=1), np.linalg.norm(q/r**2, axis=1)
            return np.where(b < 1e-9, -r.min(), a*(a-1)/np.maximum(b, 1e-9))
        return self._keep(far, op, colour, glow, mask)

    def block(self, at, half, colour, edge=.04, k=.02, turn=None, op=ADD, glow=0., mask=0.):
        at, h = np.array(at, float), np.array(half, float)
        m = np.eye(3) if turn is None else np.asarray(turn, float)
        self.clay.block(at, h, m, edge=edge, k=k, op=op)

        def far(v):
            q = np.abs((v-at)@m.T)-h+edge
            return np.linalg.norm(np.maximum(q, 0), axis=1)+np.minimum(q.max(1), 0)-edge
        return self._keep(far, op, colour, glow, mask)

    def rope(self, points, radii, colour, k=.04, n=26, op=ADD, glow=0., mask=0.):
        p = np.array(points, float)
        r = np.broadcast_to(np.asarray(radii, float), (len(p),)).copy()
        if n:
            q = smooth_path(p, n); r = np.interp(np.linspace(0, 1, n+1), np.linspace(0, 1, len(r)), r); p = q
        self.clay.rope(p, r, k=k, op=op)
        return self._keep(lambda v: _along(v.astype(np.float64), p, r), op, colour, glow, mask)

    def tear(self, at, way, length, r, colour, tip=.36, bend=(0, 0, 0), k=.03, belly=.30, op=ADD, glow=0., mask=0.):
        at, way, bend = np.array(at, float), np.array(way, float), np.array(bend, float)
        way = way/np.linalg.norm(way)
        t = np.linspace(0, 1, 20)
        p = at+np.outer(t*length, way)+np.outer(t*t*length, bend)
        w = np.where(t < belly, 1-.10*(1-t/belly)**2, tip+(1-tip)*np.cos(np.clip((t-belly)/(1-belly), 0, 1)*pi/2)**.9)
        return self.rope(p, r*w, colour, k, 0, op, glow, mask)

    def field(self, fn, colour, k=.03, op=CUT, low=None, high=None, glow=0., mask=0.):
        """Cut away, or keep only, wherever fn(x, y, z) is below zero."""
        self.clay.field(fn, k=k, op=op, low=low, high=high)

        def far(v):
            d = np.broadcast_to(np.asarray(fn(v[:, 0], v[:, 1], v[:, 2]), float), (len(v),))
            if low is None:
                return d
            # Outside of its box it does nothing, so the paint must not see it there either.
            inside = np.all((v >= np.array(low)-k) & (v <= np.array(high)+k), axis=1)
            return np.where(inside, d, -1e3 if op == KEEP else 1e3)
        return self._keep(far, op, colour, glow, mask)

    def drum(self, at, low, high, half, colour, edge=.03, k=.02, oval=1., op=ADD, glow=0., mask=0.):
        """A round tin that stands upright: `low` and `high` are its radii at the bottom and at the top."""
        a, b, c = at

        def fn(x, y, z):
            y = y-b
            r = low+(high-low)*np.clip((y+half)/(2*half), 0, 1)
            p, q = np.hypot(x-a, (z-c)*oval)-r+edge, np.abs(y)-half+edge
            return np.hypot(np.maximum(p, 0), np.maximum(q, 0))+np.minimum(np.maximum(p, q), 0)-edge
        return self.field(fn, colour, k=k, op=op, glow=glow, mask=mask)

    def star(self, at, r, thick, colour, points=5, k=.015, turn=0., sharp=.45, glow=0., mask=0.):
        """A fat star that lies flat against the front."""
        a, b, c = at

        def fn(x, y, z):
            x, y, z = x-a, y-b, z-c
            w = np.arctan2(x, y)+turn
            rim = r*(1-sharp*(.5-.5*np.cos(w*points)))
            p, q = np.hypot(x, y)-rim+thick*.6, np.abs(z)-thick*.4
            return np.hypot(np.maximum(p, 0), np.maximum(q, 0))+np.minimum(np.maximum(p, q), 0)-thick*.6
        return self.field(fn, colour, k=k, op=ADD, low=(a-r*1.3, b-r*1.3, c-thick*2-.05), high=(a+r*1.3, b+r*1.3, c+thick*2+.05), glow=glow, mask=mask)

    # --- What every face has ---

    def eye(self, at, r, lid=None, deep=.045, k=.03):
        """A hollow for the eye, on a bulge if `lid` has a colour. evil_face.gd puts the eye in."""
        x, y, z = at
        r = np.broadcast_to(np.asarray(r, float), (3,))
        if lid is not None:
            self.egg((x, y-.02, z-r[2]*.55), r*np.array([1.36, 1.36, 1.25]), lid, k=.06)
        return self.egg((x, y, z+deep), r*1.10, INK, k=k, op=CUT)

    def brow(self, points, radii, colour=INK, k=.028):
        """The same fat brow over both eyes. The points are for the right one."""
        for s in (-1, 1):
            self.rope([(s*x, y, z) for x, y, z in points], radii, colour, k=k, n=20)
        return self

    def tooth(self, at, way, length, r, colour=IVORY, tip=.12, bend=(0, 0, 0), k=.008):
        return self.tear(at, way, length, r, colour, tip, bend, k, .22)

    # --- The paint ---

    def paint(self, v, n):
        c = np.tile(rgb('#ffffff'), (len(v), 1))
        self.shine, self.masks = np.zeros(len(v)), np.zeros(len(v))
        now = np.full(len(v), 1e3)
        for far, op, colour, glow, mask in self.pieces:
            d = far(v)
            if op == ADD:
                m = soft(self.seam, -self.seam, d-now); now = np.minimum(now, d)
            elif op == CUT:
                m = soft(-self.seam, self.seam, -d-now); now = np.maximum(now, -d)
            else:
                m = soft(-self.seam, self.seam, d-now); now = np.maximum(now, d)
            if colour is not None:
                c = c+(tint(colour, v)-c)*m[:, None]
            for x, value in ((self.shine, glow), (self.masks, mask)):
                x += ((value(v) if callable(value) else value)-x)*m
        return c

    def skin(self, faces, after=None, keep=1):
        """`after(colours, points, normals)` paints on top of it: stripes, cheeks, shadows."""
        def colour(v, n):
            c = self.paint(v, n)
            return c if after is None else after(c, v, n)
        return skin(self.clay, faces, colour, lambda v: self.shine, lambda v: self.masks, keep)


def cheeks(c, v, at, r, colour, much=.75):
    for s in (-1, 1):
        c = dab(c, colour, much*soft(1.05, .15, near(v, (s*at[0], at[1], at[2]), r)))
    return c


def stripes(c, along, count, colour, sharp=.5, phase=0.):
    """Every other band of `along` (0 to 1) in another colour."""
    return dab(c, colour, soft(-.12/sharp, .12/sharp, np.sin((along*count+phase)*tau)))


def build(name, file, parts, eyes=(), nodes=(), size=1024, polish=8, more=(), matte=()):
    """parts: (node, (hide, light), where, parent, texture scale, [copies]). The first name is the whole monster.
    eyes and nodes: (name, where, parent). Copies are (node, where, parent, flipped). What is in `matte` is cloth and does not shine."""
    fig = Figure(name, size)
    fig.folder = (ART/file).parent       # everything of one dimension lies together
    fig.say('sculpted')
    shade([([p[1][0]], .045+.24*float(np.ptp(p[1][0].v, 0).max())) for p in parts])
    for node, (h, l), at, parent, scale, *rest in parts:
        fig.node(node, at, parent)
        copies = []
        for other, spot, holder, flip in (rest[0] if rest else ()):
            fig.node(other, spot, holder)
            copies.append((other, mirror if flip else (lambda v: v), flip))
        fig.put(node, h, l, 'Matte' if node in matte else 'Skin', scale, reach=.013, copies=copies)
    for node, at, parent in tuple(eyes)+tuple(nodes):
        fig.node(node, at, parent)
    (ART/file).parent.mkdir(exist_ok=True)
    done(fig, file, more, polish=polish)


def two_eyes(at, parent):
    return [('EyeL', (-at[0], at[1], at[2]), parent), ('EyeR', at, parent)]


# --- Mouths ---

def muzzle(h, j, at, r, lip, hinge, up, low, chin, z0=None, inside=WINE, tongue=TONGUE, gap=.02, fat=.92, reach=.72):
    """Cuts a mouth into head `h` and makes the jaw `j` for it, seen from its hinge. `lip(x)` is the height of the line between them.
    `up` and `low` are teeth: (x, length, thickness). Whatever `at` and `r` say, the head must already be fat enough there."""
    at, r, o = np.array(at, float), np.array(r, float), np.array(hinge, float)
    z0 = at[2]-.35*r[2] if z0 is None else z0
    y0 = float(lip(0.))
    h.field(lambda x, y, z: lip(x)-y, None, k=.022, op=KEEP, low=(-r[0]*1.25, y0-r[1]*1.7, z0), high=(r[0]*1.25, y0+r[1]*1.1, at[2]+r[2]*1.3))
    h.egg((0, y0-.01, at[2]-.02), (r[0]*reach, r[1]*.50, r[2]*reach), inside, k=.025, op=CUT)

    def front(x, k=1.):
        return at[2]+k*r[2]*sqrt(max(0, 1-(x/r[0])**2))
    for x, l, t in up:
        h.tooth((x, lip(x)+.045, front(x, .93)-.045), (x*.35, -1, .04), l+.045, t, bend=(0, 0, -.04))
    j.egg(at-o, r*np.array([fat, .98, fat]), chin, k=0)
    j.field(lambda x, y, z: lip(x)-gap-y-o[1], None, k=.02, op=CUT)
    j.egg(np.array([0, y0-gap, at[2]-.02])-o, (r[0]*reach*.94, r[1]*.52, r[2]*reach*.94), inside, k=.02, op=CUT)
    if tongue:
        j.egg(np.array([0, y0-gap-r[1]*.36, at[2]+r[2]*.08])-o, (r[0]*.40, r[1]*.20, r[2]*.46), tongue, k=.02)
    for x, l, t in low:
        j.tooth(np.array([x, lip(x)-gap-.045, front(x, .93*fat)-.05])-o, (x*.25, 1, .04), l+.045, t, bend=(0, 0, -.02))
