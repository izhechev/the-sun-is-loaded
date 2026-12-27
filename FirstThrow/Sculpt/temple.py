# The Sunken Temple: columns like candles, corals like balloons, a pearl hung in a round gate, a toy ship that sank,
# and the head of whoever used to live here. temple_looks.py adds what its other looks need.
from toy import *

CREAM, SAND, PEACH, AQUA, TEAL, DEEP = '#fff0dc', '#ffdf9c', '#ffc49a', '#4adccc', '#1a9cae', '#2468c0'
CORAL, ORANGE, YELLOW, PINK, VIOLET, GOLD = '#ff5f6a', '#ff9440', '#ffd23f', '#ff86c0', '#a878f4', '#ffc23c'
CORALS = ((CORAL, '#ffb0a0'), (PINK, '#ffd6ea'), (ORANGE, '#ffd58a'), (VIOLET, '#dcc4ff'), (YELLOW, '#fff0a8'), ('#ff6ab0', '#ffc0dc'))


def star(r, tone, dots='#fff0dc'):
    """A starfish, lying flat."""
    c = Clay((-1.25, -.3, -1.25), (1.25, .5, 1.25), .06)
    c.egg((0, .06, 0), (.42, .24, .42))
    for i in range(5):
        a = tau*i/5+pi/2
        c.rope([(0, .08, 0), (.55*cos(a), .06, .55*sin(a)), (1.0*cos(a), .02, 1.0*sin(a))], [.30, .22, .13], k=.12, n=8)
    h = lighten(c.hide(0).smooth(2), lod(700, 200))
    o = make('Skin', h.v, [tuple(q) for q in h.f.tolist()], two(mix(tone, '#8a1a5a', .25), tone, 0, .22))
    for i in range(5):
        a = tau*i/5+pi/2
        for d, k in ((.34, .070), (.60, .058), (.82, .044)):
            o += ball('Skin', k, k, k, dots, 8, 6).move(d*cos(a), .27-.13*d, d*sin(a))
    return o.size(r)


def column(h, broken=False, seed=0):
    """A fat candle of a column."""
    o = bun('Stone', 1.45, .42, 1.45, PEACH, .9).move(0, .16, 0)+ring('Stone', .60, .17, CREAM, 34, 10).move(0, .46, 0)
    top = h-.75 if not broken else h
    o += lathe('Stone', [(.50, .4), (.52, h*.4), (.47, top)], two(PEACH, CREAM, 0, h*.55), 40, 8, .22, cap=False)
    if broken:
        o += ball('Stone', .48, .22, .48, CREAM, 26, 8).move(0, top, 0)
        return o+star(.42, (CORAL, ORANGE, PINK)[seed % 3]).turn(y=seed).move(0, top+.18, 0)
    o += ring('Gilt', .50, .105, GOLD, 32, 9).move(0, top-.10, 0)+ring('Stone', .60, .20, CREAM, 34, 11).move(0, top+.14, 0)
    for s in (-1, 1):
        o += ring('Stone', .19, .105, PEACH, 22, 9).turn(x=pi/2).move(s*.56, top+.22, .42)
    return o+bun('Stone', 1.50, .40, 1.50, CREAM, .9).move(0, h-.20, 0)


def branch(h, tones, seed):
    """A coral like a little tree made of balloons."""
    q = random.Random(seed)
    o = ball('Skin', .20*h, .08*h, .20*h, tones[0], 14, 7)
    c = lambda v: mix(tones[0], tones[1], ease(.25*h, 1.0*h, v[:, 1]))
    def grow(at, d, length, r, k):
        nonlocal o
        to = at+d*length
        mid = at+d*length*.5+np.array([0, .10*length, 0])
        o += sausage('Skin', smooth_path([at, mid, to], 5), np.linspace(r, r*.86, 6), c, 9)
        if k == 0:
            return
        n = 3 if k == 2 else 2
        a0 = q.uniform(0, tau)
        for i in range(n):
            a = a0+tau*i/n; lean = .62 if k == 2 else .75
            e = d*.75+np.array([cos(a)*lean, .30, sin(a)*lean]); e /= np.linalg.norm(e)
            grow(to-d*r*.4, e, length*.74, r*.80, k-1)
    grow(np.array([0., 0, 0]), np.array([.05, 1, 0]), h*.36, h*.095, 2)
    return o


def fan(h, tones, seed):
    """A flat hand of coral."""
    q = random.Random(seed)
    o = ball('Skin', .18*h, .08*h, .14*h, tones[0], 14, 7)
    for i in range(7):
        a = (i-3)*.31; l = h*(1.0-.05*abs(i-3))*q.uniform(.92, 1.06)
        p = smooth_path([(0, .02, 0), (.22*l*sin(a), .45*l, 0), (l*sin(a)*.92, l*cos(a)*.98, .04*h*sin(i*2.))], 6)
        o += sausage('Skin', p, np.linspace(.050, .072, 7)*h, lambda v: mix(tones[0], tones[1], ease(.2*h, 1.0*h, v[:, 1])), 9)
    return o


def tubes(h, tones, seed):
    """Sponges like organ pipes."""
    q = random.Random(seed)
    o = Shape()
    for i in range(5):
        a = i*2.4; d = .20*h*(0 if i == 0 else 1.); l = h*(1. if i == 0 else q.uniform(.5, .85)); r = h*q.uniform(.12, .15)
        x, z = d*1.25*cos(a), d*1.25*sin(a)
        o += (turned_('Skin', [(r*.7, 0), (r*.92, l*.4), (r*1.12, l*.92), (r*1.02, l), (r*.66, l*.97)], two(tones[0], tones[1], 0, l), 16, 18)+ball('Skin', r*.80, r*.22, r*.80, mix(tones[0], '#5a1a5a', .55), 14, 6).move(0, l*.93, 0)).turn(z=-.20*cos(a)*(i > 0), x=.20*sin(a)*(i > 0)).move(x, 0, z)
    return o


def brain(r, tones, seed=0):
    """A heap of round bumps."""
    o = ball('Skin', r, r*.82, r, tones[0], 20, 12).move(0, r*.3, 0)
    for i in range(22):
        y = 1-1.25*(i+.5)/22; a = i*2.399963; k = sqrt(max(0, 1-y*y))
        o += ball('Skin', r*.24, r*.24, r*.24, tones[1] if i % 3 == 0 else mix(tones[0], tones[1], .45), 9, 6).move(r*.92*k*cos(a), r*.3+r*.76*y, r*.92*k*sin(a))
    return o


def anemone(r, tones, seed=0):
    o = turned_('Skin', [(0, 0), (r*.80, .0), (r*.70, r*.5), (r*.92, r*.9), (0, r*.86)], tones[0], 20, 14)
    for i in range(17):
        k = .85 if i < 11 else .42
        a = i*tau/(11 if i < 11 else 6)
        d = np.array([cos(a), 0, sin(a)])
        o += sausage('Skin', smooth_path([d*r*k*.8+(0, r*.8, 0), d*r*k*1.25+(0, r*1.35, 0), d*r*k*1.15+(0, r*1.85, 0)], 5), r*.115, lambda v: mix(tones[0], tones[1], ease(r*.9, r*1.7, v[:, 1])), 7)+ball('Skin', r*.16, r*.16, r*.16, tones[1], 9, 6).move(*(d*r*k*1.15+(0, r*1.95, 0)))
    return o


def kelp(h, seed, lo='#1f9a6a', hi='#8ee66c'):
    q = random.Random(seed)
    p = smooth_path([(0, 0, 0), (.16*h*.2, h*.3, .05), (-.10*h*.3, h*.65, -.05), (.06, h, 0)], 12)
    o = sausage('Leaf', p, np.linspace(.055, .028, 13), two(lo, hi, 0, h), 7)
    for i in range(int(h*2.6)):
        t = (i+.6)/(h*2.6); at = p[min(12, int(t*12))]; a = i*2.4+seed
        with coarse(1.):
            o += fat_leaf('Leaf', .62*(1.1-.4*t), .22, .06, lambda v: mix(lo, hi, ease(0, .55, np.linalg.norm(v, axis=1))), .7, 5, 7).turn(x=.85).turn(y=a).move(*at)
    return o


def shell(r, tones=(PINK, '#fff4ee'), n=9):
    """Half a scallop. It stands on its hinge and opens toward +Z."""
    def at(u, v):
        a = (u-.5)*2.5; ribs = .5+.5*cos((u*n-.5)*tau)
        k = r*v*(1+.045*ribs)
        return k*sin(a), k*cos(a)*1.02, r*(.34*sin(pi*v*.72)-.02)-r*.055*(1-ribs)*v
    lo, hi = tones
    o = grid('Gloss', at, n*5, 9, lambda v: mix(lo, hi, ease(.15*r, .95*r, np.hypot(v[:, 0], v[:, 1]))))+grid('Gloss', lambda u, v: tuple(np.array(at(u, v))-np.array([0, 0, r*.05])), n*5, 9, hi).flip()
    rim = [np.array(at(i/40, 1.))-np.array([0, 0, r*.025]) for i in range(41)]
    return o+sausage('Gloss', rim, r*.045, hi, 8)+bun('Gloss', r*.55, r*.20, r*.18, lo, .9).move(0, -.02*r, 0)


def clam(r):
    """An open shell with a pearl in it."""
    return shell(r).turn(x=-pi/2+.10).move(0, r*.10, r*.55).size(1, 1, 1)+shell(r).turn(x=-.42).move(0, r*.14, -r*.42)+ball('Glow', r*.27, r*.27, r*.27, '#fff2dc', 18, 12).move(0, r*.52, r*.16)


def amphora(h, tone=ORANGE):
    r = h*.30
    o = turned_('Gloss', [(0, 0), (r*.45, .01), (r*.95, h*.36), (r*.90, h*.62), (r*.42, h*.80), (r*.46, h*.92)], tone, 24)+ring('Gloss', r*.48, r*.16, CREAM, 26, 9).move(0, h*.94, 0)+ring('Gilt', r*.97, r*.09, GOLD, 30, 8).move(0, h*.48, 0)
    for s in (-1, 1):
        o += sausage('Gloss', smooth_path([(s*r*.45, h*.88, 0), (s*r*1.05, h*.86, 0), (s*r*.92, h*.62, 0)], 8), h*.038, tone, 8)
    return o


def head(s):
    """The head of a statue, asleep, sunk to the cheek in sand."""
    o = ball('Stone', .86, 1.0, .82, two(PEACH, CREAM, -.8, .5), 34, 22)
    for k in (-1, 1):
        o += ball('Stone', .24, .20, .18, PEACH, 16, 10).move(k*.46, -.18, .62)+ball('Stone', .12, .19, .14, CREAM, 14, 9).move(k*.86, .02, .05)
        o += sausage('Stone', [(k*.14, .30, .80), (k*.38, .40, .74), (k*.62, .28, .56)], [.085, .10, .07], CREAM, 10, 8)
        o += sausage('Gloss', [(k*.17, .08, .82), (k*.34, .00, .80), (k*.52, .08, .68)], .040, '#7a5aa0', 8, 8)
    o += ball('Stone', .15, .20, .17, CREAM, 18, 12).move(0, -.03, .88)
    o += sausage('Stone', [(-.17, -.36, .80), (0, -.42, .84), (.17, -.36, .80)], .055, CORAL, 9, 8)
    for i in range(15):
        a = -.25-pi*.84*i/14
        for j, d in enumerate((.92, 1.10)):
            if j and i % 2:
                continue
            o += ball('Stone', .19, .19, .19, AQUA if (i+j) % 2 else TEAL, 12, 8).move(d*cos(a)*.86, d*sin(a)*.95-.10, .30+.18*abs(sin(a)))
    for i in range(13):
        a = pi*i/12
        o += ball('Stone', .20, .20, .20, AQUA if i % 2 else TEAL, 12, 8).move(.86*cos(a), .34+.72*sin(a), .20)
    o += ring('Gilt', .74, .11, GOLD, 40, 10).move(0, .82, 0)
    for i in range(9):
        a = tau*i/9
        o += turned_('Gilt', [(.10, 0), (.085, .16), (0, .34)], GOLD, 12, 8).move(.74*cos(a), .88, .74*sin(a))+ball('Gloss', .075, .075, .075, CORAL if i % 2 else AQUA, 10, 7).move(.74*cos(a), 1.26, .74*sin(a))
    return o.size(s)


def ship():
    """A toy ship that has run into the sand."""
    wood, dark = '#c8743c', '#8a4426'
    o = ball('Wood', 2.7, 1.45, 1.05, two(dark, wood, -1.3, 0), 40, 10, -1., 0.).move(0, 1.45, 0)
    rim = [(2.7*cos(a), 1.45+.42*cos(a)**4, 1.05*sin(a)) for a in np.linspace(0, tau, 49)[:-1]]
    o += tube('Gloss', rim, .13, YELLOW, 11, True)+ball('Wood', 2.55, .08, .95, dark, 36, 5).move(0, 1.38, 0)
    for y, k in ((1.08, .965), (.72, .85)):
        o += tube('Wood', [(2.72*k*cos(a), y, 1.07*k*sin(a)) for a in np.linspace(0, tau, 45)[:-1]], .055, dark, 8, True)
    for s in (-1, 1):
        for x in (-1.3, -.45, .40, 1.25):
            z = 1.05*sqrt(1-(x/2.7)**2)*.94
            o += ring('Gilt', .17, .055, GOLD, 22, 8).turn(x=pi/2).move(x, .92, s*z)+ball('Gloss', .16, .16, .05, '#2a3a8a', 16, 8).move(x, .92, s*z)
    o += pill('Wood', .13, 3.6, wood, 14).move(-.1, 1.3, 0)+ring('Gloss', .30, .10, wood, 24, 9).move(-.1, 3.9, 0)+sausage('Wood', [(-1.3, 3.25, 0), (1.1, 3.25, 0)], .075, wood, 10)
    sail = grid('Cloth', lambda u, v: ((u-.5)*2.2*(1-.10*v)-.1, 3.2-1.35*v, .55*sin(pi*v)*(1-.5*(2*u-1)**2)+.10), 12, 8, lambda v: mix(CREAM, CORAL, (np.sin(v[:, 0]*5.7) > 0)*1.))
    return o+sail+grid('Cloth', lambda u, v: ((u-.5)*2.2*(1-.10*v)-.1, 3.2-1.35*v, .55*sin(pi*v)*(1-.5*(2*u-1)**2)+.06), 12, 8, CREAM).flip()+ball('Cloth', .30, .18, .05, CORAL, 14, 8).move(.20, 4.95, 0)


def coin(r=.10):
    return lathe('Gilt', [(0, 0), (r*.85, 0), (r, r*.16), (r, r*.30), (r*.85, r*.46), (0, r*.46)], GOLD, 14)


def gateway(r):
    z, R = -6.4, 3.05
    o = Shape()
    for s in (-1, 1):
        x = s*(R+.72)
        for i, (w, y, h, c) in enumerate(((1.75, .24, .62, PEACH), (1.45, 1.10, 1.14, CREAM), (1.45, 2.26, 1.14, CREAM), (1.45, 3.36, 1.02, CREAM), (1.75, 4.02, .42, PEACH))):
            o += bun('Stone', w, h, w*.95, c, .85, 8).move(x, y, 0)
        o += ring('Gilt', .74, .10, GOLD, 34, 9).move(x, 3.88, 0)+shell(.52, (AQUA, CREAM), 7).turn(z=0).move(x, 1.55, .66)
    n = 13
    for i in range(n):
        a = pi*(i+.5)/n
        o += bun('Stone', .98, 1.18, 1.15, (CREAM, PEACH)[i % 2], .85, 8).move(0, R+.62, 0).turn(z=a-pi/2).move(0, 4.05, 0)
    o += sausage('Gilt', [((R+.02)*cos(pi*i/40), 4.05+(R+.02)*sin(pi*i/40), .50) for i in range(41)], .085, GOLD, 10)
    o += shell(1.05, (CORAL, CREAM)).move(0, 7.15, .55)+ball('Glow', .25, .25, .25, '#fff2dc', 18, 12).move(0, 7.32, 1.0)
    # The pearl in its ring.
    sun = tube('Gloss', [(1.62*cos(tau*i/56), 1.62*sin(tau*i/56), 0) for i in range(56)], .27, AQUA, 14, True)
    for i in range(16):
        a = tau*i/16
        sun += ball('Gilt', .115, .115, .10, GOLD, 12, 8).move(1.62*cos(a), 1.62*sin(a), .24)
        sun += turned_('Gilt' if i % 2 else 'Gloss', [(.17, 0), (.14, .22), (0, .52 if i % 2 else .66)], GOLD if i % 2 else CORAL, 12, 8).move(0, 1.80, 0).turn(z=a)
        if i % 2:
            sun += turned_('Gilt', [(.13, 0), (.10, .20), (0, .46)], GOLD, 12, 8).move(0, .74, 0).turn(z=a)
    sun += ball('Glow', .74, .74, .46, lambda v: mix('#ffcfa4', '#fff8ea', ease(-.5, .5, v[:, 1])), 34, 18)+ring('Gilt', .76, .10, GOLD, 40, 9).turn(x=pi/2)
    for s in (-1, 1):
        sun += sausage('Gilt', [(s*1.85, 0, 0), (s*3.1, 0, 0)], .10, GOLD, 10)
    o += sun.move(0, 2.75, .10)+sausage('Gilt', [(0, 4.6, .1), (0, 7.0, .1)], .08, GOLD, 9)
    for i in range(3):
        o += bun('Stone', 7.3-.7*i, .36, .78, (PEACH, CREAM, PEACH)[i], .9).move(0, .02+.24*i, 1.95-.62*i)
    r.put(o.move(0, 0, z))
    for i, (x, y, dz) in enumerate(((-3.4, 4.4, .75), (3.3, 5.0, .75), (4.1, 4.2, .7))):
        for k in range(2):
            r.put(kelp(1.2+.5*k, i*5+k).turn(z=pi+.2*sin(i+k)).move(x+.22*k, y, z+dz+.05*k))


def reef(r, x, z, seed, s=1.):
    """A clump of coral on a round stone."""
    q = random.Random(seed)
    r.put(pebble('Stone', .74*s, .36*s, .66*s, DEEP, '#6aa8f0', seed).move(x, .02, z))
    kinds = [lambda t, k: branch(1.0*s, t, k), lambda t, k: fan(1.05*s, t, k).turn(y=q.uniform(-.6, .6)), lambda t, k: tubes(.80*s, t, k), lambda t, k: brain(.32*s, t, k), lambda t, k: anemone(.25*s, t, k)]
    for i in range(3):
        a = tau*i/3+q.uniform(-.3, .3)+seed; d = .46*s
        kind = (seed+i*2) % 5
        r.put(kinds[kind](CORALS[(seed*3+i) % 6], seed*7+i).turn(y=q.uniform(0, tau) if kind != 1 else 0).move(x+d*cos(a), .16*s if kind in (0, 1, 2) else .20*s, z+d*sin(a)))
    r.put(bush(5, .62*s, .17*s, '#1a8a7a', '#7ae8b0', seed, (.10, .60), .06).move(x+.66*s, -.02, z+.35*s))


def temple():
    r = Room('SunkenTemple')
    with coarse(.82):
        gateway(r)
    for sx in (-1, 1):
        for i, (x, z, h, broken) in enumerate(((4.55, 2.2, 5.6, False), (4.35, -1.4, 5.6, False), (4.75, -5.0, 2.6, True), (6.9, -8.6, 5.6, False), (7.2, -12.6, 3.4, True), (4.85, 7.4, 5.6, False), (4.85, 11.4, 5.6 if sx < 0 else 2.2, sx > 0))):
            with coarse(.8 if abs(z) < 5 else .6):
                r.put(column(h, broken, i+(3 if sx > 0 else 0)).turn(y=.3*i).move(sx*x, -.03, z))
        # The beam the columns once carried.
        beam = bun('Stone', 1.15, .62, 5.0, CREAM, .9, 8).move(0, .30, 0)+bun('Stone', 1.35, .30, 5.2, PEACH, .9, 8).move(0, .68, 0)
        for i in range(6):
            beam += ball('Gilt', .11, .11, .11, GOLD, 12, 8).move(-sx*.60, .28, -2.0+.8*i)
        r.put(beam.move(sx*4.45, 5.56, .4))
        r.put(beam.move(sx*4.85, 5.56, 9.4) if sx < 0 else beam.size(1, 1, .62).turn(x=.28, y=.5, z=.35).move(6.6, .25, 9.6))
        # Lamps between the columns: a pearl in a shell.
        for z in (.4, 9.3):
            r.put((turned_('Stone', [(0, 0), (.36, .02), (.30, .14), (.14, .28), (.15, .62), (.34, .82), (.44, .94), (0, .90)], CREAM, 26)+ring('Gilt', .42, .07, GOLD, 32, 9).move(0, .95, 0)+ball('Glow', .27, .27, .27, '#a4ffe0', 20, 14).move(0, 1.10, 0)).move(sx*(4.5 if z < 1 else 4.8), 0, z))
    spots = [(-3.7, -2.9), (3.6, -3.2), (-5.9, .2), (5.9, .5), (-5.7, 4.4), (5.6, 4.6), (-6.1, 8.9), (3.9, -5.9), (-4.2, -6.6), (-7.4, 2.6), (7.6, 2.9), (-3.9, 9.6), (4.0, 9.9), (-7.9, 6.4), (8.4, 6.2), (-6.4, -3.8), (6.3, -4.4)]
    for i, (x, z) in enumerate(spots):
        with coarse(.85 if i < 6 else .6):
            reef(r, x, z, i+1, 1.05+.30*sin(i*2.1))
    q = random.Random(31)
    for i in range(24):
        a = q.uniform(0, tau); d = q.uniform(7.0, 15)
        x, z = d*cos(a), 3.8+d*sin(a)
        if abs(x) < 4.2 and z < 0:
            continue
        with coarse(.8):
            r.put(kelp(q.uniform(2.6, 5.2), i).size(1.35, 1, 1.35).turn(y=q.uniform(0, tau)).move(x, -.05, z))
    # Round rocks where the sea floor drops off.
    for i in range(24):
        a = tau*i/24; d = 16+2.5*sin(i*2.7); s = 2.9+1.4*abs(sin(i*1.9))
        r.put(pebble('Stone', s, s*(1.1+.8*abs(sin(i*3.1))), s*.95, '#1f5ab0', '#5aa0e8', 60+i).move(d*cos(a), -.6, 3.8+d*sin(a)))
    r.put(head(1.75).turn(x=-.30, z=.26).turn(y=1.18).move(-8.7, .72, 4.4))
    with coarse(.8):
        r.put(ship().turn(z=.20).turn(y=1.20).move(9.6, -.30, 5.2))
    for x, z, h, t in ((6.9, 6.9, .95, 1.35), (7.4, 6.2, .8, .0), (6.6, 7.6, .7, 1.5), (7.9, 7.3, 1.0, .15)):
        r.put(amphora(h, (ORANGE, PINK, VIOLET, TEAL)[int(h*20) % 4]).turn(z=t, y=x*3).move(x, .20 if t > 1 else -.05, z))
    for i in range(22):
        a, d = i*2.4, .56*sqrt(i/22)
        r.put(coin(.12).turn(x=q.uniform(-.5, .5), z=q.uniform(-.5, .5)).move(6.7+d*cos(a), .05+.12*(1-d*1.6), 5.4+d*sin(a)))
    r.put(clam(.66).turn(y=.7).move(-3.75, .04, 7.4)); r.put(clam(.50).turn(y=-.5).move(3.75, .04, 7.7)); r.put(clam(.56).turn(y=.2).move(-5.0, .04, -3.0))
    for x, z, k, t, a in ((-3.3, -1.2, .30, CORAL, .4), (3.4, .4, .26, ORANGE, 1.4), (-2.6, -4.2, .28, PINK, 2.0), (2.7, -3.9, .24, YELLOW, .2), (-5.0, 6.0, .34, ORANGE, 1.1), (3.7, 5.6, .26, VIOLET, .7)):
        r.put(star(k, t).turn(y=a).move(x, .01, z))
    # Behind the player: the way down, a door with waves on it and a shell over it.
    z = 14.
    with coarse(.8):
        o = bun('Stone', 7.6, .85, 1.6, CREAM, .9, 8).move(0, 6.15, 0)+bun('Stone', 8.2, .42, 1.9, PEACH, .9, 8).move(0, 6.72, 0)
        o += shell(1.55, (CORAL, CREAM), 11).move(0, 6.95, .35)+ball('Glow', .34, .34, .34, '#fff2dc', 22, 14).move(0, 7.25, .98)
        for s in (-1, 1):
            for i in range(5):
                o += bun('Stone', 1.4, 1.16, 1.4, (CREAM, PEACH)[i % 2], .85, 8).move(s*3.15, .5+1.16*i, 0)
            door = bun('Gloss', 2.36, 5.4, .42, TEAL, .9, 9).move(s*1.21, 2.95, .1)
            for k in range(4):
                pts = [(s*1.21-.80+1.6*t, 1.10+1.22*k+.15*sin(t*tau*1.5+k), .32) for t in np.linspace(0, 1, 18)]
                door += sausage('Gloss', pts, .085, AQUA if k % 2 else CREAM, 9)
            door += ring('Gilt', .23, .07, GOLD, 26, 9).turn(x=pi/2).move(s*.42, 2.85, .42)+ball('Gilt', .11, .11, .10, GOLD, 14, 9).move(s*.42, 3.10, .38)
            o += door
        o += grid('Glow', lambda u, v: ((u-.5)*.10, .3+5.2*v, .30), 1, 4, '#a4ffe0')
        for i in range(3):
            o += bun('Stone', 7.8-.6*i, .36, .78, (PEACH, CREAM, PEACH)[i], .9).move(0, .02+.24*i, 1.9-.6*i)
    r.put(o.turn(y=pi).move(0, 0, z))
    r.write('sunken_temple.glb', reach=.9, samples=32)


def fish():
    """It swims toward -Z."""
    r = Room('Fish')
    s = ball('Skin', .042, .055, .080, lambda v: mix('#ff8a2c', '#ffe08a', .5+.5*np.sign(np.sin(v[:, 2]*70+1.))), 12, 8)
    for y in (-1, 1):
        s += ball('Skin', .012, .034, .022, '#ff6a24', 7, 5).turn(x=-y*.55).move(0, y*.024, .098)
    s += ball('Skin', .010, .024, .030, '#ff6a24', 7, 5).move(0, .055, .010)
    for k in (-1, 1):
        s += ball('Skin', .012, .014, .014, '#ffffff', 7, 5).move(k*.030, .014, -.052)+ball('Skin', .007, .009, .009, '#14082a', 6, 4).move(k*.039, .014, -.057)
    r.put(s); r.write('fish.glb', bake=False)


def manta():
    """A fat, round ray that circles high above the temple. You mostly see it from below, so it smiles down at you."""
    r = Room('Manta')
    blue = lambda v: mix(mix('#3a4ac8', '#8a9cff', ease(0, 1.4, np.abs(v[:, 0]))), '#f2f6ff', ease(.0, -.05, v[:, 1]))
    def wing(u, v, top=1.):
        x = u*2-1; a = abs(x)
        front, back = .62*(1-a**2.2)**.9, -.44*(1-a**1.6)
        z = front+(back-front)*v
        return x*1.42, (.10 if top > 0 else -.09)*(1-a**2.4)**.7*sin(pi*(.01+.98*v))**.5, z
    s = grid('Skin', wing, 26, 10, lambda v: mix('#3a4ac8', '#8a9cff', ease(0, 1.4, np.abs(v[:, 0]))))+grid('Skin', lambda u, v: wing(u, v, -1.), 26, 10, '#f2f6ff').flip()
    s += ball('Skin', .47, .25, .60, blue, 26, 16).move(0, .01, .06)
    s += sausage('Skin', smooth_path([(0, .02, -.46), (0, .06, -1.0), (0, .02, -1.55)], 10), np.linspace(.075, .030, 11), '#3a4ac8', 9)
    for k in (-1, 1):
        s += sausage('Skin', [(k*.27, .0, .50), (k*.31, .0, .72), (k*.24, -.02, .88)], [.095, .085, .050], '#5a6ae0', 10, 8)
        s += ball('Skin', .085, .095, .085, '#ffffff', 14, 9).move(k*.40, .13, .34)+ball('Skin', .040, .055, .040, '#14082a', 10, 7).move(k*.465, .15, .375)
        s += ball('Skin', .075, .020, .055, '#ff9ac0', 10, 6).move(k*.25, -.205, .33)
        s += ball('Skin', .032, .022, .040, '#14082a', 9, 6).move(k*.13, -.235, .36)
    s += sausage('Skin', [(.10*cos(q), -.236-.004*sin(q), .22-.055*sin(q)) for q in np.linspace(.15, pi-.15, 9)], .014, '#14082a', 7)
    r.put(s); r.write('manta.glb', bake=False)


if __name__ == '__main__':
    temple(); fish(); manta()
