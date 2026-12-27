# What only one look of the Glasshouse has. Night Garden: glowing mushrooms and bell flowers. Frost House: icicles, ice, snow and somebody made of it.
from kit import *
from court_looks import ribbon


def mushroom(h, r, seed, cap=('#0a3c5c', '#35e0d0'), gill='#8dfff0'):
    """A tall one with a hat that glows from below."""
    q = random.Random(seed)
    lean = np.array([q.uniform(-.16, .16)*h, 0, q.uniform(-.16, .16)*h])
    path = smooth_path([(0, -.05, 0), lean*.15+(0, h*.35, 0), lean*.55+(0, h*.7, 0), lean+(0, h, 0)], 12)
    o = tube('Skin', path, np.interp(np.linspace(0, 1, 13), [0, .12, .6, 1], [r*.34, r*.21, r*.15, r*.17]), lambda v: mix('#1c4a5a', '#bff4ea', ease(0, h, v[:, 1])*(.7+.3*np.sin(np.arctan2(v[:, 2], v[:, 0])*9+v[:, 1]*7))), 12)
    hat = lathe('Crystal', [(0, r*.60), (r*.30, r*.565), (r*.62, r*.42), (r*.86, r*.18), (r*.985, -.06*r), (r*1.0, -.15*r), (r*.95, -.19*r)][::-1], [cap[1], cap[1], mix(cap[0], cap[1], .75), mix(cap[0], cap[1], .35), cap[0], cap[0], mix(cap[0], '#ffffff', .12)], 34, cap=False)
    # Gills, thin and bright.
    hat += grid('Glow', lambda u, v: ((r*.17+r*.79*v)*cos(tau*u), -.17*r+.10*r*(1-v)+(.028*r if int(u*88+.5) % 2 else 0), -(r*.17+r*.79*v)*sin(tau*u)), 88, 3, lambda v: mix(gill, cap[0], ease(r*.25, r*1.05, np.hypot(v[:, 0], v[:, 2]))), True)
    for i in range(int(9+r*9)):
        a = i*2.399963+q.uniform(-.2, .2); t = sqrt((i+.6)/(10+r*9))
        rad = r*.93*t
        y = np.interp(rad/r, [0, .30, .62, .86, .985], [.60, .565, .42, .18, -.06])*r
        s = r*q.uniform(.045, .085)
        n = np.array([cos(a)*t*1.1, 1.05-t*.6, -sin(a)*t*1.1]); n /= np.linalg.norm(n)
        o_ = ball('Glow', s, s*.35, s, gill, 9, 4, 0., 1.)
        hat += o_.aim((rad*cos(a), y, -rad*sin(a)), np.cross(n, (1, .1, 0)), n)
    # A few threads hang from the rim.
    for i in range(9):
        a = tau*i/9+.2
        long = r*q.uniform(.18, .42)
        hat += tube('Glow', [(r*.97*cos(a), -.17*r, -r*.97*sin(a)), (r*.98*cos(a), -.17*r-long, -r*.98*sin(a))], [.006, .004], gill, 4)+ball('Glow', .015, .019, .015, '#ffffff', 7, 5).move(r*.98*cos(a), -.17*r-long, -r*.98*sin(a))
    tilt = (path[-1]-path[-2])/np.linalg.norm(path[-1]-path[-2])
    return o+hat.turn(x=tilt[2]*.9, z=-tilt[0]*.9).move(*path[-1])


def troop(seed, tones, sizes):
    q = random.Random(seed)
    o = Shape()
    for i, (h, r) in enumerate(sizes):
        a, d = i*2.399963, .26*sqrt(i)*(1+.5*i/len(sizes))
        o += mushroom(h, r, seed*10+i, *tones[i % len(tones)]).move(d*cos(a), 0, d*sin(a))
    return o


def bells(seed, long, n):
    """A vine of flowers that only open at night."""
    q = random.Random(seed)
    path = smooth_path([(0, 0, 0), (.08, -long*.3, .05), (-.06, -long*.65, -.04), (.04, -long, .02)], 20)
    o = tube('Leaf', path, np.linspace(.016, .006, 21), '#1c5a3a', 5)
    for i in range(n):
        t = (i+.7)/n
        at = path[int(t*20)]
        a = i*2.4+q.uniform(-.3, .3)
        d = np.array([cos(a), 0, sin(a)])
        k = q.uniform(.75, 1.15)*(1.1-.3*t)
        end = at+d*.13*k+(0, -.07*k, 0)
        o += tube('Leaf', smooth_path([at, at+d*.08*k+(0, .03, 0), end], 5), .006, '#1c5a3a', 4)
        flower = lathe('Petal', [(.012*k, .0), (.030*k, -.03*k), (.040*k, -.09*k), (.058*k, -.135*k), (.105*k, -.165*k), (.118*k, -.158*k)], ['#2a1a6a', '#5a3ad0', '#8a5cff', '#c08cff', '#f0c8ff', '#ffe6ff'], 20, flutes=5, depth=.20, cap=False)
        flower += ball('Glow', .017*k, .040*k, .017*k, '#d8ff9a', 9, 6).move(0, -.11*k, 0)
        o += flower.turn(x=d[2]*.35, z=-d[0]*.35).move(*end)
        o += ribbon('Leaf', [at, at-d*.10*k+(0, .02, 0), at-d*.20*k+(0, -.05, 0)], [.004, .026*k, .002], '#1f6a44')
    return o


def night():
    r = Room('mushrooms'); r.put(troop(4, [(('#0a3c5c', '#35e0d0'), '#8dfff0')], [(2.15, .62), (1.35, .42), (.95, .34), (1.65, .36), (.55, .24), (.72, .20), (.36, .15)])); r.write('mushrooms.glb', reach=.3)
    r = Room('mushrooms_pink'); r.put(troop(9, [(('#4a0c5a', '#e04cd8'), '#ffb0f4'), (('#2a1470', '#8a6cff'), '#d0c0ff')], [(1.05, .40), (.62, .30), (.78, .22), (.42, .24), (.30, .14)])); r.write('mushrooms_pink.glb', reach=.25)
    r = Room('night_bells'); r.put(bells(3, 1.9, 9)); r.write('night_bells.glb', reach=.2, samples=32)


def icicle(long, r, seed):
    q = random.Random(seed)
    n = 7
    prof = [(max(.0015, r*(1-k/n)**1.15*(1+.16*sin(k*2.6+seed))), -long*k/n) for k in range(n+1)]
    return lathe('Ice', prof[::-1], [mix('#e8fbff', '#8fc8e8', k/n) for k in range(n+1)][::-1], 8, cap=False)


def fringe(seed, wide, most):
    """A row of icicles under a lip of snow."""
    q = random.Random(seed)
    o = tube('Snow', [(-wide/2, .02, 0), (-wide*.2, .045, .01), (wide*.15, .035, .01), (wide/2, .02, 0)], [.050, .085, .080, .050], '#f2f8ff', 9).size(1, .75, 1)
    x = -wide/2+.03
    while x < wide/2:
        o += icicle(most*q.uniform(.18, 1.)**1.5+.06, q.uniform(.016, .040), q.randrange(99)).move(x, .0, q.uniform(-.02, .03))
        x += q.uniform(.035, .10)
    return o


def drift_of_snow(rx, rz, h, seed):
    q = random.Random(seed)
    a1, a2, a3 = (q.uniform(0, tau) for _ in range(3))
    def at(u, v):
        a = tau*u
        r = v*(1+.13*sin(a*3+a1)+.08*sin(a*5+a2))
        return (rx*r*cos(a), h*max(0, 1-v*v)**1.3*(1+.16*sin(a*2+a3)*v)-.03*v, -rz*r*sin(a))
    return grid('Snow', at, 34, 9, lambda v: mix('#c4dcf0', '#ffffff', ease(-.02, h*.9, v[:, 1])), True)


def snowman():
    """Nobody remembers building him."""
    coal, wood = '#0a0a10', '#2e1e16'
    o = ball('Snow', .40, .37, .40, '#eef6ff', 26, 16).move(0, .30, 0)+ball('Snow', .295, .275, .29, '#f4faff', 24, 15).move(.02, .82, .0)
    o += drift_of_snow(.62, .56, .13, 3)
    head = ball('Snow', .225, .215, .220, '#fbfdff', 26, 16)
    for s in (-1, 1):
        head += ball('Void', .040, .047, .022, coal, 12, 7).turn(z=s*.5).move(s*.082, .040, .196)
        head += ball('Glow', .0125, .0125, .010, '#7fe4ff', 8, 5).move(s*.078, .036, .218)
        head += tube('Wood', [(s*.030, .082, .214), (s*.085, .112, .196), (s*.136, .140, .160)], [.012, .015, .006], wood, 6)
    # A broken carrot and a mouth full of ice.
    head += lathe('Skin', [(.0, .0), (.040, .01), (.032, .09), (.021, .17), (.017, .205), (0, .20)][::1], ['#a8480c', '#ff8a24', '#ff8a24', '#f07818', '#e06810', '#ffb060'], 11).turn(x=pi/2-.1).move(0, -.018, .195)
    for i in range(11):
        t = (i-5)/5
        x, y = .115*t, -.088+.036*t*t-(.012 if i % 2 else 0)
        z = .212-.075*t*t
        head += ball('Void', .017, .020, .012, coal, 8, 5).move(x, y, z-.004)
        if 0 < i < 10:
            head += lathe('Ice', [(.0085, 0), (.006, -.022), (.0008, -.050-.012*(i % 3))][::-1], '#dff6ff', 6, cap=False).move(x, y+.010, z+.006)
    # A top hat that has seen better days.
    hat = lathe('Cloth', [(.29, 0), (.295, .012), (.175, .022), (.165, .10), (.172, .27), (.178, .30), (0, .29)], ['#14141c', '#1c1c26', '#1c1c26', '#191922', '#22222e', '#2a2a36', '#22222e'], 26)
    hat += ring('Cloth', .170, .016, '#7a1424', 26, 6, 1.8).move(y=.055)+drift_of_snow(.15, .15, .05, 8).move(0, .29, 0)
    head += hat.turn(z=-.16, x=-.12).move(.015, .165, -.02)
    o += head.turn(y=.0, z=.05).move(.02, 1.23, .01)
    # Arms like claws.
    for s in (-1, 1):
        arm = smooth_path([(s*.24, .88, .02), (s*.46, 1.02, .10), (s*.62, .98, .26), (s*.70, 1.12, .36)], 10)
        o += tube('Wood', arm, np.linspace(.024, .011, 11), wood, 6)
        for k in range(4):
            b = (k-1.5)*.42
            tip = arm[-1]+np.array([s*.05*cos(b)+.09*sin(b), .10*cos(b), .13])
            o += tube('Wood', [arm[-1], (arm[-1]+tip)/2+(0, .035, 0), tip], [.010, .008, .002], wood, 5)
    for y in (.72, .84, .95):
        o += ball('Void', .021, .021, .014, coal, 8, 5).move(.02, y, .285-.12*abs(y-.82))
    return o


def frost():
    r = Room('icicles'); r.put(fringe(5, 1.5, .85)); r.write('icicles.glb', reach=.2)
    r = Room('snowman'); r.put(snowman()); r.write('snowman.glb', reach=.3)
    r = Room('frost_house')
    q = random.Random(17)
    # Snow has blown in along the walk, and ice has grown out of the pond.
    for i, (x, z, rx, rz, h) in enumerate(((-3.55, -1.6, .9, 1.5, .30), (3.6, -1.2, .85, 1.7, .32), (-3.75, 1.7, .7, 1.3, .22), (3.8, 2.3, .75, 1.2, .24), (-3.7, 5.2, .7, 1.7, .22), (3.75, 6.0, .7, 1.6, .22), (-2.3, -2.9, 1.3, .55, .20), (1.9, -2.95, 1.6, .55, .22), (-3.6, 9.2, .8, 1.4, .26), (3.6, 9.4, .8, 1.3, .26), (0, 10.9, 2.6, .6, .20))):
        r.put(drift_of_snow(rx, rz, h, i+20).move(x, .0, z))
    for i, (x, z, n, s) in enumerate(((-5.1, -2.6, 9, 1.35), (5.0, -3.0, 10, 1.45), (-1.7, -5.2, 7, .85), (2.2, -5.6, 7, .95), (-6.0, 2.0, 7, 1.0), (6.1, 1.4, 7, 1.1), (-5.6, 6.6, 6, .9), (5.7, 7.0, 6, .9))):
        for k in range(n):
            a, d = k*2.4, .19*sqrt(k)*s
            r.put(crystal('Ice', s*q.uniform(.35, 1.15)*(1.35 if k == 0 else 1.), s*q.uniform(.07, .15), '#5aa8d8', '#e6fbff', 6, i*20+k).turn(x=.55*d*sin(a)+q.uniform(-.1, .1), z=-.55*d*cos(a)+q.uniform(-.1, .1)).move(x+d*cos(a), -.18, z+d*sin(a)))
        r.put(drift_of_snow(.55*s, .5*s, .12, i+60).move(x, -.15, z))
    r.write('frost_house.glb', reach=.5)


if __name__ == '__main__':
    import sys
    for name in sys.argv[1:] or ['night', 'frost']:
        globals()[name]()
