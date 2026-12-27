# What only one look of the forge has. Ghost Forge: skulls on posts and the ghosts they belong to. Poison Forge: glass vats, barrels and slime.
from toy import *
from clay import CUT, turned
from scipy.spatial import cKDTree
from smithy import barrel as cask

NIGHT, PLUM, VIOLET, LILA, GOLD, CREAM = '#2c1a62', '#4c2c8e', '#7c4cd4', '#b08cf6', '#ffc23c', '#fff0d8'
SLIME_LO, SLIME_HI = '#5ec41c', '#d2ff5a'


def skinned(finish, h, faces, colour):
    """Fine clay, painted, then made light. `colour` gets the fine points, their bend and their facing."""
    tone = colour(h.v, h.height(6), h.normal())
    low = lighten(h, faces)
    near = cKDTree(h.v).query(low.v, k=4)[1]
    return Shape([(finish, low.v, [tuple(int(i) for i in q) for q in low.f], tone[near].mean(1), True)])


def skull(faces=1700):
    """A round skull in a bad mood."""
    c = Clay((-.21, -.24, -.20), (.21, .22, .22), .0058)
    c.egg((0, .045, -.015), (.134, .122, .132)).egg((0, -.070, .045), (.080, .058, .072), k=.05)
    for s in (-1, 1):
        c.egg((s*.086, -.022, .055), (.036, .030, .040), k=.03)
        c.rope([(0, .026, .116), (s*.052, .056, .118), (s*.108, .094, .066)], [.022, .026, .016], k=.018, n=8)
    for s in (-1, 1):
        c.egg((s*.056, .008, .122), (.043, .034, .046), turned(z=s*.44), k=.012, op=CUT)
        c.egg((s*.011, -.048, .124), (.011, .018, .030), turned(z=s*.35), k=.006, op=CUT)
    for x in (-.048, -.016, .016, .048):
        c.rope([(x, -.108, .088-.18*x*x*30), (x*1.02, -.146, .090-.18*x*x*30)], [.0175, .0150], k=.004)
    h = c.hide(0).smooth(2)
    def bone(v, bend, n):
        t = mix('#b9a4d8', '#fff2d6', ease(-.14, .10, v[:, 1]))
        deep = np.zeros(len(v))
        for s in (-1, 1):
            deep = np.maximum(deep, np.exp(-(((v[:, 0]-s*.056)/.040)**2+((v[:, 1]-.008)/.032)**2)**2)*(v[:, 2] > .05)*(v[:, 2] < .112))
        deep = np.maximum(deep, np.exp(-((v[:, 0]/.022)**2+((v[:, 1]+.048)/.020)**2)**2)*(v[:, 2] > .05)*(v[:, 2] < .110))
        return t*(1-deep[:, None])+rgb('#2a1450')*deep[:, None]
    return skinned('Bone', h, faces, bone)


def pike(head):
    """A skull on a post. The fire on top of it is a card in the game."""
    o = turned_('Gloss', [(0, 0), (.24, .02), (.22, .10), (.10, .18)], PLUM, 22)+pill('Gloss', .075, 1.42, VIOLET, 14).move(0, .06, 0)
    for y, k in ((.30, .078), (1.30, .085)):
        o += ring('Gilt', k, .036, GOLD, 20, 8).move(0, y, 0)
    o += head.size(1.75).turn(x=.10).move(0, 1.66, .02)
    for s in (-1, 1):
        o += ball('Glow', .034, .034, .022, '#ffd86a', 12, 7).move(s*.098, 1.672, .180)
    return o


def heap(head, seed):
    """A pile of skulls."""
    q = random.Random(seed)
    o = Shape()
    for i in range(7):
        k = 0 if i == 0 else 1
        a = tau*i/6+.3
        o += head.size(1.45*q.uniform(.88, 1.1)).turn(x=q.uniform(-.15, .30), z=q.uniform(-.35, .35)).turn(y=q.uniform(-.8, .8)).move(k*.46*cos(a), .52 if i == 0 else .18, k*.40*sin(a))
    return o


def ghost():
    """A round sheet of light with slanted eyes, its arms stretched out in front."""
    c = Clay((-.55, -.95, -1.15), (.55, .40, .62), .018)
    c.egg((0, .03, .02), (.225, .230, .215))
    c.rope([(0, -.08, 0), (.01, -.28, -.10), (-.03, -.48, -.32), (.05, -.62, -.62), (-.02, -.66, -.90), (.03, -.60, -1.04)], [.210, .250, .200, .130, .070, .030], k=.12, n=26)
    for s in (-1, 1):
        c.rope([(s*.17, -.16, .04), (s*.31, -.17, .18), (s*.29, -.08, .38)], [.090, .080, .072], k=.08, n=12)
    h = c.hide(0).smooth(3)
    light = lambda v, bend, n: np.c_[.55+.45*ease(-.7, .2, v[:, 1]), ease(-1.10, -.50, v[:, 2]), np.zeros(len(v))]
    o = skinned('Ghost', h, 2600, light)
    dark, white = (0., 1., 0.), (1., 1., 0.)
    for s in (-1, 1):
        o += ball('Ghost', .058, .070, .030, dark, 20, 12).turn(x=-.12, y=s*.36, z=s*.45).move(s*.088, .075, .206)
        o += ball('Ghost', .016, .016, .012, white, 10, 7).move(s*.088+.014, .100, .236)
    o += ball('Ghost', .070, .060, .034, dark, 22, 12).turn(x=.12).move(0, -.075, .218)
    for s in (-1, 1):
        o += turned_('Ghost', [(0, -.052), (.013, -.026), (.019, 0), (0, .006)], white, 12, 10).move(s*.034, -.030, .240)
    return o


def eyeball(r):
    """Somebody's eye, still awake."""
    o = ball('Gloss', r, r, r, lambda v: mix('#fff6ee', '#ff9a9a', ease(.2*r, -.95*r, v[:, 2])), 30, 18)
    o += ball('Glow', r*.56, r*.56, r*.22, lambda v: mix('#7ac41a', '#f4ff6a', ease(.55*r, .1*r, np.hypot(v[:, 0], v[:, 1]))), 26, 9).move(0, 0, r*.82)
    o += ball('Gloss', r*.13, r*.40, r*.10, '#14082a', 16, 10).move(0, 0, r*1.0)+ball('Glow', r*.12, r*.12, r*.05, '#ffffff', 12, 7).move(-r*.22, r*.26, r*.98)
    for i in range(4):
        a = tau*i/4+.4; w = .34*r
        o += sausage('Gloss', smooth_path([(w*.4*cos(a), w*.4*sin(a), -r*.9), (w*1.6*cos(a), w*1.6*sin(a), -r*1.5), (w*1.8*cos(a+.8), w*1.8*sin(a+.8)-.2*r, -r*2.2)], 8), np.linspace(r*.15, r*.07, 9), '#ff7a8a', 8)
    return o


def vat(r, h, inside):
    """A glass tank with fat caps, full of something green, and something in it."""
    o = turned_('Gloss', [(0, 0), (r*1.38, .02), (r*1.42, .22), (r*1.18, .42), (r*1.06, .50)], PLUM, 32)+ring('Gilt', r*1.12, .085, GOLD, 40, 10).move(0, .50, 0)+ring('Gloss', r*1.40, .07, VIOLET, 40, 9).move(0, .18, 0)
    o += turned_('Gloss', [(r*1.06, h-.14), (r*1.30, h), (r*1.10, h+.24), (r*.52, h+.42), (0, h+.46)], PLUM, 32)+ring('Gilt', r*1.12, .085, GOLD, 40, 10).move(0, h-.12, 0)
    o += lathe('Glass', [(r, .46), (r, h-.10)], '#d8ffe0', 36, cap=False)
    top = h-.42
    o += lathe('Broth', [(r*.95, .46), (r*.95, top)], ['#2f8a10', '#8fe830'], 32, cap=False)+grid('Broth', lambda u, v: (r*.95*v*cos(tau*u), top, -r*.95*v*sin(tau*u)), 32, 3, '#b8f850', True)
    pipe = smooth_path([(0, h+.35, 0), (0, h+1.0, 0), (r*.7, h+1.5, -r*.5), (r*1.2, h+2.4, -r*1.1)], 14)
    o += sausage('Gloss', pipe, r*.24, VIOLET, 14)
    for i in (3, 8):
        o += ball('Gilt', r*.34, r*.16, r*.34, GOLD, 18, 8).move(*pipe[i])
    return o+inside.move(0, h*.5, 0)


def slime_barrel():
    """It leaks, and it says so."""
    o = cask(.38, .70, NIGHT, VIOLET)
    o += ball('Slime', .34, .07, .34, SLIME_HI, 26, 8).move(0, .70, 0)
    q = random.Random(6)
    for i in range(7):
        a = pi/2+(i-3)*.46+q.uniform(-.1, .1); long = q.uniform(.12, .50)
        rad = lambda y: .345+.055*sin(pi*max(0, y)/.70)
        p = [(rad(y)*cos(a)*1.02, y, rad(y)*sin(a)*1.02) for y in np.linspace(.70, .70-long, 6)]
        o += sausage('Slime', p, np.linspace(.050, .040, 6), two(SLIME_LO, SLIME_HI, .1, .6), 9)+ball('Slime', .056, .060, .050, SLIME_HI, 12, 8).move(*p[-1])
    # A skull made of three strokes.
    at = lambda x, y, z=.425: (z*sin(x/.42), .32+y, z*cos(x/.42))
    for s in (-1, 1):
        o += ball('Glow', .038, .046, .016, SLIME_HI, 14, 8).turn(y=s*.16, z=s*.35).move(*at(s*.075, .035))
    return o+sausage('Glow', [at(-.09, -.085, .418), at(-.045, -.055), at(0, -.085), at(.045, -.055), at(.09, -.085, .418)], .015, SLIME_HI, 8)


def drips(seed, wide, n):
    """Slime hanging from a beam in fat drops."""
    q = random.Random(seed)
    o = sausage('Slime', [(-wide/2, 0, 0), (0, .03, 0), (wide/2, 0, 0)], [.10, .13, .10], SLIME_HI, 12)
    for i in range(n):
        x = (i+.5+q.uniform(-.25, .25))/n*wide-wide/2; long = q.uniform(.22, .80)*(1.5 if q.random() < .25 else 1.)
        o += turned_('Slime', [(0, -long-.10), (.060, -long-.05), (.062, -long+.01), (.034, -long*.6), (.050, -long*.25), (.11, .02)], two(SLIME_HI, SLIME_LO, -long, 0), 12, 16).move(x, 0, 0)
    return o


def sheet(name, shape, **how):
    r = Room(name)
    r.put(shape)
    r.write('%s.glb' % name, **how)


def ghosts():
    head = skull()
    sheet('skull_pike', pike(head), reach=.16, samples=32)
    sheet('skull_heap', heap(skull(900), 5), reach=.30, samples=32)
    sheet('ghost', ghost(), bake=False)


def poison():
    r = Room('poison_forge')
    big = skull(1200).size(1.9).turn(x=-.15, y=.35)
    r.put(vat(.64, 2.7, eyeball(.38).turn(x=.05, y=.42).move(0, .02, .02)).move(-3.45, -.02, -2.15))
    r.put(vat(.58, 2.4, big.move(0, .10, .05).turn(y=-.75)).move(3.55, -.02, -2.0))
    r.put(vat(.52, 1.9, eyeball(.29).turn(y=-1.25)).move(7.2, .20, 1.6)); r.put(vat(.52, 2.1, big.size(.8).turn(y=.7)).move(-7.3, .20, 2.4))
    for x, y, z, w, n, s in ((-2.6, 8.24, 1.4, 3.6, 7, 1), (3.0, 8.24, 1.4, 3.0, 6, 2), (0, 8.24, -3.15, 4.4, 8, 3), (4.4, 8.24, 7.8, 3., 5, 4), (-4.2, 8.24, 7.8, 3., 5, 5)):
        r.put(drips(s, w, n).size(1.5).move(x, y, z))
    for x, z, rad in ((-4.2, 1.6, .52), (4.3, 1.9, .56), (-3.3, .1, .42), (3.55, .35, .40), (-4.6, 6.2, .5), (4.5, 7.2, .52)):
        r.put(blob('Slime', [(0, 0, 0, rad*.8, .07, rad*.7), (rad*.6, 0, rad*.3, rad*.45, .06, rad*.4), (-rad*.55, 0, rad*.35, rad*.42, .06, rad*.45), (rad*.1, 0, -rad*.62, rad*.40, .06, rad*.36)], SLIME_HI, rad*.25, .035, 420).move(x, .03, z))
    r.write('poison_forge.glb', reach=.6, samples=32)
    sheet('slime_barrel', slime_barrel(), reach=.25, samples=32)


if __name__ == '__main__':
    import sys
    for name in sys.argv[1:] or ['ghosts', 'poison']:
        globals()[name]()
