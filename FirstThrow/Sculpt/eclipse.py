# Eclipse Hall, where the boss lives: an observatory on a rock above the clouds, among the suns it has already eaten.
from kit import *

MID, R = (0, 0, 4.8), 5.6
STONE, DARK, PALE, SILVER, STEEL, GOLD, ASH = '#3a3b49', '#1b1b25', '#8f93a8', '#cfd5e6', '#7d849c', '#e2a23c', '#2a2220'
rng = random.Random(1212)


def marble(a=DARK, b=STONE, s=1.):
    """Dark stone, paler along the top edges and in thin veins."""
    def tone(v):
        k = .5+.5*np.sin(v[:, 0]*1.9*s+np.sin(v[:, 1]*2.7*s+v[:, 2]*1.3)*1.6+v[:, 2]*2.1*s)
        vein = np.exp(-(np.sin(v[:, 0]*2.7*s+np.sin(v[:, 1]*3.9*s)*1.2+v[:, 2]*3.3*s)/.06)**2)
        return mix(a, b, k)+(rgb(PALE)-mix(a, b, k))*(.38*vein)[:, None]
    return tone


def around(a, r, y=0.):
    """A point on a circle around the middle of the floor. 0 is toward the boss."""
    return (MID[0]+r*sin(a), y, MID[2]-r*cos(a))


def rock(radius, seed, tall=1.):
    """A rough boulder, flat on no side."""
    q = random.Random(seed)
    w = [(q.uniform(-1, 1), q.uniform(-1, 1), q.uniform(-1, 1), q.uniform(0, tau), q.uniform(1.2, 4.2)) for _ in range(9)]
    def at(u, v):
        a, b = tau*u, pi*(v-.5)
        d = np.array([sin(a)*cos(b), sin(b), cos(a)*cos(b)])
        k = 1.
        for x, y, z, f, s in w:
            k += .085*abs(sin(s*(x*d[0]+y*d[1]+z*d[2])*2.2+f))
        k -= .10*round(3.*sin(d[0]*3.1+d[1]*2.2+seed))/3.
        return d*radius*k*np.array([1, tall, 1])
    return grid('Stone', at, 22, 14, marble(DARK, STONE, .8), True).flip()


def dead_sun(r, seed, lit=0.):
    """A sun with the fire eaten out of it. Its eyes are closed."""
    q = random.Random(seed)
    skin = lambda v: mix(ASH, '#5a4632', .45+.45*np.sin(v[:, 0]*9/r+np.sin(v[:, 1]*7/r)*1.4))
    o = ball('Stone', r, r, r*.86, skin, 34, 20)
    for i in range(16):
        long = i % 2 == 0
        if q.random() < .28:
            continue
        s = spike('Gilt', r*(.62 if long else .40)*q.uniform(.6, 1.05), r*.17, r*.12, '#6b4a26', 0. if long else r*.05, 7, 1.)
        o += s.move(0, r*.92, 0).turn(z=tau*i/16+q.uniform(-.05, .05))
    for k in (-1, 1):
        lid = lambda t: (k*r*(.36+.18*(t-.5)*2), r*(.16-.10*sin(pi*t)), r*.86*sqrt(max(.05, 1-(.36+.18*(t-.5)*2)**2-.05))+.01)
        o += tube('Void', [lid(t) for t in np.linspace(0, 1, 9)], r*.030, '#0a0706', 6)
        o += tube('Stone', smooth_path([(k*r*.14, r*.42, r*.80), (k*r*.38, r*.36, r*.78), (k*r*.58, r*.20, r*.70)], 8), r*.045, '#4a3a2a', 6)
    o += tube('Void', smooth_path([(-r*.26, -r*.36, r*.80), (0, -r*.27, r*.86), (r*.26, -r*.36, r*.80)], 9), r*.026, '#0a0706', 6)
    # Tooth marks: a bite out of the side.
    for i in range(5):
        a = -.9+.34*i
        o += ball('Void', r*.15, r*.15, r*.15, '#0b0807', 10, 7).move(r*.93*cos(a), r*.93*sin(a), r*.18)
    if lit:
        for i in range(4):
            a = q.uniform(0, tau)
            o += tube('Glow', [(r*k*cos(a+.3*k), r*k*sin(a+.3*k), r*.86*sqrt(max(0, 1-k*k))+.004) for k in np.linspace(.30, .80, 6)], r*np.linspace(.022, .005, 6), '#ff6a1c', 5)
    return o


def platform(r):
    x, _, z = MID
    # A curb of worn blocks. Two are missing at the front, where the boss holds on.
    n = 44
    for i in range(n):
        a = tau*(i+.5)/n
        c = cos(a)
        if c > .93 and i % 3 == 0:
            continue
        high = .13*rng.uniform(.6, 1.25) if c < .84 else .05
        b = box('Stone', tau*R/n*.95, high+.30, .52, marble(), .025).move(0, high/2-.15, 0).turn(y=-a+rng.uniform(-.02, .02))
        r.put(b.move(*around(a, R-.02)))
    r.put(ring('Gilt', R-.33, .020, SILVER, 140, 6).move(x, .012, z)+ring('Gilt', R+.27, .045, STEEL, 140, 7).move(x, -.14, z))
    # The rock it stands on.
    def under(u, v):
        a = tau*u
        k = (1-v)**.62*(1+.10*sin(a*3+1.)+.07*sin(a*7+v*5)+.05*sin(a*13+v*17))
        y = -.18-7.6*v-.5*sin(a*5+v*9)*v
        return (x+(R+.20)*k*sin(a), y, z-(R+.20)*k*cos(a))
    r.put(grid('Stone', under, 96, 22, marble(DARK, '#30313e', .5), True).flip())
    for i in range(26):
        a, h = rng.uniform(0, tau), rng.uniform(.4, 4.6)
        k = (R+.15)*(1-h/7.8)**.62
        r.put(crystal('Stone', rng.uniform(.5, 1.6), rng.uniform(.12, .34), DARK, STONE, 5, i).turn(z=pi+rng.uniform(-.3, .3)).move(x+k*sin(a), -h, z-k*cos(a)))


def moon(r0, phase):
    """A silver ball with its dark side turned: 0 new, .5 full, 1 new again."""
    a = phase*tau
    toward = np.array([sin(a), 0, -cos(a)])
    def tone(v):
        d = v/np.linalg.norm(v, axis=1)[:, None]
        k = ease(-.06, .06, d@toward)
        spots = .5+.5*np.sin(d[:, 0]*7+np.sin(d[:, 1]*9)*1.3+d[:, 2]*5)
        return mix('#121219', '#dfe4f2', k)*(1-.22*spots*k)[:, None]
    return ball('Gloss', r0, r0, r0, tone, 30, 18)


def balustrade(r):
    """Fourteen short pillars carry the phases of the moon."""
    spots = [a*s for s in (1, -1) for a in (.72, 1.08, 1.44, 1.80, 2.16, 2.52, 2.80)]
    order = sorted(spots)
    for i, a in enumerate(order):
        at = around(a, R-.42)
        h = 1.05
        fallen = i in (4, 10)
        post = lathe('Stone', [(.24, 0), (.24, .10), (.17, .17), (.13, .30), (.115, .62), (.15, .82), (.20, .90), (.20, .98), (.10, h)], marble(STONE, '#5b5d70', 2.), 20, flutes=10, depth=.05, flute_range=(.28, .80))
        post += ring('Gilt', .175, .020, SILVER, 28, 6).move(y=.20)+ring('Gilt', .165, .018, SILVER, 28, 6).move(y=.86)
        if fallen:
            r.put(post.turn(z=1.32, y=a).move(at[0], .13, at[2]))
            r.put(moon(.21, i/13).move(at[0]-.55*sin(a), .20, at[2]+.65*cos(a)))
            continue
        cup = lathe('Gilt', [(.05, h-.02), (.13, h+.06), (.17, h+.15), (.155, h+.15)], SILVER, 24, cap=False)
        r.put((post+cup).move(*at)); r.put(moon(.215, i/13).turn(y=-a).move(at[0], h+.25, at[2]))
    # A rail between them, broken in three places.
    for i in range(len(order)-1):
        a, b = order[i], order[i+1]
        if b-a > .5 or i in (3, 4, 9, 10):
            continue
        path = [around(a+(b-a)*t, R-.42, .78-.05*sin(pi*t)) for t in np.linspace(.045, .955, 9)]
        r.put(tube('Gilt', path, .030, STEEL, 8)+tube('Gilt', [(p[0], p[1]-.30, p[2]) for p in path], .020, STEEL, 7))
        for t in (.27, .5, .73):
            p = around(a+(b-a)*t, R-.42)
            r.put(tube('Gilt', [(p[0], .46, p[2]), (p[0], .75, p[2])], .014, STEEL, 6)+ball('Gilt', .038, .038, .038, SILVER, 10, 6).move(p[0], .60, p[2]))


def orrery(r):
    """Two great rings turn behind the boss, with the scale of a star clock."""
    r.node('RingA', (0, 2.46, -4.6))
    A = 5.0
    o = ring('Gilt', A, .115, STEEL, 180, 8, .8).turn(x=pi/2)+ring('Gilt', A-.34, .050, SILVER, 180, 7).turn(x=pi/2)+ring('Gilt', A+.17, .030, GOLD, 180, 6).turn(x=pi/2)
    for i in range(120):
        w = tau*i/120
        big = i % 10 == 0
        o += box('Gilt', .045 if big else .020, .30 if big else .17, .05, GOLD if big else SILVER, .006).move(0, A-.18, 0).turn(z=w)
    for i in range(12):
        w = tau*(i+.5)/12
        dial = lathe('Gilt', [(.40, -.06), (.43, 0), (.40, .08), (.34, .06)], SILVER, 36, cap=False).turn(x=pi/2)
        k = abs(i-6)/6
        dial += lathe('Gloss', [(.35, .05), (0, .055)], '#0c0c14', 32).turn(x=pi/2)
        # From a whole sun to a covered one and back.
        dial += lathe('Glow', [(.25, .062), (0, .064)], '#ffcf7a', 32).turn(x=pi/2)+lathe('Gloss', [(.262, .075), (0, .078)], '#09090f', 32).turn(x=pi/2).move(k*.52, 0, 0)
        o += dial.move(A*cos(w), A*sin(w), .04)
    r.put(o, 'RingA')
    r.node('RingB', (0, 2.46, -5.4))
    B = 6.7
    o = ring('Gilt', B, .080, STEEL, 180, 8).turn(x=pi/2)+ring('Gilt', B-.20, .030, SILVER, 180, 6).turn(x=pi/2)
    for i in range(24):
        w = tau*i/24
        o += spike('Gilt', .62 if i % 2 == 0 else .34, .10, .07, STEEL if i % 2 else SILVER, 0., 6, 1.).turn(z=w-pi/2).move((B+.05)*cos(w), (B+.05)*sin(w), 0)
    for w, k in ((.6, .42), (2.5, .30), (4.4, .52)):
        o += moon(k, .32).move(B*cos(w), B*sin(w), .05)+ring('Gilt', k*1.45, .028, GOLD, 48, 6).turn(x=pi/2+.42).move(B*cos(w), B*sin(w), .05)
    r.put(o, 'RingB')


def column(h, seed, broken=True):
    q = random.Random(seed)
    o = box('Stone', 1.35, .26, 1.35, marble(), .04).move(0, .13, 0)
    o += lathe('Stone', [(.60, .26), (.62, .36), (.50, .46), (.46, .58), (.42, h*.5), (.38, h)], marble(STONE, '#5b5d70'), 28, flutes=14, depth=.07, flute_range=(.6, h-.05))
    o += ring('Gilt', .47, .035, SILVER, 36, 6).move(y=.62)+ring('Gilt', .42, .030, SILVER, 36, 6).move(y=h*.62)
    if broken:
        tilt = q.uniform(.15, .4)
        o = o.bend(lambda v: np.c_[v[:, 0], np.minimum(v[:, 1], h-.35+tilt*v[:, 0]+.16*np.sin(v[:, 0]*9+v[:, 2]*13)), v[:, 2]])
    else:
        o += lathe('Stone', [(.40, h-.02), (.44, h+.10), (.60, h+.26), (.66, h+.32)], marble(STONE, '#5b5d70'), 28)+box('Stone', 1.45, .24, 1.45, marble(), .04).move(0, h+.44, 0)
    return o


def ruins(r):
    """Pieces of the hall that have come loose and hang in the air."""
    for name, items in (('DriftA', ((-7.6, -.9, -2.4, 1.55, 4.4, 1, 1), (8.2, -1.3, .6, 1.70, 5.2, 2, 0), (-8.8, -1.1, 6.4, 1.6, 3.4, 3, 1), (6.4, -.4, -7.4, 1.35, 5.6, 7, 0))),
                        ('DriftB', ((7.0, -.7, -3.6, 1.35, 3.0, 4, 1), (-6.4, .1, -6.4, 1.25, 5.8, 5, 0), (9.2, -1.2, 7.2, 1.5, 4.0, 6, 1), (-10.8, -1.6, 1.6, 1.9, 6.6, 8, 0)))):
        r.node(name, (0, 0, 0))
        for x, y, z, k, h, seed, broken in items:
            r.put(rock(k, seed, .85).bend(lambda v, k=k: np.c_[v[:, 0], np.minimum(v[:, 1], .12*k), v[:, 2]]).move(x, y-.10*k, z), name)
            r.put(column(h, seed, broken).turn(y=seed*.7).move(x, y, z), name)
            for i in range(3):
                q = random.Random(seed*10+i)
                r.put(rock(q.uniform(.12, .34), seed*10+i).move(x+q.uniform(-1.9, 1.9), y-q.uniform(.9, 2.4), z+q.uniform(-1.5, 1.5)), name)
    for i in range(18):
        a = rng.choice((-1, 1))*rng.uniform(.62, 2.35)
        d = rng.uniform(8., 15.)
        r.put(rock(rng.uniform(.18, .75), 200+i, rng.uniform(.7, 1.2)).move(MID[0]+d*sin(a), rng.uniform(-2.5, 5.8), MID[2]-d*cos(a)), 'DriftA' if i % 2 else 'DriftB')


def gate(r):
    """The way in, behind you: two horns of a moon that have closed."""
    z = MID[2]+R+1.9
    r.put(rock(2.7, 77, .55).bend(lambda v: np.c_[v[:, 0]*1.3, np.minimum(v[:, 1], .0), v[:, 2]]).move(0, .0, z+.3))
    r.put(box('Stone', 2.6, .30, 2.5, marble(), .05).move(0, -.13, z-1.3))
    for s in (-1, 1):
        n = 40
        outer = [(s*2.45*sin(t), 2.55-2.75*cos(t)) for t in np.linspace(.12, pi-.02, n)]
        inner = [(s*(2.45*sin(t)-.95*sin(t)**1.1), 2.55-2.75*cos(t)+.16) for t in np.linspace(pi-.02, .12, n)]
        horn = plate('Stone', outer+inner, .55, marble(STONE, '#64677c', 1.4), .05, .06)
        r.put(horn.turn(y=pi).move(0, 0, z+.30))
        rim = [(-x*1.0, y, z-.28) for x, y in outer]
        r.put(tube('Gilt', rim, np.linspace(.055, .030, n), SILVER, 8))
        for i in range(7):
            t = .45+.36*i
            r.put(moon(.13, i/6).move(-s*1.98*sin(t), 2.55-2.72*cos(t)+.05, z-.30))
    door = lathe('Stone', [(1.72, 0), (1.72, .14), (1.55, .20), (1.50, .12), (0, .12)], marble(DARK, '#3c3d4c', 2.), 56).turn(x=-pi/2).size(1, 1.32, 1).move(0, 2.45, z+.25)
    door += ring('Gilt', 1.50, .035, SILVER, 64, 6).turn(x=pi/2).size(1, 1.32, 1).move(0, 2.45, z+.10)
    for i in range(24):
        a = tau*i/24
        door += spike('Gilt', .62 if i % 2 == 0 else .40, .13, .07, SILVER if i % 2 == 0 else STEEL, 0. if i % 2 == 0 else .05, 8, 1.).turn(x=0).move(0, .60, 0).turn(z=a).turn(y=pi).move(0, 2.55, z+.10)
    door += lathe('Gloss', [(.58, .0), (.55, .08), (.0, .16)], '#09090f', 40).turn(x=-pi/2).move(0, 2.55, z+.12)+ring('Glow', .60, .026, '#ff3a30', 48, 6).turn(x=pi/2).move(0, 2.55, z+.08)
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
    platform(r); balustrade(r); orrery(r); ruins(r); gate(r); feast(r)
    r.write('eclipse_hall.glb', reach=1.1)
