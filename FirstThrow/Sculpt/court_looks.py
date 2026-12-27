# What only one look of Moon Court has. Blood Moon: spider lilies, crows, bats and dead trees. Blossom Court: cherry trees and petals on the lake.
from kit import *
from court import plum, WATER

RED = '#d21a22'


def ribbon(finish, path, width, colour, up=(0, 1, 0)):
    """A thin strip along a path, folded a little in the middle."""
    p, t, _, _ = frames(path, False)
    side = np.cross(t, np.array(up, float)); side /= np.linalg.norm(side, axis=1)[:, None]+1e-9
    lift = np.cross(side, t)
    w = np.broadcast_to(np.asarray(width, float), (len(p),))[:, None]
    v = np.stack([p-side*w, p+lift*w*.35, p+side*w], 1).reshape(-1, 3)
    f = [(i*3+k, i*3+k+1, i*3+k+4, i*3+k+3) for i in range(len(p)-1) for k in (0, 1)]
    return make(finish, v, f, colour)


def lily(seed, h):
    """A red spider lily: no leaves, a bare stem, petals that curl right back and long whiskers."""
    q = random.Random(seed)
    lean = np.array([q.uniform(-.09, .09), 0, q.uniform(-.09, .09)])
    stem = smooth_path([(0, -.05, 0), lean*.3+(0, h*.5, 0), lean+(0, h, 0)], 6)
    o = tube('Leaf', stem, np.linspace(.0100, .0070, 7), lambda v: mix('#1c2a14', '#5a2418', ease(h*.4, h, v[:, 1])), 5)
    top = stem[-1]
    n = q.choice((6, 7))
    for i in range(n):
        a = tau*i/n+q.uniform(-.2, .2)
        out = np.array([cos(a), 0, sin(a)])
        heart = top+out*.028+(0, .016, 0)
        # Five petals to a flower, all curling out and down again.
        for k in range(5):
            b = a+(k-2)*.62+q.uniform(-.1, .1)
            d = np.array([cos(b), 0, sin(b)])
            r = q.uniform(.060, .078)
            curl = [heart, heart+d*r*.45+(0, .036, 0), heart+d*r*.95+(0, .044, 0), heart+d*r*1.28+(0, .018, 0), heart+d*r*1.22+(0, -.016, 0)]
            tone = q.uniform(.75, 1.15)
            o += ribbon('Petal', smooth_path(curl, 5), [.0055, .0085, .0090, .0075, .0050, .0014], lambda v, tone=tone, heart=heart: mix('#7c0610', '#f0303a', ease(.0, .10, np.linalg.norm(v-heart, axis=1)))*tone)
        for k in range(4):
            b = a+(k-1.5)*.42+q.uniform(-.08, .08)
            d = np.array([cos(b), 0, sin(b)])
            whisker = smooth_path([heart, heart+d*.070+(0, .020, 0), heart+d*.135+(0, .052, 0), heart+d*.165+(0, .105, 0)], 4)
            o += tube('Petal', whisker, [.0020, .0019, .0017, .0015, .0013], '#ff5a52', 3)
            o += ball('Petal', .0050, .0032, .0050, '#ffd27a', 5, 3).move(*whisker[-1])
    return o


def crow(turn=0., nod=0.):
    """It sits on a post and looks at you."""
    ink = lambda v: mix('#050407', '#241a2c', ease(-.05, .26, v[:, 1])*(.6+.4*np.sin(v[:, 2]*60)))
    body = ball('Gloss', .085, .105, .165, ink, 20, 12).turn(x=-.55).move(0, .155, -.015)
    body += ball('Gloss', .066, .080, .085, ink, 16, 9).move(0, .235, .065)
    for s in (-1, 1):
        # Folded wings: three rows of long feathers.
        for row, (n, long, y) in enumerate(((5, .23, .205), (5, .27, .180), (4, .30, .150))):
            for i in range(n):
                t = i/(n-1)
                f = leaf('Gloss', long*(1-.12*t), .024, lambda v, t=t: mix('#07060a', '#32263c', .25+.5*t+.25*np.sin(v[:, 2]*40)), .25, .10, 5)
                body += f.turn(x=.70+.10*t, y=pi+s*(.10+.05*t)).move(s*(.070+.012*row), y-.030*t, .055-.030*t-.02*row)
        for i in range(3):
            body += tube('Iron', [(s*.032, .065, .005), (s*.034, .010, .012), (s*.034+(i-1)*.016, .002, .045)], .0052, '#1a1418', 5)
    for i in range(5):
        body += leaf('Gloss', .24, .020, '#0b090e', .12, .05, 4).turn(x=.62, y=pi+(i-2)*.13).move(0, .105, -.115)
    head = ball('Gloss', .056, .054, .062, ink, 18, 11)
    beak = grid('Gloss', lambda u, v: (.020*(1-v)**.8*cos(tau*u), (.021*(1-v)**.9)*sin(tau*u)-.020*v*v, .045+.105*v), 10, 7, '#17121a', True)
    head += beak+tube('Iron', [(0, -.004, .050), (0, -.010, .100), (0, -.022, .138)], .0022, '#000000', 4)
    for s in (-1, 1):
        head += ball('Glow', .0110, .0110, .0080, '#ff2a14', 10, 6).turn(y=s*.9).move(s*.044, .014, .036)
        head += tube('Gloss', [(s*.030, .034, .052), (s*.050, .024, .040), (s*.056, .012, .022)], .0060, '#030205', 5)
    for i in range(7):
        a = pi*(i+.5)/7
        head += leaf('Gloss', .07, .013, '#0a080d', .3, .1, 3).turn(x=1.0, y=pi).move(.036*cos(a), .010, -.020-.012*sin(a))
    return body+head.turn(x=nod, y=turn).move(0, .305, .095)


def bat():
    """Wings along X, flying toward -Z."""
    o = ball('Wing', .024, .022, .052, '#07050a', 10, 6)
    for s in (-1, 1):
        o += tube('Wing', [(s*.010, .012, -.040), (s*.016, .040, -.048)], [.010, .001], '#0c0810', 4)
        tips = [(0, .030), (.10, .062), (.20, .070), (.30, .040), (.385, -.030)]
        edge = []
        for i in range(len(tips)-1):
            a, b = np.array(tips[i]), np.array(tips[i+1])
            for t in (0, .33, .66):
                p = a+(b-a)*t
                edge.append((p[0], p[1]-.028*sin(pi*t)))
        edge.append(tips[-1])
        front = [(0, -.022), (.07, -.052), (.15, -.075), (.24, -.066), (.32, -.044), (.385, -.030)]
        def at(u, v, edge=edge, front=front):
            def along(line, t):
                x = t*(len(line)-1); i = min(int(x), len(line)-2); k = x-i
                return np.array(line[i])*(1-k)+np.array(line[i+1])*k
            p = along(front, u)*(1-v)+along(edge, u)*v
            return (s*p[0], .006*sin(pi*v), p[1])
        o += grid('Wing', at, 12, 2, lambda v: mix('#0a0610', '#3a0d14', ease(.02, .36, np.abs(v[:, 0]))))
    return o


def sheet(name, shape, **bake):
    r = Room(name)
    r.put(shape)
    r.write('%s.glb' % name, **bake)


def blood():
    sheet('spider_lily', lily(3, .56), reach=.12, samples=32)
    sheet('crow', crow(), reach=.10, samples=40)
    sheet('bat', bat(), bake=False)
    r = Room('blood_moon')
    q = random.Random(66)
    # Dead trees on both sides, with a few last leaves.
    for seed, h, x, z, turn in ((21, 5.6, -6.7, -3.6, .4), (24, 6.2, 6.9, -5.0, 2.2), (28, 4.6, -7.4, 7.4, 1.0), (29, 4.8, 7.6, 6.4, 3.0)):
        tree = plum(seed, h, 1.05, 46).tint(lambda v, c: c)
        parts = []
        for k, v, f, c, s in tree.parts:
            tone = np.tile(rgb('#8c0f16'), (len(v), 1))*(.5+q.random()) if k == 'Petal' else mix('#060407', '#1d1016', .5+.5*np.sin(v[:, 1]*19+v[:, 0]*13))
            parts.append((k, v, f, tone, s))
        r.put(Shape(parts).turn(y=turn).move(x, WATER-.1, z))
    from court import rock
    for x, z, sx, sz, k in ((-6.7, -3.6, 1.2, 1.0, 31), (6.9, -5.0, 1.3, 1.1, 32), (-7.4, 7.4, 1.1, .9, 33), (7.6, 6.4, 1.2, 1., 34),
                            (-5.3, 1.2, .9, 1.5, 35), (5.3, 1.0, .9, 1.4, 36), (-4.3, -2.9, 1.3, .8, 37), (4.2, -3.1, 1.2, .8, 38), (0.2, -4.6, 1.9, .7, 39)):
        r.put(rock(sx, .42, sz, k, '#2a1720').move(x, WATER-.10, z))
    r.write('blood_moon.glb', reach=.8)


def cherry(seed, h, spread, count, leanx=0.):
    """A wild cherry in full bloom: rounder clouds than the old plum, and nearly white."""
    tree = plum(seed, h, spread, count)
    q = random.Random(seed*7)
    parts = []
    for k, v, f, c, s in tree.parts:
        if k == 'Petal':
            tone = rgb(q.choice(['#fff4f7', '#ffdbe7', '#ffc2d8', '#ffb0cb', '#ffe8ef']))
            c = np.tile(tone, (len(v), 1))
        else:
            c = mix('#2a1a1c', '#6a4a48', .5+.5*np.sin(v[:, 1]*31+v[:, 0]*9))
        parts.append((k, v, f, c, s))
    return Shape(parts)


def blossom():
    from court import rock
    sheet('cherry', cherry(71, 6.4, 1.02, 1500), reach=.7)
    r = Room('blossom_court')
    # The trees stand on these four islets (moon_court.gd).
    for seed, x, z in ((71, -6.6, -2.4), (75, 6.7, -3.6), (73, 7.6, 5.4), (78, -7.8, 6.6)):
        r.put(rock(1.5, .55, 1.25, seed, '#7d7f86').move(x, WATER-.12, z))
        r.put(ball('Leaf', 1.25, .20, 1.05, lambda v: mix('#4f7a34', '#a8c45c', ease(-.02, .2, v[:, 1])), 26, 6, 0., 1.).move(x, WATER+.20, z))
    # Petals lie on the lake in long rafts.
    q = random.Random(12)
    raft = Shape()
    for i in range(1500):
        a = q.uniform(0, tau); d = 4.7+q.expovariate(.42)
        x, z = d*cos(a)+.6*sin(d*2+a*3), 1.4+d*sin(a)*1.05
        if (abs(x) < 2.7 and z > 3.) or math.hypot(x, z-1.4) < 4.55 or d > 17:
            continue
        s = q.uniform(.030, .058)
        raft += grid('Petal', lambda u, v, s=s: ((u*2-1)*s*.62*sin(pi*min(1, v*.86+.08)), .004*sin(v*3), s*1.6*(v-.5)), 1, 2, q.choice(['#ffd3e2', '#ffeaf1', '#ffb7d0'])).turn(y=q.uniform(0, tau)).move(x, WATER+.012, z)
    r.put(raft)
    r.write('blossom_court.glb', reach=.7)


if __name__ == '__main__':
    import sys
    todo = sys.argv[1:] or ['blood', 'blossom']
    for name in todo:
        globals()[name]()
