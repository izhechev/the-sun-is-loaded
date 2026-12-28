# The Thirsty Well, where Lamya lives: the bottom of a well as wide as a house. Round stones up to the light, a stair that winds along the wall,
# a bucket nobody pulls up any more, and in the middle the pit she comes out of. Three stone frogs once gave water. The game lets them again.
from toy import *
from clay import CUT

MID, WIDE, TALL = (0, 2.6), 8.6, 15.
PIT, HOLE = (0, -2.5), 2.15
STONES = ('#5a4fb8', '#6a5ccc', '#4c57c0', '#7a62cc', '#4f6ad0')
MOSS, FERN, WOOD, ROPE, IRON, GOLD, CREAM, NIGHT = '#2fae7a', '#7fe08a', '#a8582c', '#e8b878', '#5a5a9a', '#ffc23c', '#fff0d8', '#1c1458'
rng = random.Random(44)
SPOUTS = ((-.66, 4.3), (0., 7.9), (.66, 4.3))      # angle along the wall (0 is behind her), height
NICHES = ((-1.02, 3), (-.36, 2), (.40, 3), (1.05, 2), (1.9, 2), (-1.95, 3), (2.7, 3), (-2.75, 2))


def wall(a, r=WIDE):
    return MID[0]+r*sin(a), MID[1]-r*cos(a)


def stones(r):
    """Row on row, each half a stone further than the one below, darker toward the ground."""
    y = -.25
    for row in range(12):
        h = rng.uniform(1.12, 1.42)
        n = 30
        light = min(1., row/10.)
        with coarse(.62 if row < 6 else .42):
            for i in range(n):
                a = tau*(i+.5*(row % 2))/n
                near = [k for k, (b, q) in enumerate(NICHES) if q == row and abs(math.remainder(a-b, tau)) < tau/n*.5]
                if near:
                    niche(r, a, y+h/2, near[0])
                    continue
                w = 2*WIDE*sin(pi/n)*1.02
                deep = rng.uniform(.9, 1.25)
                c = mix(STONES[rng.randrange(5)], '#a8b8ff', .10+.42*light)
                x, z = wall(a, WIDE+.35-rng.uniform(0, .16))
                o = bun('Stone', w*rng.uniform(.93, 1.0), h*.97, deep, two(mix(c, NIGHT, .42-.25*light), c, y, y+h*.8), .46, 6)
                r.put(o.turn(y=-a, z=rng.uniform(-.03, .03)).move(x, y+h/2, z))
                if rng.random() < .16-.01*row:
                    m = blob('Leaf', [(rng.uniform(-.4, .4)*w, rng.uniform(-.05, .10), rng.uniform(.0, .10), rng.uniform(.16, .30), rng.uniform(.10, .17), .16) for _ in range(4)], two(MOSS, FERN, -.1, .16), k=.10, step=.075, faces=260)
                    x, z = wall(a, WIDE-.26)
                    r.put(m.turn(y=-a).move(x, y+h*.92, z))
        y += h
    r.put(lathe('Stone', [(WIDE+.7, -.6), (WIDE+.7, y+.5)], NIGHT, 40, cap=False).move(MID[0], 0, MID[1]))
    # The edge up there, the little roof and the crank.
    with coarse(.5):
        for i in range(20):
            a = tau*i/20
            x, z = wall(a, WIDE+.1)
            r.put(bun('Stone', 2.7, .7, 1.7, '#c8c4ff', .5, 5).turn(y=-a).move(x, y+.30, z))
        for s in (-1, 1):
            r.put(pill('Wood', .35, 5.2, WOOD, 12).move(s*WIDE*.96, y+.2, MID[1]))
        r.put(sausage('Wood', [(-WIDE, y+3.6, MID[1]), (WIDE, y+3.6, MID[1])], .30, WOOD, 12))
        for s in (-1, 1):
            r.put(bun('Gloss', 5.6, .5, 12., two('#8a2a5a', '#e8485a', y+5, y+8), .8, 6).turn(z=-s*.62).move(s*2.3, y+6.0, MID[1]) if s > 0 else bun('Gloss', 5.6, .5, 12., two('#8a2a5a', '#e8485a', y+5, y+8), .8, 6).turn(z=.62).move(-6.6, y+4.2, MID[1]))
    return y


def niche(r, a, y, k):
    """A hole in the wall with something in it: a candle, a pair of eyes, or what somebody lost."""
    x, z = wall(a, WIDE+.30)
    o = ball('Void', .72, .60, .35, '#080418', 16, 9).move(0, 0, -.10)
    o += ring('Stone', .70, .16, '#8a80e0', 26, 8).turn(x=pi/2).size(1.02, .86, 1).move(0, 0, .10)
    if k % 2 == 0:
        o += pill('Bone', .13, .42, '#fff2d8', 12).move(0, -.42, .18)+ball('Bone', .20, .07, .18, '#fff2d8', 12, 6).move(0, -.42, .18)+ball('Glow', .085, .17, .085, '#ffc85a', 10, 8).move(0, .16, .18)
        r.node('Candle%d' % (k//2), (x, y, z)); r.put(o.turn(y=-a).move(x, y, z)); return
    for s in (-1, 1):
        o += ball('Glow', .10, .075, .05, '#ffe04a' if k % 4 == 1 else '#7affc8', 12, 7).turn(z=-s*.35).move(s*.17, .05, .18)
    r.put(o.turn(y=-a).move(x, y, z))


def frog(r, i, a, y):
    """Water used to come out of its mouth."""
    x, z = wall(a, WIDE-.05)
    g = Clay((-.95, -.75, -.60), (.95, .95, 1.05), .034)
    g.egg((0, 0, 0), (.74, .56, .56)).egg((0, -.08, .42), (.62, .40, .42), k=.12)
    for s in (-1, 1):
        g.egg((s*.38, .50, .20), (.24, .25, .22), k=.07).egg((s*.60, -.46, .30), (.24, .16, .30), k=.06)
    g.rope([(-.52, .02, .60), (-.28, -.06, .84), (0, -.08, .92), (.28, -.06, .84), (.52, .02, .60)], .085, k=.05, n=14)
    g.egg((0, -.14, .74), (.30, .16, .36), k=.04, op=CUT)
    h = lighten(g.hide(1).smooth(2), 1500)
    o = make('Stone', h.v, [tuple(q) for q in h.f.tolist()], two('#4a58c0', '#a8b4ff', -.5, .7))
    for s in (-1, 1):
        o += ball('Glow', .10, .055, .06, '#ffd23c', 12, 7).turn(z=-s*.35).move(s*.38, .54, .41)
    r.node('Frog%d' % i, (x+.9*sin(-a), y-.18, z+.9*cos(a)))
    r.put(o.turn(y=-a).move(x, y, z))


def pit(r):
    x, z = PIT
    for i in range(17):
        a = tau*i/17
        c = mix(STONES[i % 5], '#c8b8ff', .25)
        r.put(bun('Stone', .92, .52+.10*(i % 3), .86, two(mix(c, NIGHT, .35), c, 0, .5), .5, 6).turn(y=-a, z=rng.uniform(-.05, .05)).move(x+(HOLE+.26)*sin(a), .14, z+(HOLE+.26)*cos(a)))
    r.put(lathe('Void', [(HOLE+.1, .10), (HOLE, -.5), (HOLE*.9, -2.6), (0, -2.7)], '#07031a', 34).move(x, 0, z))


def stair(r):
    """Steps that stick out of the wall, once around and up."""
    for i in range(44):
        a = 2.0+.118*i
        y = .35+.305*i
        x, z = wall(a, WIDE-.62)
        with coarse(.6 if y < 7 else .4):
            r.put(bun('Stone', 1.08, .34, 1.5, two('#4a48a8', '#8f8af0', y-.2, y+.15), .7, 5).turn(y=-a).move(x, y, z))


def bucket(r):
    r.node('Bucket', (3.1, 5.0, -2.9))
    o = turned_('Wood', [(.40, -.55), (.46, -.50), (.56, .10), (.60, .36), (.56, .40), (.50, .34), (.42, -.40), (0, -.44)], two('#7a3a2a', '#c8784a', -.5, .4), 22, 16)
    o += ring('Iron', .515, .055, IRON, 28, 8).move(0, -.22, 0)+ring('Iron', .575, .055, IRON, 28, 8).move(0, .20, 0)
    o += sausage('Iron', [(-.56, .34, 0), (-.40, .86, 0), (0, 1.06, 0), (.40, .86, 0), (.56, .34, 0)], .040, IRON, 9, 18)
    r.put(o.turn(x=.16).move(3.1, 5.0, -2.9), 'Bucket')
    r.put(sausage('Cloth', [(3.1, 6.0, -2.9), (3.1, 19.5, -2.9)], .060, ROPE, 8), 'Bucket')


def ladder(r):
    a = -1.30
    x, z = wall(a, WIDE-.55)
    o = Shape()
    for s in (-1, 1):
        o += sausage('Wood', [(s*.46, 0, 0), (s*.45, 2.6, .05), (s*.47, 4.9+.5*s, 0)], .095, WOOD, 9)
    for i in range(7):
        if i != 4:
            o += sausage('Wood', [(-.52, .55+.66*i, .02), (.52, .55+.66*i+(.28 if i == 2 else 0), .02)], .070, '#c8784a', 8)
    r.put(o.turn(x=-.09).turn(y=-a).move(x, -.05, z))


def lost(r):
    """What has fallen in over the years."""
    def at(a, d):
        return wall(a, d)
    x, z = at(-.98, 6.5)
    boot = blob('Cloth', [(0, .16, .0, .20, .17, .24), (0, .15, .26, .18, .14, .22), (0, .46, -.05, .17, .20, .17), (0, .70, -.06, .185, .14, .185)], two('#8a1a4a', '#ff5a7a', 0, .8), k=.09, step=.045, faces=700)+ring('Cloth', .175, .05, CREAM, 18, 7).move(0, .80, -.06)
    r.put(boot.turn(z=.10, y=.7).move(x, .0, z))
    x, z = at(1.02, 6.3)
    fish = sausage('Bone', [(-.62, .16, 0), (.42, .16, 0)], .045, CREAM, 8)
    for i in range(6):
        fish += sausage('Bone', [(-.40+.13*i, .16+.20*(1-.10*i), 0), (-.36+.13*i, .16, 0), (-.40+.13*i, .16-.15*(1-.10*i), 0)], .030, CREAM, 7)
    fish += ball('Bone', .24, .20, .10, CREAM, 14, 9).move(.58, .17, 0)+ball('Void', .055, .055, .11, NIGHT, 9, 6).move(.64, .21, 0)
    for s in (-1, 1):
        fish += sausage('Bone', [(-.60, .16, 0), (-.82, .16+s*.18, 0)], [.045, .030], CREAM, 7)
    r.put(fish.turn(x=-1.1, y=-.6).move(x, .06, z))
    for i in range(22):
        # Wishes.
        a, d = rng.choice((-1, 1))*rng.uniform(.55, 2.6), rng.uniform(6.0, 7.5)
        x, z = at(a, d)
        r.put((ball('Hoard', .15, .045, .15, GOLD, 14, 5)+ring('Hoard', .13, .035, '#ffe07a', 16, 6)).turn(x=rng.uniform(-.5, .5), z=rng.uniform(-.5, .5)).move(x, .05, z))


def roots(r):
    r.node('Roots')
    for i in range(13):
        a = -2.6+5.2*(i+.5)/13+rng.uniform(-.1, .1)
        y = rng.uniform(5.0, 8.2)
        x, z = wall(a, WIDE-.35)
        l = rng.uniform(1.2, 2.6)
        p = [(0, 0, -.2), (.10, .05, .25), (.05, -.35*l, .34), (-.10, -.75*l, .28), (.03, -l, .36)]
        o = sausage('Bark', p, [.10, .095, .075, .050, .026], two('#3a7a5a', '#6a4a8a', -l, 0), 8, 14)
        for k in range(3):
            o += fat_leaf('Leaf', .42, .15, .045, two(MOSS, FERN, 0, .4), .8, 7, 7).turn(x=1.9, y=rng.uniform(-1.2, 1.2)).move(.02, -l*(.30+.26*k), .32)
        r.put(o.turn(y=-a).move(x, y, z), 'Roots')


def lilies(r):
    """They float up with the water."""
    q = random.Random(5)
    for i in range(9):
        a, d = (-1.0+.25*i+q.uniform(-.06, .06))*1.5, q.uniform(5.0, 7.0)
        x, z = wall(a, d)
        if abs(x) < 1.9 and z > 0:
            x += 2.4 if x > 0 else -2.4
        r.node('Lily%d' % i, (x, 0, z))
        o = pad(q.uniform(.55, .85), seed=i).turn(y=q.random()*6)
        if i % 2 == 0:
            o += lotus(.36, '#ff7ab0' if i % 4 else '#fff0f6', '#ffe0ee' if i % 4 else '#ffb0d0').move(0, .06, 0)
        r.put(o.move(x, 0, z), 'Lily%d' % i)


if __name__ == '__main__':
    r = Room('ThirstyWell')
    stones(r); stair(r); pit(r); bucket(r); ladder(r); lost(r); roots(r); lilies(r)
    for i, (a, y) in enumerate(SPOUTS):
        frog(r, i, a, y)
    r.write('thirsty_well.glb', reach=1.1, samples=32, no_bake=('Glow', 'Void'))
