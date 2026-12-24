# The Green Room: part Viennese coffeehouse, part apothecary, part jungle.
from kit import *

OAK, MAHOGANY, BRASS, LACQUER = '#8a5426', '#5a2614', '#d79a38', '#0e3b2c'
rng = random.Random(77)


def grainy(a, b, s=1.):
    return lambda v: mix(a, b, .5+.5*np.sin(v[:, 0]*9*s+np.sin(v[:, 1]*31*s)*.7+v[:, 2]*7*s))


def wall(w, h, dado=1.45):
    """A stretch of wall facing +Z, base at y=0: lacquered panels below, paper above, brass between."""
    s = grid('Paper', lambda u, v: ((u-.5)*w, dado+(h-dado)*v, 0), max(2, int(w*2)), 8, '#ffffff')
    s += grid('Gloss', lambda u, v: ((u-.5)*w, dado*v, .02), max(2, int(w*2)), 4, lambda v: mix('#08261c', LACQUER, ease(0, dado, v[:, 1])))
    n = max(1, round(w/1.05)); step = w/n
    for i in range(n):
        x = -w/2+step*(i+.5)
        s += box('Gloss', step-.20, dado-.52, .05, '#12503b', .022).move(x, .28+(dado-.52)/2, .035)
        s += rail('Gilt', [(x-(step-.30)/2, .36, 0), (x-(step-.30)/2, dado-.32, 0), (x+(step-.30)/2, dado-.32, 0), (x+(step-.30)/2, .36, 0)], [(-.010, .055), (0, .072), (.010, .055)], (0, 0, 1), BRASS, True)
    s += box('Gloss', w, .20, .09, '#0a2b20', .02).move(0, .10, .045)
    s += box('Wood', w, .07, .11, MAHOGANY, .02).move(0, dado+.0, .055)+tube('Gilt', [(-w/2, dado+.055, .07), (w/2, dado+.055, .07)], .018, BRASS, 6)
    s += box('Wood', w, .22, .20, MAHOGANY, .04).move(0, h-.11, .10)+tube('Gilt', [(-w/2, h-.26, .13), (w/2, h-.26, .13)], .022, BRASS, 6)
    return s


def mushroom(h, cap, dots=True, glow=False):
    s = lathe('Skin', [(.030*h/.2, 0), (.022*h/.2, h*.4), (.026*h/.2, h*.72)], '#e9d8b4', 10)
    r = h*.44
    s += lathe('Glow' if glow else 'Gloss', [(r*.25, h*.66), (r, h*.66), (r*.98, h*.74), (r*.74, h*.93), (r*.36, h*1.03), (0, h*1.06)], cap, 18)
    if dots:
        for i in range(7):
            a, d = i*2.4, .25+.5*((i*37) % 10)/10
            s += ball('Skin', r*.13, r*.07, r*.13, '#fff2d2', 7, 5).move(r*d*cos(a), h*(1.05-.28*d*d), r*d*sin(a))
    return s


def jar(kind, h, r):
    """Glass, brass lid, and something worth buying inside."""
    s = lathe('Glass', [(r*.86, 0), (r, .03), (r, h*.80), (r*.80, h*.90), (r*.80, h*.95)], '#cfeee0', 18, cap=False)
    s += lathe('Gilt', [(r*.88, h*.93), (r*.90, h*.99), (r*.70, h*1.04), (r*.22, h*1.08), (r*.14, h*1.12), (r*.20, h*1.17), (0, h*1.21)], BRASS, 18)
    s += lathe('Wood', [(r*.98, -.012), (r*1.02, .012), (r*.9, .02)], MAHOGANY, 18)
    if kind == 0:
        for i in range(4):
            s += mushroom(h*rng.uniform(.34, .60), rng.choice(['#c81f2c', '#d9502a', '#9b2fd0']), True).turn(x=rng.uniform(-.25, .25), z=rng.uniform(-.25, .25)).move(r*.42*cos(i*1.7), .03, r*.42*sin(i*1.7))
    elif kind == 1:
        for i in range(16):
            s += leaf('Leaf', h*rng.uniform(.35, .7), r*.24, rng.choice(['#3c8f3a', '#6fb33a', '#2c6b3c']), .5, .3, 3).turn(x=-rng.uniform(.6, 1.4), y=i*2.4).move(0, .04, 0)
    elif kind == 2:
        tone = rng.choice(['#28e08a', '#ff8f1f', '#e03a8c', '#36b8ff', '#a6f03c'])
        s += lathe('Glow', [(r*.84, .03), (r*.93, .06), (r*.93, h*.58), (r*.5, h*.60), (0, h*.60)], tone, 16)
    elif kind == 3:
        tone = rng.choice(['#8c3cff', '#ff4fa8', '#3ad6e8'])
        for i in range(5):
            s += crystal('Crystal', h*rng.uniform(.30, .62), r*.24, tone, tone, 6, rng.randrange(999)).turn(x=rng.uniform(0, .4), y=i*1.3).move(r*.35*cos(i*1.3), .02, r*.35*sin(i*1.3))
    else:
        for i in range(22):
            y = .07+.10*(i//6)
            a = i*2.4
            s += ball('Gloss', r*.24, r*.24, r*.24, rng.choice(['#ff5a6e', '#ffc23c', '#5ad1a8', '#8f7bff', '#fff0d8']), 9, 6).move(r*.60*cos(a)*rng.uniform(.4, 1), min(y, h*.66), r*.60*sin(a)*rng.uniform(.4, 1))
    return s


def bottle(tone, h, r):
    s = lathe('Glass', [(r, 0), (r*1.02, .02), (r, h*.56), (r*.30, h*.74), (r*.28, h*.96), (r*.36, h)], '#d9f3e6', 14, cap=False)
    s += lathe('Glow', [(r*.9, .01), (r*.92, h*.42), (0, h*.43)], tone, 14)+lathe('Wood', [(r*.24, h*.94), (r*.27, h*1.07), (0, h*1.08)], '#b88a52', 10)
    return s


def shelves(w, h, rows, seed):
    """A mahogany bookcase with an arched head, facing +Z."""
    global rng
    rng = random.Random(seed)
    d = .46
    s = box('Wood', w, h, .05, grainy('#2f1209', '#4a2012'), .01).move(0, h/2, .03)
    for x in (-w/2, w/2):
        s += box('Wood', .13, h, d, grainy('#45190c', '#6e3019'), .025).move(x, h/2, d/2)
        s += tube('Gilt', [(x, .34, d+.012), (x, h-.30, d+.012)], .013, BRASS, 6)
    s += box('Wood', w+.30, .20, d+.12, MAHOGANY, .04).move(0, h+.05, d/2)+box('Wood', w+.22, .24, d+.08, MAHOGANY, .03).move(0, .12, d/2)
    s += tube('Gilt', [(-w/2-.12, h-.03, d+.07), (w/2+.12, h-.03, d+.07)], .02, BRASS, 6)
    fan = Shape()
    for i in range(9):
        fan += leaf('Gilt', .40, .075, '#c98d30', .12, .3, 4).turn(x=-pi/2).turn(z=(i-4)*.33)
    s += fan.move(0, h+.13, d/2+.03)
    gap = (h-.42)/rows
    for k in range(rows):
        y = .28+gap*k
        s += box('Wood', w-.10, .055, d-.04, grainy('#4c1d0e', '#7d3a1e'), .012).move(0, y, d/2)
        s += tube('Gilt', [(-w/2+.07, y+.005, d-.005), (w/2-.07, y+.005, d-.005)], .012, BRASS, 5)
        x = -w/2+.22
        while x < w/2-.18:
            r = rng.uniform(.095, .15)
            top = min(gap*.74, rng.uniform(.34, .62))
            if rng.random() < .24:
                for q in range(rng.randint(2, 4)):
                    hh = min(gap*.72, rng.uniform(.34, .52)); ww = rng.uniform(.045, .075)
                    s += box('Cloth', ww, hh, .27, rng.choice(['#7a1f2c', '#1f4d63', '#b07a2a', '#24513a', '#51306b']), .012).move(x+q*.075-.06, y+.03+hh/2, .22)
                x += .32
                continue
            item = bottle(rng.choice(['#ff8f1f', '#33d98c', '#ff4b86', '#45c4ff', '#d9f03c']), top, r*.72) if rng.random() < .30 else jar(rng.randrange(5), top, r)
            s += item.move(x+r*.5, y+.04, .24+rng.uniform(-.03, .05))
            x += r*2+rng.uniform(.07, .14)
    return s


def pot(r, h, tone):
    return lathe('Gloss', [(r*.62, 0), (r*.70, .03), (r*.92, h*.70), (r, h*.86), (r*1.10, h*.88), (r*1.10, h), (r*.92, h), (r*.86, h*.90)], tone, 28)+lathe('Bark', [(r*.88, h*.90), (0, h*.92)], '#1c0f0a', 20)+ring('Gilt', r*.94, .014, BRASS, 28, 6).move(y=h*.70)


def monstera(n, size, seed):
    q = random.Random(seed)
    s = Shape()
    for i in range(n):
        a = i*2.4+q.uniform(-.3, .3)
        lift, out = size*q.uniform(.55, 1.25), size*q.uniform(.25, .62)
        stem = smooth_path([(0, 0, 0), (out*.25*cos(a), lift*.6, out*.25*sin(a)), (out*cos(a), lift, out*sin(a))], 8)
        s += tube('Leaf', stem, np.linspace(.024, .012, 9), '#3f7a34', 5)
        tone = q.uniform(0, 1)
        blade = leaf('Leaf', size*q.uniform(.42, .60), size*.25, lambda v, t=tone: mix('#0f4a2c', '#4fa03f', t*.6+.4*ease(0, size*.4, v[:, 2])), .95, .16, 9, 1.2)
        s += blade.turn(x=q.uniform(-.2, .25)).turn(y=pi/2-a).move(*stem[-1])
    return s


def fern(n, size, seed):
    q = random.Random(seed)
    s = Shape()
    for i in range(n):
        a = i*2.4
        r = size*q.uniform(.7, 1.1)
        path = smooth_path([(0, 0, 0), (r*.35*cos(a), size*.34, r*.35*sin(a)), (r*.8*cos(a), size*.12, r*.8*sin(a)), (r*1.02*cos(a), -size*.34, r*1.02*sin(a))], 11)
        s += tube('Leaf', path, np.linspace(.012, .004, 12), '#4b8a34', 4)
        for k in range(2, 12):
            d = path[k]-path[k-1]; d /= np.linalg.norm(d)
            side = np.cross(d, (0, 1, 0))
            for sgn in (-1, 1):
                s += leaf('Leaf', size*.24*(1-.055*k), size*.036, q.choice(['#2f8a3c', '#57b045', '#226b38']), .5, .2, 2).aim(path[k], side*sgn+d*.45, (0, 1, 0))
    return s


def ivy(path, seed, size=.15):
    q = random.Random(seed)
    p = smooth_path(path, 34)
    s = tube('Leaf', p, .010, '#3a5f28', 4)
    for i in range(1, len(p)):
        for _ in range(2):
            d = np.array([q.uniform(-1, 1), q.uniform(-.9, .1), q.uniform(-.2, 1)])
            s += leaf('Leaf', size*q.uniform(.7, 1.2), size*.38, q.choice(['#1f6b36', '#3f9440', '#79b749', '#155230']), .6, .25, 3).aim(p[i], d, (0, 1, .2))
    return s


def counter(r):
    w, d, h = 3.10, .62, 1.06
    x0, z0 = .75, 1.66
    # Rounded ends, fluted front, brass foot rail and a green marble top.
    def outline(gx, gz):
        pts = []
        a, b = w/2+gx, d/2+gz
        for cx, cz, s in [(a-.24, b-.24, 0), (-a+.24, b-.24, 1), (-a+.05, -b+.05, 2), (a-.05, -b+.05, 3)]:
            q = .24 if s < 2 else .05
            for i in range(9):
                t = (s+i/8)*pi/2
                pts.append((cx+q*cos(t), cz+q*sin(t)))
        return pts
    def slab(finish, gx, gz, y0, y1, colour, dome=.02):
        return plate(finish, outline(gx, gz), y1-y0-dome, colour, dome, dome).turn(x=-pi/2).size(1, 1, -1).move(0, y0, 0)
    s = slab('Wood', -.06, -.06, .16, h-.08, grainy('#4a1c0d', '#77341a'))
    s += slab('Wood', 0, 0, 0, .17, '#2c1008')+slab('Wood', .02, .02, h-.16, h-.06, MAHOGANY)
    s += slab('Gloss', .07, .07, h-.06, h+.015, lambda v: mix('#0c4a37', '#2f8a68', .5+.5*np.sin(v[:, 0]*6+2*np.sin(v[:, 2]*9))), .015)
    s += tube('Gilt', [(x, h-.062, z) for x, z in outline(.075, .075)], .016, BRASS, 6, True)+tube('Gilt', [(x, .175, z) for x, z in outline(.0, .0)], .014, BRASS, 6, True)
    for i in range(9):
        x = -1.24+.31*i
        s += box('Wood', .25, .60, .03, grainy('#5d2612', '#8c4322'), .012).move(x, .53, d/2-.045)
        s += rail('Gilt', [(x-.085, .30, 0), (x-.085, .70, 0)]+[(x-.085*cos(pi*k/8), .70+.085*sin(pi*k/8), 0) for k in range(1, 8)]+[(x+.085, .70, 0), (x+.085, .30, 0)], [(-.007, d/2-.03), (0, d/2-.016), (.007, d/2-.03)], (0, 0, 1), BRASS, True)
    s += tube('Gilt', [(-w/2-.02, .20, d/2+.12), (w/2+.02, .20, d/2+.12)], .024, BRASS, 8)
    for x in (-1.3, 0, 1.3):
        s += tube('Gilt', [(x, .20, d/2+.12), (x, .20, d/2-.02)], .018, BRASS, 6)
    top = h+.015
    # A brass balance, a bell and a jar of sweets.
    scale = lathe('Gilt', [(.13, 0), (.13, .02), (.04, .05), (.022, .10), (.022, .42), (.035, .44), (0, .48)], BRASS, 18)
    scale += tube('Gilt', smooth_path([(-.25, .41, 0), (-.1, .45, 0), (.1, .43, 0), (.25, .37, 0)], 12), .012, BRASS, 6)
    for x, y in ((-.25, .41), (.25, .37)):
        scale += lathe('Gilt', [(.02, -.012), (.085, .0), (.115, .03), (.11, .03), (.07, .006)], '#f0c465', 20).move(x, y-.27, 0)
        for k in range(3):
            a = tau*k/3+.5
            scale += tube('Gilt', [(x, y, 0), (x+.105*cos(a), y-.24, .105*sin(a))], .0035, BRASS, 4)
    s += scale.size(1.05).turn(y=.25).move(1.02, top, -.02)
    s += (lathe('Gilt', [(.075, 0), (.08, .012), (.03, .016)], MAHOGANY, 18)+lathe('Gilt', [(.066, .02), (.062, .045), (.035, .068), (0, .074)], '#f0c465', 20)+ball('Gilt', .010, .012, .010, BRASS, 8, 6).move(y=.082)).move(-.14, top, .16)
    global rng
    rng = random.Random(5)
    s += jar(4, .40, .125).move(1.36, top, .02)
    # The tray where the chosen thing is shown.
    s += (lathe('Gilt', [(.20, 0), (.21, .02), (.05, .045), (.04, .10), (.19, .125), (.235, .15), (.225, .152), (.17, .135)], BRASS, 36)+ring('Gilt', .23, .010, '#f0c465', 40, 6).move(y=.150)).move(-1.03, top, .04)
    r.put(s.move(x0, 0, z0))


def lamp(tone='#0f7a4e'):
    """A banker's green pendant."""
    s = tube('Gilt', [(0, .30, 0), (0, 2.4, 0)], .010, BRASS, 5)
    s += lathe('Gilt', [(.02, .34), (.05, .30), (.055, .22), (.09, .19)], BRASS, 18)
    s += lathe('Shade', [(.09, .20), (.17, .165), (.27, .07), (.31, -.035), (.318, -.05)], tone, 32, cap=False)
    s += ring('Gilt', .318, .010, BRASS, 36, 6).move(y=-.05)+ball('Glow', .075, .085, .075, '#ffc873', 14, 10).move(y=.03)
    return s


def window(r):
    """Backlit stained glass: a sun coming up behind leaves."""
    w = 1.62
    foot, spring = 1.62, 2.55
    s = grid('Stained', lambda u, v: ((u*2-1)*w, foot+(spring-foot+sqrt(max(0, 1-(u*2-1)**2))*w)*v, .0), 24, 18, '#ffffff')
    pts = [(-w, foot, 0), (-w, spring, 0)]+[(-w*cos(pi*i/40), spring+w*sin(pi*i/40), 0) for i in range(1, 40)]+[(w, spring, 0), (w, foot, 0)]
    s += rail('Wood', pts, [(-.05, .0), (-.05, .08), (.0, .14), (.10, .15), (.18, .10), (.20, .0)], (0, 0, 1), '#5a2614', True)
    s += rail('Gilt', pts, [(-.055, .075), (-.045, .10), (-.02, .125)], (0, 0, 1), BRASS, True)
    r.put(s.move(.64, 0, -2.34))


def keeper(r):
    skin, deep = '#b26a3e', '#8a4a2a'
    r.node('Keeper', (.64, 0, 1.02))
    r.node('Head', (0, 2.04, .08), 'Keeper')
    b = Shape()
    # Hoodie, shoulders and an apron.
    b += lathe('Cloth', [(.46, .70), (.54, .95), (.57, 1.18), (.50, 1.36), (.34, 1.50), (.22, 1.56)], ['#43245a', '#5c3478', '#6b3f8a', '#6b3f8a', '#5c3478', '#4d2b66'], 32).size(1.12, 1, .74)
    b += ball('Cloth', .36, .19, .30, '#54306e', 24, 10).move(0, 1.52, -.10)+ring('Cloth', .235, .075, '#7a4b9c', 32, 10).size(1.1, 1.1, .95).turn(x=.18).move(0, 1.50, .03)
    b += grid('Cloth', lambda u, v: ((u*2-1)*(.33-.06*v), .72+.60*v, .405+.035*cos((u*2-1)*1.4)-.05*v*v), 10, 8, '#1d5a3f')
    for x in (-.24, .24):
        b += tube('Cloth', smooth_path([(x, 1.30, .37), (x*.95, 1.46, .24), (x*.7, 1.55, .02)], 8), .022, '#1d5a3f', 6)
    for i in range(7):
        k = i-3
        b += leaf('Gilt', .155-.022*abs(k), .024, '#e6b04a', .05, .3, 4).turn(x=-pi/2).turn(z=-k*.46).move(0, 1.03, .455)
    for x in (-.055, .055):
        b += tube('Skin', smooth_path([(x, 1.47, .25), (x*1.2, 1.40, .37), (x*1.3, 1.28, .425)], 8), .011, '#f1e3c8', 5)+ball('Gilt', .016, .022, .016, BRASS, 8, 6).move(x*1.3, 1.265, .43)
    for sgn in (-1, 1):
        arm = smooth_path([(sgn*.50, 1.36, .0), (sgn*.76, 1.17, .16), (sgn*.70, 1.14, .47), (sgn*.40, 1.17, .66)], 16)
        b += tube('Cloth', arm, np.linspace(.185, .125, 17), '#6b3f8a', 14)+ring('Cloth', .105, .034, '#7a4b9c', 20, 8).turn(z=pi/2).turn(y=sgn*.60).move(sgn*.42, 1.17, .645)
        palm = ball('Skin', .105, .062, .092, skin, 16, 10).move(sgn*.285, 1.145, .71)
        for k in range(4):
            a = sgn*.285-sgn*(.085)
            palm += tube('Skin', smooth_path([(sgn*.25, 1.15, .665+.035*k), (a-sgn*.05, 1.168-.006*abs(k-1.5), .675+.036*k), (a-sgn*(.115-.012*abs(k-1.5)), 1.115, .685+.037*k)], 7), [.029, .029, .028, .027, .026, .024, .021, .012], skin, 8)
        palm += tube('Skin', smooth_path([(sgn*.27, 1.16, .67), (sgn*.22, 1.185, .60), (sgn*.15, 1.16, .585)], 6), [.032, .032, .030, .028, .024, .019, .010], skin, 8)
        if sgn > 0:
            palm += ring('Gilt', .030, .008, '#f0c465', 14, 6).turn(z=pi/2).move(.165, 1.160, .711)
        b += palm
    r.put(b, 'Keeper')
    h = Shape()
    # A broad face with soft cheeks and a proper nose.
    h += ball('Skin', .60, .62, .52, lambda v: mix(deep, skin, ease(-.62, -.05, v[:, 1])), 40, 26)
    h += ball('Skin', .46, .27, .40, skin, 28, 14).move(0, -.33, .10)
    for sgn in (-1, 1):
        h += ball('Skin', .19, .15, .14, '#c4764a', 18, 12).move(sgn*.31, -.12, .385)
        h += ball('Skin', .09, .15, .10, skin, 14, 10).turn(z=-sgn*.2).move(sgn*.60, .0, .02)+ball('Skin', .05, .085, .05, deep, 10, 8).move(sgn*.635, .0, .055)
        h += ring('Gilt', .042, .010, '#f0c465', 18, 6).turn(x=pi/2).move(sgn*.625, -.165, .06)
        h += tube('Bark', smooth_path([(sgn*.10, .255, .50), (sgn*.25, .30, .485), (sgn*.41, .225, .41)], 9), [.020, .036, .044, .047, .046, .042, .035, .027, .018, .006], '#2a130c', 8)
        # Moustache: one full curve per side, tips turned up.
        h += tube('Bark', smooth_path([(sgn*.01, -.205, .56), (sgn*.12, -.245, .565), (sgn*.27, -.275, .50), (sgn*.40, -.20, .42), (sgn*.445, -.10, .385)], 14), [.050, .064, .070, .071, .069, .065, .059, .052, .044, .036, .028, .021, .014, .009, .003], '#38190e', 10)
        for i in range(9):
            y = .22-.105*i
            h += ball('Bark', .115-.004*i, .10, .115-.004*i, mix('#22100c', '#45230f', (i*37 % 10)/10), 12, 8).move(sgn*(.55+.045*sin(i*1.9)), y, -.10+.07*cos(i*2.3))
            h += ball('Bark', .10, .09, .10, '#2c150d', 10, 8).move(sgn*(.44+.05*sin(i)), y-.05, -.30)
    h += ball('Skin', .105, .13, .11, '#c0714a', 18, 12).move(0, -.02, .545)+ball('Skin', .135, .095, .12, '#c97a52', 20, 12).move(0, -.105, .575)
    for sgn in (-1, 1):
        h += ball('Skin', .062, .055, .07, '#bd6f47', 12, 8).move(sgn*.105, -.115, .535)
    h += ball('Bark', .13, .065, .06, '#2c150d', 14, 8).move(0, -.545, .40)
    h += tube('Bark', smooth_path([(-.15, -.355, .505), (0, -.385, .525), (.16, -.335, .505)], 8), [.004, .012, .016, .017, .017, .016, .015, .011, .004], '#3a0f12', 7)
    # A knitted hat with a rolled cuff.
    knit = lambda v: mix('#1b5c37', '#3c9a58', .5+.5*np.sin(v[:, 1]*70))
    h += lathe('Cloth', [(.635, .24), (.655, .36), (.63, .52), (.54, .70), (.38, .83), (.17, .905), (0, .92)], knit, 80, flutes=40, depth=.035).size(1, 1, .90).turn(x=-.09)
    h += lathe('Cloth', [(.60, .19), (.68, .20), (.705, .27), (.70, .37), (.66, .42), (.60, .42)], lambda v: mix('#5f9a35', '#8fc748', ease(.19, .40, v[:, 1])), 80, flutes=40, depth=.04, cap=False).size(1, 1, .90).turn(x=-.09)
    h += (lathe('Gilt', [(.105, 0), (.11, .012), (.095, .024), (0, .026)], BRASS, 28).turn(x=pi/2)+group(leaf('Gloss', .088-.012*abs(i-3), .013, '#145a34', .04, .3, 3).turn(x=-pi/2).turn(z=-(i-3)*.46) for i in range(7)).move(0, -.03, .034)).turn(x=-.16).move(0, .315, .655)
    # The smoke.
    h += tube('Skin', [(.185, -.345, .50), (.30, -.365, .62), (.41, -.38, .735)], [.016, .021, .026], '#f6ecd6', 10)+ball('Glow', .026, .026, .026, '#ff5a1c', 10, 8).move(.415, -.381, .742)
    r.put(h, 'Head')


def green_room():
    r = Room('GreenRoom')
    X, Z0, Z1, H = 5.8, -2.45, 10.0, 5.1
    r.put(wall(2*X, H).move(0, 0, Z0))
    depth = Z1-Z0
    for sgn in (-1, 1):
        r.put(wall(depth, H).turn(y=-sgn*pi/2).move(sgn*X, 0, (Z0+Z1)/2))
    r.put(wall(2*X, H).turn(y=pi).move(0, 0, Z1))
    # Ceiling with beams and a lantern skylight.
    r.put(grid('Wood', lambda u, v: ((u*2-1)*X, H, Z0+depth*v), 12, 14, '#1b0d08').flip())
    for i in range(7):
        r.put(box('Wood', 2*X, .24, .24, grainy('#34150b', '#5b2814'), .03).move(0, H-.12, Z0+1.0+1.75*i))
    window(r)
    r.put(shelves(2.05, 4.0, 4, 11).move(-2.55, 0, Z0+.05)); r.put(shelves(2.05, 4.0, 4, 12).move(3.75, 0, Z0+.05)); r.put(shelves(1.55, 4.0, 4, 13).move(-4.70, 0, Z0+.05))
    counter(r)
    keeper(r)
    for x, y in ((-.62, 3.02), (2.02, 3.02), (-3.4, 3.3), (4.4, 3.3)):
        r.put(lamp().move(x, y, 1.72 if abs(x) < 3 else 4.6))
    # Left: a velvet booth under plants. Right: a wall of small drawers and a glowing terrarium.
    for z in (3.0, 6.6):
        r.put(shelves(1.9, 3.9, 4, int(z*10)).turn(y=pi/2).move(-X+.05, 0, z))
    sofa = box('Cloth', 2.3, .34, .86, '#7a2442', .10).move(0, .42, .50)+box('Cloth', 2.3, .72, .26, '#6a1c38', .10).move(0, .92, .16)
    for x in (-1.12, 1.12):
        sofa += lathe('Cloth', [(.17, 0), (.17, .84)], '#7a2442', 20).turn(x=pi/2).move(x, .70, .10)+box('Cloth', .30, .42, .82, '#6a1c38', .06).move(x, .44, .50)
        for z in (.18, .82):
            sofa += lathe('Gilt', [(.035, .22), (.05, .16), (.025, .0)], BRASS, 12).move(x, 0, z)
    for i in range(7):
        for k in range(2):
            sofa += ball('Gilt', .018, .018, .012, BRASS, 8, 6).move(-.90+.30*i, .82+.24*k, .30)
    r.put(sofa.turn(y=pi/2).move(-X+.10, 0, 4.85))
    table = lathe('Gloss', [(.46, .70), (.48, .715), (.48, .735), (0, .74)], '#e7dcc6', 40)+lathe('Iron', [(.26, 0), (.26, .025), (.05, .06), (.03, .12), (.03, .66), (.09, .70)], '#20242a', 20)+ring('Gilt', .48, .014, BRASS, 40, 6).move(y=.72)
    table += lathe('Gloss', [(.035, .74), (.055, .76), (.062, .83), (.055, .83), (.045, .77)], '#f4ead6', 18).move(.12, 0, .06)+lathe('Gloss', [(.09, .74), (.10, .752), (.03, .746)], '#f4ead6', 20).move(.12, 0, .06)
    r.put(table.move(-3.95, 0, 4.85))
    chair = Shape()
    chair += lathe('Wood', [(.23, .46), (.25, .47), (.25, .50), (.21, .51)], '#7a3a1a', 28)
    for a in (.6, 2.5, 3.8, 5.6):
        chair += tube('Wood', smooth_path([(.19*cos(a), .47, .19*sin(a)), (.22*cos(a), .24, .22*sin(a)), (.27*cos(a), 0, .27*sin(a))], 6), .017, '#5a2614', 7)
    chair += tube('Wood', smooth_path([(-.20, .48, -.12), (-.23, .78, -.19), (-.14, 1.0, -.22), (0, 1.06, -.23), (.14, 1.0, -.22), (.23, .78, -.19), (.20, .48, -.12)], 26), .017, '#5a2614', 7)
    chair += tube('Wood', smooth_path([(-.10, .48, -.16), (-.12, .74, -.20), (0, .90, -.22), (.12, .74, -.20), (.10, .48, -.16)], 18), .013, '#6e3019', 6)
    r.put(chair.turn(y=-1.9).move(-3.25, 0, 5.3)); r.put(chair.turn(y=-.6).move(-3.5, 0, 4.0))
    chest = box('Wood', 3.4, 2.3, .55, grainy('#40180b', '#6e3019'), .03).move(0, 1.15, .28)+box('Wood', 3.6, .10, .68, MAHOGANY, .03).move(0, 2.34, .30)
    for i in range(8):
        for k in range(6):
            x, y = -1.47+.42*i, .28+.36*k
            chest += box('Wood', .38, .32, .04, grainy('#55210f', '#8a4422', 1+.1*((i*7+k*3) % 5)), .012).move(x, y, .565)+ball('Gilt', .024, .024, .022, BRASS, 8, 6).move(x, y-.03, .60)+box('Skin', .15, .055, .01, '#efe0bf', .004).move(x, y+.075, .588)
    r.put(chest.turn(y=-pi/2).move(X-.05, 0, 3.6))
    dome = lathe('Glass', [(.55, 0), (.56, .55), (.50, .82), (.32, 1.03), (.10, 1.12), (0, 1.13)], '#cfeee0', 32)+lathe('Wood', [(.62, -.07), (.64, 0), (.55, .01)], MAHOGANY, 32)+lathe('Bark', [(.53, .01), (.4, .11), (0, .16)], '#1c1a0f', 24)
    q = random.Random(8)
    for i in range(13):
        a, d = i*2.4, .10+.36*sqrt(i/13)
        dome += mushroom(q.uniform(.24, .58), q.choice(['#37f0c0', '#8a5bff', '#3fb8ff', '#ff6ad0']), False, True).turn(x=q.uniform(-.2, .2), z=q.uniform(-.2, .2)).move(d*cos(a), .10, d*sin(a))
    r.put(dome.turn(y=1).move(X-.40, 2.46, 3.0))
    for z in (4.15, 4.75):
        r.put(jar(int(z*3) % 5, .5, .16).move(X-.38, 2.40, z))
    # Plants in every corner and trailing from the beams.
    for i, (x, z, s) in enumerate([(-5.0, .2, 1.15), (5.0, .3, 1.3), (-5.0, 9.2, 1.4), (5.0, 9.2, 1.4), (5.05, 6.7, 1.1)]):
        r.put((pot(.36*s, .52*s, ['#c5602e', '#1f6f8a', '#d8b45a'][i % 3])+monstera(13, 1.35*s, i).move(y=.46*s)).move(x, 0, z))
    for i, (x, y, z) in enumerate([(-2.0, 4.0, 1.2), (3.15, 4.0, 1.0), (-1.2, 4.1, 5.0), (2.4, 4.1, 5.6), (0, 4.1, 8.2)]):
        basket = lathe('Gilt', [(.05, -.20), (.18, -.13), (.24, .0), (.25, .03), (.22, .03)], BRASS, 20)
        for k in range(3):
            a = tau*k/3
            basket += tube('Gilt', [(.235*cos(a), .02, .235*sin(a)), (0, 1.0, 0)], .006, BRASS, 4)
        r.put((basket+fern(17, .62, i+20).move(y=.02)).move(x, y, z))
    for i, (x, z, a) in enumerate([(-1.28, -2.1, .3), (2.56, -2.1, -.3), (-5.6, 1.7, .5), (5.6, 1.4, -.5), (-4.0, 9.8, .3), (4.0, 9.8, -.3)]):
        for k in range(3):
            r.put(ivy([(x+.16*k*a, 4.85, z+.04*k), (x+a*.5+.1*k, 4.0-.3*k, z+.12), (x+a*.2, 3.0-.45*k, z+.10+.03*k), (x+a*.7, 2.25-.5*k, z+.12)], i*7+k))
    # Fairy lights looped between the beams.
    for z, sag in ((.75, .42), (4.0, .5), (7.2, .5)):
        for x0 in (-5.6, -1.85, 1.9):
            pts = [(x0+3.72*t, 4.72-sag*4*t*(1-t), z) for t in np.linspace(0, 1, 13)]
            r.put(tube('Iron', pts, .007, '#20140c', 4))
            for p in pts[1:-1]:
                r.put(ball('Glow', .038, .05, .038, '#ffc05a', 10, 8).move(p[0], p[1]-.055, p[2]))
    # The way in, behind the player.
    door = Shape()
    for sgn in (-1, 1):
        door += box('Wood', 1.02, .95, .10, grainy('#45190c', '#74341b'), .02).move(sgn*.52, .50, .08)
        door += grid('Night', lambda u, v, s=sgn: (s*.52+(u-.5)*.80, 1.05+1.75*v, .06), 4, 6, '#ffffff')
        for x, y, w, h in [(sgn*.08, 1.92, .10, 1.90), (sgn*.97, 1.92, .10, 1.90), (sgn*.52, 2.84, .98, .10), (sgn*.52, 1.0, .98, .10), (sgn*.52, 1.92, .035, 1.75), (sgn*.52, 1.92, .86, .035)]:
            door += box('Wood', w, h, .10, MAHOGANY, .015).move(x, y, .08)
        door += tube('Gilt', [(sgn*.12, 1.25, .16), (sgn*.12, 1.75, .16)], .018, BRASS, 7)
        door += grid('Night', lambda u, v, s=sgn: (s*2.75+(u-.5)*2.0, 1.60+1.9*v, .04), 6, 6, '#ffffff')
        for x, y, w, h in [(sgn*1.72, 2.55, .12, 2.1), (sgn*3.78, 2.55, .12, 2.1), (sgn*2.75, 3.55, 2.2, .12), (sgn*2.75, 1.55, 2.3, .16), (sgn*2.75, 2.55, .05, 1.95), (sgn*2.75, 2.9, 2.0, .05)]:
            door += box('Wood', w, h, .16, MAHOGANY, .02).move(x, y, .08)
    door += grid('Night', lambda u, v: ((u*2-1)*1.0*(1 if v < .01 else 1)*sqrt(max(0, 1-v*v)), 2.98+.95*v, .06), 14, 8, '#ffffff')
    door += rail('Wood', [(-1.05*cos(pi*i/24), 2.94+1.0*sin(pi*i/24), 0) for i in range(25)], [(-.04, 0), (-.04, .12), (.10, .16), (.14, 0)], (0, 0, 1), MAHOGANY)
    r.put(door.turn(y=pi).move(0, 0, Z1))
    r.write('green_room.glb', reach=1.0, no_bake=('Glow', 'Glass', 'Shade', 'Stained', 'Night'))


if __name__ == '__main__':
    green_room()
