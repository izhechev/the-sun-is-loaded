# The Green Room: part coffeehouse, part apothecary, part jungle, and all of it soft. The man behind the counter is in here too.
from toy import *

MINT, GREEN, PINE, CREAM, ORANGE, WOOD, DWOOD, GOLD = '#a4efbc', '#35b870', '#167a4c', '#fff0d2', '#ff9a4c', '#d9823e', '#a4542a', '#ffc23c'
RED, PINK, VIOLET, BLUE = '#f0405a', '#ff86b8', '#a06cf0', '#4ab4ff'
rng = random.Random(77)


def wall(w, h, dado=1.45):
    """A stretch of wall facing +Z, base at y=0: fat green cushions below, mint with round leaves above."""
    o = grid('Cloth', lambda u, v: ((u-.5)*w, h*v, 0), 4, 6, lambda v: mix('#6fd89c', MINT, ease(dado, h, v[:, 1])))
    n = max(1, round(w/1.25)); step = w/n
    for i in range(n):
        o += bun('Gloss', step*.97, dado-.24, .30, GREEN if i % 2 else '#2aa464', .9, 6, .16).move(-w/2+step*(i+.5), .20+(dado-.24)/2, .02)
    o += sausage('Wood', [(-w/2, .12, .08), (w/2, .12, .08)], .15, WOOD, 10)+sausage('Wood', [(-w/2, dado+.08, .10), (w/2, dado+.08, .10)], .13, WOOD, 10)+sausage('Wood', [(-w/2, h-.16, .10), (w/2, h-.16, .10)], .22, WOOD, 10)
    m = max(2, int(w/1.30))
    for i in range(m):
        for k in range(3):
            x, y = -w/2+w*(i+.5+(.25 if k % 2 else -.25))/m, dado+.62+.86*k
            for s in (-1, 0, 1):
                o += ball('Cloth', .072, .175-.02*abs(s), .035, '#5cc88c' if (i+k) % 2 else '#7cdca4', 9, 5).move(0, .15, 0).turn(z=s*.72).move(x, y, .015)
    return o


def mushroom(h, cap, glow=False):
    r = h*.46
    o = turned_('Skin', [(h*.17, 0), (h*.12, h*.35), (h*.14, h*.72)], CREAM, 12, 10)
    o += turned_('Glow' if glow else 'Gloss', [(0, h*.62), (r*.86, h*.60), (r, h*.70), (r*.74, h*.96), (0, h*1.10)], cap, 18, 16)
    for i in range(5):
        a, d = i*2.4, .52 if i else 0
        o += ball('Skin', r*.18, r*.11, r*.18, '#ffffff', 8, 5).move(r*d*cos(a), h*(1.08-.42*d*d), r*d*sin(a))
    return o


def jar(kind, h, r, q):
    """A round jar with a cork, and something worth buying inside."""
    o = turned_('Glass', [(r*.55, 0), (r*.98, h*.16), (r*1.0, h*.50), (r*.70, h*.78), (r*.62, h*.86)], '#d8fff0', 18, 18)
    o += pill('Wood', r*.60, h*.24, '#e8a868', 14).move(0, h*.80, 0)+ring('Gloss', r*.66, r*.11, GREEN, 18, 7).move(0, h*.84, 0)
    tones = ('#ff5a78', '#ffc23c', '#5ae0a8', '#a07cff', '#ff9a4c', '#5ac8ff')
    if kind == 0:
        for i in range(3):
            o += mushroom(h*q.uniform(.42, .58), q.choice(('#f0405a', '#ff8a3c', '#a05cf0'))).turn(z=(i-1)*.25).move(r*.42*(i-1), .03, r*.2*(i % 2))
    elif kind == 1:
        t = q.choice(tones)
        o += turned_('Glow', [(0, .02), (r*.52, .02), (r*.90, h*.18), (r*.92, h*.46), (0, h*.50)], t, 18, 14)
    else:
        for i in range(13):
            a, d, y = i*2.4, .60*sqrt(((i*5) % 7+.5)/7), .06+(i//5)*r*.44
            o += ball('Gloss', r*.27, r*.27, r*.27, tones[(i+kind) % 6], 9, 6).move(r*d*cos(a), min(h*.60, y+r*.18), r*d*sin(a))
    return o


def shelves(w, h, rows, seed):
    """A fat bookcase, facing +Z."""
    q = random.Random(seed)
    d = .48
    o = bun('Wood', w, h, .16, DWOOD, .4).move(0, h/2, .04)
    for x in (-w/2, w/2):
        o += pill('Wood', .13, h+.10, WOOD, 14).size(1, 1, 1.9).move(x, 0, d/2)
    o += bun('Wood', w+.46, .30, d+.18, WOOD, .9).move(0, h+.06, d/2)+bun('Wood', w+.38, .30, d+.14, WOOD, .9).move(0, .12, d/2)
    for i in range(5):
        o += ball('Leaf', .10, .24, .05, GREEN if i % 2 else '#5cd488', 10, 7).move(0, .20, 0).turn(z=(i-2)*.50).move(0, h+.20, d/2+.12)
    gap = (h-.42)/rows
    for k in range(rows):
        y = .26+gap*k
        o += bun('Wood', w-.06, .11, d, '#e8964e', .9).move(0, y, d/2)
        x = -w/2+.32
        while x < w/2-.22:
            if q.random() < .26:
                for j in range(3):
                    hh = min(gap*.66, q.uniform(.36, .50))
                    o += bun('Cloth', .125, hh, .28, (RED, BLUE, GOLD, VIOLET, GREEN)[q.randrange(5)], .7, 5).turn(z=-.04*j).move(x+j*.135-.10, y+.06+hh/2, .28)
                x += .48
                continue
            r = q.uniform(.14, .18)
            o += jar(q.randrange(4), min(gap*.78, q.uniform(.46, .62)), r, q).move(x, y+.05, .28)
            x += r*2+q.uniform(.08, .14)
    return o


def leafy(r_, h, tone, n, size, seed):
    """A pot of fat leaves."""
    return pot(r_, h, tone, CREAM, GOLD)+bush(n, size, size*.36, PINE, '#7ee67a', seed, (.15, 1.15), .10).move(0, h*.86, 0)


def basket(seed):
    """It hangs from a beam and its leaves hang from it."""
    o = ball('Gloss', .30, .22, .30, (ORANGE, PINK, BLUE)[seed % 3], 22, 10, -1., .15)+ring('Gloss', .295, .05, CREAM, 28, 8).move(0, .03, 0)
    for k in range(3):
        a = tau*k/3
        o += sausage('Gilt', [(.28*cos(a), .04, .28*sin(a)), (0, 1.0, 0)], .016, GOLD, 5)
    for i in range(9):
        a = i*2.4+seed
        o += fat_leaf('Leaf', .55, .19, .06, two(PINE, '#8ee67c', -.3, .3), 1.9, 6, 7).turn(x=.7).turn(y=a).move(.12*sin(a), .03, .12*cos(a))
    return o


def garland(points, n=22):
    o = Shape()
    for i, p in enumerate(smooth_path(points, n)):
        o += ball('Leaf', .13, .10, .13, two(PINE, '#6fdc78', -.1, .1), 9, 6).move(p[0]+.05*sin(i*2.1), p[1]+.03*cos(i*1.7), p[2]+.05*sin(i*3.1))
        if i % 5 == 2:
            o += flower(.115, (PINK, '#fff8ee', GOLD)[i//5 % 3], ORANGE).turn(x=1.25).move(p[0], p[1], p[2]+.13)
    return o


def counter(r):
    w, d, h = 3.10, .66, 1.06
    o = bun('Wood', w, h-.06, d, two(DWOOD, WOOD, -.5, .5), .75, 10, .04).move(0, h/2-.02, 0)
    for i in range(6):
        x = -1.20+.48*i
        o += bun('Wood', .40, .62, .12, '#f0a05a', .9, 6).move(x, .50, d/2)+ball('Gilt', .055, .055, .045, GOLD, 12, 7).move(x, .50, d/2+.085)
    o += bun('Gloss', w+.26, .17, d+.26, GREEN, .95, 9).move(0, h-.02, 0)+sausage('Gilt', [(-w/2, .16, d/2+.12), (w/2, .16, d/2+.12)], .055, GOLD, 10)
    top = h+.06
    # The tray for the thing you are looking at, a bell and a jar of sweets.
    o += (turned_('Gilt', [(0, 0), (.20, .01), (.07, .06), (.07, .10), (.22, .13), (.27, .17), (0, .16)], GOLD, 32)+ring('Gilt', .265, .026, '#ffe08a', 34, 8).move(0, .165, 0)).move(-1.03, top-.01, .04)
    o += (bun('Wood', .26, .06, .26, DWOOD, .9)+ball('Gilt', .105, .10, .105, GOLD, 20, 8, 0., 1.).move(0, .02, 0)+ball('Gilt', .024, .024, .024, GOLD, 8, 6).move(0, .135, 0)).move(-.10, top+.02, .20)
    o += jar(3, .42, .16, random.Random(5)).move(1.32, top, .04)
    r.put(o.move(.75, 0, 1.66))


def lamp():
    o = sausage('Gilt', [(0, .30, 0), (0, 2.4, 0)], .024, GOLD, 6)+turned_('Gilt', [(0, .40), (.10, .36), (.08, .26), (0, .26)][::-1], GOLD, 16)
    o += ball('Shade', .36, .33, .36, two('#23c47a', '#7ef0b0', 0, .3), 30, 9, 0., 1.).move(0, -.04, 0)+ring('Gilt', .36, .035, GOLD, 34, 8).move(0, -.04, 0)
    return o+ball('Glow', .14, .14, .14, '#ffe0a0', 16, 11).move(0, .0, 0)


def window(r):
    """The sun comes up behind round leaves, in coloured glass."""
    w, foot, spring = 1.62, 1.62, 2.55
    o = grid('Stained', lambda u, v: ((u*2-1)*w, foot+(spring-foot+sqrt(max(0, 1-(u*2-1)**2))*w)*v, .10), 24, 18, '#ffffff')
    pts = [(-w, foot, .14), (-w, (foot+spring)/2, .14)]+[(-w*cos(pi*i/26), spring+w*sin(pi*i/26), .14) for i in range(27)]+[(w, (foot+spring)/2, .14), (w, foot, .14)]
    o += sausage('Wood', pts, .15, ORANGE, 13)+bun('Wood', 2*w+.6, .26, .42, ORANGE, .9).move(0, foot-.04, .20)
    r.put(o.move(.64, 0, -2.34))


def keeper(r):
    skin, blush, hood, hair = '#e8965c', '#ff9a74', '#8a4cc8', '#5a2a1a'
    r.node('Keeper', (.64, 0, 1.02))
    r.node('Head', (0, 2.04, .08), 'Keeper')
    b = turned_('Cloth', [(.50, .62), (.66, .92), (.64, 1.22), (.44, 1.46), (.20, 1.56)], two('#6a34a4', hood, .7, 1.3), 34).size(1.06, 1, .74)
    # A plain hoodie: the hood lies in a fat roll round his neck and meets in front, with two cords.
    b += ball('Cloth', .46, .30, .24, hood, 26, 16).move(0, 1.56, -.30)
    for s in (-1, 1):
        b += sausage('Cloth', smooth_path([(s*.12, 1.66, -.30), (s*.40, 1.60, -.10), (s*.39, 1.50, .16), (s*.20, 1.36, .39), (s*.02, 1.27, .475)], 16), np.interp(np.linspace(0, 1, 17), [0, .5, 1], [.12, .135, .085]), '#a468e0', 14)
        b += ring('Gilt', .032, .012, GOLD, 14, 6).turn(x=1.25).move(s*.150, 1.372, .515)
        b += sausage('Cloth', smooth_path([(s*.150, 1.372, .500), (s*.158, 1.340, .555), (s*.166, 1.270, .580), (s*.166, 1.215, .585)], 10), .021, CREAM, 9, 8)+ball('Cloth', .036, .044, .036, CREAM, 12, 8).move(s*.166, 1.190, .586)
    for s in (-1, 1):
        b += sausage('Cloth', smooth_path([(s*.50, 1.32, .0), (s*.80, 1.16, .16), (s*.74, 1.15, .46), (s*.44, 1.17, .64)], 12), np.linspace(.200, .155, 13), hood, 14)+ring('Cloth', .135, .055, '#a468e0', 22, 9).turn(z=pi/2).turn(y=s*.60).move(s*.43, 1.17, .640)
        palm = ball('Skin', .135, .085, .125, skin, 18, 11).move(s*.285, 1.160, .70)
        for k in range(3):
            palm += sausage('Skin', [(s*.24, 1.165, .665+.055*k), (s*.165, 1.165, .665+.060*k), (s*.115, 1.130, .665+.060*k)], [.046, .044, .040], skin, 9, 6)
        b += palm+sausage('Skin', [(s*.26, 1.18, .63), (s*.20, 1.20, .575), (s*.145, 1.17, .56)], [.048, .044, .038], skin, 9, 6)
    r.put(b, 'Keeper')
    # A big round face with cheeks like apples.
    h = ball('Skin', .62, .60, .52, two('#d07a44', skin, -.6, .0), 40, 26)+ball('Skin', .50, .29, .42, skin, 28, 14).move(0, -.31, .10)
    for s in (-1, 1):
        h += ball('Skin', .205, .165, .15, blush, 20, 12).move(s*.33, -.14, .385)
        h += ball('Skin', .11, .16, .11, skin, 14, 10).move(s*.63, .0, .02)+ring('Gilt', .055, .020, GOLD, 18, 8).turn(x=pi/2).move(s*.655, -.19, .06)
        h += sausage('Bark', [(s*.08, .250, .505), (s*.25, .315, .490), (s*.43, .235, .405)], [.034, .062, .040], hair, 10, 8)
        h += sausage('Bark', smooth_path([(s*.02, -.215, .575), (s*.16, -.275, .575), (s*.33, -.245, .49), (s*.445, -.115, .40)], 12), np.interp(np.linspace(0, 1, 13), [0, .4, 1], [.075, .095, .035]), hair, 12)
        for i in range(6):
            h += ball('Bark', .145, .125, .145, hair if i % 2 else '#73381f', 12, 8).move(s*(.56+.04*sin(i*1.9)), .20-.165*i, -.12+.06*cos(i*2.3))
        h += ball('Bark', .16, .20, .16, hair, 12, 8).move(s*.44, -.30, -.28)
    h += ball('Skin', .155, .125, .150, '#ff9a6a', 22, 14).move(0, -.065, .580)
    h += ball('Bark', .15, .09, .08, hair, 14, 8).move(0, -.545, .40)+sausage('Bark', [(-.13, -.365, .520), (0, -.395, .535), (.14, -.345, .515)], .020, '#7a2430', 8, 8)
    # A fat knitted hat with a rolled cuff.
    h += lathe('Cloth', [(p[0], p[1]) for p in smooth_path([(.62, .24, 0), (.66, .42, 0), (.58, .68, 0), (.36, .86, 0), (.001, .93, 0)], 18)], two('#1f8a4c', '#4cc878', .3, .9), 60, 12, .07, cap=False).size(1, 1, .90).turn(x=-.09)
    h += ring('Cloth', .625, .135, '#b4e84c', 52, 14).size(1, 1.05, .90).turn(x=-.09).move(0, .295, 0)+ball('Cloth', .135, .125, .135, '#b4e84c', 18, 12).move(0, .98, -.08)
    badge = ball('Gilt', .125, .125, .045, GOLD, 26, 9)
    for k in range(-2, 3):
        badge += ball('Gloss', .020, .052-.006*abs(k), .016, PINE, 8, 6).move(0, .050, .040).turn(z=-k*.62)
    h += badge.turn(x=-.16).move(0, .30, .690)
    # The smoke.
    h += sausage('Skin', [(.185, -.345, .52), (.30, -.365, .64), (.41, -.38, .755)], [.024, .030, .036], '#fff4dc', 10)+ball('Glow', .038, .038, .038, '#ff6a2c', 11, 8).move(.415, -.381, .765)
    r.put(h, 'Head')


def green_room():
    r = Room('GreenRoom')
    X, Z0, Z1, H = 5.8, -2.45, 10.0, 5.1
    depth = Z1-Z0
    with coarse(.8):
        r.put(wall(2*X, H).move(0, 0, Z0))
        for s in (-1, 1):
            r.put(wall(depth, H).turn(y=-s*pi/2).move(s*X, 0, (Z0+Z1)/2))
        r.put(wall(2*X, H).turn(y=pi).move(0, 0, Z1))
    r.put(grid('Wood', lambda u, v: ((u*2-1)*X, H, Z0+depth*v), 6, 6, '#b8703c').flip())
    for i in range(7):
        r.put(sausage('Wood', [(-X, H-.16, Z0+1.0+1.75*i), (X, H-.16, Z0+1.0+1.75*i)], .20, WOOD if i % 2 else '#e8964e', 11))
    window(r)
    with coarse(.8):
        r.put(shelves(2.05, 4.0, 4, 11).move(-2.55, 0, Z0+.05)); r.put(shelves(2.05, 4.0, 4, 12).move(3.75, 0, Z0+.05)); r.put(shelves(1.55, 4.0, 4, 13).move(-4.70, 0, Z0+.05))
    counter(r)
    keeper(r)
    for x, y in ((-.62, 3.02), (2.02, 3.02), (-3.4, 3.3), (4.4, 3.3)):
        r.put(lamp().move(x, y, 1.72 if abs(x) < 3 else 4.6))
    # Left: a fat sofa under plants. Right: a wall of small drawers and a dome of glowing mushrooms.
    for z in (3.0, 6.6):
        with coarse(.7):
            r.put(shelves(1.9, 3.9, 4, int(z*10)).turn(y=pi/2).move(-X+.05, 0, z))
    sofa = bun('Cloth', 2.3, .44, .92, PINK, .9, 9, .1).move(0, .44, .52)+bun('Cloth', 2.3, .86, .36, '#ff6aa4', .9, 9, .1).move(0, .92, .16)
    for x in (-1.16, 1.16):
        sofa += bun('Cloth', .42, .66, .96, '#ff6aa4', .95, 8).move(x, .56, .52)
        for z in (.18, .86):
            sofa += pill('Gilt', .065, .22, GOLD, 12).move(x*.9, 0, z)
    for x, t in ((-.55, GOLD), (.50, MINT)):
        sofa += bun('Cloth', .52, .46, .22, t, .95, 7, .2).turn(x=-.3, z=.2*x).move(x, .88, .46)
    r.put(sofa.turn(y=pi/2).move(-X+.10, 0, 4.85))
    table = bun('Gloss', 1.0, .13, 1.0, CREAM, .95, 9).move(0, .72, 0)+turned_('Gloss', [(0, 0), (.30, .02), (.10, .16), (.08, .45), (.20, .68)], GREEN, 22)
    table += turned_('Gloss', [(0, .78), (.06, .78), (.10, .86), (.095, .96), (0, .93)], ORANGE, 18, 16).move(.14, 0, .06)+ring('Gloss', .045, .017, ORANGE, 14, 7).turn(x=pi/2).move(.265, .87, .06)
    r.put(table.move(-3.95, 0, 4.85))
    for x, z, t in ((-3.15, 5.45, BLUE), (-3.45, 3.95, GOLD)):
        o = bun('Cloth', .54, .22, .54, t, .95, 8, .15).move(0, .52, 0)
        for k in range(4):
            a = pi/4+k*pi/2
            o += sausage('Wood', [(.15*cos(a), .46, .15*sin(a)), (.21*cos(a), .03, .21*sin(a))], .042, WOOD, 8)
        r.put(o.move(x, 0, z))
    chest = bun('Wood', 3.5, 2.4, .62, DWOOD, .4).move(0, 1.17, .26)+bun('Wood', 3.8, .24, .82, WOOD, .9).move(0, 2.38, .32)
    for i in range(6):
        for k in range(4):
            x, y = -1.38+.552*i, .40+.52*k
            chest += bun('Wood', .50, .46, .14, ('#f0a05a', '#e88a4a', '#ffb870')[(i*2+k) % 3], .85, 5).move(x, y, .58)+ball('Gilt', .058, .058, .05, GOLD, 10, 7).move(x, y, .68)
    r.put(chest.turn(y=-pi/2).move(X-.05, 0, 3.6))
    dome = ball('Glass', .58, 1.05, .58, '#d8fff0', 30, 10, 0., 1.)+ring('Wood', .60, .085, WOOD, 32, 9)+ball('Leaf', .54, .16, .54, two(PINE, GREEN, 0, .16), 22, 5, 0., 1.)
    q = random.Random(8)
    for i in range(8):
        a, d = i*2.4, .08+.34*sqrt(i/8)
        dome += mushroom(q.uniform(.34, .62), ('#3ff0c4', '#a070ff', '#4cc4ff', '#ff78d4')[i % 4], True).turn(z=q.uniform(-.15, .15)).move(d*cos(a), .08, d*sin(a))
    r.put(dome.move(X-.42, 2.54, 3.0))
    for z in (4.2, 4.85):
        r.put(jar(int(z*3) % 4, .55, .20, q).move(X-.40, 2.49, z))
    for i, (x, z, s) in enumerate([(-4.95, .2, 1.15), (4.95, .3, 1.3), (-4.9, 9.1, 1.4), (4.9, 9.1, 1.4), (5.0, 6.8, 1.1)]):
        r.put(leafy(.40*s, .56*s, (ORANGE, BLUE, PINK)[i % 3], 12, 1.35*s, i).move(x, 0, z))
    for i, (x, y, z) in enumerate([(-2.0, 4.0, 1.2), (3.15, 4.0, 1.0), (-1.2, 4.1, 5.0), (2.4, 4.1, 5.6), (0, 4.1, 8.2)]):
        r.put(basket(i).move(x, y, z))
    r.put(garland([(-1.35, 3.0, -1.95), (-1.2, 4.0, -1.9), (.64, 4.75, -1.9), (2.45, 4.0, -1.9), (2.6, 3.0, -1.95)], 30))
    for s in (-1, 1):
        r.put(garland([(s*5.55, 4.6, .2), (s*5.45, 3.9, 2.0), (s*5.5, 4.6, 4.0), (s*5.45, 3.9, 6.0), (s*5.55, 4.6, 8.0)], 30))
    # Fairy lights looped between the beams.
    for z, sag in ((.75, .42), (4.0, .5), (7.2, .5)):
        for j, x0 in enumerate((-5.6, -1.85, 1.9)):
            pts = [(x0+3.72*t, 4.72-sag*4*t*(1-t), z) for t in np.linspace(0, 1, 9)]
            r.put(sausage('Gloss', pts, .016, PINE, 5))
            for i, p in enumerate(pts[1:-1]):
                r.put(ball('Glow', .075, .095, .075, ('#ffd05a', '#ff8ab8', '#7ae8ff')[(i+j) % 3], 10, 8).move(p[0], p[1]-.10, p[2]))
    # The way in, behind the player.
    door = Shape()
    for s in (-1, 1):
        door += bun('Wood', 1.04, 1.02, .26, ORANGE, .8, 8).move(s*.53, .54, .08)
        door += grid('Night', lambda u, v, s=s: (s*.52+(u-.5)*.86, 1.05+1.85*v, .06), 4, 6, '#ffffff')
        for a, b_ in (((s*.05, 1.05), (s*.05, 2.95)), ((s*1.0, 1.05), (s*1.0, 2.95)), ((s*.05, 1.95), (s*1.0, 1.95)), ((s*.05, 1.06), (s*1.0, 1.06)), ((s*.05, 2.93), (s*1.0, 2.93))):
            door += sausage('Wood', [(*a, .10), (*b_, .10)], .085, ORANGE, 10)
        door += sausage('Gilt', [(s*.16, 1.30, .22), (s*.16, 1.75, .22)], .045, GOLD, 9)
        door += grid('Night', lambda u, v, s=s: (s*2.75+(u-.5)*2.0, 1.60+1.9*v, .05), 6, 6, '#ffffff')
        x0, x1 = s*1.75, s*3.75
        door += tube('Wood', [(x0, 1.6, .10), (x1, 1.6, .10), (x1, 3.5, .10), (x0, 3.5, .10)], .13, ORANGE, 11, True)+sausage('Wood', [((x0+x1)/2, 1.6, .10), ((x0+x1)/2, 3.5, .10)], .07, ORANGE, 9)
        for x, y in ((x0, 1.6), (x1, 1.6), (x0, 3.5), (x1, 3.5)):
            door += ball('Wood', .17, .17, .17, ORANGE, 14, 9).move(x, y, .10)
    door += grid('Night', lambda u, v: ((u*2-1)*sqrt(max(0, 1-v*v)), 2.98+.95*v, .06), 14, 8, '#ffffff')
    door += sausage('Wood', [(-1.05*cos(pi*i/24), 2.94+1.02*sin(pi*i/24), .10) for i in range(25)], .12, ORANGE, 11)
    door += bun('Wood', 2.30, 3.2, .20, DWOOD, .8, 7).move(0, 1.55, -.06)
    r.put(door.turn(y=pi).move(0, 0, Z1-.22))
    r.write('green_room.glb', reach=1.0, samples=32, no_bake=('Glow', 'Glass', 'Shade', 'Stained', 'Night'))


if __name__ == '__main__':
    green_room()
