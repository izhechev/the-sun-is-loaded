# The portal frame with its eight emblems, the horns of the boss's door, and everything you can pick up.
from math import exp
from kit import *

GOLD, DEEP, RED = '#e2a23c', '#a8641c', '#d3182c'


def extrude(points, depth, tone, dome=.03, inset=.02, finish='Gilt'):
    return plate(finish, points, depth, tone, dome, inset)


def frame():
    """An oval ring, 1.52 by 1.79, carved like a sun and set with stones the colour of the place it leads to."""
    r = Room('Portal')
    X, Y = 1.50, 1.77
    n = 96
    def oval(k, t, c, z=0., f='Gilt', m=8):
        return tube(f, [(X*k*cos(tau*i/n), Y*k*sin(tau*i/n), z) for i in range(n)], t, c, m, True)
    s = oval(1.0, .070, GOLD)+oval(1.065, .034, DEEP, .02)+oval(.945, .030, DEEP, .02)
    # A rope twist between the two rims.
    for q in (0, 1):
        s += tube('Gilt', [(X*(1.0+.030*cos(tau*i*30/480+q*pi))*cos(tau*i/480), Y*(1.0+.030*cos(tau*i*30/480+q*pi))*sin(tau*i/480), .055+.028*sin(tau*i*30/480+q*pi)) for i in range(480)], .024, '#f3c465', 5, True)
    m = 36
    for i in range(m):
        a = tau*(i+.5)/m
        x, y = X*1.085*cos(a), Y*1.085*sin(a)
        out = math.atan2(sin(a)/Y, cos(a)/X)
        if abs(a-pi/2) < .20:
            continue
        long = i % 2 == 0
        s += spike('Gilt', .25 if long else .16, .075 if long else .055, .05, GOLD if long else DEEP, 0. if long else .022, 7, 1.).turn(z=out-pi/2).move(x, y, 0)
    for i in range(12):
        a = tau*i/12
        if i == 3:
            continue
        x, y = X*cos(a), Y*sin(a)
        s += (lathe('Gilt', [(.105, 0), (.108, .05), (.080, .080), (.070, .062)], GOLD, 24).turn(x=pi/2)+ball('Glow', .070, .070, .048, '#ffffff', 18, 10).move(0, 0, .075)).move(x, y, .045)
    r.put(s)
    # The medallion at the top holds the emblem of the room beyond.
    top = Y+.02
    r.put((lathe('Gilt', [(.275, -.04), (.285, .05), (.255, .085), (.225, .075), (.220, .055)], GOLD, 44)+ring('Gilt', .275, .020, '#f3c465', 44, 6).move(y=.055)).turn(x=pi/2).move(0, top, .05))
    r.put(lathe('Gloss', [(.222, .055), (0, .056)], '#0b1730', 40).turn(x=pi/2).move(0, top, .05))
    for i in range(9):
        a = pi*(i-.0)/8
        r.put(spike('Gilt', .20 if i % 2 == 0 else .13, .055, .035, GOLD, 0. if i % 2 == 0 else .018, 6, 1.).turn(z=a-pi/2).move(.285*cos(a), top+.285*sin(a), .03))
    arc = lambda cx, cy, q, a0, a1, k: [(cx+q*cos(a0+(a1-a0)*i/k), cy+q*sin(a0+(a1-a0)*i/k)) for i in range(k+1)]
    z = top
    em = {}
    # 1 Glasshouse: an arched window.
    g = Shape()
    for x in (-.115, 0, .115):
        g += tube('Gilt', [(x, -.13, 0), (x, .02+(.09 if x == 0 else 0), 0)], .014, GOLD, 6)
    g += tube('Gilt', [(-.115, -.13, 0)]+[(-.115*cos(pi*i/14), .02+.115*sin(pi*i/14), 0) for i in range(15)]+[(.115, -.13, 0)], .018, GOLD, 7)+tube('Gilt', [(-.13, -.13, 0), (.13, -.13, 0)], .020, GOLD, 7)+tube('Gilt', [(-.115, -.03, 0), (.115, -.03, 0)], .012, GOLD, 6)
    em[1] = g.move(0, .005, .02)
    # 2 Moon Court: a crescent.
    em[2] = extrude(arc(0, 0, .145, .62, tau-.62+.0, 26)+arc(.062, 0, .108, tau-.92, .92, 20), .03, GOLD, .015, .010)
    # 3 Treasure: a sun.
    t = lathe('Gilt', [(.070, 0), (.072, .02), (.04, .04), (0, .045)], GOLD, 24).turn(x=pi/2)
    for i in range(12):
        t += spike('Gilt', .085 if i % 2 == 0 else .060, .030, .02, GOLD, 0., 4).move(0, .078, 0).turn(z=tau*i/12)
    em[3] = t
    # 4 Cursed: a cut crystal between thorns.
    c = Shape()
    pts = [(0, .155), (.075, .05), (.055, -.09), (0, -.145), (-.055, -.09), (-.075, .05)]
    c += extrude(pts, .02, GOLD, .035, .028)
    for k in (-1, 1):
        c += spike('Gilt', .12, .028, .02, DEEP, .0, 5).turn(z=-k*1.0).move(k*.07, -.03, 0)+spike('Gilt', .10, .024, .02, DEEP, .0, 5).turn(z=-k*1.9).move(k*.055, -.07, 0)
    em[4] = c
    # 5 Ember Forge: a flame.
    fl = [(0, .165), (.045, .085), (.030, .045), (.075, .070), (.105, -.020), (.080, -.105), (.0, -.140), (-.080, -.105), (-.105, -.015), (-.070, .055), (-.045, .010), (-.030, .080)]
    em[5] = extrude(fl, .025, GOLD, .020, .014)
    # 6 Green Room: a seven-fingered leaf.
    lf = Shape()
    for i in range(7):
        k = i-3
        lf += leaf('Gilt', .155-.020*abs(k), .024, GOLD, .05, .3, 5).turn(x=-pi/2).turn(z=-k*.47).move(0, -.03, .02)
    em[6] = lf+tube('Gilt', [(0, -.03, .02), (.01, -.14, .02)], .010, GOLD, 6)
    # 7 Sunken Temple: a scallop.
    em[7] = grid('Gilt', lambda u, v: (.150*v*sin(pi*(u-.5)*1.15)*(1+.05*cos(u*pi*13)), -.10+.245*v*cos(pi*(u-.5)*1.15), .030*sin(pi*v*.8)+.010*cos(u*pi*13)*v), 52, 5, GOLD)+box('Gilt', .11, .035, .03, GOLD, .008).move(0, -.105, .01)
    # 8 Boss: a covered sun with slanted eyes.
    b = ring('Gilt', .098, .017, GOLD, 36, 6).turn(x=pi/2)
    for i in range(14):
        b += spike('Gilt', .062 if i % 2 == 0 else .040, .024, .016, GOLD, 0., 4).move(0, .108, 0).turn(z=tau*i/14)
    for k in (-1, 1):
        b += extrude([(k*.012, -.006), (k*.070, .040), (k*.058, -.014)], .018, RED, .010, .006, 'Glow')
    b += extrude([(-.058, -.034), (-.036, -.066), (-.018, -.042), (0, -.074), (.018, -.042), (.036, -.066), (.058, -.034)], .016, GOLD, .008, .005)
    em[8] = b
    for k, shape in em.items():
        r.node('Emblem%d' % k, (0, z, .118)); r.put(shape, 'Emblem%d' % k)
    r.write('portal.glb', bake=True, reach=.25)


def horns():
    """What marks the way to the boss: two horns on the frame and teeth all the way around the opening."""
    r = Room('Horns')
    X, Y = 1.50, 1.77
    bone = lambda v: mix('#efe2c4', '#8a6a48', ease(.55, 1.0, np.hypot(v[:, 0]/X, v[:, 1]/Y)))
    for i in range(34):
        a = tau*(i+.5)/34
        x, y = X*.955*cos(a), Y*.955*sin(a)
        # Long at the top and the bottom, short at the sides, like a mouth.
        length = (.15+.30*abs(sin(a))**1.6)*(1. if i % 2 == 0 else .68)
        inward = math.atan2(-sin(a)/X, -cos(a)/Y)
        w = .062+.050*abs(sin(a))
        pts = [(0, -.04, 0), (0, length*.30, .045), (0, length*.68, .040), (0, length, -.020)]
        r.put(tube('Gloss', smooth_path(pts, 9), w*(1-np.linspace(0, 1, 10)**1.6)+.004, '#ffffff', 9).turn(z=inward-pi/2).move(x, y, .03).tint(lambda v, c: bone(v)))
        r.put(ball('Gloss', w*1.12, w*.8, w*.95, '#7a1420', 10, 7).turn(z=inward-pi/2).move(x, y, .025))
    for s in (-1, 1):
        path = smooth_path([(s*.62, 1.62, .02), (s*.98, 1.98, .06), (s*1.50, 2.24, .10), (s*1.98, 2.16, .22), (s*2.12, 1.80, .36)], 30)
        rad = .175*(1-np.linspace(0, 1, 31)**1.7)+.006
        rad = rad*(1+.07*np.sin(np.linspace(0, 1, 31)*64))
        r.put(tube('Bark', path, rad, lambda v: mix('#2a1a22', '#cbb48c', ease(1.35, 2.10, np.abs(v[:, 0]))), 14))
        r.put(ring('Gilt', .185, .034, GOLD, 26, 7).turn(z=s*-.75).move(s*.80, 1.79, .035))
    r.write('horns.glb', reach=.3)


def heart_outline(s, n=40):
    out = []
    for i in range(n):
        t = tau*i/n
        out.append((s*16*sin(t)**3/17, s*(13*cos(t)-5*cos(2*t)-2*cos(3*t)-cos(4*t)+2.2)/17))
    return out


def pickups():
    r = Room('Pickups')
    # A sun coin: reeded edge, a face with heavy eyelids.
    r.node('Coin')
    c = lathe('Gilt', [(0, -.026), (.140, -.026), (.150, -.034), (.178, -.034), (.186, -.026), (.186, .026), (.178, .034), (.150, .034), (.140, .024), (0, .024)], '#f0b23e', 56, flutes=0).turn(x=pi/2)
    for i in range(56):
        a = tau*i/56
        c += box('Gilt', .010, .010, .050, DEEP, .002).turn(z=a).move(.186*cos(a), .186*sin(a), 0)
    for face in (1, -1):
        f = lathe('Gilt', [(.062, .020), (.064, .030), (.050, .042), (.025, .050), (0, .052)], '#ffd671', 30).turn(x=pi/2)
        for i in range(16):
            f += spike('Gilt', .056 if i % 2 == 0 else .040, .019, .014, '#ffd671', 0. if i % 2 == 0 else .007, 5, 1.).move(0, .070, .024).turn(z=tau*i/16)
        for s in (-1, 1):
            f += tube('Gilt', smooth_path([(s*.010, .012, .050), (s*.024, .020, .049), (s*.040, .010, .044)], 5), .0045, DEEP, 5)
        f += tube('Gilt', smooth_path([(-.022, -.018, .050), (0, -.030, .051), (.022, -.018, .050)], 7), .0045, DEEP, 5)
        c += f if face > 0 else f.turn(y=pi)
    r.put(c, 'Coin')
    # An enamel heart in a gold rim.
    r.node('Heart')
    out = heart_outline(.215, 72)
    def pillow(u, v, side):
        # Swell from the rim to a full, round middle, with a soft valley between the lobes.
        x, y = out[int(round(u*72)) % 72]
        q = sin(v*pi/2)
        px, py = x*q, .022+(y-.022)*q
        z = .112*sqrt(max(0, 1-q**2.3))*(1-.30*exp(-(px/.045)**2)*ease(.02, .16, py))
        return (px, py, side*z)
    for side in (1, -1):
        h = grid('Gloss', lambda u, v: pillow(u, v, side), 72, 14, lambda v: mix('#8f0a1c', '#ee2338', ease(-.02, .10, np.abs(v[:, 2]))), True)
        r.put(h.flip() if side > 0 else h, 'Heart')
    r.put(tube('Gilt', [(x*1.02, y*1.02, 0) for x, y in heart_outline(.215, 72)], .024, '#f0b23e', 9, True), 'Heart')
    r.put(ball('Glow', .030, .017, .006, '#ffe6e0', 14, 8).turn(z=.75).move(-.098, .112, .087), 'Heart')
    # A small round shield.
    r.node('Shield')
    s = lathe('Gloss', [(.0, .085), (.075, .078), (.150, .050), (.190, .020)], lambda v: mix('#1273c9', '#3fd0f4', ease(-.18, .2, v[:, 2]*-1)), 44).turn(x=pi/2)+lathe('Gilt', [(0, -.02), (.19, -.02), (.19, .02)], DEEP, 40).turn(x=pi/2)
    s += ring('Gilt', .198, .025, '#f0b23e', 48, 9).turn(x=pi/2)+studs8(.198)
    for i in range(8):
        s += spike('Gilt', .115 if i % 2 == 0 else .070, .032, .020, '#ffd671', 0., 6, 1.).turn(x=-.24).move(0, .032, .080).turn(z=tau*i/8)
    s += lathe('Gilt', [(.044, .0), (.046, .02), (.03, .036), (0, .042)], '#ffd671', 22).turn(x=pi/2).move(0, 0, .074)
    r.put(s, 'Shield')
    # Twinflare: two suns on one ring.
    r.node('Flare')
    f = ring('Gilt', .175, .012, '#f0b23e', 44, 6).turn(x=pi/2)
    for q, tone, hot in ((-1, '#ff8a1c', '#fff0b0'), (1, '#ffc02e', '#fffbe0')):
        sun = ball('Glow', .082, .082, .082, hot, 20, 12)
        for i in range(14):
            sun += spike('Glow', .060 if i % 2 == 0 else .042, .022, .016, tone, 0. if i % 2 == 0 else .008, 5, 1.).move(0, .074, 0).turn(z=tau*i/14)
        f += sun.move(q*.175, 0, 0)
    r.put(f, 'Flare')
    # A capsule, half clear, with the beads showing.
    r.node('Pill')
    p = lathe('Tint', [(0, .205), (.050, .197), (.085, .170), (.104, .130), (.110, .085), (.110, -.004), (.104, -.008)], '#ffffff', 32)+lathe('Glass', [(.101, .0), (.103, -.085), (.097, -.130), (.079, -.170), (.046, -.197), (0, -.205)], '#ffffff', 32)
    q = random.Random(4)
    for i in range(46):
        a, d, y = i*2.4, .078*sqrt((i % 12+.5)/12), -.165+.125*(i/46)
        k = min(1., max(.35, (y+.205)/.07))
        p += ball('Glow', .017, .017, .017, q.choice(['#ffd24a', '#ff6fae', '#6ff0ff', '#ffffff']), 7, 5).move(d*k*cos(a), y, d*k*sin(a))
    p += ring('Gilt', .111, .006, '#f0b23e', 32, 6).move(y=-.002)
    r.put(p.turn(z=-.62), 'Pill')
    r.write('pickups.glb', reach=.12)


def studs8(rad):
    o = Shape()
    for i in range(8):
        a = tau*(i+.5)/8
        o += ball('Gilt', .016, .016, .012, '#ffd671', 9, 6).move(rad*cos(a), rad*sin(a), .024)
    return o


if __name__ == '__main__':
    frame(); horns(); pickups()
