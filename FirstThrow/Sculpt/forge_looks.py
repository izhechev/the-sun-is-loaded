# What only one look of the forge has. Ghost Forge: skulls on pikes and the ghosts they belong to. Poison Forge: glass vats, barrels and slime.
from kit import *
from clay import Clay, CUT, Hide, lighten, turned, noise, ridges, lines, _normals

BONE = ('#4a3d2c', '#d9cca6')


def skinned(finish, h, faces, colour):
    """Fine clay, painted, then made light. `colour` gets the fine points, their bend and their facing."""
    tone = colour(h.v, h.height(10), h.normal())
    low = lighten(h, faces)
    from scipy.spatial import cKDTree
    near = cKDTree(h.v).query(low.v, k=6)[1]
    return Shape([(finish, low.v, [tuple(int(i) for i in q) for q in low.f], tone[near].mean(1), True)])


def skull(faces=5200):
    """Bigger than life and in a bad mood: slanted sockets, a deep brow and an open jaw."""
    c = Clay((-.16, -.22, -.20), (.16, .20, .20), .0034)
    c.egg((0, .055, -.030), (.104, .108, .128)).egg((0, .070, .030), (.086, .080, .080), k=.03)
    for s in (-1, 1):
        c.rope([(0, .018, .104), (s*.040, .040, .102), (s*.082, .070, .066)], [.020, .020, .013], k=.022, n=8)
        c.egg((s*.068, -.026, .066), (.028, .019, .032), turned(z=s*-.35), k=.024)
        c.rope([(s*.078, -.026, .050), (s*.094, -.010, .0), (s*.094, .0, -.045)], [.014, .010, .010], k=.012, n=6)
    c.egg((0, -.052, .066), (.046, .036, .042), k=.026)
    for s in (-1, 1):
        c.egg((s*.041, .008, .102), (.033, .023, .046), turned(z=s*.42), k=.010, op=CUT)
        c.egg((s*.030, -.002, .100), (.020, .018, .044), k=.010, op=CUT)
        c.egg((s*.116, .006, .040), (.024, .044, .050), k=.030, op=CUT)
        c.egg((s*.010, -.030, .112), (.010, .018, .030), turned(z=s*.35), k=.004, op=CUT)
    # The jaw hangs open.
    c.rope([(-.084, -.022, -.004), (-.076, -.088, .012), (-.050, -.146, .066), (0, -.164, .096), (.050, -.146, .066), (.076, -.088, .012), (.084, -.022, -.004)], [.012, .016, .018, .021, .018, .016, .012], k=.010, n=26)
    q = random.Random(8)
    for row, y0, way, n in ((0, -.088, -1, 9), (1, -.142, 1, 8)):
        for i in range(n):
            a = (i-(n-1)/2)/(n-1)*2.0
            x, z = .046*sin(a)*1.05, .060+.044*cos(a)
            long = q.uniform(.016, .026)*(1.35 if i in (2, n-3) else 1.)
            c.rope([(x, y0-way*.010, z), (x*1.02, y0+way*long*.5, z+.003), (x*1.02, y0+way*long, z+.001)], [.0078, .0066, .0018], k=.003)
    h = c.hide(3).smooth(3).split()
    h.push(.0016*noise(h.v, .030, 3, seed=4)-.0022*np.exp(-lines(h.v, [smooth_path([(.02, .162, .03), (.045, .130, .075), (.035, .098, .108), (.060, .080, .096)], 24), smooth_path([(-.05, .150, -.03), (-.080, .110, .020), (-.092, .060, .034)], 18)], [.0022, .0020])**2) if False else .0016*noise(h.v, .030, 3, seed=4))
    def bone(v, bend, n):
        k = np.clip(.62+bend*90+.16*noise(v, .05, 3, seed=9), 0, 1)
        deep = ease(.085, .045, v[:, 2])*(np.abs(v[:, 0]) < .075)*(v[:, 1] < .04)*(v[:, 1] > -.06)
        t = mix(BONE[0], BONE[1], k)
        t = t*(1-.35*ease(.0, -.16, v[:, 1]))[:, None]
        return t*(1-.75*np.clip(deep, 0, 1))[:, None]
    return skinned('Bone', h, faces, bone)


def pike(head):
    """A skull on an iron pike. The fire on top of it is a card in the game."""
    o = lathe('Iron', [(.20, 0), (.20, .05), (.10, .09), (.045, .16), (.036, 1.30), (.055, 1.34), (.030, 1.40)], ['#141120', '#2a2636', '#2a2636', '#1d1a28', '#322c40', '#a9502a', '#1d1a28'], 10)
    for k in range(3):
        a = tau*k/3+.5
        o += tube('Iron', smooth_path([(.04*cos(a), .92, .04*sin(a)), (.17*cos(a), 1.02, .17*sin(a)), (.19*cos(a), 1.20, .19*sin(a))], 7), [.020, .019, .018, .016, .012, .008, .004, .001], '#3a3448', 6)
    o += head.size(1.75).turn(x=.10).move(0, 1.62, .02)
    for s in (-1, 1):
        o += ball('Glow', .030, .030, .022, '#bfefff', 10, 6).move(s*.070, 1.632, .125)
    return o


def heap(head, seed, n, spread):
    """A pile of skulls."""
    q = random.Random(seed)
    o = Shape()
    for i in range(n):
        ring_ = 0 if i < 1 else (1 if i < 6 else 2)
        a = q.uniform(0, tau) if ring_ else 0
        d = spread*(0, .52, 1.)[ring_]*q.uniform(.85, 1.1)
        y = (.46, .24, .10)[ring_] if n > 6 else (.30, .08, .08)[ring_]
        o += head.size(1.25*q.uniform(.85, 1.1)).turn(x=q.uniform(-.25, .35), z=q.uniform(-.4, .4)).turn(y=q.uniform(-.9, .9)).move(d*cos(a), y, d*sin(a)*.8)
    return o


def ghost(faces=5200):
    """A wailing sheet of light with hollow eyes, arms stretched out in front."""
    c = Clay((-.55, -1.05, -1.15), (.55, .30, .62), .011)
    c.egg((0, .02, .02), (.150, .185, .165))
    c.rope([(0, -.08, 0), (.01, -.30, -.10), (-.03, -.55, -.32), (.05, -.72, -.62), (-.02, -.78, -.92), (.03, -.74, -1.08)], [.135, .200, .175, .120, .060, .008], k=.10, n=30)
    for s in (-1, 1):
        c.rope([(s*.12, -.19, .0), (s*.27, -.24, .13), (s*.27, -.20, .32), (s*.22, -.13, .42)], [.075, .060, .044, .034], k=.06, n=16)
        for i in range(4):
            b = (i-1.5)*.052
            c.rope([(s*.22+b, -.13, .41), (s*.21+b*1.3, -.115, .49), (s*.20+b*1.5, -.165, .555)], [.0165, .0140, .004], k=.012, n=8)
        # Torn cloth hangs from the arms.
        c.rope([(s*.20, -.24, .05), (s*.30, -.42, .02), (s*.33, -.58, -.12)], [.052, .034, .006], k=.05, n=12)
    fold = lambda x, y, z: .020*np.sin(x*34+3*np.sin(y*7))*np.clip((-.12-y)*3, 0, 1)
    c.swell(fold)
    for s in (-1, 1):
        c.egg((s*.062, .045, .165), (.040, .060, .080), turned(z=s*.38), k=.012, op=CUT)
    c.egg((0, -.082, .165), (.045, .078, .095), k=.012, op=CUT)
    h = c.hide(1).smooth(4)
    def light(v, bend, n):
        hollow = np.zeros(len(v))
        for s in (-1, 1):
            hollow = np.maximum(hollow, np.exp(-(((v[:, 0]-s*.062)/.040)**2+((v[:, 1]-.045)/.058)**2)*1.2)*(v[:, 2] > .02))
        hollow = np.maximum(hollow, np.exp(-((v[:, 0]/.044)**2+((v[:, 1]+.082)/.076)**2)*1.2)*(v[:, 2] > .02))
        k = (1-hollow)*ease(-1.12, -.35, v[:, 2])*(.55+.45*np.clip(.5+bend*26, 0, 1))
        return np.repeat(k[:, None], 3, 1)
    return skinned('Ghost', h, faces, light)


def eyeball(r):
    """Somebody's eye, still awake."""
    o = ball('Gloss', r, r, r, lambda v: mix('#e9e6cf', '#b8483a', ease(.35*r, -.9*r, v[:, 2])*(.55+.45*np.sin(np.arctan2(v[:, 1], v[:, 0])*9+v[:, 2]*20))), 30, 18)
    iris = grid('Glow', lambda u, v: (r*.47*v*cos(tau*u), r*.47*v*sin(tau*u), r*sqrt(max(0, 1-(.47*v)**2))*1.012), 28, 5, lambda v: mix('#f7ff7a', '#4fae10', ease(.08*r, .44*r, np.hypot(v[:, 0], v[:, 1]))), True).size(1, 1, 1)
    slit = grid('Void', lambda u, v: (r*.085*v*cos(tau*u), r*.37*v*sin(tau*u), r*sqrt(max(0, 1-(.37*v)**2))*1.024), 20, 3, '#000000', True)
    o += iris+slit
    q = random.Random(4)
    for i in range(6):
        a = q.uniform(0, tau); w = q.uniform(.25, .5)*r
        path = smooth_path([(w*.3*cos(a), w*.3*sin(a), -r*.95), (w*cos(a), w*sin(a), -r*1.5), (w*1.4*cos(a+.7), w*1.4*sin(a+.7)-.2*r, -r*2.1), (w*cos(a+1.4), w*sin(a+1.4)-.5*r, -r*2.7)], 14)
        o += tube('Gloss', path, np.linspace(r*.15, r*.02, 15), mix('#8a2a24', '#d8705a', q.random()), 7)
    return o


def vat(r, h, inside):
    """A glass tank with brass caps, full of something green, and something in it."""
    o = lathe('Iron', [(r*1.35, 0), (r*1.35, .16), (r*1.18, .24), (r*1.18, .44), (r*1.06, .50)], ['#141220', '#2a2638', '#3a3648', '#2a2638', '#cf8a34'], 28)
    o += lathe('Iron', [(r*1.06, h-.14), (r*1.18, h-.06), (r*1.18, h+.12), (r*.92, h+.26), (r*.40, h+.38), (r*.40, h+.60)], ['#cf8a34', '#3a3648', '#2a2638', '#3a3648', '#2a2638', '#2a2638'], 28)
    for y in (.48, h-.12, .22, h+.10):
        o += ring('Gilt', r*(1.10 if y in (.48, h-.12) else 1.24), .030, '#cf8a34', 40, 6).move(y=y)
    for k in range(6):
        a = tau*k/6+.26
        o += tube('Gilt', [(r*1.13*cos(a), .40, r*1.13*sin(a)), (r*1.13*cos(a), h-.04, r*1.13*sin(a))], .024, '#a9682a', 7)
    # Glass, and the drink behind it.
    o += lathe('Glass', [(r, .46), (r, h-.10)], '#bff0c0', 36, cap=False)
    top = h-.42
    o += lathe('Broth', [(r*.95, .46), (r*.95, top)], ['#2f7a10', '#b8ff3a'], 32, cap=False)
    o += grid('Broth', lambda u, v: (r*.95*v*cos(tau*u), top, -r*.95*v*sin(tau*u)), 32, 3, '#dcff70', True)
    pipe = smooth_path([(0, h+.55, 0), (0, h+1.1, 0), (r*.7, h+1.6, -r*.5), (r*1.2, h+2.4, -r*1.1)], 14)
    o += tube('Iron', pipe, r*.17, '#322c40', 12)
    for i in (2, 6, 10):
        o += ball('Gilt', r*.23, r*.10, r*.23, '#a9682a', 14, 5).move(*pipe[i])
    return o+inside.move(0, h*.5, 0)


def barrel():
    """It leaks, and it says so."""
    prof = [(.30, 0), (.345, .10), (.370, .32), (.345, .54), (.30, .64)]
    o = lathe('Wood', prof+[(0, .645)], lambda v: mix('#1c1712', '#4c3a22', .5+.5*np.sin(np.arctan2(v[:, 2], v[:, 0])*14)), 28)
    for y, rad in ((.07, .338), (.20, .364), (.45, .364), (.57, .338)):
        o += ring('Iron', rad, .016, '#3a3648', 30, 5, 1.6).move(y=y)
    q = random.Random(6)
    lid = grid('Slime', lambda u, v: (.29*v*cos(tau*u), .655+.03*sin(v*pi), -.29*v*sin(tau*u)), 30, 4, '#c8ff50', True)
    o += lid
    for i in range(7):
        a = pi/2+(i-3)*.42+q.uniform(-.12, .12); long = q.uniform(.12, .56)
        def drip(u, v, a=a, long=long):
            w = max(.0245*(1-.50*v), .0265*sqrt(max(0, 1-((v-.87)/.13)**2))) if v < 1 else 0
            y = .665-long*v
            rad = np.interp(min(.64, max(0, y)), [p[1] for p in prof], [p[0] for p in prof])+.010+.016*sin(pi*min(1, v*1.02))
            b = a+(u-.5)*2*w/.34
            return (rad*cos(b), y, rad*sin(b))
        o += grid('Slime', drip, 4, 18, lambda v: mix('#6fc418', '#dcff70', ease(0, .6, v[:, 1])))
    # A painted skull, only a few strokes.
    mark = lambda x, y, w, t: tuple(np.array([(.374+.004*t)*sin(x/.37), .33+y, (.374+.004*t)*cos(x/.37)]))
    for pts in ([(-.085, .02), (-.085, .09), (-.04, .125), (.04, .125), (.085, .09), (.085, .02), (.045, -.02), (.045, -.06), (-.045, -.06), (-.045, -.02), (-.085, .02)],):
        o += tube('Glow', [mark(x, y, 0, 1) for x, y in pts], .0075, '#caff4a', 5)
    for s in (-1, 1):
        o += ball('Glow', .020, .024, .008, '#caff4a', 10, 5).move(*mark(s*.040, .050, 0, 1))
        o += tube('Glow', [mark(-s*.10, -.135, 0, 1), mark(s*.10, -.085, 0, 1)], .0085, '#caff4a', 5)
    return o


def drips(seed, wide, n):
    """Slime hanging from a beam in long threads."""
    q = random.Random(seed)
    o = tube('Slime', [(-wide/2, 0, 0), (0, .02, 0), (wide/2, 0, 0)], [.05, .075, .05], '#a8f030', 8)
    for i in range(n):
        x = (i+.5+q.uniform(-.3, .3))/n*wide-wide/2
        long = q.uniform(.25, 1.0)*(1.6 if q.random() < .25 else 1.)
        o += lathe('Slime', [(.0, -long-.075), (.040, -long-.045), (.042, -long-.010), (.016, -long+.07), (.012, -long*.55), (.026, -long*.15), (.060, .02)], ['#eaff90', '#d6ff62', '#b8f53c', '#8fd824', '#8fd824', '#a4ea30', '#a8f030'], 9, cap=False).move(x, 0, q.uniform(-.03, .03))
    return o


def sheet(name, shape, **how):
    r = Room(name)
    r.put(shape)
    r.write('%s.glb' % name, **how)


def ghosts():
    head = skull()
    sheet('skull_pike', pike(head), reach=.16, samples=48)
    sheet('skull_heap', heap(skull(2600), 5, 13, .62), reach=.30, samples=48)
    sheet('ghost', ghost(), bake=False)


def poison():
    r = Room('poison_forge')
    big = skull(3000).size(1.9).turn(x=-.15, y=.35)
    r.put(vat(.62, 2.7, eyeball(.36).turn(x=.05, y=.42).move(0, .02, .02)).move(-3.45, -.02, -2.15))
    r.put(vat(.56, 2.4, big.move(0, .10, .05).turn(y=-.75)).move(3.55, -.02, -2.0))
    r.put(vat(.50, 1.9, eyeball(.27).turn(y=-1.25)).move(7.0, .20, 1.9)); r.put(vat(.50, 2.1, big.size(.8).turn(y=.7)).move(-7.1, .20, 2.6))
    for x, y, z, w, n, s in ((-2.6, 8.26, 1.4, 3.6, 9, 1), (3.0, 8.26, 1.4, 3.0, 8, 2), (0, 8.26, -3.15, 4.4, 11, 3), (4.4, 8.26, 7.8, 3., 7, 4), (-4.2, 8.26, 7.8, 3., 7, 5)):
        r.put(drips(s, w, n).size(1.7).move(x, y, z))
    q = random.Random(3)
    puddle = Shape()
    for x, z, rad in ((-4.35, 1.6, .50), (4.45, 1.9, .55), (-3.3, .1, .42), (3.55, .35, .38), (-4.7, 6.2, .5), (4.6, 7.2, .5)):
        puddle += grid('Slime', lambda u, v, rad=rad, x=x: (rad*v*(1+.22*sin(tau*u*3+x)+.12*sin(tau*u*5))*cos(tau*u), .012+.030*(1-v*v), -rad*v*(1+.22*sin(tau*u*3+x)+.12*sin(tau*u*5))*sin(tau*u)), 30, 4, '#a8f030', True).move(x, .05, z)
    r.put(puddle)
    r.write('poison_forge.glb', reach=.6)
    sheet('slime_barrel', barrel(), reach=.25)


if __name__ == '__main__':
    import sys
    for name in sys.argv[1:] or ['ghosts', 'poison']:
        globals()[name]()
