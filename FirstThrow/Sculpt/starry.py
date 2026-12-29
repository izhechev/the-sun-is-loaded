# What the Last Sky is built from: clouds, paper boats, planets on strings, pipes, milk. The four rooms and the place of the last boss are at the end:
# `python3.13 starry.py [harbor] [planets] [works] [milky] [summit]`. Everything a room shows in one look only hangs on a node called First or Second.
from underworld import *
import fairground

INDIGO, HAZE, FOAM, PAPER, TIN, CARTON, MOONLIT = '#241a6e', '#7a6ae0', '#f4ecff', '#fdf6ea', '#a8b4f0', '#e6b06c', '#cfc8ff'


def star(finish, r, thick, colour):
    return fairground.star(r, thick, colour, finish)


def cloud(w, h, d, lo='#8a78e8', hi=FOAM, seed=0, n=7, finish='Petal', faces=700):
    """A heap of cushions, flat below."""
    q = random.Random(seed)
    spots = [(0, h*.34, 0, w*.24, h*.56, d*.42)]
    for i in range(n):
        t = (i+.5)/n*2-1
        k = 1-.60*abs(t)
        spots.append((t*w*.39, h*.20+h*.20*k*q.random(), q.uniform(-.22, .22)*d, w*.15*(.75+.55*k), h*(.26+.34*k), d*(.24+.18*k)))
    return blob(finish, spots, two(lo, hi, 0, h*.8), h*.16, max(w, h, d)/34, faces)


def bollard(h=.95, colour='#c8503a'):
    """A post to tie a ship to."""
    return turned_('Wood', [(0, 0), (.24, 0), (.20, .12), (.155, h*.55), (.17, h*.72), (.26, h*.80), (.27, h*.92), (.16, h*1.0), (0, h*1.02)], two('#5a2a4e', colour, 0, h*.9), 16, 18)+ring('Gilt', .175, .03, GOLD, 18, 6).move(0, h*.40, 0)


def paper_boat(k=1., stripe='#4a8af0'):
    """Folded out of a page that nobody wanted to read."""
    def rim(x):
        return np.array([x*1.30, .46+.30*abs(x)**2.2, .50*max(0., 1-abs(x)**1.7)])
    def side(s):
        def at(u, v):
            x = 2*u-1
            a = np.array([x*.70, 0, 0]); b = rim(x)*np.array([1, 1, s])
            return tuple(a+(b-a)*v)
        o = grid('Cloth', at, 22, 5, lambda v: mix(PAPER, stripe, ease(.30, .34, v[:, 1])*(1-ease(.40, .44, v[:, 1]))))
        return o if s > 0 else o.flip()
    o = side(1)+side(-1)
    p = [(-.66, .40, 0), (0, .36, .34), (.66, .40, 0), (0, .36, -.34), (0, 1.30, 0)]
    o += make('Cloth', p, [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)], two('#c8c4f0', '#ffffff', .3, 1.1), False)
    return o.size(k)


def carton_rocket(h=4.4, nose='#f0344a', fin='#1fb8b0'):
    """Three boxes, a lot of tape, and somebody who believed in it."""
    r = h*.155
    o = turned_('Cloth', [(r*.80, h*.13), (r*.98, h*.20), (r*1.04, h*.42), (r*.98, h*.64), (r*.86, h*.74)], two('#b87a44', CARTON, h*.1, h*.6), 26, 20)
    o += turned_('Gloss', [(r*.92, h*.73), (r*.86, h*.80), (r*.58, h*.91), (r*.20, h*.99), (0, h*1.005)], two(mix(nose, PLUM, .3), nose, h*.7, h*.9), 26, 14)
    o += ring('Gloss', r*.90, r*.09, CREAM, 28, 6).move(0, h*.735, 0)+ring('Gloss', r*.86, r*.10, TIN, 28, 6).move(0, h*.135, 0)
    for y in (.30, .52):
        o += ring('Gloss', r*1.035, r*.035, '#fff0c8', 28, 5, 2.4).move(0, h*y, 0)
    for i in range(3):
        a = tau*(i+.25)/3
        o += (bun('Cloth', r*1.05, h*.30, r*.18, two(mix(fin, PLUM, .35), fin, -h*.12, h*.12), .6, 6).turn(z=-.28)).move(r*1.30, h*.13, 0).turn(y=a)
    o += ring('Gilt', r*.40, r*.10, GOLD, 22, 7).turn(x=pi/2).move(0, h*.565, r*.96)+ball('Glow', r*.38, r*.38, r*.12, '#bff4ff', 18, 7).move(0, h*.565, r*.95)
    o += star('Gloss', r*.34, r*.12, LEMON).move(0, h*.38, r*1.04)
    # Its fire is made of paper, too.
    for i in range(7):
        a = tau*i/7
        o += plate('Cloth', [(-r*.20, 0), (r*.20, 0), (r*.10, -h*.075), (0, -h*.13), (-r*.10, -h*.075)], .03, ('#ffb02e', '#ff6a2a')[i % 2]).move(0, h*.13, r*.52).turn(y=a)
    return o


def scaffold(h, w=1.0, colour=RED):
    """A tower of rods, the kind that lets go at the last moment."""
    o = Shape()
    k = max(2, int(h/w))
    for sx in (-1, 1):
        for sz in (-1, 1):
            o += sausage('Gloss', [(sx*w/2, 0, sz*w/2), (sx*w*.40, h, sz*w*.40)], .055, colour, 7)
    for i in range(k):
        y0, y1 = h*i/k, h*(i+1)/k
        a, b = w/2*(1-.2*i/k), w/2*(1-.2*(i+1)/k)
        for s in (-1, 1):
            c = CREAM if i % 2 else colour
            o += sausage('Gloss', [(-a, y0, s*a), (b, y1, s*b)], .035, c, 6)+sausage('Gloss', [(s*a, y0, a), (s*b, y1, -b)], .035, c, 6)
            o += sausage('Gloss', [(-b, y1, s*b), (b, y1, s*b)], .035, c, 6)+sausage('Gloss', [(s*b, y1, -b), (s*b, y1, b)], .035, c, 6)
    return o+ball('Glow', .13, .13, .13, '#ff5a4a', 12, 8).move(0, h+.08, 0)


def lighthouse(h=8.4):
    """Red and white like a candy cane, and instead of a lamp it has a star."""
    def stripes(v):
        k = .5+.5*np.sign(np.sin(v[:, 1]/h*pi*6.6+.35*np.arctan2(v[:, 2], v[:, 0])))
        return mix(mix(RED, PLUM, .18), '#fff4ea', k)
    o = turned_('Gloss', [(0, 0), (1.52, 0), (1.42, h*.05), (1.12, h*.40), (.92, h*.74), (.90, h*.78), (0, h*.78)], stripes, 40, 60)
    o += turned_('Gloss', [(0, h*.76), (1.22, h*.765), (1.30, h*.785), (1.22, h*.805), (0, h*.81)], '#4a3ab8', 34, 12)
    for i in range(14):
        a = tau*i/14
        o += pill('Gilt', .035, h*.07, GOLD, 6).move(1.18*sin(a), h*.80, 1.18*cos(a))
    o += ring('Gilt', 1.18, .045, GOLD, 34, 6).move(0, h*.875, 0)
    o += turned_('Gloss', [(.62, h*.80), (.66, h*.82), (.60, h*.84)], '#4a3ab8', 24, 6)
    o += star('Glow', h*.125, h*.055, lambda v: mix('#ffffff', '#ffd23e', ease(0, h*.12, np.hypot(v[:, 0], v[:, 1])))).move(0, h*.945, 0)
    o += bun('Wood', .84, 1.45, .20, two('#3a1a5a', '#7a4ad0', -.6, .7), .5, 6).move(0, .70, 1.42)+ball('Gilt', .06, .06, .05, GOLD, 8, 6).move(.26, .72, 1.55)
    for y, x in ((.30, -.25), (.46, .18), (.61, -.12)):
        r = 1.45-.62*y
        o += ball('Glow', .20, .26, .06, '#ffe2a0', 14, 7).move(x*r, h*y, r*sqrt(1-x*x)-.10)+ring('Gloss', .23, .05, CREAM, 18, 6).turn(x=pi/2).size(1, 1.25, 1).move(x*r, h*y, r*sqrt(1-x*x)-.09)
    return o


def bolt(h):
    """Lightning out of a toy box."""
    p = [(.10, .5), (-.22, -.04), (-.03, -.02), (-.14, -.5), (.24, .10), (.05, .09), (.20, .5)]
    return plate('Glow', [(x*h, y*h) for x, y in reversed(p)], h*.10, lambda v: mix('#ffb01e', '#fff6b0', ease(-h*.5, h*.4, v[:, 1])))


def on_string(r_, shape, at, top=11., node=None):
    """Hangs something from far above, as if the whole sky was a mobile."""
    x, y, z = at
    r_.put(shape.move(x, y, z)+tube('Gloss', [(x, y, z), (x, top, z)], .012, '#e8e4ff', 4), node)


def crate(k, seed=0):
    o = bun('Wood', k, k, k, two('#7a4256', '#c8864e', -k/2, k/2), .14, 5, .02)
    for s in (-1, 1):
        o += bun('Wood', k*1.04, k*.13, k*1.04, '#e0a868', .4, 4).move(0, s*k*.44, 0)
    return (o+star('Gloss', k*.24, k*.06, ('#ffd23e', '#ff7ab8', '#7ae0ff')[seed % 3]).move(0, 0, k*.52)).turn(y=(seed*1.9) % .8-.4)


# --- The harbor ------------------------------------------------------------------------------------------------------

def harbor():
    r = Room('Harbor')
    r.node('First'); r.node('Second'); r.node('Boat', (-6.7, .1, -2.0)); r.node('Skiff', (7.3, .0, 5.6)); r.node('Lamp', (0, 0, -9.4))
    q = random.Random(3)
    # The sea of clouds. The pier stands in it on its posts.
    for i, (d, n, w, h) in enumerate(((8.6, 15, 5.2, 1.7), (14.5, 15, 8.4, 3.0), (24, 14, 15., 5.4))):
        for j in range(n):
            a = tau*(j+.5*(i % 2))/n+q.uniform(-.07, .07)
            x, z = d*1.0*sin(a), 4.6-d*1.12*cos(a)
            with coarse(.6 if i else .85):
                r.put(cloud(w*q.uniform(.85, 1.15), h*q.uniform(.8, 1.2), w*.62, ('#8a78e8', '#6a5ad0', '#4a3ab8')[i], (FOAM, '#d8ccff', '#9a8af0')[i], i*31+j, 6, 'Petal', (620, 480, 420)[i]).turn(y=-a).move(x, -1.7-.8*i, z))
    for s in (-1, 1):
        for j in range(8):
            z = -2.8+2.05*j
            r.put(bollard(1.02, ('#c8503a', '#e08a4a')[j % 2]).move(s*4.15, 0, z))
            if j:
                r.put(sausage('Cloth', hang((s*4.15, .84, z-2.05), (s*4.15, .84, z), .34, 12), .045, CREAM, 6))
            r.put(turned_('Wood', [(.20, -3.2), (.22, -1.), (.24, 0)], two('#2a1450', '#7a4256', -2., 0), 12, 8).move(s*4.45, -.1, z+.8))
        r.put(beam((s*4.42, -.12, -3.3), (s*4.42, -.12, 13.2), .30))
    r.put(beam((-4.5, -.12, -3.3), (4.5, -.12, -3.3), .30))
    for x, z, k, i in ((-3.35, -2.45, .82, 0), (-2.55, -2.75, .60, 1), (-3.20, -2.55, .52, 2)):
        r.put(crate(k, i).move(x, k/2+(.82 if i == 2 else 0), z))
    r.put(barrel(.40, .95, '#3a5ac8', '#7ab4ff').move(3.35, 0, -2.6)+barrel(.34, .80, '#c02a5a', '#ff7a9a').move(2.60, 0, -2.85))
    r.put(coil(.36, 4).move(3.3, 0, -1.65))
    r.put(paper_boat(2.05).turn(y=.55), 'Boat'); r.put(paper_boat(1.55, '#ff6a8a').turn(y=-1.0), 'Skiff')
    r.put(carton_rocket(5.0).move(6.35, -.15, -3.9)+scaffold(5.4, 1.15).move(8.1, -.4, -4.1)+turned_('Stone', [(0, -1.2), (1.7, -1.2), (1.75, -.1), (1.5, .06), (0, .06)], two('#4a3aa0', '#a89cf0', -1., 0), 26, 12).move(6.35, -.1, -3.9))
    r.put(sausage('Gloss', hang((7.75, 3.6, -4.0), (6.9, 3.3, -3.9), .25, 8), .05, CREAM, 6))
    r.put(turned_('Stone', [(0, -2.6), (3.1, -2.6), (2.7, -.9), (1.9, .05), (0, .1)], two('#3a2a90', '#9a8ae8', -2.4, 0), 26, 12).move(0, -.2, -9.4)); r.put(lighthouse(8.2).move(0, -.2, 0), 'Lamp')
    for i, (x, y, z, k, c) in enumerate(((-3.6, 5.2, -6.4, .42, '#ffe27a'), (3.0, 5.7, -5.8, .34, '#ffb0e0'), (-5.8, 4.2, -3.2, .30, '#a8ecff'), (5.2, 4.9, -7.4, .30, '#ffe27a'), (-2.2, 6.6, -8.4, .30, '#c8b8ff'), (-6.6, 4.6, 3.6, .36, '#ffe27a'), (6.6, 4.4, 2.4, .34, '#a8ecff'), (-5.4, 4.8, 9.6, .36, '#ffb0e0'), (5.6, 4.7, 10.4, .38, '#ffe27a'))):
        on_string(r, star('Glow', k, k*.5, c).turn(y=.3*sin(i*2.)), (x, y, z), node='First')
    # When there is a storm, the clouds come down to have a look.
    for i, (x, y, z, w) in enumerate(((-4.6, 5.6, -6.8, 4.6), (4.4, 6.0, -6.4, 4.2), (.2, 7.2, -8.4, 4.6), (-7.0, 5.0, 1.6, 4.2), (7.2, 5.2, 2.2, 4.2), (-6.0, 5.6, 9.4, 4.6), (6.2, 5.6, 10.2, 4.4))):
        r.put(cloud(w, w*.34, w*.5, '#2a2470', '#7a78c8', 70+i, 6, 'Petal', 520).move(x, y, z), 'Second')
        r.put(bolt(1.5).turn(z=.12*sin(i*2.4), y=.2).move(x+.5*sin(i*1.7), y-.85, z+.35), 'Second')
        for k in range(3):
            r.put(turned_('Gloss', [(0, .16), (.05, .06), (.075, -.02), (0, -.09)], '#8ac8ff', 8, 8).move(x-.9+.9*k+.3*sin(i), y-.5-.35*((i+k) % 3), z+.2), 'Second')
    r.write('sky/harbor.glb', reach=1.1, samples=32, no_bake=('Glow', 'Distant'))


def barrel(r, h, lo, hi):
    o = turned_('Wood', [(0, 0), (r*.82, 0), (r*.98, h*.28), (r*1.02, h*.5), (r*.98, h*.72), (r*.82, h), (0, h)], staves(lo, hi, 12), 24, 18)
    for y in (.16, .84):
        o += ring('Gilt', r*(.93 if y < .5 else .93), r*.06, GOLD, 24, 6).move(0, h*y, 0)
    return o


def coil(r, n):
    """A rope that somebody has put away properly."""
    return sausage('Cloth', [((r-.03*(i/12 % 2))*cos(tau*i/12), .05+.075*i/12, (r-.03*(i/12 % 2))*sin(tau*i/12)) for i in range(12*n)], .045, '#ffe8c0', 7)


# --- The planets -----------------------------------------------------------------------------------------------------

def banded(colours, r, wobble=.06, times=5):
    lo = [rgb(c) for c in colours]
    def fn(v):
        t = v[:, 1]/r+wobble*np.sin(times*np.arctan2(v[:, 2], v[:, 0])+v[:, 1]/r*4)
        k = (t+1.02)/2.04*len(lo)
        i = np.clip(np.floor(k).astype(int), 0, len(lo)-1); j = np.clip(i+1, 0, len(lo)-1)
        f = ease(.86, 1., k-i)[:, None]
        a = np.array(lo)
        return a[i]*(1-f)+a[j]*f
    return fn


def lands(sea, land, r, seed=0, much=.12):
    """Seas and continents, more or less where they belong."""
    q = random.Random(seed)
    w = [np.array([q.uniform(-2.6, 2.6) for _ in range(3)]) for _ in range(5)]; p = [q.uniform(0, 6) for _ in range(5)]
    def fn(v):
        n = sum(np.sin(v@k/r+b) for k, b in zip(w, p))/5
        return mix(sea, land, ease(much, much+.05, n))
    return fn


def pits(r, n, seed, colour, rim, front=False):
    """Round holes with a soft edge, all over a ball."""
    q = random.Random(seed)
    o = Shape()
    for i in range(n):
        y = 1-2*(i+.5)/n; a = i*2.399963+seed
        d = np.array([sin(a)*sqrt(1-y*y), y, cos(a)*sqrt(1-y*y)])
        if front and d[2] < -.2:
            continue
        k = r*q.uniform(.10, .24)
        flat = ring('Stone', k, k*.26, rim, 20, 6)+ball('Stone', k*.98, k*.10, k*.98, colour, 18, 5)
        up = d; side = np.cross([0, 0, 1.], up) if abs(up[2]) < .9 else np.cross([0, 1., 0], up); side /= np.linalg.norm(side); fw = np.cross(side, up)
        m = np.stack([side, up, fw], 1)
        o += flat.map(lambda v, m=m, d=d: v@m.T+d*r*.985)
    return o


def saturn(r, colours, tilt=(.32, 0, .30)):
    o = ball('Skin', r, r*.96, r, banded(colours, r), 48, 24)
    for a, b, c in ((1.34, .13, '#c8a0ff'), (1.62, .10, '#7ae8d8'), (1.86, .08, '#ffb0d8')):
        o += ring('Skin', r*a, r*b, c, 72, 6, .22)
    return o.turn(x=tilt[0], z=tilt[2])


def spyglass():
    """On three legs, and somebody has just looked away."""
    o = Shape()
    for i in range(3):
        a = tau*i/3+.5
        o += sausage('Wood', [(.62*sin(a), 0, .62*cos(a)), (0, 1.42, 0)], .05, two('#5a2a4e', '#d89a58', 0, 1.3), 7)
    t = turned_('Gilt', [(0, -.75), (.10, -.75), (.12, -.30), (.13, -.28), (.17, .30), (.18, .34), (.24, .85), (.26, .92), (0, .92)], GOLD, 20, 20)+ring('Gloss', .15, .03, RED, 18, 6).move(0, .05, 0)+ball('Glow', .20, .04, .20, '#bff4ff', 16, 5).move(0, .93, 0)
    return o+t.turn(x=.95).move(0, 1.56, 0)


def mesa(h, r, seed=0):
    """A table for giants, in layers."""
    q = random.Random(seed)
    a = q.uniform(0, 6)
    c = ('#8a2438', '#d8503a', '#ff8a4a', '#c83a38', '#ffb06a')
    def tone(v):
        return banded(c, h/2, .05, 3)(v-np.array([0, h/2, 0]))
    return turned_('Skin', [(r*1.25, -.1), (r*1.05, h*.10), (r*.86, h*.38), (r*.92, h*.46), (r*.78, h*.72), (r*.90, h*.84), (r*.94, h*.96), (r*.80, h), (0, h*1.01)], tone, 26, 30).bend(lambda v: v*np.c_[1+.10*np.sin(3*np.arctan2(v[:, 2], v[:, 0])+a), np.ones(len(v)), 1+.10*np.sin(3*np.arctan2(v[:, 2], v[:, 0])+a)])


def rover():
    """Its battery has been low for years, and it is getting dark."""
    o = bun('Gloss', 1.5, .42, 1.0, two('#7a78c0', '#f0f0ff', -.2, .2), .35, 7).move(0, .72, 0)
    for s in (-1, 1):
        for i in range(3):
            o += turned_('Gloss', [(0, -.11), (.22, -.11), (.27, -.06), (.27, .06), (.22, .11), (0, .11)], '#2a2060', 18, 12).turn(x=pi/2).move(-.62+.62*i, .27, s*.62)+ball('Gilt', .08, .08, .04, GOLD, 10, 6).move(-.62+.62*i, .27, s*.74)
        o += sausage('Gloss', [(-.62, .34, s*.55), (0, .62, s*.52), (.62, .34, s*.55)], .045, TIN, 6)
    o += pill('Gloss', .05, .95, TIN, 8).move(.45, .9, 0)+bun('Gloss', .46, .24, .24, '#f4f4ff', .5, 6).move(.45, 1.92, 0)
    for s in (-1, 1):
        o += ball('Glow', .075, .075, .03, '#ffb84a', 10, 6).move(.45+s*.11, 1.92, .125)
    for s in (-1, 1):
        o += bun('Gloss', .62, .04, .82, '#2a4ac8', .5, 5).turn(z=s*.12).move(-.32+s*.36, 1.02, 0)
    return o


def planets():
    r = Room('Planets')
    r.node('First'); r.node('Second'); r.node('Big', (.3, 4.3, -10.4)); r.node('Red', (-.4, 4.4, -10.8))
    for i in range(6):
        r.node('Ball%d' % i, ((-4.7, 3.7, -4.8), (4.6, 4.5, -5.6), (-6.6, 2.7, 2.0), (6.9, 3.1, 2.8), (-5.0, 4.4, 9.8), (5.4, 4.0, 10.6))[i], 'First')
    q = random.Random(9)
    # Round hills with holes in them, all around.
    for i in range(24):
        a = tau*(i+.5)/24
        d = 6.9+1.6*(i % 2)+q.uniform(-.3, .3)
        x, z = d*sin(a), 4.6-d*1.25*cos(a)
        k = q.uniform(1.0, 1.9)*(1.15 if i % 2 else 1.)
        with coarse(.7):
            r.put(ball('Stone', k*1.25, k*.80, k*1.1, two('#6a5ac8', '#cdbcff', 0, k*.8), 22, 9, -.1).move(x, -.12, z))
            for j in range(3):
                b = a+pi+q.uniform(-.9, .9); up = q.uniform(.35, .85)
                n = np.array([sin(b)*cos(up)*-1, sin(up), cos(b)*cos(up)])
                s = k*q.uniform(.14, .24)
                p = np.array([x+n[0]*k*1.22, -.12+n[1]*k*.78, z+n[2]*k*1.07])
                r.put((ring('Stone', s, s*.28, '#e0d4ff', 16, 6)+ball('Stone', s, s*.12, s, '#5a4ab8', 14, 5)).turn(x=(pi/2-up)*cos(b), z=(pi/2-up)*sin(b)).move(*p))
    hills(r, ((17, 12, 6.5, 3.0, '#4a3ab0', '#8a7ae8'), (28, 12, 11., 6.0, '#3a2a98', '#6a5ad0')), 5, lift=-1.6, trees=0)
    r.put(spyglass().turn(y=.5).move(-4.3, 0, -2.3), 'First')
    # The mobile: two sticks under the sky, and everything hangs on them.
    r.put(sausage('Wood', [(-6.6, 7.0, -5.4), (0, 7.5, -6.2), (6.4, 7.1, -6.0)], .09, two('#8a4a4e', '#ffc88a', 6.8, 7.6), 8, 14)+sausage('Wood', [(-3.2, 7.6, -9.6), (0, 7.55, -6.2), (3.4, 7.7, -2.6)], .09, '#e0a068', 8, 12), 'First')
    r.put(saturn(2.55, ('#ff7a5a', '#ffb06a', '#ffe0a0', '#ff9a7a', '#ffd08a', '#ff8a6a', '#ffc890')), 'Big'); r.nodes['Big'] = ((.3, 4.3, -10.4), 'First')
    looks = (ball('Skin', 1.05, 1.05, 1.05, lands('#2a9af0', '#6ae06a', 1.05, 4), 40, 22), ball('Skin', .92, .92, .92, two('#e84a9a', '#ffb0dc', -.8, .8), 34, 18)+pits(.92, 13, 2, '#c83a86', '#ffc8e8'),
             ball('Skin', .78, .78, .78, banded(('#ffb01e', '#ffe27a', '#ffb01e', '#ffe27a', '#ffb01e', '#ffe27a'), .78, .0), 34, 18), ball('Skin', 1.02, 1.02, 1.02, lands('#5a3ad8', '#b8a0ff', 1.02, 8, .0), 38, 20),
             ball('Skin', .85, .85, .85, two('#1fb8b0', '#a0ffe8', -.7, .7), 32, 16)+pits(.85, 11, 5, '#17948e', '#c8fff0'), ball('Skin', .95, .95, .95, banded(('#ff5a5a', '#fff0e0', '#ff5a5a', '#fff0e0', '#ff5a5a'), .95, .05), 34, 18))
    tops = (7.1, 7.2, 11., 11., 11., 11.)
    for i, it in enumerate(looks):
        r.put(it+tube('Gloss', [(0, .8, 0), (0, tops[i]-r.nodes['Ball%d' % i][0][1], 0)], .014, '#e8e4ff', 4), 'Ball%d' % i)
    # The red one.
    red = ball('Skin', 3.3, 3.2, 3.3, banded(('#8a1a34', '#c83a34', '#ff7a4a', '#d84a38', '#ff9a5a', '#b82a34', '#ff6a40'), 3.3, .07), 52, 26)+pits(3.3, 17, 3, '#a02a34', '#ff9a6a', True)
    r.put(red, 'Red'); r.nodes['Red'] = ((-.4, 4.4, -10.8), 'Second')
    for i, (x, z, h, k) in enumerate(((-5.4, -4.2, 3.4, 1.0), (-7.4, -1.4, 4.6, 1.3), (5.8, -4.4, 4.2, 1.15), (7.7, -1.0, 3.0, 1.2), (-8.3, 5.2, 4.2, 1.4), (8.4, 5.8, 4.8, 1.3), (-6.6, 11.4, 3.6, 1.3), (6.8, 12.0, 4.2, 1.4))):
        r.put(mesa(h, k, i).move(x, -.1, z), 'Second')
    r.put(rover().turn(y=-.55, z=.10).move(-4.15, -.10, -1.7), 'Second')
    r.put(pennant(1.9, '#ffc23c').turn(z=-.14).move(4.2, 0, -2.0), 'Second')
    for i, (x, y, z, k) in enumerate(((-4.4, 5.6, -7.2, .55), (4.9, 5.2, -7.6, .75))):
        r.put(pebble('Skin', k, k*.82, k*.9, '#a83a3a', '#ffb08a', i+5).move(x, y, z), 'Second')
    r.write('sky/planets.glb', reach=1.1, samples=32, no_bake=('Glow', 'Distant'))


# --- The works -------------------------------------------------------------------------------------------------------

def cog(r, teeth, thick, lo, hi):
    """A wheel out of tin."""
    o = ring('Gloss', r*.74, r*.17, two(lo, hi, -thick, thick), 40, 8, thick/(r*.17)*.5).turn(x=pi/2)
    for i in range(teeth):
        o += bun('Gloss', r*.24, tau*r/teeth*.52, thick*.80, hi, .6, 5).move(r*.95, 0, 0).turn(z=tau*i/teeth)
    for i in range(3):
        o += bun('Gloss', r*1.46, r*.17, thick*.55, lo, .5, 5).turn(z=pi*i/3)
    return o+turned_('Gilt', [(0, -thick*.6), (r*.20, -thick*.55), (r*.22, 0), (r*.18, thick*.62), (0, thick*.75)], GOLD, 20, 10).turn(x=pi/2)


def pipe(path, r, colour, k=18, every=3):
    """A fat pipe with collars."""
    p = smooth_path(path, k)
    o = sausage('Gloss', p, r, two(mix(colour, PLUM, .35), colour, min(q[1] for q in path)-r, max(q[1] for q in path)+r), 14)
    for i in range(1, len(p)-1, every):
        d = np.array(p[i+1])-np.array(p[i-1]); d /= np.linalg.norm(d)
        side = np.cross([0, 0, 1.], d) if abs(d[2]) < .9 else np.cross([0, 1., 0], d); side /= np.linalg.norm(side); fw = np.cross(side, d)
        m = np.stack([side, d, fw], 1)
        o += ring('Gilt', r*1.06, r*.20, GOLD, 22, 6).map(lambda v, m=m, c=p[i]: v@m.T+np.array(c))
    return o


def snow_comet(k, seed=0, core='#8ae0ff'):
    """Fresh from the press: a snowball with a tail."""
    o = pebble('Snow', k, k*.96, k, '#a8c8ff', '#ffffff', seed)
    for i in range(5):
        a = tau*i/5+seed
        o += turned_('Glow', [(0, 0), (k*.24, k*.30), (k*.16, k*1.0), (0, k*(1.7+.4*sin(i*2.3)))], two(core, '#ffffff', 0, k*1.6), 10, 10).turn(x=-1.35, y=.22*cos(a)).move(k*.42*cos(a), k*.42*sin(a), -k*.45)
    return o


def gauge(r, turn=.7):
    o = turned_('Gilt', [(0, 0), (r*1.08, 0), (r*1.15, r*.14), (r*1.02, r*.28), (r*.90, r*.20), (0, r*.18)], GOLD, 28, 14).turn(x=pi/2)+ball('Gloss', r*.92, r*.92, r*.05, PAPER, 26, 5).move(0, 0, r*.19)
    for i in range(9):
        a = -2.2+4.4*i/8
        o += bun('Gloss', r*.05, r*.16, r*.03, INK if i < 6 else RED, .5, 4).move(0, r*.70, r*.24).turn(z=-a)
    return o+bun('Gloss', r*.06, r*.62, r*.04, RED, .5, 4).move(0, r*.28, r*.27).turn(z=-turn)+ball('Gilt', r*.10, r*.10, r*.06, GOLD, 12, 6).move(0, 0, r*.27)


INK = '#1a1446'


def works():
    r = Room('Works')
    r.node('First'); r.node('Second'); r.node('GearA', (-2.95, 4.35, -5.15)); r.node('GearB', (-4.42, 3.18, -5.15)); r.node('GearC', (3.15, 4.75, -5.2)); r.node('Heart', (0, 2.55, -6.2)); r.node('Cargo', (0, 0, 0))
    # The back wall is one machine: a round door with the fire behind it, a funnel for stars, pipes and wheels.
    r.put(bun('Gloss', 12.4, 5.0, 1.0, two('#2a3a98', '#5a7ae0', -2.2, 2.4), .35, 9, .02).move(0, 2.4, -6.6))
    for i in range(13):
        r.put(ball('Gilt', .085, .085, .05, GOLD, 10, 6).move(-5.7+.95*i, 4.62, -6.08)+ball('Gilt', .085, .085, .05, GOLD, 10, 6).move(-5.7+.95*i, .35, -6.08))
    r.put(ring('Gloss', 1.95, .34, two('#c02a4a', '#ff7a6a', -1., 2.), 56, 12).turn(x=pi/2).move(0, 2.55, -6.05)+ring('Gilt', 1.62, .12, GOLD, 48, 8).turn(x=pi/2).move(0, 2.55, -5.86))
    for i in range(12):
        a = tau*i/12
        r.put(ball('Gilt', .11, .11, .09, GOLD, 10, 6).move(1.95*cos(a), 2.55+1.95*sin(a), -5.72))
    r.put(ball('Glow', 1.55, 1.55, .25, lambda v: mix('#ffffff', '#2a9aff', ease(.1, 1.5, np.hypot(v[:, 0], v[:, 1]))), 40, 9), 'Heart')
    for i in range(3):
        r.put(bun('Gloss', 3.3, .12, .12, '#8a2a4a', .5, 5).turn(z=pi*i/3+.3).move(0, 2.55, -5.80))
    r.put(turned_('Gloss', [(.42, 4.6), (.50, 5.1), (1.55, 6.35), (1.70, 6.45), (1.62, 6.58), (1.42, 6.42), (.40, 5.2)], two('#3a4ac0', '#8ab4ff', 4.6, 6.4), 34, 22).move(0, .05, -6.7)+ring('Gilt', 1.66, .09, GOLD, 40, 7).move(0, 6.55, -6.7))
    for i in range(7):
        a = i*2.4; d = .28*sqrt(i)
        r.put(star('Glow', .34, .17, ('#ffe27a', '#ffb0e0', '#a8ecff')[i % 3]).turn(x=-.5+.4*sin(i), y=a).move(d*1.3*cos(a), 6.55+.16*(i % 3), -6.7+d*sin(a)))
    r.put(cog(1.05, 12, .34, '#c0681e', '#ffb84a'), 'GearA'); r.put(cog(.76, 9, .34, '#1a8a86', '#5af0dc'), 'GearB'); r.put(cog(.92, 11, .34, '#a83a9a', '#ff9ae0'), 'GearC')
    r.put(gauge(.52, .9).move(4.55, 3.55, -6.0)+gauge(.36, -.6).move(3.75, 2.55, -6.0))
    r.put(pipe([(-6.4, 4.4, -6.0), (-6.6, 6.0, -5.4), (-5.4, 6.7, -4.0), (-6.4, 6.4, .4), (-6.6, 6.2, 5.2), (-6.6, 6.2, 12.6)], .34, '#ff8a4a', 34, 4)+pipe([(6.2, 1.2, -6.0), (7.0, 1.6, -4.4), (6.9, 4.2, -3.6), (6.6, 6.4, -1.8), (6.6, 6.2, 5.0), (6.6, 6.2, 12.6)], .34, '#5ad0c8', 34, 4))
    # A belt on each side. What lies on them is moved by the script.
    for s in (-1, 1):
        x = s*5.0
        r.put(bun('Gloss', 1.25, .22, 17.4, '#3a2a7a', .8, 6).move(x, .92, 4.4))
        for e in (-1, 1):
            r.put(bun('Gloss', .12, .34, 17.6, two('#c0681e', '#ffc05a', -.1, .15), .6, 5).move(x+e*.70, .95, 4.4))
        for j in range(6):
            z = -3.6+3.2*j
            for e in (-1, 1):
                r.put(pill('Gloss', .10, .95, '#6a7ae0', 9).move(x+e*.60, 0, z))
            r.put(sausage('Gloss', [(x-.60, .42, z), (x+.60, .42, z)], .06, '#6a7ae0', 6))
    r.put(snow_comet(.36, 2).turn(y=pi).move(0, 1.36, 0), 'Cargo')
    # Chimneys behind the wall, and what comes out of them.
    for x, z, h, i in ((-6.8, -9.6, 7.4, 0), (-4.0, -10.6, 8.6, 1), (4.6, -10.2, 8.0, 2), (7.4, -9.4, 6.8, 3)):
        c = lambda v, h=h: mix('#f0344a', '#fff0e4', .5+.5*np.sign(np.sin(v[:, 1]/h*pi*5.5)))
        r.put(turned_('Gloss', [(.86, -1.), (.74, h*.5), (.66, h*.93), (.78, h*.95), (.76, h), (.52, h)], c, 24, 50).move(x, 0, z))
        for k in range(3):
            with coarse(.7):
                r.put(cloud(2.0+.9*k, .95+.35*k, 1.6+.5*k, '#8a8ae8', FOAM, i*5+k, 4, 'Petal', 340).move(x+.8*k+.3*sin(i*2.), h+.35+.95*k, z), 'First')
    for x, z, k, i in ((-3.75, -3.35, .85, 0), (-3.05, -3.75, .60, 1), (3.55, -3.55, .80, 2), (-3.72, -3.42, .50, 4)):
        r.put(crate(k, i).move(x, k/2+(.85 if i == 4 else 0), z))
    r.put(bun('Gloss', 1.25, .95, .62, two('#5a2a8a', '#b08aff', -.4, .4), .35, 7).move(4.15, .47, -2.35)+bun('Gloss', 1.15, .10, .58, '#2a1a5a', .5, 5).turn(x=.35).move(4.15, 1.0, -2.32))
    for i in range(5):
        r.put(ball('Glow', .065, .045, .065, ('#ff5a4a', '#ffd84a', '#5aff9a', '#5ac8ff', '#ff8ae8')[i], 10, 6).move(3.75+.17*i, 1.06, -2.24))
    r.put(sausage('Gilt', [(4.62, .98, -2.35), (4.70, 1.36, -2.18)], .035, GOLD, 6)+ball('Gloss', .09, .09, .09, RED, 12, 8).move(4.71, 1.42, -2.16))
    # When the fire goes out everything freezes.
    q = random.Random(4)
    for s in (-1, 1):
        for i in range(26):
            z = -3.4+.62*i; h = q.uniform(.18, .70)
            r.put(turned_('Ice', [(0, -h), (.03, -h*.75), (.07, -h*.25), (.09, 0)], '#c8f0ff', 8, 8).move(s*(5.0-.72), .84, z), 'Second')
            if i % 2 == 0:
                h = q.uniform(.4, 1.2)
                r.put(turned_('Ice', [(0, -h), (.05, -h*.7), (.11, -h*.25), (.14, 0)], '#c8f0ff', 8, 8).move(s*6.6, 5.95, z), 'Second')
        for i in range(7):
            z = -2.6+2.5*i
            r.put(flour(q.uniform(1.4, 2.4), q.uniform(1.2, 1.8), q.uniform(.22, .42), i+20*(s > 0)).move(s*(4.0+.5*(i % 2)), -.02, z), 'Second')
    for i in range(18):
        a = pi*(i+.5)/18; h = q.uniform(.35, 1.0)
        r.put(turned_('Ice', [(0, -h), (.05, -h*.7), (.10, -h*.25), (.13, 0)], '#c8f0ff', 8, 8).move(2.05*cos(a), 2.55+2.0*sin(a)-.15, -5.62), 'Second')
    r.put(bun('Snow', 12.6, .42, 1.3, two('#b0c8ff', '#ffffff', -.2, .15), .95, 8, .2).move(0, 4.98, -6.55), 'Second')
    for x, z, k, i in ((-3.6, -2.15, 1.05, 0), (3.1, -2.2, .85, 1), (-4.0, 9.8, 1.0, 2), (4.0, 10.6, 1.1, 3)):
        r.put(star('Glow', k*.30, k*.16, ('#ffe27a', '#ffb0e0')[i % 2]).turn(y=i, z=.3).move(x, k*.5, z)+bun('Ice', k, k, k, '#bfeaff', .22, 6, .03).turn(y=i*.7).move(x, k*.5, z), 'Second')
    r.write('sky/works.glb', reach=1.1, samples=32, no_bake=('Glow', 'Distant', 'Ice'))


# --- The Milky Way ---------------------------------------------------------------------------------------------------

def milk_bottle(h, full=.62):
    r = h*.20
    o = turned_('Gloss', [(0, 0), (r*.94, 0), (r*1.02, h*.05), (r*1.0, h*.56), (r*.60, h*.74), (r*.46, h*.80), (r*.46, h*.92), (r*.54, h*.95), (r*.54, h*.985), (r*.40, h)], lambda v: mix('#ffffff', '#cfe0ff', ease(h*full, h*(full+.03), v[:, 1])), 30, 40)
    return o+ring('Gloss', r*1.01, r*.05, '#4a8af0', 32, 6, 3.).move(0, h*.40, 0)+star('Gloss', r*.42, r*.10, '#4a8af0').move(0, h*.30, r*1.0)


def cookie(k, seed=0, icing='#ffb0e0'):
    """A star with icing and crumbs of sugar."""
    q = random.Random(seed)
    o = star('Skin', k, k*.34, two('#c8783a', '#f0b468', -k*.2, k*.2, 2))+star('Gloss', k*.80, k*.16, icing).move(0, 0, k*.13)
    for i in range(9):
        a, d = q.uniform(0, tau), k*q.uniform(.08, .50)
        o += sausage('Gloss', [(-k*.05, 0, 0), (k*.05, 0, 0)], k*.024, SWEETS[i % 6], 5).turn(z=q.uniform(0, 3)).move(d*cos(a), d*sin(a), k*.215)
    return o


def straw_lamp(h=3.2, c=RED):
    """A drinking straw with a star in its bend."""
    o = cane([(0, 0, 0), (0, h*.80, 0), (.10, h*.90, 0), (.70, h*1.0, 0)], .085, (CREAM, c), 4, 6., 20)
    o += tube('Gloss', [(.70, h*1.0, 0), (.70, h*.86, 0)], .012, CREAM, 4)+star('Glow', .26, .14, '#ffe9a0').move(.70, h*.76, 0)
    return o+turned_('Gloss', [(0, 0), (.32, 0), (.30, .09), (.13, .20), (0, .22)], '#ffffff', 18, 10)


def cow():
    """It has made it over the moon at last."""
    def coat(v):
        n = np.sin(v[:, 0]*4.6+1.)*np.cos(v[:, 1]*5.2+.5)+.8*np.sin(v[:, 2]*4.1+v[:, 0]*2.2)
        return mix('#ffffff', '#2a1a4a', ease(.42, .50, n))
    o = blob('Skin', [(0, 0, 0, .74, .50, .50), (.46, .06, 0, .46, .48, .46), (-.52, .04, 0, .44, .47, .45)], coat, .12, .06, 1400)
    o += blob('Skin', [(1.08, .46, 0, .30, .34, .30), (.86, .30, 0, .26, .30, .26)], coat, .10, .05, 700)+ball('Skin', .20, .18, .24, PINK, 18, 10).move(1.32, .34, 0)
    for s in (-1, 1):
        o += ball('Void', .045, .06, .04, '#1a0a3a', 8, 6).move(1.34, .56, s*.15)+turned_('Gloss', [(0, 0), (.055, 0), (.04, .12), (0, .20)], CREAM, 10, 8).turn(x=s*.4).move(1.02, .78, s*.16)
        o += ball('Skin', .07, .10, .19, PINK, 10, 7).turn(x=s*.5).move(.98, .62, s*.36)
        o += sausage('Skin', [(.52, -.22, s*.24), (.95, -.55, s*.26), (1.28, -.52, s*.26)], [.13, .10, .09], '#ffffff', 10, 8)+ball('Gloss', .11, .09, .10, INK, 10, 6).move(1.36, -.52, s*.26)
        o += sausage('Skin', [(-.60, -.22, s*.24), (-1.02, -.46, s*.26), (-1.36, -.34, s*.26)], [.13, .10, .09], '#ffffff', 10, 8)+ball('Gloss', .11, .09, .10, INK, 10, 6).move(-1.44, -.32, s*.26)
    o += ball('Skin', .20, .15, .20, PINK, 14, 8).move(-.30, -.48, 0)+sausage('Skin', [(-.92, .16, 0), (-1.30, .42, 0), (-1.44, .20, 0)], .035, '#ffffff', 7, 8)+ball('Skin', .09, .13, .09, INK, 10, 7).move(-1.45, .12, 0)
    return o+ring('Gilt', .28, .035, GOLD, 20, 6).turn(z=1.1).move(.84, .26, 0)+ball('Gilt', .10, .11, .10, GOLD, 12, 8).move(.98, -.02, 0)


def milk(path, r, k=60, tone=('#d8dcff', '#ffffff')):
    p = smooth_path(path, k)
    rr = np.interp(np.linspace(0, 1, k+1), np.linspace(0, 1, len(r)), r)
    rr = rr*(1+.10*np.sin(np.arange(k+1)*.9))
    return tube('Gloss', p, rr, lambda v: mix(tone[0], tone[1], .5+.5*np.sin(v[:, 1]*3.+v[:, 0]*1.7)), 14)


def milky():
    r = Room('MilkyWay')
    r.node('First'); r.node('Second'); r.node('Cow', (4.3, 5.5, -9.4)); r.node('Hole', (0, 4.1, -11.0)); r.node('Halo', (0, 0, 0))
    q = random.Random(12)
    # A road between two rivers of milk.
    for s in (-1, 1):
        r.put(milk([(s*6.6, -.55, -7.5), (s*5.6, -.45, -3.0), (s*6.3, -.45, 1.0), (s*5.5, -.45, 5.0), (s*6.3, -.45, 9.), (s*5.7, -.45, 13.5)], [.9, .95, .9, 1.0, .9, .9], 50))
        for i in range(17):
            z = -3.0+.98*i
            k = q.uniform(.30, .46)
            r.put(pebble('Stone', k, k*.72, k, '#8a80d8', '#e8e0ff', i+40*(s > 0)).move(s*(4.25+.12*sin(i*1.7)), k*.28, z))
        for i, z in enumerate((-2.4, 2.6, 7.6, 12.0)):
            r.put(straw_lamp(3.3, (RED, '#4a8af0', '#1fb8b0', HOT)[(i+(s > 0)) % 4]).turn(y=0 if s < 0 else pi).move(s*4.55, 0, z))
    for i, (d, n, w, h) in enumerate(((13.5, 14, 8., 2.6), (22, 13, 14., 5.))):
        for j in range(n):
            a = tau*(j+.5*i)/n+q.uniform(-.07, .07)
            with coarse(.6):
                r.put(cloud(w*q.uniform(.85, 1.15), h*q.uniform(.8, 1.2), w*.6, ('#6a5ad0', '#4a3ab8')[i], ('#e0d8ff', '#a89af0')[i], 100+i*31+j, 6, 'Petal', 430).turn(y=-a).move(d*sin(a), -2.0-.8*i, 4.6-d*1.12*cos(a)))
    # Somebody has knocked over a bottle, and that is how the whole thing began.
    r.put(milk_bottle(4.6).turn(z=-2.02).move(-5.9, 6.6, -9.6), 'First')
    r.put(milk([(-2.4, 5.4, -9.6), (-1.7, 4.3, -9.4), (-.2, 3.4, -9.2), (1.6, 3.6, -9.6), (2.9, 2.7, -10.0), (2.2, 1.4, -10.2), (.2, .9, -10.0), (-1.6, -.2, -9.4), (-2.0, -2., -9.)], [.20, .34, .46, .52, .58, .66, .74, .86, .9], 90), 'First')
    r.put(tube('Gilt', bow_(1.9, (0, 0), 0, 26, -2.3, 1.2), [.05+.44*sin(pi*i/25) for i in range(26)], '#ffd84a', 14).turn(z=.35).move(4.6, 4.2, -10.4), 'First')
    r.put(cow().size(1.0).turn(z=.30), 'Cow'); r.nodes['Cow'] = ((4.5, 6.1, -9.4), 'First')
    for i, (x, y, z, k) in enumerate(((-3.9, 3.2, -6.6, .52), (3.6, 2.4, -6.2, .46), (-6.6, 2.6, -2.4, .55), (6.7, 3.2, -1.6, .50), (-6.6, 3.0, 5.4, .55), (6.6, 2.7, 6.6, .60), (-4.8, 3.6, 12.6, .55), (4.8, 3.4, 13.0, .55))):
        r.put(cookie(k, i, ('#ffb0e0', '#a8ecff', '#fff0b0', '#c8b0ff')[i % 4]).turn(y=-.12*x+.3*sin(i), z=i*.9).move(x, y, z), 'First')
    # Where the road ends: a hole, and everything runs into it.
    r.put(ball('Void', 1.95, 1.95, 1.95, '#04020f', 44, 22), 'Hole'); r.nodes['Hole'] = ((0, 4.1, -11.0), 'Second'); r.nodes['Halo'] = ((0, 4.1, -11.0), 'Second')
    for a, b, c in ((2.35, .16, '#fff2c0'), (2.80, .26, '#ffb04a'), (3.40, .30, '#ff5a6a'), (4.05, .28, '#c83ac8'), (4.65, .20, '#5a3ae0')):
        r.put(ring('Glow', a, b, c, 80, 6, .16), 'Halo')
    r.put(ring('Glow', 2.14, .09, '#fff6d8', 64, 6).turn(x=pi/2), 'Hole')
    for i in range(26):
        a = i*2.4; d = 3.2+.33*i
        x, z = d*sin(a)*.95, -6.4-.10*i
        y = 4.1+.62*d*cos(a)*.8
        if y < .6 or abs(x) > 9:
            continue
        k = q.uniform(.22, .48)
        r.put((pebble('Stone', k, k*.7, k, '#4a3aa8', '#c0b0ff', i) if i % 3 else cookie(k, i, '#c8b0ff')).turn(x=q.uniform(-1, 1), y=q.uniform(-1, 1), z=a).move(x, y, z), 'Second')
    r.put(milk([(-6.4, .4, -6.6), (-5.6, 2.8, -8.4), (-2.6, 6.8, -10.), (1.6, 7.0, -10.6), (3.2, 4.9, -10.8), (2.0, 3.6, -10.9)], [.5, .44, .36, .28, .18, .06], 70, ('#a890ff', '#ffe0ff')), 'Second')
    r.put(milk([(6.4, .4, -6.6), (6.0, 1.6, -8.4), (3.6, .9, -10.), (-1.0, .8, -10.6), (-2.8, 3.0, -10.8), (-1.9, 4.6, -10.9)], [.5, .42, .34, .26, .17, .06], 70, ('#a890ff', '#ffe0ff')), 'Second')
    r.write('sky/milky.glb', reach=1.1, samples=32, no_bake=('Glow', 'Distant', 'Void'))


# --- The place of the last boss --------------------------------------------------------------------------------------

def signs():
    """One for each of the eight you have beaten on the way here, a little wider than a hand."""
    out = []
    out.append(tube('Gilt', bow_(.150, (0, 0), 0, 24, -2.2, 1.3), [.012+.052*sin(pi*i/23) for i in range(24)], GOLD, 10).turn(z=.3))                    # Umbra, a moon
    c = sausage('Gilt', [(-.13, -.10, 0), (.0, -.13, 0), (.13, -.10, 0)], .045, GOLD, 9)                                                                   # Kukurigu, his comb
    for x, y, r in ((-.115, .0, .060), (0, .075, .072), (.115, .01, .060)):
        c += ball('Gilt', r, r*1.25, .045, GOLD, 14, 8).move(x, y, 0)
    out.append(c)
    out.append(turned_('Gilt', [(0, .16), (.050, .155), (.075, .06), (.105, -.06), (.150, -.12), (.150, -.145), (0, -.14)], GOLD, 18, 16)+ball('Gilt', .040, .040, .040, GOLD, 10, 6).move(0, -.165, 0))     # Babuger, a bell
    l = Shape()                                                                                                                                           # Lamya, three heads
    for a in (-.55, 0, .55):
        l += sausage('Gilt', [(0, -.15, 0), (a*.10, -.02, 0), (a*.26, .10, 0)], [.040, .030, .055], GOLD, 9, 12)
    out.append(l)
    out.append(turned_('Gilt', [(0, .10), (.030, .085), (.100, .0), (.165, -.055), (.140, -.075), (.135, -.15), (0, -.15)], GOLD, 18, 18)+sausage('Gilt', [(0, .10, 0), (0, .18, 0)], .012, GOLD, 6))        # the Big Top
    p = sausage('Gilt', [(-.15, .10, 0), (.15, .10, 0)], .030, GOLD, 8)+sausage('Gilt', [(-.09, .16, 0), (.09, .04, 0)], .026, GOLD, 8)                      # the Puppeteer
    for x in (-.12, 0, .12):
        p += sausage('Gilt', [(x, .09, 0), (x*.8, -.15, 0)], .010, GOLD, 5)
    out.append(p+ball('Gilt', .045, .045, .035, GOLD, 10, 6).move(0, -.15, 0))
    out.append(turned_('Gilt', [(0, .165), (.065, .160), (.032, .095), (.110, .02), (.150, -.08), (.100, -.150), (0, -.155)], GOLD, 18, 20))                 # Torbalan, a sack
    m = sausage('Gilt', [(-.09, .09, 0), (-.03, .15, 0), (0, .12, 0), (.03, .15, 0), (.09, .09, 0)], .016, GOLD, 7, 20)                                     # Baba Marta, a martenitsa
    for x in (-.09, .09):
        m += ball('Gilt', .042, .042, .042, GOLD, 12, 7).move(x, .06, 0)+turned_('Gilt', [(0, 0), (.030, -.01), (.062, -.17), (0, -.18)], GOLD, 12, 8).move(x, .03, 0)
    out.append(m)
    return out


def dolmen(h, sign, i):
    """A stone that remembers somebody, with a bowl for a fire on top."""
    r = .52
    o = bun('Stone', r*2, h, r*1.35, two('#3a3090', '#a79cf0', -h*.5, h*.5), .42, 9, .10).move(0, h*.5, 0)
    o += bun('Stone', r*2.5, .34, r*1.9, two('#2c2470', '#8478d8', -.2, .2), .7, 7).move(0, .12, 0)
    o += ring('Gilt', .27, .035, GOLD, 26, 7).turn(x=pi/2).move(0, h*.60, r*.70)+ball('Void', .245, .245, .03, '#1a1252', 22, 6).move(0, h*.60, r*.68)
    o += sign.size(1.18).move(0, h*.60, r*.735)
    o += turned_('Gilt', [(0, h-.02), (.14, h+.0), (.12, h+.10), (.33, h+.26), (.37, h+.34), (.30, h+.34), (0, h+.22)], two('#c06a1a', GOLD, h, h+.3), 22, 20)
    return o


def flame(h, seed=0):
    q = random.Random(seed)
    o = Shape()
    for i, (x, k) in enumerate(((0, 1.), (-.11, .62), (.12, .70))):
        a = q.uniform(-.06, .06)
        o += sausage('Glow', [(x, 0, .02*i), (x*1.15+a, h*k*.45, .02*i), (x*.7-a, h*k, .02*i)], [.125*k+.03, .11*k, .012], two('#ff7a1a', '#fff0a0', 0, h*.8), 10, 14)
    return o


def summit():
    r = Room('Summit')
    for i in range(3):
        r.node('Ring%d' % i, (0, 3.6, -9.4))
    r.node('Bits', (0, 0, 0))
    q = random.Random(9)
    # The edge of the table: fat stones, and then nothing but clouds.
    c0 = 1.6
    for i in range(46):
        a = tau*i/46
        k = q.uniform(.46, .70)
        d = 9.05+.12*sin(i*2.3)
        x, z = d*sin(a), c0-d*cos(a)
        if z > 14:
            continue
        r.put(pebble('Stone', k*1.25, k*.72, k, '#3a3090', '#9a8cec', i).turn(y=-a).move(x, -.08, z))
    # Eight stones in a half circle around whoever stands in the middle.
    for i, sign in enumerate(signs()):
        a = (i-3.5)*.60
        d = 6.7
        x, z = d*sin(a), c0+.9-d*cos(a)
        h = 2.05+.35*(i % 2)
        node = 'Fire%d' % i
        at = (x, h+.27, z)
        r.node(node, at)
        # The boss needs the middle for itself.
        r.put(dolmen(h, sign, i).turn(y=-a*.88).move(x, 0, z))
        r.put(flame(.72, i), node)
    # What the sun used to hang in: a machine of golden rings. It still turns, although it carries nothing any more.
    for i, (a, b, gap) in enumerate(((4.05, .15, 0), (4.85, .17, 1.05), (5.70, .20, 0))):
        n = 'Ring%d' % i
        arc = [(a*cos(t), a*sin(t), 0) for t in np.linspace(gap*.5, tau-gap*.5, 100)]
        r.put(tube('Gilt', arc if gap else arc[:-1], b, two('#c8741a', GOLD, -a, a), 9, closed=not gap), n)
        for k in range(12 if i != 1 else 10):
            t = gap*.5+.35+(tau-gap)*k/12
            r.put(ball('Gilt', b*1.75, b*1.75, b*1.75, GOLD, 14, 8).move(a*cos(t), a*sin(t), 0), n)
        if i == 2:
            for k in range(24):
                t = tau*k/24
                l = .62 if k % 2 == 0 else .36
                r.put(sausage('Gilt', [(0, a+.10, 0), (0, a+l, 0)], [.13 if k % 2 == 0 else .09, .015], GOLD, 8).turn(z=t), n)
    for i, (x, y, z, k, t) in enumerate(((6.1, 5.6, -8.2, .9, .4), (6.9, 4.1, -8.6, .6, 1.7), (5.6, 7.0, -9.4, .5, 2.6))):
        r.put(tube('Gilt', bow_(4.85, (0, 0), 0, 9, 0, k/4.85), .17, GOLD, 9).move(-4.85, -.3, 0).turn(z=t).move(x, y, z), 'Bits')
    # Nothing else is as high as this.
    for i, (d, n, w, h, y) in enumerate(((13.0, 18, 6.4, 2.6, -2.5), (20.5, 16, 11., 4.4, -4.0), (32., 14, 20., 8.0, -6.8))):
        for j in range(n):
            a = tau*(j+.5*(i % 2))/n+q.uniform(-.06, .06)
            with coarse(.62):
                r.put(cloud(w*q.uniform(.85, 1.2), h*q.uniform(.75, 1.25), w*.6, ('#7a64e0', '#5a46c8', '#4434a4')[i], ('#f0e4ff', '#c8b4ff', '#9a86ec')[i], 300+i*37+j, 6, 'Petal', 430).turn(y=-a).move(d*sin(a), y+q.uniform(-.3, .3), c0-d*cos(a)))
    for i, (x, y, z, w) in enumerate(((-11.5, 7.4, -19, 6.5), (12.5, 9.0, -21, 7.5), (-16, 3.4, -9, 5.5), (16.5, 4.4, -7, 5.5))):
        with coarse(.62):
            r.put(cloud(w, w*.32, w*.5, '#6a54d8', '#e0d0ff', 700+i, 6, 'Petal', 430).move(x, y, z))
    r.write('sky/summit.glb', reach=1.1, samples=32, no_bake=('Glow', 'Distant', 'Void'))


def emblems():
    """What hangs over the portals to these rooms (portal.gd)."""
    r = Room('Emblems')
    top, coral, navy = 1.85, '#ff7a4a', '#1c2a6a'
    em = {301: paper_boat(.125).turn(y=.0).move(0, -.075, 0).finish('Gilt')+star('Gloss', .030, .02, coral).move(0, .115, .02)}
    p = ball('Gilt', .098, .098, .060, GOLD, 24, 12)+tube('Gloss', [(.155*cos(tau*i/40), .050*sin(tau*i/40), .062*sin(-tau*i/40)+.012) for i in range(40)], .015, coral, 8, True).turn(z=.35)
    em[302] = p
    c = ball('Gilt', .074, .074, .050, GOLD, 20, 10).move(-.050, -.050, 0)
    for i in (-1, 0, 1):
        c += sausage('Gloss' if i else 'Gilt', [(-.02, -.02, 0), (.055+.045*(1-abs(i)), .055+.045*(1-abs(i)), 0)], [.030, .007], coral if i else GOLD, 8).turn(z=i*.40)
    em[305] = c
    em[307] = turned_('Gilt', [(0, -.155), (.082, -.150), (.086, -.02), (.040, .070), (.034, .130), (.044, .150), (0, .152)], GOLD, 20, 18).size(1, 1, .6)+star('Gloss', .042, .02, coral).move(0, -.070, .055)
    for k, shape in em.items():
        r.node('Emblem%d' % k, (0, top, .205)); r.put(shape, 'Emblem%d' % k)
    r.write('sky/emblems.glb', bake=True, reach=.25, samples=32)


if __name__ == '__main__':
    for name in sys.argv[1:] or ['harbor', 'planets', 'works', 'milky', 'emblems']:
        globals()[name]()
