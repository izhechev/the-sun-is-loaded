# The Moon Court: a stone dais on a still lake, lanterns, a plum tree, and a moon gate at the end of the causeway.
from kit import *

LACQUER, COPPER, TILE, STONE, PAPER = '#5a1528', '#d98a4a', '#27305a', '#6f7aa6', '#ffb258'
rng = random.Random(411)
WATER = -.32


def roof(r, h, lift, colour, corners=4, ribs=5, start=0., rows=9):
    """A curved roof with swept-up corners."""
    s = Shape()
    for k in range(corners):
        a0, a1 = start+tau*k/corners, start+tau*(k+1)/corners
        def at(u, v, a0=a0, a1=a1):
            p = np.array([cos(a0), sin(a0)])*(1-u)+np.array([cos(a1), sin(a1)])*u
            e = abs(u*2-1)
            out = r*(.10+.90*v)*(1+.07*v*v*e**4)
            y = h*(1-v)**1.75+lift*v**3*e**3.2+.012*cos(u*ribs*tau)*v
            return (p[0]*out, y, -p[1]*out)
        s += grid('Stone', at, ribs*3, rows, colour)
        s += grid('Stone', lambda u, v, at=at: tuple(np.array(at(u, 1.))-np.array([0, .045*v, 0])), ribs*3, 1, '#151a33')
        # A gilt ridge along each corner, ending in a curl.
        ridge = [np.array(at(0., t))+np.array([0, .018, 0]) for t in np.linspace(.02, 1, rows)]
        d = ridge[-1]-ridge[-2]
        ridge += [ridge[-1]+d*.7+np.array([0, r*.05, 0]), ridge[-1]+d*.9+np.array([0, r*.14, 0])]
        s += tube('Gilt', ridge, [r*.032]*rows+[r*.026, r*.010], COPPER, 5)
    under = [(r*.96*cos(start+tau*k/corners), r*.96*sin(start+tau*k/corners)) for k in range(corners)]
    s += plate('Wood', under, .01, '#1a0c18').turn(x=pi/2).move(0, -.03, 0)
    return s


def bud(h, colour=COPPER, finish='Gilt'):
    return lathe(finish, [(h*.20, 0), (h*.26, h*.06), (h*.14, h*.14), (h*.12, h*.20), (h*.30, h*.34), (h*.36, h*.50), (h*.25, h*.72), (h*.08, h*.92), (0, h)], colour, 14)


def lantern(h, s=1., fine=True):
    """A lacquered post carrying a paper lamp under a small roof."""
    o = lathe('Stone', [(.44, -.5), (.44, .07), (.40, .10), (.40, .17), (.33, .21), (.30, .25)], ['#2f365e', '#3b4474', '#4b568c', '#4b568c', '#55619c', '#55619c'], 8, start=pi/8)
    o += lathe('Gloss', [(.205, .24), (.180, .34), (.150, h*.5), (.165, h-.12), (.205, h-.04)], LACQUER, 8, start=pi/8)
    for y in (.27, .40, h-.16, h-.05):
        o += ring('Gilt', .19 if y < .45 or y > h-.1 else .175, .018, COPPER, 16 if fine else 8, 5 if fine else 3).move(y=y)
    o += lathe('Gloss', [(.20, h-.04), (.33, h+.05), (.34, h+.09), (.28, h+.10)], LACQUER, 4, start=pi/4)
    o += lathe('Gilt', [(.345, h+.045), (.352, h+.065), (.345, h+.085)], COPPER, 4, start=pi/4, cap=False)
    # Paper panes behind a lattice.
    w, t = .172, .46
    for k in range(4):
        pane = grid('Glow', lambda u, v: ((u*2-1)*w, h+.10+t*v, w), 4, 6, lambda v, h=h: mix('#ff8a2e', '#ffd490', ease(h+.62, h+.12, v[:, 1])))
        bars = Shape()
        for x in (-.057, .057) if fine else ():
            bars += box('Wood', .012, t, .014, '#2a0d16', .003).move(x, h+.10+t/2, w+.006)
        for y in (.13, .23, .33) if fine else ():
            bars += box('Wood', w*2, .012, .014, '#2a0d16', .003).move(0, h+.10+y, w+.006)
        bars += box('Gloss', .034, t+.03, .034, LACQUER, .008).move(w, h+.10+t/2, w)
        bars += box('Gloss', w*2, .03, .034, LACQUER, .008).move(0, h+.10+t-.01, w)+box('Gloss', w*2, .03, .034, LACQUER, .008).move(0, h+.115, w)
        o += (pane+bars).turn(y=k*pi/2)
    o += roof(.60, .40, .15, TILE, 4, 5 if fine else 2, pi/4, 8 if fine else 4).move(0, h+.10+t+.01, 0)+bud(.26).move(0, h+.10+t+.38, 0)
    for k in range(4 if fine else 0):
        a = pi/4+k*pi/2
        o += (tube('Gilt', [(0, 0, 0), (0, -.07, 0)], .005, COPPER, 4)+lathe('Gilt', [(.012, -.07), (.030, -.10), (.036, -.15), (.040, -.155)], COPPER, 10, cap=False)).move(.585*cos(a), h+.10+t+.13, -.585*sin(a))
    return o.size(s)


def lotus(r, candle=True, tone='#ff8fbe'):
    o = Shape()
    for ring_i, (n, lean, size) in enumerate([(9, 1.22, 1.), (8, .84, .90), (6, .46, .76)]):
        for i in range(n):
            a = tau*(i+.5*(ring_i % 2))/n
            p = leaf('Petal', r*size, r*.27*size, lambda v, r=r: mix('#fff2f6', tone, ease(r*.2, r*.95, np.linalg.norm(v, axis=1))), -.55, .55, 5, 1.2)
            o += p.turn(x=-(pi/2-lean)).turn(y=a).move(r*.10*sin(a), 0, r*.10*cos(a))
    if candle:
        o += lathe('Glow', [(r*.10, r*.05), (r*.115, r*.30), (0, r*.33)], '#ffd28a', 10)+lathe('Glow', [(r*.02, r*.33), (r*.055, r*.44), (.0, r*.66)], '#fff0c0', 8)
    else:
        o += lathe('Leaf', [(r*.10, r*.04), (r*.16, r*.26), (0, r*.28)], '#c9c04a', 12)
    return o


def pad(r, tone):
    gap = .32
    o = grid('Leaf', lambda u, v: (r*v*cos(gap+(tau-gap*2)*u), .012+.05*r*v**6+.012*cos(9*tau*u)*v*v, -r*v*sin(gap+(tau-gap*2)*u)), 36, 5, lambda v, r=r: mix(tone, '#0d2f3c', ease(r*.2, r, np.hypot(v[:, 0], v[:, 2]))))
    return o.flip() if False else o


def rock(rx, ry, rz, seed, colour='#39426c'):
    q = random.Random(seed)
    waves = [(q.uniform(1.5, 4), q.uniform(1.5, 4), q.uniform(1.5, 4), q.uniform(0, 6)) for _ in range(5)]
    s = ball('Stone', 1, 1, 1, colour, 18, 11)
    def rough(v):
        k = 1+sum(.085*np.sin(a*v[:, 0]*2+b*v[:, 1]*2+c*v[:, 2]*2+d) for a, b, c, d in waves)
        k = np.round(k*9)/9*.45+k*.55
        return v*k[:, None]*np.array([rx, ry, rz])
    s = s.bend(rough)
    return s.tint(lambda v, c: c*(.55+.75*ease(-ry*.4, ry*.9, v[:, 1]))[:, None])


def plum(seed, h, spread, count):
    """An old plum tree: a twisting trunk and clouds of blossom."""
    q = random.Random(seed)
    o, tips = Shape(), []
    def limb(at, d, length, r, depth):
        nonlocal o
        pts = [np.array(at, float)]
        d = np.array(d, float)
        for i in range(4):
            d = d+np.array([q.uniform(-.34, .34), q.uniform(-.14, .22), q.uniform(-.34, .34)]); d /= np.linalg.norm(d)
            pts.append(pts[-1]+d*length/4)
        path = smooth_path(pts, 9)
        o += tube('Bark', path, np.linspace(r, r*.55, 10), lambda v: mix('#1b0f1c', '#4a2a3a', .5+.5*np.sin(v[:, 1]*23+v[:, 0]*17)), 8 if depth < 2 else 5)
        if depth >= 2:
            tips.extend(path[3:])
        if depth < 3:
            for i in range(3 if depth < 2 else 2):
                k = path[q.randint(5, 9)]
                a = q.uniform(0, tau)
                limb(k, (d[0]*.4+cos(a)*spread, .34+q.uniform(-.1, .4), d[2]*.4+sin(a)*spread), length*q.uniform(.52, .74), r*.52, depth+1)
    limb((0, 0, 0), (.18, 1, .06), h*.52, h*.060, 0)
    for i in range(count):
        c = np.array(tips[q.randrange(len(tips))])+np.array([q.gauss(0, .12), q.gauss(.02, .09), q.gauss(0, .12)])*h*.30
        tone = q.choice(['#ff9cc2', '#ffc4da', '#ff7fae', '#fff0f5', '#e8649a'])
        z = h*q.uniform(.020, .032)
        tilt = (q.uniform(-1.2, 1.2), q.uniform(0, tau), q.uniform(-1.2, 1.2))
        f = Shape()
        for k in range(5):
            f += grid('Petal', lambda u, v, z=z: ((u*2-1)*z*.55*sin(pi*min(1, v*.86+.08)), z*.18*v*v, z*1.05*v), 1, 2, tone).turn(y=tau*k/5)
        o += f.turn(*tilt).move(*c)
    return o


def balustrade(r, a0, a1, n):
    o = Shape()
    at = lambda a, k=1.: (r*k*cos(a), -r*k*sin(a))
    for i in range(n+1):
        a = a0+(a1-a0)*i/n
        x, z = at(a)
        post = box('Stone', .15, .50, .15, '#9aa5d0', .018).move(0, .25, 0)+box('Stone', .21, .05, .21, '#aeb8de', .012).move(0, .50, 0)+box('Stone', .21, .07, .21, '#7f8abb', .012).move(0, .035, 0)
        post += lathe('Stone', [(.040, .52), (.036, .55), (.075, .60), (.088, .66), (.066, .74), (.024, .80), (0, .83)], '#c3ccec', 12, flutes=6, depth=.16)
        o += post.turn(y=a+pi/2).move(x, 0, z)
    arc = [a0+(a1-a0)*i/(n*6) for i in range(n*6+1)]
    for y, rad, c in ((.43, .036, '#b4bee4'), (.14, .028, '#8b96c6')):
        o += tube('Stone', [(at(a)[0], y, at(a)[1]) for a in arc], rad, c, 8)
    for i in range(n):
        # A cloud-shaped piece fills each bay.
        a = a0+(a1-a0)*(i+.5)/n
        x, z = at(a)
        cloud = Shape()
        for dx, dy, q in ((-.17, .0, .052), (0, .03, .072), (.17, .0, .052)):
            cloud += ring('Stone', q, .014, '#a5b0da', 20, 6).turn(x=pi/2).move(dx, .285+dy, 0)
        for dx in (-.085, .085):
            cloud += box('Stone', .022, .26, .022, '#94a0cf', .005).move(dx, .285, 0)
        o += cloud.turn(y=a+pi/2).move(x, 0, z)
    return o


def pavilion(r, h, floors=1):
    """A small six-sided pavilion, lit from inside."""
    o = lathe('Stone', [(r*1.25, -.6), (r*1.25, .10), (r*1.14, .16), (r*1.14, .26), (0, .27)], ['#2f365e', '#4b568c', '#4b568c', '#5c68a2', '#5c68a2'], 6)
    y = .26
    for f in range(floors):
        k = 1-.22*f
        for i in range(6):
            a = tau*i/6
            o += tube('Gloss', [(r*k*.9*cos(a), y, r*k*.9*sin(a)), (r*k*.9*cos(a), y+h*k, r*k*.9*sin(a))], .075*k*r**.5, LACQUER, 8)
            b = tau*(i+.5)/6
            w = r*k*.9*.5
            pane = grid('Glow', lambda u, v, w=w, k=k: ((u*2-1)*w*.90, .05+h*k*.86*v, 0), 3, 5, lambda v: mix('#ff7a28', '#ffd08a', ease(h, 0, v[:, 1])))
            for q in range(-2, 3):
                pane += box('Wood', .022, h*k*.88, .03, '#2a0d16', .004).move(q*w*.36, h*k*.47, .02)
            for q in (.25, .55, .8):
                pane += box('Wood', w*1.9, .022, .03, '#2a0d16', .004).move(0, h*k*q, .02)
            o += pane.turn(y=pi/2-b).move(r*k*.78*cos(b), y, r*k*.78*sin(b))
            o += box('Gloss', w*2.05, .09, .09, LACQUER, .015).turn(y=pi/2-b).move(r*k*.78*cos(b), y+h*k*.95, r*k*.78*sin(b))
        o += roof(r*k*1.42, .62*k*r**.6, .24*k, TILE, 6, 4).move(0, y+h*k, 0)
        y += h*k+.36*k*r**.6
    return o+bud(.46*r**.5).move(0, y+.22*r**.5, 0)


def gate(r):
    """The moon gate at the end of the causeway."""
    z, R, cy, W, H = 15.5, 2.25, 2.42, 12., 5.0
    def wall(side):
        def at(u, v):
            a = tau*u
            c, s = cos(a), sin(a)
            k = min(W/max(1e-6, abs(c)), (H-cy)/s if s > 1e-6 else (cy+.6)/max(1e-6, -s))
            q = v**1.4
            return (R*c*(1-q)+k*c*q, cy+R*s*(1-q)+k*s*q, side*.24)
        return grid('Stone', at, 96, 7, lambda v: mix('#59639a', '#9aa6d6', ease(-.2, 4.6, v[:, 1])))
    o = wall(-1).flip()+wall(1)
    o += grid('Stone', lambda u, v: (R*cos(tau*u), cy+R*sin(tau*u), -.24+.48*v), 72, 2, '#48528a').flip()
    for k, c, t in ((1.0, '#8894c8', .10), (1.075, COPPER, .035), (.955, COPPER, .022)):
        for side in (-1, 1):
            o += tube('Gilt' if c == COPPER else 'Stone', [(R*k*cos(tau*i/72), cy+R*k*sin(tau*i/72), side*.25) for i in range(72)], t, c, 8, True)
    # Tiled coping.
    n = 60
    for i in range(n):
        x = -W+2*W*(i+.5)/n
        o += tube('Stone', [(x, H+.42, 0), (x, H+.24, -.42), (x, H-.02, -.72)], [.115, .118, .118], TILE, 5)+tube('Stone', [(x, H+.42, 0), (x, H+.24, .42), (x, H-.02, .72)], [.115, .118, .118], TILE, 5)
        o += ball('Gilt', .062, .062, .022, COPPER, 8, 4).move(x, H-.03, -.735)
    o += tube('Stone', [(-W-.1, H+.50, 0), (W+.1, H+.50, 0)], .15, '#1b2246', 10)+box('Stone', 2*W, .16, .9, '#2c3562', .03).move(0, H+.02, 0)
    # Lattice windows, lit from behind.
    for sx in (-1, 1):
        for cx in (4.7, 8.6):
            win = grid('Glow', lambda u, v: ((u*2-1)*.95, -.70+1.4*v, 0), 3, 5, lambda v: mix('#ff8a34', '#ffcf86', ease(.7, -.6, v[:, 1])))
            for q in range(-3, 4):
                win += box('Wood', .035, 1.4, .05, '#241022', .006).move(q*.27, 0, -.03)
            for q in (-.42, 0, .42):
                win += box('Wood', 1.9, .035, .05, '#241022', .006).move(0, q, -.03)
            for y in (-.76, .76):
                win += box('Gloss', 2.1, .12, .13, LACQUER, .02).move(0, y, -.02)
            for x in (-.99, .99):
                win += box('Gloss', .12, 1.5, .13, LACQUER, .02).move(x, 0, -.02)
            o += win.move(sx*cx, 2.55, -.27)
        # A round paper lantern on each side of the opening.
        lamp = lathe('Glow', [(.10, -.34), (.25, -.27), (.34, -.12), (.36, .02), (.32, .16), (.22, .28), (.10, .33)], ['#ff6a22', '#ff8a34', '#ffa94e', '#ffb65e', '#ffa94e', '#ff8a34', '#ff6a22'], 24, flutes=12, depth=.09)
        lamp += lathe('Gilt', [(.12, .32), (.13, .37), (.05, .40)], COPPER, 14)+lathe('Gilt', [(.05, -.41), (.13, -.38), (.12, -.33)], COPPER, 14)+tube('Cloth', [(0, -.40, 0), (0, -.72, 0)], [.022, .046], '#a01f34', 8)+tube('Iron', [(0, .40, 0), (0, .95, 0)], .010, '#15101c', 4)
        o += lamp.move(sx*2.95, 3.35, -.58)+tube('Iron', [(sx*2.95, 4.28, -.22), (sx*2.95, 4.32, -.60)], .025, '#15101c', 6)
        o += tube('Bark', smooth_path([(sx*10.2, -.3, 14.6), (sx*10.5, 1.6, 14.7), (sx*9.8, 3.4, 14.4)], 8), np.linspace(.17, .09, 9), '#2a1826', 7)
    r.put(o.move(0, 0, z))
    for sx in (-1, 1):
        r.put(plum(50+sx, 4.6, .95, 340).move(sx*8.4, -.2, z-2.0))


def court():
    r = Room('MoonCourt')
    cx, cz, R = 0, 1.4, 4.10
    side = lathe('Stone', [(R+.34, -.70), (R+.34, -.24), (R+.28, -.20), (R+.16, -.19), (R+.14, -.05), (R+.10, .0), (R+.0, .035), (R-.06, .012), (R-.08, 0)],
                 ['#1c2245', '#3c4678', '#4e5a92', '#3c4678', '#5b679f', '#7f8bc0', '#99a5d6', '#7f8bc0', '#55619c'], 96, cap=False)
    side += ring('Gilt', R+.15, .020, COPPER, 96, 6).move(y=-.10)
    r.put(side.move(cx, 0, cz))
    r.put(balustrade(R-.14, .28, pi-.28, 12).move(cx, 0, cz))
    # The causeway: low kerbs and small lamps down to the gate.
    for sx in (-1, 1):
        for i in range(9):
            r.put(box('Stone', .20, .62, 1.10, '#6f7ab0', .03).move(sx*2.38, -.21, 5.55+1.13*i))
        for i in range(4):
            z = 6.7+2.45*i
            post = box('Stone', .22, .46, .22, '#7a86ba', .02).move(0, .30, 0)+box('Glow', .15, .17, .15, '#ffb054', .01).move(0, .62, 0)+roof(.23, .15, .05, TILE, 4, 3, pi/4).move(0, .72, 0)
            for a in range(4):
                post += box('Stone', .026, .19, .026, '#4b568c', .004).move(.078*(1 if a % 2 else -1), .62, .078*(1 if a > 1 else -1))
            r.put(post.move(sx*2.38, 0, z))
    # Lantern towers, near and far.
    lamps = []
    for sx in (-1, 1):
        for i in range(4):
            h = 1.18 if i < 2 else 2.45
            at = (sx*(3.74+.54*i+(.42 if i == 0 else 0)), WATER+.30, 2.8-2.42*i)
            r.put(lantern(h).turn(y=.2*sx*i).move(*at)); lamps.append((at[0], at[1]+h+.33, at[2]))
        for i in range(6):
            h = 3.2+1.9*sin(i*3.9)
            at = (sx*(5.4+i*3.1), WATER+.30, -13.-i % 3*3.)
            r.put(lantern(h/1.35, 1.35, False).move(*at)); lamps.append((at[0], at[1]+h+.45, at[2]))
        for x, z, h in ((8.4, 8.2, 1.9), (13.5, 11.0, 2.6), (17., 4.0, 3.0)):
            r.put(lantern(h, 1., False).turn(y=.4*sx).move(sx*x, WATER+.30, z)); lamps.append((sx*x, WATER+h+.6, z))
    # Lily pads and lotus, some carrying candles.
    spots = []
    q = random.Random(9)
    while len(spots) < 58:
        a = q.uniform(0, tau); d = q.uniform(5.0, 12.5)
        x, z = d*cos(a), cz+d*sin(a)*.95
        if abs(x) < 3.0 and z > 3 or any(abs(x-l[0])+abs(z-l[2]) < .8 for l in lamps) or any(math.hypot(x-u, z-v) < .72 for u, v in spots):
            continue
        spots.append((x, z))
    for i, (x, z) in enumerate(spots):
        s = q.uniform(.26, .52)
        r.put(pad(s, q.choice(['#2f7a5a', '#3f8f62', '#246a5c'])).turn(y=q.uniform(0, tau)).move(x, WATER+.012, z))
        if i % 3 == 0:
            r.put(lotus(s*.86, i % 2 == 0, q.choice(['#ff8fbe', '#ffb0cf', '#d58cff'])).turn(y=q.uniform(0, tau)).move(x+s*.35, WATER+.03, z+s*.3))
    # Left: an islet with an old plum tree and a small pagoda.
    for x, y, z, sx, sy, sz, k in ((-8.9, -.6, .4, 1.5, .85, 1.2, 1), (-7.7, -.6, 1.3, .8, .6, .7, 2), (-10.2, -.7, 1.0, 1.1, .75, 1.0, 3), (-14.4, -.8, 5.4, 2.6, .9, 2.2, 4), (-12.6, -.7, 6.7, 1.1, .6, 1.0, 5)):
        r.put(rock(sx, sy, sz, k).move(x, y, z))
    r.put(plum(7, 4.7, .95, 700).move(-8.8, .1, .5))
    r.put(pavilion(1.15, 1.05, 3).move(-14.6, .0, 5.2))
    # Right: a red bridge to an islet with a lit pavilion.
    for x, y, z, sx, sy, sz, k in ((12.6, -.8, 1.6, 2.9, .8, 2.4, 11), (10.4, -.7, 2.6, .9, .55, .8, 12), (14.9, -.7, 3.2, 1.3, .7, 1.1, 13), (8.6, -.7, -3.3, .9, .7, .8, 14)):
        r.put(rock(sx, sy, sz, k).move(x, y, z))
    r.put(pavilion(1.75, 1.75, 1).turn(y=.3).move(13.0, -.02, 1.2))
    arch = lambda t: np.array([5.0+5.6*t, WATER+.36+1.05*sin(pi*t), 2.5-.15*t])
    for i in range(22):
        t = (i+.5)/22
        d = arch(min(1, t+.02))-arch(max(0, t-.02))
        r.put(box('Wood', .25, .05, 1.10, '#6e2434' if i % 2 else '#7c2c3c', .01).turn(z=math.atan2(d[1], d[0])).move(*arch(t)))
    for s in (-1, 1):
        for y, rad in ((.62, .036), (.34, .024), (-.03, .055)):
            r.put(tube('Gloss', [arch(t)+np.array([0, y, s*.56]) for t in np.linspace(0, 1, 24)], rad, '#a2243a', 8))
        for i in range(9):
            t = i/8
            p = arch(t)+np.array([0, 0, s*.56])
            r.put(tube('Gloss', [p, p+np.array([0, .72, 0])], .040, '#a2243a', 8)); r.put(bud(.15).move(*(p+np.array([0, .71, 0]))))
    # A moored boat with a lamp.
    boat = grid('Wood', lambda u, v: ((v*2-1)*1.5, .30*abs(v*2-1)**3+(.34*abs(u*2-1)**2.2), (u*2-1)*.42*max(.02, 1-abs(v*2-1)**2.6)), 10, 22, lambda v: mix('#2b1420', '#6a3340', ease(0, .5, v[:, 1])))
    boat += tube('Gloss', [(-1.5*c, .30*abs(c)**3+.36, .42*max(.02, 1-abs(c)**2.6)) for c in np.linspace(-1, 1, 22)], .022, '#a2243a', 6)+tube('Gloss', [(-1.5*c, .30*abs(c)**3+.36, -.42*max(.02, 1-abs(c)**2.6)) for c in np.linspace(-1, 1, 22)], .022, '#a2243a', 6)
    boat += box('Wood', .26, .03, .70, '#5a2a34', .008).move(.4, .24, 0)+box('Wood', .26, .03, .70, '#5a2a34', .008).move(-.5, .24, 0)+tube('Iron', smooth_path([(1.1, .30, 0), (1.12, .95, 0), (.92, 1.12, 0), (.78, 1.02, 0)], 10), .016, '#1c1626', 6)
    boat += lathe('Glow', [(.05, -.12), (.105, -.05), (.115, .03), (.08, .12)], '#ffae52', 14).move(.78, .87, 0)
    r.put(boat.turn(y=.55).move(-6.6, WATER+.02, 5.6))
    gate(r)
    r.write('moon_court.glb', reach=.9)
    return lamps


def sky_lantern():
    r = Room('SkyLantern')
    s = lathe('Glow', [(.115, 0), (.150, .10), (.172, .24), (.165, .38), (.110, .48), (0, .52)], ['#ffd27a', '#ffb04a', '#ff8a30', '#f26a22', '#c8481c', '#a03418'], 14, flutes=7, depth=.07, cap=False)
    s += ring('Iron', .115, .008, '#5a2010', 18, 5)+lathe('Glow', [(.02, .0), (.045, .05), (0, .13)], '#fff2c4', 8)
    r.put(s)
    r.write('sky_lantern.glb', bake=False)


if __name__ == '__main__':
    lamps = court(); sky_lantern()
    print('lamps', [tuple(round(c, 2) for c in l) for l in lamps])
