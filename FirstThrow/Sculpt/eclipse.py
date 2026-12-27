# Eclipse Hall, where the boss lives: a round stage on a rock above the clouds, among the suns it has already eaten.
from toy import *

MID, R = (0, 0, 4.8), 5.6
NIGHT, SLATE, LILA, SILVER, GOLD, CREAM, CORAL = '#24244e', '#44447e', '#7c7ab8', '#c4c6ea', '#e8a83c', '#f0e6c8', '#e86a4a'
ASH, SMOKE = '#5a4450', '#9a7a76'
rng = random.Random(1212)


def around(a, r, y=0.):
    """A point on a circle around the middle of the floor. 0 is toward the boss."""
    return MID[0]+r*sin(a), y, MID[2]-r*cos(a)


def dead_sun(r, seed, lit=0):
    """A sun with the fire eaten out of it. Its eyes are closed."""
    q = random.Random(seed)
    o = ball('Skin', r, r, r*.90, two(ASH, SMOKE, -r, r), 30, 18)
    for i in range(12):
        if q.random() < .25:
            continue
        o += turned_('Skin', [(r*.20, 0), (r*.17, r*.16), (0, r*(.52 if i % 2 == 0 else .36)*q.uniform(.7, 1.05))], '#7a4a3a', 11, 8).move(0, r*.90, 0).turn(z=tau*i/12)
    for k in (-1, 1):
        o += sausage('Gloss', [(k*r*.16, r*.16, r*.86), (k*r*.34, r*.04, r*.83), (k*r*.54, r*.16, r*.72)], r*.050, NIGHT, 8, 7)
        o += sausage('Skin', [(k*r*.12, r*.40, r*.82), (k*r*.36, r*.40, r*.77), (k*r*.60, r*.26, r*.66)], r*.075, ASH, 9, 7)
    o += sausage('Gloss', [(-r*.26, -r*.38, r*.79), (0, -r*.26, r*.86), (r*.26, -r*.38, r*.79)], r*.045, NIGHT, 8, 7)
    # Tooth marks: a bite out of the side.
    for i in range(4):
        a = -.75+.42*i
        o += ball('Gloss', r*.20, r*.20, r*.20, NIGHT, 12, 8).move(r*.90*cos(a), r*.90*sin(a), r*.16)
    if lit:
        for i in range(3):
            a = 2.0+1.3*i
            o += sausage('Glow', [(r*k*cos(a+.3*k), r*k*sin(a+.3*k), r*.90*sqrt(max(0, 1-k*k))+.004) for k in np.linspace(.35, .80, 5)], r*np.linspace(.045, .020, 5), '#ff7a2c', 7)
    return o


def platform(r):
    x, _, z = MID
    # A curb of cushions, lower at the front, where the boss holds on.
    n = 30
    for i in range(n):
        a = tau*(i+.5)/n
        low = .10 if cos(a) > .82 else 0.
        r.put(bun('Stone', tau*R/n*.95, .46, .56, LILA if i % 2 else SLATE, .9, 6).turn(y=-a).move(*around(a, R-.02, -.06-low)))
    r.put(ring('Gilt', R+.20, .11, SILVER, 96, 10).move(x, -.30, z))
    # The rock it stands on.
    o = turned_('Stone', [(R+.30, -.30), (R+.10, -1.2), (R*.72, -3.2), (R*.42, -5.2), (R*.16, -7.4), (0, -7.9)], two(NIGHT, SLATE, -6.5, -.4), 40, 26)
    for i in range(26):
        a, h = rng.uniform(0, tau), rng.uniform(.6, 5.4)
        k = (R+.1)*(1-h/8.2)**.72; s = rng.uniform(.5, 1.05)*(1-.08*h)
        o += pebble('Stone', s, s*1.15, s, NIGHT, SLATE, i).move(k*sin(a), -h, -k*cos(a))
    r.put(o.move(x, 0, z))


def moon(r0, phase):
    """A round lamp with its dark side turned: 0 new, .5 full, 1 new again."""
    a = phase*tau
    toward = np.array([sin(a), 0, -cos(a)])
    def tone(v):
        return mix('#2c2c5e', CREAM, ease(-.05, .05, (v/np.linalg.norm(v, axis=1)[:, None])@toward))
    return ball('Gloss', r0, r0, r0, tone, 32, 20)


def balustrade(r):
    """Fourteen fat posts carry the phases of the moon."""
    order = sorted(a*s for s in (1, -1) for a in (.72, 1.08, 1.44, 1.80, 2.16, 2.52, 2.80))
    for i, a in enumerate(order):
        at = around(a, R-.42)
        post = turned_('Stone', [(.27, 0), (.25, .12), (.15, .28), (.14, .60), (.22, .88), (.20, 1.0)], two(SLATE, LILA, 0, 1.), 22)+ring('Gilt', .17, .055, SILVER, 24, 9).move(y=.26)+ring('Gilt', .19, .055, SILVER, 24, 9).move(y=.98)
        if i in (4, 10):
            r.put(post.turn(z=1.32, y=a).move(at[0], .18, at[2])); r.put(moon(.25, i/13).move(at[0]-.55*sin(a), .25, at[2]+.65*cos(a)))
            continue
        r.put(post.move(*at)); r.put(moon(.25, i/13).turn(y=-a).move(at[0], 1.24, at[2]))
    # A rail between them, broken in three places.
    for i in range(len(order)-1):
        a, b = order[i], order[i+1]
        if b-a > .5 or i in (3, 4, 9, 10):
            continue
        for y, k in ((.72, .062), (.38, .048)):
            r.put(sausage('Gilt', [around(a+(b-a)*t, R-.42, y-.05*sin(pi*t)) for t in np.linspace(.06, .94, 9)], k, SILVER, 10))
        for t in (.33, .67):
            p = around(a+(b-a)*t, R-.42)
            r.put(ball('Gilt', .085, .085, .085, GOLD, 12, 8).move(p[0], .55, p[2]))


def orrery(r):
    """Two great rings turn behind the boss, with the course of an eclipse on the first."""
    r.node('RingA', (0, 2.46, -4.6))
    A = 5.0
    o = ring('Gilt', A, .215, LILA, 120, 13).turn(x=pi/2)+ring('Gilt', A-.27, .070, SILVER, 120, 8).turn(x=pi/2).move(0, 0, .12)
    for i in range(48):
        if i % 4:
            o += ball('Gilt', .075, .075, .06, GOLD, 10, 7).move(0, A, .20).turn(z=tau*i/48)
    for i in range(12):
        w = tau*i/12; k = (i-6)/6
        dial = ball('Gloss', .50, .50, .13, '#1c1c44', 32, 9)+ring('Gilt', .50, .095, SILVER, 38, 11).turn(x=pi/2)
        # From a whole sun to a covered one and back.
        phase = lambda v, k=k: mix('#ffd888', '#2a2a5e', ease(.335, .315, np.hypot(v[:, 0]-k*.66, v[:, 1])))
        dial += grid('Glow', lambda u, v: (.31*v*cos(tau*u), .31*v*sin(tau*u), .168-.040*v*v), 44, 12, phase, True)
        o += dial.move(A*cos(w), A*sin(w), .10)
    r.put(o, 'RingA')
    r.node('RingB', (0, 2.46, -5.4))
    B = 6.7
    o = ring('Gilt', B, .160, SLATE, 120, 12).turn(x=pi/2)
    for i in range(24):
        w = tau*i/24
        o += turned_('Gilt', [(.13, 0), (.11, .20), (0, .62 if i % 2 == 0 else .38)], SILVER if i % 2 == 0 else GOLD, 12, 8).turn(z=w-pi/2).move((B+.08)*cos(w), (B+.08)*sin(w), 0)
    for w, k, c in ((.6, .50, CORAL), (2.5, .38, CREAM), (4.4, .60, '#8a7ce0')):
        o += ball('Gloss', k, k, k, two(mix(c, NIGHT, .5), c, -k, k), 28, 18).move(B*cos(w), B*sin(w), .05)+ring('Gilt', k*1.45, .065, GOLD, 44, 9, .6).turn(x=pi/2+.42).move(B*cos(w), B*sin(w), .05)
    r.put(o, 'RingB')


def column(h, broken=True):
    o = bun('Stone', 1.35, .42, 1.35, SLATE, .9, 7).move(0, .16, 0)+ring('Stone', .54, .15, LILA, 30, 10).move(0, .44, 0)
    o += lathe('Stone', [(.45, .4), (.46, h*.4), (.42, h)], two(SLATE, LILA, .4, h), 34, 8, .20, cap=False)+ring('Gilt', .46, .08, SILVER, 28, 9).move(y=h*.60)
    if broken:
        return o+ball('Stone', .43, .24, .43, LILA, 22, 7).move(.05, h, 0)+ball('Stone', .20, .20, .20, LILA, 12, 8).move(-.22, h+.16, .05)
    return o+ring('Stone', .52, .17, LILA, 30, 10).move(0, h+.08, 0)+bun('Stone', 1.40, .36, 1.40, SLATE, .9, 7).move(0, h+.36, 0)


def island(k, seed):
    o = pebble('Stone', k, k*.95, k*.95, NIGHT, SLATE, seed).move(0, -k*.72, 0)+ball('Stone', k*1.02, k*.26, k*.98, LILA, 30, 9).move(0, -k*.18, 0)
    q = random.Random(seed)
    for i in range(4):
        a = q.uniform(0, tau); s = k*q.uniform(.24, .40)
        o += pebble('Stone', s, s, s, NIGHT, SLATE, seed*9+i).move(k*.75*cos(a), -k*q.uniform(.6, 1.2), k*.7*sin(a))
    return o


def ruins(r):
    """Pieces of the hall that have come loose and hang in the air."""
    for name, items in (('DriftA', ((-7.6, -.9, -2.4, 1.55, 4.4, 1, 1), (8.2, -1.3, .6, 1.70, 5.2, 2, 0), (-8.8, -1.1, 6.4, 1.6, 3.4, 3, 1), (6.4, -.4, -7.4, 1.35, 5.6, 7, 0))),
                        ('DriftB', ((7.0, -.7, -3.6, 1.35, 3.0, 4, 1), (-6.4, .1, -6.4, 1.25, 5.8, 5, 0), (9.2, -1.2, 7.2, 1.5, 4.0, 6, 1), (-10.8, -1.6, 1.6, 1.9, 6.6, 8, 0)))):
        r.node(name, (0, 0, 0))
        for x, y, z, k, h, seed, broken in items:
            r.put(island(k*1.05, seed).move(x, y+.12, z), name); r.put(column(h, broken).turn(y=seed*.7).move(x, y, z), name)
            q = random.Random(seed*10)
            for i in range(3):
                s = q.uniform(.16, .36)
                r.put(pebble('Stone', s, s, s, NIGHT, LILA, seed*10+i).move(x+q.uniform(-1.9, 1.9), y-q.uniform(1.4, 3.0), z+q.uniform(-1.5, 1.5)), name)
    for i in range(18):
        a = rng.choice((-1, 1))*rng.uniform(.62, 2.35); d = rng.uniform(8., 15.); s = rng.uniform(.22, .80)
        r.put(pebble('Stone', s, s*rng.uniform(.8, 1.1), s, NIGHT, LILA, 200+i).move(MID[0]+d*sin(a), rng.uniform(-2.5, 5.8), MID[2]-d*cos(a)), 'DriftA' if i % 2 else 'DriftB')


def gate(r):
    """The way in, behind you: two horns of a moon that have closed."""
    z = MID[2]+R+1.9
    r.put(island(3.1, 77).size(1.15, 1, 1).move(0, -.32, z+.3))
    r.put(bun('Stone', 2.8, .44, 2.7, LILA, .9, 8).move(0, -.18, z-1.3))
    for s in (-1, 1):
        t = np.linspace(.14, pi-.04, 26)
        horn = [(s*2.05*sin(k), 2.55-2.62*cos(k), z+.02) for k in t]
        r.put(sausage('Stone', horn, .10+.46*np.sin(t)**.9, two(SLATE, SILVER, 0, 5), 18))
        for i in range(6):
            k = .55+.40*i
            r.put(moon(.17, i/5).move(s*2.08*sin(k), 2.55-2.62*cos(k), z-.50*sin(k)**.9-.06))
    door = ball('Gloss', 1.55, 2.05, .30, '#1c1c44', 40, 11).move(0, 2.45, z+.25)+ring('Gilt', 1.52, .13, SILVER, 56, 11).turn(x=pi/2).size(1, 1.32, 1).move(0, 2.45, z+.05)
    for i in range(16):
        door += turned_('Gilt', [(.14, 0), (.12, .20), (0, .62 if i % 2 == 0 else .42)], GOLD if i % 2 else SILVER, 12, 8).move(0, .60, 0).turn(z=tau*i/16).move(0, 2.55, z-.06)
    door += ball('Gloss', .60, .60, .22, NIGHT, 30, 10).move(0, 2.55, z-.04)+ring('Glow', .62, .055, '#ff4a4a', 44, 9).turn(x=pi/2).move(0, 2.55, z-.12)
    for s in (-1, 1):
        door += ball('Glow', .20, .085, .05, '#ff4a4a', 18, 8).turn(z=-s*.45).move(s*.24, 2.60, z-.24)
    r.put(door)


def feast(r):
    """What is left of the suns it has eaten."""
    for x, y, z, k, turn, seed, lit in ((-3.95, .52, 1.55, .62, (-.35, .55, .30), 1, 1), (4.15, .40, 2.05, .48, (-.25, -.75, -.35), 2, 0), (3.75, .30, 7.35, .38, (-.5, -1.9, .4), 3, 1), (-3.90, .34, 6.9, .42, (-.4, 1.9, -.5), 4, 0), (-3.35, .22, .55, .28, (-.5, .3, -.9), 5, 0),
                                        (3.45, .24, .60, .30, (-.3, -.35, .8), 6, 1), (-2.7, .20, 9.0, .26, (-.4, 2.6, .3), 7, 0)):
        r.put(dead_sun(k, seed, lit).turn(*turn).move(x, y, z))
    r.node('Husks', (0, 0, 0))
    for x, y, z, k, turn, seed in ((-6.2, 4.6, -5.4, .85, (.2, .5, .4), 11), (7.6, 5.4, -4.2, .65, (.1, -.6, -.3), 12), (-9.4, 3.4, 2.6, .75, (.1, 1.2, .6), 13), (8.8, 2.6, 4.0, .55, (0, -1.4, .2), 14), (-5.0, 6.6, 9.5, .70, (.3, 2.4, .1), 15), (5.6, 5.8, 11.0, .60, (.3, -2.6, .5), 16)):
        r.put(dead_sun(k, seed, 1).turn(*turn).move(x, y, z), 'Husks')


if __name__ == '__main__':
    r = Room('EclipseHall')
    platform(r); balustrade(r); orrery(r)
    with coarse(.8):
        ruins(r); gate(r)
    feast(r)
    r.write('eclipse_hall.glb', reach=1.1, samples=32)
