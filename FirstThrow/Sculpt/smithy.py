# The Ember Forge: where the suns are hammered. An iron platform in a lake of lava, a furnace ahead, a sealed door behind.
from kit import *

IRON, DARK, BRASS, COPPER, BASALT, HOT = '#3a3648', '#1d1a28', '#cf8a34', '#a9502a', '#2d263c', '#ff7a1e'
rng = random.Random(97)


def plates(a, b, s=1.):
    """Iron that has been hot: blue-black with rusty edges."""
    return lambda v: mix(a, b, .5+.5*np.sin(v[:, 0]*2.3*s+np.sin(v[:, 1]*3.1*s)*1.3+v[:, 2]*2.7*s))


def rivet(r=.045, tone=BRASS):
    return ball('Gilt', r, r, r*.62, tone, 8, 5, 0., 1.)


def studs(points, r=.045, tone=BRASS, face='z'):
    o = Shape()
    for p in points:
        s = ball('Gilt' if tone == BRASS else 'Iron', r, r, r*.6, tone, 7, 4)
        o += (s if face == 'z' else s.turn(y=pi/2) if face == 'x' else s.turn(x=pi/2)).move(*p)
    return o


def gear(r, teeth, w, finish, tone, hub=BRASS, spokes=5):
    """A cast gear facing +Z, centred on the origin."""
    m = teeth*6
    outer = []
    for i in range(m):
        a = tau*i/m
        k = i % 6
        outer.append(r*(1.0 if k in (1, 2, 3) else .875))
    inner = r*.70
    pts = lambda rad, z: [(rad[i]*cos(tau*i/m) if isinstance(rad, list) else rad*cos(tau*i/m), rad[i]*sin(tau*i/m) if isinstance(rad, list) else rad*sin(tau*i/m), z) for i in range(m)]
    bevel = [q-.03*r for q in outer]
    rows = [pts(inner, w/2), pts(bevel, w/2), pts(outer, w/2-.03*r), pts(outer, -w/2+.03*r), pts(bevel, -w/2), pts(inner, -w/2)]
    v = [p for row in rows for p in row]
    f = [(j*m+i, j*m+(i+1) % m, ((j+1) % 6)*m+(i+1) % m, ((j+1) % 6)*m+i) for j in range(6) for i in range(m)]
    f = [tuple(reversed(q)) for q in f]
    o = make(finish, v, f, tone)
    o += ring('Gilt', r*.77, r*.018, hub, 40, 5).turn(x=pi/2).move(0, 0, w/2)
    for i in range(spokes):
        a = tau*i/spokes+.3
        arm = box(finish, r*.60, r*.14, w*.62, tone, r*.02).move(r*.44, 0, 0)+box('Gilt', r*.44, r*.03, w*.10, hub, r*.008).move(r*.44, 0, w*.34)
        o += arm.turn(z=a)
    o += lathe(finish, [(r*.24, -w*.62), (r*.24, w*.62), (r*.20, w*.70)], tone, 24).turn(x=pi/2)+lathe('Gilt', [(r*.15, w*.62), (r*.14, w*.84), (r*.06, w*.92), (0, w*.93)], hub, 20).turn(x=pi/2)
    o += studs([(r*.20*cos(tau*k/6), r*.20*sin(tau*k/6), w*.71) for k in range(6)], r*.022)
    return o


def chain(top, n, size=.17, tone='#4a3a3c'):
    o = Shape()
    for k in range(n):
        link = ring('Iron', size, size*.25, tone, 12, 5).size(1, 1, 1.45).turn(x=pi/2)
        o += link.turn(y=.25 if k % 2 else pi/2+.25).move(top[0], top[1]-k*size*2.05, top[2])
    return o


def pillar(h):
    """A riveted column with fire inside it."""
    o = lathe('Iron', [(.92, 0), (.92, .20), (.82, .26), (.82, .52), (.70, .62), (.62, .66)], [DARK, IRON, IRON, DARK, IRON, IRON], 8, start=pi/8)
    o += lathe('Iron', [(.56, .60), (.53, h-.9), (.60, h-.7), (.86, h-.3), (.86, h)], plates(DARK, IRON), 8, start=pi/8)
    for y in (.24, .60, 2.1, 3.9, 5.7):
        if y < h-.6:
            o += lathe('Gilt', [(.93 if y < .3 else .60, y-.05), (.95 if y < .3 else .63, y), (.93 if y < .3 else .60, y+.05)], BRASS if y < 1 else COPPER, 8, start=pi/8, cap=False)
    for k in range(4):
        a = k*pi/2
        slit = grid('Glow', lambda u, v: ((u*2-1)*.075, .95+(h-2.4)*v, .505), 2, 10, lambda v: mix('#ff9a2e', '#c2280a', ease(.9, h-1.6, v[:, 1])))
        slit += box('Iron', .05, h-2.3, .10, IRON, .012).move(-.115, .95+(h-2.4)/2, .50)+box('Iron', .05, h-2.3, .10, IRON, .012).move(.115, .95+(h-2.4)/2, .50)
        for i in range(int((h-2.4)/.42)):
            slit += box('Iron', .20, .035, .05, DARK, .008).move(0, 1.15+.42*i, .535)
        slit += studs([(s*.115, 1.05+.6*i, .555) for s in (-1, 1) for i in range(int((h-2.5)/.6)+1)], .024, COPPER)
        o += slit.turn(y=a)
    return o


def panelled(r, cy, W, H, tone):
    """An iron wall with a round opening."""
    def at(u, v):
        a = tau*u
        c, s = cos(a), sin(a)
        k = min(W/max(1e-6, abs(c)), (H-cy)/s if s > 1e-6 else (cy+.8)/max(1e-6, -s))
        q = v**1.3
        return (r*c*(1-q)+k*c*q, cy+r*s*(1-q)+k*s*q, 0)
    return grid('Iron', at, 96, 8, tone)


def furnace(r):
    z, R, cy = -7., 2.15, 2.55
    o = panelled(R, cy, 7.4, 10., plates('#17141f', '#2b2737', .8))
    # Ribs and rivet lines.
    for x in (-6.6, -4.9, -3.35, 3.35, 4.9, 6.6):
        o += box('Iron', .30, 11., .22, plates(DARK, IRON), .03).move(x, 4.6, .10)+studs([(x, .2+.55*i, .23) for i in range(18)], .045, COPPER)
    for y in (5.55, 7.7):
        o += box('Iron', 14.8, .34, .26, plates(DARK, IRON), .03).move(0, y, .12)+studs([(-7+.52*i, y, .27) for i in range(28)], .045, COPPER)
    # The mouth: heavy ring, brass sun, grate.
    ring1 = lambda k, t, c, f: tube(f, [(R*k*cos(tau*i/64), cy+R*k*sin(tau*i/64), .18) for i in range(64)], t, c, 9, True)
    o += ring1(1.06, .23, plates(DARK, '#4a4356'), 'Iron')+ring1(.95, .045, BRASS, 'Gilt')+ring1(1.19, .050, BRASS, 'Gilt')
    o += studs([(R*1.06*cos(tau*i/24), cy+R*1.06*sin(tau*i/24), .40) for i in range(24)], .060, BRASS)
    for i in range(24):
        ray = spike('Gilt', .92 if i % 2 == 0 else .62, .17 if i % 2 == 0 else .12, .11, BRASS if i % 2 == 0 else COPPER, 0. if i % 2 == 0 else .07, 9, 1.)
        o += ray.move(0, R*1.22, .10).turn(z=tau*i/24).move(0, cy, 0)
    for i in range(12):
        a = tau*i/12+.13
        o += tube('Iron', [(.60*cos(a), cy+.60*sin(a), .16), (R*.98*cos(a), cy+R*.98*sin(a), .16)], .050, '#221d2b', 7)
    for k, t in ((.29, .075), (.62, .050)):
        o += tube('Iron', [(R*k*cos(tau*i/48), cy+R*k*sin(tau*i/48), .18) for i in range(48)], t, '#221d2b', 7, True)
    o += lathe('Gilt', [(.50, .0), (.52, .06), (.44, .12), (.40, .10), (.16, .19), (0, .21)], BRASS, 32, flutes=16, depth=.06).turn(x=pi/2).move(0, cy, .20)
    # Spout and hearth.
    o += box('Stone', 5.6, .55, 1.0, BASALT, .06).move(0, -.02, .45)+box('Gilt', 5.7, .07, .08, BRASS, .01).move(0, .27, .96)
    # Hood.
    for s in (-1, 1):
        for i in range(3):
            pts = [(s*(3.9+.75*i), 10.2, .55), (s*(3.9+.75*i), 6.7-.4*i, .55), (s*(4.0+.75*i), 6.2-.4*i, .62), (s*(4.4+.75*i), 5.9-.4*i, .62), (s*7.6, 5.9-.4*i, .5)]
            o += tube('Gilt' if i == 1 else 'Iron', smooth_path(pts, 14), .19-.03*i, COPPER if i == 1 else IRON, 10)
            for y in (7.6, 9.2):
                o += ring('Gilt', .22-.03*i, .035, BRASS, 16, 6).move(s*(3.9+.75*i), y, .55)
    hood = grid('Iron', lambda u, v: ((u*2-1)*(3.0-1.35*v), 5.9+4.2*v, 1.55-.75*v), 8, 5, plates('#1b1824', '#393346'))
    for s in (-1, 1):
        hood += grid('Iron', lambda u, v, s=s: (s*(3.0-1.35*v), 5.9+4.2*v, (1.55-.75*v)*u), 3, 5, plates('#15121c', '#2b2737'))
    hood += box('Gilt', 6.2, .20, .16, BRASS, .03).move(0, 5.92, 1.56)+studs([(-2.9+.58*i, 5.92, 1.65) for i in range(11)], .05, COPPER)
    # A brass sun over the fire.
    crest = lathe('Gilt', [(.60, .0), (.62, .07), (.50, .13), (.36, .20), (0, .24)], BRASS, 36).turn(x=pi/2)
    for i in range(16):
        crest += spike('Gilt', .52 if i % 2 == 0 else .36, .11, .07, BRASS, 0. if i % 2 == 0 else .05, 8, 1.).move(0, .60, .02).turn(z=tau*i/16)
    for s in (-1, 1):
        crest += tube('Iron', smooth_path([(s*.10, .13, .23), (s*.22, .17, .20), (s*.34, .10, .17)], 7), .022, DARK, 6)+ball('Iron', .065, .030, .02, DARK, 10, 6).move(s*.22, .06, .205)
    crest += tube('Iron', smooth_path([(-.20, -.15, .20), (0, -.24, .21), (.20, -.15, .20)], 9), .024, DARK, 6)+tube('Gilt', smooth_path([(0, .08, .23), (.03, -.04, .27), (0, -.07, .25)], 6), .03, BRASS, 6)
    o += hood+crest.size(1.35).turn(x=-.18).move(0, 7.35, 1.36)
    r.put(o.move(0, 0, z))


def sealed_door(r):
    """The way in, behind the player: a round vault door between racks of finished suns."""
    z, R, cy = 14., 2.3, 2.6
    o = panelled(R, cy, 11., 10., plates('#17141f', '#2b2737', .8))
    for x in (-9.4, -7.4, -3.4, 3.4, 7.4, 9.4):
        o += box('Iron', .30, 11., .22, plates(DARK, IRON), .03).move(x, 4.6, .10)+studs([(x, .2+.55*i, .23) for i in range(18)], .045, COPPER)
    o += box('Iron', 22., .34, .26, plates(DARK, IRON), .03).move(0, 5.75, .12)+studs([(-10.6+.55*i, 5.75, .27) for i in range(39)], .045, COPPER)
    door = lathe('Iron', [(R*1.02, -.05), (R*1.02, .10), (R*.96, .20), (R*.72, .24), (R*.70, .16), (0, .18)], plates(DARK, '#454055'), 56).turn(x=pi/2)
    door += ring('Glow', R*1.04, .035, HOT, 64, 6).turn(x=pi/2).move(0, 0, .04)+ring('Iron', R*1.14, .17, IRON, 56, 9).turn(x=pi/2).move(0, 0, .12)+ring('Gilt', R*.84, .045, BRASS, 48, 6).turn(x=pi/2).move(0, 0, .25)
    door += studs([(R*1.14*cos(tau*i/20), R*1.14*sin(tau*i/20), .29) for i in range(20)], .07, BRASS)
    for i in range(8):
        a = tau*i/8+pi/8
        door += (box('Iron', .95, .30, .22, '#4a4458', .03).move(R*.93, 0, .26)+box('Gilt', .16, .34, .26, BRASS, .02).move(R*.74, 0, .26)+box('Gilt', .16, .34, .26, BRASS, .02).move(R*1.12, 0, .26)).turn(z=a)
    for i in range(16):
        door += spike('Gilt', .62 if i % 2 == 0 else .42, .15, .10, BRASS if i % 2 == 0 else COPPER, 0. if i % 2 == 0 else .06, 8, 1.).move(0, .62, .18).turn(z=tau*i/16)
    door += lathe('Gilt', [(.62, .16), (.63, .26), (.50, .34), (.30, .40), (0, .43)], BRASS, 32).turn(x=pi/2)
    for k in range(3):
        a = tau*k/3
        door += tube('Iron', [(-.95*cos(a), -.95*sin(a), .62), (.95*cos(a), .95*sin(a), .62)], .055, '#4a4458', 8)+ball('Gilt', .11, .11, .11, BRASS, 12, 8).move(.95*cos(a), .95*sin(a), .62)+ball('Gilt', .11, .11, .11, BRASS, 12, 8).move(-.95*cos(a), -.95*sin(a), .62)
    door += lathe('Gilt', [(.13, .40), (.13, .66), (.09, .72), (0, .73)], BRASS, 18).turn(x=pi/2)
    o += door.move(0, cy, .05)
    o += box('Stone', 6.4, .40, 1.5, BASALT, .06).move(0, 0, .6)+box('Stone', 5.4, .30, 1.0, '#383048', .05).move(0, .30, .45)
    for s in (-1, 1):
        for i in range(2):
            for k in range(3):
                x, y = s*(4.65+1.5*i), 1.15+1.45*k
                hot = (i+k) % 3 == 0
                disc = lathe('Glow' if hot else 'Gilt', [(.34, .0), (.35, .05), (.25, .09), (.10, .13), (0, .14)], HOT if hot else BRASS, 28).turn(x=pi/2)
                for q in range(12):
                    disc += spike('Gilt', .24 if q % 2 == 0 else .16, .07, .045, BRASS if not hot else '#ffae4a', 0. if q % 2 == 0 else .02, 6, 1.).move(0, .35, .02).turn(z=tau*q/12)
                o += disc.move(x, y, .16)+tube('Iron', [(x-.25, y-.56, .12), (x+.25, y-.56, .12)], .03, DARK, 6)
        o += box('Iron', 3.3, .08, .10, COPPER, .02).move(s*5.4, .48, .10)+box('Iron', 3.3, .08, .10, COPPER, .02).move(s*5.4, 5.0, .10)
    r.put(o.turn(y=pi).move(0, 0, z))


def anvil():
    side = [(-.62, 0), (.42, 0), (.40, .10), (.22, .17), (.17, .34), (.26, .44), (.44, .48), (.44, .66), (-.40, .66), (-.40, .62), (-.95, .60), (-.66, .50), (-.40, .46), (-.24, .40), (-.16, .32), (-.22, .17), (-.60, .10)]
    o = plate('Iron', [(x+.1, y) for x, y in side], .36, plates('#3a3648', '#5a5468', 3), .02, .025).move(0, 0, -.18)
    return o+box('Bark', .95, .62, .72, '#3a2018', .05).move(0, -.31, 0)+box('Iron', 1.0, .06, .77, DARK, .015).move(0, -.10, 0)+box('Iron', 1.0, .06, .77, DARK, .015).move(0, -.50, 0)


def sun_disc(r, hot=True):
    o = lathe('Glow' if hot else 'Gilt', [(r, 0), (r*1.03, .03), (r*.74, .06), (r*.3, .10), (0, .11)], '#ffa63c' if hot else BRASS, 32)
    for q in range(16):
        o += spike('Glow' if hot else 'Gilt', r*.62 if q % 2 == 0 else r*.42, r*.19, .05, '#ff7a1e' if hot else BRASS, 0. if q % 2 == 0 else r*.10, 7, 1.).turn(x=-pi/2).move(0, .01, -r).turn(y=tau*q/16)
    return o


def workshop(r):
    # Ledges on both sides, above the lava.
    for s in (-1, 1):
        r.put(box('Stone', 4.2, 1.3, 7.6, lambda v: mix('#1b1626', '#3b3350', ease(-.6, .1, v[:, 1])), .10).move(s*8.0, -.42, 5.4))
        r.put(box('Gilt', .09, .10, 7.6, COPPER, .02).move(s*5.92, .20, 5.4))
        for i in range(9):
            r.put(box('Iron', .10, .62, .10, IRON, .015).move(s*6.05, .52, 1.9+.88*i))
        r.put(tube('Iron', [(s*6.05, .84, 1.8), (s*6.05, .84, 9.1)], .045, COPPER, 8)); r.put(tube('Iron', [(s*6.05, .54, 1.8), (s*6.05, .54, 9.1)], .03, IRON, 7))
    # Left: the anvil with a sun half made.
    r.put(anvil().size(1.25).turn(y=pi/2+.35).move(-7.3, 1.0, 5.0)); r.put(sun_disc(.36).move(-7.28, 1.86, 4.95))
    ham = lathe('Wood', [(.035, 0), (.045, .5), (.035, 1.0)], '#6e3a1c', 10)+box('Iron', .30, .24, .24, '#5a5468', .03).move(0, 1.02, 0)+box('Gilt', .08, .26, .26, BRASS, .015).move(0, 1.02, 0)
    r.put(ham.turn(x=.10, z=-.42).move(-6.75, .24, 5.9))
    rack = box('Wood', .12, .14, 3.0, '#4a2412', .02).move(0, 2.4, 0)+box('Wood', .12, .14, 3.0, '#4a2412', .02).move(0, 1.4, 0)
    for z in (-1.4, 1.4):
        rack += box('Wood', .14, 2.6, .14, '#4a2412', .02).move(0, 1.4, z)
    for i in range(6):
        z = -1.1+.44*i
        tool = tube('Iron', [(.10, 2.42, z), (.10, 1.25+.12*(i % 3), z)], .024, '#5a5468', 7)
        if i % 3 == 0:
            tool += box('Iron', .18, .20, .30, '#4a4458', .02).move(.10, 1.2, z)
        elif i % 3 == 1:
            tool += ring('Iron', .13, .022, '#5a5468', 18, 6).turn(z=pi/2).move(.10, 1.22, z)
        else:
            tool += tube('Iron', smooth_path([(.10, 1.45, z), (.10, 1.2, z-.10), (.10, 1.0, z-.02)], 8), .020, '#5a5468', 6)+tube('Iron', smooth_path([(.10, 1.45, z), (.10, 1.2, z+.10), (.10, 1.0, z+.02)], 8), .020, '#5a5468', 6)
        rack += tool
    r.put(rack.move(-9.7, .2, 5.0))
    # Right: a brazier of coals, a quenching tub and bellows.
    bowl = lathe('Iron', [(.18, .55), (.52, .66), (.66, .88), (.70, .98), (.64, .98), (.46, .78)], plates(DARK, IRON), 24, cap=False)+ring('Gilt', .69, .03, BRASS, 36, 6).move(y=.98)
    for k in range(3):
        a = tau*k/3
        bowl += tube('Iron', smooth_path([(.50*cos(a), .75, .50*sin(a)), (.62*cos(a), .40, .62*sin(a)), (.50*cos(a), 0, .50*sin(a))], 8), .04, IRON, 7)
    for i in range(34):
        a, d = i*2.4, .56*sqrt(i/34)
        hot = i % 3 != 0
        bowl += ball('Glow' if hot else 'Bark', .10, .08, .09, rng.choice(['#ff5a14', '#ff8a24', '#ffb84a']) if hot else '#15101a', 7, 5).turn(y=i).move(d*cos(a), .90+.10*(1-d)+.03*sin(i*3.), d*sin(a))
    r.put(bowl.size(1.15).move(7.2, .23, 3.6))
    tub = lathe('Wood', [(.52, 0), (.58, .70), (.52, .70), (.50, .60)], plates('#3a1c10', '#6a3a1e', 6), 24, flutes=24, depth=.03, cap=False)+lathe('Void', [(.52, .58), (0, .585)], '#0c1626', 24)
    for y in (.14, .56):
        tub += ring('Gilt', .55+.05*y, .022, BRASS, 32, 6).move(y=y)
    r.put(tub.move(7.3, .23, 5.6))
    bel = Shape()
    for i in range(7):
        w = .62-.02*abs(i-3)
        bel += box('Cloth', w*2*(1-.05*i), .09, .80*(1-.05*i), '#5a2418' if i % 2 else '#7a3422', .03).turn(z=.05*i).move(.02*i, .12*i, 0)
    bel += box('Wood', 1.35, .08, .92, '#6e3a1c', .02).move(0, -.10, 0)+box('Wood', 1.20, .08, .72, '#6e3a1c', .02).turn(z=.32).move(.12, .92, 0)+tube('Gilt', [(-.65, .0, 0), (-1.15, .06, 0)], [.10, .05], BRASS, 10)+tube('Wood', [(.6, 1.1, 0), (1.25, 1.35, 0)], .04, '#4a2412', 7)
    r.put(bel.turn(y=.5).move(8.4, .55, 7.4))
    for x, z, h in ((8.9, 2.6, .8), (9.4, 3.5, .8), (9.1, 3.0, 1.6)):
        r.put((lathe('Wood', [(.30, 0), (.38, .22), (.40, .42), (.38, .62), (.30, .82), (0, .83)], plates('#3a1c10', '#6a3a1e', 6), 18)+ring('Iron', .385, .02, COPPER, 24, 5).move(y=.20)+ring('Iron', .385, .02, COPPER, 24, 5).move(y=.64)).move(x, .23+h-.8, z))


def cliffs(r):
    """Walls of basalt columns with fire between them."""
    q = random.Random(12)
    for s in (-1, 1):
        for i in range(30):
            z = -15+1.12*i
            for k in range(2):
                x = s*(10.6+1.35*k+q.uniform(-.3, .3))
                h = q.uniform(3.4, 8.5)+3.5*k
                w = q.uniform(.72, .95)
                # Stained red low down, where the lava lights them.
                r.put(lathe('Stone', [(w, -1), (w, .6), (w, h*.5), (w, h), (w*.84, h+.10)], ['#6a2418', '#5a2430', '#3a2c4c', '#4e4470', '#6a5e90'], 6, start=q.uniform(0, 1)).move(x, 0, z+q.uniform(-.3, .3)))
    for i in range(26):
        # Rocks in the lava near the platform.
        a = q.uniform(0, tau); d = q.uniform(6.0, 9.5)
        x, z = d*cos(a), 4.35+d*sin(a)
        if abs(x) > 5.4 and 1 < z < 10:
            continue
        w = q.uniform(.22, .62)
        r.put(lathe('Stone', [(w*1.1, -.4), (w, .02+w*.16), (w*.8, .05+w*.26)], lambda v: mix('#0e0a14', '#2e2640', ease(-.1, .2, v[:, 1])), 6, start=q.uniform(0, 1)).move(x, -.12, z))


def forge():
    r = Room('EmberForge')
    furnace(r); sealed_door(r); workshop(r); cliffs(r)
    # The platform's rim.
    rim = lathe('Iron', [(5.10, .012), (5.16, .05), (5.34, .05), (5.40, .0), (5.40, -.55)], [IRON, '#4a4458', '#4a4458', IRON, DARK], 96, cap=False)+ring('Gilt', 5.25, .030, BRASS, 96, 6).move(y=.05)+ring('Gilt', 5.41, .024, COPPER, 96, 6).move(y=-.18)
    rim += studs([(5.25*cos(tau*i/48), .055, 5.25*sin(tau*i/48)) for i in range(48)], .050, COPPER, 'y')
    r.put(rim.move(0, 0, 4.35))
    for s in (-1, 1):
        for x, z, h in ((4.35, -2.6, 9.), (4.75, 1.2, 9.), (4.75, 7.6, 9.), (3.9, 11.6, 9.)):
            r.put(pillar(h).move(s*x, -.05, z))
    # Beams overhead, with chains and hooks.
    for z in (-3.4, 1.2, 7.6, 11.6):
        r.put(box('Iron', 21., .16, .50, IRON, .02).move(0, 8.95, z)); r.put(box('Iron', 21., .16, .50, IRON, .02).move(0, 8.35, z)); r.put(box('Iron', 21., .50, .12, DARK, .01).move(0, 8.65, z))
        r.put(studs([(-10+.8*i, 8.35, z+.26) for i in range(26)], .04, COPPER))
    for x, y, z, n in ((-1.9, 8.2, -3.4, 13), (2.3, 8.2, -3.4, 10), (3.1, 8.2, 1.2, 9), (-3.3, 8.2, 7.6, 12), (2.9, 8.2, 7.6, 14), (-2.4, 8.2, 11.6, 10)):
        r.put(chain((x, y, z), n))
        yy = y-n*.17*2.05+.05
        r.put(tube('Iron', smooth_path([(x, yy, z), (x+.02, yy-.24, z), (x+.17, yy-.40, z), (x+.06, yy-.56, z), (x-.12, yy-.46, z), (x-.13, yy-.34, z)], 14), np.linspace(.055, .022, 15), '#5a5468', 7))
    # The crucible. It tips and pours, so it has its own joint.
    r.node('Crucible', (-5.7, 4.35, -4.4))
    pot = lathe('Iron', [(.36, -1.02), (.62, -.92), (.86, -.45), (.96, .20), (1.02, .42), (.92, .44), (.86, .24)], plates('#241f2c', '#4a4254', 2), 36, cap=True)
    pot += lathe('Glow', [(.88, .26), (0, .28)], '#ffb03c', 32)+ring('Gilt', 1.0, .045, BRASS, 48, 7).move(y=.40)+ring('Gilt', .92, .035, COPPER, 48, 6).move(y=-.18)+studs([(.945*cos(tau*i/18), .06, -.945*sin(tau*i/18)) for i in range(18)], .045, BRASS)
    pot += grid('Iron', lambda u, v: (.80+.55*v, .30+.16*v-.26*sin(pi*u)*(1-.1*v), (u-.5)*.52*(1-.35*v)), 8, 4, '#3a3444')
    pot += grid('Glow', lambda u, v: (.70+.66*v, .28+.12*v-.20*sin(pi*u), (u-.5)*.36*(1-.35*v)), 6, 4, '#ff9a2c')
    for s in (-1, 1):
        pot += lathe('Gilt', [(.13, .90), (.13, 1.16), (.17, 1.17), (.17, 1.22), (0, 1.23)], BRASS, 16).turn(x=s*pi/2)
    r.put(pot, 'Crucible')
    yoke = tube('Iron', smooth_path([(0, 0, -1.10), (0, .75, -1.12), (0, 1.35, -.7), (0, 1.5, 0), (0, 1.35, .7), (0, .75, 1.12), (0, 0, 1.10)], 20), .085, IRON, 8)
    r.put(yoke.move(-5.7, 4.35, -4.4)); r.put(chain((-5.7, 8.2, -4.4), 7, .20))
    trough = grid('Iron', lambda u, v: (-4.5+3.1*v, .62-.30*v-.22*sin(pi*u), -4.4+(u-.5)*.62), 8, 8, plates(DARK, IRON))+grid('Glow', lambda u, v: (-4.45+3.1*v, .56-.30*v, -4.4+(u-.5)*.44), 3, 8, '#ff8a24')
    for x in (-4.2, -2.6):
        trough += box('Iron', .16, 1.2, .62, DARK, .02).move(x, -.20, -4.4)
    r.put(trough)
    # Gears on the right, each on its own axle.
    for name, at, rad, teeth, tone, fin in (('GearA', (6.6, 4.6, -5.9), 1.75, 20, '#4a4458', 'Iron'), ('GearB', (8.75, 3.05, -5.75), 1.05, 12, COPPER, 'Gilt'), ('GearC', (4.75, 2.95, -5.7), .72, 8, BRASS, 'Gilt'), ('GearD', (7.5, 7.2, -5.8), 1.10, 12, '#4a4458', 'Iron')):
        r.node(name, at); r.put(gear(rad, teeth, .30, fin, tone), name)
        r.put(tube('Iron', [(at[0], at[1], at[2]-.1), (at[0], at[1], -7.0)], .13, DARK, 10))
    for name, at, rad, teeth, tone, fin in (('GearE', (-8.3, 3.2, 13.2), 1.5, 18, '#4a4458', 'Iron'), ('GearF', (8.6, 3.6, 13.2), 1.3, 16, COPPER, 'Gilt')):
        r.node(name, at); r.put(gear(rad, teeth, .30, fin, tone).turn(y=pi), name)
    r.write('ember_forge.glb', reach=1.0)


if __name__ == '__main__':
    forge()
