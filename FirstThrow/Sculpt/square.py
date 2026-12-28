# Midwinter Square, where the third boss lives: the middle of a village in the mountains, deep in the snow.
# A bonfire behind him, houses with a stone foot and a wooden upper floor that sticks out, fir trees, a frozen fountain, and a ring
# of little kukers who dance along. The snowdrops, the grass and the blossoms are here from the start. The game lets them grow.
from toy import *
from roof import house as _  # noqa: F401  (the town houses share their windows)
import kuker

MID, R = (0, 0, 4.8), 5.6
SNOW, SHADE, ICE, WOOD, DARK, STONE, PLASTER = '#f2f4ff', '#a9b4f0', '#8fd4ff', '#a8582c', '#5a2a4a', '#7a78b8', '#ffe2c4'
RED, GOLD, CREAM, PINE, NIGHT = '#e8283c', '#ffc23c', '#fff0d8', '#1f8a78', '#2a1a66'
FIRES = (3.35, -4.9)
rng = random.Random(28)


def around(a, r, y=0.):
    return MID[0]+r*sin(a), y, MID[2]-r*cos(a)


def drift(w, h, d, seed=0):
    """A pillow of snow that has slid together."""
    q = random.Random(seed)
    spots = [(q.uniform(-.32, .32)*w, 0, q.uniform(-.28, .28)*d, q.uniform(.30, .46)*w, h*q.uniform(.7, 1.05), q.uniform(.30, .46)*d) for _ in range(4)]
    o = blob('Snow', spots, two(SHADE, SNOW, 0, h*.75), k=.22*min(w, d), step=max(.07, .055*max(w, d)), faces=420)
    return o


def cottage(w, h, d, wall, seed=0, lit=.8):
    """A house from the mountains: stone below, wood above, and the upper floor sticks out. A metre of snow on its roof."""
    q = random.Random(seed)
    low = h*.44
    o = bun('Stone', w*.90, low, d*.90, two(NIGHT, STONE, 0, low), .25, 6).move(0, low/2, 0)
    for i in range(9):
        o += ball('Stone', w*.075, w*.055, .06, mix(STONE, '#a9a4e0', q.random()), 10, 6).move(q.uniform(-.38, .38)*w, q.uniform(.12, .85)*low, d*.45)
    o += bun('Stone', w, h-low, d, two(mix(wall, NIGHT, .35), wall, low, h), .22, 6).move(0, (low+h)/2, .06*d)
    # Beams: a frame of dark wood, and the ends that carry the upper floor.
    z = d*.56+.01
    for x in (-.47, 0, .47):
        o += bun('Wood', w*.065, h-low, w*.065, WOOD, .7, 4).move(x*w, (low+h)/2, z)
    for y in (low+.04, h-.05):
        o += bun('Wood', w*1.04, w*.070, w*.075, WOOD, .7, 4).move(0, y, z)
    for x in (-.36, -.12, .12, .36):
        o += bun('Wood', w*.07, w*.07, w*.18, DARK, .7, 4).move(x*w, low-.03*w, z-.05*w)
    # Windows with a warm light in them, and a door.
    for x in (-.24, .24):
        c = '#ffc864' if q.random() < lit else '#3a2a86'
        o += bun('Glow' if c == '#ffc864' else 'Gloss', w*.22, w*.26, w*.05, c, .6, 5).move(x*w, (low+h)/2+.02*h, z)
        o += bun('Wood', w*.028, w*.27, w*.06, CREAM, .6, 4).move(x*w, (low+h)/2+.02*h, z+.02*w)+bun('Wood', w*.23, w*.028, w*.06, CREAM, .6, 4).move(x*w, (low+h)/2+.02*h, z+.02*w)
        o += drift(w*.32, w*.07, w*.12, seed+int(x*10)).move(x*w, (low+h)/2-.13*w, z+.03*w)
    o += bun('Wood', w*.24, low*.80, w*.06, two(DARK, '#c8405a', 0, low*.8), .5, 5).move(-.18*w, low*.40, d*.455)+ball('Gilt', w*.02, w*.02, w*.02, GOLD, 8, 6).move(-.10*w, low*.40, d*.49)
    if q.random() < .8:
        o += bun('Glow', w*.17, w*.17, w*.04, '#ffc864', .6, 5).move(.22*w, low*.55, d*.455)
    # The roof: two fat slabs, and snow on them that hangs over the edge.
    rise, steep = w*.34, .62
    o += bun('Stone', w*.62, w*.62, d*.92, wall, .2, 5).turn(z=pi/4).size(1, rise/(w*.44), 1).move(0, h-.04, .04*d)
    long = w*.5/cos(steep)*1.22
    for s in (-1, 1):
        o += bun('Wood', long, w*.07, d*1.28, two(DARK, '#8a3a5a', h, h+rise), .8, 5).turn(z=-s*steep).move(s*w*.29, h+rise*.46, .04*d)
        o += bun('Snow', long*1.03, w*.15, d*1.32, two(SHADE, SNOW, h-.05, h+rise*.7), .95, 7).turn(z=-s*steep).move(s*w*.285, h+rise*.46+w*.085, .04*d)
    o += sausage('Snow', [(0, h+rise*1.06+w*.05, -.60*d), (0, h+rise*1.06+w*.05, .70*d)], w*.115, SNOW, 12)
    o += bun('Stone', w*.17, rise*1.3, w*.17, STONE, .4, 4).move(.24*w, h+rise*.95, -.12*d)+ball('Snow', w*.115, w*.075, w*.115, SNOW, 14, 8).move(.24*w, h+rise*1.62, -.12*d)
    # Icicles along the edge.
    for i in range(6):
        x = (-.56+.224*i)*w
        long = w*q.uniform(.06, .12)
        o += ball('Ice', w*.022, long, w*.022, ICE, 8, 7).move(x, h+.05*w-(abs(x)-.29*w)*.714-long*.72, .665*d)
    return o


def fir(h, seed=0, tiers=4):
    """A fir tree like a stack of cushions, with snow on each."""
    q = random.Random(seed)
    o = pill('Bark', h*.045, h*.30, '#6a3a5a', 10)
    for i in range(tiers):
        t = i/(tiers-1)
        r, y = h*(.30-.21*t), h*(.24+.60*t)
        o += turned_('Leaf', [(r*.55, y-.02*h), (r, y), (r*.86, y+.07*h), (r*.30, y+.19*h), (0, y+.24*h)], two('#12586a', PINE, y, y+.2*h), 18, 12)
        o += turned_('Snow', [(r*.98, y+.045*h), (r*.90, y+.095*h), (r*.34, y+.205*h), (0, y+.262*h)], two(SHADE, SNOW, y, y+.16*h), 18, 9)
    return o.turn(z=q.uniform(-.05, .05))


def bonfire(r):
    """A tent of logs. The flames are the game's."""
    for side in (-1, 1):
        o = Shape()
        for i in range(8):
            a = tau*i/8+.2*side
            o += sausage('Bark', [(1.05*sin(a), -.1, 1.05*cos(a)), (.44*sin(a), .95, .44*cos(a)), (-.15*sin(a), 1.75, -.15*cos(a))], [.165, .15, .12], two('#5a2438', '#c86a3a', 0, 1.7), 9, 9)
        for i in range(11):
            a = tau*i/11
            o += ball('Stone', .25, .19, .23, mix('#5a5890', '#8a84c8', rng.random()), 10, 7).move(1.55*sin(a), .05, 1.55*cos(a))
        o += ball('Glow', .72, .16, .72, '#ff8a2a', 18, 8).move(0, .08, 0)
        r.put(o.move(side*FIRES[0], 0, FIRES[1]))


def little(hair, face, seed=0):
    """One of the villagers in his costume. They stand around and dance along."""
    q = random.Random(seed)
    o = Shape()
    for row, (n, y, r0, l) in enumerate(((9, .52, .20, .54), (8, .86, .15, .50), (6, 1.20, .07, .48))):
        for i in range(n):
            a = tau*(i+.5*row)/n
            t = np.linspace(0, 1, 7)
            p = [(sin(a)*(r0+.17*u), y-l*u, cos(a)*(r0+.17*u)) for u in t]
            o += sausage('Cloth', p, [.075, .098, .108, .108, .098, .080, .052], two(mix(hair, NIGHT, .35), hair, y-l*.2, y-l), 8, 8)
    o += ball('Gloss', .215, .235, .15, two(mix(face, NIGHT, .4), face, .68, 1.0), 16, 10).move(0, .86, .17)
    for s in (-1, 1):
        o += ball('Glow', .052, .040, .03, '#ffd23c', 10, 6).turn(z=-s*.45).move(s*.085, .90, .315)
        o += sausage('Gloss', [(s*.12, 1.04, .10), (s*.27, 1.20, .07), (s*.34, 1.38, .13)], [.050, .042, .016], two('#4a2690', GOLD, 1.05, 1.36), 8, 8)
    for i in range(5):
        x = (-.10+.05*i)
        o += ball('Bone', .020, .045, .018, '#fff6e0', 8, 6).move(x, .755-.012*(i % 2), .315)
    o += ball('Gilt', .085, .095, .085, GOLD, 12, 8).move(0, .40, .30)+ring('Gilt', .085, .022, GOLD, 14, 6).move(0, .325, .30)
    o += ball('Cloth', .075, .075, .075, RED, 10, 8).move(0, 1.27, 0)
    return o


LITTLE = [('#f0e4d8', RED), ('#c88a5a', '#2a9a78'), ('#e8a0c0', '#5a3ad0'), ('#8a7ae0', '#ff8a2a')]


def crowd(r):
    """They stand in two half circles, left and right, and behind you."""
    spots = [-1.42, -1.02, -.50, .50, 1.02, 1.42, -1.95, 1.95, -2.45, 2.45]
    for i, a in enumerate(spots):
        x, _, z = around(a, 7.5 if abs(a) < .6 else 6.75+.25*(i % 2))
        k = 1.02+.22*((i*7) % 3)/2
        r.node('Little%d' % i, (x, 0, z))
        with coarse(.8):
            r.put(little(*LITTLE[i % 4], i).size(k).turn(y=math.atan2(MID[0]-x, MID[2]-z)), 'Little%d' % i)


def village(r):
    walls = (PLASTER, '#ffc8a8', '#ffe8d0', '#e8d0ff', '#ffd8b0')
    row = [(-2.62, 12.4, 3.6), (-2.05, 11.4, 3.7), (-1.56, 11.6, 4.0), (-1.12, 11.8, 3.8), (-.74, 13.2, 4.2), (.74, 13.2, 4.2), (1.12, 11.8, 3.8), (1.56, 11.6, 4.0), (2.05, 11.4, 3.7), (2.62, 12.4, 3.6)]
    for i, (a, far, k) in enumerate(row):
        x, _, z = around(a, far)
        with coarse(.72):
            r.put(cottage(k, k*rng.uniform(1.0, 1.15), k*.92, walls[i % 5], i).turn(y=math.atan2(MID[0]-x, MID[2]-z)+rng.uniform(-.16, .16)).move(x, -.1, z))
    # More of them up the slope behind the fire.
    for i, (x, z, y, k) in enumerate(((-5.6, -15.0, .9, 3.6), (5.4, -15.6, 1.1, 3.6), (-10.5, -17.5, 1.7, 3.8), (10.2, -18., 1.8, 3.9), (-8.4, -22., 2.9, 3.9), (8.0, -23., 3.0, 3.9))):
        with coarse(.5):
            r.put(cottage(k, k*1.05, k*.9, walls[(i*2+1) % 5], 20+i).turn(y=-.045*x).move(x, y-.3, z))
            r.put(drift(7.5, 1.7+y*.6, 5.0, 60+i).move(x, -.5, z+.6))
    # A chapel with a bell.
    with coarse(.6):
        o = bun('Stone', 2.4, 5.6, 2.4, two(NIGHT, PLASTER, 0, 5.), .25, 6).move(0, 2.8, 0)+bun('Wood', 2.7, .24, 2.7, WOOD, .8).move(0, 5.6, 0)
        for s in (-1, 1):
            for t in (-1, 1):
                o += bun('Wood', .20, 1.5, .20, WOOD, .6, 4).move(s*1.0, 6.4, t*1.0)
        o += turned_('Wood', [(1.6, 7.0), (1.88, 7.1), (1.42, 7.45), (.50, 8.5), (0, 9.15)], two('#5a2a4a', '#c8405a', 7., 9.), 24, 12)
        o += turned_('Snow', [(1.98, 7.12), (1.56, 7.56), (.60, 8.68), (0, 9.36)], two(SHADE, SNOW, 7., 9.), 24, 12)+ball('Gilt', .17, .17, .17, GOLD, 12, 8).move(0, 9.4, 0)
        o += turned_('Gilt', [(0, 7.0), (.20, 6.95), (.34, 6.5), (.50, 6.05), (.56, 5.95)], GOLD, 20, 12)
        r.put(o.move(-7.4, .8, -14.0))


def trees(r):
    for i, (a, far, h) in enumerate(((-1.33, 9.2, 3.6), (-.90, 9.9, 4.4), (-.40, 13.2, 5.0), (.40, 13.4, 4.6), (.90, 9.9, 4.2), (1.33, 9.2, 3.8), (-1.84, 9.0, 3.4), (1.84, 9.0, 3.7), (-2.35, 9.4, 4.0), (2.35, 9.4, 4.0), (-2.86, 9.8, 4.4), (2.86, 9.8, 4.2))):
        x, _, z = around(a, far)
        with coarse(.75):
            r.put(fir(h, i).move(x, -.1, z))
    for i in range(16):
        a = tau*(i+.5)/16
        if abs(sin(a/2)) < .18:
            continue
        x, _, z = around(a, 7.9+.8*rng.random())
        with coarse(.7):
            r.put(drift(rng.uniform(1.5, 2.6), rng.uniform(.32, .62), rng.uniform(1.2, 1.8), i).turn(y=a).move(x, -.14, z))
    # Two trees that wait for the spring. In winter they are white.
    for s in (-1, 1):
        x, _, z = around(s*.60, 10.3)
        o = puff_tree(4.6, 5+s, '#ff7aa8', '#ffc4dc', ('#5a3466', '#a86a9a'), 6, 1.05, 'Blossom')
        r.put(o.move(x, -.1, z))


def fountain(r):
    """The village fountain, frozen over."""
    x, _, z = around(-2.62, 7.4)
    o = bun('Stone', 2.2, 2.1, .62, two(NIGHT, STONE, 0, 2.), .3, 7).move(0, .95, 0)+bun('Snow', 2.4, .28, .85, SNOW, .95).move(0, 2.08, 0)
    o += bun('Stone', 2.3, .52, 1.15, STONE, .5).move(0, .20, .75)+bun('Ice', 1.9, .30, .80, ICE, .8).move(0, .40, .78)
    for s in (-1, 1):
        o += sausage('Gilt', [(s*.5, 1.18, .28), (s*.5, 1.20, .52), (s*.5, 1.10, .60)], .055, GOLD, 9)
        for k in range(3):
            o += ball('Ice', .055, .20+.10*(k % 2), .05, ICE, 9, 8).move(s*.5+(k-1)*.07, .86, .60)
    o += ball('Gilt', .26, .26, .07, GOLD, 18, 8).move(0, 1.52, .31)
    r.put(o.turn(y=math.atan2(MID[0]-x, MID[2]-z)).move(x, 0, z))


def garland(r):
    """Red and white wool from house to house."""
    r.node('Garland', (0, 0, 0))
    for a, b in (((-7.4, 3.6, -4.6), (-2.6, 4.7, -7.8)), ((2.6, 4.7, -7.8), (7.4, 3.6, -4.6)), ((-8.4, 3.4, 1.2), (-7.4, 3.6, -4.6)), ((7.4, 3.6, -4.6), (8.4, 3.4, 1.2)), ((-8.4, 3.4, 1.2), (-7.6, 3.4, 9.4)), ((8.4, 3.4, 1.2), (7.6, 3.4, 9.4))):
        a, b = np.array(a), np.array(b)
        line = lambda t: a+(b-a)*t+np.array([0, -.70*sin(pi*t), 0])
        r.put(sausage('Cloth', [line(t) for t in np.linspace(0, 1, 13)], .030, CREAM, 6), 'Garland')
        for i, t in enumerate(np.linspace(.08, .92, 9)):
            r.put(ball('Cloth', .15, .15, .15, RED if i % 2 else SNOW, 10, 7).move(*(line(t)+np.array([0, -.14, 0]))), 'Garland')
    for x, z in ((-7.4, -4.6), (7.4, -4.6), (-2.6, -7.8), (2.6, -7.8), (-8.4, 1.2), (8.4, 1.2), (-7.6, 9.4), (7.6, 9.4)):
        h = 4.9 if abs(x) < 3 else 3.75
        r.put(pill('Wood', .10, h, '#8a3a5a', 10).move(x, -.1, z)); r.put(ball('Snow', .17, .11, .17, SNOW, 12, 7).move(x, h-.02, z))
        r.put(pumpkin(.24, .92, 8, '#fff0b4', '#ff9a3c').move(x, h-.62, z+.26))


def drops(r):
    """Snowdrops. In Bulgaria they are the first thing that comes up."""
    for g in range(5):
        r.node('Spring%d' % g, (0, 0, 0))
    q = random.Random(4)
    for i in range(74):
        a = tau*i/74+q.uniform(-.05, .05)
        far = q.choice((5.75, 6.1, 6.5, 7.2, 7.7))+q.uniform(-.12, .12)
        if abs(math.remainder(a, tau)) < .30:
            continue
        x, _, z = around(a, far)
        h = q.uniform(.24, .40)
        o = Shape()
        for k in range(3):
            w = tau*k/3+q.random()
            o += fat_leaf('Leaf', h*.95, .060, .018, two('#1f8a5a', '#6ae07a', 0, h), .55, 6, 6).turn(y=w)
        o += sausage('Leaf', [(0, 0, 0), (0, h*.95, 0), (.03, h*1.22, .03), (.085, h*1.16, .06)], .012, '#4ac070', 6)
        for k in range(3):
            w = tau*k/3
            o += ball('Petal', .026, .060, .022, SNOW, 8, 7).turn(z=.32).move(.030, -.045, 0).turn(y=w).move(.085, h*1.13, .06)
        o += ball('Petal', .020, .020, .020, '#8af07a', 8, 6).move(.085, h*1.13, .06)
        r.put(o.move(x, 0, z), 'Spring%d' % (i % 5))
    for i in range(64):
        a, far = q.uniform(-pi, pi), q.uniform(5.7, 8.6)
        if abs(a) < .22:
            continue
        x, _, z = around(a, far)
        h, c = q.uniform(.16, .26), q.choice(('#8a4af0', '#ffc22a', '#c87aff', '#ff8ac0'))
        o = sausage('Leaf', [(0, 0, 0), (0, h, 0)], .016, '#8ae0a0', 6)
        for k in range(5):
            o += ball('Petal', .034, .078, .020, two(mix(c, '#ffffff', .1), mix(c, '#ffffff', .45), h, h+.13), 8, 7).turn(x=.24).move(0, .062, .036).turn(y=tau*k/5).move(0, h, 0)
        o += ball('Glow', .018, .034, .018, '#ffb020', 6, 5).move(0, h+.07, 0)
        r.put(o.move(x, 0, z), 'Spring%d' % (i % 5))


def mountains(r):
    """Round mountains with a pass in the middle. That is where the moon stands."""
    q = random.Random(9)
    for k, (dist, n, wide, tall, lo, hi) in enumerate(((31, 13, 13., 8.5, '#6a7ad8', '#b8c4ff'), (46, 13, 18., 15., '#7a84e0', '#d8deff'), (66, 13, 27., 26., '#8a92e8', '#f0f2ff'))):
        for i in range(n):
            a = tau*(i+.5)/n+q.uniform(-.06, .06)
            near = abs(math.remainder(a, tau))
            low = .30+.70*min(1., max(0., near-.14)/.62)
            w, h = wide*q.uniform(.85, 1.15), tall*q.uniform(.80, 1.15)*low
            r.put(ball('Distant', w, h, w*.8, two(lo, hi, 0, h), 26, 9, 0.).move(dist*sin(a), -3-.8*k, 2-dist*cos(a)))


if __name__ == '__main__':
    r = Room('MidwinterSquare')
    bonfire(r); crowd(r); village(r); trees(r); fountain(r); garland(r); drops(r)
    with coarse(.8):
        mountains(r)
    r.write('midwinter_square.glb', reach=1.0, samples=32, no_bake=('Glow', 'Distant', 'Ice'))
