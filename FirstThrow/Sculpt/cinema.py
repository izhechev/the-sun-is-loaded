# The secret room: an old picture palace that nobody has found for a long time. The film still runs. The screen, the carpet and the beam of
# the projector are shaders; everything else is in here. The bag in the middle is where the treasure comes out.
from toy import *
from items import small_sun, star

RED, WINE, PLUM, DPLUM, GOLD, CREAM, NAVY, TEAL = '#f0304a', '#a3123a', '#7a3aa8', '#4a1f78', '#ffc23c', '#fff0d2', '#1c1650', '#2ec4b6'
X, Z0, Z1, H = 5.4, -5.2, 10.4, 5.9
SCREEN = (0, 3.15, 6.2, 3.55)      # middle and size
rng = random.Random(41)


def popcorn(k, seed, faces=170):
    """One popped kernel."""
    q = random.Random(seed)
    lumps = [(0, 0, 0, .55*k)]
    for i in range(5):
        a = i*2.39996+seed; y = 1-2*(i+.5)/5; w = sqrt(max(0, 1-y*y))
        lumps.append((.55*k*w*cos(a), .50*k*y, .55*k*w*sin(a), k*q.uniform(.36, .52)))
    return blob('Snow', lumps, lambda v: mix('#ffcf78', '#fffaf0', ease(.42*k, .78*k, np.linalg.norm(v, axis=1))), .16*k, .13*k, faces)


def heap(rx, rz, high, k, n, seed, faces=170):
    """A pile of popcorn: a round mound with single ones all over it."""
    q = random.Random(seed)
    o = ball('Snow', rx*.92, high*.90, rz*.92, two('#ffd88a', '#fff4dc', 0, high), 22, 7, 0.)
    kinds = [popcorn(k*q.uniform(.85, 1.15), seed*10+i, faces) for i in range(5)]
    for i in range(n):
        d = sqrt((i+.4)/n); a = i*2.39996+seed
        y = high*sqrt(max(0, 1-d*d*.96))
        o += kinds[i % 5].turn(x=q.uniform(0, 6), y=q.uniform(0, 6)).move(rx*d*cos(a), y*.93, rz*d*sin(a))
    return o


def curtain(side):
    """Seven fat folds, tied to the side with a golden rope."""
    o = Shape()
    for i in range(8):
        t = i/7
        top = 3.02+2.36*t; tie = 4.18+.86*t; foot = 3.88+1.36*t
        path = smooth_path([(side*top, H+.05, 0), (side*(top*.55+tie*.45), 4.0, .05), (side*tie, 2.05, .08), (side*(tie*.5+foot*.5), 1.2, .05), (side*foot, .12, 0)], 22)
        r = np.interp(np.linspace(0, 1, 23), [0, .30, .62, .74, 1], [.235, .215, .125, .165, .225])
        o += sausage('Cloth', path+np.array([0, 0, .10*(i % 2)]), r, lambda v: mix(WINE, '#ff4a5e', ease(-.12, .24, v[:, 2])*.8+.2*ease(0, 4, v[:, 1])), 12)
    o += sausage('Gilt', smooth_path([(side*4.05, 2.02, .06), (side*4.35, 1.92, .34), (side*4.85, 1.92, .36), (side*5.20, 2.06, .10)], 14), .085, GOLD, 10)
    o += ball('Gilt', .15, .15, .13, GOLD, 16, 10).move(side*4.55, 1.90, .40)+turned_('Gilt', [(0, -.62), (.12, -.60), (.13, -.40), (.05, -.16), (.06, 0)], GOLD, 14, 14).move(side*4.55, 1.86, .40)
    return o


def valance():
    """Round swags along the top, with a golden fringe."""
    o = sausage('Gilt', [(-X, H-.12, .30), (X, H-.12, .30)], .15, GOLD, 12)
    n = 7
    for i in range(n):
        x = -X+2*X*(i+.5)/n; w = X/n*1.10
        o += grid('Cloth', lambda u, v, x=x, w=w: (x+(u*2-1)*w, H-.14-(.95*(1-(u*2-1)**2)**.8+.10)*v, .26+.20*sin(pi*v)**.8+.05*cos(v*21)), 14, 16, lambda v: mix(WINE, '#ff5a6a', ease(.26, .48, v[:, 2])))
        o += sausage('Gilt', [(x+(u*2-1)*w, H-.18-(.95*(1-(u*2-1)**2)**.8+.10), .30) for u in np.linspace(.01, .99, 15)], .055, GOLD, 8)
    for i in range(n+1):
        o += ball('Gilt', .15, .15, .13, GOLD, 14, 9).move(-X+2*X*i/n, H-.26, .42)
    return o


def frame():
    """The screen has a frame with a row of bulbs."""
    cx, cy, w, h = SCREEN[0], SCREEN[1], SCREEN[2]/2+.16, SCREEN[3]/2+.16
    k = .34
    pts = []
    for sx, sy, a0 in ((1, 1, 0), (-1, 1, pi/2), (-1, -1, pi), (1, -1, 3*pi/2)):
        pts += [(cx+sx*(w-k)+k*cos(a0+pi/2*j/7), cy+sy*(h-k)+k*sin(a0+pi/2*j/7), 0) for j in range(8)]
    o = tube('Gilt', pts, .17, GOLD, 12, True)+tube('Gloss', [(cx+(x-cx)*.955, cy+(y-cy)*.93, .06) for x, y, z in pts], .055, CREAM, 8, True)
    line = np.array(pts+pts[:1]); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(line, axis=0), axis=1))]
    n = 44
    for i in range(n):
        s = d[-1]*i/n
        x = np.interp(s, d, line[:, 0]); y = np.interp(s, d, line[:, 1])
        o += ball('Glow', .062, .062, .05, '#ffd890' if i % 2 else '#fff4d8', 9, 7).move(x, y, .165)
    # A moon and a sun on top of it, back to back.
    top = cy+h+.10
    t = np.linspace(.8, tau-.8, 20)
    o += sausage('Gilt', [(-.40+.21*cos(a)*-1, top+.24+.21*sin(a), .06) for a in t], .11*np.sin(np.linspace(.12, pi-.12, 20))**.8, '#dfe6ff', 11)
    o += small_sun(.19, GOLD, '#fff0a8', n=10).move(.34, top+.24, .06)
    return o


def seat():
    """One chair, with its back toward you."""
    r = Room('Seat')
    o = bun('Cloth', .80, .26, .66, RED, .95, 9, .10).move(0, .46, -.10)
    o += bun('Cloth', .82, .86, .24, two(WINE, RED, .4, 1.3), .95, 9, .16).turn(x=.12).move(0, .92, .28)
    o += sausage('Gilt', smooth_path([(-.37, .56, .33), (-.38, 1.05, .42), (-.22, 1.36, .46), (0, 1.42, .47), (.22, 1.36, .46), (.38, 1.05, .42), (.37, .56, .33)], 24), .036, GOLD, 8)
    for s in (-1, 1):
        o += bun('Wood', .13, .13, .62, '#d9823e', .95, 6).move(s*.47, .74, -.02)+bun('Gloss', .12, .66, .40, DPLUM, .8, 6).move(s*.47, .36, .06)
    o += ball('Gilt', .11, .11, .035, GOLD, 16, 8).move(0, 1.02, .545)+star('Gloss', .060, CREAM, 5, .3, .5).move(0, 1.02, .575)
    r.put(o)
    r.write('seat.glb', reach=.5, samples=32)


def wall(depth, side):
    """Tall cushions with golden buttons, and moons that give light."""
    o = Shape()
    n = 11
    step = depth/n
    for i in range(n):
        z = Z0+step*(i+.5)
        o += bun('Cloth', .30, 3.0, step*.97, PLUM if i % 2 else '#6a2f98', .9, 6, .20).move(side*X, 2.55, z)
        o += bun('Wood', .34, .86, step*.97, '#c8703a' if i % 2 else '#b8602f', .8, 6, .12).move(side*X, .50, z)
        for y in (1.6, 2.55, 3.5):
            o += ball('Gilt', .035, .055, .055, GOLD, 9, 7).move(side*(X-.19), y, z)
    for y, r in ((.98, .10), (4.12, .12)):
        o += sausage('Gilt', [(side*(X-.06), y, Z0), (side*(X-.06), y, Z1)], r, GOLD, 10)
    o += grid('Cloth', lambda u, v: (side*(X-.02), 4.1+1.9*v, Z0+depth*u), 6, 3, DPLUM)
    for z in (-1.1, 2.9, 6.9):
        t = np.linspace(.75, tau-.75, 20)
        o += sausage('Glow', [(side*(X-.30), 2.62+.26*sin(a), z+.26*cos(a)) for a in t], .125*np.sin(np.linspace(.12, pi-.12, 20))**.8, '#ffd27a', 11)
        o += ball('Gilt', .10, .16, .16, GOLD, 14, 9).move(side*(X-.16), 2.62, z)+star('Gilt', .11, GOLD, 5, .35, .5).turn(y=-side*pi/2).move(side*(X-.30), 2.62, z)
    return o


def poster(kind):
    """What has been showing. A frame with a picture made of a few round shapes."""
    w, h = .92, 1.34
    o = bun('Gilt', w+.20, h+.20, .12, GOLD, .7, 7)+bun('Gloss', w, h, .14, ('#2a2a9a', '#0f7a8a', '#e0563a')[kind], .5, 7).move(0, 0, .02)
    if kind == 0:
        o += small_sun(.21, GOLD, '#fff0a8', n=9).move(-.10, -.18, .10)
        t = np.linspace(.75, tau-.75, 18)
        o += sausage('Gloss', [(.16+.20*cos(a), .30+.20*sin(a), .10) for a in t], .10*np.sin(np.linspace(.12, pi-.12, 18))**.8, '#eef2ff', 10)
    elif kind == 1:
        o += ball('Gloss', .26, .18, .08, '#ff7a5a', 18, 9).move(0, -.10, .09)
        for s in (-1, 1):
            o += sausage('Gloss', [(s*.24, -.04, .1), (s*.36, .16, .1), (s*.26, .30, .1)], [.045, .05, .085], '#ff7a5a', 8, 8)+ball('Gloss', .055, .065, .04, '#ffffff', 10, 7).move(s*.09, .10, .12)+ball('Gloss', .02, .035, .02, NAVY, 7, 5).move(s*.08, .10, .16)
    else:
        o += popcorn(.24, 5, 260).move(.0, .16, .14)+bun('Gloss', .46, .42, .12, CREAM, .5, 6).move(0, -.26, .10)
        for x in (-.14, .0, .14):
            o += bun('Gloss', .07, .42, .13, RED, .5, 5).move(x, -.26, .115)
    for x in (-.26, 0, .26):
        o += ball('Gloss', .085, .022, .02, CREAM, 9, 6).move(x, -.56, .10)
    return o


def machine():
    """The popcorn cart: glass, a kettle, a striped roof and two big wheels."""
    o = bun('Gloss', 1.30, .80, .86, two('#b81838', RED, .4, 1.2), .5, 10).move(0, .86, 0)
    for x in (-.42, -.14, .14, .42):
        o += bun('Gloss', .14, .60, .06, CREAM, .8, 5).move(x, .86, .435)
    o += bun('Gilt', 1.46, .11, 1.0, GOLD, .95, 8).move(0, 1.30, 0)
    o += heap(.56, .34, .46, .105, 46, 3).move(0, 1.33, .02)
    for sx in (-1, 1):
        for sz in (-1, 1):
            o += sausage('Gilt', [(sx*.62, 1.32, sz*.38), (sx*.62, 2.26, sz*.38)], .040, GOLD, 9)
    o += bun('Glass', 1.24, .92, .76, '#e8f4ff', .2, 5).move(0, 1.80, 0)
    # The kettle hangs from the roof and is still full.
    o += sausage('Gilt', [(.22, 2.30, 0), (.22, 2.08, 0)], .030, GOLD, 8)+turned_('Gilt', [(0, 0), (.17, .02), (.21, .13), (.17, .22), (0, .21)], '#ff9a4a', 20, 16).turn(z=.5).move(.24, 1.88, 0)+popcorn(.10, 7, 200).move(.12, 2.06, .02)
    n = 10
    for i in range(n):
        x = -.80+1.60*(i+.5)/n
        tone = RED if i % 2 else CREAM
        o += grid('Cloth', lambda u, v, x=x: (x+(u-.5)*1.60/n*1.04, 2.34+.36*cos(v*pi/2)-.05*sin(pi*u)*0, .62*sin(v*pi/2)*1.0), 4, 8, tone)+grid('Cloth', lambda u, v, x=x: (x+(u-.5)*1.60/n*1.04, 2.34+.36*cos(v*pi/2), -.62*sin(v*pi/2)), 4, 8, tone).flip()
        for s in (-1, 1):
            o += ball('Cloth', .083, .10, .035, tone, 10, 7).move(x, 2.31, s*.62)
    o += sausage('Gilt', [(-.80, 2.70, 0), (.80, 2.70, 0)], .050, GOLD, 9)
    o += popcorn(.27, 11, 420).move(0, 2.98, 0)
    for s in (-1, 1):
        wheel = ring('Gilt', .38, .055, GOLD, 30, 10)+ring('Gloss', .30, .030, RED, 26, 8)+ball('Gilt', .09, .06, .09, GOLD, 14, 8)
        for k in range(4):
            wheel += sausage('Gloss', [(.33*cos(k*pi/4), 0, .33*sin(k*pi/4)), (-.33*cos(k*pi/4), 0, -.33*sin(k*pi/4))], .026, RED, 7)
        o += wheel.turn(z=pi/2).move(s*.74, .42, .10)
    o += ball('Glow', .10, .10, .10, '#ffe0a0', 14, 9).move(-.30, 2.20, .05)
    return o


def bag():
    """A paper bag as high as your chest, full to the brim. In the middle of it something glitters."""
    n, m = 64, 16
    v, c = [], []
    for j in range(m+1):
        t = j/m
        for i in range(n):
            a = tau*i/n
            sq = 1/max(abs(cos(a)), abs(sin(a)))
            k = (.40+.17*t)*(.72+.28*min(sq, 1.32))
            y = 1.10*t+(.055*cos(a*16) if j == m else (.028*cos(a*16) if j == m-1 else 0))
            v.append((k*cos(a), y, -k*sin(a)))
            c.append(rgb(RED) if int((a/tau*16+.5) % 16) % 2 else rgb(CREAM))
    f = [(j*n+i, j*n+(i+1) % n, (j+1)*n+(i+1) % n, (j+1)*n+i) for j in range(m) for i in range(n)]
    s = make('Gloss', v, f, '#ffffff'); k_, a_, b_, _, d_ = s.parts[0]
    s.parts[0] = (k_, a_, b_, np.array(c), d_)
    o = s+tube('Gloss', [v[m*n+i] for i in range(n)], .024, CREAM, 7, True)+ball('Snow', .50, .20, .50, '#ffe2a0', 20, 6, 0.).move(0, .82, 0)
    badge = ball('Gilt', .20, .20, .06, GOLD, 26, 9)+star('Gloss', .12, RED, 5, .35, .5).move(0, 0, .05)
    return o+badge.move(0, .60, .515)


def projector():
    """It stands in its window high up in the back wall and never stops."""
    o = bun('Gloss', 1.0, .74, .86, '#3a3f8a', .5, 9)+bun('Gilt', 1.08, .12, .94, GOLD, .95, 7).move(0, -.38, 0)
    o += turned_('Gilt', [(.20, 0), (.21, .22), (.16, .26), (.16, .44), (.20, .48), (.19, .56), (.13, .54)], GOLD, 22, 22).turn(x=-pi/2).move(0, .02, -.40)
    o += ball('Glow', .135, .135, .06, '#f4f8ff', 18, 9).move(0, .02, -.90)
    for x, y, r_ in ((-.30, .70, .40), (.42, .62, .34)):
        reel = ring('Gilt', r_, .05, GOLD, 30, 9)+ball('Gloss', r_*.92, .05, r_*.92, '#2a2440', 26, 6)+ball('Gilt', .08, .08, .08, GOLD, 12, 8)
        for k in range(3):
            reel += sausage('Gilt', [(0, .04, 0), (r_*cos(tau*k/3+.4), .04, r_*sin(tau*k/3+.4))], .035, GOLD, 7)
        o += reel.turn(z=pi/2).move(x*.0+(-.0), 0, 0).turn(y=0).move(x*.3, y, x)
    return o


def fan(kind):
    """Somebody left a friend in the seat."""
    if kind == 0:
        o = small_sun(.22, GOLD, '#ffe48a', n=10)
    elif kind == 1:
        o = star('Skin', .32, '#ff7a6a', 5, .60, .55)
    else:
        o = ball('Skin', .25, .22, .20, '#8a6cf0', 20, 12)+ball('Skin', .10, .20, .06, '#a88cff', 10, 8).turn(z=.4).move(.12, .26, 0)+ball('Skin', .10, .20, .06, '#a88cff', 10, 8).turn(z=-.4).move(-.12, .26, 0)
    # Glasses for films in three dimensions.
    z = .20
    for s, t in ((-1, '#ff3a4a'), (1, '#3ab4ff')):
        o += bun('Gloss', .155, .115, .05, '#ffffff', .6, 6).move(s*.085, .03, z)+bun('Glow', .115, .078, .05, t, .6, 6).move(s*.085, .03, z+.012)
    return o


def cinema():
    r = Room('Cinema')
    depth = Z1-Z0
    # The end with the screen.
    r.put(grid('Cloth', lambda u, v: ((u*2-1)*X, H*v, Z0), 8, 6, DPLUM))
    r.put(frame().move(0, 0, Z0+.22))
    for s in (-1, 1):
        r.put(curtain(s).move(0, 0, Z0+.60))
    r.put(valance().move(0, 0, Z0+.72))
    stage = bun('Wood', 2*X, .62, 1.9, '#c8703a', .5, 9).move(0, .26, Z0+.95)+sausage('Gilt', [(-X, .56, Z0+1.88), (X, .56, Z0+1.88)], .09, GOLD, 10)
    for i in range(9):
        x = -4.4+1.1*i
        stage += ball('Gilt', .19, .16, .13, GOLD, 14, 7, 0., 1.).move(x, .56, Z0+1.72)+ball('Glow', .085, .085, .085, '#ffe0a0', 10, 7).move(x, .64, Z0+1.60)
    r.put(stage)
    with coarse(.85):
        for s in (-1, 1):
            r.put(wall(depth, s))
    for side, z, k in ((-1, .9, 0), (1, .9, 2), (-1, 4.9, 1), (1, 4.9, 0), (1, 8.7, 1), (-1, 8.7, 2)):
        r.put(poster(k).turn(y=-side*pi/2).move(side*(X-.24), 2.62, z))
    # A night sky under the roof.
    r.put(grid('Cloth', lambda u, v: ((u*2-1)*X, H+.55*sin(pi*u), Z0+depth*v), 14, 6, lambda v: mix('#1a1450', '#3a2a8a', ease(H, H+.55, v[:, 1]))).flip())
    for i in range(54):
        x, z = rng.uniform(-X*.92, X*.92), rng.uniform(Z0+1., Z1-.4)
        k = rng.uniform(.030, .062)
        r.put(ball('Glow', k, k*.6, k, rng.choice(('#fff4d0', '#cfe0ff', '#ffd6f0')), 7, 5).move(x, H+.55*sin(pi*(x/X+1)/2)-.04, z))
    r.put(sausage('Gilt', [(-X+.05, H-.02, Z0), (-X+.05, H-.02, Z1)], .14, GOLD, 10)+sausage('Gilt', [(X-.05, H-.02, Z0), (X-.05, H-.02, Z1)], .14, GOLD, 10))
    # The back: the window of the projector, and the hole you came through.
    back = Shape()
    for i in range(9):
        x = -X+2*X*(i+.5)/9
        back += bun('Cloth', 2*X/9*.97, 3.0, .30, PLUM if i % 2 else '#6a2f98', .9, 6, .20).move(x, 2.55, 0)+bun('Wood', 2*X/9*.97, .86, .34, '#c8703a', .8, 6, .12).move(x, .50, 0)
    back += grid('Cloth', lambda u, v: ((u*2-1)*X, 4.0+2*v, .02), 6, 3, DPLUM).flip()+sausage('Gilt', [(-X, 4.12, -.06), (X, 4.12, -.06)], .12, GOLD, 10)
    r.put(back.move(0, 0, Z1))
    hole = ball('Void', 1.06, 1.12, .10, '#120a24', 30, 10).move(0, 1.12, -.22)
    q = random.Random(6)
    for i in range(18):
        a = tau*i/18
        k = q.uniform(.17, .27)
        hole += pebble('Stone', k*1.1, k*.9, k*.9, '#8a78c8', '#d8ccff', i).move(1.10*cos(a), max(.12, 1.12+1.14*sin(a)), -.26)
    for i in range(12):
        k = q.uniform(.08, .20)
        hole += pebble('Stone', k*1.2, k*.8, k, '#8a78c8', '#d8ccff', 60+i).move(q.uniform(-1.5, 1.5), k*.4, -q.uniform(.4, 1.3))
    r.put(hole.move(0, 0, Z1))
    r.put(projector().move(0, 4.02, Z1-.55))
    r.put((bun('Wood', 1.9, .16, 1.3, '#d9823e', .9, 7)+sausage('Gilt', [(-.86, -.08, .5), (-.5, -.7, .62)], .06, GOLD, 8)+sausage('Gilt', [(.86, -.08, .5), (.5, -.7, .62)], .06, GOLD, 8)).move(0, 3.52, Z1-.62))
    r.put(machine().turn(y=-.62).move(3.05, 0, .15))
    for i in range(26):
        a = rng.uniform(0, tau); d = rng.uniform(.75, 2.3)
        x, z = d*cos(a), 2.5+d*sin(a)
        if abs(x) < 4.6:
            r.put(popcorn(.075, 90+i, 90).turn(x=rng.uniform(0, 6), y=rng.uniform(0, 6)).move(x, .06, z))
    for x, z, k in ((3.35, 4.0, 0), (-3.35, 5.8, 2), (2.35, 7.6, 1)):
        r.put(fan(k).turn(x=-.10, y=pi).move(x, .84, z-.06))
    r.node('Bag', (0, 0, 2.42)); r.put(bag(), 'Bag')
    r.node('Heap', (0, .98, 0), 'Bag'); r.put(heap(.56, .56, .34, .115, 60, 8, 150), 'Heap')
    r.write('cinema.glb', reach=1.1, samples=40)


if __name__ == '__main__':
    seat(); cinema()
