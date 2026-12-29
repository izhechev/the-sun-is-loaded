# What the Night Fair is built from: sweets, awnings, bulbs, tents, curtains and mirrors. The four rooms and the places of the two bosses are at the end:
# `python3.13 fairground.py [candy] [carousel] [theatre] [mirrors] [sawdust] [grand]`. Everything a room shows in one look only hangs on a node called First or Second.
from toy import *
import sys

PINK, HOT, CREAM, MINT, LEMON, LILAC, BERRY, SKY, RED, GOLD, GRAPE, TEAL, PLUM = ('#ff9ad0', '#ff4f9a', '#fff0dc', '#7ef0c8', '#ffe066', '#c0a4ff', '#8a4af0', '#6ac8ff',
                                                                              '#f0344a', '#ffc23c', '#5a2ac8', '#1fb8b0', '#3a1a6a')
SWEETS = (HOT, LEMON, MINT, SKY, LILAC, '#ff8a4a')


def crisp(n, gap=.05):
    """Where the edges of n stripes lie around a circle, in pairs, so that the colours do not run into each other."""
    return [(k+s) / n for k in range(n) for s in (gap/2, 1-gap/2)]


def swirl(r, thick, colours, stripes=12, twist=1.4, rings=8, finish='Gloss'):
    """A lollipop: a fat disc that faces +Z, with stripes that turn toward the middle."""
    n = max(4, lod(stripes, 6)//len(colours)*len(colours))
    mids = 2 if n < 20 else 0
    at = sorted(crisp(n)+[(k+(j+1)/(mids+1))/n for k in range(n) for j in range(mids)])
    m = len(at)
    v, c = [], []
    prof = [sin(pi/2*j/rings) for j in range(rings+1)]
    for side in (1, -1):
        for q in prof:
            for i, u in enumerate(at):
                a = tau*u+twist*(1-q)*side
                v.append((r*q*cos(a), r*q*sin(a), side*thick/2*sqrt(max(0, 1-q**3.2))))
                c.append(rgb(colours[int(u*n) % len(colours)]))
    f = []
    for s in range(2):
        for j in range(rings):
            for i in range(m):
                k = (i+1) % m; b = s*(rings+1)*m
                q = (b+j*m+i, b+(j+1)*m+i, b+(j+1)*m+k, b+j*m+k)
                f.append(q if s == 0 else tuple(reversed(q)))
    o = make(finish, v, f, '#ffffff')
    k, a, b, _, d = o.parts[0]
    o.parts[0] = (k, a, b, np.array(c), d)
    return o


def cane(path, r, colours=(CREAM, RED), stripes=4, twist=5.5, k=0, finish='Gloss'):
    """A stick of rock: stripes that wind around a fat line with round ends."""
    p = smooth_path(path, k) if k else np.asarray(path, float)
    # Enough steps for the stripes to wind around it.
    long = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))])
    steps = np.linspace(0, long[-1], max(3, lod(long[-1]*twist/.42, 4)))
    p = np.stack([np.interp(steps, long, p[:, i]) for i in range(3)], 1)
    a, b = p[0]-p[1], p[-1]-p[-2]; a /= np.linalg.norm(a); b /= np.linalg.norm(b)
    s = np.array([.98, .80, .45])
    p = np.concatenate([p[0]+np.outer(s*r, a), p, p[-1]+np.outer(s[::-1]*r, b)])
    rad = np.concatenate([np.sqrt(1-s*s)*r, np.full(len(p)-6, r), np.sqrt(1-s[::-1]**2)*r])
    q, t, u, w = frames(p, False)
    n = max(len(colours), lod(stripes, 2)//len(colours)*len(colours))
    at = crisp(n, .10)
    at = sorted(at+[(k_+.5)/n for k_ in range(n)])
    m = len(at)
    along = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))])
    v, c = [], []
    for i in range(len(q)):
        for j, x in enumerate(at):
            e = tau*x+twist*along[i]
            v.append(q[i]+(u[i]*cos(e)+w[i]*sin(e))*rad[i]); c.append(rgb(colours[int(x*n) % len(colours)]))
    f = [(i*m+j, i*m+(j+1) % m, (i+1)*m+(j+1) % m, (i+1)*m+j) for i in range(len(q)-1) for j in range(m)]
    f += [tuple(reversed(range(m))), tuple(range((len(q)-1)*m, len(q)*m))]
    o = make(finish, v, f, '#ffffff')
    k_, a, b, _, d = o.parts[0]
    o.parts[0] = (k_, a, b, np.array(c), d)
    return o


def awning(w, d, drop, colours, n=8, lip=.20, puff=.045):
    """A striped roof of cloth over a stall: from the back edge at y = 0 down to the front, with a scalloped lip."""
    o = Shape()
    each = w/n
    m = lod(5, 3)
    for i in range(n):
        x0 = -w/2+each*i
        c = colours[i % len(colours)]
        o += grid('Cloth', lambda u, v: (x0+each*u, -drop*v**1.15+puff*sin(pi*u)+.05*sin(pi*v), d*v), m, 5, c)
        o += grid('Cloth', lambda u, v: (x0+each*u, -drop-(lip*(.55+.45*sqrt(max(0, 1-(2*u-1)**2))))*v+puff*sin(pi*u)*(1-v), d+.03+.02*v), m+2, 2, lambda v, c=c: mix(mix(c, '#2a1050', .10), c, ease(-drop-lip, -drop, v[:, 1])))
    return o


def bulbs(path, n, r=.055, colours=('#ffe2a0',), wire=.012, tone='#3a2050', phase=0):
    """A string of little lamps."""
    p = np.asarray(path, float)
    s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]); s /= s[-1]
    o = tube('Gloss', p, wire, tone, 5) if wire else Shape()
    for i in range(n):
        t = (i+.5)/n
        at = [np.interp(t, s, p[:, k]) for k in range(3)]
        o += ball('Glow', r, r*1.15, r, colours[(i+phase) % len(colours)], 10, 7).move(at[0], at[1]-r*.8, at[2])
    return o


def hang(a, b, sag, n=14):
    """A line that hangs between two points."""
    a, b = np.array(a, float), np.array(b, float)
    return [a+(b-a)*t-np.array([0, sag*4*t*(1-t), 0]) for t in np.linspace(0, 1, n)]


def star_(r, inner=.52, points=5, start=pi/2):
    """The outline of a fat star."""
    out = []
    for i in range(points*2):
        a = start+pi*i/points
        q = r if i % 2 == 0 else r*inner
        out.append((q*cos(a), q*sin(a)))
    # Round corners.
    p = np.array(out); s = []
    for i in range(len(p)):
        a, b, c = p[i-1], p[i], p[(i+1) % len(p)]
        k = .26 if i % 2 == 0 else .20
        for t in np.linspace(0, 1, 5):
            q0, q1 = b+(a-b)*k, b+(c-b)*k
            s.append((1-t)**2*q0+2*t*(1-t)*b+t*t*q1)
    return s


def star(r, thick, colour, finish='Gloss'):
    """A star like a cushion. It faces +Z and looks the same from behind."""
    line = np.array(star_(r))
    n, m = len(line), lod(6, 3)
    v, f = [], []
    for side in (1, -1):
        base = len(v)
        for j in range(m+1):
            q = sin(pi/2*j/m)
            v += [(x*q, y*q, side*thick/2*sqrt(max(0, 1-q**2.6))) for x, y in line]
        for j in range(m):
            for i in range(n):
                k = (i+1) % n
                a = (base+j*n+i, base+(j+1)*n+i, base+(j+1)*n+k, base+j*n+k)
                f.append(a if side > 0 else tuple(reversed(a)))
    return make(finish, v, f, colour)


def sweet(r, a, b):
    """A sweet in its paper: a striped ball with two fans."""
    o = swirl(r, r*1.5, (a, b), 12, .9, 7)
    for s in (-1, 1):
        fan = grid('Gloss', lambda u, v: (s*r*(.92+.85*v), r*(.10+.72*v**.8)*sin(pi*(u-.5))*1.0, r*.13*sin(u*pi*7)*v), lod(28, 14), 3, lambda v: mix(a, b, .5+.5*np.sin(v[:, 1]/r*9)))
        o += fan+ring('Gloss', r*.15, r*.07, b, 14, 6).turn(z=pi/2).move(s*r*1.0, 0, 0)
    return o


def lolly(h, r, colours, seed=0, twist=1.6, stick=CREAM):
    """A lollipop as tall as a tree."""
    q = random.Random(seed)
    return pill('Gloss', r*.095, h, stick, 12)+swirl(r, r*.55, colours, 12, twist).turn(y=q.uniform(-.25, .25)).move(0, h, 0)


def gumdrop(r, colour, tall=1.05):
    lo = mix(colour, GRAPE, .25)
    return turned_('Skin', [(r*.90, 0), (r*1.02, r*.12), (r*.86, r*tall*.62), (r*.50, r*tall*.96), (0, r*tall*1.06)], two(lo, colour, 0, r*tall*.7), 18, 12)


def donut(r, icing, dough='#e0a060', crumbs=SWEETS, seed=0, n=16):
    """It lies flat, icing up."""
    q = random.Random(seed)
    o = ring('Skin', r*.66, r*.34, dough, 30, 12)+ring('Gloss', r*.66, r*.345, icing, 30, 12, 1.).bend(lambda v: np.c_[v[:, 0], np.maximum(v[:, 1], r*.06*np.sin(np.arctan2(v[:, 2], v[:, 0])*7)), v[:, 2]]).move(0, r*.02, 0)
    for i in range(n):
        a, b = q.uniform(0, tau), q.uniform(.7, 2.4)
        at = ((r*.66+r*.37*cos(b))*cos(a), r*.37*sin(b)+r*.02, (r*.66+r*.37*cos(b))*sin(a))
        o += pill('Gloss', r*.028, r*.13, crumbs[i % len(crumbs)], 6, 2).turn(x=pi/2, y=q.uniform(0, pi)).move(*at)
    return o


def jar(r, h, seed=0, lid=HOT):
    """A glass full of gumballs."""
    q = random.Random(seed)
    o = Shape()
    k = r*.30
    for y in range(int(h*.80/(k*1.7))):
        for i in range(7):
            a = tau*i/7+y*.45
            o += ball('Gloss', k, k, k, SWEETS[q.randrange(6)], 9, 6).move((r-k*1.05)*cos(a), k+y*k*1.7, (r-k*1.05)*sin(a))
    o += lathe('Glass', [(r*.9, 0), (r*1.04, h*.06), (r*1.04, h*.86), (r*.78, h*.98)], '#e8f4ff', 20, cap=False)
    return o+turned_('Gloss', [(0, h*.96), (r*.92, h*.95), (r*.98, h*1.03), (r*.70, h*1.12), (0, h*1.14)], lid, 20, 12)+ball('Gilt', r*.18, r*.18, r*.18, GOLD, 10, 7).move(0, h*1.20, 0)


def stall(w=3.4, colours=(HOT, CREAM), kind=0, seed=0):
    """A stand full of sweets. It faces +Z. Its counter is at the height of your hand."""
    q = random.Random(seed)
    d, h = 1.5, 2.55
    o = bun('Gloss', w, .92, .70, two(mix(colours[0], GRAPE, .35), colours[0], 0, .9), .35, 7).move(0, .46, .55)
    for i in range(5):
        o += ball('Gloss', .20, .20, .08, SWEETS[(i+seed) % 6], 14, 8).move((i-2)*w*.19, .46, .90)
    o += bun('Wood', w*1.06, .13, .90, CREAM, .9, 6).move(0, .97, .55)
    for s in (-1, 1):
        for z in (.62, -.62):
            o += cane([(s*w*.49, 0, z), (s*w*.49, h+(.15 if z < 0 else -.30), z)], .085, (CREAM, colours[0]), 4, 6.)
    o += grid('Cloth', lambda u, v: (w*.47*(u*2-1), .2+(h-.1)*v, -.60+.05*sin(u*pi*9)), lod(36, 16), 2, lambda v: mix(GRAPE, colours[0], ease(.1, 2.6, v[:, 1])*.55))
    o += awning(w*1.16, 1.95, .62, colours, 8).move(0, h+.32, -.80)
    # What they sell.
    if kind == 0:
        for i in range(4):
            o += jar(.21, .50, seed+i, SWEETS[(i*2+seed) % 6]).move((i-1.5)*w*.22, 1.03, .48+.10*(i % 2))
    elif kind == 1:
        for i in range(5):
            o += donut(.21, SWEETS[(i+seed) % 6], seed=seed+i, n=7).turn(x=.5).move((i-2)*w*.18, 1.16, .56)
        for i in range(4):
            o += donut(.24, SWEETS[(i*2+seed+1) % 6], seed=seed+i+9, n=7).turn(x=pi/2).move((i-1.5)*w*.21, 1.75, -.40)
    else:
        for i in range(6):
            o += lolly(.42, .15, (SWEETS[(i+seed) % 6], CREAM), i).turn(z=(i-2.5)*.10).move((i-2.5)*w*.15, 1.03, .50+.06*(i % 2))
        o += sweet(.26, SWEETS[seed % 6], CREAM).move(0, 1.95, -.35)
    o += bun('Wood', w*.92, .07, .34, CREAM, .9, 5).move(0, 1.48, -.42)
    for i in range(6):
        o += gumdrop(.13, SWEETS[(i*5+seed) % 6]).move((i-2.5)*w*.145, 1.51, -.42)
    o += bulbs([(-w*.55, h-.30, 1.16), (0, h-.36, 1.18), (w*.55, h-.30, 1.16)], 9, .05, ('#ffe2a0', '#ffc0e0'), 0)
    return o


def pennant(h, colour, mast=CREAM):
    return pill('Gloss', .045, h, mast, 8)+ball('Gilt', .09, .09, .09, GOLD, 10, 7).move(0, h+.04, 0)+grid('Cloth', lambda u, v: (.06+.85*u, h-.08-.40*u*v-.40*(1-u)*v-.20*u*(1-2*v), .07*sin(u*5)), 6, 2, colour)


def tent(r, h, colours, n=12, door=True):
    """A round striped tent, far enough away to be simple."""
    o = Shape()
    wall = h*.42
    for i in range(n):
        a0, a1 = tau*i/n, tau*(i+1)/n
        c = colours[i % len(colours)]
        dark = mix(c, PLUM, .30)
        o += grid('Cloth', lambda u, v: (r*(1+.03*sin(pi*u))*cos(a0+(a1-a0)*u), wall*v, r*(1+.03*sin(pi*u))*sin(a0+(a1-a0)*u)), 3, 1, lambda v, c=c, dark=dark: mix(dark, c, ease(0, wall, v[:, 1])))
        o += grid('Cloth', lambda u, v: ((r*1.12*(1-v)**1.25+.02)*cos(a0+(a1-a0)*u), wall*.96+(h-wall*.96)*v+.04*h*sin(pi*u)*(1-v), (r*1.12*(1-v)**1.25+.02)*sin(a0+(a1-a0)*u)), 3, 5, c)
        o += grid('Cloth', lambda u, v: (r*1.12*cos(a0+(a1-a0)*u), wall*.96-h*.075*v*(.6+.4*sin(pi*u)), r*1.12*sin(a0+(a1-a0)*u)), 3, 1, c)
    o += pennant(h*.26, colours[0]).move(0, h*.97, 0)
    if door:
        o += plate('Glow', [(r*.24*cos(a), wall*.72*max(0, sin(a))**.8) for a in np.linspace(0, pi, 12)], .03, '#ffb84a').turn(y=0).move(0, 0, r*1.0)
    return o


def ferris(r, colours=SWEETS, n=12):
    """A big wheel. It turns about its own middle, around Z."""
    o = Shape()
    for z in (-.32, .32):
        o += tube('Gloss', [(r*cos(tau*i/40), r*sin(tau*i/40), z) for i in range(40)], .07, LILAC, 6, True)
        o += tube('Gloss', [(r*.55*cos(tau*i/30), r*.55*sin(tau*i/30), z) for i in range(30)], .05, LILAC, 6, True)
        for i in range(n):
            a = tau*i/n
            o += sausage('Gloss', [(0, 0, z), (r*cos(a), r*sin(a), z)], .045, CREAM, 6)
    for i in range(n*2):
        a = tau*(i+.5)/(n*2)
        o += ball('Glow', .13, .13, .13, ('#ffe2a0', '#ff9ad0', '#9ae8ff')[i % 3], 8, 6).move(r*1.02*cos(a), r*1.02*sin(a), .42)
    return o+ball('Gilt', .42, .42, .30, GOLD, 16, 9).move(0, 0, .36)


def gondola(colour):
    return ball('Gloss', .62, .46, .46, two(mix(colour, PLUM, .4), colour, -.4, .1), 16, 7, -1., 0.).move(0, -.40, 0)+turned_('Gloss', [(.70, .34), (.62, .44), (.20, .66), (0, .68)], CREAM, 14, 8)+pill('Gloss', .04, .85, CREAM, 6).move(-.5, -.45, 0)+pill('Gloss', .04, .85, CREAM, 6).move(.5, -.45, 0)


def balloons(n=7, seed=0, h=2.2, r=.24):
    q = random.Random(seed)
    o = Shape()
    for i in range(n):
        a = i*2.4; d = .13*sqrt(i)*1.7
        at = np.array([d*cos(a), h+q.uniform(-.25, .35)-.25*d, d*sin(a)])
        o += turned_('Gloss', [(0, -r*1.25), (r*.42, -r*.95), (r*.98, -.02), (r*.86, r*.62), (0, r*1.02)], SWEETS[(i+seed) % 6], 14, 10).move(*at)
        o += tube('Gloss', [at-np.array([0, r*1.2, 0]), at*np.array([.4, .5, .4]), np.zeros(3)], .008, CREAM, 4)
    return o


def lamp_post(h=3.1, colours=(CREAM, HOT)):
    """A cane with a hook, and a round lamp on it."""
    o = cane([(0, 0, 0), (0, h*.55, 0), (0, h*.86, 0), (.10, h*.98, 0), (.32, h*1.02, 0), (.52, h*.94, 0), (.55, h*.86, 0)], .085, colours, 4, 6., 22)
    o += turned_('Gloss', [(0, 0), (.30, 0), (.28, .10), (.14, .22), (0, .24)], LILAC, 18, 10)
    return o+ball('Glow', .20, .20, .20, '#ffe2a8', 16, 10).move(.55, h*.70, 0)+turned_('Gilt', [(0, .23), (.13, .20), (.16, .13), (0, .13)], GOLD, 14, 8).move(.55, h*.70, 0)


# --- Candy Row -------------------------------------------------------------------------------------------------------

def drip(w, n, seed=0, colour=('#4ad81a', '#c8ff3a'), long=.55):
    """Slime that has run over an edge along X and hangs down."""
    q = random.Random(seed)
    o = sausage('Slime', [(-w/2, .02, 0), (w/2, .02, 0)], .10, colour[1], 10)
    for i in range(n):
        x = -w/2+w*(i+.5)/n+q.uniform(-.04, .04)
        l = long*q.uniform(.35, 1.)
        o += turned_('Slime', [(0, 0), (.055, -.02), (.05, -l*.55), (.085, -l*.88), (.06, -l*1.02), (0, -l*1.05)][::-1], two(colour[0], colour[1], -l, 0), 10, 10).move(x, 0, 0)
    return o


def ring_sweet(r, a, b):
    """A sour ring, two colours, with sugar on it."""
    return ring('Skin', r*.68, r*.32, lambda v: mix(a, b, ease(-.05*r, .05*r, v[:, 1])), 26, 12)


def candy():
    r = Room('CandyRow')
    r.node('First'); r.node('Second')
    # A gate made of two canes that lean together, and a star where they meet.
    for s in (-1, 1):
        r.put(cane([(s*2.95, -.1, -3.9), (s*3.0, 1.7, -3.9), (s*2.9, 3.2, -3.9), (s*2.35, 4.35, -3.9), (s*1.35, 4.75, -3.9), (s*.45, 4.35, -3.9), (s*.22, 3.75, -3.9)], .26, (CREAM, RED), 6, 2.6, 40))
        r.put(gumdrop(.62, (HOT, SKY)[s > 0], .8).move(s*2.95, 0, -3.9))
        for i, (x, z, k) in enumerate(((3.9, -3.3, .34), (2.2, -4.4, .30), (3.5, -4.9, .42))):
            r.put(gumdrop(k, SWEETS[(i*2+(s > 0)) % 6]).move(s*x, 0, z))
    r.put(star(.50, .34, GOLD, 'Gilt').move(0, 4.42, -3.88))
    # Stalls on both sides, all of them turned to you.
    for x, z, turn, w, c, kind in ((-6.0, -2.5, .78, 3.5, (HOT, CREAM), 2), (6.0, -2.7, -.78, 3.5, (TEAL, CREAM), 1), (-7.3, 3.2, 1.45, 3.4, (BERRY, LEMON), 0), (7.3, 3.0, -1.45, 3.4, (RED, CREAM), 2), (-6.4, 9.0, 2.0, 3.2, (TEAL, CREAM), 1), (6.4, 9.0, -2.0, 3.2, (HOT, LEMON), 0)):
        with coarse(.8 if z < 5 else .55):
            r.put(stall(w, c, kind, int(x*3) % 11).turn(y=turn).move(x, 0, z))
    r.put(sweet(.55, HOT, CREAM).turn(y=.78).move(-6.35, 3.75, -2.85)); r.put(donut(.62, HOT, seed=3, n=22).turn(x=pi/2, y=-.78).move(6.3, 3.75, -3.0))
    # Lollipops for trees.
    for i, (x, z, h, k, c) in enumerate(((-3.95, -6.4, 3.6, 1.05, (HOT, CREAM)), (4.5, -7.2, 4.4, 1.25, (SKY, CREAM)), (-9.2, -6.5, 4.6, 1.5, (LEMON, '#ff8a4a')), (9.8, -6.8, 4.0, 1.35, (MINT, CREAM)), (-1.7, -9.6, 3.0, .95, (LILAC, CREAM)), (1.9, -10.8, 4.0, 1.1, (HOT, LEMON)),
                                         (-10.4, 1.0, 3.8, 1.2, (SKY, LILAC)), (10.6, .4, 4.4, 1.3, (HOT, CREAM)), (-4.25, -.9, 1.45, .46, (MINT, CREAM)), (4.3, -.5, 1.75, .52, (HOT, CREAM)), (-9.6, 7.2, 4., 1.2, (HOT, CREAM)), (9.6, 7., 3.6, 1.1, (LEMON, MINT)), (-3.6, 13.6, 3.2, .9, (SKY, CREAM)), (3.8, 14.2, 3.8, 1., (HOT, CREAM)))):
        with coarse(1. if z > -7 else .7):
            r.put(lolly(h, k, c, i).turn(y=math.atan2(-x, 5-z)*.7).move(x, 0, z))
    # Kerbs: gumdrops along the street.
    for s in (-1, 1):
        for i in range(17):
            z = -2.9+.86*i
            with coarse(.7):
                r.put(gumdrop(.20, SWEETS[(i+(s > 0)*3) % 6]).move(s*(4.55+.10*sin(i*1.7)), 0, z))
        for z in (1.4, 7.4):
            r.put(lamp_post(3.1, (CREAM, (HOT, TEAL)[z > 3])).turn(y=pi if s > 0 else 0).move(s*4.9, 0, z))
        line = hang((s*2.4, 4.3, -3.8), (s*4.9, 3.0, 1.4), .55)+hang((s*4.9, 3.0, 1.4), (s*4.9, 3.0, 7.4), .6)[1:]+hang((s*4.9, 3.0, 7.4), (s*2.6, 4.2, 13.6), .6)[1:]
        r.put(bulbs(line, 42, .062, ('#ffe2a0', '#ff9ad0', '#9ae8ff', '#c8ffa0')))
    r.put(bulbs(hang((-4.9, 3.0, 1.4), (4.9, 3.0, 1.4), -.9)[0:1]+hang((-4.9, 3.05, 7.4), (4.9, 3.05, 7.4), .4), 22, .055, ('#ffe2a0', '#ff9ad0')))
    # Behind you a doughnut to walk through.
    r.put(donut(2.5, HOT, seed=8, n=60).turn(x=-pi/2).move(0, 1.9, 14.6))
    with coarse(.7):
        for i in range(24):
            a = pi*.5+(i-11.5)*.115
            x, z = 11.5*cos(a), 4.6+11.5*sin(a)
            if abs(x) > 2.8:
                r.put(pill('Gloss', .22, 1.15+.25*(i % 2), (PINK, CREAM)[i % 2], 10).move(x, -.1, z))
        # Scoops of ice cream as far as you can see.
        q = random.Random(5)
        for k, (dist, n, wide, tall) in enumerate(((17, 13, 5.6, 4.0), (28, 14, 9.5, 7.6), (44, 14, 16., 13.))):
            for i in range(n):
                a = tau*(i+.5*k)/n+q.uniform(-.08, .08)
                w, h = wide*q.uniform(.85, 1.2), tall*q.uniform(.72, 1.18)
                hi = ('#ff9ccc', '#a4f0d8', '#fff0c0', '#c8b0ff', '#ffc09a')[q.randrange(5)]
                lo = mix(hi, '#7a3ac0', .52+.10*k); hi = mix(hi, '#a868e0', .14+.16*k)
                at = np.array([dist*sin(a), -.9-.5*k, 2-dist*cos(a)])
                r.put(ball('Distant', w, h, w*.8, two(lo, hi, 0, h), 26, 9, 0.).move(*at))
                r.put(ring('Distant', w*.98, w*.10, two(lo, hi, -.5, .9), 26, 6).bend(lambda v: v*np.array([1, 1.4, .8])).move(*(at+np.array([0, h*.10, 0]))))
                if k < 2 and i % 2 == 0:
                    r.put(ball('Distant', w*.13, w*.13, w*.13, two('#a01a4a', '#ff5a7a', -.4, .4), 12, 8).move(*(at+np.array([0, h*1.04, 0]))))
    # The sour side of the street: slime on everything, and rings in it.
    for x, z, turn, w in ((-6.0, -2.5, .78, 3.5), (6.0, -2.7, -.78, 3.5), (-7.3, 3.2, 1.45, 3.4), (7.3, 3.0, -1.45, 3.4)):
        r.put(drip(w*1.10, 13, int(x*7)).move(0, 2.28, 1.20).turn(y=turn).move(x, 0, z), 'Second')
    for s in (-1, 1):
        q = random.Random(4+s)
        for i in range(9):
            t = i/8
            x, y = s*(2.9*(1-t)**.6+.3), 3.1+1.75*sin(pi*(.08+.55*t))
            r.put(drip(.36, 2, 20+i, long=.7).move(x, y-.18, -3.68), 'Second')
        for i, (x, z, k) in enumerate(((4.1, .5, .42), (3.6, -2.4, .60), (5.3, 5.2, .5))):
            r.put(ring_sweet(k, ('#c8ff3a', '#3ad8ff')[i % 2], ('#ff5ab0', '#fff06a')[i % 2]).turn(x=.12+.5*(i == 1), z=.2*s).move(s*x, k*.30+.25*(i == 1), z), 'Second')
    r.write('fair/candy_row.glb', reach=1.0, samples=32, no_bake=('Glow', 'Distant', 'Glass', 'Slime'))


# --- The carousel ----------------------------------------------------------------------------------------------------

def horse(body, saddle, mane):
    """A small wooden horse on a golden pole, for the ring behind the others. It looks along +Z."""
    o = ball('Gloss', .24, .25, .48, body, 14, 9)+ball('Gloss', .22, .24, .24, body, 12, 8).move(0, .03, .30)+ball('Gloss', .23, .25, .25, body, 12, 8).move(0, .02, -.28)
    o += sausage('Gloss', [(0, .08, .40), (0, .36, .58), (0, .56, .66)], [.17, .13, .12], body, 10, 6)
    o += ball('Gloss', .115, .13, .19, body, 12, 8).turn(x=.5).move(0, .60, .78)+ball('Gloss', .085, .085, .10, mix(body, '#ff9ab0', .35), 10, 7).move(0, .50, .92)
    for s in (-1, 1):
        o += ball('Gloss', .035, .08, .03, body, 8, 6).move(s*.06, .74, .70)+ball('Gloss', .022, .026, .015, '#1a0a3a', 7, 5).move(s*.095, .63, .82)
        for z, a in ((.34, -.75), (-.32, .65)):
            k = a+(.35 if s > 0 else -.1)
            o += sausage('Gloss', [(s*.13, -.10, z), (s*.13, -.34, z-.18*k), (s*.13, -.52, z-.44*k)], [.075, .055, .05], body, 8)+ball('Gilt', .062, .045, .062, GOLD, 8, 6).move(s*.13, -.56, z-.47*k)
    for i in range(4):
        t = i/3
        o += ball('Gloss', .055, .10, .10, mane, 9, 6).move(0, .28+.42*t, .42+.18*t-.06)
    o += sausage('Gloss', [(0, .10, -.48), (0, .16, -.66), (0, -.14, -.80)], [.07, .08, .03], mane, 8, 6)
    o += ball('Gloss', .255, .12, .24, saddle, 14, 8).move(0, .20, -.02)+ring('Gilt', .235, .03, GOLD, 18, 6).turn(z=pi/2).size(1, 1, .9).move(0, .02, .22)
    return o


def carousel():
    r = Room('Carousel')
    r.node('First'); r.node('Second'); r.node('Ring', (0, 0, 5.2)); r.node('Wheel', (-13.5, 7.2, -17.)); r.node('Drop', (0, 0, 0))
    MID = np.array([0, 0, 5.2])
    IN, OUT, TOP = 7.55, 9.9, 4.55
    around = lambda a, d, y=0.: (d*sin(a), y, 5.2-d*cos(a))
    # The edge of the round floor, and the lower ring on which the horses ride.
    circle = lambda d, y: [around(tau*i/72, d, y) for i in range(72)]
    r.put(tube('Gloss', circle(IN+.02, -.05), .15, RED, 10, True)); r.put(tube('Gilt', circle(IN+.17, -.16), .06, GOLD, 8, True))
    r.put(grid('Wood', lambda u, v: around(tau*u, IN+.1+(OUT-IN)*v, -.20), 72, 3, lambda v: mix('#d87a4a', '#b8507a', ease(IN, OUT, np.hypot(v[:, 0], v[:, 2]-5.2))), True))
    r.put(tube('Gloss', circle(OUT+.1, -.24), .20, HOT, 10, True))
    for i in range(36):
        with coarse(.7):
            r.put(ball('Glow', .075, .075, .075, '#ffe2a0', 9, 6).move(*around(tau*(i+.5)/36, OUT+.30, -.20)))
    # The horses go round on a node of their own.
    colours = ((CREAM, HOT, SKY), ('#ffd0e4', BERRY, LEMON), ('#d8e8ff', RED, HOT), ('#e6d4ff', TEAL, '#ff8a4a'), (CREAM, BERRY, MINT), ('#ffe6b8', RED, LILAC))
    n = 14
    for i in range(n):
        a = tau*(i+.5)/n
        y = 1.06+.24*sin(i*2.1)
        with coarse(.9):
            h = horse(*colours[i % 6]).size(1.18)
        r.put(h.turn(y=pi/2-a).move(8.7*sin(a), y, -8.7*cos(a)), 'Ring')
        p = np.array([8.7*sin(a), 0, -8.7*cos(a)])
        r.put(cane([p+np.array([0, -.2, 0]), p+np.array([0, TOP+.1, 0])], .050, ('#fff2c0', GOLD), 2, 7., finish='Gilt'), 'Ring')
    # A roof of striped cloth, and mirrors and lamps on its edge. The middle stays open, there hangs a star.
    m = 28
    for i in range(m):
        a0, a1 = tau*i/m, tau*(i+1)/m
        c = (RED, CREAM)[i % 2]
        dark = mix(c, PLUM, .38)
        roof = lambda u, v: around(a0+(a1-a0)*u, OUT+.75-(OUT+.55)*v, TOP+.20+2.6*v**.80-.05*sin(pi*u))
        r.put(grid('Cloth', roof, 4, 8, lambda v, c=c, dark=dark: mix(c, dark, ease(OUT, 1., np.hypot(v[:, 0], v[:, 2]-5.2)))).flip())
        lip = lambda u, v: around(a0+(a1-a0)*u, OUT+.75+.02*v, TOP+.22-(.34+.30*sqrt(max(0, 1-(2*u-1)**2)))*v)
        r.put(grid('Cloth', lip, 8, 2, c))
        b = (a0+a1)/2
        r.put((ring('Gilt', .20, .045, GOLD, 16, 6).turn(x=pi/2)+ball('Glow', .17, .17, .04, ('#ffb0e0', '#a0f0ff')[i % 2], 14, 6)).turn(y=-b).move(*around(b, OUT+.66, TOP-.02)))
        with coarse(.7):
            r.put(ball('Glow', .070, .070, .070, '#ffe2a0', 9, 6).move(*around(a0, OUT+.72, TOP-.34)))
            for d, y in ((8.2, .62), (6.2, 1.18), (4.2, 1.72), (2.4, 2.18)):
                if i % 2 == 0:
                    r.put(ball('Glow', .060, .060, .060, '#ffd890', 8, 6).move(*around(a0, d, TOP+.02+y)))
    r.put(tube('Gilt', circle(OUT+.72, TOP+.24), .085, GOLD, 8, True)); r.put(tube('Gloss', circle(IN+.1, TOP+.42), .10, LILAC, 8, True))
    r.put(sausage('Gilt', [around(0, 0, TOP+2.8), around(0, 0, TOP+1.2)], .05, GOLD, 8)); r.put(star(.85, .55, GOLD, 'Gilt').move(0, TOP+.55, 5.2))
    for i in range(10):
        a = tau*i/10
        r.put(ball('Glow', .11, .13, .11, '#ffe2a0', 10, 7).move(1.15*sin(a), TOP+.95, 5.2+1.15*cos(a)))
    r.put(ring('Gilt', 1.15, .05, GOLD, 30, 6).move(0, TOP+1.10, 5.2))
    # The fair outside: tents, a big wheel, lamps and hills.
    with coarse(.75):
        for x, z, k, h, c in ((-7.5, -13., 3.0, 6.2, (TEAL, CREAM)), (8.5, -12., 3.4, 7.0, (HOT, CREAM)), (16., -4., 3.0, 6.2, (BERRY, LEMON)), (-17., -3., 3.2, 6.6, (RED, CREAM)), (.6, -19., 3.6, 7.4, (BERRY, CREAM)), (-15., 12., 3., 6.2, (HOT, LEMON)), (15.5, 13., 3.2, 6.6, (TEAL, CREAM)), (0., 22., 3.6, 7.2, (RED, CREAM))):
            r.put(tent(k, h, c, 14, z < 5).move(x, -.6, z))
        r.put(ferris(5.6), 'Wheel')
        for i in range(12):
            a = tau*i/12
            g = 'Gondola%d' % i
            r.node(g, (5.6*cos(a), 5.6*sin(a), 0), 'Wheel'); r.put(gondola(SWEETS[i % 6]), g)
        for s in (-1, 1):
            r.put(sausage('Gloss', [(-13.5, 7.2, -17.6), (-13.5+s*3.2, -.8, -17.8)], .20, LILAC, 8))
        for i in range(10):
            a = -1.9+3.8*i/9
            if abs(a) > .15:
                x, z = 13.*sin(a), 5.2-13.*cos(a)
                r.put(lamp_post(3.4, (CREAM, HOT)).turn(y=-a+(pi if a > 0 else 0)).move(x, -.5, z))
        r.put(balloons(9, 2, 2.6, .30).move(-11.2, -.4, -5.2)); r.put(balloons(8, 5, 2.4, .30).move(11.4, -.4, -4.0))
    hills(r, ((30, 13, 11., 6.0, '#3a2a9a', '#6a4ad8'), (46, 14, 17., 11., '#4a34b0', '#8a64e8')), 12, lift=-2.2, trees=1)
    # At night nobody has dusted it: cobwebs between the poles and under the roof, and candles that went out.
    q = random.Random(8)
    for i in range(9):
        a = tau*(i+.2)/9
        c = np.array(around(a, OUT+.55, TOP-.05)); e = np.array(around(a+.26, OUT-.4, TOP+.45)); g = np.array(around(a-.05, OUT-1.4, TOP+.75))
        for j in range(5):
            t = (j+1)/5.5
            r.put(tube('Snow', hang(c+(e-c)*t, c+(g-c)*t, .10*t, 6), .012, '#dfe8ff', 4), 'Second')
        for end in (e, g, (e+g)/2):
            r.put(tube('Snow', [c, end], .012, '#dfe8ff', 4), 'Second')
    r.write('fair/carousel.glb', reach=1.2, samples=32, no_bake=('Glow', 'Distant'))


# --- The theatre -----------------------------------------------------------------------------------------------------

def drape(w, h, folds, lo, hi, deep=.14, gather=0., seed=0):
    """A heavy curtain in the XY plane, from y = 0 up. `gather` pulls it together to one side at the height of a hand."""
    q = random.Random(seed)
    ph = q.uniform(0, 6)
    def at(u, v):
        k = exp_(-((v-.36)/.20)**2)*gather
        x = w*(u*(1-k*.72))
        fold = deep*sin(u*folds*tau+ph+.5*sin(v*3))*(.75+.25*v)
        return (x, h*v+.02*h*sin(u*folds*tau+1)*(1-v), fold*(1-.35*k))
    return grid('Cloth', at, lod(int(folds*8), 12), 12, lambda v: mix(lo, hi, np.clip(.5+.5*v[:, 2]/deep, 0, 1)))


def swag(w, h, lo, hi, z=.35):
    """Cloth that hangs in a bow along the top, with a fringe of gold."""
    o = grid('Cloth', lambda u, v: (w*(u-.5), -h*(.18+.82*sin(pi*u)**.8)*v, z*sin(pi*u)*sin(pi*v)+.05*sin(v*tau*2.5)), 18, 14, lambda v: mix(lo, hi, .5+.5*np.sin(v[:, 1]/h*16)))
    return o+tube('Gilt', [(w*(u-.5), -h*(.18+.82*sin(pi*u)**.8)-.03, .06) for u in np.linspace(0, 1, 18)], .055, GOLD, 7)


def cloud_board(w, colour, back):
    """A cloud cut out of a board."""
    o = Shape()
    for x, y, k in ((-.34, 0, .20), (-.12, .11, .27), (.14, .09, .24), (.35, -.01, .18)):
        o += ball('Wood', w*k, w*k, .06, two(back, colour, -w*k, w*k*.6), 20, 7).move(x*w, y*w, 0)
    return o+bun('Wood', w*.86, w*.20, .10, back, .9, 5).move(0, -.06*w, 0)


def wave_board(w, h, colour, edge, n=7, thick=.10):
    """Waves cut out of a board, one after the other."""
    p = [(-w/2, -h)]
    for i in range(n):
        x0 = -w/2+w*i/n; k = w/n
        p += [(x0+k*t, h*.05+h*.42*sin(pi*t)**1.4+h*.16*(t if t < .7 else 0)) for t in np.linspace(.02, .98, 9)]
    p.append((w/2, -h))
    return plate('Wood', p, thick, lambda v: mix(colour, edge, ease(.0, h*.5, v[:, 1])), .02, .05)


def seat_row(n, colour):
    o = Shape()
    for i in range(n):
        x = (i-(n-1)/2)*.92
        o += bun('Cloth', .74, .82, .22, two(mix(colour, PLUM, .5), colour, 0, .7), .8, 6).move(x, .62, 0)+bun('Cloth', .74, .20, .56, colour, .8, 6).move(x, .34, -.26)
        for s in (-1, 1):
            o += bun('Gilt', .10, .44, .50, GOLD, .8, 4).move(x+s*.44, .38, -.18)
    return o


def guest(kind, colour, seed=0):
    """Somebody from the audience: a lump of cloth with two buttons for eyes. It looks along -Z."""
    q = random.Random(seed)
    o = blob('Cloth', [(0, 0, 0, .30), (0, .34, 0, .27), (0, .20, 0, .26)], two(mix(colour, PLUM, .45), colour, -.2, .5), .12, .06, 700)
    for s in (-1, 1):
        o += turned_('Gloss', [(0, .035), (.052, .03), (.062, 0), (0, 0)], '#1a0a3a', 24, 6).turn(x=-pi/2).move(s*.105, .40, -.245)
        if kind == 0:
            o += ball('Cloth', .10, .10, .06, colour, 12, 7).move(s*.21, .58, 0)
        elif kind == 1:
            o += ball('Cloth', .06, .22, .05, colour, 10, 7).turn(z=-s*.18).move(s*.12, .74, 0)
        else:
            o += turned_('Cloth', [(.09, 0), (.06, .10), (0, .20)], colour, 10, 6).turn(z=-s*.45).move(s*.17, .54, 0)
    return o


def theatre():
    r = Room('Theatre')
    r.node('First'); r.node('Second'); r.node('Sun', (-2.9, 3.4, -6.4)); r.node('Moon', (2.6, 4.1, -6.8)); r.node('SeaA', (0, 0, 0)); r.node('SeaB', (0, 0, 0)); r.node('Clouds', (0, 0, 0))
    WOOD, DEEP, VELVET, SHADE = '#c8704a', '#5a2038', '#e8203c', '#6a0a3a'
    # A golden arch around the scenery.
    for s in (-1, 1):
        r.put(bun('Gilt', .72, 5.6, .70, two('#c86a20', GOLD, 0, 3.), .45, 6).move(s*4.35, 2.7, -2.7)); r.put(bun('Gloss', 1.0, .55, .95, HOT, .7, 6).move(s*4.35, .20, -2.7)); r.put(bun('Gloss', 1.0, .40, .95, HOT, .8, 6).move(s*4.35, 5.3, -2.7))
        for i in range(8):
            r.put(ball('Glow', .10, .10, .08, '#ffe2a0', 12, 7).move(s*4.35, .85+.56*i, -2.32))
        # Curtains, pulled aside.
        c = drape(2.5, 5.3, 5, SHADE, VELVET, .16, 1., 3+s)
        c = c if s < 0 else c.size(-1, 1, 1)
        r.put(c.move(s*4.1, .05, -2.95))
        r.put(ring('Gilt', .34, .07, GOLD, 20, 8).turn(x=.2, z=s*.35).move(s*3.75, 1.95, -2.92)); r.put(turned_('Gilt', [(0, 0), (.10, -.05), (.12, -.30), (.05, -.34), (0, -.34)][::-1], GOLD, 12, 8).move(s*3.62, 1.80, -2.62))
        # Side walls with boxes for guests.
        for z, y in ((.8, 2.9), (4.8, 2.9), (8.8, 2.9)):
            box_ = grid('Gloss', lambda u, v: (1.05*cos(pi*u), -.85+.85*v+.10*sin(pi*v), .55*sin(pi*u)), lod(18, 8), 4, two(mix(HOT, PLUM, .4), HOT, -.8, 0))
            box_ += tube('Gilt', [(1.08*cos(pi*t), .04, .58*sin(pi*t)) for t in np.linspace(0, 1, 16)], .075, GOLD, 8)+grid('Cloth', lambda u, v: ((u-.5)*2.0, 1.9*v, -.02), 2, 2, '#2a0a3a')
            for e in (-1, 1):
                box_ += drape(.62, 1.95, 2, SHADE, VELVET, .07, .8, 5).size(-e, 1, 1).move(e*1.02, 0, .10)
            box_ += swag(2.1, .52, SHADE, VELVET, .16).move(0, 1.98, .12)+ball('Glow', .12, .14, .12, '#ffd080', 12, 8).move(0, -.45, .62)
            with coarse(.8):
                for g in range(2):
                    box_ += guest((g+int(z)) % 3, SWEETS[(g*2+int(z)+(s > 0)) % 6], g).turn(y=pi).size(.95).move(-.36+.72*g, .10, .20)
            r.put(box_.turn(y=-s*pi/2).move(s*6.55, y, z))
        # Between the arch and the wall hangs a curtain that nobody pulls.
        with coarse(.8):
            r.put(drape(2.3, 6.5, 5, SHADE, mix(VELVET, SHADE, .35), .12, 0., 9).size(s, 1, 1).move(s*4.55, -.05, -2.75))
        wall = grid('Gloss', lambda u, v: (s*6.6, -.1+6.6*v, -3.0+23.6*u), 30, 6, two('#7a1a4a', '#c0305a', 0, 5.5))
        r.put(wall if s < 0 else wall.flip())
        for i in range(10):
            r.put(bun('Gilt', .18, 6.4, .22, two('#b85a20', GOLD, 0, 4.), .6, 4).move(s*6.52, 3.1, -1.2+2.2*i))
        r.put(bun('Wood', .30, .62, 23.2, DEEP, .5, 5).move(s*6.5, .26, 8.6))
    top = [(4.35*cos(t), 5.45+1.0*sin(t), -2.7) for t in np.linspace(0, pi, 26)]
    r.put(sausage('Gilt', top, .36, GOLD, 14))
    for i in range(11):
        t = pi*(i+.5)/11
        r.put(ball('Glow', .10, .10, .08, '#ffe2a0', 12, 7).move(4.35*cos(t), 5.45+1.0*sin(t), -2.32))
    r.put(star(.62, .42, GOLD, 'Gilt').move(0, 6.65, -2.45))
    for i in range(5):
        r.put(swag(1.9, 1.15, SHADE, VELVET, .34).move((i-2)*1.72, 5.95-.10*abs(i-2), -2.85))
    # The scenery: everything is cut out of boards and hangs on strings.
    r.put(grid('Wood', lambda u, v: (-7+14*u, -.2+8*v, -9.2+1.6*(2*u-1)**2), 16, 8, lambda v: mix(mix('#ff9ac0', '#5a7af0', ease(.5, 3.4, v[:, 1])), '#2a2aa8', ease(3., 7., v[:, 1]))), 'First')
    q = random.Random(3)
    for i in range(16):
        x, y = q.uniform(-5, 5), q.uniform(3.2, 6.6)
        r.put(star(q.uniform(.09, .17), .06, '#ffe89a', 'Glow').move(x, y, -9.0+1.6*(x/7)**2), 'First')
    r.nodes['Sun'] = (r.nodes['Sun'][0], 'First'); r.nodes['Moon'] = (r.nodes['Moon'][0], 'First'); r.nodes['SeaA'] = ((0, 0, 0), 'First'); r.nodes['SeaB'] = ((0, 0, 0), 'First'); r.nodes['Clouds'] = ((0, 0, 0), 'First')
    sun = ball('Gloss', .78, .78, .14, two('#ff8a2a', '#ffd84a', -.6, .5), 30, 8)
    for i in range(12):
        sun += plate('Gloss', [(-.17, .82), (.17, .82), (.04, 1.24), (-.04, 1.24)], .10, ('#ff8a2a', '#ffd84a')[i % 2], .02, .03).turn(z=tau*i/12)
    for s in (-1, 1):
        sun += sausage('Gloss', [(s*.38, .22, .14), (s*.24, .30, .15), (s*.12, .22, .14)], .035, '#7a2a1a', 7)+ball('Gloss', .12, .09, .04, '#ff7a5a', 10, 6).move(s*.42, -.10, .11)
    sun += sausage('Gloss', [(-.24, -.18, .14), (0, -.32, .15), (.24, -.18, .14)], .035, '#7a2a1a', 7)+sausage('Gloss', [(0, 1.1, -.05), (0, 4.4, -.05)], .02, CREAM, 5)
    r.put(sun, 'Sun')
    moon = plate('Gloss', [(.72*cos(a), .72*sin(a)) for a in np.linspace(.9, tau-.9, 26)]+[(.16+.60*cos(a), .56*sin(a)) for a in np.linspace(tau-1.15, 1.15, 22)], .14, two('#b8c8ff', '#ffffff', -.6, .5), .03, .05)
    r.put(moon+sausage('Gloss', [(-.35, .6, -.02), (-.35, 4.2, -.02)], .02, CREAM, 5), 'Moon')
    for x, y, z, w in ((-4.0, 5.1, -7.6, 2.0), (.4, 5.4, -8.0, 1.7), (4.2, 5.2, -7.4, 2.1), (-1.4, 3.7, -8.2, 1.3), (4.6, 3.3, -8.0, 1.3)):
        r.put(cloud_board(w, '#ffffff', '#ffc0dc').move(x, y, z)+sausage('Gloss', [(x-.3*w, y+.1, z-.04), (x-.3*w, 8, z-.04)], .012, CREAM, 4)+sausage('Gloss', [(x+.3*w, y+.1, z-.04), (x+.3*w, 8, z-.04)], .012, CREAM, 4), 'Clouds')
    r.put(wave_board(13, 1.7, '#2a4ad0', '#6a9aff', 6).move(0, 1.35, -7.0), 'SeaA'); r.put(wave_board(13, 1.4, '#1f8ac8', '#7ae8f0', 7).move(.6, .90, -6.0), 'SeaB'); r.put(wave_board(13, 1.1, '#18a8a0', '#a0ffe0', 8).move(-.4, .48, -5.0), 'SeaA')
    boat_ = plate('Wood', [(-1.0, .42), (1.05, .42), (.72, -.22), (-.68, -.22)], .12, two('#a8304a', '#ff6a5a', -.2, .4), .02, .05)+pill('Wood', .05, 1.7, CREAM, 8).move(0, .3, .05)+plate('Cloth', [(.10, .62), (.95, .62), (.10, 1.85)], .05, CREAM)+plate('Cloth', [(-.10, .62), (-.78, .62), (-.10, 1.6)], .05, HOT)
    r.put(boat_.move(1.7, 1.62, -6.4), 'SeaB')
    # In the shadow theatre a sheet of paper is lit from behind.
    r.put(grid('Glow', lambda u, v: (-6+12*u, -.2+8*v, -6.4), 24, 16, lambda v: mix('#ffcf70', '#c8501a', np.clip(np.hypot(v[:, 0]/6.4, (v[:, 1]-2.7)/4.4), 0, 1)**1.3)), 'Second')
    for x in (-3.4, -1.1, 1.2, 3.5):
        r.put(bun('Wood', .10, 8, .08, '#3a1420', .5, 4).move(x, 3.8, -6.34), 'Second')
    for y in (1.6, 3.7, 5.6):
        r.put(bun('Wood', 12, .08, .08, '#3a1420', .5, 4).move(0, y, -6.34), 'Second')
    ink = '#140408'
    def shadow(points, z=-6.1):
        r.put(plate('Void', points, .05, ink).move(0, 0, z), 'Second')
    shadow([(-6, -.2)]+[(x, .75+.35*sin(x*1.3)+.12*sin(x*4)) for x in np.linspace(-6, 6, 40)]+[(6, -.2)])
    castle = [(1.6, .6), (1.6, 2.6), (1.45, 2.6), (1.45, 2.85), (1.62, 2.85), (1.62, 2.72), (1.76, 2.72), (1.76, 2.85), (1.95, 2.85), (1.95, 2.72), (2.1, 2.72), (2.1, 2.85), (2.28, 2.85), (2.28, 2.6), (2.15, 2.6), (2.15, 1.9), (2.5, 1.9), (2.5, 3.5), (2.35, 3.5), (2.85, 4.6), (3.35, 3.5), (3.2, 3.5), (3.2, 2.1), (3.5, 2.1), (3.5, 2.9), (3.38, 2.9), (3.72, 3.6), (4.06, 2.9), (3.95, 2.9), (3.95, .6)]
    shadow(castle)
    for x0, h, seed in ((-3.6, 3.9, 1), (-5.0, 3.0, 2), (5.3, 3.3, 3)):
        p = [(x0, .4), (x0+.05, h*.45), (x0-.10, h*.7)]
        r.put(sausage('Void', [(a, b, -6.08) for a, b in p], [.20, .14, .09], ink, 8, 8), 'Second')
        w = random.Random(seed)
        for i in range(7):
            a = w.uniform(.35, 2.8); l = h*w.uniform(.22, .40); b0 = (x0+.02, h*w.uniform(.42, .68))
            mid = (b0[0]+l*.55*cos(a)+.1, b0[1]+l*.5*sin(a)); end = (b0[0]+l*cos(a)+.12*w.uniform(-1, 1), b0[1]+l*sin(a)*.8)
            r.put(sausage('Void', [(*b0, -6.08), (*mid, -6.08), (*end, -6.08)], [.07, .045, .015], ink, 6, 7), 'Second')
    big = [(-.9+.62*cos(a), 5.0+.62*sin(a)) for a in np.linspace(0, tau, 30)[:-1]]
    r.put(plate('Glow', big, .03, '#fff2c0').move(0, 0, -6.28), 'Second')
    for i, (x, y) in enumerate(((-.2, 4.7), (.5, 5.3), (1.0, 4.8))):
        r.put(sausage('Void', [(x-.26, y+.10, -6.1), (x-.10, y+.13, -6.1), (x, y, -6.1), (x+.10, y+.13, -6.1), (x+.26, y+.10, -6.1)], [.01, .035, .04, .035, .01], ink, 6), 'Second')
    # Lamps along the front of the stage, and behind them the audience.
    for i in range(11):
        x = (i-5)*.98
        r.put(turned_('Gilt', [(.24, 0), (.26, .10), (.17, .24), (0, .30)], GOLD, 16, 8, ).size(1, 1, .8).move(x, 0, 12.9)); r.put(ball('Glow', .13, .13, .10, '#ffe2a0', 12, 7).move(x, .13, 12.72))
    r.put(bun('Gloss', 13, .55, .5, HOT, .6, 6).move(0, -.18, 13.15))
    for k in range(4):
        with coarse(.62):
            r.put(seat_row(13, RED).move(0, -.45+.55*k, 14.8+1.35*k))
            for i in range(13):
                if (i*7+k*3) % 5 < 3:
                    r.put(guest((i+k) % 3, SWEETS[(i*3+k) % 6], i+k*13).size(1.05).move((i-6)*.92, .48+.55*k, 14.55+1.35*k))
        r.put(bun('Wood', 13, .55, 1.4, DEEP, .3, 4).move(0, -.45+.55*(k-.5), 15.0+1.35*k))
    r.put(grid('Gloss', lambda u, v: (-6.7+13.4*u, -.4+7.2*v, 20.4), 12, 6, two('#5a1040', '#a02a5a', 0, 6)).flip()); r.put(grid('Gloss', lambda u, v: (-6.7+13.4*u, 6.45+.9*sin(pi*u), -3+23.5*v), 12, 12, '#7a1a50').flip())
    r.put(ring('Gilt', 1.15, .07, GOLD, 32, 8).move(0, 5.2, 6.5)); r.put(ring('Gilt', .62, .06, GOLD, 24, 8).move(0, 5.7, 6.5)); r.put(sausage('Gilt', [(0, 7.2, 6.5), (0, 5.0, 6.5)], .05, GOLD, 8))
    for i in range(12):
        a = tau*i/12
        r.put(ball('Glow', .085, .13, .085, '#ffe2a0', 9, 7).move(1.15*cos(a), 5.40, 6.5+1.15*sin(a)))
        if i % 2 == 0:
            r.put(sausage('Gilt', [(1.15*cos(a), 5.2, 6.5+1.15*sin(a)), (.62*cos(a), 5.7, 6.5+.62*sin(a)), (0, 6.3, 6.5)], .022, GOLD, 6))
    r.write('fair/theatre.glb', reach=1.2, samples=32, no_bake=('Glow', 'Distant', 'Void'))


# --- The hall of mirrors ---------------------------------------------------------------------------------------------

# Where the mirrors stand: x, z, turn, width, height, and which outline. mirrors.gd puts the glass in.
PANES = [(0, -4.3, 0, 2.5, 4.3, 0), (-3.1, -3.6, .42, 2.0, 3.6, 1), (3.1, -3.6, -.42, 2.0, 3.6, 1), (-5.6, -1.5, .90, 2.2, 3.9, 0), (5.6, -1.5, -.90, 2.2, 3.9, 0), (-6.8, 1.7, 1.30, 2.0, 3.5, 2), (6.8, 1.7, -1.30, 2.0, 3.5, 2),
         (-7.1, 5.0, 1.57, 2.2, 3.9, 0), (7.1, 5.0, -1.57, 2.2, 3.9, 0), (-6.6, 8.4, 1.95, 2.0, 3.5, 1), (6.6, 8.4, -1.95, 2.0, 3.5, 1), (-4.9, 11.3, 2.45, 2.2, 3.9, 0), (4.9, 11.3, -2.45, 2.2, 3.9, 0), (-1.75, 12.9, 2.95, 1.9, 3.5, 2), (1.75, 12.9, -2.95, 1.9, 3.5, 2)]


def outline(w, h, kind, n=26):
    """The line of a mirror, from its foot up and around: an arch, an egg, or a soft wave."""
    if kind == 0:
        k = w/2
        return [(-k, 0)]+[(-k*cos(a), h-k+k*sin(a)) for a in np.linspace(0, pi, n)]+[(k, 0)]
    if kind == 1:
        return [(w/2*sin(a)*(1+.12*cos(a)), h/2-h/2*cos(a)) for a in np.linspace(tau, 0, n*2)[:-1]]
    return [(-w/2*(1+.16*sin(tau*1.5*t)), h*t*.93) for t in np.linspace(0, 1, n)]+[(-w/2*(1+.16*sin(tau*1.5))*cos(a), h*.93+h*.07*sin(a)) for a in np.linspace(.2, pi-.2, 8)]+[(w/2*(1+.16*sin(tau*1.5*t)), h*t*.93) for t in np.linspace(1, 0, n)]


def frame(w, h, kind, tone, seed=0):
    o = Shape()
    p = [(x, y, 0) for x, y in outline(w, h, kind)]
    o += tube('Gilt', p, .135, tone, 10, True)
    s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(np.array(p), axis=0), axis=1))])
    n = max(6, int(s[-1]/.62))
    for i in range(n):
        t = s[-1]*(i+.5)/n
        x, y = np.interp(t, s, [q[0] for q in p]), np.interp(t, s, [q[1] for q in p])
        o += ball('Gloss', .085, .085, .07, SWEETS[(i+seed) % 6], 10, 7).move(x, y, .13)
    if kind != 1:
        o += (star(.34, .24, tone, 'Gilt') if seed % 2 else gumdrop(.26, HOT)).move(0, h+.16, .05)
    o += bun('Gloss', w*1.14, .30, .62, BERRY, .8, 6).move(0, .0, 0)
    return o


def neon(path, colour, r=.045, closed=False):
    return tube('Glow', path, r, colour, 7, True) if closed else sausage('Glow', path, r, colour, 7)


def cabinet(a, b, seed=0):
    """An arcade machine. It faces +Z."""
    q = random.Random(seed)
    side = [(-.42, 0), (.42, 0), (.42, .92), (.62, 1.02), (.56, 1.16), (.20, 1.30), (.08, 1.92), (.40, 2.02), (.36, 2.36), (-.42, 2.36)]
    o = Shape()
    for s in (-1, 1):
        o += plate('Gloss', side, .10, two(mix(a, PLUM, .5), a, 0, 2.2), .015, .03).turn(y=-pi/2).move(s*.50+.05, 0, 0)
        o += tube('Glow', [(s*.56, y, z) for z, y in side[2:]], .022, b, 5)
    o += bun('Gloss', .92, .95, .74, mix(a, PLUM, .55), .2, 5).move(0, .48, 0)+bun('Gloss', .92, 1.3, .30, PLUM, .2, 5).move(0, 1.60, -.24)
    o += grid('Gloss', lambda u, v: ((u-.5)*.92, 1.02+.14*v, .62-.42*v), 2, 1, mix(a, '#ffffff', .1))
    o += grid('Glow', lambda u, v: ((u-.5)*.78, 1.32+.56*v, .19-.11*v), 1, 1, mix(b, '#1a1050', .45))
    for i in range(3):
        o += ball('Glow', .045, .03, .045, SWEETS[(i+seed) % 6], 9, 6).move(.10+.13*i, 1.10, .47)
    o += pill('Gloss', .022, .14, CREAM, 6).move(-.25, 1.08, .47)+ball('Gloss', .055, .055, .055, RED, 10, 7).move(-.25, 1.24, .47)
    # A little monster on the screen.
    rows = ('..#..#..', '.######.', '##.##.##', '########', '.#.##.#.', '#......#')
    for y, line in enumerate(rows):
        for x, on in enumerate(line):
            if on == '#':
                o += bun('Glow', .060, .055, .02, b, .3, 4).move((x-3.5)*.066, 1.74-.062*y, .13+.0122*y)
    o += bun('Glow', .80, .20, .06, b, .6, 5).move(0, 2.20, .40)
    return o


def mirrors():
    r = Room('Mirrors')
    r.node('First'); r.node('Second'); r.node('Star', (0, 4.7, 5.0))
    for i, (x, z, turn, w, h, kind) in enumerate(PANES):
        with coarse(.9):
            r.put(frame(w, h, kind, (GOLD, '#ffb0d8', '#a8e8ff')[i % 3] if i else GOLD, i).turn(y=turn).move(x, .14, z), 'First')
    # Pillars with rhombs between the mirrors, and a round wall with stars behind them.
    walls = []
    for a in np.linspace(-pi, pi, 33)[:-1]:
        walls.append((9.4*sin(a), 4.6-10.2*cos(a)))
    r.put(grid('Gloss', lambda u, v: (9.4*sin(tau*u), -.1+6.6*v, 4.6-10.2*cos(tau*u)), 64, 6, two('#2a1a7a', '#7a4ae0', 0, 6.), True).flip())
    r.put(grid('Gloss', lambda u, v: (9.4*sin(tau*u)*(1-v), 6.5+1.6*sin(pi/2*v), 4.6-10.2*cos(tau*u)*(1-v)), 48, 6, two('#5a34c0', '#1a1050', 6.4, 8.), True).flip())
    for i in range(16):
        a = tau*(i+.5)/16
        x, z = 8.9*sin(a), 4.6-9.7*cos(a)
        r.put((cane([(0, 0, 0), (0, 6.3, 0)], .24, (CREAM, LILAC), 6, 1.8)+turned_('Gilt', [(0, 0), (.42, 0), (.40, .16), (.27, .34), (0, .36)], GOLD, 18, 8)+turned_('Gilt', [(0, 5.95), (.28, 5.95), (.42, 6.15), (.42, 6.35), (0, 6.4)], GOLD, 18, 8)).move(x, 0, z))
    q = random.Random(12)
    for i in range(40):
        a, y = q.uniform(0, tau), q.uniform(4.3, 6.2)
        r.put(star(q.uniform(.08, .16), .05, '#ffe89a', 'Glow').turn(y=-a).move(9.25*sin(a), y, 4.6-10.05*cos(a)))
    # Glass drops hang from the ceiling, and a star that turns.
    for i in range(26):
        a, d = i*2.4, 1.2+.24*i
        x, z = d*sin(a), 4.8+d*cos(a)*.95
        if abs(x) < 8 and -4 < z < 13:
            y = 5.0+.8*q.random()
            r.put(tube('Gilt', [(x, 7.6, z), (x, y+.2, z)], .010, GOLD, 4)); r.put(turned_('Crystal', [(0, .22), (.07, .12), (.13, -.06), (.09, -.18), (0, -.24)][::-1], ('#a8e8ff', '#ffb0e8', '#d0b8ff')[i % 3], 8, 6).move(x, y, z))
    r.put(star(.70, .46, GOLD, 'Gilt'), 'Star')
    for i in range(5):
        a = pi/2+tau*i/5
        r.put(ball('Glow', .09, .09, .09, '#ffe2a0', 10, 7).move(.95*cos(a), .95*sin(a), 0), 'Star')
    # Little mirrors on feet between you and the wall.
    for x, z, t, k in ((-3.9, .4, .7, 1.25), (3.9, .2, -.7, 1.35)):
        r.put((ring('Gilt', .52, .085, GOLD, 30, 9).turn(x=pi/2).move(0, 1.25, 0)+pill('Gilt', .05, .72, GOLD, 8)+turned_('Gloss', [(0, 0), (.34, 0), (.30, .08), (.10, .16), (0, .18)], HOT, 18, 8)).size(k).turn(y=t).move(x, 0, z), 'First')
    # The other look: an arcade in the dark, machines along the wall and signs of neon over them.
    B = (('#2a1a8a', '#3affe0'), ('#8a1a6a', '#ff5ad0'), ('#1a4a9a', '#ffe04a'), ('#5a1aa0', '#7affff'), ('#a02a4a', '#ffa03a'))
    for i in range(14):
        a = tau*(i+.5)/14
        x, z = 6.6*sin(a), 4.6-7.6*cos(a)
        with coarse(.8):
            r.put(cabinet(*B[i % 5], i).size(1.22).turn(y=-a).move(x, 0, z), 'Second')
    signs = []
    heart = [(.62*16*sin(t)**3/16, .62*(13*cos(t)-5*cos(2*t)-2*cos(3*t)-cos(4*t))/16, 0) for t in np.linspace(0, tau, 34)[:-1]]
    bolt = [(.18, .75, 0), (-.34, -.05, 0), (.02, -.05, 0), (-.20, -.78, 0), (.38, .12, 0), (.02, .12, 0)]
    round_star = [(x, y, 0) for x, y in star_(.72)]
    eye = [(1.0*cos(t), .46*sin(t)*abs(sin(t))**.25, 0) for t in np.linspace(0, tau, 34)[:-1]]
    for a, y, line, c, k in ((0, 4.6, eye, '#ff4ad0', 1.5), (.62, 4.2, heart, '#ff5a6a', 1.1), (-.62, 4.2, round_star, '#ffe04a', 1.1), (1.3, 4.3, bolt, '#3affe0', 1.1), (-1.3, 4.3, heart, '#3ad0ff', 1.1), (2.0, 4.2, round_star, '#ff5ad0', 1.0), (-2.0, 4.2, bolt, '#ffa03a', 1.1), (2.7, 4.3, eye, '#7affa0', 1.1), (-2.7, 4.3, round_star, '#7a8aff', 1.)):
        o = neon(line, c, .042, True)+neon([(x*1.22, y_*1.22, 0) for x, y_, _ in line], mix(c, '#5a2aff', .45), .028, True)
        if line is eye:
            o += neon([(.30*cos(t), .30*sin(t), 0) for t in np.linspace(0, tau, 22)[:-1]], '#ffe04a', .040, True)+neon([(0, .20, 0), (0, -.20, 0)], '#ffffff', .05)
        r.put(o.size(k).turn(y=-a).move(8.7*sin(a), y, 4.6-9.5*cos(a)), 'Second')
    for y, c in ((3.2, '#ff3ac0'), (3.32, '#3ad8ff')):
        r.put(neon([(9.2*sin(t), y, 4.6-10.0*cos(t)) for t in np.linspace(0, tau, 64)[:-1]], c, .032, True), 'Second')
    r.write('fair/mirrors.glb', reach=1.2, samples=32, no_bake=('Glow', 'Distant', 'Crystal'))



# --- The Sawdust Ring ------------------------------------------------------------------------------------------------

def podium(r, h, a, b):
    """What an elephant would stand on."""
    o = turned_('Gloss', [(0, 0), (r, 0), (r*.98, h*.10), (r*.80, h*.92), (r*.84, h), (0, h)], a, 24, 12)
    for i in range(8):
        o += star(r*.20, .07, b, 'Gloss').turn(x=-.16).move(0, h*.52, r*.90).turn(y=tau*i/8)
    return o+ring('Gilt', r*.86, .06, GOLD, 26, 8).move(0, h*.97, 0)+ring('Gilt', r*1.0, .07, GOLD, 26, 8).move(0, .05, 0)


def cannon():
    """The one it borrowed for the ball."""
    o = turned_('Gloss', [(0, -.55), (.34, -.50), (.42, -.10), (.34, .70), (.30, 1.20), (.40, 1.30), (.38, 1.42), (.26, 1.42), (.24, .9)], RED, 22, 22).turn(x=1.05)
    for y, r in ((-.10, .43), (.45, .385), (1.0, .345)):
        o += ring('Gilt', r, .05, GOLD, 22, 8).move(0, y, 0).turn(x=1.05)
    for s in (-1, 1):
        w = ring('Gloss', .46, .09, TEAL, 24, 8).turn(z=pi/2)+ball('Gilt', .12, .12, .12, GOLD, 10, 7)
        for i in range(6):
            w += bun('Gloss', .06, .86, .07, CREAM, .6, 4).turn(x=pi*i/6)
        o += w.move(s*.50, -.10, 0)
    return o


def sawdust():
    r = Room('SawdustRing')
    r.node('Wheel', (12.5, 6.8, -19.))
    MID, R = 4.7, 6.7
    around = lambda a, d, y=0.: (d*sin(a), y, MID-d*cos(a))
    # The kerb: fat blocks, red and white by turns, with an opening where the tent stands and one behind you.
    n = 34
    for i in range(n):
        a = tau*(i+.5)/n
        if abs(a-pi) < .30:
            continue
        o = bun('Gloss', 1.12, .52, .50, (RED, CREAM)[i % 2], .6, 6)
        if i % 2 == 0:
            o += star(.16, .08, GOLD, 'Gilt').move(0, 0, .26)
        r.put(o.turn(y=-a).move(*around(a, R, .20)))
    # Rows of seats with guests in them, on both sides and in a bow.
    q = random.Random(17)
    crowd = [r.node('Crowd%d' % k, (0, 0, 0)) for k in range(4)]
    for k in range(4):
        d, y = R+1.25+1.0*k, .10+.52*k
        for s in (-1, 1):
            arc = [s*(.62+1.75*t) for t in np.linspace(0, 1, 26)]
            r.put(sausage('Wood', [around(a, d, y) for a in arc], .15, ('#ff8a5a', '#ffb07a')[k % 2], 8)); r.put(grid('Wood', lambda u, v: around(s*(.62+1.75*u), d+.12+.86*v, y-.10), 22, 1, '#8a3a6a'))
            r.put(grid('Cloth', lambda u, v: around(s*(.62+1.75*u), d-.10, y-.62+.60*v), 22, 1, (BERRY, HOT)[k % 2]))
            m = 11+k
            for i in range(m):
                if q.random() < .74:
                    a = s*(.68+1.62*(i+.5)/m)
                    with coarse(.50):
                        r.put(guest(q.randrange(3), SWEETS[q.randrange(6)], i+k*20+(s > 0)*200).size(q.uniform(.92, 1.12)).turn(y=pi-a).move(*around(a, d+.05, y+.38)), crowd[(i+k) % 4])
    # Four masts with lamps, and strings of flags and bulbs between them.
    masts = [around(a, R+.55, 5.6) for a in (-.52, .52, 2.45, -2.45)]
    for x, y, z in masts:
        r.put(cane([(x, 0, z), (x, y+.2, z)], .15, (CREAM, HOT), 4, 2.6)); r.put(turned_('Gloss', [(0, 0), (.46, 0), (.40, .20), (.20, .42), (0, .44)], GRAPE, 18, 9).move(x, 0, z)); r.put(ball('Gilt', .20, .20, .20, GOLD, 14, 9).move(x, y+.35, z))
        # A search light on every mast, looking at the ring.
        d = np.array([-x, -3.6, MID-z]); d /= np.linalg.norm(d)
        r.put((turned_('Gloss', [(0, -.38), (.24, -.34), (.34, 0), (.40, .34), (.33, .34)], '#3a2a8a', 18, 12).turn(x=pi/2)+ball('Glow', .33, .33, .05, '#fff0b8', 18, 6).move(0, 0, .30)).aim((x*.96, y-.55, z), d, (0, 1, 0)))
    for i, (a, b) in enumerate(((0, 3), (1, 2), (0, 1), (3, 2), (0, 2), (1, 3))):
        line = hang(masts[a], masts[b], .9 if i < 4 else 1.4, 18)
        if i < 4:
            r.put(bulbs(line, 20, .075, ('#ffe2a0', '#ff9ad0', '#9ae8ff')))
        else:
            r.put(tube('Gloss', line, .012, '#3a2050', 5))
            for j in range(16):
                p = np.array(line[0])*0; t = (j+.5)/16*(len(line)-1); k = int(t); p = np.array(line[k])+(np.array(line[k+1])-np.array(line[k]))*(t-k)
                w = np.array(line[k+1])-np.array(line[k]); w /= np.linalg.norm(w)
                tri = [p-w*.17, p+w*.17, p-np.array([0, .42, 0])]
                r.put(make('Cloth', tri, [(0, 1, 2)], SWEETS[(j+i) % 6], False))
    # Things that lie around in a circus.
    r.put(podium(.80, .75, BERRY, LEMON).move(-4.6, 0, 1.0)); r.put(podium(.62, .55, HOT, CREAM).move(-4.4, 0, -.7)); r.put(swirl(.50, 1.0, (RED, CREAM), 12, .9, 8).turn(x=.4, y=.3).move(-4.6, 1.24, 1.0))
    r.put(cannon().turn(y=-.95).move(4.7, .55, .4))
    for i, (x, z, t) in enumerate(((4.9, 2.6, .25), (-5.0, 3.3, -.22))):
        for k in range(2):
            r.put(tube('Gloss', [(.62*cos(w), .62*sin(w), 0) for w in np.linspace(0, tau, 31)[:-1]], .055, (LEMON, HOT, SKY, MINT)[i*2+k], 8, True).turn(x=-.22+.1*k, y=1.3*(1 if x < 0 else -1)+t*k).move(x+.10*k, .62, z+.12*k))
    # The fair behind it.
    with coarse(.75):
        for x, z, k, h, c in ((-10., -13., 3.2, 6.4, (TEAL, CREAM)), (4.5, -15.5, 3.0, 6.2, (HOT, CREAM)), (-3.0, -17., 3.4, 7.2, (BERRY, LEMON)), (17., -7., 3.2, 6.6, (BERRY, CREAM)), (-18., -4., 3.2, 6.6, (HOT, LEMON)), (0., 21., 3.4, 7., (TEAL, CREAM)), (-12., 18., 3., 6.4, (RED, CREAM)), (12., 18., 3., 6.4, (HOT, CREAM))):
            r.put(tent(k, h, c, 14, z < 5).move(x, -.3, z))
        r.put(ferris(5.4), 'Wheel')
        for i in range(12):
            a = tau*i/12
            g = 'Gondola%d' % i
            r.node(g, (5.4*cos(a), 5.4*sin(a), 0), 'Wheel'); r.put(gondola(SWEETS[i % 6]), g)
        for s in (-1, 1):
            r.put(sausage('Gloss', [(12.5, 6.8, -19.6), (12.5+s*3.0, -.8, -19.8)], .20, LILAC, 8))
        for i in range(12):
            a = tau*(i+.5)/12
            x, _, z = around(a, 13.4)
            r.put(lamp_post(3.6, (CREAM, HOT)).turn(y=-a+(pi if sin(a) > 0 else 0)).move(x, -.2, z))
    hills(r, ((31, 13, 11., 6.0, '#3a2a9a', '#6a4ad8'), (47, 14, 17., 11., '#4a34b0', '#8a64e8')), 21, lift=-2.2, trees=1)
    r.write('fair/sawdust_ring.glb', reach=1.2, samples=32, no_bake=('Glow', 'Distant'))


# --- The Grand Stage -------------------------------------------------------------------------------------------------

def mask(r, glad, tone):
    """One of the two faces that hang over every stage."""
    o = grid('Gloss', lambda u, v: (r*(2*u-1)*(1-.40*v**2.4), r*(.92-1.95*v), r*.42*(1-(2*u-1)**2)**.7), 18, 16, two(mix(tone, PLUM, .25), tone, -r, r))
    for k in (-1, 1):
        o += sausage('Void', [(k*r*.20, r*.18, r*.40), (k*r*.42, r*(.30 if glad else .06), r*.36), (k*r*.64, r*.16, r*.25)], r*.095, '#1a0a3a', 8, 8)
    b = -1 if glad else 1
    return o+sausage('Void', [(-r*.42, -r*(.34 if glad else .62), r*.32), (0, -r*(.62 if glad else .36), r*.42), (r*.42, -r*(.34 if glad else .62), r*.32)], r*.085, '#1a0a3a', 8, 10)


def grand():
    r = Room('GrandStage')
    r.node('Moon', (0, 0, 0)); r.node('Clouds', (0, 0, 0)); r.node('Light', (0, 6.2, 5.6))
    NAVY, ROYAL, SEAT = '#1a1470', '#3a3ae0', '#2a4af0'
    # The floor's edge toward the audience, and the arch around the stage.
    for s in (-1, 1):
        r.put(cane([(s*5.0, 0, -2.0), (s*5.0, 6.0, -2.0)], .46, (GOLD, '#fff0c0', ROYAL), 6, 1.5)); r.put(bun('Gloss', 1.5, .80, 1.4, ROYAL, .5, 6).move(s*5.0, .30, -2.0)); r.put(ring('Gilt', .52, .13, GOLD, 26, 9).move(s*5.0, .78, -2.0)); r.put(ring('Gilt', .52, .13, GOLD, 26, 9).move(s*5.0, 5.8, -2.0)); r.put(bun('Gloss', 1.5, .60, 1.4, ROYAL, .5, 6).move(s*5.0, 6.2, -2.0))
        c = drape(3.1, 6.4, 6, NAVY, ROYAL, .20, .9, 4+s)
        r.put((c if s < 0 else c.size(-1, 1, 1)).move(s*5.1, 0, -2.5)); r.put(ring('Gilt', .42, .09, GOLD, 22, 8).turn(x=.2, z=s*.35).move(s*4.6, 2.3, -2.45))
        r.put(drape(2.4, 7.6, 5, NAVY, mix(ROYAL, NAVY, .4), .14, 0., 9).size(s, 1, 1).move(s*5.6, -.1, -2.3))
        # Three rows of boxes on both sides, one over the other.
        for k, y in enumerate((1.9, 4.5)):
            for z in (.9, 4.0, 7.1, 10.2):
                with coarse(.72):
                    o = grid('Gloss', lambda u, v: (1.30*cos(pi*u), -.80+.80*v+.10*sin(pi*v), .50*sin(pi*u)), lod(18, 8), 4, two(mix(ROYAL, NAVY, .5), ROYAL, -.8, 0))+tube('Gilt', [(1.33*cos(pi*t), .04, .53*sin(pi*t)) for t in np.linspace(0, 1, 16)], .075, GOLD, 8)
                    o += grid('Cloth', lambda u, v: ((u-.5)*2.6, 2.1*v, -.02), 2, 2, '#120a3a')+swag(2.6, .50, NAVY, SEAT, .16).move(0, 2.15, .10)+ball('Glow', .13, .15, .13, '#ffd890', 12, 8).move(0, -.42, .56)
                    for e in (-1, 1):
                        o += drape(.60, 2.1, 2, NAVY, SEAT, .07, .8, 5).size(-e, 1, 1).move(e*1.30, 0, .10)
                    for g in range(2):
                        o += guest((g+int(z)+k) % 3, SWEETS[(g*2+int(z)+(s > 0)+k*3) % 6], g).turn(y=pi).move(-.42+.84*g, .10, .16)
                    r.put(o.turn(y=-s*pi/2).move(s*7.35, y, z))
        wall = grid('Gloss', lambda u, v: (s*7.4, -.1+8.0*v, -3.0+24.5*u), 30, 8, two('#2a1a90', '#5a4af0', 0, 7.))
        r.put(wall if s < 0 else wall.flip())
        for i in range(8):
            r.put(bun('Gilt', .22, 7.8, .28, two('#b8701a', GOLD, 0, 5.), .6, 4).move(s*7.28, 3.8, -.7+3.1*i))
        r.put(bun('Wood', .30, .70, 24., '#3a1a5a', .5, 5).move(s*7.3, .28, 9.))
    top = [(5.0*cos(t), 6.4+1.25*sin(t), -2.0) for t in np.linspace(0, pi, 30)]
    r.put(sausage('Gilt', top, .44, GOLD, 14))
    for i in range(15):
        t = pi*(i+.5)/15
        r.put(ball('Glow', .12, .12, .10, '#fff0c0', 12, 7).move(5.0*cos(t), 6.4+1.25*sin(t), -1.52))
    r.put(mask(.80, True, '#ffe2a0').turn(z=.16).move(-.72, 7.35, -1.35)); r.put(mask(.80, False, '#b8c8ff').turn(z=-.16).move(.78, 7.20, -1.45))
    for i in range(6):
        r.put(swag(2.0, 1.15, NAVY, ROYAL, .36).move((i-2.5)*1.72, 6.75-.12*abs(i-2.5), -2.35))
    # A paper moon behind him, clouds on strings, and a town of painted boards that he stands behind.
    r.put(grid('Wood', lambda u, v: (-8+16*u, -.2+9*v, -8.6+1.8*(2*u-1)**2), 16, 8, lambda v: mix(mix('#5a3af0', '#2a1aa0', ease(.5, 3.6, v[:, 1])), '#0c0650', ease(3., 7.6, v[:, 1]))))
    q = random.Random(6)
    for i in range(26):
        x, y = q.uniform(-6, 6), q.uniform(2.6, 7.6)
        if math.hypot(x, y-4.1) > 2.7:
            r.put(star(q.uniform(.08, .20), .06, '#ffe89a', 'Glow').move(x, y, -8.4+1.8*(x/8)**2))
    m = ball("Glow", 2.15, 2.15, .20, two("#d8b0ff", "#fff4d0", -1.8, 1.4), 28, 48)
    for x, y, k in ((-.9, .7, .34), (.8, -.5, .42), (.95, .95, .22), (-.6, -.95, .26), (-1.45, -.2, .20)):
        m += ball('Gloss', k, k, .06, '#e0b8e8', 20, 6).move(x, y, .17)
    r.put(m.move(0, 4.1, -7.2)+sausage('Gloss', [(-.8, 6.0, -7.25), (-.8, 9, -7.25)], .02, CREAM, 5)+sausage('Gloss', [(.8, 6.0, -7.25), (.8, 9, -7.25)], .02, CREAM, 5), 'Moon')
    for x, y, z, w in ((-3.6, 4.9, -6.2, 2.0), (3.7, 5.3, -6.0, 2.2), (-2.9, 2.9, -6.5, 1.5), (3.2, 2.7, -6.4, 1.6)):
        r.put(cloud_board(w, '#e8e0ff', '#a08af0').move(x, y, z)+sausage('Gloss', [(x-.3*w, y+.1, z-.04), (x-.3*w, 9, z-.04)], .012, CREAM, 4)+sausage('Gloss', [(x+.3*w, y+.1, z-.04), (x+.3*w, 9, z-.04)], .012, CREAM, 4), 'Clouds')
    r.put(wave_board(11.5, 2.2, '#2a1a8a', '#5a4ae0', 5, .12).move(0, 1.25, -4.0))
    x = -4.6
    k = 0
    while x < 4.6:
        w, h = q.uniform(.62, .98), q.uniform(.62, 1.02)
        c = ('#ff7ab8', '#ffb45a', '#7ae0d8', '#a88aff', '#ff8a6a')[k % 5]
        roof = [(-w*.56, h), (0, h+w*.62), (w*.56, h)] if k % 3 else [(-w*.5, h), (-w*.5, h+.16), (-w*.3, h+.16), (-w*.3, h+.05), (-w*.1, h+.05), (-w*.1, h+.16), (w*.1, h+.16), (w*.1, h+.05), (w*.3, h+.05), (w*.3, h+.16), (w*.5, h+.16), (w*.5, h)]
        o = plate('Wood', [(-w/2, 0), (w/2, 0), (w/2, h), (-w/2, h)], .10, two(mix(c, PLUM, .4), c, 0, h*.7), .02, .03)+plate('Wood', roof, .12, mix(c, PLUM, .55), .02, .02)
        for a in (-1, 1):
            o += bun('Glow', w*.20, w*.26, .05, '#ffe08a', .5, 4).move(a*w*.22, h*.60, .12)
        o += bun('Wood', w*.24, h*.36, .05, PLUM, .5, 4).move(0, h*.17, .12)
        r.put(o.move(x+w/2, -.02, -1.55-.05*(k % 2)))
        x += w*.96; k += 1
    r.put(bun('Wood', 9.6, .22, .30, '#3a1a5a', .5, 5).move(0, .04, -1.42))
    # The chandelier.
    for rad, y, n in ((1.45, -.9, 14), (.95, -.45, 10), (.50, 0, 6)):
        r.put(ring('Gilt', rad, .075, GOLD, 34, 8).move(0, y, 0), 'Light')
        for i in range(n):
            a = tau*i/n
            r.put(pill('Gloss', .035, .22, CREAM, 8).move(rad*cos(a), y+.05, rad*sin(a))+ball('Glow', .065, .11, .065, '#ffe2a0', 9, 7).move(rad*cos(a), y+.36, rad*sin(a)), 'Light')
            r.put(turned_('Crystal', [(0, .12), (.05, .04), (.07, -.06), (0, -.18)][::-1], '#c8e0ff', 7, 5).move(rad*cos(a+.2), y-.20, rad*sin(a+.2)), 'Light')
    r.put(sausage('Gilt', [(0, 2.0, 0), (0, -1.0, 0)], .06, GOLD, 8)+ball('Crystal', .22, .26, .22, '#e0ecff', 16, 10).move(0, -1.35, 0), 'Light')
    # Lamps along the edge, the audience, and the roof.
    for i in range(12):
        x = (i-5.5)*1.02
        r.put(turned_('Gilt', [(.24, 0), (.26, .10), (.17, .24), (0, .30)], GOLD, 16, 8).size(1, 1, .8).move(x, 0, 13.1)); r.put(ball('Glow', .13, .13, .10, '#ffe2a0', 12, 7).move(x, .13, 12.92))
    r.put(bun('Gloss', 14.6, .55, .5, ROYAL, .6, 6).move(0, -.18, 13.35))
    for k in range(4):
        with coarse(.62):
            r.put(seat_row(15, SEAT).move(0, -.45+.55*k, 15.0+1.35*k))
            for i in range(15):
                if (i*7+k*3) % 5 < 3:
                    r.put(guest((i+k) % 3, SWEETS[(i*3+k) % 6], i+k*13).size(1.05).move((i-7)*.92, .48+.55*k, 14.75+1.35*k))
        r.put(bun('Wood', 14.6, .55, 1.4, '#2a1450', .3, 4).move(0, -.45+.55*(k-.5), 15.2+1.35*k))
    r.put(grid('Gloss', lambda u, v: (-7.4+14.8*u, -.4+8.6*v, 21.2), 12, 6, two('#1a1070', '#4a3ad0', 0, 7)).flip()); r.put(grid('Gloss', lambda u, v: (-7.4+14.8*u, 7.85+1.2*sin(pi*u), -3+24.5*v), 14, 12, two('#2a1a90', '#6a5af0', 7.8, 9.)).flip())
    for i in range(40):
        x, z = q.uniform(-6.4, 6.4), q.uniform(-2., 20.)
        r.put(star(q.uniform(.08, .16), .05, '#ffe89a', 'Glow').turn(x=pi/2).move(x, 7.78+1.2*sin(pi*(x+7.4)/14.8), z))
    r.write('fair/grand_stage.glb', reach=1.2, samples=32, no_bake=('Glow', 'Distant', 'Void', 'Crystal'))
    facade()


def facade():
    """The front of a house, painted on boards. It stands on its lower edge, and there is one window in it that is really open."""
    r = Room('Facade')
    W, H, wx, wy, hy = 7.6, 4.75, .60, .70, 2.6
    c = '#ff8ac0'
    tone = two(mix(c, PLUM, .35), c, 0, 3.4)
    for x0, x1, y0, y1 in ((-W/2, -wx, 0, H), (wx, W/2, 0, H), (-wx, wx, 0, hy-wy), (-wx, wx, hy+wy, H)):
        r.put(box('Wood', x1-x0, y1-y0, .10, mix(c, PLUM, .2), .01).move((x0+x1)/2, (y0+y1)/2, 0))
        r.put(grid('Wood', lambda u, v: (x0+(x1-x0)*u, y0+(y1-y0)*v, .053), 3, max(2, int((y1-y0)*6)), tone))
    # Boards on the back.
    for i in range(9):
        x = -W/2+W*(i+.5)/9
        for y0, y1 in (((0, hy-wy), (hy+wy, H)) if abs(x) < wx+.42 else ((0, H),)):
            r.put(bun('Wood', W/9*.94, (y1-y0)*.99, .06, ('#e09a5a', '#c87a40')[i % 2], .4, 4).move(x, (y0+y1)/2, -.085))
    # The open window has a golden frame with lamps in it, so that you find it at once.
    for s in (-1, 1):
        r.put(bun('Gilt', .24, wy*2+.46, .30, GOLD, .5, 5).move(s*(wx+.09), hy, .05)); r.put(bun('Gilt', wx*2+.46, .24, .34, GOLD, .5, 5).move(0, hy+s*(wy+.09), .05))
        for k in range(5):
            r.put(ball('Glow', .062, .062, .05, '#fff0b0', 10, 6).move(s*(wx+.10), hy+(k-2)*.34, .22))
        for k in range(4):
            r.put(ball('Glow', .062, .062, .05, '#fff0b0', 10, 6).move((k-1.5)*.34, hy+s*(wy+.10), .24))
        r.put(bun('Gloss', .56, wy*2+.05, .08, TEAL, .4, 5).move(s*(wx+.54), hy, .09))
        for y in (-.4, -.13, .14, .41):
            r.put(bun('Gloss', .44, .13, .05, '#0a7a80', .6, 4).move(s*(wx+.54), hy+y, .14))
        # Everything else is only painted: flat, dark, and nobody at home.
        for x, y in ((2.62, 3.05), (2.62, 1.15)):
            r.put(bun('Gloss', 1.14, 1.24, .08, '#ffd8ea', .4, 5).move(s*x, y, .05)); r.put(bun('Wood', .94, 1.04, .07, two('#4a3ab0', '#7a6ae8', y-.5, y+.5), .4, 5).move(s*x, y, .08)); r.put(bun('Gloss', .08, 1.05, .11, '#ffd8ea', .5, 4).move(s*x, y, .09)); r.put(bun('Gloss', .95, .08, .11, '#ffd8ea', .5, 4).move(s*x, y, .09))
            r.put(bun('Gloss', 1.3, .15, .28, HOT, .6, 5).move(s*x, y-.68, .10))
            for k in range(5):
                r.put(ball('Gloss', .13, .11, .10, '#3ac87a', 9, 6).move(s*x+(k-2)*.24, y-.56, .16)+ball('Gloss', .075, .075, .06, (HOT, GOLD, CREAM)[k % 3], 9, 6).move(s*x+(k-2)*.24, y-.47, .23))
    r.put(bun('Gloss', 1.12, 1.50, .12, GRAPE, .3, 6).move(0, .75, .06)); r.put(ball('Gilt', .08, .08, .08, GOLD, 10, 7).move(.36, .72, .16))
    for i in range(11):
        r.put(ball('Gloss', .37, .30, .12, (RED, CREAM)[i % 2], 16, 8).move((i-5)*W/11, H+.02, .02))
    r.put(sausage('Gilt', [(-W/2, H-.24, .06), (W/2, H-.24, .06)], .09, GOLD, 8))
    # Small wheels.
    for x in (-3.2, -1.6, 1.6, 3.2):
        r.put(ring('Gloss', .13, .055, PLUM, 16, 7).turn(y=pi/2).move(x, .16, .16))
    r.write('fair/facade.glb', reach=.7, samples=32)


if __name__ == '__main__':
    (ART/'fair').mkdir(exist_ok=True)
    for name in sys.argv[1:] or ('candy', 'carousel', 'theatre', 'mirrors', 'sawdust', 'grand'):
        globals()[name]()
