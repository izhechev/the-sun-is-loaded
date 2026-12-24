# The Sunken Temple: a drowned sanctuary of the sun, overgrown with coral.
from kit import *
from court import rock

MARBLE, SHADE, GOLD, JADE, PEARL = '#cfdcd6', '#7fa3a8', '#d9a03c', '#1f7a72', '#fff3dc'
CORALS = ['#ff5a4e', '#ff8a3c', '#ff6fae', '#b45cff', '#ffc23c', '#ff4f7f']
rng = random.Random(53)


def aged(v):
    """Marble gone green low down and pale on top."""
    t = .5+.5*np.sin(v[:, 0]*4.1+np.sin(v[:, 1]*5.3)*1.2+v[:, 2]*3.7)
    c = mix('#7fb0a6', MARBLE, ease(-.2, 2.6, v[:, 1]))
    return c*(.80+.24*t)[:, None]


def column(h, broken=False, seed=0):
    q = random.Random(seed)
    o = box('Stone', 1.50, .26, 1.50, aged, .05).move(0, .10, 0)
    o += lathe('Stone', [(.70, .22), (.74, .30), (.70, .38), (.60, .42), (.63, .48), (.58, .54), (.52, .60)], aged, 36)+ring('Gilt', .615, .026, GOLD, 40, 6).move(y=.44)
    top = h if broken else h-.75
    n, rows = 40, 7
    def shaft(u, v):
        a = tau*u
        flute = .040*abs(sin(a*10))
        r = (.50-.085*v+.020*sin(pi*v))-flute*min(1, v*14, 1 if broken else (1-v)*14)
        y = .60+(top-.60)*v
        if broken and v >= 1:
            y += .30*sin(a+q.random()*.01+seed)+.12*sin(a*3+seed*2)
        return (r*cos(a), y, -r*sin(a))
    o += grid('Stone', shaft, n, rows, aged, True)
    if broken:
        o += grid('Stone', lambda u, v: ((.42-.40*v)*cos(tau*u), top+.30*sin(tau*u+seed)*(1-v)+.12*sin(tau*u*3+seed*2)*(1-v)-.10*v, -(.42-.40*v)*sin(tau*u)), 24, 3, '#a9bdb8', True)
    else:
        o += ring('Gilt', .435, .030, GOLD, 40, 6).move(y=top+.02)
        o += lathe('Stone', [(.42, top), (.40, top+.10), (.46, top+.34), (.62, top+.52), (.66, top+.56)], '#dfe8e0', 28)
        for ring_i, (m, y, s) in enumerate(((8, top+.10, .34), (8, top+.28, .32))):
            for i in range(m):
                a = tau*(i+.5*ring_i)/m
                o += leaf('Stone', s, s*.30, '#eef3ea', -1.5, .25, 3, 1.6).turn(x=-pi/2+.18).turn(y=a).move(.41*sin(a), y, .41*cos(a))
        o += box('Stone', 1.36, .17, 1.36, '#d5e0da', .04).move(0, top+.64, 0)
    return o


def branch(h, tone, seed, spread=.75, depth=4):
    """Staghorn coral."""
    q = random.Random(seed)
    o = Shape()
    tip = mix(tone, '#fff0dc', .62)
    def grow(at, d, length, r, k):
        nonlocal o
        d = np.array(d, float); d /= np.linalg.norm(d)
        end = at+d*length
        mid = (at+end)/2+np.array([q.uniform(-1, 1), q.uniform(-.3, .3), q.uniform(-1, 1)])*length*.10
        last = k == 0
        o += tube('Skin', [at, mid, end], [r, r*.88, r*(.55 if last else .78)], (lambda v, a=at, l=length: mix(tone, tip, ease(l*.35, l, np.linalg.norm(v-a, axis=1)))) if last else tone, 5)
        if last:
            o += ball('Skin', r*.60, r*.60, r*.60, tip, 5, 3).move(*end)
            return
        for i in range(2 if q.random() < .55 else 3):
            a = q.uniform(0, tau)
            grow(end, d*.9+np.array([cos(a)*spread, .30, sin(a)*spread]), length*q.uniform(.62, .86), r*.76, k-1)
    for i in range(3):
        a = tau*i/3+q.uniform(-.4, .4)
        grow(np.array([0., -.05, 0.]), (cos(a)*.45, 1, sin(a)*.45), h*.34, h*.062, depth-1)
    return o


def fan(h, tone, seed):
    """A sea fan: one flat lace of branches."""
    q = random.Random(seed)
    o = Shape()
    def grow(x, y, a, length, r, k):
        nonlocal o
        X, Y = x+length*sin(a), y+length*cos(a)
        o += tube('Skin', [(x, y, .02*sin(y*9)), ((x+X)/2, (y+Y)/2, .02*sin(y*9+1)), (X, Y, .02*sin(Y*9))], [r, r*.85, r*.7], mix(tone, '#ffe2c8', .10*(5-k)), 4)
        if k:
            for s in (-1, 0, 1) if k > 2 else (-1, 1):
                grow(X, Y, a+s*q.uniform(.28, .50), length*q.uniform(.72, .90), r*.72, k-1)
    grow(0, -.04, 0, h*.26, h*.030, 4)
    return o


def tubes(h, tone, seed):
    """Tube sponges."""
    q = random.Random(seed)
    o = Shape()
    for i in range(6):
        a, d = i*2.4, h*.20*sqrt(i/6)
        k = h*q.uniform(.55, 1.)
        r = h*q.uniform(.07, .10)
        o += lathe('Skin', [(r*.8, -.05), (r*1.05, k*.5), (r*1.12, k*.92), (r*1.0, k), (r*.70, k*.97), (r*.62, k*.70)], lambda v, k=k: mix(tone, '#ffe9d2', ease(k*.4, k*1.05, v[:, 1])*.6), 12, cap=False).turn(x=q.uniform(-.2, .2), z=q.uniform(-.2, .2)).move(d*cos(a), 0, d*sin(a))
    return o


def brain(r, tone):
    s = ball('Skin', 1, .74, 1, tone, 30, 16, -.25, 1.)
    def wrinkle(v):
        k = np.sin(v[:, 0]*13+3*np.sin(v[:, 2]*7))*np.sin(v[:, 2]*12+3*np.sin(v[:, 1]*9))
        return v*(1+.055*k)[:, None]*r
    return s.bend(wrinkle).tint(lambda v, c: c*(.62+.55*np.clip((np.linalg.norm(v*np.array([1, 1/.74, 1]), axis=1)/r-.95)/.11, 0, 1))[:, None])


def anemone(r, tone):
    o = lathe('Skin', [(r*.55, -.05), (r*.50, r*.5), (r*.62, r*.62), (0, r*.60)], mix(tone, '#3a1030', .45), 16)
    for i in range(34):
        a, d = i*2.399963, r*.60*sqrt((i+.5)/34)
        out = .25+d/r*1.25
        p = [(d*cos(a), r*.58, d*sin(a)), ((d+.30*r*out)*cos(a), r*(1.0-.05*out), (d+.30*r*out)*sin(a)), ((d+.62*r*out)*cos(a), r*(1.18-.22*out), (d+.62*r*out)*sin(a))]
        o += tube('Leaf', smooth_path(p, 4), [r*.055, r*.052, r*.048, r*.043, r*.050], lambda v, r=r: mix(tone, '#fff2d8', ease(r*.7, r*1.25, v[:, 1])), 4)
    return o


def kelp(h, seed, tone='#3f9a4c'):
    q = random.Random(seed)
    lean = q.uniform(-.4, .4)
    p = smooth_path([(0, 0, 0), (lean*.3, h*.35, .12*sin(seed)), (-lean*.2, h*.7, -.10*sin(seed)), (lean*.5, h, .1)], 18)
    o = tube('Leaf', p[::2], np.linspace(.024, .008, 10), '#5a7a34', 3)
    for i in range(1, 19):
        s = -1 if i % 2 else 1
        d = np.array([s*cos(i*.5), q.uniform(.15, .75), s*sin(i*.5)])
        o += leaf('Leaf', h*.17*(1.15-.5*i/19), .105, mix(tone, '#a8c84a', q.uniform(0, .6)), .7, .1, 3).aim(p[i], d, (0, 1, .3))
        if i % 3 == 0:
            o += ball('Leaf', .026, .034, .026, '#b8b04a', 5, 3).move(*p[i])
    return o


def grass(n, h, seed, tone='#2f9a78'):
    q = random.Random(seed)
    o = Shape()
    for i in range(n):
        a, d = i*2.4, .05*sqrt(i)
        o += leaf('Leaf', h*q.uniform(.6, 1.1), h*.055, mix(tone, '#8fd06a', q.uniform(0, .6)), .7, .25, 6).turn(x=-q.uniform(1.05, 1.5), y=q.uniform(0, tau)).move(d*cos(a), 0, d*sin(a))
    return o


def clam(r):
    o = Shape()
    for s, tilt in ((1, .0), (-1, .95)):
        def shell(u, v, s=s):
            a = pi*(u-.5)*1.12
            k = r*v*(1+.10*cos(a*9))*(1-.10*abs(sin(a))**3)
            return (k*sin(a)*1.05, s*(-.30*r*sin(pi*min(1, v*.92))-.02*cos(a*9)*v*r), k*cos(a))
        half = grid('Skin', shell, 40, 8, lambda v, r=r: mix('#f6e2c4', '#d98ab0', ease(r*.3, r*1.1, np.linalg.norm(v, axis=1))))
        o += half.turn(x=-tilt) if s < 0 else half
    o += grid('Skin', lambda u, v: ((.92*r*v*(1+.07*cos(u*tau*4.5)))*sin(pi*(u-.5)*1.05), .02*r+.05*r*sin(u*50)*v, .90*r*v*cos(pi*(u-.5)*1.05)), 40, 5, '#7a3fb0')
    return o+ball('Glow', r*.19, r*.19, r*.19, '#ffeccc', 20, 14).move(0, r*.20, r*.42)


def amphora(h, tone='#b8643a'):
    r = h*.26
    o = lathe('Stone', [(r*.30, 0), (r*.34, h*.03), (r*.62, h*.20), (r, h*.50), (r*.92, h*.68), (r*.42, h*.80), (r*.36, h*.94), (r*.52, h*.98), (r*.50, h), (r*.34, h*.97)], tone, 22)
    o += ring('Gilt', r*.98, .010, GOLD, 24, 5).move(y=h*.55)
    for s in (-1, 1):
        o += tube('Stone', smooth_path([(s*r*.40, h*.92, 0), (s*r*.92, h*.88, 0), (s*r*.88, h*.70, 0)], 8), h*.024, tone, 6)
    return o


def head(s):
    """A colossal statue's face, sunk to the cheek in sand."""
    o = ball('Stone', .80, 1.02, .82, aged, 36, 24)
    o += ball('Stone', .56, .46, .50, aged, 26, 14).move(0, -.62, .22)
    for k in (-1, 1):
        o += ball('Stone', .22, .20, .16, '#c4d4cc', 16, 10).move(k*.36, -.22, .62)
        o += tube('Stone', smooth_path([(k*.10, .26, .80), (k*.32, .33, .76), (k*.56, .22, .58)], 9), [.050, .075, .085, .085, .080, .070, .058, .044, .030, .020], '#cbd9d2', 8)
        # Blank eyes under heavy lids.
        o += ball('Stone', .165, .115, .10, '#e6efe8', 18, 10).move(k*.33, .10, .70)+tube('Stone', smooth_path([(k*.15, .10, .80), (k*.33, .21, .82), (k*.51, .09, .70)], 9), .030, '#b7c9c1', 7)+tube('Stone', smooth_path([(k*.17, .06, .79), (k*.33, .0, .79), (k*.49, .06, .69)], 9), .022, '#b7c9c1', 7)
        o += ball('Stone', .09, .17, .12, '#b7c9c1', 12, 8).move(k*.80, .02, .06)
    o += tube('Stone', smooth_path([(0, .26, .80), (0, .06, .92), (0, -.12, 1.03), (0, -.19, .98)], 9), [.085, .085, .080, .080, .085, .095, .105, .115, .110, .08], '#cbd9d2', 10)
    for k in (-1, 1):
        o += ball('Stone', .065, .055, .07, '#c0d0c8', 10, 7).move(k*.10, -.17, .90)
    o += tube('Stone', smooth_path([(-.25, -.42, .72), (-.09, -.385, .84), (0, -.405, .86), (.09, -.385, .84), (.25, -.42, .72)], 14), .046, '#cbd9d2', 8)+tube('Stone', smooth_path([(-.21, -.47, .72), (0, -.525, .84), (.21, -.47, .72)], 12), .056, '#cbd9d2', 8)
    # Curls and a sun crown.
    for i in range(46):
        a = pi*(i % 23)/22
        k = i//23
        o += ball('Stone', .13, .12, .13, '#b3c6bf', 9, 6).move((.80+.06*k)*cos(a), .42+.66*sin(a)*(1-.12*k)+.02*(i % 2), .34-.42*k)
    for i in range(11):
        a = pi*(i+.0)/10
        o += spike('Gilt', .62 if i % 2 == 0 else .42, .11, .07, GOLD, 0., 7, 1.).turn(z=a-pi/2).move(.86*cos(a), .46+.72*sin(a), .16)
    return o.size(s)


def wreck():
    """The ribs of a ship, with its cargo spilled out."""
    o = tube('Wood', smooth_path([(-3.4, 1.7, 0), (-2.7, .35, 0), (-.8, -.05, 0), (1.6, .0, 0), (3.0, .55, 0)], 24), .15, '#4a3226', 8)
    for i in range(11):
        x = -2.6+.52*i
        w = 1.25*sqrt(max(.05, 1-((x-.1)/3.4)**2)); h = 2.1-.13*(i % 3)*(1 if i > 5 else .4)
        for s in (-1, 1):
            if (i, s) in ((3, 1), (7, 1), (8, 1), (5, -1)):
                h2 = h*.42
            else:
                h2 = h
            pts = [(x, .02, 0), (x, .18, s*w*.62), (x, h2*.55, s*w*1.0), (x-.06, h2, s*w*1.04)]
            o += tube('Wood', smooth_path(pts, 10), np.linspace(.105, .060, 11), mix('#3a281f', '#6a4a38', (i % 4)/4), 7)
        if i < 10:
            for k, y in ((-1, .38), (-1, .72), (-1, 1.02), (1, .38)):
                if (i+int(y*10)) % 5 != 0:
                    w2 = w*(.80 if y < .5 else .97)
                    o += box('Wood', .60, .24, .05, mix('#3a281f', '#7a5a44', ((i*3+int(y*7)) % 5)/5), .012).move(x+.26, y+.05, k*(w2+.06))
    o += tube('Wood', [(-.4, .2, .1), (-.9, 3.3, .25)], [.13, .09], '#5a4030', 9)+tube('Wood', [(-1.9, 2.5, .5), (.3, 2.9, -.1)], .055, '#5a4030', 7)
    return o


def gateway(r):
    z, R = -6.4, 3.05
    o = Shape()
    for s in (-1, 1):
        o += box('Stone', 1.35, 4.0, 1.3, aged, .06).move(s*(R+.70), 1.8, 0)+box('Stone', 1.65, .36, 1.6, aged, .05).move(s*(R+.70), .12, 0)+box('Stone', 1.62, .26, 1.56, '#dfe8e0', .05).move(s*(R+.70), 3.86, 0)
        o += box('Gilt', 1.40, .08, 1.35, GOLD, .015).move(s*(R+.70), 3.66, 0)
        # A carved trident on each pier.
        for dx, h in ((-.26, .55), (0, .80), (.26, .55)):
            o += tube('Gilt', [(s*(R+.70)+dx, 1.75, .67), (s*(R+.70)+dx, 1.75+h, .67)], .034, GOLD, 7)+spike('Gilt', .22, .085, .05, GOLD, 0., 5).move(s*(R+.70)+dx, 1.75+h-.02, .66)
        o += tube('Gilt', smooth_path([(s*(R+.70)-.26, 1.78, .67), (s*(R+.70), 1.62, .67), (s*(R+.70)+.26, 1.78, .67)], 10), .034, GOLD, 7)+tube('Gilt', [(s*(R+.70), .75, .67), (s*(R+.70), 1.8, .67)], .034, GOLD, 7)
    # Wedge stones of the arch, one of them slipped.
    n = 15
    for i in range(n):
        a0, a1 = pi*i/n+.012, pi*(i+1)/n-.012
        k = 1.0 if i != 10 else .93
        pts = [(cos(a)*q*k, sin(a)*q*k) for a, q in ((a0, R), (a0, R+1.05), ((a0+a1)/2, R+1.09), (a1, R+1.05), (a1, R))]
        o += plate('Stone', pts, 1.05, aged, .05, .05).move(0, 4.0, -.55)
    o += tube('Gilt', [((R+.09)*cos(pi*i/40), 4.0+(R+.09)*sin(pi*i/40), .56) for i in range(41)], .05, GOLD, 8)+tube('Gilt', [((R+.96)*cos(pi*i/40), 4.0+(R+.96)*sin(pi*i/40), .54) for i in range(41)], .04, GOLD, 8)
    # The scallop on the keystone.
    o += grid('Stone', lambda u, v: (.78*v*sin(pi*(u-.5)*1.25)*(1+.05*cos(u*pi*13)), .78*v*cos(pi*(u-.5)*1.25), .18*sin(pi*v*.8)+.045*cos(u*pi*13)*v), 52, 6, '#e8efe6').move(0, 7.35, .58)+ball('Glow', .14, .14, .14, '#ffeccc', 16, 10).move(0, 7.42, .80)
    # The sun of pearl.
    sun = ring('Stone', 1.50, .20, aged, 56, 10).turn(x=pi/2)+ring('Gilt', 1.74, .055, GOLD, 64, 7).turn(x=pi/2)+ring('Gilt', 1.27, .045, GOLD, 56, 7).turn(x=pi/2).move(0, 0, .10)
    for i in range(16):
        sun += spike('Gilt', .52 if i % 2 == 0 else .36, .13, .08, GOLD, 0. if i % 2 == 0 else .055, 8, 1.).move(0, .68, .06).turn(z=tau*i/16)
        sun += spike('Gilt', .62 if i % 2 == 0 else .42, .15, .08, GOLD, 0. if i % 2 == 0 else .06, 8, 1.).move(0, 1.80, .0).turn(z=tau*i/16)
    sun += ball('Glow', .58, .58, .34, lambda v: mix('#ffd9a0', '#fff6e6', ease(-.4, .5, v[:, 1])), 36, 18)+lathe('Gilt', [(.66, .0), (.68, .08), (.60, .12)], GOLD, 40, cap=False).turn(x=pi/2)
    for s in (-1, 1):
        sun += box('Gilt', 1.5, .12, .12, GOLD, .02).move(s*2.45, 0, 0)
    o += sun.move(0, 2.75, .10)+tube('Gilt', [(0, 4.55, .1), (0, 7.0, .1)], .05, GOLD, 8)
    for i in range(4):
        o += box('Stone', 7.4-.55*i, .20, .62, aged, .035).move(0, .02+.17*i, 2.0-.52*i)
    r.put(o.move(0, 0, z))
    for i, (x, y, dz) in enumerate(((-3.2, 4.3, .5), (3.0, 5.2, .55), (-1.7, 6.9, .4), (3.9, 4.1, .6))):
        for k in range(3):
            r.put(kelp(1.2+.4*k, i*5+k).turn(z=pi+.2*sin(i+k)).move(x+.14*k, y, z+dz+.05*k))


def garden(r, x, z, seed, s=1.):
    """A clump of reef."""
    q = random.Random(seed)
    r.put(rock(.62*s, .40*s, .54*s, seed, '#4d7f86').move(x, .02, z))
    kinds = [lambda t, k: branch(.95*s, t, k), lambda t, k: fan(1.15*s, t, k).turn(y=q.uniform(-.6, .6)), lambda t, k: tubes(.72*s, t, k), lambda t, k: brain(.34*s, t), lambda t, k: anemone(.24*s, t)]
    for i in range(4):
        a = tau*i/4+q.uniform(-.4, .4)
        d = .42*s*q.uniform(.6, 1.2)
        kind = (seed+i*2) % 5
        r.put(kinds[kind](CORALS[(seed*3+i) % 6], seed*7+i).turn(y=q.uniform(0, tau) if kind != 1 else 0).move(x+d*cos(a), .16*s if kind in (0, 1, 2) else .24*s, z+d*sin(a)))
    r.put(grass(11, .62*s, seed).move(x+.62*s, -.02, z+.3*s))


def temple():
    r = Room('SunkenTemple')
    gateway(r)
    for sx in (-1, 1):
        for i, (x, z, h, broken) in enumerate(((4.55, 2.2, 5.6, False), (4.35, -1.4, 5.6, False), (4.75, -5.0, 2.6, True), (6.9, -8.6, 5.6, False), (7.2, -12.6, 3.4, True), (4.85, 7.4, 5.6, False), (4.85, 11.4, 5.6 if sx < 0 else 2.2, sx > 0))):
            r.put(column(h, broken, i+(3 if sx > 0 else 0)).turn(y=.3*i).move(sx*x, -.03, z))
        # The beam the columns once carried.
        beam = box('Stone', 1.05, .46, 4.9, aged, .05).move(0, .23, 0)+box('Stone', 1.22, .16, 5.0, '#dfe8e0', .04).move(0, .54, 0)+box('Gilt', 1.09, .06, 4.95, GOLD, .012).move(0, .43, 0)
        r.put(beam.turn(x=.0).move(sx*4.45, 5.56, .4))
        if sx < 0:
            r.put(beam.move(sx*4.85, 5.56, 9.4))
        else:
            r.put(beam.size(1, 1, .62).turn(x=.28, y=.5, z=.35).move(6.6, .25, 9.6))
        # Lamp bowls between the columns.
        for z in (.4, 9.3):
            r.put((lathe('Stone', [(.30, 0), (.30, .08), (.12, .16), (.10, .62), (.18, .70), (.40, .84), (.44, .94), (.38, .92), (.14, .80)], aged, 24, flutes=8, depth=.05)+ring('Gilt', .43, .024, GOLD, 32, 6).move(y=.92)+ball('Glow', .20, .20, .20, '#8affd8', 18, 12).move(0, 1.02, 0)).move(sx*(4.5 if z < 1 else 4.8), 0, z))
    # Coral, everywhere the player is not.
    spots = [(-3.7, -2.9), (3.6, -3.2), (-5.9, .2), (5.9, .5), (-5.7, 4.4), (5.6, 4.6), (-6.1, 8.9), (3.9, -5.9), (-4.2, -6.6), (-7.4, 2.6), (7.6, 2.9), (-3.9, 9.6), (4.0, 9.9), (-7.9, 6.4), (8.4, 6.2), (-6.4, -3.8), (6.3, -4.4)]
    for i, (x, z) in enumerate(spots):
        garden(r, x, z, i+1, 1.0+.32*sin(i*2.1))
    q = random.Random(31)
    for i in range(34):
        a = q.uniform(0, tau); d = q.uniform(7.0, 15)
        x, z = d*cos(a), 3.8+d*sin(a)
        if abs(x) < 4.2 and z < 0:
            continue
        r.put(kelp(q.uniform(2.6, 5.6), i).turn(y=q.uniform(0, tau)).move(x, -.05, z))
    # Cliffs of the drop-off.
    for i in range(26):
        a = tau*i/26
        d = 15.5+2.5*sin(i*2.7)
        s = 2.4+1.4*abs(sin(i*1.9))
        r.put(rock(s, s*(1.1+.9*abs(sin(i*3.1))), s*.9, 60+i, '#2f5f7a').move(d*cos(a), -.4, 3.8+d*sin(a)))
    # Left: the god who used to live here. Right: someone who came looking for him.
    r.put(head(1.75).turn(x=-.30, z=.26).turn(y=1.18).move(-8.7, .62, 4.4))
    r.put(wreck().turn(z=.10).turn(y=1.20).move(9.4, -.10, 5.4))
    for x, z, h, t in ((6.9, 6.9, .85, 1.35), (7.4, 6.4, .7, .0), (6.7, 7.5, .6, 1.5), (7.9, 7.1, .9, .15), (7.2, 5.6, .55, 1.4)):
        r.put(amphora(h).turn(z=t, y=x*3).move(x, .10 if t > 1 else -.05, z))
    for i in range(46):
        a, d = i*2.4, .46*sqrt(i/46)
        r.put(lathe('Gilt', [(.055, 0), (.055, .012), (0, .013)], GOLD, 10).turn(x=q.uniform(-.5, .5), z=q.uniform(-.5, .5)).move(7.1+d*cos(a), .03+.05*(1-d*2), 6.2+d*sin(a)))
    r.put(clam(.62).turn(y=.7).move(-3.75, .10, 7.4)); r.put(clam(.44).turn(y=-.5).move(3.75, .08, 7.7)); r.put(clam(.50).turn(y=.2).move(-5.0, .10, -3.0))
    # Behind the player: the way down, and a bronze door with waves on it.
    z = 14.
    o = box('Stone', 7.2, .8, 1.4, aged, .06).move(0, 6.1, 0)+box('Stone', 7.8, .30, 1.7, '#dfe8e0', .05).move(0, 6.65, 0)+box('Gilt', 7.3, .08, 1.45, GOLD, .015).move(0, 5.72, 0)
    o += plate('Stone', [(-3.9, 0), (3.9, 0), (0, 1.9)], 1.3, aged, .06, .12).move(0, 6.8, -.65)+ball('Glow', .34, .34, .18, '#ffeccc', 24, 14).move(0, 7.45, .72)
    for i in range(12):
        o += spike('Gilt', .34 if i % 2 == 0 else .22, .09, .05, GOLD, 0., 6, 1.).move(0, .40, .0).turn(z=tau*i/12).move(0, 7.45, .74)
    for s in (-1, 1):
        o += box('Stone', 1.2, 5.9, 1.3, aged, .06).move(s*3.0, 2.8, 0)
        door = box('Gilt', 2.34, 5.3, .18, '#2f8a7c', .03).move(s*1.19, 2.95, .1)
        for k in range(3):
            y = 1.25+1.62*k
            door += box('Gilt', 1.9, 1.36, .06, '#1f6a62', .02).move(s*1.19, y, .20)
            for w in range(3):
                pts = [(s*1.19-.80+1.6*t, y-.38+.36*w+.11*sin(t*tau*2+w), .245) for t in np.linspace(0, 1, 26)]
                door += tube('Gilt', pts, .026, GOLD, 6)
        door += ring('Gilt', .22, .035, GOLD, 28, 7).turn(x=pi/2).move(s*.36, 2.85, .26)+ball('Gilt', .07, .07, .06, GOLD, 12, 8).move(s*.36, 3.08, .25)
        o += door
    o += grid('Glow', lambda u, v: ((u-.5)*.07, .3+5.2*v, .13), 1, 4, '#7affdf')
    for i in range(3):
        o += box('Stone', 7.6-.5*i, .20, .60, aged, .03).move(0, .02+.17*i, 1.7-.5*i)
    r.put(o.turn(y=pi).move(0, 0, z))
    r.write('sunken_temple.glb', reach=.9)


def fish():
    r = Room('Fish')
    s = lathe('Skin', [(0, -.10), (.018, -.085), (.036, -.04), (.040, .0), (.030, .05), (.012, .085), (.006, .095)], ['#ffb03c', '#ffb03c', '#ffd25a', '#ffe9a0', '#ff9a3c', '#ff7a2c', '#ff6a24'], 9).turn(x=-pi/2).size(.52, 1.15, 1)
    s += grid('Skin', lambda u, v: (0, (u-.5)*(.03+.09*v), .09+.055*v+.018*abs(u-.5)*2*v), 4, 2, '#ff6a24')+grid('Skin', lambda u, v: (0, .036+.030*sin(pi*u)*v, -.045+.085*u), 5, 1, '#ff8a2c')
    r.put(s); r.write('fish.glb', bake=False)


def manta():
    """A ray that circles high above the temple."""
    r = Room('Manta')
    def wing(u, v, top=True):
        x = u*2-1
        a = abs(x)
        front = .62*(1-a**1.5)-.10*a
        back = -.42*(1-a**.85)-.16*a
        z = front+(back-front)*v
        thick = .12*(1-a)**1.4*sin(pi*min(1, v*.94+.03))
        return (x*1.55, (thick if top else -thick*.6), z)
    s = grid('Skin', wing, 26, 9, lambda v: mix('#1d3a5e', '#4d7ea8', ease(0, 1.4, np.abs(v[:, 0]))))+grid('Skin', lambda u, v: wing(u, v, False), 26, 9, '#cfe6ea').flip()
    s += tube('Skin', smooth_path([(0, 0, -.38), (0, .02, -1.1), (0, .0, -1.9)], 10), np.linspace(.035, .004, 11), '#1d3a5e', 5)
    for k in (-1, 1):
        s += tube('Skin', smooth_path([(k*.16, 0, .52), (k*.20, -.03, .72), (k*.13, -.07, .84)], 6), [.05, .045, .04, .035, .03, .02, .008], '#2a4f78', 6)
    r.put(s); r.write('manta.glb', bake=False)


if __name__ == '__main__':
    temple(); fish(); manta()
