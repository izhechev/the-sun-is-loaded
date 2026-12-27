# Daybreak Roof, where the second boss lives: a round terrace on top of the highest house of a town that is still asleep.
# In front of it a turret with a pointed roof, and on that the weathervane he sits on. The arrow of the vane is a part of
# its own, because he swings it around. Chimneys, washing on a line, and the roofs of the town below.
from toy import *

MID, R = (0, 0, 4.8), 5.6
PEAK = (0, -1.95)                   # the turret: x and z
CORAL, BRICK, PLUM, LILAC, GOLD, CREAM, NIGHT, TEAL = '#ff6a4a', '#d83a4a', '#5a2a86', '#a88cff', '#ffc23c', '#ffe6c4', '#2a1a66', '#2ab8a8'
rng = random.Random(77)


def around(a, r, y=0.):
    """A point on a circle around the middle of the terrace. 0 is toward the boss."""
    return MID[0]+r*sin(a), y, MID[2]-r*cos(a)


def scales(r0, r1, y0, y1, rows, wide, lo, hi, arc=(0, tau), thick=.12):
    """A pointed roof of fat round tiles, row over row. From (r0, y0) at the foot to (r1, y1) at the top."""
    o = Shape()
    lean = math.atan2(r0-r1, y1-y0)
    for j in range(rows):
        t = (j+.2)/rows
        rad, y = r0+(r1-r0)*t, y0+(y1-y0)*t
        n = max(5, round((arc[1]-arc[0])*rad/wide))
        long = math.hypot(r0-r1, y1-y0)/rows*.86
        w = (arc[1]-arc[0])*rad/n*.62
        for i in range(n):
            a = arc[0]+(arc[1]-arc[0])*(i+.5*(j % 2))/n
            c = mix(lo, hi, .15+.7*t+.15*(i % 2))
            o += ball('Gloss', w, long, thick, tuple(c), 12, 8).turn(x=-lean).move(0, y, rad+.03).turn(y=a)
    return o


def tile(r):
    """One loose tile. They fly when he hits the roof with his beak."""
    r.node('Tile', (0, 0, 0))
    r.put(bun('Gloss', .21, .095, .27, CORAL, .85, 14).move(0, -.047, 0)+bun('Gloss', .15, .05, .20, CREAM, .85, 12).move(0, .030, 0), 'Tile')


def terrace(r):
    x, _, z = MID
    n = 34
    for i in range(n):
        a = tau*(i+.5)/n
        r.put(bun('Gloss', tau*R/n*.95, .42, .54, CORAL if i % 2 else CREAM, .9, 6).turn(y=-a).move(*around(a, R-.02, -.08)))
    r.put(ring('Gilt', R+.22, .10, GOLD, 96, 10).move(x, -.30, z))
    # The house under it: a round tower with a belt of windows.
    r.put(turned_('Stone', [(R+.16, -.34), (R-.20, -.9), (R-.36, -2.4), (R-.44, -5.0), (R-.20, -8.0), (R+.1, -8.6)], two(NIGHT, PLUM, -7., -.6), 44, 22).move(x, 0, z))
    for i in range(14):
        a = tau*(i+.5)/14
        r.put((ball('Glow', .34, .46, .06, two('#ff9a3c', '#ffe6a0', -.4, .4), 18, 8)+ring('Gloss', .40, .09, CREAM, 26, 8).turn(x=pi/2).size(1, 1.32, 1)).turn(y=pi-a).move(*around(a, R-.30, -1.9)))
    # A parapet around the sides and behind you: golden balls and a rail like a sausage. It is low, because the arrow swings over it.
    posts = [s*q for s in (-1, 1) for q in np.linspace(.74, 2.62, 8)]
    for a in posts:
        r.put((bun('Gloss', .42, .30, .42, BRICK, .9).move(0, .06, 0)+ring('Gilt', .150, .045, GOLD, 22, 8).move(0, .20, 0)+ball('Gilt', .150, .130, .150, GOLD, 20, 12).move(0, .29, 0)).move(*around(a, R-.34, .06)))
    for s in (-1, 1):
        r.put(sausage('Gloss', [around(s*q, R-.34, .22) for q in np.linspace(.74, 2.62, 44)], .085, CREAM, 12))


def turret(r):
    x, z = PEAK
    r.put(turned_('Stone', [(1.10, -7.), (1.06, -2.), (1.12, -.72), (1.42, -.52), (1.30, -.40)], two(NIGHT, PLUM, -5., -.5), 34, 20).move(x, 0, z))
    r.put(ring('Gloss', 1.62, .13, CREAM, 48, 10).move(x, -.46, z))
    r.put(turned_('Gloss', [(1.62, -.46), (1.10, -.10), (.55, .26), (.10, .56), (0, .60)], BRICK, 36, 18).move(x, 0, z))
    r.put(scales(1.64, .24, -.44, .54, 4, .60, BRICK, CORAL, thick=.15).move(x, 0, z))
    r.put((ball('Gilt', .21, .19, .21, GOLD, 24, 13).move(0, .64, 0)+pill('Gilt', .085, .52, GOLD, 16).move(0, .60, 0)).move(x, 0, z))


def vane(r):
    """The arrow. In the game its shaft grows, and the point and the feathers move out with it."""
    r.node('Vane', (PEAK[0], .92, PEAK[1]))
    r.node('Shaft', (0, 0, 0), 'Vane'); r.node('Tip', (1.55, 0, 0), 'Vane'); r.node('Fletch', (-1.55, 0, 0), 'Vane')
    r.put(ball('Gilt', .17, .17, .17, GOLD, 22, 13), 'Vane')
    r.put(tube('Gilt', [(-1, 0, 0), (-.5, 0, 0), (0, 0, 0), (.5, 0, 0), (1, 0, 0)], .078, GOLD, 16), 'Shaft')
    tip = Clay((-.40, -.62, -.24), (1.00, .62, .24), .026)
    tip.rope([(-.20, .46, 0), (.72, 0, 0), (-.20, -.46, 0)], [.115, .125, .115], k=.10).rope([(-.10, 0, 0), (.66, 0, 0)], [.15, .11], k=.12)
    h = lighten(tip.hide(1).smooth(3), 1500)
    r.put(make('Gilt', h.v, [tuple(q) for q in h.f.tolist()], two('#ff9a1c', '#ffd85a', -.5, .5)), 'Tip')
    fl = Clay((-.98, -.62, -.22), (.30, .62, .22), .026)
    for k in (0, 1, 2):
        for s in (-1, 1):
            fl.rope([(.10-.26*k, 0, 0), (-.20-.26*k, s*.42, 0)], [.10, .085], k=.05)
    h = lighten(fl.hide(1).smooth(3), 1500)
    r.put(make('Gilt', h.v, [tuple(q) for q in h.f.tolist()], two('#ff9a1c', '#ffd85a', -.5, .5)), 'Fletch')


STROKES = {'E': [[(-.30, 1, 0), (-.30, 0, 0)], [(-.30, 1, 0), (.32, 1, 0)], [(-.30, .5, 0), (.20, .5, 0)], [(-.30, 0, 0), (.32, 0, 0)]],
           'W': [[(-.50, 1, 0), (-.26, 0, 0), (0, .72, 0), (.26, 0, 0), (.50, 1, 0)]],
           'S': [[(.32, .84, 0), (.10, 1.0, 0), (-.20, .96, 0), (-.32, .74, 0), (-.10, .53, 0), (.16, .44, 0), (.32, .24, 0), (.16, .02, 0), (-.14, 0, 0), (-.34, .16, 0)]]}


def letters(r):
    """East and west stand at your sides, the S hangs over the door behind you, and the N lies in the floor."""
    for name, a in (('E', pi/2), ('W', -pi/2)):
        o = Shape()
        for line in STROKES[name]:
            o += sausage('Gilt', [(p[0]*.8, p[1]*.86+.22, 0) for p in line], .115, two('#ff9a1c', '#ffd85a', .1, 1.1), 14, 26 if name == 'S' else 0)
        base = bun('Gloss', 1.05, .26, .52, BRICK, .9)
        # They stand outside of the parapet and look at you.
        r.put((o+base.move(0, .06, 0)).turn(y=pi-a+pi).move(*around(a, R+.72, .10))); r.put(pill('Stone', .22, 2.2, PLUM, 16).move(*around(a, R+.72, -2.1)))


def chimney(h, w=.95, body=BRICK, pots=2):
    o = bun('Stone', w, h, w*.86, two('#7a1c4a', body, 0, h), .32, 7).move(0, h/2, 0)
    o += bun('Gloss', w*1.28, .26, w*1.14, CREAM, .9).move(0, h, 0)+bun('Gloss', w*1.10, .16, w*.98, CORAL, .9).move(0, h-.42, 0)
    for i in range(pots):
        x = (i-(pots-1)/2)*w*.52
        o += turned_('Gloss', [(.0, 0), (.17, .02), (.15, .20), (.20, .42), (.17, .50), (.10, .44)], CORAL, 18).move(x, h+.10, 0)
    return o


def smoke(r, name, at, seed):
    q = random.Random(seed)
    r.node(name, at)
    p = np.zeros(3)
    for i in range(6):
        s = .20+.11*i
        spots = [(0, 0, 0, s)]+[(s*.7*cos(b), s*.2*sin(3*b), s*.7*sin(b), s*.66) for b in np.linspace(0, tau, 6)[:-1]]
        r.put(blob('Petal', spots, two('#8a6ad0', '#ffd0dc', -s, s), s*.25, s*.16, 420).move(*p), name)
        p = p+np.array([(.18+.16*i)*(1 if seed % 2 else -1), .46+.13*i, q.uniform(-.15, .1)])


def house(w, h, d, wall, roof, seed=0, lit=.7, steep=.95, stack=True, blind=False):
    """A town house with a steep roof. Its front looks toward +Z, and it stands on y = 0."""
    q = random.Random(seed)
    o = bun('Stone', w, h, d, two(mix(wall, NIGHT, .45), wall, 0, h*.8), .22, 6).move(0, h/2, 0)
    rise = w*.5*math.tan(steep)
    o += bun('Stone', w*.70, w*.70, d*.97, wall, .2, 5).turn(z=pi/4).size(1, rise/(w*.5), 1).move(0, h-.04, 0)
    long = w*.5/cos(steep)*1.16
    for s in (-1, 1):
        o += bun('Gloss', long, w*.13, d*1.14, two(mix(roof, NIGHT, .30), roof, h, h+rise), .9, 6).turn(z=-s*steep).move(s*w*.27, h+rise*.52, 0)
    o += sausage('Gloss', [(0, h+rise*1.05, -d*.56), (0, h+rise*1.05, d*.56)], w*.060, CREAM, 10)
    for y in [] if blind else np.arange(h*.30, h, w*.46):
        for x in (-.25, .25):
            if q.random() < lit:
                o += ball('Glow', w*.105, w*.135, w*.03, '#ffc864', 14, 7).move(x*w, y, d/2+.01)
            else:
                o += ball('Gloss', w*.105, w*.135, w*.03, '#3a2a86', 14, 7).move(x*w, y, d/2+.01)
            o += ring('Gloss', w*.115, w*.028, CREAM, 18, 7).turn(x=pi/2).size(1, 1.28, 1).move(x*w, y, d/2+.02)
    if not blind:
        o += ball('Glow', w*.085, w*.085, w*.03, '#ffc864', 14, 7).move(0, h+rise*.34, d*.485+.01)+ring('Gloss', w*.095, w*.026, CREAM, 18, 7).turn(x=pi/2).move(0, h+rise*.34, d*.485+.02)
    if stack:
        o += chimney(rise*.95, w*.20, BRICK, 1).move(w*.24, h+rise*.30, -d*.18)
    return o


WALLS = ('#ffd9a8', '#ffb8a0', '#c8b0ff', '#a8e0d8', '#ffe8c8', '#f7a8c0')
ROOFS = (CORAL, BRICK, '#8a3ad0', '#2a9ab8', '#ff8a2a', '#c8408a')


def town(r):
    """The street in front of the house and the roofs around it. All of it lies lower than the terrace."""
    spots = []
    # In the valley behind the boss: three rows, each further away and lower.
    for row, (z, y, n, gap, s) in enumerate(((-9.0, -6.2, 7, 3.3, 2.7), (-14.5, -6.9, 9, 3.9, 3.0), (-21.5, -7.2, 11, 4.6, 3.4))):
        for i in range(n):
            x = (i-(n-1)/2)*gap+rng.uniform(-.5, .5)
            spots.append((x, y+rng.uniform(-.4, .5)-.018*x*x*(row == 0), z+rng.uniform(-.9, .9), s*rng.uniform(.88, 1.14), rng.uniform(-.25, .25)-.03*x, row))
    # And on both sides of it.
    for s in (-1, 1):
        for x, y, z, k, t in ((9.6, -5.6, 1.2, 3.2, 1.2), (10.4, -5.9, 6.6, 3.4, 1.6), (9.8, -5.8, 11.6, 3.0, 2.1), (15.5, -6.4, -2.4, 3.6, .9), (16.5, -6.4, 4.6, 3.6, 1.4), (15.0, -6.4, 12.5, 3.6, 2.0), (6.0, -5.8, 16.4, 3.2, 2.9)):
            spots.append((s*(x+rng.uniform(-.4, .4)), y+rng.uniform(-.3, .3), z+rng.uniform(-.4, .4), k, -s*t, 1))
    for i, (x, y, z, k, turn, row) in enumerate(spots):
        with coarse((.62, .50, .42)[row]):
            r.put(house(k, k*rng.uniform(1.15, 1.55), k*rng.uniform(.9, 1.15), WALLS[(i*5+row) % 6], ROOFS[(i*7+2*row) % 6], i, .55, stack=row < 2).turn(y=turn).move(x, y, z))
    # A church tower with a cap like an onion, where the line of the roofs needs something high.
    with coarse(.7):
        o = bun('Stone', 2.1, 8.4, 2.1, two(NIGHT, '#ffd9a8', 0, 8.), .3, 7).move(0, 4.2, 0)+bun('Gloss', 2.5, .34, 2.5, CREAM, .9).move(0, 8.3, 0)
        o += turned_('Gloss', [(1.05, 8.4), (1.42, 9.1), (1.10, 9.9), (.36, 10.5), (.10, 11.2), (0, 11.3)], two('#1c7a90', TEAL, 8.4, 11.), 30)+ball('Gilt', .17, .17, .17, GOLD, 14, 9).move(0, 11.45, 0)
        dial = ball('Glow', .62, .62, .08, '#ffe6a0', 26, 8)+ring('Gilt', .66, .10, GOLD, 32, 9).turn(x=pi/2)+sausage('Gloss', [(0, 0, .09), (0, .40, .09)], .045, NIGHT, 7)+sausage('Gloss', [(0, 0, .09), (.26, -.12, .09)], .050, NIGHT, 7)
        r.put((o+dial.move(0, 7.1, 1.08)).turn(y=.45).move(-8.8, -5.6, -13.2))


def attic(r):
    """The way up, behind you: a little house with a round door."""
    z = MID[2]+R+1.5
    o = house(4.6, 2.5, 3.0, LILAC, CORAL, 3, 1., .82, False, True)
    for line in STROKES['S']:
        o += sausage('Gilt', [(p[0]*.95, p[1]*1.0+3.05, 1.60) for p in line], .13, two('#ff9a1c', '#ffd85a', 3., 4.), 14, 26)
    r.put(o.turn(y=pi).move(0, -.30, z+1.2))
    door = ball('Wood', .86, 1.36, .12, two('#7a2450', '#d8508a', -1., 1.), 30, 9)+ring('Gloss', .90, .13, CREAM, 40, 10).turn(x=pi/2).size(1, 1.55, 1)+ball('Gilt', .09, .09, .09, GOLD, 12, 8).move(-.52, -.10, -.14)
    r.put(door.move(0, 1.12, z-.34)); r.put(bun('Stone', 2.4, .34, 1.7, CREAM, .9).move(0, -.12, z-.9))
    for s in (-1, 1):
        r.put(chimney(2.5, .9).move(s*3.6, -.4, z+.6))


def washing(r):
    """Nobody took it down in the evening."""
    a, b = np.array([-8.0, 1.95, 1.6]), np.array([-8.3, 1.95, 7.2])
    r.put(pill('Wood', .085, 4.6, '#d8508a', 14).move(b[0], -2.6, b[2]))
    r.put(chimney(4.2, 1.15).move(-8.0, -2.4, 1.0))
    line = lambda t: a+(b-a)*t+np.array([0, -.36*sin(pi*t), 0])
    r.put(sausage('Gloss', [line(t) for t in np.linspace(0, 1, 18)], .026, CREAM, 7))
    r.node('Washing', (0, 0, 0))
    def sock(c, stripe):
        o = sausage('Cloth', [(0, 0, 0), (0, -.34, 0), (.02, -.50, 0), (.20, -.60, 0)], [.095, .092, .105, .100], c, 12, 14)
        return o+ring('Cloth', .096, .024, stripe, 18, 7).move(0, -.03, 0)+ring('Cloth', .096, .022, stripe, 18, 7).move(0, -.16, 0)
    def shirt(c):
        g = Clay((-.62, -.86, -.12), (.62, .10, .12), .024)
        g.rope([(-.16, -.06, 0), (-.20, -.74, 0), (.20, -.74, 0), (.16, -.06, 0), (0, -.10, 0)], .11, k=.12).rope([(0, -.12, 0), (0, -.66, 0)], .16, k=.12)
        for s in (-1, 1):
            g.rope([(s*.16, -.08, 0), (s*.48, -.30, 0)], .095, k=.05)
        h = lighten(g.hide(1).smooth(2), 900)
        return make('Cloth', h.v*np.array([1, 1, .7]), [tuple(q) for q in h.f.tolist()], c)
    for t, o in ((.14, sock('#ff5a8a', CREAM)), (.24, sock('#ff5a8a', CREAM)), (.42, shirt('#5ac8ff')), (.62, shirt('#ffd23c').size(1.15)), (.80, sock('#7a5cff', '#ffd23c')), (.90, sock('#7a5cff', '#ffd23c'))):
        p = line(t)
        r.put(o.turn(y=pi/2).move(*p), 'Washing')
        r.put(bun('Wood', .05, .16, .05, '#ff9a4a', .8, 4).move(p[0], p[1]+.02, p[2]), 'Washing')


if __name__ == '__main__':
    r = Room('DaybreakRoof')
    terrace(r); turret(r); vane(r); letters(r); tile(r)
    # Two chimneys frame the boss, and their smoke leans away from him.
    r.put(chimney(5.6, 1.25).move(5.9, -3.0, -1.4)); smoke(r, 'SmokeA', (5.9, 3.35, -1.4), 1)
    with coarse(.8):
        r.put(chimney(5.0, 1.05).move(-7.4, -3.2, -3.6)); smoke(r, 'SmokeB', (-7.4, 2.55, -3.6), 2)
    washing(r); town(r)
    with coarse(.85):
        attic(r)
    with coarse(.8):
        hills(r, ((34, 13, 12., 6.2, '#4a2a90', '#8a5ad0'), (50, 14, 17., 10.5, '#5a3aa8', '#a878e8'), (72, 14, 25., 17., '#7a50c0', '#c89af4')), 14, lift=-7.)
    r.write('daybreak_roof.glb', reach=1.0, samples=32, no_bake=('Glow', 'Distant'))
