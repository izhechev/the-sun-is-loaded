# The Glasshouse, all the way around: fat arches like balloons, a pond with pancake lilies, round hills outside,
# and beyond the open door a garden with a fountain. glass_looks.py adds what its night and its winter need.
from toy import *

TEAL, MINT, CREAM, GOLD, CORAL = '#16ae90', '#7fe6bc', '#ffe9c2', '#ffc12c', '#ff7d50'
LEAF_LO, LEAF_HI = '#128a4e', '#86e05c'
rng = random.Random(9)


def arch(radius, foot, fat, z=0., beads=0):
    """An arch in two colours that stands on two short legs. Its middle is at x = 0."""
    legs = [(radius, 0, 0), (radius, foot*.5, 0)]
    path = legs+bow_(radius, (0, foot), 0)+[(-radius, foot*.5, 0), (-radius, 0, 0)]
    o = sausage('Gloss', path, fat, TEAL, 14)
    inner = radius-fat*1.12
    o += sausage('Gloss', bow_(inner, (0, foot), 0, 26, -.05, pi+.05), fat*.42, CREAM, 10)
    for i in range(beads):
        a = pi*(i+.5)/beads
        o += ball('Gilt', fat*.62, fat*.62, fat*.62, GOLD, 16, 10).move(radius*cos(a), foot+radius*sin(a), fat*.72)
    return o.move(0, 0, z)


def column(h, r=.36):
    o = pill('Gloss', r, h, two('#ff9c8c', '#ffe08e', .2, h*.85), 22)
    for y, c, k in ((.16, TEAL, 1.45), (.44, GOLD, 1.18), (h*.33, TEAL, 1.12), (h-.72, GOLD, 1.18), (h-.38, TEAL, 1.50)):
        o += ring('Gilt' if c == GOLD else 'Gloss', r*k*.80, r*k*.36, c, 26, 10).move(0, y, 0)
    return o


def lamp(at, r=.30):
    x, y, z = at
    o = sausage('Gloss', [(x, 7.0, z), (x, y+r*1.4, z)], .030, TEAL, 6)
    o += ball('Glow', r, r*1.05, r, '#ffe2a0', 20, 14).move(x, y, z)+turned_('Gilt', [(0, r*1.62), (r*.30, r*1.50), (r*.78, r*1.02), (r*.70, r*.80), (0, r*.86)], GOLD, 20).move(x, y, z)
    return o+ball('Gilt', r*.26, r*.30, r*.26, GOLD, 12, 8).move(x, y-r*1.12, z)


def structure(r):
    for z, open_ in ((-7.5, False), (11.2, True)):
        r.put(arch(3.72, 2.3, .33, z, 9))
        for s in (-1, 1):
            r.put(arch(1.55, 2.4, .23, z, 5).move(s*5.75)); r.put(arch(1.55, 2.4, .23, z, 5).move(s*9.45))
            for x in (3.95, 7.6, 11.2):
                r.put(column(6.9, .38 if x < 5 else .33).move(s*x, -.5, z))
        r.put(sausage('Gloss', [(-11.3, 6.75, z), (11.3, 6.75, z)], .30, TEAL, 14)); r.put(sausage('Gloss', [(-11.2, 6.24, z), (11.2, 6.24, z)], .12, CREAM, 10))
        if not open_:
            r.put(sausage('Gloss', [(-11.2, .16, z), (11.2, .16, z)], .20, TEAL, 12)); r.put(sausage('Gloss', [(-11.2, .55, z), (11.2, .55, z)], .10, CREAM, 10))
    for s in (-1, 1):
        side = Shape()
        for i in range(5):
            side += arch(1.55, 2.4, .23, 0, 5).move(-7.5+1.87+3.74*i)
            if i:
                side += column(6.9, .33).move(-7.5+3.74*i, -.5, 0)
        side += sausage('Gloss', [(-7.5, 6.75, 0), (11.2, 6.75, 0)], .30, TEAL, 14)+sausage('Gloss', [(-7.5, .16, 0), (11.2, .16, 0)], .20, TEAL, 12)+sausage('Gloss', [(-7.5, .55, 0), (11.2, .55, 0)], .10, CREAM, 10)
        r.put(side.turn(y=-pi/2 if s < 0 else pi/2).size(1, 1, 1).move(s*11.2, 0, 0) if s < 0 else side.map(lambda v: np.c_[v[:, 2]+11.2, v[:, 1], v[:, 0]], True))
    # Ribs of the roof.
    for i in range(6):
        z = -7.5+3.74*i
        r.put(sausage('Gloss', smooth_path([(-11.2, 6.8, z), (-7.6, 9.2, z), (0, 10.8, z), (7.6, 9.2, z), (11.2, 6.8, z)], 26), .20, TEAL, 10))
    for x, y in ((0, 10.8), (-7.6, 9.2), (7.6, 9.2)):
        r.put(sausage('Gloss', [(x, y, -7.5), (x, y, 11.2)], .16, CREAM, 10))
    for at in ((-4.7, 3.7, -4.2), (4.8, 3.9, -4.0), (-6.2, 3.3, 2.6), (6.3, 3.5, 2.8), (-3.1, 4.6, 8.6), (3.1, 4.6, 8.6)):
        r.put(lamp(at))


def planted(r, h, body, seed, tones, leaves=9, size=.95):
    """A pot full of fat leaves with flowers on top."""
    q = random.Random(seed)
    o = pot(r, h, body, CREAM, GOLD)
    o += bush(leaves, size, size*.30, LEAF_LO, LEAF_HI, seed, (.20, 1.05), .10).move(0, h*.88, 0)
    for i in range(6):
        a = i*2.4+seed; d = r*q.uniform(.35, .95); y = h+size*q.uniform(.50, .92)
        o += sausage('Leaf', smooth_path([(0, h*.9, 0), (d*.45*cos(a), h+(y-h)*.55, d*.45*sin(a)), (d*cos(a), y, d*sin(a))], 6), .026, '#3fae52', 6)
        o += flower(size*q.uniform(.15, .20), tones[i % len(tones)], '#ffd23f' if tones[i % len(tones)] != '#ffd23f' else '#ff9a3c').turn(x=.55).turn(y=pi/2-a).move(d*cos(a), y, d*sin(a))
    return o


def plants(r):
    pink, white, orange, violet, yellow = '#ff7fb4', '#fff8ee', '#ff9a4c', '#b894ff', '#ffd23f'
    for x, z, s, body, tones in ((-3.25, -3.55, 1.0, CORAL, (yellow, white, orange)), (3.25, -3.55, 1.0, '#54c8e8', (white, yellow, pink)),
                                 (-4.35, 1.0, .92, '#b78bff', (white, pink, yellow)), (4.35, .8, .92, CORAL, (pink, white, orange)),
                                 (-4.35, 5.0, .90, '#54c8e8', (orange, yellow, white)), (4.35, 5.2, .90, '#b78bff', (yellow, pink, white)),
                                 (-4.30, 9.3, .95, CORAL, (pink, white, violet)), (4.30, 9.3, .95, '#54c8e8', (yellow, orange, white))):
        r.put(planted(.52*s, .72*s, body, int(abs(x*7+z*3)), tones, 9, 1.05*s).move(x, .0 if abs(x) < 3.5 else -.10, z))
    # Big tufts that grow out of the pond.
    for i, (x, z, l) in enumerate(((-5.9, -5.0, 2.1), (6.0, -5.1, 2.2), (-7.9, -2.4, 1.9), (8.0, -1.6, 2.0), (-6.6, 6.6, 1.7), (6.7, 6.9, 1.7), (-10.0, 9.6, 2.0), (10.0, 9.8, 2.1), (-9.9, -6.2, 2.3), (9.9, -6.3, 2.3))):
        r.put(bush(9, l, l*.30, '#0f7d58' if i % 2 else LEAF_LO, '#6fdc78' if i % 2 else LEAF_HI, i, (.12, .95), .17).move(x, -.25, z))
        for k in range(3):
            a = i*1.3+k*2.1
            r.put(flower(.23, (pink, yellow, white, orange)[(i+k) % 4], orange if (i+k) % 4 == 1 else yellow).turn(x=.7).turn(y=a).move(x+.55*sin(a), -.1+l*(.42+.13*k), z+.55*cos(a)))
    # Lilies.
    for i, (x, z, k) in enumerate(((-5.2, -2.4, .80), (-6.4, -.6, .62), (5.3, -2.7, .84), (6.5, -.2, .66), (-1.6, -4.6, .70), (1.7, -4.7, .78), (-.1, -5.9, .92), (-3.4, -5.9, .60), (3.6, -6.1, .64), (-5.6, 3.2, .80), (5.7, 3.4, .84), (-6.9, 4.7, .55), (7.0, 4.9, .58), (-5.3, 7.8, .66), (5.4, 8.1, .70), (-7.3, 1.7, .50), (7.3, 1.6, .52), (-8.6, .9, .70), (8.7, 1.2, .66))):
        r.put(pad(k, seed=i).move(x, -.15, z))
        if i % 2 == 0:
            r.put(lotus(k*.50, ('#ff9cc8', '#fff4f8', '#c9a4ff', '#ffc46a')[i//2 % 4], '#ffffff').move(x+.1*k, -.08, z-.1*k))
    # Garlands along the big beam.
    for s in (-1, 1):
        p = smooth_path([(s*3.9, 6.3, -7.0), (s*5.6, 5.3, -6.8), (s*7.6, 6.2, -7.0), (s*9.4, 5.4, -6.8), (s*11.1, 6.2, -7.0)], 26)
        for i, at in enumerate(p):
            r.put(ball('Leaf', .24, .20, .24, two(LEAF_LO, LEAF_HI, -.2, .2), 12, 8).move(at[0], at[1]+.05*sin(i*2.), at[2]+.10*sin(i*3.1)))
            if i % 4 == 1:
                r.put(flower(.19, (pink, white, yellow)[i//4 % 3], yellow if i//4 % 3 != 2 else orange).turn(x=1.25).move(at[0], at[1]-.06, at[2]+.26))


def walk(r):
    """Candy stones along the path, and the two terraces beside the pond."""
    n = 11
    for i in range(n):
        z = -2.75+13.6*(i+.5)/n
        for s in (-1, 1):
            r.put(bun('Gloss', .34, .30, 13.6/n*.94, CREAM if i % 2 else MINT, .9, 6).move(s*3.72, -.06, z))
    for i in range(6):
        r.put(bun('Gloss', 7.4/6*.94, .30, .34, MINT if i % 2 else CREAM, .9, 6).move(-3.7+7.4*(i+.5)/6, -.06, -2.92))
    for s in (-1, 1):
        r.put(bun('Stone', 3.2, .5, 14.6, '#ffe9c4', .8).move(s*9.75, -.30, 3.6)); r.put(bun('Stone', 4.6, .5, 1.8, '#ffe9c4', .8).move(s*5.9, -.30, 10.4))
        for i, (x, z) in enumerate(((9.0, 6.6), (9.1, 1.8))):
            r.put(tree(2.6+.2*i, '#ffa52e' if i else '#ff7f5a', i+(s > 0)*3).move(s*x, -.05, z))
        r.put(seat().turn(y=-s*pi/2).move(s*10.1, -.05, 4.2))


def tree(h, fruit, seed):
    """A lollipop of an orange tree in a round tub."""
    q = random.Random(seed)
    o = pot(.46, .66, '#54c8e8' if seed % 2 else CORAL, CREAM)
    o += sausage('Bark', smooth_path([(0, .55, 0), (.05, h*.34, .02), (-.03, h*.62, 0)], 8), .085, '#a8643c', 10)
    c = np.array([0, h*.80, 0]); k = h*.27
    puffs = [(0, .1), (1.05, -.35), (2.1, .15), (3.15, -.3), (4.2, .1), (5.25, -.3), (.5, .80), (2.0, .95), (3.6, .85), (5.1, .75), (0, 1.55), (2.6, -.95), (5.6, -.95)]
    o += group([ball('Leaf', k*.80, k*.80, k*.80, '#17904e', 18, 12).move(*c)]+[ball('Leaf', k*.50, k*.50, k*.50, two('#1c9c50', '#92e85e', -k*.5, k*.5), 18, 12).move(*(c+k*.66*np.array([cos(a)*cos(b), sin(b), sin(a)*cos(b)]))) for a, b in puffs])
    for i in range(9):
        a, y = i*2.4+.4, q.uniform(-.7, .75)
        d = np.array([sqrt(1-y*y)*cos(a), y, sqrt(1-y*y)*sin(a)])
        o += ball('Skin', k*.20, k*.20, k*.20, fruit, 14, 10).move(*(c+d*k*1.14))
    return o


def seat():
    o = bun('Gloss', 1.7, .20, .62, CORAL, .9).move(0, .46, 0)+bun('Gloss', 1.7, .62, .20, CORAL, .9).turn(x=-.16).move(0, .88, -.28)
    for x in (-.62, .62):
        o += pill('Gloss', .10, .44, CREAM, 14).move(x, 0, .16)+pill('Gloss', .10, .44, CREAM, 14).move(x, 0, -.18)
    return o+ball('Cloth', .24, .20, .12, '#ffe07a', 16, 10).move(-.45, .74, -.10)


def fountain(k):
    o = ring('Stone', k*.98, .28, '#fff0d4', 44, 12).move(0, .26, 0)+lathe('Glow', [(k*.92, .24), (.0, .24)], '#7ae4f2', 40)
    o += turned_('Stone', [(.0, .05), (.52, .10), (.30, .42), (.20, .86), (.34, 1.12), (.0, 1.2)], '#ffe2b8', 24)
    o += ring('Stone', .74, .19, '#fff0d4', 34, 10).move(0, 1.26, 0)+ball('Glow', .70, .12, .70, '#9aeef8', 24, 8).move(0, 1.28, 0)
    o += turned_('Stone', [(.0, 1.2), (.20, 1.36), (.13, 1.70), (.22, 1.90), (.0, 1.96)], '#ffe2b8', 20)+ring('Stone', .34, .12, '#fff0d4', 26, 10).move(0, 1.98, 0)
    return o+ball('Gilt', .22, .22, .22, GOLD, 18, 12).move(0, 2.24, 0)


def garden(r):
    """What you see through the open door behind you."""
    for i in range(3):
        r.put(bun('Stone', 7.6-.3*i, .26, .72, '#ffeccb', .9).move(0, -.18-.16*i, 12.0+.55*i))
    for i in range(8):
        for s in (-1, 1):
            r.put(bun('Stone', 3.3, .22, 2.0, '#ffe6bd' if (i+(s > 0)) % 2 else '#fff2da', .9).move(s*1.72, -.62, 14.3+2.12*i))
    r.put(fountain(1.9).move(0, -.52, 19.4))
    for s in (-1, 1):
        for i in range(4):
            r.put(bun('Leaf', 1.2, 1.15, 3.7, two('#1a9a52', '#86e060', -.5, .5), .9, 8).move(s*4.8, -.10, 15.0+4.2*i))
            o = pot(.40, .50, CORAL, CREAM)
            for y, k in ((.86, .42), (1.48, .33), (1.98, .25)):
                o += ball('Leaf', k, k, k, two('#1a9a52', '#8ee464', -k, k), 20, 14).move(0, y, 0)
            r.put(o.move(s*3.75, -.52, 13.3+4.2*i))
        r.put(ball('Leaf', 26, 1.2, 26, two('#6fd06a', '#a8ec7c', -.2, 1.2), 40, 8, 0.).move(s*30.2, -1.0, 28))


if __name__ == '__main__':
    r = Room('Glasshouse')
    with coarse(.72):
        structure(r)
    with coarse(.76):
        plants(r); walk(r)
    with coarse(.62):
        garden(r)
    with coarse(.8):
        hills(r, ((22, 11, 9.0, 4.2, '#58c878', '#a6ec84'), (36, 13, 13., 8.0, '#58c4a4', '#9ee8b4'), (56, 13, 21., 15., '#7cc8d8', '#b4ecec')), gap=(.62, 1))
    r.write('glasshouse.glb', reach=.9, samples=32, no_bake=('Glow', 'Distant'))
    b = Room('Butterfly')
    s = Shape()
    for side in (-1, 1):
        s += ball('Petal', .028, .0045, .024, '#ffb03c', 12, 6).move(side*.027, 0, .012)+ball('Petal', .020, .0040, .017, '#ff7f4a', 12, 6).move(side*.022, 0, -.020)
    b.put(s+ball('Petal', .0060, .0060, .026, '#5a3a4c', 8, 6)); b.write('butterfly.glb', bake=False)
