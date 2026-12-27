# Toy blocks for the rooms: everything is fat, round and made of a few big shapes in clear colours.
# They are Shapes from kit.py, in game axes: X right, Y up, Z toward the player.
from kit import *
from clay import Clay, lighten


def two(low, high, a, b, axis=1):
    """A colour that runs from one into the other along an axis."""
    return lambda v: mix(low, high, ease(a, b, v[:, axis]))


def bun(finish, w, h, d, colour, soft=.55, n=7, belly=.05):
    """A cushion: a block with very round edges and slightly fat sides. Centred on the origin."""
    n = min(n, lod(n, 4))
    half = np.array([w, h, d])/2
    r = half.min()*soft
    t = np.sin(np.linspace(-1, 1, n)*pi/2)
    v, f = [], []
    for axis in range(3):
        for s in (-1, 1):
            base = len(v)
            for i in range(n):
                for j in range(n):
                    p = np.zeros(3); p[axis] = s; p[(axis+1) % 3] = t[i]*s; p[(axis+2) % 3] = t[j]
                    q = p*half
                    c = np.clip(q, -(half-r), half-r)
                    e = q-c; l = np.linalg.norm(e)
                    q = c+e/l*r if l > 1e-9 else q
                    q[axis] += s*belly*half.min()*(1-t[i]**2)*(1-t[j]**2)
                    v.append(q)
            f += [(base+i*n+j, base+(i+1)*n+j, base+(i+1)*n+j+1, base+i*n+j+1) for i in range(n-1) for j in range(n-1)]
    return make(finish, v, f, colour)


def pill(finish, r, h, colour, n=22, m=5):
    """Stands on the origin, round at both ends."""
    a = np.linspace(-pi/2, 0, m+1); b = np.linspace(0, pi/2, m+1)
    k = min(r, h/2)
    return lathe(finish, [(max(1e-4, r*cos(q)), k+k*sin(q)) for q in a]+[(max(1e-4, r*cos(q)), h-k+k*sin(q)) for q in b], colour, n, cap=False)


def turned_(finish, points, colour, n=28, k=34):
    """A soft body turned around Y: the outline runs smoothly through a few (radius, height) points."""
    p = smooth_path([(x, y, 0) for x, y in points], k)
    return lathe(finish, [(max(1e-4, q[0]), q[1]) for q in p], colour, n, cap=False)


def sausage(finish, path, r, colour, n=12, k=0):
    """A fat line with round ends. `k` rounds the path itself, `r` may be one number per point."""
    p = np.asarray(path, float)
    r = np.broadcast_to(np.asarray(r, float), (len(p),))
    if k:
        q = smooth_path(p, k); r = np.interp(np.linspace(0, 1, k+1), np.linspace(0, 1, len(r)), r); p = q
    a, b = p[0]-p[1], p[-1]-p[-2]; a /= np.linalg.norm(a); b /= np.linalg.norm(b)
    s = np.array([.999, .87, .62, .32])
    path = np.concatenate([p[0]+np.outer(s*r[0], a), p, p[-1]+np.outer(s[::-1]*r[-1], b)])
    rad = np.concatenate([np.sqrt(1-s*s)*r[0], r, np.sqrt(1-s[::-1]**2)*r[-1]])
    return tube(finish, path, rad, colour, n)


def bow_(radius, centre, z, n=28, a=0., b=pi):
    """Points of an arch, from right to left."""
    return [(centre[0]+radius*cos(q), centre[1]+radius*sin(q), z) for q in np.linspace(a, b, n)]


def blob(finish, spots, colour, k=.10, step=.05, faces=900):
    """Balls that melt into one soft body: (x, y, z, r) or (x, y, z, rx, ry, rz)."""
    s = [(np.array(q[:3], float), np.broadcast_to(np.array(q[3:], float), (3,))) for q in spots]
    lo = np.min([p-r for p, r in s], 0)-3*step; hi = np.max([p+r for p, r in s], 0)+3*step
    c = Clay(lo, hi, step)
    for p, r in s:
        c.egg(p, r, k=k)
    h = lighten(c.hide(0).smooth(2), lod(faces, 200))
    return make(finish, h.v, [tuple(q) for q in h.f.tolist()], colour)


def fat_leaf(finish, length, width, thick, colour, curl=.7, n=10, m=12, blunt=.55):
    """A leaf like a pillow. It grows up along +Y from the origin and leans over toward +Z."""
    v = []
    for j in range(n+1):
        t = j/n
        a = curl*t*t
        w = max(.02, sin(pi*(.06+.90*t**.80)))**blunt
        c = np.array([0, length*t*cos(a*.6), length*t*sin(a*.6)]); up = np.array([0, -sin(a), cos(a)])
        for i in range(m):
            q = tau*i/m
            v.append(c+np.array([width/2*w*cos(q), 0, 0])+up*thick/2*w**.6*sin(q))
    f = [(j*m+i, j*m+(i+1) % m, (j+1)*m+(i+1) % m, (j+1)*m+i) for j in range(n) for i in range(m)]
    f += [tuple(reversed(range(m))), tuple(range(n*m, (n+1)*m))]
    return make(finish, v, [tuple(reversed(q)) for q in f], colour)


def flower(r, petal, heart, n=5, tilt=.45, finish='Petal'):
    """Fat round petals around a button. Faces up."""
    o = ball(finish, r*.36, r*.30, r*.36, heart, 12, 8).move(0, r*.14, 0)
    for i in range(n):
        o += ball(finish, r*.40, r*.17, r*.46, lambda v: mix(rgb(petal)*.78, petal, ease(-.4*r, .1*r, v[:, 2])), 12, 7).move(0, 0, r*.56).turn(x=-tilt).turn(y=tau*i/n)
    return o


def lotus(r, petal, tip):
    o = ball('Petal', r*.24, r*.20, r*.24, '#ffd23f', 12, 8).move(0, r*.24, 0)
    for ring_, (n, lean, out, size) in enumerate(((7, .25, .62, 1.), (5, .85, .36, .82))):
        for i in range(n):
            o += ball('Petal', r*.24*size, r*.12*size, r*.44*size, lambda v: mix(petal, tip, ease(-.3*r, .35*r, v[:, 2])), 10, 7).move(0, 0, r*out).turn(x=-lean).turn(y=tau*(i+.5*ring_)/n).move(0, r*(.06+.10*ring_), 0)
    return o


def pad(r, colour='#58c96a', edge='#8ee67f', seed=0):
    """A lily pad like a fat pancake with one slice missing."""
    n, m = 30, 7
    gap = .34
    v = []
    prof = [(.0, .055), (.55, .050), (.84, .060), (.96, .085), (1.0, .040), (.93, .0), (.0, 0.)]
    for i in range(n+1):
        a = gap/2+(tau-gap)*i/n
        k = 1-.16*exp_(-min(a-gap/2, tau-gap/2-a)/.12)
        for q, y in prof:
            v.append((r*q*k*cos(a), y*(.7+.5*r), -r*q*k*sin(a)))
    f = [(i*m+j, i*m+j+1, (i+1)*m+j+1, (i+1)*m+j) for i in range(n) for j in range(m-1)]
    f += [tuple(range(m)), tuple(reversed(range(n*m, (n+1)*m)))]
    c = lambda v: mix(colour, edge, ease(.70*r, .95*r, np.hypot(v[:, 0], v[:, 2])))
    return make('Gloss', v, [tuple(reversed(q)) for q in f], c).turn(y=seed*1.7)


def exp_(x):
    return math.exp(x)


def pot(r, h, body, rim, dots=None):
    """A round flower pot with a fat lip, and earth in it."""
    o = turned_('Gloss', [(.0, 0), (r*.62, .01), (r*.98, h*.36), (r*1.02, h*.62), (r*.86, h*.86), (r*.80, h*.90)], body, 26)
    o += ring('Gloss', r*.90, r*.15, rim, 30, 10).move(0, h*.90, 0)+ball('Stone', r*.84, r*.22, r*.84, '#7a4a32', 20, 8).move(0, h*.84, 0)
    if dots:
        for i in range(7):
            o += ball('Gloss', r*.15, r*.15, r*.07, dots, 12, 8).move(0, h*.48, r*1.0).turn(y=tau*i/7)
    return o


def bush(n, length, width, lo, hi, seed=0, lean=(.25, .95), thick=.10):
    """A tuft of fat leaves."""
    q = random.Random(seed)
    o = Shape()
    for i in range(n):
        t = (i+.5)/n
        l = length*q.uniform(.82, 1.1)*(1.05-.35*t)
        o += fat_leaf('Leaf', l, width*q.uniform(.85, 1.1), thick, lambda v, l=l: mix(lo, hi, ease(.05*l, .85*l, np.linalg.norm(v, axis=1))), q.uniform(.7, 1.3)).turn(x=lean[0]+(lean[1]-lean[0])*t).turn(y=i*2.399963)
    return o


def hat(r, h, colour, corners=4, lift=.24, rim='#ffc23c', start=pi/4, under='#5a2a6a'):
    """A fat roof whose corners curl up, with a ball on each of them."""
    n, m = corners*lod(10, 4), lod(8, 4)
    def edge(a):
        b = abs(((a-start)/(tau/corners)+.5) % 1-.5)*2      # 0 at a corner, 1 in the middle of a side
        poly = cos(pi/corners)/cos(pi/corners*(1-b))
        return r*(.68*poly+.32*.90), (1-b)**2.2
    def at(u, v):
        k, e = edge(tau*u)
        return k*(.05+.95*v)*cos(tau*u), h*(1-v)**1.5+lift*r*v**3*e, -k*(.05+.95*v)*sin(tau*u)
    lo = mix(colour, '#1a1050', .28)
    s = grid('Gloss', lambda u, v: at(u, v), n, m, lambda v: mix(lo, colour, ease(0, h*.6, v[:, 1])), True)
    s += grid('Gloss', lambda u, v: tuple(np.array(at(u, 1-v))-np.array([0, r*.05, 0])), n, 2, under, True)
    s += tube('Gloss', [np.array(at(i/n, 1.))-np.array([0, r*.02, 0]) for i in range(n)], r*.085, rim, 10, True)
    for k in range(corners):
        p = at((start+tau*k/corners)/tau % 1, 1.)
        s += ball('Gilt', r*.13, r*.13, r*.13, '#ffc23c', 14, 9).move(p[0]*1.02, p[1]+r*.05, p[2]*1.02)
    return s+ball('Gilt', r*.16, r*.13, r*.16, '#ffc23c', 16, 9).move(0, h+r*.05, 0)+ball('Gilt', r*.095, r*.11, r*.095, '#ffc23c', 14, 9).move(0, h+r*.22, 0)


def pumpkin(r, tall=.92, ribs=8, hot='#fff0b4', cool='#ff9a3c'):
    """A round paper lantern."""
    o = ball('Glow', r, r*tall, r, lambda v: mix(cool, hot, ease(.98*r*tall, .10*r*tall, np.abs(v[:, 1]))), ribs*4, 14)
    def rib(v):
        k = 1-.09*(.5-.5*np.cos(np.arctan2(v[:, 2], v[:, 0])*ribs))
        return v*np.c_[k, np.ones(len(v)), k]
    return o.bend(rib)+turned_('Gilt', [(0, r*tall*1.10), (r*.34, r*tall*1.04), (r*.36, r*tall*.90), (0, r*tall*.86)], '#ffc23c', 18)+turned_('Gilt', [(0, -r*tall*1.10), (r*.30, -r*tall*1.04), (r*.32, -r*tall*.92), (0, -r*tall*.86)][::-1], '#ffc23c', 18)


def puff_tree(h, seed, lo, hi, bark=('#5a3466', '#a86a9a'), puffs=5, fat=1., finish='Petal'):
    """A tree like cotton candy: a fat bent trunk and a few big soft clouds."""
    q = random.Random(seed)
    lean = q.uniform(-.22, .22)*h
    trunk = smooth_path([(0, -.05*h, 0), (lean*.10+.05*h, .20*h, .02*h), (lean*.55-.04*h, .42*h, 0), (lean, .62*h, 0)], 12)
    c = lambda v: mix(bark[0], bark[1], ease(0, .6*h, v[:, 1]))
    o = sausage('Bark', trunk, np.linspace(.090, .052, 13)*h*fat, c, 12)+ball('Bark', .15*h*fat, .07*h, .15*h*fat, c, 16, 8)
    for i in range(puffs):
        a = i*2.399963+q.uniform(-.3, .3)+seed
        k = 0 if i == 0 else 1
        at = np.array([lean+k*.27*h*cos(a), h*(.80 if i == 0 else q.uniform(.56, .78)), k*.27*h*sin(a)])
        s = h*(.20 if i == 0 else q.uniform(.125, .165))
        root = trunk[-1] if i % 2 == 0 else trunk[-4]
        if k:
            o += sausage('Bark', smooth_path([root, root*.45+at*.55+np.array([0, -.05*h, 0]), at], 6), .030*h*fat, c, 8)
        spots = [(0, 0, 0, s)]
        for j in range(6):
            b = tau*j/6+q.uniform(-.2, .2); d = s*q.uniform(.55, .8)
            spots.append((d*cos(b), s*q.uniform(-.30, .30), d*sin(b), s*q.uniform(.48, .66)))
        spots.append((s*q.uniform(-.2, .2), s*.55, s*q.uniform(-.2, .2), s*.62))
        o += blob(finish, spots, two(lo, hi, -.7*s, 1.0*s), s*.22, s*.13, 1100).move(*at)
    return o


def pebble(finish, rx, ry, rz, lo, hi, seed=0):
    """A round stone, a little uneven."""
    q = random.Random(seed)
    w = [(q.uniform(1, 2.2), q.uniform(1, 2.2), q.uniform(1, 2.2), q.uniform(0, 6)) for _ in range(3)]
    def wobble(v):
        k = 1+sum(.055*np.sin(a*v[:, 0]/rx+b*v[:, 1]/ry+c*v[:, 2]/rz+d) for a, b, c, d in w)
        return v*k[:, None]
    return ball(finish, rx, ry, rz, two(lo, hi, -ry*.5, ry), 16, 9).bend(wobble)


def islet(rx, rz, lo='#2a9a78', hi='#7ee6a4', stone=('#5a5cc8', '#a9a8ff'), seed=0, high=.30):
    """A cushion of grass on round stones. The water is at y = 0."""
    q = random.Random(seed)
    o = ball('Leaf', rx, high, rz, two(lo, hi, 0, high), 36, 8, 0.).move(0, .06, 0)
    n = max(7, int((rx+rz)*4.2))
    for i in range(n):
        a = tau*i/n+q.uniform(-.05, .05); k = q.uniform(.85, 1.2)*(rx+rz)*.5*tau/n*.60
        o += pebble('Stone', k, k*.62, k, stone[0], stone[1], seed*31+i).move(rx*.97*cos(a), .02, rz*.97*sin(a))
    return o


def hills(r, rings, seed=4, gap=None, lift=-2.6, trees=2):
    """Rings of round hills with ball trees on them. Each ring: distance, how many, width, height, colour below and above."""
    q = random.Random(seed)
    for k, (dist, n, wide, tall, lo, hi) in enumerate(rings):
        for i in range(n):
            a = tau*(i+.5*k)/n+q.uniform(-.08, .08)
            w, h = wide*q.uniform(.85, 1.2), tall*q.uniform(.72, 1.18)
            at = np.array([dist*sin(a), lift-.8*k, 2-dist*cos(a)])
            if gap and k < gap[1] and abs(a-pi) < gap[0]:
                continue
            r.put(ball('Distant', w, h, w*.8, two(lo, hi, 0, h), 26, 9, 0.).move(*at))
            if k < trees:
                for j in range(4):
                    b = q.uniform(-1.1, 1.1); u = q.uniform(.30, .86)
                    s = .9*(1+.7*k)*q.uniform(.8, 1.25)
                    side = np.array([cos(a), 0, sin(a)])*w*u*sin(b); y = h*sqrt(max(0, 1-(u*sin(b))**2-.12))
                    to = np.array([-sin(a), 0, cos(a)])*w*.8*.34
                    r.put(ball('Distant', s*.75, s*(1.0 if j % 2 else 1.5), s*.75, two(mix(lo, '#0a2a5a', .35), mix(hi, lo, .35), -s, s), 14, 9).move(*(at+side+to+np.array([0, y+s*.4, 0]))))
