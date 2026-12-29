# The other secret rooms. Popcorn Palace is in cinema.py. Each one is about 10 wide and 15 deep, you come in at +Z, the way back is on the left at Z 0,
# and what you came for stands around (0, 0, 2.4). Name some: python3.13 dens.py club slots stars trove spring cabinet
import sys
from toy import *
from items import cone, small_sun
import items
from fairground import star, neon, frame, outline, podium, bulbs, hang, SWEETS, HOT, BERRY, PLUM
from underworld import dome, root, toadstool, cluster, lantern
from vaults import coin, gem, goblet, crown, hoard, heart
from smithy import padded

GOLD, CREAM, RED, NIGHT, TEAL = '#ffc23c', '#fff0d2', '#f0304a', '#1c1650', '#2ec4b6'


def rug(finish, r, colour, y=.012):
    return lathe(finish, [(0, y), (r, y), (r+.05, y*.3)], colour, 44)


def loudspeaker(w, h, n=2, glow='#ff4fc0'):
    o = bun('Gloss', w, h, .72, two('#2a1a5c', '#5a40b0', -h/2, h/2), .18, 6).move(0, h/2, 0)
    r = min(w*.40, h/n*.42)
    for i in range(n):
        y = h*(i+.5)/n
        o += lathe('Gloss', [(0, .02), (r*.40, .03), (r*.92, .09), (r, .09)], lambda v: mix('#0e0828', '#3a2a80', ease(r*.3, r, np.hypot(v[:, 0], v[:, 2]))), 28, cap=False).turn(x=pi/2).move(0, y, .33)
        o += ring('Gilt', r, r*.13, GOLD, 30, 9).turn(x=pi/2).move(0, y, .40)
        o += ball('Glow', r*.34, r*.34, r*.20, glow, 18, 9).move(0, y, .40)
    return o


def club():
    """After Hours: a cellar where nobody ever goes home."""
    r = Room('club')
    s = padded(5.6, 5.4, (.001, 9.), 3, (1.25, .92)).move(0, 0, -5.1)
    for side in (-1, 1):
        s += padded(8.2, 5.4, (.001, 9.), 5, (1.25, .92)).turn(y=-side*pi/2).move(side*5.25, 0, 3.0)
    # The wall of sound, and the desk in front of it.
    for x, h in ((-4.2, 2.9), (-2.95, 2.2), (2.95, 2.2), (4.2, 2.9)):
        s += loudspeaker(1.15, h, 3 if h > 2.5 else 2, '#5ae0ff' if x < 0 else '#ff4fc0').turn(y=-.10*x).move(x, 0, -4.05)
    for x in (-3.6, 3.6):
        s += loudspeaker(1.5, 1.35, 1, '#ffd23e').turn(y=-.10*x).move(x, 2.75 if abs(x) > 4 else 2.55, -4.15)
    s += bun('Gloss', 3.3, 1.15, .95, two('#3a1f8a', '#7a4ce0', -.5, .5), .35, 7).move(0, .575, -3.0)+bun('Gilt', 3.4, .10, 1.05, GOLD, .8, 5).move(0, 1.17, -3.0)
    s += star(.42, .16, '#ffd23e', 'Glow').move(0, .60, -2.50)
    for x in (-.95, .95):
        s += lathe('Gloss', [(0, 0), (.36, 0), (.36, .05), (0, .055)], '#150c34', 30).move(x, 1.23, -3.0)+lathe('Glow', [(0, .056), (.12, .056), (.12, .062), (0, .062)], '#ff5aa0' if x < 0 else '#5ae0ff', 20).move(x, 1.23, -3.0)
        s += sausage('Gilt', [(x+.40, 1.30, -3.25), (x+.38, 1.34, -2.95), (x+.20, 1.31, -2.86)], .022, GOLD, 7, 8)
    for i in range(5):
        s += bun('Glow', .05, .03, .14, SWEETS[i % 6], .6, 4).move(-.20+.10*i, 1.25, -2.95+.05*(i % 2))
    # The sign: a sun that hasn't slept, with dark glasses.
    s += neon([(1.05*cos(a), 3.72+1.05*sin(a), -4.62) for a in np.linspace(0, tau, 40)[:-1]], '#ffb02e', .060, True)
    for i in range(14):
        a = tau*i/14; k = 1.62 if i % 2 else 1.46
        s += neon([(1.24*cos(a), 3.72+1.24*sin(a), -4.62), (k*cos(a), 3.72+k*sin(a), -4.62)], '#ff5a3a', .050)
    for side in (-1, 1):
        s += plate('Gloss', [(side*(.42+.34*cos(a)), 3.88+.23*sin(a)) for a in np.linspace(0, tau, 26)[:-1]], .05, '#0c0824', .03, .05).move(0, 0, -4.62)
        s += neon([(side*(.42+.36*cos(a)), 3.88+.25*sin(a), -4.58) for a in np.linspace(0, tau, 26)[:-1]], '#5ae0ff', .034, True)
    s += neon([(-.08, 3.92, -4.58), (.08, 3.92, -4.58)], '#5ae0ff', .034)+neon([(.46*sin(a), 3.52-.20*cos(a), -4.60) for a in np.linspace(-1.2, 1.2, 14)], '#ff4fc0', .046)
    # The bar.
    s += bun('Gloss', 1.0, 1.10, 5.4, two('#4a1f78', '#9a4ad8', -.5, .5), .3, 7).move(4.35, .55, 4.4)+bun('Gilt', 1.15, .10, 5.5, GOLD, .8, 5).move(4.30, 1.14, 4.4)
    q = random.Random(3)
    for i in range(9):
        c = SWEETS[i % 6]
        s += turned_('Glass' if i % 3 else 'Glow', [(0, 0), (.085, .01), (.09, .22), (.035, .34), (.036, .44), (0, .45)], c, 12, 12).move(4.45+.16*(i % 2), 1.19, 2.2+.55*i)
    for i in range(3):
        s += lathe('Cloth', [(0, .72), (.27, .72), (.29, .80), (.20, .86), (0, .87)], RED, 24).move(3.25, 0, 3.0+1.45*i)+pill('Gilt', .045, .74, GOLD, 10).move(3.25, 0, 3.0+1.45*i)+lathe('Gilt', [(0, 0), (.24, 0), (.20, .05), (0, .06)], GOLD, 22).move(3.25, 0, 3.0+1.45*i)
    # Lamps on a rail.
    for z in (-1.2, 5.2):
        s += sausage('Gilt', [(-5.0, 4.75, z), (5.0, 4.75, z)], .06, '#6a5aa8', 8)
        for i in range(6):
            x = -3.9+1.56*i
            s += turned_('Gloss', [(0, .20), (.11, .18), (.17, -.12), (0, -.12)], '#241a5c', 16, 10).turn(x=.5, z=.25*(-1)**i).move(x, 4.55, z)+ball('Glow', .13, .13, .06, SWEETS[(i+int(z > 0)*2) % 6], 14, 8).turn(x=.5).move(x+.02*(-1)**i, 4.42, z+.09)
    r.put(s)
    # The tray in the middle.
    t = podium(.62, .72, '#ff4fc0', '#ffe08a')+rug('Gloss', .98, '#3a1f8a', .03)
    t += lathe('Iron', [(0, .74), (.50, .74), (.56, .80), (.54, .82), (.48, .77), (0, .77)], '#dfe4ff', 36)
    r.put(t, r.node('Tray', (0, 0, 2.30)))
    # A ball of mirrors.
    b = pill('Gilt', .018, 1.3, GOLD, 8).move(0, .30, 0)
    for j in range(9):
        a = pi*(j+.5)/9
        n = max(4, int(22*sin(a)))
        for i in range(n):
            w = tau*i/n+j
            b += bun('Gloss', .115, .105, .03, ('#f4f8ff', '#bcd0ff', '#ffd8f4', '#d8ffe8')[(i+j) % 4], .3, 3).move(0, 0, .40).turn(x=-(pi/2-a)).turn(y=w)
    b += ball('Gloss', .385, .385, .385, '#8a90c8', 22, 14)
    r.put(b, r.node('Ball', (0, 4.35, 1.9)))
    r.write('dens/club.glb')


SYMBOLS = ('sun', 'coin', 'heart', 'pill', 'corn', 'shield', 'star', 'skull')


def symbol(kind):
    """What can come up on a reel: flat, about .26 wide, facing +Z."""
    if kind == 'sun':
        return ball('Gloss', .085, .085, .04, '#ffc23c', 16, 8)+group([cone('Gloss', .024, .055, '#ff8a2a', n=7).move(0, .085, 0).turn(z=tau*i/9) for i in range(9)])
    if kind == 'coin':
        return lathe('Gilt', [(0, -.02), (.11, -.02), (.12, 0), (.11, .02), (0, .02)], GOLD, 22).turn(x=pi/2)+items.star('Gilt', .055, '#fff0a0', 5, .3).move(0, 0, .02)
    if kind == 'heart':
        return heart(22, 9).size(.125).finish('Gloss').tint(lambda v, c: mix('#d0103a', '#ff5a78', ease(-.1, .1, v[:, 1])))
    if kind == 'pill':
        return pill('Gloss', .052, .22, two('#ff7ac2', '#fff6fa', .10, .12), 14).move(0, -.11, 0).turn(z=.7)
    if kind == 'corn':
        return turned_('Gloss', [(0, -.12), (.03, -.10), (.09, .05), (.06, .11), (0, .12)], two('#fff4c8', '#ffb82e', -.1, .05), 14, 12).size(1, 1, .5)
    if kind == 'shield':
        return ball('Gloss', .11, .11, .035, '#3f9bff', 20, 8)+ring('Gilt', .108, .018, GOLD, 26, 7).turn(x=pi/2)+items.star('Gilt', .06, '#fff0a0', 5, .4).move(0, 0, .03)
    if kind == 'star':
        return items.star('Gloss', .125, '#c06aff', 5, .4)
    o = ball('Gloss', .095, .09, .045, '#f4f0ff', 18, 9).move(0, .02, 0)+bun('Gloss', .10, .07, .06, '#f4f0ff', .6, 4).move(0, -.075, 0)
    for s in (-1, 1):
        o += ball('Gloss', .026, .030, .02, '#1c1650', 10, 6).move(s*.040, .02, .038)
    return o


def slots():
    """Lucky Seven: a parlour for one machine. Its lever, its reels and its light are nodes, Game/den.gd pulls them."""
    r = Room('slots')
    # Damask on the walls, a golden rail, and a dark dado.
    def paper(v):
        k = (np.floor((v[:, 0]+v[:, 2])*1.55) % 2 == 0)[:, None]
        c = np.where(k, rgb('#b81c46'), rgb('#d83058'))
        return mix(c, '#5a0f2e', .55*(1-ease(0, 5., v[:, 1]))+.0)
    s = Shape()
    for a, b in (((-5.3, -5.1), (5.3, -5.1)), ((-5.3, 10.4), (-5.3, -5.1)), ((5.3, -5.1), (5.3, 10.4))):
        n = 34 if a[1] == b[1] else 48
        s += grid('Cloth', lambda u, v, a=a, b=b: (a[0]+(b[0]-a[0])*u, 5.6*v, a[1]+(b[1]-a[1])*u), n, 6, paper)
        w = math.hypot(b[0]-a[0], b[1]-a[1]); t = -math.atan2(b[1]-a[1], b[0]-a[0])
        mid = ((a[0]+b[0])/2, (a[1]+b[1])/2)
        s += (bun('Wood', w, 1.15, .16, '#4a1a3a', .3, 5).move(0, .57, .06)+bun('Gilt', w, .11, .24, GOLD, .8, 4).move(0, 1.18, .08)+bun('Gilt', w, .26, .34, GOLD, .8, 4).move(0, 5.42, .12)).turn(y=t).move(mid[0], 0, mid[1])
    # Three sevens over the machine, in lamps.
    for i in range(3):
        x = -1.25+1.25*i
        p = smooth_path([(x-.36, 4.92, -4.86), (x+.38, 4.92, -4.86), (x+.06, 4.42, -4.86), (x-.10, 3.86, -4.86)], 22)
        s += neon(p, '#ffd23e', .085)+neon([(q[0]+.02, q[1]-.02, q[2]-.05) for q in p], '#ff4a3a', .135)
    # Piles of coins that others left behind, and lamps with shades.
    for i, (x, z, k) in enumerate(((-4.1, -3.6, .95), (4.0, -3.4, 1.05), (4.4, .9, .70), (-4.5, 3.4, .62), (4.5, 5.2, .60))):
        s += hoard(i+2, 1.05).size(k).move(x, 0, z)
    for x, z in ((-4.75, -1.0), (4.75, -1.0), (-4.75, 6.4), (4.75, 7.6)):
        s += pill('Gilt', .05, 1.75, GOLD, 10).move(x, 0, z)+lathe('Gilt', [(0, 0), (.32, 0), (.26, .07), (0, .09)], GOLD, 24).move(x, 0, z)
        s += lathe('Shade', [(.38, 1.62), (.20, 2.14)], '#ffcf8a', 26, cap=False)
        s += Shape()
        s.parts[-1] = tuple([s.parts[-1][0], s.parts[-1][1]+np.array([x, 0, z]), *s.parts[-1][2:]])
    s += rug('Cloth', 2.6, lambda v: np.where((np.floor(np.hypot(v[:, 0], v[:, 2])*2.4) % 2 == 0)[:, None], rgb('#7a1540'), rgb('#e8a42e')), .02).move(.55, 0, 2.6)
    r.put(s)
    # The machine. It faces you and it has a face: the reels are its teeth, two lamps are its eyes.
    m = bun('Gloss', 1.95, 1.05, 1.05, two('#8a1f6a', '#d83a9a', -.5, .5), .25, 7).move(0, .52, 0)+bun('Gloss', 1.80, 1.45, .82, two('#c02a7a', '#ff6ab4', -.7, .7), .22, 7).move(0, 1.72, -.08)
    m += bun('Gilt', 2.05, .12, 1.15, GOLD, .8, 5).move(0, 1.05, 0)+bun('Gilt', 1.62, .10, .10, GOLD, .8, 4).move(0, 2.02, .34)+bun('Gilt', 1.62, .10, .10, GOLD, .8, 4).move(0, 1.24, .34)
    for x in (-.80, .80):
        m += bun('Gilt', .10, .86, .10, GOLD, .8, 4).move(x, 1.63, .34)
    m += bun('Void', 1.52, .72, .06, '#12082a', .3, 4).move(0, 1.63, .10)
    arch = [(-.92*cos(a), 2.42+.62*sin(a)) for a in np.linspace(0, pi, 22)]
    m += plate('Gloss', arch, .62, two('#ff6ab4', '#ffb0dc', 2.4, 3.0), .05, .06).move(0, 0, -.40)
    m += tube('Gilt', [(x*1.02, y+.01, .24) for x, y in arch], .055, GOLD, 9)
    for i in range(11):
        a = pi*(i+.5)/11
        m += ball('Glow', .050, .050, .035, '#fff0b0' if i % 2 else '#ff8a3a', 10, 7).move(-.80*cos(a), 2.45+.50*sin(a), .28)
    for s_ in (-1, 1):
        m += ball('Gloss', .19, .20, .11, '#fff8ec', 22, 14).move(s_*.36, 2.52, .26)+ball('Gloss', .105, .115, .06, '#ffb02e', 18, 10).move(s_*.33, 2.50, .335)+ball('Gloss', .045, .085, .04, '#1a1030', 12, 8).move(s_*.32, 2.50, .378)
        m += ball('Skin', .21, .23, .135, '#c02a7a', 22, 10, low=.34).turn(z=s_*.30).move(s_*.36, 2.52, .265)
    # Below: the slot for your coin, and the tray where it falls out.
    m += bun('Gilt', .34, .20, .06, GOLD, .5, 5).move(.55, .78, .53)+bun('Void', .16, .035, .03, '#12082a', .5, 3).move(.55, .78, .565)
    m += turned_('Gilt', [(0, 0), (.44, .02), (.58, .16), (.60, .22), (.54, .22), (.40, .10), (0, .08)], GOLD, 32, 16).size(1, 1, .55).move(-.12, .10, .62)
    m += items.star('Gilt', .17, '#ffe08a', 5, .4).move(-.42, .60, .54)
    r.put(m, r.node('Machine', (.62, 0, .55)))
    for i in range(3):
        c = lathe('Gloss', [(.31, -.225), (.335, -.21), (.335, .21), (.31, .225)], '#fffaf0', 40, cap=False)+lathe('Gloss', [(0, -.225), (.31, -.225)], '#e8dcc8', 40, cap=False).flip()+lathe('Gloss', [(.31, .225), (0, .225)], '#e8dcc8', 40, cap=False)
        c = c.turn(z=pi/2)
        for k in range(8):
            # Every reel has the same pictures in another order.
            c += symbol(SYMBOLS[(k*(1, 3, 5)[i]+i) % 8]).move(0, 0, .335).turn(x=-tau*k/8)
        r.put(c, r.node('Reel%d' % i, (-.505+.505*i, 1.63, .06), 'Machine'))
    l = pill('Gilt', .042, .78, GOLD, 12)+ball('Gloss', .115, .115, .115, RED, 20, 13).move(0, .84, 0)
    r.put(ball('Gilt', .13, .13, .13, GOLD, 18, 12).move(1.03, 1.45, .0), 'Machine')
    r.put(l, r.node('Lever', (1.05, 1.45, .02), 'Machine'))
    r.write('dens/slots.glb')


def stars():
    """The Observatory: somebody has collected the whole sky up here, and you may take one thing out of it."""
    r = Room('stars')
    s = dome('Stone', 5.6, 8.4, 6.6, lambda v: mix('#1a1c6a', '#3a48c0', ease(.0, 5.5, v[:, 1])*.7+.3*ease(-.9, .9, np.sin(v[:, 0]*1.7+v[:, 2]*1.1))), 2.6, .05, 3, 72, 14)
    q = random.Random(12)
    sky = []
    for i in range(150):
        a, e = tau*q.random(), q.uniform(.32, 1.45)
        d = cos(e)**.40
        p = np.array([5.42*sin(a)*d, 6.45*sin(e), 2.6-8.15*cos(a)*d])
        sky.append(p)
        s += ball('Glow', *(q.choice((.026, .036, .054)),)*3, q.choice(('#fff4c8', '#cfe0ff', '#ffd8f0')), 7, 5).move(*p)
    # A few of them belong together.
    for k in range(9):
        a = sky[k*9]
        line = [a]
        for _ in range(4):
            b = min((p for p in sky if not any(p is l for l in line)), key=lambda p: np.linalg.norm(p-line[-1]))
            line.append(b)
        for u, v in zip(line, line[1:]):
            s += sausage('Glow', [tuple(u*.995), tuple(v*.995)], .008, '#8fb0ff', 5)
    s += ring('Gilt', 5.35, .10, GOLD, 90, 8).size(1, 1, 1.45).move(0, .10, 2.6)+ring('Gilt', 5.52, .13, GOLD, 90, 8).size(1, 1, 1.47).move(0, 1.62, 2.6)
    for i in range(16):
        a = tau*(i+.5)/16
        s += star(.20, .09, '#ffe08a', 'Gilt').turn(y=-a+pi).move(5.40*sin(a)*.985, .85, 2.6-7.85*cos(a))
    # The telescope, as long as a whale.
    t = turned_('Gilt', [(0, -1.75), (.24, -1.75), (.26, -1.45), (.34, -1.40), (.34, -.55), (.44, -.48), (.44, .62), (.56, .72), (.58, 1.75), (.66, 1.80), (.66, 2.0), (.54, 2.0)], two('#c87a22', '#ffd45c', -1.6, 1.8), 34, 60)
    t += lathe('Glow', [(0, 1.86), (.53, 1.86)], '#a4d0ff', 30, cap=False)
    for y in (-1.42, -.52, .66, 1.80):
        t += ring('Gloss', np.interp(y, [-1.6, -.5, .6, 1.8], [.30, .42, .50, .64]), .045, '#8a2a6a', 34, 8).move(0, y, 0)
    r.put(t.turn(x=.86).turn(y=-.55), r.node('Scope', (2.75, 2.15, -2.2)))
    for k in range(3):
        a = tau*k/3+.3
        s += sausage('Wood', [(2.75, 1.95, -2.2), (2.75+.95*cos(a), .06, -2.2+.95*sin(a))], .085, two('#5a2a3a', '#a8604a', 0, 2.), 10)
    s += ball('Gilt', .24, .24, .24, GOLD, 18, 12).move(2.75, 2.0, -2.2)
    # Books, charts and a globe nobody has finished.
    for x, z, n in ((-4.0, -1.9, 7), (4.35, 2.6, 6), (-4.35, 5.0, 5)):
        for i in range(n):
            w, h = q.uniform(.55, .80), q.uniform(.10, .17)
            s += bun('Cloth', w, h, w*.72, SWEETS[(i*2+int(x > 0)) % 6], .25, 5).turn(y=q.uniform(-.4, .4)).move(x, .08+.145*i, z)+bun('Snow', w*.92, h*.6, w*.70, CREAM, .2, 4).turn(y=0).move(x+.03, .08+.145*i, z)
    s += rug('Gloss', 2.7, lambda v: np.where(((np.floor(np.hypot(v[:, 0], v[:, 2])*3.1) % 3 == 0))[:, None], rgb('#ffcf4a'), rgb('#23268a')), .02).move(.55, 0, 2.2)
    r.put(s)
    # Three stands, each for one thing.
    for i in range(3):
        d = turned_('Gloss', [(0, 0), (.36, 0), (.38, .06), (.20, .16), (.15, .55), (.26, .72), (.31, .80), (0, .80)], two('#3a2aa8', '#8f7aff', 0, .8), 28, 26)+ring('Gilt', .305, .035, GOLD, 30, 8).move(0, .80, 0)
        d += ball('Cloth', .27, .075, .27, ('#ff5aa0', '#ffd23e', '#5ae0ff')[i], 24, 9).move(0, .82, 0)
        r.put(d, r.node('Stand%d' % i, (-.42+.98*i, 0, 1.75-.16*(1-abs(i-1)))))
    # The planets.
    r.put(ball('Glow', .30, .30, .30, '#ffd25a', 24, 16)+group([cone('Gilt', .07, .16, GOLD, n=9).move(0, .27, 0).turn(z=tau*i/10) for i in range(10)]), r.node('Orrery', (-.4, 4.25, -1.3)))
    for i, (d, k, c, tilt) in enumerate(((.72, .12, '#ff8a5a', .3), (1.12, .17, '#5ae0c8', -.2), (1.62, .24, '#c06aff', .15), (2.15, .15, '#ff5aa0', -.1))):
        p = ring('Gilt', d, .014, GOLD, 60, 6)+ball('Gloss', k, k, k, c, 20, 13).move(d, 0, 0)
        if i == 2:
            p += ring('Gilt', k*1.7, .030, '#ffe9b0', 34, 6, .3).turn(x=.5).move(d, 0, 0)
        r.put(p, r.node('Planet%d' % i, (0, 0, 0), 'Orrery'))
    r.write('dens/stars.glb')


def cave(seed, tone, rock, rx=5.6, back=7.6, front=11.5, h=6.2, cz=2.6, lumps=.42):
    """A cave to stand in: one big soft shell, with rocks along the wall, teeth of stone from above, and more room behind you than in front."""
    q = random.Random(seed)
    w = [(q.randint(3, 11), q.uniform(.6, 2.2), q.uniform(0, 6), q.uniform(.4, 1.)) for _ in range(8)]
    def at(u, v):
        a, e = tau*u, pi/2*v
        d, y = max(0., cos(e))**.42, h*sin(e)
        k = 1+lumps/rx*sum(g*sin(n*a+p+y*s_) for n, s_, p, g in w)
        c = cos(a)
        return rx*sin(a)*d*k, y-.1, cz-(back if c > 0 else front)*c*d*k
    s = grid('Stone', at, 96, 18, tone, True).flip()
    n = 34
    for i in range(n):
        a = tau*(i+.5)/n
        c = cos(a)
        x, z = (rx-.15)*sin(a), cz-((back if c > 0 else front)-.2)*c
        if z > 11:
            continue
        k = q.uniform(.7, 1.35)
        s += pebble('Stone', k*1.15, k*q.uniform(.9, 1.7), k, rock[0], rock[1], i+seed).move(x, k*.25, z)
        if i % 3 == 0:
            s += pebble('Stone', k*.9, k*.8, k*.8, rock[0], rock[1], i+seed+50).move(x*.985, k*1.65, z)
    for i in range(16):
        a, d = i*2.399963, sqrt((i+.5)/16)
        x, z = 4.2*d*cos(a), 1.2+6.2*d*sin(a)
        l = q.uniform(.6, 1.5)*(1.25-.5*(1-d))
        top = h*sqrt(max(.1, 1-(x/rx)**2*.55-((z-cz)/9.)**2*.5))-.25
        s += turned_('Stone', [(0, -l), (.05, -l*.86), (.17, -l*.4), (.42, .05), (.6, .3)], two(rock[1], rock[0], -l, .2), 14, 14).move(x, top, z)
    return s


def scales(v, tone, dark, k=6.5):
    a = np.sin(v[:, 0]*k*2.1)*np.sin(v[:, 1]*k*2.4+v[:, 2]*k)
    return mix(tone, dark, ease(.25, .95, a)*.55)


def trove():
    """The Hoard: a cave full of gold, and somebody sleeps on it. One of its eyes can open."""
    r = Room('trove')
    s = cave(9, lambda v: mix('#3a1f5a', '#8a4a7a', ease(0, 5., v[:, 1])*.6+.4*ease(-1, 1, np.sin(v[:, 0]*1.9+v[:, 1]*1.3))), ('#4a2a6a', '#a870a8'))
    for i, (x, z, k) in enumerate(((-4.1, -2.9, 1.5), (-2.0, -4.0, 1.8), (.6, -4.5, 2.0), (3.6, -4.0, 1.8), (4.7, -1.6, 1.3), (-4.7, 1.4, 1.0), (4.9, 2.4, 1.0), (-4.7, 5.0, .95), (4.7, 6.0, .9), (3.4, 9.4, .8), (-3.3, 9.6, .8))):
        s += hoard(i+1, 1.2).size(k).turn(y=i*1.1).move(x, -.05, z)
    for i, (x, z, h) in enumerate(((-4.8, -.8, 1.2), (4.9, 4.3, 1.0), (-4.8, 3.3, .8))):
        s += cluster(i+3, 6, h, '#7a2ad8', '#ff9af4', .5).move(x, 0, z)
    for x, z in ((-3.4, 2.3), (3.7, 3.7), (-3.7, 6.7)):
        s += pill('Snow', .11, .42, '#fff4dc', 14).move(x, 0, z)+turned_('Glow', [(0, 0), (.055, .05), (.035, .13), (0, .22)], '#ffb84a', 12, 10).move(x, .42, z)
    r.put(s)
    # The dragon. Its chin lies on the gold, and its body is the hill behind it.
    skin, dark, pale = '#2ab890', '#0f6a6a', '#d8ffb8'
    tone = lambda v: scales(v, skin, dark)
    h = blob('Skin', [(0, .66, -.20, .78, .66, .80), (0, .52, .70, .62, .42, .62), (0, .50, 1.20, .58, .36, .36), (-.42, .98, .16, .36, .32, .34), (.42, .98, .16, .36, .32, .34)], tone, .22, .06, 7600)
    # A mouth that smiles in its sleep, with two teeth out.
    h += sausage('Void', smooth_path([(-.62, .56, .72), (-.56, .40, 1.12), (0, .30, 1.545), (.56, .40, 1.12), (.62, .56, .72)], 26), .026, '#0a3a3e', 7)
    for side in (-1, 1):
        h += ball('Skin', .17, .13, .15, '#38cfa2', 18, 11).move(side*.27, .80, 1.34)+ball('Void', .060, .052, .04, '#0a2a3a', 12, 8).move(side*.29, .82, 1.475)
        horn = [(side*.46, 1.20, -.42), (side*.78, 1.66, -.72), (side*.86, 2.00, -1.15), (side*.70, 2.10, -1.55)]
        h += sausage('Bone', horn, [.20, .17, .11, .014], lambda v: np.where((np.floor((v[:, 1]+v[:, 2]*-1.)*4.6) % 2 == 0)[:, None], rgb('#fff0c8'), rgb('#e8a45a')), 14, 26)
        h += cone('Bone', .070, .22, '#fff8e8', .2, 10).turn(x=pi).move(side*.36, .36, 1.36)
        h += fat_leaf('Skin', .78, .52, .08, two(dark, '#5af0c0', 0, .7), .4, 8, 10).turn(z=-side*1.05, y=side*.4).move(side*.72, .72, -.40)
        # Two paws on the edge of the hill.
        h += blob('Skin', [(side*1.10, .20, .55, .30, .22, .34), (side*1.16, .30, .10, .26, .26, .42)], tone, .16, .06, 900)
        for k in range(3):
            h += cone('Bone', .055, .18, '#fff8e8', .2, 9).turn(x=pi/2+.35).move(side*1.10+(k-1)*.15, .12, .82)
    for k in range(5):
        h += cone('Gloss', .15-.012*k, .36-.03*k, two('#ff7a3a', '#ffd25a', 0, .36), .3, 12).move(0, 1.26-.05*abs(k-1), -.70+.34*k)
    b = blob('Skin', [(-.2, .55, -1.7, 1.5, 1.05, 1.0), (-1.4, .35, -1.5, .9, .75, .8)], tone, .3, .09, 3600)
    for k in range(6):
        b += cone('Gloss', .20, .42-.03*k, two('#ff7a3a', '#ffd25a', 0, .4), .3, 12).move(.5-.42*k, 1.50-.035*(k-1)**2, -1.7)
    for side in (-1, 1):
        # A wing, folded.
        b += plate('Skin', [(0, 0), (.95*side, .55), (1.25*side, 1.05), (.62*side, .88), (.35*side, 1.12), (.02*side, .72)], .07, two('#0f7a78', '#46e0b4', 0, 1.1), .03, .04).turn(x=-.35).move(-.55+side*.35, 1.05, -1.75)
    r.put(h, r.node('Dragon', (.95, .05, .05)))
    r.put(b.move(.95, .0, .05))
    for side, name in ((-1, 'EyeL'), (1, 'EyeR')):
        # The eye itself, and the lid over it, which Game/dens/trove.gd lifts.
        r.node(name, (side*.42, 1.06, .36), 'Dragon')
        r.put((ball('Glow', .215, .225, .19, '#ffd23e', 24, 15)+ball('Gloss', .046, .150, .05, '#1a0a24', 14, 10).move(0, 0, .148)).turn(y=side*.30), name)
        # Half a shell. It covers the front, and turns up over the top.
        lid = ball('Skin', .246, .236, .256, '#46dcb0', 26, 14, low=.44).turn(x=pi/2)+sausage('Void', [(.20*sin(a), -.12-.045*cos(a), .19+.02*cos(a)) for a in np.linspace(-1.1, 1.1, 12)], .016, '#0a3a3e', 6)
        r.put(lid.turn(y=side*.30), r.node(name+'Lid', (0, 0, 0), name))
    p = smooth_path([(1.5, .2, -1.6), (1.0, .10, -.4), (.5, .45, .2), (-.10, .55, .5), (-.62, .36, .55)], 30)
    tail = sausage('Skin', p, np.linspace(.40, .08, 31), tone, 14)+plate('Gloss', [(0, -.26), (.21, 0), (.02, .02), (0, .34), (-.02, .02), (-.21, 0)], .09, '#ff7a3a', .03, .03).turn(z=pi/2+.3).move(-.70, .34, .52)
    r.put(tail, r.node('Tail', (3.15, .0, .85)))
    r.write('dens/trove.glb')


def spring():
    """The Spring: a grotto where the water is warm and good for the heart."""
    r = Room('spring')
    s = cave(21, lambda v: mix(mix('#1f5a7a', '#4ab0a8', ease(0, 4.6, v[:, 1])), '#7ad88a', .45*ease(.2, .9, np.sin(v[:, 0]*1.6+v[:, 2]*.9)*np.sin(v[:, 1]*1.4+2))), ('#2a6a8a', '#8ad8c8'))
    # Water falls out of the wall at the back, in fat stripes.
    def falling(v):
        k = np.sin(v[:, 0]*9.+np.sin(v[:, 1]*2.)*.7)
        return mix(mix('#3ab8f0', '#c8f6ff', ease(-.2, .6, k)), '#ffffff', ease(.9, .1, v[:, 1]))
    fall = lambda u, v: (1.05*(2*u-1)*(1+.25*v), 4.2-4.15*v, -3.9+1.0*v**.55+.09*cos(u*tau*4.+v*2.)+.35*(1-(2*u-1)**2))
    s += grid('Gloss', fall, 46, 20, falling)
    for i in range(13):
        a = pi*i/12
        s += pebble('Stone', .52, .46, .55, '#2f6a8a', '#8ad0c8', i).move(1.42*cos(a), 4.05+.62*sin(a), -3.75)
    for i in range(11):
        s += ball('Snow', .22+.10*(i % 3), .16+.06*(i % 2), .20, '#f4feff', 12, 8).move(-1.25+.25*i, .12, -2.72+.10*sin(i*2.))
    s += lathe('Glow', [(0, .05), (2.4, .05), (2.5, .02)], lambda v: mix('#5ae8f0', '#1f9ad0', ease(.4, 2.4, np.hypot(v[:, 0], v[:, 2]))), 50, cap=False).size(1.15, 1, .72).move(0, 0, -2.0)
    for i in range(24):
        a = tau*i/24
        if sin(a) > .55 and abs(cos(a)) < .5:
            continue
        s += pebble('Stone', .36+.10*(i % 3), .28, .34, '#4a7ab0', '#a8e0d8', i+30).move(2.95*cos(a), .06, -2.0+1.95*sin(a))
    for i, (x, z, k) in enumerate(((-1.5, -1.6, .42), (1.7, -2.1, .5), (.8, -1.1, .34), (-.6, -1.0, .30))):
        s += pad(k, seed=i).move(x, .07, z)+(lotus(k*.75, '#ff9ad0', '#fff0fa').move(x+.05, .12, z) if i % 2 == 0 else Shape())
    for i, (x, z, h) in enumerate(((-4.2, -.6, 1.5), (4.2, -.4, 1.7), (-4.5, 3.6, 1.1), (4.5, 3.1, 1.2), (-4.4, 6.8, .9), (4.4, 7.2, 1.0))):
        s += toadstool(h, h*.42, ('#ff5aa0', '#5ae0ff', '#ffb03a')[i % 3], glow='#ffe0f4', seed=i).move(x, 0, z)+bush(7, .75, .16, '#1f8a5a', '#7ae88a', i, (.3, 1.)).move(x+(.75 if x < 0 else -.75), 0, z+.35)
    for i in range(9):
        a = -2.4+.6*i
        z = -1.6+1.2*(i % 3)
        s += root([(a, 5.8, z), (a+.2, 4.9, z+.1), (a-.1, 4.3-.5*(i % 2), z+.2)], .07, .02, i, '#2a6a4a', '#6ad080')
        s += flower(.16, '#ffd0ec', '#ffd23e').turn(x=pi).move(a-.1, 4.28-.5*(i % 2), z+.2)
    r.put(s)
    # The bowl in the middle, held by three frogs.
    b = turned_('Stone', [(0, .46), (.30, .46), (.62, .60), (.80, .84), (.84, .92), (.76, .94), (.66, .82), (0, .74)], two('#5a7ac8', '#c0dcff', .4, .95), 40, 30)+lathe('Glow', [(0, .865), (.72, .865)], lambda v: mix('#ffd0e8', '#ff6ab0', ease(0, .7, np.hypot(v[:, 0], v[:, 2]))), 36, cap=False)
    for i in range(3):
        a = tau*i/3+pi/2
        f = ball('Skin', .24, .20, .22, two('#2f9a4a', '#9af07a', 0, .3), 20, 12).move(0, .22, 0)
        for s_ in (-1, 1):
            f += ball('Skin', .085, .085, .085, '#7ad85a', 14, 9).move(s_*.12, .42, .08)+ball('Gloss', .055, .055, .035, '#fff8e0', 12, 8).move(s_*.12, .43, .145)+ball('Gloss', .020, .034, .02, '#1a1030', 8, 6).move(s_*.115, .43, .172)
            f += ball('Skin', .13, .09, .16, '#4ab85a', 14, 9).move(s_*.24, .10, .08)
        f += sausage('Skin', [(-.13, .23, .205), (0, .20, .235), (.13, .23, .205)], .012, '#1f5a3a', 6, 8)
        b += f.move(0, 0, .52).turn(y=pi/2-a)
    r.put(b, r.node('Bowl', (0, 0, 1.95)))
    r.write('dens/spring.glb')


def cabinet():
    """The Mirror Cabinet: whatever you carry stands behind the glass once more."""
    r = Room('cabinet')
    s = Shape()
    for side in (-1, 1):
        s += grid('Cloth', lambda u, v, side=side: (side*(5.35-.10*cos(u*70.)), 5.5*v, -5.1+15.4*u), 150, 4, lambda v: mix('#1c1250', '#5a3ac0', .35+.65*ease(-.09, .09, 5.35-np.abs(v[:, 0])-.0)*(.4+.6*ease(0, 5, v[:, 1]))))
    s += grid('Cloth', lambda u, v: (-5.4+10.8*u, 5.5*v, -5.1+.10*cos(u*52.)), 110, 4, lambda v: mix('#1c1250', '#5a3ac0', .35+.65*ease(-.09, .09, v[:, 2]+5.1)*(.4+.6*ease(0, 5, v[:, 1]))))
    tones = (GOLD, '#ff8ac0', '#8ae0ff', '#c8a0ff')
    spots = [(-4.3, -3.6, 1.5, 3.3, 0, .55), (-2.45, -4.4, 1.3, 2.7, 1, .20), (0, -4.6, 2.0, 3.7, 0, 0), (2.45, -4.4, 1.3, 2.8, 2, -.20), (4.3, -3.6, 1.5, 3.2, 1, -.55),
             (-4.9, 2.4, 1.4, 3.0, 2, 1.45), (4.9, 1.4, 1.5, 3.2, 0, -1.45), (4.9, 4.6, 1.3, 2.7, 1, -1.5), (-4.9, 5.4, 1.4, 2.9, 0, 1.5), (-4.9, -.9, 1.2, 2.6, 1, 1.3), (4.9, 7.6, 1.3, 2.8, 2, -1.6)]
    for i, (x, z, w, h, k, turn) in enumerate(spots):
        glass = plate('Crystal', [(a*.94, b*.97+.04) for a, b in outline(w, h, k)], .03, lambda v: mix('#6a8af0', '#e8f4ff', ease(-.4, 1.1, np.sin(v[:, 0]*2.2+v[:, 1]*1.4))), .0, .0)
        s += (frame(w, h, k, tones[i % 4], i)+glass).turn(y=turn).move(x, .15, z)
    for i in range(7):
        x = -4.2+1.4*i
        s += sausage('Gilt', [(x, 5.5, -.6+.8*(i % 3)), (x, 4.5+.25*(i % 2), -.6+.8*(i % 3))], .012, GOLD, 6)+ball('Glow', .15, .17, .15, ('#ffe0a8', '#ffc0e8', '#c0e0ff')[i % 3], 16, 11).move(x, 4.38+.25*(i % 2), -.6+.8*(i % 3))+ring('Gilt', .085, .03, GOLD, 18, 7).move(x, 4.53+.25*(i % 2), -.6+.8*(i % 3))
    s += rug('Gloss', 2.6, lambda v: np.where((np.floor(np.arctan2(v[:, 0], v[:, 2])/tau*16) % 2 == 0)[:, None], rgb('#e8dcff'), rgb('#4a2aa8')), .02).move(.55, 0, 2.3)
    r.put(s)
    for i in range(3):
        # Behind each stand there is a glass of its own.
        g = frame(.80, 1.72, (1, 0, 2)[i], tones[i], i).size(.88)
        g += plate('Crystal', [(a*.83, b*.85+.04) for a, b in outline(.80, 1.72, (1, 0, 2)[i])], .02, lambda v: mix('#7a9af8', '#f4f8ff', ease(-.5, 1., np.sin(v[:, 0]*4.+v[:, 1]*2.))), .0, .0)
        d = turned_('Gloss', [(0, 0), (.34, 0), (.36, .05), (.27, .14), (.27, .42), (.33, .52), (0, .52)], two('#6a3ac8', '#c0a0ff', 0, .5), 28, 20)+ring('Gilt', .325, .03, GOLD, 28, 8).move(0, .52, 0)
        r.put(g.move(0, .55, -.52)+d, r.node('Stand%d' % i, (-.42+.98*i, 0, 1.75-.16*(1-abs(i-1)))))
    r.write('dens/cabinet.glb')


FONT = {'0': [[(-.5, 0), (-.5, 1.5), (-.42, 1.85), (0, 2), (.42, 1.85), (.5, 1.5), (.5, .5), (.42, .15), (0, 0), (-.42, .15), (-.5, .5)]], '2': [[(-.5, 1.5), (-.38, 1.9), (0, 2), (.42, 1.85), (.46, 1.35), (0, .7), (-.5, 0), (.52, 0)]],
        '5': [[(.48, 2), (-.42, 2), (-.5, 1.12), (-.1, 1.28), (.36, 1.1), (.52, .62), (.32, .12), (-.1, 0), (-.5, .22)]], '7': [[(-.5, 2), (.52, 2), (.1, 1.0), (-.12, 0)]],
        '%': [[(.5, 2), (-.5, 0)], [(-.5+.24*cos(a), 1.72+.26*sin(a)) for a in np.linspace(0, tau, 15)], [(.5+.24*cos(a), .28+.26*sin(a)) for a in np.linspace(0, tau, 15)]],
        'C': [[(.5, 1.6), (.3, 1.92), (0, 2), (-.38, 1.85), (-.52, 1.3), (-.52, .7), (-.38, .15), (0, 0), (.3, .08), (.5, .4)]], 'L': [[(-.42, 2), (-.42, 0), (.45, 0)]], 'O': [[(.52*sin(a), 1+cos(a)) for a in np.linspace(0, tau, 21)]],
        'S': [[(.45, 1.68), (.2, 1.95), (-.2, 1.95), (-.46, 1.66), (-.36, 1.25), (0, 1.02), (.38, .78), (.48, .36), (.2, .05), (-.2, .05), (-.48, .34)]], 'E': [[(.45, 2), (-.42, 2), (-.42, 0), (.45, 0)], [(-.42, 1.02), (.3, 1.02)]],
        'D': [[(-.42, 0), (-.42, 2), (.05, 2), (.42, 1.7), (.52, 1), (.42, .3), (.05, 0), (-.42, 0)]]}


def write(text, high, r, finish, colour, z=0., gap=1.42):
    """Fat round letters, centered at the origin."""
    o, k = Shape(), high/2
    for i, letter in enumerate(text):
        x = (i-(len(text)-1)/2)*gap*k
        for line in FONT[letter]:
            o += sausage(finish, [(x+a*k, (b-1)*k, z) for a, b in line], r, colour, 8)
    return o


def storeroom():
    """Closing Time: what is behind the Green Room. He would rather be alone here. Signs, fans and the crate he calms down on are nodes."""
    import greenroom as g
    r = Room('storeroom')
    X, Z0, Z1, H = 5.7, -5.4, 11.4, 6.4
    with coarse(.7):
        for s_ in (-1, 1):
            r.put(g.wall(Z1-Z0, H).turn(y=-s_*pi/2).move(s_*X, 0, (Z0+Z1)/2))
        r.put(g.wall(2*X, H).move(0, 0, Z0)); r.put(g.wall(2*X, H).turn(y=pi).move(0, 0, Z1))
    s = grid('Wood', lambda u, v: ((u*2-1)*X, H, Z0+(Z1-Z0)*v), 6, 8, '#8a5030').flip()
    for i in range(9):
        z = Z0+.9+1.9*i
        s += sausage('Wood', [(-X, H-.18, z), (X, H-.18, z)], .22, g.WOOD if i % 2 else '#e8964e', 10)
    # The shutter: down, and it stays down.
    n = 13
    for i in range(n):
        s += bun('Iron', 4.5, .30, .16, ('#5a6ab0', '#7484cc')[i % 2], .8, 5).move(0, .30+.30*i, Z0+.30)
    s += bun('Iron', 4.7, .24, .34, '#3a4890', .8, 6).move(0, .16, Z0+.36)+pill('Iron', .34, 4.9, '#48569c', 18).turn(z=pi/2).move(2.45, 4.35, Z0+.42)
    for x in (-2.45, 2.45):
        s += bun('Wood', .34, 4.7, .42, g.DWOOD, .6, 6).move(x, 2.35, Z0+.26)
    s += ball('Gilt', .16, .16, .10, GOLD, 16, 10).move(0, .52, Z0+.50)+ring('Gilt', .15, .035, GOLD, 20, 7).turn(x=pi/2).move(0, .70, Z0+.50)
    s += bun('Gloss', 3.3, .92, .16, '#2a0a1a', .5, 6).move(0, 5.25, Z0+.46)+write('CLOSED', .56, .050, 'Glow', '#ff3a4a', 0., 1.55).move(0, 5.25, Z0+.60)
    # Racks full of boxes at both sides, and what fell out of them.
    q = random.Random(5)
    for side in (-1, 1):
        for z, w in ((-2.6, 2.9), (.9, 3.0), (8.6, 2.8)):
            o = Shape()
            for x in (-w/2, w/2):
                for d in (.12, .86):
                    o += bun('Iron', .13, 4.5, .13, '#5a6ab0', .4, 4).move(x, 2.25, d)
            for k in range(4):
                y = .30+1.22*k
                o += bun('Wood', w+.2, .13, 1.0, '#e8964e', .7, 5).move(0, y, .50)
                x = -w/2+.42
                while x < w/2-.25:
                    a, h = q.uniform(.46, .78), q.uniform(.42, .84)
                    kind = q.random()
                    if kind < .55:
                        c = q.choice(('#d8945a', '#e8a868', '#c87f48', '#f0b87a'))
                        o += bun('Cloth', a, h, .66, c, .22, 5).move(x, y+.07+h/2, .50)+bun('Gloss', .13, h+.02, .68, '#fff0d2', .2, 4).move(x, y+.07+h/2, .50)
                    elif kind < .8:
                        for j in range(3):
                            o += pill('Gloss', .16, .40, (g.RED, g.BLUE, g.GOLD, g.GREEN)[q.randrange(4)], 12).move(x-.20+.20*j, y+.07, .36+.18*(j % 2))
                    else:
                        o += g.jar(q.randrange(4), .62, .22, q).move(x, y+.06, .5)
                    x += a+q.uniform(.06, .16)
            r.put(o.turn(y=-side*pi/2).move(side*(X-.06), 0, z))
        # A pyramid of tins that he has built himself.
        o = Shape()
        for row in range(4):
            for i in range(4-row):
                o += pill('Gloss', .24, .56, ('#ff4a5a', '#ffc23c')[(i+row) % 2], 16).move(-.78+.52*i+.26*row, .60*row, 0)+ring('Gilt', .235, .025, '#fff0d2', 18, 6).move(-.78+.52*i+.26*row, .60*row+.03, 0)
        r.put(o.turn(y=side*-.35).move(side*3.7, 0, -4.2))
        s += bun('Wood', .95, .85, .95, '#c87a3a', .2, 5).move(side*4.55, .42, 3.4)+bun('Wood', 1.0, .16, 1.0, '#f0a85a', .5, 4).move(side*4.55, .80, 3.4)
        for i in range(9):
            s += ball('Gloss', .19, .18, .19, (('#ff4a3a', '#ff8a2a'), ('#8ad83a', '#4ab83a'))[side > 0][i % 2], 10, 7).move(side*4.55+.27*((i % 3)-1), .98+.10*(i == 4), 3.4+.27*(i//3-1))
    # A rail over the lanes, for the signs.
    s += sausage('Gilt', [(-X, 5.35, 2.4), (X, 5.35, 2.4)], .075, GOLD, 10)
    for x, z in ((-2.8, 1.0), (2.8, 1.0), (-2.6, 6.6), (2.6, 6.6)):
        s += g.lamp().size(1.25).move(x, 3.7, z)
    r.put(s)
    for i, (text, board, ink) in enumerate((('20%', '#fff2d8', '#8a2a4a'), ('50%', '#ffd23e', '#a01a3a'), ('70%', '#ff3a4a', '#fff6dc'))):
        o = bun('Gloss', 1.18, .78, .16, board, .35, 7).move(0, -.52, 0)+write(text, .44, .048, 'Gloss', ink, .10, 1.55).move(0, -.52, 0)
        o += write(text, .44, .048, 'Gloss', ink, .10, 1.55).turn(y=pi).move(0, -.52, 0)
        for x in (-.42, .42):
            o += sausage('Gilt', [(x, -.14, 0), (x, 3.2, 0)], .020, GOLD, 5)+ball('Gilt', .05, .05, .05, GOLD, 8, 6).move(x, -.13, 0)
        r.put(o, r.node('Sign%d' % i, (-1.05+1.05*i, 5.35, 2.4)))
    # Two fans in the walls. Whatever he breathes out, they take it away.
    for side, name in ((-1, 'FanL'), (1, 'FanR')):
        f = ring('Gilt', .98, .13, GOLD, 40, 10).turn(x=pi/2)+lathe('Gloss', [(0, -.10), (.95, -.10)], '#12203a', 36, cap=False).turn(x=pi/2)
        for k in range(5):
            a = tau*k/5
            f += sausage('Gilt', [(.18*cos(a), .18*sin(a), .16), (.96*cos(a), .96*sin(a), .10)], .022, GOLD, 5)
        r.put(f.turn(y=-side*pi/2).move(side*(X-.18), 2.55, 5.0))
        b = ball('Gilt', .17, .17, .12, GOLD, 16, 9)
        for k in range(4):
            b += plate('Gloss', [(-.10, .10), (-.30, .82), (.10, .90), (.30, .70), (.10, .10)], .05, '#8ae8ff', .02, .02).turn(y=.45).turn(z=tau*k/4)
        r.put(b.turn(y=-side*pi/2), r.node(name, (side*(X-.24), 2.55, 5.0)))
    c = bun('Wood', 1.15, .74, .95, '#c87a3a', .15, 5).move(0, .37, 0)+bun('Wood', 1.25, .15, 1.05, '#f0a85a', .4, 4).move(0, .74, 0)+bun('Wood', 1.25, .15, 1.05, '#f0a85a', .4, 4).move(0, .10, 0)+star(.22, .08, RED).move(0, .40, .50)
    r.put(c, r.node('Seat', (.55, 0, .35)))
    r.write('dens/storeroom.glb')


DENS = {'club': club, 'slots': slots, 'stars': stars, 'trove': trove, 'spring': spring, 'cabinet': cabinet, 'storeroom': storeroom}

if __name__ == '__main__':
    (ART/'dens').mkdir(exist_ok=True)
    with coarse(.72):
        for name in sys.argv[1:] or DENS:
            DENS[name]()
