# What the Lower World is built from: roots, jars, millstones, old trees, crystals. The four rooms and the places of the two bosses are at the end:
# `python3.13 underworld.py [cellar] [mill] [meadow] [mine] [bed] [yard]`. Everything a room shows in one look only hangs on a node called First or Second.
from fairground import *

EARTH, CLAY_, ROOT, BARK, MOSS, FERN, BRICK, STRAW, RUST, NIGHT = '#5a3050', '#b0705a', '#8a5236', '#d89a68', '#3a9a5a', '#9ae06a', '#e0483a', '#ffd88a', '#c8643a', '#2a1a5a'
PRESERVES = ('#f0342a', '#ff9a2a', '#8ad03a', '#ffd23a', '#c8285a', '#ff6a3a')


def staves(lo, hi, n=14):
    """Boards side by side around a middle, every one a little different."""
    def paint_(v):
        k = np.floor((np.arctan2(v[:, 2], v[:, 0])/tau+.5)*n)
        return mix(lo, hi, .5+.5*np.sin(k*2.7))
    return paint_


def dome(finish, rx, rz, h, colour, cz=4.6, lumps=.3, seed=0, nu=84, nv=16, steep=.40):
    """The inside of a cave: walls that lean together over your head, with big soft lumps."""
    q = random.Random(seed)
    w = [(q.randint(2, 9), q.uniform(.4, 1.6), q.uniform(0, 6), q.uniform(.4, 1.)) for _ in range(7)]
    def at(u, v):
        a, e = tau*u, pi/2*v
        d, y = max(0., cos(e))**steep, h*sin(e)
        k = 1+lumps/rx*sum(g*sin(n*a+p+y*s) for n, s, p, g in w)
        return rx*sin(a)*d*k, y-.1, cz-rz*cos(a)*d*k
    return grid(finish, at, nu, nv, colour, True).flip()


def root(points, r0, r1, seed=0, lo=ROOT, hi=BARK, k=20, finish='Bark'):
    """It grows from thick to thin, with knots in it."""
    q = random.Random(seed)
    p = smooth_path(points, k)
    a, b = q.uniform(0, 6), q.uniform(.7, 1.3)
    r = np.array([(r0+(r1-r0)*(i/k)**.8)*(1+.10*sin(i*b+a)+.06*sin(i*2.3+a)) for i in range(k+1)])
    return sausage(finish, p, r, lambda v: mix(lo, hi, .5+.5*np.sin(v[:, 1]*5.5+v[:, 0]*2.6+v[:, 2]*2.1+a)), 12)


def preserve(r, h, colour, lid=0):
    """A jar for the winter, with a piece of cloth over its lid."""
    o = turned_('Gloss', [(0, 0), (r*.90, 0), (r, h*.08), (r, h*.66), (r*.80, h*.80), (0, h*.82)], two(mix(colour, PLUM, .35), colour, 0, h*.5), 18, 14)
    c = (RED, CREAM, '#4a8af0')[lid % 3]
    return o+turned_('Cloth', [(0, h*1.0), (r*.72, h*.98), (r*.90, h*.88), (r*1.16, h*.72), (r*1.06, h*.72)], c, 18, 12)+ring('Gloss', r*.88, r*.09, GOLD, 18, 6).move(0, h*.86, 0)


def shelf(w, h=2.6, seed=0, rows=3):
    """A rack with jars. It faces +Z."""
    q = random.Random(seed)
    o = Shape()
    for s in (-1, 1):
        o += bun('Wood', .13, h, .46, two(ROOT, BARK, 0, h), .35, 4).move(s*w/2, h/2, 0)
    for k in range(rows):
        y = .30+(h-.55)*k/(rows-1)
        o += bun('Wood', w*1.04, .11, .52, BARK, .5, 5).move(0, y, 0)
        n = int(w/.42)
        for i in range(n):
            r, t = q.uniform(.15, .185), q.uniform(.40, .52)
            o += preserve(r, t, PRESERVES[(i*2+k+seed) % 6], i+k).turn(y=q.uniform(0, 6)).move((i-(n-1)/2)*.42, y+.05, q.uniform(-.04, .06))
    return o


def barrel(r, h, lo='#8a4a34', hi='#c87a4a'):
    o = turned_('Wood', [(0, .02), (r*.80, .0), (r*.88, h*.08), (r*1.02, h*.5), (r*.88, h*.92), (r*.84, h), (r*.74, h), (r*.72, h*.93), (0, h*.92)], staves(lo, hi), 28, 20)
    for y, k in ((.10, .915), (.30, .995), (.70, .995), (.90, .915)):
        o += ring('Iron', r*k, r*.055, '#7a7ab8', 28, 6).move(0, h*y, 0)
    return o


def sack(r, h, colour='#f0d8b0', tie=RED, seed=0):
    """Full to the neck and tied up, with a sun printed on it."""
    q = random.Random(seed)
    a = q.uniform(0, 6)
    o = turned_('Cloth', [(0, 0), (r*.80, 0), (r*1.04, h*.16), (r*1.0, h*.46), (r*.66, h*.74), (r*.22, h*.84), (r*.24, h*.88), (r*.42, h*1.0), (0, h*.96)], two(mix(colour, '#8a5a6a', .5), colour, 0, h*.5), 22, 20)
    o = o.bend(lambda v: v*np.c_[1+.05*np.sin(np.arctan2(v[:, 2], v[:, 0])*5+a), np.ones(len(v)), 1+.05*np.sin(np.arctan2(v[:, 2], v[:, 0])*5+a)])
    o += ring('Gloss', r*.23, r*.08, tie, 16, 7).move(0, h*.86, 0)
    return o+ball('Cloth', r*.26, r*.26, .04, tie, 16, 6).move(0, h*.42, r*.99)


def peppers(n, seed=0):
    """Red peppers on a string, hung up to dry."""
    q = random.Random(seed)
    o = tube('Gloss', [(0, 0, 0), (0, -.13*n-.05, 0)], .014, STRAW, 5)
    for i in range(n):
        for k in range(2):
            a = i*1.9+pi*k+q.uniform(-.2, .2)
            o += sausage('Gloss', [(.03, 0, 0), (.12, -.03, 0), (.17, -.14, 0), (.13, -.27, 0)], [.030, .052, .046, .014], (RED, '#ff5a2a', '#c81a3a')[(i+k) % 3], 8, 6).turn(y=a).move(0, -.13*i-.05, 0)
        if i % 2 == 0:
            o += ball('Leaf', .05, .02, .05, MOSS, 8, 5).move(0, -.13*i, 0)
    return o


def garlic(n, seed=0):
    o = tube('Gloss', [(0, 0, 0), (0, -.15*n, 0)], .022, STRAW, 6)
    for i in range(n):
        for k in range(2):
            a = i*1.5+pi*k
            o += turned_('Skin', [(0, -.10), (.075, -.07), (.085, -.01), (.03, .06), (0, .11)], two('#e0b8d8', '#fff8f0', -.1, .05), 12, 10).turn(z=.9).move(.10, 0, 0).turn(y=a).move(0, -.15*i-.08, 0)
    return o


def lantern(k=1., hot='#ffe0a0'):
    """An oil lamp. Its ring is at the origin, it hangs down from there."""
    o = ring('Iron', .09, .018, '#6a5ac0', 16, 6).turn(x=pi/2).move(0, -.09, 0)+turned_('Iron', [(0, -.17), (.07, -.19), (.20, -.30), (.20, -.34), (0, -.34)][::-1], '#6a5ac0', 16, 10)
    o += ball('Glow', .145, .17, .145, hot, 14, 9).move(0, -.50, 0)+turned_('Iron', [(0, -.66), (.19, -.66), (.21, -.70), (.17, -.76), (0, -.76)][::-1], '#6a5ac0', 16, 8)
    for i in range(4):
        a = tau*(i+.5)/4
        o += pill('Iron', .014, .36, '#6a5ac0', 6).move(.17*cos(a), -.68, .17*sin(a))
    return o.size(k)


def toadstool(h, r, cap, spots='#fff4e0', seed=0, glow=None, lean=0., stalk='#fff0dc', n=9):
    q = random.Random(seed)
    o = turned_('Skin', [(0, -.05), (r*.36, 0), (r*.27, h*.25), (r*.19, h*.75), (r*.24, h*.98), (0, h)], two(mix(stalk, PLUM, .35), stalk, 0, h*.8), 18, 14)
    o += ring('Skin', r*.24, r*.06, stalk, 18, 6, .7).move(0, h*.70, 0)
    lo = mix(cap, PLUM, .40)
    dome_ = turned_('Gloss', [(r*.90, -r*.03), (r*1.02, r*.04), (r*.93, r*.30), (r*.52, r*.56), (0, r*.66)], two(lo, cap, 0, r*.45), 28, 16)
    dome_ += turned_('Glow' if glow else 'Skin', [(0, r*.04), (r*.55, r*.02), (r*.93, -r*.03)][::-1], glow or stalk, 28, 8)
    for i in range(n):
        a, b = i*2.4+q.uniform(-.2, .2), .28+1.0*sqrt((i+.4)/n)
        k = r*q.uniform(.10, .17)*(1.15-.3*b)
        at = np.array([r*.97*sin(b)*cos(a), r*.05+r*.61*cos(b), r*.97*sin(b)*sin(a)])
        dome_ += ball('Glow' if glow and i % 3 == 0 else 'Gloss', k, k*.42, k, spots, 12, 7).aim(at, *(lambda up: (np.cross(up, [0, 0, 1.]) if abs(up[2]) < .9 else np.array([1., 0, 0]), up))(np.array([sin(b)*cos(a)*.62, cos(b), sin(b)*sin(a)*.62])))
    return (o+dome_.move(0, h, 0)).turn(z=lean)


def hatch(r=1.75):
    """A round door of thick boards in a frame of roots. It faces +Z."""
    o = tube('Bark', [((r+.18)*cos(t), r+(r+.18)*sin(t), 0) for t in np.linspace(0, tau, 40)[:-1]], .30, lambda v: mix(ROOT, BARK, .5+.5*np.sin(np.arctan2(v[:, 1]-r, v[:, 0])*11)), 10, True)
    for i in range(6):
        x = (i-2.5)*r/3
        h = sqrt(max(.1, r*r-(abs(x)+r/6)**2))
        o += bun('Wood', r/3-.03, h*2, .22, ('#a8603c', '#c07a4a', '#94503a')[i % 3], .4, 5).move(x, r, -.05)
    for y in (-.62, .62):
        w = sqrt(r*r-y*y)
        o += bun('Iron', w*1.9, .17, .10, '#7a7ab8', .6, 5).move(0, r+y, .10)
        for k in range(5):
            o += ball('Gilt', .055, .055, .045, GOLD, 9, 6).move((k-2)*w*.42, r+y, .16)
    return o+ring('Gilt', .20, .045, GOLD, 20, 7).turn(x=pi/2).move(r*.62, r-.12, .22)


def cellar():
    r = Room('RootCellar')
    r.node('First'); r.node('Second')
    r.put(dome('Stone', 9.3, 13.6, 7.3, lambda v: mix(mix(EARTH, CLAY_, ease(-.5, 4.4, v[:, 1])), '#7a4a6a', ease(4.6, 6.8, v[:, 1])), 5.6, seed=3))
    # A root as thick as a house comes down behind the monster, and splits around a hollow with a light in it.
    for s in (-1, 1):
        r.put(root([(s*.2, 7.2, -4.2), (s*.7, 5.4, -4.4), (s*2.05, 3.9, -4.4), (s*2.55, 1.9, -4.1), (s*2.9, .35, -3.7), (s*3.9, -.25, -3.1)], .86, .40, 5+s))
        r.put(root([(s*.9, 6.4, -4.6), (s*1.5, 4.7, -4.9), (s*3.4, 3.2, -4.7), (s*4.0, 1.2, -4.3), (s*5.0, -.2, -3.9)], .46, .26, 25+s))
        r.put(root([(s*1.1, 5.6, -4.8), (s*2.9, 4.8, -4.0), (s*4.9, 3.9, -2.9), (s*6.3, 2.0, -1.6), (s*6.7, -.2, -.6)], .46, .26, 9+s))
        r.put(root([(s*2.2, 6.6, -3.0), (s*4.6, 5.6, .2), (s*6.9, 4.4, 2.4), (s*7.7, 2.2, 3.0), (s*7.6, -.2, 3.8)], .44, .24, 13+s))
        r.put(root([(s*1.4, 6.8, 1.5), (s*4.2, 6.0, 4.4), (s*6.6, 4.8, 6.6), (s*7.5, 2.4, 7.5), (s*7.3, -.2, 8.2)], .40, .22, 17+s))
        r.put(root([(s*.8, 6.7, 8.0), (s*2.8, 6.1, 10.4), (s*4.4, 4.4, 12.4), (s*4.9, 2.2, 13.0), (s*5.2, -.2, 13.0)], .42, .24, 21+s))
        # Thin ones hang from the ceiling.
        q = random.Random(30+s)
        for i in range(9):
            x, z = s*q.uniform(1.6, 6.2), q.uniform(-3.4, 9.)
            l = q.uniform(.6, 1.6)
            r.put(root([(x, 6.4-.05*x*x, z), (x+.12, 5.6, z+.1), (x-.05, 5.6-l, z), (x+.10, 5.3-l, z+.05)], .075, .018, i, k=9))
        for i, (x, z, k) in enumerate(((3.35, -2.4, .26), (4.6, -.2, .34), (4.85, 1.9, .22), (5.0, 5.6, .3), (4.5, 10.6, .36), (4.3, -1.5, .18), (5.2, 3.8, .24), (4.9, 8.3, .24))):
            r.put(pebble('Stone', k*1.25, k*.8, k, '#6a5a9a', '#b8a8e0', i+3*(s > 0)).move(s*x, k*.35, z))
    # The hollow: a passage that goes further down.
    r.put(grid('Stone', lambda u, v: ((2.25-.75*v)*cos(tau*u), 1.75+(2.35-.8*v)*sin(tau*u), -4.6-2.2*v), 40, 5, lambda v: mix('#8a4a5a', '#ffb060', ease(-5.2, -6.8, v[:, 2])*.75), True).flip())
    r.put(ball('Glow', 1.52, 1.58, .12, lambda v: mix('#fff0b0', '#ff8a3a', np.clip(np.hypot(v[:, 0]/1.52, v[:, 1]/1.58), 0, 1)**1.5), 34, 8).move(0, 1.75, -6.78), 'First')
    r.put(ball('Glow', 1.52, 1.58, .12, lambda v: mix('#e0fff4', '#1ad0b0', np.clip(np.hypot(v[:, 0]/1.52, v[:, 1]/1.58), 0, 1)**1.5), 34, 8).move(0, 1.75, -6.78), 'Second')
    # Behind you is the way up: a round door with iron on it.
    r.put(hatch().turn(y=pi).move(0, 0, 14.6))
    for i in range(5):
        r.put(bun('Stone', 1.9-.10*i, .16, .42, '#b89ac8', .6, 5).move(0, .06-.02*i, -4.55-.40*i))
    # What somebody has put away for the winter.
    with coarse(.85):
        for x, z, t, w in ((-6.1, 1.0, 1.18, 2.6), (6.2, .6, -1.18, 2.6), (-6.5, 5.6, 1.52, 3.0), (6.5, 5.8, -1.52, 3.0)):
            r.put(shelf(w, 2.7, int(x*3+z) % 7).turn(y=t).move(x, 0, z), 'First')
        for i, (x, z, k, h) in enumerate(((-4.7, -2.3, .52, 1.25), (5.1, -2.2, .56, 1.35), (6.1, -1.2, .46, 1.1), (-6.2, 9.4, .55, 1.3), (6.3, 9.6, .55, 1.3))):
            r.put(barrel(k, h).turn(y=i).move(x, 0, z), 'First')
        for i, (x, z, k, h) in enumerate(((-5.4, -.9, .42, .95), (-4.75, .15, .36, .78), (4.9, .5, .38, .85), (5.3, 3.1, .42, .95), (-5.2, 3.2, .42, .9), (-5.4, 8.0, .42, .95), (5.4, 8.3, .40, .9))):
            r.put(sack(k, h, ('#f0d8b0', '#e0c090', '#f4e4c4')[i % 3], (RED, MOSS, GOLD)[i % 3], i).turn(y=math.atan2(-x, 5-z)).move(x, 0, z), 'First')
        for x, y, z, kind in ((-3.3, 4.35, -2.3, 0), (3.5, 4.3, -2.2, 1), (-4.9, 4.4, .6, 1), (5.2, 4.4, 1.2, 0), (-2.6, 4.7, -3.0, 0), (2.7, 4.7, -3.0, 0), (-5.6, 4.3, 5.0, 0), (5.7, 4.3, 5.2, 1)):
            r.put((peppers(8, int(x*7)) if kind == 0 else garlic(7, int(x*5))).size(1.25).move(x, y, z), 'First')
    for x, y, z in ((-1.75, 4.55, -3.1), (1.75, 4.55, -3.1), (-4.6, 4.2, 3.0), (4.6, 4.2, 3.2), (-3.2, 4.6, 9.8), (3.2, 4.6, 9.8)):
        r.put(sausage('Gloss', [(x, 6.6, z), (x, y, z)], .018, STRAW, 5)+lantern(1.15).move(x, y, z), 'First')
    # The other look: nobody has been here for a hundred years, except for the mushrooms.
    caps = ('#8a4af0', '#ff5ab4', '#20b8c8', '#4a6af0')
    big = ((-4.9, -2.7, 3.1, 1.55, .10), (5.2, -2.5, 3.7, 1.75, -.12), (-6.4, 1.2, 2.5, 1.25, .16), (6.5, 1.0, 2.9, 1.4, -.10), (-6.4, 5.8, 3.3, 1.5, .12), (6.4, 6.2, 2.7, 1.3, -.16), (-5.4, 10.4, 2.6, 1.2, .1), (5.6, 10.6, 3.1, 1.3, -.1))
    for i, (x, z, h, k, lean) in enumerate(big):
        r.put(toadstool(h, k, caps[i % 4], '#c8fff0', i, ('#5affd0', '#ffb0f0', '#a0ffe8', '#9ac8ff')[i % 4], lean).turn(y=i).move(x, 0, z), 'Second')
    q = random.Random(41)
    for i in range(34):
        s = -1 if i % 2 else 1
        x, z = s*q.uniform(3.9, 6.6), q.uniform(-3.3, 11.5)
        if any(abs(x-a) < .7 and abs(z-b) < .7 for a, b, *_ in big):
            continue
        with coarse(.6):
            r.put(toadstool(q.uniform(.25, .85), q.uniform(.16, .36), caps[q.randrange(4)], '#e8fff4', i, ('#5affd0', '#ff9ae8', '#a0ffe8')[i % 3], q.uniform(-.25, .25), n=5).move(x, 0, z), 'Second')
    for i in range(30):
        x, z = q.uniform(-5.6, 5.6), q.uniform(-3.8, 9.)
        y = 6.3-.045*x*x; l = q.uniform(.7, 2.0)
        r.put(tube('Glow', [(x, y, z), (x+.02, y-l, z)], .008, '#3ad8c0', 4), 'Second')
        for k in range(4):
            r.put(ball('Glow', .030+.012*k, .040+.012*k, .030+.012*k, '#a0ffe0', 8, 6).move(x+.02, y-l*(.4+.2*k), z), 'Second')
    r.write('lower/root_cellar.glb', reach=1.2, samples=32, no_bake=('Glow', 'Distant'))


# --- The mill --------------------------------------------------------------------------------------------------------

def gear(r, teeth, thick, lo=ROOT, hi=BARK, spokes=4, hub=GOLD):
    """A wooden wheel with teeth. It faces +Z and turns about its own middle."""
    o = ring('Wood', r*.80, r*.13, two(lo, hi, -thick, thick), 44, 8, thick/(r*.13)*.5).turn(x=pi/2)
    for i in range(teeth):
        o += bun('Wood', r*.17, tau*r/teeth*.50, thick*.72, hi, .5, 4).move(r*.98, 0, 0).turn(z=tau*i/teeth)
    for i in range(spokes):
        o += bun('Wood', r*1.60, r*.16, thick*.55, lo, .5, 4).turn(z=pi*i/spokes)
    for i in range(12):
        o += ball('Gilt', r*.035, r*.035, r*.03, GOLD, 8, 5).move(r*.80*cos(tau*i/12), r*.80*sin(tau*i/12), thick*.52)
    return o+turned_('Gloss', [(0, -thick*.6), (r*.22, -thick*.55), (r*.24, 0), (r*.20, thick*.62), (0, thick*.75)], hub, 22, 10).turn(x=pi/2)


def water_wheel(r, w, n=12):
    o = Shape()
    for z in (-w/2, w/2):
        o += ring('Wood', r*.90, r*.055, '#a8603c', 48, 7).turn(x=pi/2).move(0, 0, z)
        for i in range(6):
            o += bun('Wood', r*1.8, r*.075, r*.075, '#8a4a34', .5, 4).turn(z=pi*i/6).move(0, 0, z)
    for i in range(n):
        o += (bun('Wood', r*.34, .09, w*1.08, '#d08a54', .5, 4).move(r*.93, 0, 0)+bun('Wood', .09, r*.20, w*1.08, '#b8704a', .5, 4).move(r*.80, r*.09, 0)).turn(z=tau*i/n)
    return o+turned_('Iron', [(0, -w*.7), (r*.10, -w*.7), (r*.12, 0), (r*.10, w*.7), (0, w*.75)], '#7a7ab8', 18, 10).turn(x=pi/2)


def beam(a, b, w=.34, lo='#5a2e4a', hi='#a86a54'):
    """A squared timber from a to b."""
    a, b = np.array(a, float), np.array(b, float)
    d = b-a; l = np.linalg.norm(d); d /= l
    o = bun('Wood', w, w, l, two(lo, hi, -w/2, w/2), .30, 5, .02)
    side = np.cross([0, 1., 0], d) if abs(d[1]) < .95 else np.array([1., 0, 0])
    side /= np.linalg.norm(side); up = np.cross(d, side)
    m = np.stack([side, up, d], 1)
    return o.map(lambda v: v@m.T+(a+b)/2)


def boards(w, h, n, lo, hi, thick=.10, seed=0, gap=.03, across=False):
    """A wall of planks in the XY plane, from its lower left corner."""
    q = random.Random(seed)
    o = Shape()
    each = (h if across else w)/n
    for i in range(n):
        c = mix(lo, hi, q.random())
        if across:
            o += bun('Wood', w, each-gap, thick, c, .5, 4, .02).move(w/2, each*(i+.5), 0)
        else:
            o += bun('Wood', each-gap, h, thick, c, .5, 4, .02).move(each*(i+.5), h/2, 0)
    return o


def flour(w, d, h, seed=0):
    """A heap of flour."""
    q = random.Random(seed)
    a, b = q.uniform(0, 6), q.uniform(0, 6)
    return ball('Snow', w/2, h, d/2, two('#d8c8f0', '#fffdf6', 0, h*.7), 24, 9, 0.).bend(lambda v: v*(1+.10*np.sin(v[:, 0]*3.1+a)*np.cos(v[:, 2]*2.7+b))[:, None])


def mill():
    r = Room('OldMill')
    r.node('First'); r.node('Second'); r.node('Runner', (0, 1.12, -3.35)); r.node('Gear', (3.15, 2.95, -4.35)); r.node('Pinion', (1.02, 3.62, -4.35)); r.node('Wheel', (-6.3, 2.3, -9.4)); r.node('Hook', (-3.9, 5.7, 1.6))
    LO, HI = '#6a3450', '#b8745a'
    # Walls of planks, and the wide opening in the back through which you see the wheel in the river.
    for s in (-1, 1):
        with coarse(.8):
            r.put(boards(19.4, 6.8, 26, LO, HI, .12, 3+s).turn(y=pi/2*(-1 if s < 0 else 1)).move(s*7.35, -.1, -5.2 if s < 0 else 14.2))
        r.put(boards(2.7, 6.8, 5, LO, HI, .14, 9+s).move(-7.4 if s < 0 else 4.7, -.1, -5.0))
        for z in (-4.75, .9, 6.6, 12.3):
            r.put(beam((s*7.05, -.1, z), (s*7.05, 5.5, z), .46)); r.put(beam((s*7.05, 3.9, z), (s*5.5, 5.35, z), .30))
        r.put(beam((s*4.55, -.1, -4.85), (s*4.55, 5.4, -4.85), .50))
    r.put(boards(15, 1.9, 4, LO, HI, .14, 21, across=True).move(-7.5, 5.15, -5.0)); r.put(beam((-7.3, 5.15, -4.75), (7.3, 5.15, -4.75), .52))
    for z in (.9, 6.6, 12.3):
        r.put(beam((-7.2, 5.5, z), (7.2, 5.5, z), .50))
    r.put(beam((-2.4, 5.95, -5.0), (-2.4, 5.95, 14.0), .34)); r.put(beam((2.4, 5.95, -5.0), (2.4, 5.95, 14.0), .34))
    with coarse(.6):
        r.put(boards(15, 19.4, 22, '#4a2648', '#7a4456', .10, 31).turn(x=pi/2).move(-7.5, 6.35, -5.2))
        r.put(boards(15, 6.8, 20, LO, HI, .14, 33).move(-7.5, -.1, 14.2))
    # Outside: the river, the wheel, hills and a mill pond with reeds.
    r.put(water_wheel(3.5, 1.5), 'Wheel')
    r.put(beam((-6.3, -.6, -8.2), (-6.3, 2.3, -8.2), .5)); r.put(bun('Stone', 16, .8, .7, '#8a7ac0', .6, 6).move(0, -.32, -5.75))
    hills(r, ((21, 11, 8., 5.0, '#2a3a9a', '#5a6ae0'), (33, 12, 13., 9., '#3a3ab0', '#7a72e8')), 9, lift=-2.0, trees=1)
    # The stones: the lower one lies still, the upper one turns on it. Grain comes down from the hopper, flour runs out in front.
    r.put(turned_('Wood', [(0, 0), (1.75, 0), (1.80, .12), (1.72, .62), (1.64, .74), (0, .76)], staves(ROOT, BARK, 20), 40, 14).move(0, 0, -3.35))
    r.put(turned_('Stone', [(0, .70), (1.52, .70), (1.56, .80), (1.54, 1.02), (1.46, 1.08), (0, 1.08)], two('#8a80c0', '#c8c0ec', .7, 1.05), 36, 12).move(0, 0, -3.35))
    o = turned_('Stone', [(0, 0), (1.40, 0), (1.47, .10), (1.44, .40), (1.32, .52), (.40, .50), (.32, .40), (0, .40)], two('#a098d0', '#ece6ff', 0, .45), 36, 14)
    for i in range(8):
        o += bun('Stone', .80, .05, .10, '#7a70b0', .7, 4).move(.88, .505, 0).turn(y=tau*i/8)
    r.put(o+ring('Iron', 1.46, .055, '#6a6ab0', 36, 6).move(0, .25, 0), 'Runner')
    r.put(turned_('Wood', [(0, 2.05), (.20, 2.05), (.30, 2.20), (.85, 2.92), (.92, 3.02), (.80, 3.02), (0, 2.75)], staves('#a8603c', '#e0a064', 8), 8, 12).move(0, 0, -3.35))
    r.put(ball('Snow', .74, .16, .74, STRAW, 20, 7, 0.).move(0, 2.90, -3.35)); r.put(pill('Wood', .07, .62, BARK, 8).move(0, 1.52, -3.35))
    for s in (-1, 1):
        r.put(beam((s*1.95, -.1, -3.75), (s*1.95, 3.1, -3.75), .26)); r.put(beam((s*1.95, 2.75, -3.75), (s*.75, 2.75, -3.40), .20))
    r.put(bun('Wood', .70, .10, .95, BARK, .5, 5).turn(x=.45).move(0, .52, -1.75)); r.put(bun('Wood', 1.10, .42, .62, '#c07a4a', .5, 5).move(0, .20, -1.20)); r.put(flour(.95, .5, .22, 3).move(0, .36, -1.20))
    r.put(gear(1.72, 20, .34), 'Gear'); r.put(gear(.72, 9, .34, '#7a3a5a', '#d87a5a', 3), 'Pinion')
    for x, y in ((3.15, 2.95), (1.02, 3.62)):
        r.put(pill('Iron', .11, 1.4, '#7a7ab8', 12).turn(x=pi/2).move(x, y, -5.4))
    # Sacks in rows, a scale, a sack that hangs on a rope, and lamps on the posts.
    with coarse(.85):
        for i, (x, y, z, k) in enumerate(((-5.9, 0, -2.6, .55), (-5.0, 0, -3.3, .50), (-6.2, 0, -1.3, .55), (-5.6, .86, -2.2, .48), (5.9, 0, -2.2, .55), (6.1, 0, -.9, .52), (5.2, 0, -3.2, .50), (-6.2, 0, 3.0, .55), (-6.1, 0, 4.3, .55), (-6.2, .92, 3.6, .50), (6.2, 0, 3.6, .55), (6.1, 0, 4.9, .52), (6.2, .90, 4.2, .48), (-6.1, 0, 9.4, .55), (6.1, 0, 9.0, .55), (-4.8, 0, -1.7, .40))):
            r.put(sack(k, k*2.05, ('#f4e4c4', '#e8cc9a', '#fff0d8')[i % 3], (RED, '#4a8af0', MOSS)[i % 3], i).turn(y=math.atan2(-x, 5-z)+.3*sin(i*3)).move(x, y, z))
    r.put(sack(.46, .95, '#e8cc9a', RED, 40).move(0, -2.9, 0)+tube('Cloth', [(0, 0, 0), (0, -1.95, 0)], .030, STRAW, 6), 'Hook')
    r.put(ring('Wood', .26, .07, BARK, 20, 7).turn(z=pi/2).move(-3.9, 5.72, 1.6)); r.put(beam((-7.0, 5.95, 1.6), (-3.2, 5.95, 1.6), .22))
    for x, z in ((-6.75, .95), (6.75, .95), (-6.75, 6.65), (6.75, 6.65), (-4.2, -4.5), (4.95, -4.4)):
        s = -1 if x < 0 else 1
        r.put(sausage('Iron', [(x, 3.6, z), (x-s*.35, 3.75, z), (x-s*.45, 3.62, z)], .035, '#6a5ac0', 6)+lantern(1.1).move(x-s*.45, 3.62, z))
    for s in (-1, 1):
        r.put(boards(1.5, 3.7, 4, '#7a3a50', '#c87a5a', .16, 60+s).turn(y=pi).move(s*.78+.75, -.05, 14.05))
        for y in (.75, 2.75):
            r.put(bun('Iron', 1.35, .16, .10, '#7a7ab8', .6, 5).move(s*.78, y, 13.92))
        r.put(beam((s*1.72, -.1, 13.95), (s*1.72, 3.95, 13.95), .36))
    r.put(beam((-2.0, 3.95, 13.95), (2.0, 3.95, 13.95), .40)); r.put(beam((-1.5, 1.75, 13.82), (1.5, 1.75, 13.82), .24, ROOT, BARK))
    # The storm: everything has burst, and the flour has drifted up against the walls.
    for i, (x, z, w, d, h) in enumerate(((-6.2, -1.8, 3.2, 4.4, 1.0), (6.2, -1.6, 3.0, 4.2, 1.1), (-6.3, 4.2, 2.8, 4.8, .9), (6.3, 4.6, 2.8, 4.6, 1.0), (-6.2, 9.6, 3.0, 4.6, 1.1), (6.2, 9.8, 3.0, 4.4, .9), (-3.9, -3.9, 2.6, 1.8, .55), (4.0, -3.8, 2.8, 1.8, .6), (0, 13.4, 7.0, 2.0, .8))):
        r.put(flour(w, d, h, i).move(x, -.02, z), 'Second')
    for s in (-1, 1):
        for z in (.9, 6.6):
            r.put(flour(.9, .62, .16, 20+int(z)).move(s*4.0, 5.74, z), 'Second')
    r.put(flour(2.2, 2.2, .22, 50).move(0, 1.60, -3.35), 'Second'); r.put(flour(1.3, .5, .15, 51).move(3.15, 4.70, -4.3), 'Second')
    r.write('lower/old_mill.glb', reach=1.2, samples=32, no_bake=('Glow', 'Distant'))


# --- The meadow ------------------------------------------------------------------------------------------------------

def tassel(colour, k=1.):
    """Half of a martenitsa: threads that hang from a knot."""
    o = ball('Cloth', .10, .10, .10, colour, 12, 8).move(0, -.08, 0)+turned_('Cloth', [(0, -.46), (.13, -.46), (.12, -.30), (.07, -.16), (0, -.14)], two(mix(colour, PLUM, .25), colour, -.46, -.2), 14, 8)
    return (o+ring('Gloss', .075, .025, GOLD, 12, 6).move(0, -.17, 0)).size(k)


def pair_of(k=1.):
    """A martenitsa: one red, one white."""
    o = Shape()
    for s, c in ((-1, RED), (1, '#fffaf4')):
        o += tube('Cloth', [(0, 0, 0), (s*.10*k, -.20*k, 0), (s*.15*k, -.34*k, 0)], .016*k, c, 5)+tassel(c, k).turn(z=s*.12).move(s*.15*k, -.32*k, 0)
    return o


def shirt(k=1.):
    """The long white shirt of a samodiva. She has hung it up and gone to bathe."""
    o = grid('Cloth', lambda u, v: ((.24+.36*v)*cos(tau*u)*(1+.07*sin(u*tau*6)*v), -1.55*v, (.10+.20*v)*sin(tau*u)*(1+.07*sin(u*tau*6)*v)), 44, 8, lambda v: mix('#b8b0ec', '#ffffff', ease(-1.6, -.5, v[:, 1])), True)
    for s in (-1, 1):
        o += sausage('Cloth', [(s*.16, -.08, 0), (s*.46, -.30, 0), (s*.56, -.72, .04)], [.10, .11, .15], '#f4f0ff', 10, 6)
        o += ring('Gloss', .12, .03, RED, 14, 6).turn(z=s*.15).move(s*.565, -.78, .04)
    o += ring('Gloss', .30, .045, GOLD, 24, 7, 1.4).size(1, 1, .55).move(0, -.52, 0)
    for i in range(12):
        o += ball('Gloss', .035, .035, .03, (RED, GOLD)[i % 2], 8, 5).move(.58*cos(tau*i/12), -1.50, .29*sin(tau*i/12))
    return o.size(k)


def old_tree(seed=2):
    """The oldest tree of the wood. In its trunk there is a hole, and a light in it."""
    q = random.Random(seed)
    lo, hi = '#5a3a6a', '#a87a8a'
    o = turned_('Bark', [(0, -.2), (2.5, -.2), (1.75, .5), (1.30, 1.7), (1.18, 3.2), (1.42, 4.6), (1.1, 5.6), (0, 5.8)], lambda v: mix(lo, hi, .5+.5*np.sin(np.arctan2(v[:, 2], v[:, 0])*9+np.sin(v[:, 1]*1.6)*1.4)), 40, 22).bend(lambda v: v*np.c_[1+.07*np.sin(np.arctan2(v[:, 2], v[:, 0])*7), np.ones(len(v)), 1+.07*np.sin(np.arctan2(v[:, 2], v[:, 0])*7)])
    for i in range(7):
        a = tau*(i+.3)/7
        o += root([(1.2*cos(a), .9, 1.2*sin(a)), (2.0*cos(a), .35, 2.0*sin(a)), (3.0*cos(a+.15), .05, 3.0*sin(a+.15)), (3.9*cos(a+.1), -.25, 3.9*sin(a+.1))], .42, .14, i, lo, hi, 12)
    for i, (x, y, z, k) in enumerate(((-5.6, 5.3, 1.6, .50), (5.4, 5.6, 1.4, .50), (-3.4, 7.2, -.6, .5), (3.5, 7.4, -.8, .5), (-2.6, 5.9, 2.6, .34), (2.8, 5.8, 2.7, .34))):
        o += root([(x*.10, 4.4, z*.1), (x*.40, 5.2+.1*i % 1, z*.4), (x*.75, y, z*.8), (x, y+.2, z)], k, .14, 20+i, lo, hi, 14)
    for i, (x, y, z, s) in enumerate(((0, 8.0, -.4, 2.3), (-3.6, 7.6, .4, 1.9), (3.7, 7.8, .2, 2.0), (-6.0, 6.3, 1.5, 1.6), (6.0, 6.6, 1.3, 1.6), (-1.9, 7.0, 2.3, 1.3), (2.0, 6.9, 2.4, 1.3))):
        spots = [(0, 0, 0, s)]+[(s*.72*cos(b+i), s*q.uniform(-.25, .3), s*.72*sin(b+i), s*q.uniform(.5, .66)) for b in np.linspace(0, tau, 7)[:-1]]
        o += blob('Leaf', spots, two('#1a7a7a', '#5ad89a', -.8*s, .9*s), s*.2, s*.15, 900).move(x, y, z)
    o += ball('Glow', .52, .72, .20, lambda v: mix('#fff4b8', '#ffa040', np.clip(np.hypot(v[:, 0]/.52, v[:, 1]/.72), 0, 1)**1.4), 24, 8).move(0, 2.05, 1.14)
    return o+tube('Bark', [(.60*cos(t), 2.05+.82*sin(t), 1.22) for t in np.linspace(0, tau, 28)[:-1]], .14, hi, 8, True)


def fountain():
    """A spring in a wall of stone, with a trough for the horses. It faces +Z."""
    o = bun('Stone', 2.3, 2.1, .62, two('#6a5aa8', '#b0a4e0', 0, 1.6), .45, 7).move(0, 1.0, 0)
    for i in range(9):
        a = pi*(i+.5)/9
        o += bun('Stone', .42, .34, .72, ('#9a8ed0', '#c4b8f0')[i % 2], .6, 5).turn(z=a-pi/2).move(1.02*cos(a), 1.72+.80*sin(a), .02)
    o += ball('Glow', .30, .30, .06, '#bfeaff', 20, 7).move(0, 1.95, .34)+pill('Iron', .06, .46, '#7a7ab8', 10).turn(x=pi/2).move(0, 1.10, .28)
    o += grid('Glass', lambda u, v: (.055*(2*u-1)*(1+.5*v), 1.08-.62*v**1.7, .72+.16*v), 3, 8, '#c8f4ff')
    return o+bun('Stone', 2.2, .50, .85, two('#7a6ab8', '#c0b4ec', 0, .5), .45, 6).move(0, .24, .72)+bun('Glow', 1.86, .05, .52, '#5ac8f0', .8, 5).move(0, .50, .74)


def nest(h=4.2):
    """A stork's nest on a pole. Whoever sees the first stork ties his martenitsa to a tree."""
    q = random.Random(3)
    o = pill('Wood', .13, h, '#a8705a', 10)
    for i in range(46):
        a, d = q.uniform(0, tau), q.uniform(.45, .80)
        o += sausage('Wood', [(d*cos(a), h+q.uniform(-.05, .30), d*sin(a)), (d*cos(a+.9), h+q.uniform(0, .34), d*sin(a+.9))], .035, mix(ROOT, STRAW, q.random()), 5)
    # And its owner, on one leg.
    o += pill('Gloss', .028, .75, '#ff5a3a', 6).move(.05, h+.2, 0)+ball('Gloss', .34, .28, .50, '#ffffff', 16, 10).turn(x=-.25).move(0, h+1.05, 0)+ball('Gloss', .30, .20, .34, NIGHT, 14, 8).turn(x=-.35).move(0, h+1.02, -.30)
    o += sausage('Gloss', [(0, h+1.18, .34), (0, h+1.55, .52), (0, h+1.86, .44)], [.12, .075, .08], '#ffffff', 10, 6)+ball('Gloss', .13, .13, .15, '#ffffff', 12, 8).move(0, h+1.95, .48)
    o += turned_('Gloss', [(.055, 0), (.04, .30), (0, .56)], '#ff5a3a', 8, 6).turn(x=pi/2+.18).move(0, h+1.94, .58)
    for s in (-1, 1):
        o += ball('Gloss', .025, .03, .02, NIGHT, 7, 5).move(s*.10, h+1.99, .56)
    return o


def hive(colour):
    o = turned_('Gloss', [(0, .30), (.42, .30), (.46, .42), (.44, .60), (.40, .64), (.43, .74), (.38, .92), (.34, .96), (.35, 1.05), (.24, 1.24), (0, 1.32)], two(mix(colour, RUST, .4), colour, .3, 1.), 22, 28)
    return o+bun('Wood', 1.0, .10, .9, BARK, .5, 5).move(0, .26, 0)+pill('Wood', .06, .26, ROOT, 7).move(-.36, 0, .3)+pill('Wood', .06, .26, ROOT, 7).move(.36, 0, .3)+ball('Void', .09, .08, .03, '#2a1030', 12, 6).move(0, .52, .45)


def meadow():
    r = Room('Meadow')
    r.node('First'); r.node('Second')
    hills(r, ((15, 13, 5.4, 2.7, '#1a6a8a', '#4ac0a0'), (25, 13, 9.5, 6., '#2a5aa8', '#5aa0d8'), (40, 14, 15., 11., '#3a4ab8', '#7a8ae8')), 7, lift=-1.5, trees=2)
    q = random.Random(11)
    # Tufts and flowers along both sides, and round stones.
    for s in (-1, 1):
        for i in range(19):
            z = -3.4+.92*i
            x = s*(4.5+.55*abs(sin(i*1.9))+(.4 if i % 3 == 0 else 0))
            with coarse(.55):
                r.put(bush(8, .62+.25*(i % 3 == 0), .17, '#1a8a5a', '#8ae86a', i, thick=.07).move(x, 0, z))
                if i % 2 == 0:
                    for k in range(3):
                        a = i*1.3+k*2.1; h = .42+.18*k
                        r.put(pill('Leaf', .022, h, '#3aa85a', 6).move(x+.3*cos(a), 0, z+.3*sin(a))+flower(.17, ('#ffffff', '#ffb0e0', '#c0b0ff', '#ffe070')[(i+k) % 4], GOLD, 5, .3).turn(x=.5).move(x+.3*cos(a), h, z+.3*sin(a)))
        for i, (x, z, k) in enumerate(((4.0, -2.7, .34), (5.8, 1.7, .50), (5.4, 6.9, .42), (4.6, 11.2, .5), (6.2, -1.5, .60))):
            r.put(pebble('Stone', k*1.3, k*.8, k, '#5a5cb0', '#b0b0f0', i+7*(s > 0)).move(s*x, k*.3, z))
    # They dance here at night, and where they have danced mushrooms grow in a ring.
    for i in range(26):
        a = tau*i/26
        x, z = 3.55*sin(a), 1.0-3.55*cos(a)
        if z < 2.6:
            with coarse(.6):
                r.put(toadstool(.24+.10*(i % 3), .15+.04*(i % 2), ('#ff5a5a', '#ffb0a0')[i % 2], '#ffffff', i, n=5).move(x, 0, z), 'First')
    r.put(old_tree().move(0, 0, -7.2), 'First')
    for x, y, z, k, t in ((-4.0, 4.75, -5.6, 1.15, .35), (-2.75, 4.65, -4.9, 1.0, .1), (4.1, 4.85, -5.6, 1.1, -.3)):
        r.put(shirt(k).turn(y=t).move(x, y, z)+sausage('Cloth', [(x, y+.8, z), (x, y-.05, z)], .02, CREAM, 5), 'First')
    for x, y, z in ((2.3, 4.5, -4.6), (-5.6, 4.6, -5.4), (5.7, 4.8, -5.5)):
        r.put(sausage('Gloss', [(x, y+.8, z), (x, y, z)], .015, STRAW, 5)+lantern(1.2).move(x, y, z), 'First')
    r.put(fountain().turn(y=1.05).move(-5.9, 0, .1), 'First')
    # Three old stones with a fourth on top.
    for x, z, h, t in ((5.2, -.9, 1.9, .2), (6.6, .3, 2.0, -.1), (6.5, -1.5, 1.8, .4)):
        r.put(bun('Stone', .85, h, .62, two('#5a52a8', '#a8a0e4', 0, h), .8, 7, .12).turn(y=t, z=.05).move(x, h/2-.1, z), 'First')
    r.put(bun('Stone', 2.7, .55, 2.5, two('#7a70c0', '#c8c0f4', -.2, .2), .9, 8, .15).turn(z=-.06).move(6.0, 2.0, -.7), 'First')
    with coarse(.45):
        for i, (x, z, h) in enumerate(((-7.8, 4.6, 5.2), (7.9, 5.2, 5.6), (-8.2, 10.2, 5.6), (8.2, 10.6, 5.0), (-3.4, 15.2, 5.4), (3.8, 15.6, 5.8), (-9.4, -4.2, 6.), (9.6, -4.4, 6.2))):
            r.put(puff_tree(h, i+3, '#1a7a88', '#5ad0a0', ('#4a2a5a', '#8a5a8a'), 4, 1.1, 'Leaf').move(x, 0, z), 'First')
            r.put(puff_tree(h*.86, i+3, '#ff8ac0', '#ffe4f0', ('#5a3466', '#a86a9a'), 5, 1.).move(x, 0, z), 'Second')
    # In spring: an orchard in bloom, and everybody ties a red and a white thread to it.
    trees = ((-3.9, -4.6, 4.6), (4.0, -4.8, 4.9), (-6.0, .2, 4.3), (6.1, .3, 4.5), (0.2, -8.6, 5.6))
    for i, (x, z, h) in enumerate(trees):
        with coarse(.8):
            r.put(puff_tree(h, i+21, '#ff8ac0', '#fff0f6', ('#5a3466', '#a86a9a'), 6, 1.1).move(x, 0, z), 'Second')
        for k in range(9):
            a = tau*k/9+i; d = h*q.uniform(.20, .36)
            y = h*q.uniform(.50, .64)
            with coarse(.65):
                r.put(pair_of(.95).turn(y=-a+pi/2).move(x+d*cos(a), y, z+d*sin(a)), 'Second')
    r.put(nest(3.7).turn(y=.5).move(-1.75, 0, -5.6), 'Second')
    for x, z, c in ((-5.0, -2.2, '#ffd23c'), (5.2, -2.1, '#ffb84a'), (5.0, 3.2, '#ffd23c'), (-5.0, 3.6, '#ffb84a')):
        r.put(hive(c).turn(y=math.atan2(-x, 5-z)).move(x, 0, z), 'Second')
    for s in (-1, 1):
        for i in range(16):
            z = -3.0+1.02*i
            r.put((bun('Gloss', .24, .95, .10, '#fff4ea', .8, 5).move(0, .48, 0)+turned_('Gloss', [(0, .94), (.115, .94), (0, 1.12)], '#fff4ea', 4, 4)).turn(y=pi/2).move(s*(7.2+.02*(i-7)**2), 0, z), 'Second')
        for y in (.32, .68):
            r.put(sausage('Gloss', [(s*(7.12+.02*(i-7)**2), y, -3.0+1.02*i) for i in range(16)], .045, '#ffe8d8', 6), 'Second')
    r.write('lower/meadow.glb', reach=1.1, samples=32, no_bake=('Glow', 'Distant', 'Glass'))


# --- The mine --------------------------------------------------------------------------------------------------------

def cluster(seed, n, size, lo, hi, spread=.6, sides=6):
    """Crystals that grow out of one spot, the biggest in the middle."""
    q = random.Random(seed)
    o = Shape()
    for i in range(n):
        t = i/max(1, n-1)
        h = size*(1.-.62*t)*q.uniform(.85, 1.1); a = i*2.4+q.uniform(-.3, .3)
        lean = spread*(.12+.95*t)
        o += crystal('Crystal', h, h*q.uniform(.15, .20), lo, hi, sides, seed*13+i, .74).turn(x=lean).turn(y=a).move(size*.18*t*sin(a), -.06*size, size*.18*t*cos(a))
    return o


def salt(seed, n, size, lo='#e8b8d0', hi='#ffffff'):
    """Salt grows in cubes, one out of the other."""
    q = random.Random(seed)
    o = Shape()
    for i in range(n):
        k = size*q.uniform(.35, 1.)*(1.-.45*i/n); a = i*2.4
        o += bun('Gloss', k, k, k, two(lo, hi, -k*.4, k*.4), .12, 4, .0).turn(x=q.uniform(-.5, .5), y=q.uniform(0, 1.5), z=q.uniform(-.4, .4)).move(size*.62*cos(a)*(i/n)**.5*1.3, k*.36+.25*size*q.random(), size*.62*sin(a)*(i/n)**.5*1.3)
    return o


def support(w, h, z, seed=0):
    """Three timbers that hold up the mountain."""
    q = random.Random(seed)
    o = Shape()
    for s in (-1, 1):
        o += beam((s*w/2, -.1, z), (s*(w/2-.35), h, z), .50)+beam((s*(w/2-.25), h*.72, z), (s*(w/2-1.35), h-.05, z), .30)
        o += ring('Iron', .33, .05, '#7a7ab8', 4, 6).turn(y=pi/4).move(s*(w/2-.10), h*.30, z)
    return o+beam((-w/2-.25, h+.10, z), (w/2+.25, h+.02, z), .56)


def cart(lo, hi, seed=0):
    """A mine cart, full to the brim. It looks along Z."""
    o = grid('Iron', lambda u, v: ((.52+.14*v)*np.sign(cos(tau*u))*abs(cos(tau*u))**.45, .34+.72*v, (.74+.18*v)*np.sign(sin(tau*u))*abs(sin(tau*u))**.45), 40, 6, two('#4a4a9a', '#9a9ad8', .3, 1.05), True)
    o += tube('Iron', [((.67)*np.sign(cos(t))*abs(cos(t))**.45, 1.06, .93*np.sign(sin(t))*abs(sin(t))**.45) for t in np.linspace(0, tau, 40)[:-1]], .06, '#c0c0f0', 7, True)+bun('Iron', 1.0, .14, 1.5, '#4a4a9a', .5, 5).move(0, .32, 0)
    for s in (-1, 1):
        for z in (-.48, .48):
            o += (ring('Iron', .17, .055, '#8a8ad0', 20, 7)+ball('Gilt', .09, .05, .09, GOLD, 10, 6)).turn(z=pi/2).move(s*.50, .20, z)
    o += ball('Stone', .60, .25, .84, '#6a5aa8', 20, 7, 0.).move(0, .86, 0)
    q = random.Random(seed)
    for i in range(7):
        a = i*2.4
        o += cluster(seed+i, 3, .55, lo, hi, .8).turn(y=q.uniform(0, 6)).move(.30*cos(a)*(i/7)**.5, 1.0, .5*sin(a)*(i/7)**.5)
    return o


def pickaxe():
    o = sausage('Wood', [(0, 0, 0), (0, 1.15, 0)], [.045, .055], BARK, 8)
    return o+sausage('Iron', [(-.52, .92, 0), (-.25, 1.12, 0), (0, 1.17, 0), (.25, 1.12, 0), (.52, .92, 0)], [.02, .055, .075, .055, .02], '#b0b0e8', 8, 12)


def mine():
    r = Room('CrystalMine')
    r.node('First'); r.node('Second'); r.node('Lamp', (0, 5.3, 4.9))
    r.put(dome('Stone', 9.2, 13.8, 7.5, lambda v: mix(mix('#2a2270', '#6a58c8', ease(-.5, 3.6, v[:, 1])), '#3a2a90', ease(4.4, 7., v[:, 1])), 5.8, seed=8, lumps=.42, steep=.36))
    q = random.Random(5)
    # Boulders at the foot of the walls.
    for i in range(40):
        a = tau*(i+.5)/40+q.uniform(-.04, .04)
        if abs(a-pi) < .22 or a < .36 or a > tau-.36:
            continue
        k = q.uniform(.45, 1.0)
        x, z = 7.9*sin(a), 4.6-9.0*cos(a)
        with coarse(.8):
            r.put(pebble('Stone', k*1.2, k*.95, k, '#3a309a', '#8a7ae0', i).move(x, k*.25, z))
    # The vein: a hole in the wall as high as a church, and it is full of crystals that point at you.
    r.put(tube('Stone', [((2.78+.13*sin(t*5+1))*cos(t), 2.45+(2.78+.11*sin(t*7))*sin(t), -4.55+.10*sin(t*3)) for i, t in enumerate(np.linspace(0, tau, 73)[:-1])], [.50+.09*sin(i*.7)+.05*sin(i*1.9) for i in range(72)], '#7a6ad8', 12, True))
    r.put(grid('Stone', lambda u, v: (2.75*(1-v**2.2)*cos(tau*u), 2.45+2.75*(1-v**2.2)*sin(tau*u), -4.6-2.0*sin(pi/2*v)), 34, 7, two('#2a1a70', '#4a2aa0', 0, 5), True).flip())
    colours = (('#8a2ad8', '#ff9af0'), ('#3a4ae8', '#9ae8ff'), ('#c02a9a', '#ffc0e8'), ('#5a2ae0', '#d0b0ff'))
    for i in range(44):
        a = i*2.399963; d = 2.55*sqrt((i+.6)/44)
        x, y = d*cos(a), 2.45+d*sin(a)
        h = (1.05+.95*(d/2.55))*q.uniform(.75, 1.15)
        aim = np.array([-x*.55, (2.3-y)*.55, 2.6]); aim /= np.linalg.norm(aim)
        side = np.cross([0, 1., 0], aim); side /= np.linalg.norm(side); up = np.cross(aim, side)
        m = np.stack([side, aim, -up], 1)
        at = np.array([x, y, -4.75-1.7*(1-(d/2.75)**2)**.5])
        r.put(crystal('Crystal', h, h*.17, *colours[i % 4], 6, i, .74).map(lambda v, m=m, at=at: v@m.T+at), 'First')
    r.put(ball('Glow', .62, .62, .20, lambda v: mix('#ffffff', '#ff8af0', np.clip(np.hypot(v[:, 0], v[:, 1])/.62, 0, 1)), 26, 8).move(0, 2.45, -6.35))
    # Clusters along the walls.
    spots = ((-4.7, -2.2, 1.7, .5), (4.9, -2.3, 1.9, -.4), (-6.1, .9, 1.6, .6), (6.3, .5, 1.3, -.6), (-6.5, 4.9, 2.0, .5), (6.6, 4.4, 1.7, -.5), (-6.2, 9.0, 1.7, .4), (6.3, 8.8, 2.0, -.5), (-3.9, 12.4, 1.5, .2), (4.1, 12.5, 1.7, -.2), (-4.35, .4, .7, .3), (4.5, 2.6, .75, -.3), (-4.6, 7.2, .8, .3))
    for i, (x, z, k, lean) in enumerate(spots):
        r.put(cluster(i+3, 8, k, *colours[i % 4]).turn(z=-lean*.35).move(x, 0, z), 'First')
        r.put(salt(i+3, 9, k*.62).move(x, 0, z), 'Second')
    for i in range(14):
        a = q.uniform(-2.6, 2.6); y = q.uniform(2.6, 4.6)
        x, z = 7.9*sin(a), 4.6-9.0*cos(a)
        r.put(cluster(40+i, 5, q.uniform(.6, 1.0), *colours[i % 4], .9).turn(x=1.25).turn(y=-a).move(x, y, z), 'First')
    # Timbers, a track, a cart, lamps and tools.
    for z, w, h in ((-3.3, 8.6, 4.75), (2.6, 9.9, 4.95), (8.6, 9.9, 4.95)):
        r.put(support(w, h, z))
    for s in (-1, 1):
        r.put(sausage('Iron', [(4.05+s*.36, .10, z) for z in (-3.6, 2., 7., 13.)], .055, '#b0b0e8', 7))
    for i in range(21):
        r.put(bun('Wood', 1.15, .10, .26, '#8a4a54', .5, 4).move(4.05, .03, -3.4+.80*i))
    r.put(cart('#c02a9a', '#ffc0e8', 3).turn(y=.0).move(4.05, .02, -.95))
    for x, y, z in ((-3.3, 4.25, -3.0), (3.3, 4.25, -3.0), (-3.7, 4.45, 2.9), (3.7, 4.45, 2.9), (-3.7, 4.45, 8.9), (3.7, 4.45, 8.9)):
        r.put(sausage('Gloss', [(x, y+.45, z), (x, y, z)], .02, STRAW, 5)+lantern(1.25).move(x, y, z))
    for x, z, t in ((-4.45, -2.9, -.35), (-4.85, 3.1, -.30), (4.95, 8.2, .3)):
        r.put(pickaxe().size(1.25).turn(z=t).move(x, 0, z))
    r.put(barrel(.42, 1.0, '#8a2a3a', '#e0503a').move(-5.2, 0, -1.0)+barrel(.40, .95, '#8a2a3a', '#e0503a').move(-5.0, 0, 6.0))
    r.put(support(5.4, 4.3, 14.6)); r.put(support(5.0, 4.1, 16.4))
    r.put(grid('Stone', lambda u, v: ((2.5-.5*v)*cos(tau*u), 1.7+(2.5-.5*v)*sin(tau*u), 14.7+3.4*v), 30, 4, lambda v: mix('#3a2a90', '#0c0830', ease(14.7, 18., v[:, 2])), True)); r.put(ball('Void', 2.2, 2.2, .1, '#0c0830', 24, 7).move(0, 1.7, 17.9))
    # Deeper down there is only salt: lamps of salt, and a lake that has forgotten how to move.
    o = Shape()
    for d, y, n in ((1.15, 0, 12), (.72, .42, 8)):
        o += ring('Gloss', d, .07, '#ffe8f0', 28, 7).move(0, y, 0)
        for i in range(n):
            a = tau*i/n
            o += crystal('Crystal', .42, .055, '#ffd0e0', '#ffffff', 5, i, .8).turn(x=pi).move(d*cos(a), y-.05, d*sin(a))+ball('Glow', .06, .10, .06, '#fff0c0', 8, 6).move(d*cos(a), y+.16, d*sin(a))
    r.put(o+sausage('Gloss', [(0, .4, 0), (0, 1.7, 0)], .05, '#ffe8f0', 7), 'Lamp'); r.nodes['Lamp'] = ((0, 5.0, 4.9), 'Second')
    for i in range(38):
        a, d = q.uniform(0, tau), q.uniform(1.6, 7.2)
        x, z = d*sin(a), 4.6-1.15*d*cos(a)
        h = q.uniform(.5, 1.7)
        r.put(turned_('Gloss', [(0, -h), (.07, -h*.8), (.17, -h*.35), (.30, 0), (0, .1)], two('#ffffff', '#e8b0d0', -h, 0), 12, 10).move(x, 6.75-.055*d*d, z), 'Second')
    for i in range(30):
        a = i*2.4; d = 2.5*sqrt((i+.6)/30); k = q.uniform(.60, 1.05)
        r.put(bun('Gloss', k, k, k, two('#e8a8cc', '#fff6fa', -k*.4, k*.4), .12, 4, 0.).turn(x=q.uniform(-.4, .4), y=q.uniform(-.4, .4), z=q.uniform(0, 1.5)).move(d*cos(a), 2.45+d*sin(a), -5.0-1.4*(1-(d/2.75)**2)**.5), 'Second')
    r.write('lower/crystal_mine.glb', reach=1.2, samples=32, no_bake=('Glow', 'Distant'))


# --- Under the bed ---------------------------------------------------------------------------------------------------

def bed_leg(h=6.4):
    return turned_('Wood', [(0, 0), (.98, 0), (1.04, .38), (.72, .80), (.62, 1.7), (.94, 2.7), (1.0, 3.5), (.74, 4.4), (.68, 5.3), (1.0, h-.1), (0, h)], two('#4a2050', '#c86a4a', -.5, 3.6), 34, 34)+ring('Gilt', .76, .12, GOLD, 30, 8).move(0, .84, 0)+ring('Gilt', .78, .10, GOLD, 30, 8).move(0, 4.36, 0)


def quilt(w, fold, lift, top, low, seed=0, n=40, m=16):
    """A blanket that hangs down, made of patches. `lift` pulls it up in the middle."""
    q = random.Random(seed)
    tones = [rgb(c) for c in ('#f0344a', '#ffc23c', '#3a7af0', '#fff0dc', '#8a4af0', '#1fb8b0')]
    def foot(u):
        return low+lift*exp_(-((u-.5)/.24)**2)
    def at(u, v):
        return (w*(u-.5), top+(foot(u)-top)*v+.05*sin(u*31), fold*sin(u*tau*7+.8*sin(v*3))*(.35+.65*v)+.25*v)
    # Every patch is a piece of its own, so that the colours do not run into each other.
    across, down = max(5, int(w/.95)), max(3, int((top-low)/.86))
    o = Shape()
    for i in range(across):
        for j in range(down):
            c = tones[(i*3+j*5+i*j) % 6]
            o += grid('Cloth', lambda a, b: at((i+a)/across, (j+b)/down), max(3, n*2//across), max(2, m//down), lambda v, c=c: np.tile(c, (len(v), 1)))
    o += tube('Gilt', [np.array(at(u, 1.))-np.array([0, .02, 0]) for u in np.linspace(0, 1, n*2)], .075, GOLD, 7)
    for i in range(n):
        x, y, z = at((i+.5)/n, 1.)
        o += turned_('Cloth', [(0, -.34), (.07, -.34), (.05, -.10), (0, 0)], CREAM, 7, 5).move(x, y-.04, z)
    return o


def dust_bunny(r, seed=0):
    """What collects under a bed when nobody sweeps. It looks back."""
    q = random.Random(seed)
    spots = [(0, r*.62, 0, r*.62)]
    for i in range(11):
        a, b = i*2.4, q.uniform(-.5, 1.2)
        spots.append((r*.55*cos(a)*cos(b), r*.62+r*.42*sin(b), r*.55*sin(a)*cos(b), r*q.uniform(.22, .34)))
    o = blob('Snow', spots, two('#7a6ab8', '#cfc4f4', 0, r*1.2), r*.10, r*.10, 700)
    for s_ in (-1, 1):
        o += ball('Glow', r*.12, r*.10, r*.05, '#ffe26a', 10, 6).turn(z=-s_*.35).move(s_*r*.24, r*.72, r*.70)
    return o


def slipper(c, k=1.):
    """It could sleep three of you."""
    o = bun('Cloth', 1.35, .26, 3.3, mix(c, PLUM, .5), .95, 9, .05).move(0, .14, 0)
    o += grid('Cloth', lambda u, v: (.70*cos(pi*u)*(1+.10*sin(pi*v)), .22+.92*sin(pi*u)*(1-.62*v**1.6), .10+1.45*v*(1-.10*(2*u-1)**2)), 22, 12, two(mix(c, PLUM, .3), c, .2, .9))
    o += sausage('Snow', [(.72*cos(pi*u), .24+.94*sin(pi*u), .10) for u in np.linspace(0, 1, 18)], .13, '#fff4e8', 9)
    o += ball('Snow', .24, .24, .24, '#fff4e8', 14, 9).move(0, 1.02, .78)
    return o.size(k)


def toy_block(k, c, d, seed=0):
    o = bun('Gloss', k, k, k, two(mix(c, PLUM, .3), c, -k/2, k*.2), .30, 6)
    for i in range(4):
        o += (star(k*.27, k*.10, d) if (i+seed) % 2 == 0 else ring('Gloss', k*.20, k*.055, d, 18, 7).turn(x=pi/2)).move(0, 0, k*.52).turn(y=pi/2*i)
    return o


def bed():
    r = Room('UnderTheBed')
    r.node('Blanket', (0, 0, 0))
    LO, HI = '#4a2050', '#c86a4a'
    for x, z in ((-5.35, -5.0), (5.35, -5.0), (-5.9, 13.6), (5.9, 13.6)):
        with coarse(1. if z < 0 else .7):
            r.put(bed_leg().move(x, 0, z))
    # The frame, the slats and the mattress over your head.
    r.put(bun('Wood', 10.6, 1.25, .62, two(LO, HI, -.6, .5), .5, 6).move(0, 5.75, -5.0)); r.put(bun('Wood', 11.4, 1.25, .62, two(LO, HI, -.6, .5), .5, 6).move(0, 5.75, 13.6))
    for s_ in (-1, 1):
        r.put(bun('Wood', .60, 1.25, 18.4, two(LO, HI, -.6, .5), .5, 6).move(s_*5.75, 5.75, 4.3))
    for i in range(8):
        r.put(bun('Wood', 11.6, .24, .74, two('#6a3050', '#a85a4a', -.1, .1), .6, 5).move(0, 6.18, -3.5+2.25*i))
    r.put(grid('Cloth', lambda u, v: (-5.7+11.4*u, 6.62-.42*abs(sin(pi*(v*8.2+.35)))*(.4+.6*sin(pi*u)), -4.9+18.4*v), 40, 60, lambda v: mix('#8aa4ff', '#e8ecff', soft_(np.sin(v[:, 0]*6.5)))).flip())
    # The blanket hangs down at the back and on the left. Moonlight falls into the room behind it.
    r.put(quilt(10.4, .20, 1.75, 5.35, 1.15, 3).move(0, 0, -5.35), 'Blanket')
    r.put(quilt(17.5, .22, .7, 5.35, .85, 5, 52, 12).turn(y=pi/2).move(-6.35, 0, 4.4), 'Blanket')
    # The room out there: a window, a chest and the feet of a chair.
    r.put(grid('Distant', lambda u, v: (-16+32*u, -.2+12*v, -19.), 8, 6, two('#2a3ab0', '#5a7af0', 0, 7)))
    r.put(bun('Gloss', 33, 1.0, .4, '#dfe6ff', .5, 5).move(0, .4, -18.8))
    r.put(bun('Glow', 5.2, 6.4, .2, two('#7ab4ff', '#e0f0ff', 1, 6), .2, 6).move(-2.6, 5.4, -18.9))
    for x in (-5.3, -2.6, .1):
        r.put(bun('Gloss', .42, 7.0, .5, '#ffffff', .5, 4).move(x, 5.4, -18.7))
    for y in (2.1, 5.3, 8.7):
        r.put(bun('Gloss', 5.9, .42, .5, '#ffffff', .5, 4).move(-2.6, y, -18.65))
    r.put(ball('Glow', 1.05, 1.05, .1, '#fffbe0', 26, 7).move(-3.7, 4.0, -18.62))
    r.put(bun('Wood', 5.0, 2.3, 2.4, two('#7a2a4a', '#e06a4a', 0, 2), .3, 7).move(4.6, 1.15, -15.4)); r.put(bun('Gilt', .7, .8, .2, GOLD, .5, 5).move(4.6, 1.9, -14.1))
    for x, z in ((-8.2, -11.), (-5.2, -11.), (-8.2, -14.), (-5.2, -14.)):
        r.put(pill('Wood', .30, 9., '#a8584a', 12).move(x, 0, z))
    # On the right stands the wall, with a socket and with a hole that somebody lives in.
    r.put(grid('Gloss', lambda u, v: (7.2, -.1+7*v, -9+25*u), 30, 6, lambda v: mix(mix('#2a3a9a', '#4a62d8', ease(0, 5, v[:, 1])), '#7a92ff', .45*soft_(np.sin(v[:, 2]*4.4)*1.5))).flip())
    r.put(bun('Gloss', .40, 1.55, 25, two('#8a90d8', '#e6eaff', -.7, .3), .4, 6).move(7.05, .70, 3.5))
    hole_ = [(.62*cos(a), .10+.95*sin(a)) for a in np.linspace(0, pi, 16)]+[(-.62, -.05), (.62, -.05)]
    r.put((plate('Glow', hole_, .06, '#ffb84a')+tube('Bark', [(x*1.10, y*1.08, .05) for x, y in hole_[:16]], .10, '#8a4a34', 8)).turn(y=-pi/2).move(6.86, 0, .5))
    r.put((bun('Gloss', 1.5, 1.5, .22, '#f4f4ff', .5, 6)+ring('Gloss', .50, .07, '#c8ccf0', 26, 7).turn(x=pi/2).move(0, 0, .12)+ball('Void', .11, .11, .05, '#1a1040', 12, 6).move(-.22, .06, .13)+ball('Void', .11, .11, .05, '#1a1040', 12, 6).move(.22, .06, .13)+sausage('Void', [(-.16, -.26, .13), (0, -.33, .13), (.16, -.26, .13)], .035, '#1a1040', 6)).turn(y=-pi/2).move(7.05, 3.0, -2.4))
    # Everything that has ever rolled under here.
    r.put(slipper('#ff6ab0').turn(y=.75).move(-4.75, 0, .6)); r.put(slipper('#ff6ab0', .95).turn(y=-.5).move(5.0, 0, 9.6))
    for x, y, z, k, c, d, t in ((-4.7, .62, -2.7, 1.25, TEAL, CREAM, .3), (-3.75, .48, -3.5, .95, RED, GOLD, -.2), (-4.45, 1.72, -2.95, .92, GOLD, RED, .7), (4.9, .55, -2.9, 1.1, BERRY, LEMON, .4), (5.0, .50, 4.9, 1.0, TEAL, CREAM, -.5)):
        r.put(toy_block(k, c, d, int(x*3)).turn(y=t).move(x, y, z))
    pencil = Shape()
    for i in range(6):
        a = tau*i/6
        pencil += bun('Gloss', .20, .20, 4.2, (GOLD, '#ff9a2a')[i % 2], .8, 5).move(.15*cos(a), .15*sin(a), 0)
    pencil += turned_('Wood', [(.30, 0), (.12, .52), (.10, .54)], '#ffe0b0', 16, 6).turn(x=pi/2).move(0, 0, 2.05)+turned_('Gloss', [(.12, .50), (0, .82)], NIGHT, 12, 5).turn(x=pi/2).move(0, 0, 2.05)+turned_('Gloss', [(0, -.5), (.27, -.45), (.30, -.05), (.30, 0)], '#ff8ab0', 16, 8).turn(x=pi/2).move(0, 0, -2.05)+ring('Gilt', .29, .06, GOLD, 18, 6).turn(x=pi/2).move(0, 0, -2.05)
    r.put(pencil.turn(y=-.42).move(5.2, .30, .9))
    for x, z, k, a, b in ((-3.9, -1.0, .42, SKY, HOT), (-5.4, 3.4, .60, MINT, BERRY), (4.0, -1.2, .36, LEMON, RED), (4.5, 7.0, .46, HOT, CREAM), (-4.6, 8.4, .52, SKY, CREAM)):
        r.put(swirl(k, k*2, (a, b), 12, 1.2, 9).turn(x=.5, y=k*7).move(x, k, z))
    # A biscuit, a sock, a book that has been read by torchlight.
    cookie = turned_('Skin', [(0, -.14), (.95, -.14), (1.08, 0), (.95, .16), (0, .18)], two('#b0662a', '#f0a850', -.1, .1), 34, 12)
    q = random.Random(2)
    for i in range(13):
        a, d = i*2.4, .85*sqrt((i+.4)/13)
        cookie += ball('Gloss', .12, .07, .12, '#4a2030', 10, 6).move(d*cos(a), .17, d*sin(a))
    r.put(cookie.turn(x=1.25, y=.5).move(-3.6, .95, -4.55))
    r.put(sausage('Cloth', [(4.7, .45, 6.4), (5.2, .45, 5.6), (5.9, .42, 5.9), (6.2, .45, 7.2), (6.0, .42, 8.3)], [.36, .44, .44, .42, .46], lambda v: mix('#fff0dc', '#3a7af0', soft_(np.sin(v[:, 2]*8+v[:, 0]*3))), 14, 18))
    for s_ in (-1, 1):
        r.put((bun('Gloss', 1.9, .12, 2.5, RED, .5, 5)+bun('Cloth', 1.75, .20, 2.35, CREAM, .3, 5).move(0, -.14, 0)).turn(z=s_*.95).move(-5.2+s_*.62, .82, 6.4))
    for i, (x, z, k) in enumerate(((-6.0, -3.9, .60), (6.0, -4.0, .70), (-5.7, 2.2, .42), (6.1, 2.6, .55), (-5.6, 10.4, .62), (4.6, 11.6, .60), (6.4, -.9, .34), (-3.2, 12.4, .5))):
        r.put(dust_bunny(k, i).turn(y=math.atan2(-x, 5-z)).move(x, 0, z))
    # Cobwebs in the corners.
    for s_ in (-1, 1):
        c = np.array((s_*4.6, 5.1, -4.7)); e = np.array((s_*4.7, 3.0, -4.5)); g = np.array((s_*2.4, 5.15, -4.6))
        for j in range(6):
            t = (j+1)/6.5
            r.put(tube('Snow', hang(c+(e-c)*t, c+(g-c)*t, .10*t, 7), .013, '#dfe8ff', 4))
        for end in (e, g, (e+g)/2):
            r.put(tube('Snow', [c, end], .013, '#dfe8ff', 4))
    r.write('lower/under_bed.glb', reach=1.2, samples=32, no_bake=('Glow', 'Distant', 'Void'))


def soft_(x):
    return np.clip(.5+x*1.6, 0, 1)


# --- The yard of Baba Marta ------------------------------------------------------------------------------------------

def window_(w=.95, h=1.25, light='#ffd88a', shut='#1f8ab0'):
    o = bun('Glow', w, h, .08, light, .2, 5)+bun('Wood', .09, h, .14, '#6a3a2a', .5, 4)+bun('Wood', w, .09, .14, '#6a3a2a', .5, 4)
    for s_ in (-1, 1):
        o += bun('Wood', .12, h+.22, .18, '#7a4430', .5, 4).move(s_*(w/2+.04), 0, 0)+bun('Wood', w*.46, h+.10, .10, shut, .4, 5).turn(y=-s_*.30).move(s_*(w*.80), 0, .10)
        o += bun('Wood', w+.30, .12, .20, '#7a4430', .5, 4).move(0, s_*(h/2+.05), 0)
    return o


def old_house():
    """Her house. On its left side it is still February."""
    o, ice, bloom = Shape(), Shape(), Shape()
    o += bun('Stone', 8.0, 2.5, 3.4, two('#8a80b8', '#d8d0ec', 0, 2.), .25, 8, .02).move(0, 1.2, 0)
    q = random.Random(8)
    for i in range(34):
        x, y = q.uniform(-3.8, 3.8), q.uniform(.25, 2.2)
        if abs(x) > .95:
            o += pebble('Stone', q.uniform(.20, .34), q.uniform(.14, .20), .10, '#8a80b8', '#ece6ff', i).move(x, y, 1.70)
    o += bun('Wood', 9.4, .34, 4.2, '#7a4430', .4, 5).move(0, 2.62, .25)
    o += bun('Gloss', 9.1, 2.5, 3.9, two('#f0d8d8', '#fffaf2', 2.6, 4.), .16, 8, .02).move(0, 3.95, .25)
    for x in (-4.5, -2.7, -.9, .9, 2.7, 4.5):
        o += bun('Wood', .20, 2.5, .16, '#7a4430', .4, 4).move(x, 3.95, 2.22)
        o += beam((x, 2.0, 1.75), (x, 2.60, 2.25), .20, '#5a2e2a', '#8a5030')
    for x in (-3.6, -1.8, 1.8, 3.6):
        o += window_().move(x, 4.0, 2.22)
    o += window_(1.05, 1.25).move(0, 4.0, 2.22)
    for x in (-2.6, 2.6):
        o += window_(.8, .8, '#ffc870').move(x, 1.35, 1.76)
    # A heavy door with an arch.
    o += plate('Wood', [(-.72, 0), (.72, 0), (.72, 1.45)]+[(.72*cos(a), 1.45+.50*sin(a)) for a in np.linspace(0, pi, 12)]+[(-.72, 1.45)], .16, two('#6a2a2a', '#c05a3a', 0, 1.8), .02, .04).move(0, -.02, 1.66)
    for x in (-.36, 0, .36):
        o += bun('Wood', .05, 1.7, .05, '#4a1a24', .5, 4).move(x, .92, 1.86)
    o += ring('Gilt', .10, .028, GOLD, 16, 6).turn(x=pi/2).move(.42, .95, 1.90)
    # The roof: fat tiles, row over row.
    rows, cols = 7, 17
    for k in range(rows):
        t = k/rows
        y, z = 5.25+2.0*t, 2.75-2.6*t
        w = 10.6*(1-.36*t)
        for i in range(cols):
            x = (i+.5*(k % 2)-(cols-1)/2-.25)*w/cols
            c = mix('#c8442a', '#ff8a5a', q.random())
            o += bun('Gloss', w/cols*.98, .24, .62, c, .8, 4).turn(x=.62).move(x, y, z)
    o += sausage('Gloss', [(-3.5, 7.35, .05), (3.5, 7.35, .05)], .20, '#a8342a', 9)
    for s_ in (-1, 1):
        o += grid('Gloss', lambda u, v: (s_*(5.3-1.9*v), 5.15+2.2*v, (2.7-5.2*u)*(1-.95*v)), 6, 6, '#c8442a')
    o += bun('Stone', .85, 2.0, .85, two('#c8b8dc', '#fff4f0', 6.4, 8.), .3, 5).move(2.4, 7.1, .1)+bun('Wood', 1.1, .16, 1.1, '#7a4430', .5, 4).move(2.4, 8.12, .1)
    # Snow on the left half, and icicles along its edge.
    for k in range(rows):
        t = k/rows
        w = 10.6*(1-.36*t)
        ice += bun('Snow', w*.50, .34, .80, '#f6f4ff', .95, 7).turn(x=.62).move(-w*.25-.1, 5.42+2.0*t, 2.80-2.6*t)
    ice += sausage('Snow', [(-3.6, 7.6, .05), (0, 7.58, .05)], .30, '#ffffff', 10)
    for i in range(12):
        l = q.uniform(.35, .95)
        ice += turned_('Ice', [(0, -l), (.05, -l*.6), (.10, -.08), (0, 0)], '#c8ecff', 8, 7).move(-5.1+.42*i, 5.12, 2.98)
    for x in (-3.6, -1.8):
        ice += bun('Snow', 1.25, .22, .42, '#ffffff', .95, 5).move(x, 3.36, 2.42)
    # On the right half everything is in bloom.
    for x in (1.8, 3.6):
        for k in range(6):
            bloom += bush(4, .32, .12, '#2a9a5a', '#9ae86a', k, thick=.06).move(x+(k-2.5)*.20, 3.34, 2.42)+flower(.13, (RED, '#ff9ad0', '#ffd23c')[k % 3], GOLD, 5, .3).turn(x=.7).move(x+(k-2.5)*.20, 3.62, 2.56)
    for i in range(20):
        t = i/19
        x = 4.55-.35*sin(t*9); y = .2+5.0*t
        bloom += ball('Leaf', .20, .17, .10, ('#2a9a5a', '#5ac86a')[i % 2], 9, 6).move(x+.16*sin(i*2.4), y, 2.36)
        if i % 3 == 0:
            bloom += flower(.15, '#c89aff', GOLD, 5, .3).turn(x=1.2).move(x+.2*cos(i), y, 2.48)
    return o, ice, bloom


def snowman(k, hat_, seed=0, grim=1.):
    """One of her two brothers, January and February. They have come to stay a little longer."""
    o = ball('Snow', .95, .84, .95, two('#b8c4f8', '#ffffff', -.6, .5), 26, 14).move(0, .72, 0)+ball('Snow', .68, .62, .68, two('#b8c4f8', '#ffffff', 1.3, 2.), 24, 13).move(0, 1.82, 0)
    for s_ in (-1, 1):
        o += ball('Void', .095, .11, .05, '#1a1040', 12, 7).move(s_*.22, 1.94, .60)
        o += sausage('Void', [(s_*.08, 2.06, .64), (s_*.24, 2.15+.06*grim, .60), (s_*.40, 2.16+.10*grim, .48)], [.030, .045, .018], '#1a1040', 7, 6)
        o += sausage('Bark', [(s_*.70, 1.10, .2), (s_*1.10, 1.30, .35), (s_*1.42, 1.22, .55)], [.05, .042, .03], ROOT, 7, 8)+sausage('Bark', [(s_*1.22, 1.29, .42), (s_*1.42, 1.44, .50)], .025, ROOT, 6)
    o += turned_('Gloss', [(.10, 0), (.06, .30), (0, .52)], '#ff8a2a', 12, 8).turn(x=pi/2).move(0, 1.80, .62)
    for i in range(5):
        o += ball('Void', .045, .045, .04, '#1a1040', 8, 6).move((i-2)*.12, 1.50+.03*abs(i-2)**1.4, .60)
    for y in (.62, .98):
        o += ball('Void', .075, .075, .05, '#1a1040', 10, 6).move(0, y, .93)
    if hat_ == 0:
        o += turned_('Gloss', [(0, 0), (.42, 0), (.44, .14), (.40, .62), (.42, .66), (0, .68)], '#7a7ad8', 24, 12).move(0, 2.28, -.02).turn(z=.05)
    else:
        o += turned_('Cloth', [(.60, 0), (.62, .16), (.46, .50), (.20, .74), (0, .80)], RED, 22, 12).move(0, 2.16, -.05)+ball('Snow', .15, .15, .15, '#ffffff', 12, 8).move(0, 3.0, -.05)+ring('Snow', .58, .12, '#ffffff', 24, 8).move(0, 2.20, -.05)
    o += ring('Cloth', .60, .12, (RED, '#3a7af0')[hat_], 24, 8, .8).move(0, 1.36, 0)+bun('Cloth', .24, .75, .12, (RED, '#3a7af0')[hat_], .6, 5).move(.28, 1.02, .82)
    return o.size(k)


def fir(h, seed=0):
    """A fir with snow on every storey."""
    o = pill('Bark', h*.045, h*.24, ROOT, 9)
    for k in range(4):
        t = k/4
        w = h*.30*(1-.74*t); y = h*(.16+.20*k)
        o += turned_('Leaf', [(0, y), (w, y), (w*1.03, y+h*.03), (w*.42, y+h*.20), (0, y+h*.27)], two('#14507a', '#2a8aa8', y, y+h*.2), 20, 9)
        o += turned_('Snow', [(w*1.01, y+h*.035), (w*.86, y+h*.075), (w*.40, y+h*.215), (0, y+h*.285)], '#ffffff', 20, 7)
    return o


def yard():
    r = Room('MartaYard')
    r.node('Smoke', (2.4, 8.3, -8.5))
    house, ice, bloom = old_house()
    r.put((house+ice+bloom).move(0, -.05, -8.6))
    # Hills: white ones on the left, green ones on the right.
    q = random.Random(12)
    for k, (dist, n, wide, tall) in enumerate(((20, 12, 7.5, 4.0), (33, 13, 12., 8.5))):
        for i in range(n):
            a = tau*(i+.5*k)/n
            x, z = dist*sin(a), 2-dist*cos(a)
            w, h = wide*q.uniform(.9, 1.2), tall*q.uniform(.75, 1.15)
            lo, hi = (('#7a8ae8', '#f0f4ff') if x < 0 else ('#2a9a8a', '#a0e87a'))
            r.put(ball('Distant', w, h, w*.8, two(mix(lo, '#7a8af0', .3*k), mix(hi, '#a8b4ff', .3*k), 0, h), 26, 9, 0.).move(x, -1.6-.7*k, z))
    # Winter.
    for x, z, h in ((-8.0, -5.4, 5.4), (-6.4, -2.4, 3.8), (-9.2, .6, 5.6), (-8.2, 5.4, 4.8), (-7.4, 10.4, 5.4), (-4.4, 14.6, 5.)):
        with coarse(.8):
            r.put(fir(h, int(x)).move(x, 0, z))
    r.put(snowman(1.05, 0, 1, 1.).turn(y=.85).move(-4.85, 0, -1.7)); r.put(snowman(.82, 1, 2, .6).turn(y=1.15).move(-5.5, 0, .9))
    for i, (x, z, w, d, h) in enumerate(((-6.2, -3.6, 4.0, 3.0, .55), (-7.0, 2.6, 3.2, 5.0, .7), (-6.2, 8.4, 3.2, 5.0, .6), (-3.6, -5.6, 3.4, 1.8, .40), (-4.6, 13.0, 4.6, 3.0, .7))):
        r.put(flour(w, d, h, i).move(x, -.05, z))
    # Spring.
    for i, (x, z, h) in enumerate(((7.0, -4.4, 4.9), (6.4, .8, 4.4), (7.8, 5.8, 5.0), (6.6, 10.8, 4.6), (4.2, 14.8, 5.0))):
        with coarse(.75):
            r.put(puff_tree(h, i+31, '#ff8ac0', '#fff0f6', ('#5a3466', '#a86a9a'), 6, 1.1).move(x, 0, z))
        for k in range(8):
            a = tau*k/8+i; d = h*q.uniform(.20, .36)
            with coarse(.6):
                r.put(pair_of(.95).turn(y=-a+pi/2).move(x+d*cos(a), h*q.uniform(.50, .62), z+d*sin(a)))
    r.put(hive('#ffd23c').turn(y=-.8).move(5.0, 0, -2.6)); r.put(hive('#ffb84a').turn(y=-1.).move(5.6, 0, -1.2))
    for i in range(17):
        z = -3.2+.95*i
        x = 4.75+.45*abs(sin(i*1.9))
        with coarse(.55):
            r.put(bush(8, .60+.2*(i % 3 == 0), .16, '#2a9a4a', '#a8f06a', i, thick=.07).move(x, 0, z))
            for k in range(3):
                a = i*1.3+k*2.1; h = .40+.16*k
                r.put(pill('Leaf', .022, h, '#3aa85a', 6).move(x+.3*cos(a), 0, z+.3*sin(a))+flower(.17, ('#ff5a7a', '#ffd23c', '#ffffff', '#c89aff')[(i+k) % 4], GOLD, 5, .3).turn(x=.5).move(x+.3*cos(a), h, z+.3*sin(a)))
    for i in range(14):
        z = -2.4+1.1*i
        k = .16+.05*(i % 3)
        r.put(pebble('Snow', k*2.4, k*1.3, k*2., '#c0c8f8', '#ffffff', i).move(-4.6-.3*sin(i*2.1), .02, z))
    # Her washing hangs between the seasons.
    for s_ in (-1, 1):
        r.put(pill('Wood', .10, 3.5, '#a8705a', 9).move(s_*3.7, 0, -5.4))
    line = hang((-3.7, 3.35, -5.4), (3.7, 3.35, -5.4), .30, 20)
    r.put(tube('Gloss', line, .020, CREAM, 5))
    for i, (x, c, d) in enumerate(((-2.9, RED, '#ffffff'), (-2.0, '#ffffff', RED), (2.0, RED, '#ffffff'), (2.9, '#ffffff', RED))):
        y = 3.35-.30*(1-(x/3.7)**2)
        r.put(grid('Cloth', lambda u, v: (x+.34*(2*u-1)*(1+.08*v), y-.95*v, -5.4+.07*sin(u*9+v*3)*v), 10, 8, lambda v, c=c, d=d, y=y: mix(c, d, soft_(np.sin((y-v[:, 1])*19)))))
    r.put(nest(.1).size(.9).move(2.4, 8.05, -8.5))
    r.put(old_well().turn(y=.5).move(-4.7, 0, 5.2))
    r.write('lower/marta_yard.glb', reach=1.1, samples=32, no_bake=('Glow', 'Distant', 'Void', 'Ice'))


def old_well():
    o = Shape()
    for k in range(3):
        for i in range(10):
            a = tau*(i+.5*(k % 2))/10
            o += bun('Stone', .50, .32, .30, ('#8a80c8', '#b8b0ec')[(i+k) % 2], .6, 4).move(0, .16+.31*k, .74).turn(y=a)
    o += ball('Void', .60, .02, .60, '#14104a', 20, 4).move(0, .80, 0)
    for s_ in (-1, 1):
        o += pill('Wood', .08, 2.1, '#8a5040', 8).move(s_*.78, 0, 0)
    o += pill('Wood', .07, 1.5, '#a86a50', 8).turn(z=pi/2).move(.75, 1.75, 0)
    for s_ in (-1, 1):
        o += bun('Snow', 1.95, .16, .95, '#ffffff', .8, 6).turn(x=s_*.62).move(0, 2.32, s_*.36)
    return o+tube('Gloss', [(0, 1.7, 0), (0, 1.25, 0)], .02, STRAW, 5)+turned_('Wood', [(0, 0), (.17, 0), (.21, .32), (0, .30)], BARK, 14, 7).move(0, .95, 0)


if __name__ == '__main__':
    (ART/'lower').mkdir(exist_ok=True)
    for name in sys.argv[1:] or ('cellar', 'mill', 'meadow', 'mine', 'bed', 'yard'):
        globals()[name]()
