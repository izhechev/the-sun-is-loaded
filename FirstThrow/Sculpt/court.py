# The Moon Court, all the way around: a stage like a cake on a still lake, lanterns like pumpkins, trees like cotton candy,
# a pagoda, a red bridge, and a gate like a doughnut at the end of the causeway. court_looks.py adds what its other looks need.
from toy import *

WATER, CZ, R = -.32, 1.4, 4.10
RED, GOLD, LILAC, PERI, INK, CREAM = '#f0406a', '#ffc23c', '#c6b6ff', '#7a80f4', '#3c3cae', '#fff0d8'
BLOSSOM = ('#f0609c', '#ffd2e6')


def on(a, r, y=0.):
    """A point on a circle around the middle of the stage. The angle runs from the right, over the far side, to the left."""
    return (r*cos(a), y, CZ-r*sin(a))


def stage(r):
    gap = math.asin(2.30/R)
    round_ = lambda rad, y, wide=0.: [on(a, rad, y) for a in np.linspace(-pi/2+gap+wide, pi*1.5-gap-wide, 90)]
    r.put(sausage('Gloss', round_(R+.04, -.02, .02), .135, LILAC, 14))
    r.put(sausage('Gloss', round_(R+.26, -.24, .03), .200, PERI, 14))
    r.put(sausage('Gloss', round_(R+.50, -.48, .05), .260, INK, 14))
    for i in range(36):
        a = -pi/2+gap+.10+(tau-2*gap-.20)*(i+.5)/36
        r.put(ball('Gilt', .085, .085, .085, GOLD, 14, 9).move(*on(a, R+.43, -.17)))
    # A railing of fat posts with a doughnut in every bay.
    a0, a1, n = .28, pi-.28, 8
    for i in range(n+1):
        a = a0+(a1-a0)*i/n
        r.put((pill('Gloss', .125, .66, RED, 18)+ring('Gilt', .115, .042, GOLD, 20, 8).move(0, .10, 0)+ring('Gilt', .115, .042, GOLD, 20, 8).move(0, .56, 0)+ball('Gilt', .125, .125, .125, GOLD, 18, 11).move(0, .76, 0)).move(*on(a, R-.10)))
    arc = np.linspace(a0, a1, 60)
    r.put(sausage('Gloss', [on(a, R-.10, .48) for a in arc], .068, LILAC, 12)); r.put(sausage('Gloss', [on(a, R-.10, .13) for a in arc], .055, LILAC, 10))
    for i in range(n):
        a = a0+(a1-a0)*(i+.5)/n
        o = ring('Gloss', .105, .044, '#ff9cc4', 24, 10).turn(x=pi/2)
        for s in (-1, 1):
            o += ball('Gloss', .060, .060, .050, '#8ce8e0', 14, 9).move(s*.24, 0, 0)
        r.put(o.turn(y=a+pi/2).move(*on(a, R-.10, .305)))


def lantern(h, s=1., post=RED, roof=INK):
    """A fat post that carries a glowing pumpkin under a little roof."""
    o = bun('Stone', .74, .46, .74, PERI, .9).move(0, -.10, 0)+bun('Stone', .54, .22, .54, LILAC, .9).move(0, .20, 0)
    o += pill('Gloss', .125, h-.12, post, 18).move(0, .16, 0)
    for y in (.38, h-.10):
        o += ring('Gilt', .120, .050, GOLD, 22, 8).move(0, y, 0)
    o += bun('Gloss', .52, .13, .52, post, .9).move(0, h+.06, 0)
    o += pumpkin(.27).move(0, h+.40, 0)
    for k in range(4):
        a = pi/4+k*pi/2
        o += pill('Gloss', .040, .62, post, 10).move(.215*cos(a), h+.08, .215*sin(a))
    return (o+hat(.56, .34, roof).move(0, h+.72, 0)).size(s)


def pagoda(r, h, floors, body=CREAM):
    """Round rooms on top of each other, each with its own roof. Light behind round windows."""
    o = turned_('Stone', [(r*1.45, -.6), (r*1.50, -.05), (r*1.30, .16), (r*1.0, .20), (0, .20)], PERI, 40)
    y = .18
    for f in range(floors):
        k = 1-.22*f; w, t = r*k, h*k
        o += turned_('Gloss', [(0, 0), (w*.80, 0), (w*.98, t*.20), (w*1.0, t*.60), (w*.86, t), (0, t)], body, 36).move(0, y, 0)
        for i in range(6):
            a = tau*i/6
            o += pill('Gloss', w*.105, t*1.02, RED, 14).move(w*1.0*cos(a), y, w*1.0*sin(a))
            b = a+tau/12
            win = ball('Glow', w*.23, w*.23, w*.05, '#ffdc8c', 20, 8)+ring('Gilt', w*.25, w*.055, GOLD, 24, 8).turn(x=pi/2)
            o += win.turn(y=pi/2-b).move(w*.98*cos(b), y+t*.50, w*.98*sin(b))
        o += hat(w*1.75, w*.62, INK if f % 2 == 0 else '#6a4ad8', 6, .20, GOLD, 0.).move(0, y+t*.98, 0)
        y += t*.98+w*.50
    return o


def pavilion(r, h):
    """Six posts, a roof, and one big lantern in the middle."""
    o = turned_('Stone', [(r*1.40, -.6), (r*1.45, -.02), (r*1.28, .20), (r*1.0, .24), (0, .24)], PERI, 40)
    for i in range(6):
        a = tau*i/6
        o += pill('Gloss', .13, h+.10, RED, 16).move(r*cos(a), .16, r*sin(a))+ring('Gilt', .13, .05, GOLD, 20, 8).move(r*cos(a), .34, r*sin(a))
        b = a+tau/6
        o += sausage('Gloss', [(r*cos(a), h*.42, r*sin(a)), (r*cos(b), h*.42, r*sin(b))], .06, LILAC, 8)
    o += sausage('Gilt', [(0, h+.4, 0), (0, h*.95, 0)], .03, GOLD, 6)+pumpkin(r*.42).move(0, h*.62, 0)
    return o+hat(r*1.62, .62*r, INK, 6, .20, GOLD, 0.).move(0, h+.22, 0)


def boat():
    """A tub of a boat with a lamp on a hook."""
    o = ball('Wood', 1.35, .46, .56, two('#8a2a5a', '#d85a80', -.4, 0), 36, 7, -1., 0.).move(0, .30, 0)
    o += tube('Gloss', [(1.35*cos(a), .30+.10*cos(a)**4, .56*sin(a)) for a in np.linspace(0, tau, 41)[:-1]], .085, GOLD, 10, True)
    o += ball('Wood', 1.25, .06, .48, '#7a2450', 32, 5).move(0, .22, 0)
    for x in (-.55, .35):
        o += bun('Wood', .26, .10, .86, '#ff9a6a', .9).move(x, .30, 0)
    o += sausage('Gloss', [(1.0, .30, 0), (1.08, .95, 0), (.92, 1.22, 0), (.68, 1.20, 0)], .045, PERI, 10, 12)
    return o+pumpkin(.17).move(.66, .99, 0)


def bridge(r, a, b, high):
    """A red hump from one bank to the other."""
    a, b = np.array(a, float), np.array(b, float)
    d = b-a; side = np.array([-d[2], 0, d[0]]); side /= np.linalg.norm(side)
    at = lambda t: a+d*t+np.array([0, high*sin(pi*t), 0])
    n = 13
    for i in range(n):
        t = (i+.5)/n; q = at(min(1, t+.02))-at(max(0, t-.02))
        r.put(bun('Wood', np.linalg.norm(d)/n*1.02, .15, 1.15, '#ff8a6a' if i % 2 else '#ffb07a', .9, 6).turn(z=math.atan2(q[1], np.hypot(q[0], q[2]))).turn(y=math.atan2(-d[2], d[0])).move(*at(t)))
    for s in (-1, 1):
        for y, k in ((.62, .070), (.0, .095)):
            r.put(sausage('Gloss', [at(t)+side*s*.62+np.array([0, y, 0]) for t in np.linspace(0, 1, 22)], k, RED, 10))
        for i in range(6):
            p = at(i/5)+side*s*.62
            r.put(pill('Gloss', .085, .74, RED, 14).move(*p)); r.put(ball('Gilt', .11, .11, .11, GOLD, 14, 9).move(*(p+np.array([0, .80, 0]))))


def gate(r):
    """The moon gate at the end of the causeway."""
    z, rad, cy, W, H = 15.5, 2.35, 2.42, 12., 5.0
    def wall(side):
        def at(u, v):
            c, s = cos(tau*u), sin(tau*u)
            k = min(W/max(1e-6, abs(c)), (H-cy)/s if s > 1e-6 else (cy+.6)/max(1e-6, -s))
            q = v**1.4
            return (rad*c*(1-q)+k*c*q, cy+rad*s*(1-q)+k*s*q, side*.26)
        return grid('Stone', at, 96, 7, two('#6a68dc', '#b4a8ff', -.4, 4.8))
    o = wall(-1).flip()+wall(1)
    o += tube('Gloss', [(rad*cos(tau*i/64), cy+rad*sin(tau*i/64), 0) for i in range(64)], .40, '#ff86b8', 16, True)
    for i in range(16):
        a = tau*(i+.5)/16
        for s in (-1, 1):
            o += ball('Gilt', .13, .13, .10, GOLD, 16, 9).move(rad*cos(a), cy+rad*sin(a), s*.38)
    for i in range(38):
        x = -W+2*W*(i+.5)/38
        for s in (-1, 1):
            o += sausage('Gloss', [(x, H+.40, 0), (x, H+.24, s*.38), (x, H-.04, s*.66)], .29, INK, 16)
    o += sausage('Gloss', [(-W, H+.62, 0), (W, H+.62, 0)], .24, PERI, 14)
    for sx in (-1, 1):
        for cx in (5.0, 8.8):
            win = ball('Glow', .82, .82, .08, lambda v: mix('#ff9a3c', '#ffe6a0', ease(.8, -.5, v[:, 1])), 32, 8)+ring('Gloss', .86, .15, RED, 40, 12).turn(x=pi/2)
            win += sausage('Gloss', [(-.8, 0, -.08), (.8, 0, -.08)], .06, RED, 8)+sausage('Gloss', [(0, -.8, -.08), (0, .8, -.08)], .06, RED, 8)
            o += win.move(sx*cx, 2.55, -.27)
        o += sausage('Gilt', [(sx*3.15, 4.5, -.30), (sx*3.15, 4.42, -.62), (sx*3.15, 3.9, -.64)], .035, GOLD, 8)+pumpkin(.42).move(sx*3.15, 3.42, -.64)
    r.put(o.move(0, 0, z))
    for sx in (-1, 1):
        r.put(puff_tree(4.6, 50+sx, *BLOSSOM).move(sx*8.4, -.2, z-2.2))


def court():
    r = Room('MoonCourt')
    stage(r)
    # The causeway: round kerbstones and small lamps down to the gate.
    for sx in (-1, 1):
        for i in range(10):
            r.put(bun('Stone', .36, .62, .98, LILAC if i % 2 else PERI, .9, 6).move(sx*2.46, -.20, 5.50+1.0*i))
        for i in range(4):
            with coarse(.55):
                r.put((pill('Gloss', .105, .62, RED, 14)+ring('Gilt', .10, .045, GOLD, 18, 8).move(0, .20, 0)+pumpkin(.19).move(0, .76, 0)+hat(.30, .17, INK).move(0, .95, 0)).move(sx*2.46, .04, 6.5+2.5*i))
    # Lanterns, near and far.
    lamps = []
    for sx in (-1, 1):
        for i, (x, z, h) in enumerate(((4.40, 2.7, 1.10), (4.85, .20, 1.20), (5.35, -2.3, 2.30), (6.1, -5.0, 2.30))):
            with coarse(.72):
                r.put(lantern(h, 1., RED if i % 2 == 0 else '#ff8a4a', INK if i % 2 == 0 else '#6a4ad8').turn(y=.25*sx*i).move(sx*x, WATER+.20, z)); lamps.append((sx*x, WATER+.6+h, z))
        for x, z, h in ((8.4, 8.2, 1.7), (13.5, 11.0, 2.2), (17., 4.0, 2.6)):
            with coarse(.5):
                r.put(lantern(h, 1.1).turn(y=.4*sx).move(sx*x, WATER+.20, z)); lamps.append((sx*x, WATER+.7+h, z))
        # Small lamps that float on the lake.
        for x, z in ((3.1, -7.4), (1.4, -10.4), (5.2, -12.2), (9.4, -14.5), (11.5, -4.2)):
            x += .6*(sx > 0)
            with coarse(.5):
                r.put((bun('Gloss', .62, .20, .62, RED, .9)+pumpkin(.24).move(0, .30, 0)).move(sx*x, WATER+.06, z)); lamps.append((sx*x, WATER+.36, z))
    q = random.Random(9)
    spots = []
    while len(spots) < 30:
        a = q.uniform(0, tau); d = q.uniform(5.4, 12.0)
        x, z = d*cos(a), CZ+d*sin(a)*.95
        if abs(x) < 3.4 and z > 3 or any(math.hypot(x-l[0], z-l[2]) < 1.1 for l in lamps) or any(math.hypot(x-u, z-v) < 1.25 for u, v in spots) or math.hypot(x+10.4, z+7.2) < 3.4 or math.hypot(x-11.0, z+1.4) < 4.6:
            continue
        spots.append((x, z))
    for i, (x, z) in enumerate(spots):
        s = q.uniform(.42, .78)
        r.put(pad(s, '#2fae8c', '#7ef0c0', i).move(x, WATER+.012, z))
        if i % 2 == 0:
            with coarse(.75):
                r.put(lotus(s*.52, ('#ff8cc0', '#ffd0e6', '#b89cff')[i//2 % 3], '#ffffff').move(x+.08, WATER+.07, z-.08))
    # Left: an islet with a pagoda between two trees.
    with coarse(.6):
        r.put(islet(2.9, 2.3, seed=3).move(-10.6, WATER, -7.4)); r.put(pagoda(1.05, 1.25, 3).move(-10.9, WATER+.34, -7.9))
    with coarse(.8):
        r.put(puff_tree(3.7, 7, *BLOSSOM).move(-8.75, WATER+.22, -6.6)); r.put(puff_tree(2.6, 12, *BLOSSOM).move(-12.6, WATER+.22, -6.3))
    r.put(islet(1.5, 1.3, seed=5).move(-7.9, WATER, 1.5)); r.put(puff_tree(3.9, 23, *BLOSSOM).move(-7.9, WATER+.24, 1.4))
    # Right: a bridge to a pavilion.
    with coarse(.62):
        r.put(islet(3.0, 2.5, seed=8).move(11.4, WATER, -2.6)); r.put(pavilion(1.45, 1.70).turn(y=.3).move(11.6, WATER+.34, -2.9))
    with coarse(.75):
        r.put(puff_tree(3.2, 31, *BLOSSOM).move(13.3, WATER+.22, -1.0))
    bridge(r, (4.95, WATER+.42, 1.10), (9.1, WATER+.42, -1.5), .85)
    r.put(islet(1.3, 1.1, seed=6).move(7.4, WATER, 5.6)); r.put(puff_tree(3.4, 41, *BLOSSOM).move(7.4, WATER+.24, 5.6))
    with coarse(.7):
        r.put(boat().turn(y=.55).move(-6.7, WATER+.02, 5.4))
    with coarse(.62):
        gate(r)
    with coarse(.8):
        hills(r, ((27, 13, 9.5, 5.0, '#3a3aa8', '#6a68e0'), (42, 14, 14., 9.5, '#4a48b8', '#8a7cf0'), (62, 14, 22., 17., '#6a5cc8', '#a890f4')), 14, lift=-1.6)
    r.write('moon_court.glb', reach=.9, samples=32, no_bake=('Glow', 'Distant'))
    return lamps


def sky_lantern():
    r = Room('SkyLantern')
    r.put(turned_('Glow', [(.13, 0), (.19, .10), (.215, .24), (.18, .39), (.09, .46), (0, .47)], lambda v: mix('#fff0b0', '#ff7a30', ease(.0, .46, v[:, 1])), 16, 16)+ring('Gilt', .135, .022, GOLD, 18, 6))
    r.write('sky_lantern.glb', bake=False)


if __name__ == '__main__':
    lamps = court(); sky_lantern()
    print('lamps', ','.join('Vector3(%.2f,%.2f,%.2f)' % (l[0], l[1], l[2]) for l in lamps))
