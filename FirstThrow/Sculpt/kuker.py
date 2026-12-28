# Babuger, the third boss: a kuker who was meant to chase the winter out of the village and chases the spring instead.
# A haystack of fat goat hair in layers that swing one after the other, a belt of bells, a red wooden mask with a jaw that claps,
# and horns like a ram's. Under all of it there is nobody.
# evil_face.gd adds eyes and lids. Game axes, seen from his middle: X to his left, Y up, Z toward the player.
from bubble import *

STEP = .0190
FINE = .0125
GROUND = -1.80
HEAD = (0, .96, .34)                       # where the head sits on the shoulders
EYE = (.300, .285, .640)                    # from there
JAW = (0, -.190, .330)                      # and where the lower half of the mask turns
HORN = (.560, .600, .200)
SHOULDER, WRIST = (.92, .54, .16), (.86, -.52, .26)
HIP = (.50, -1.27, .40)
BELT = -.26
INK, PLUM, LILAC, ICE, CREAM, WHITE = '#2a1458', '#6a48b8', '#b7a2ee', '#e6ddff', '#fff4e2', '#fffdf8'
RED, WINE, ROSE, GOLD, AMBER, IVORY, COAL = '#ee1f3a', '#7c0a34', '#ff6a70', '#ffd23e', '#ff9a1c', '#fff3d2', '#1c0b36'


def drop_path(at, way, length, bend=(0, 0, 0), n=12):
    t = np.linspace(0, 1, n)[:, None]
    way = np.array(way, float)/np.linalg.norm(way)
    return np.array(at, float)+t*length*way+t*t*length*np.array(bend, float)


def girth(r, tip, belly, n=12):
    t = np.linspace(0, 1, n)
    return r*np.where(t < belly, 1-.10*(1-t/belly)**2, tip+(1-tip)*np.cos(np.clip((t-belly)/(1-belly), 0, 1)*pi/2)**.9)


class Hair:
    """A layer of fat locks. Every lock is one tear: (from, way, length, thickness, bend)."""

    def __init__(self, locks, tip=.30, belly=.42, k=.020):
        self.locks, self.tip, self.belly, self.k = locks, tip, belly, k

    def grow(self, c):
        for at, way, l, t, bend in self.locks:
            tear(c, at, way, l, t, self.tip, bend, self.k, n=22, belly=self.belly)
        return c

    def paint(self, v, base, stops):
        """Dark at the root and between two locks, light at the tip."""
        paths = [drop_path(at, way, l, bend) for at, way, l, t, bend in self.locks]
        d, along = lines(v, paths, [girth(t, self.tip, self.belly) for *_, t, b in self.locks])
        k = (along % 12)/11
        tone = run(v, stops, k)*(1-.46*soft(.70, 1.06, d))[:, None]
        return base+(tone-base)*soft(1.30, 1.12, d)[:, None]


FUR = ((.0, '#8f7ad6'), (.20, '#b5a4ec'), (.46, '#d6cbf6'), (.76, '#ece5f6'), (1.0, '#f2ddc6'))
dice = random.Random(12)


def ring_of(n, r, y, length, thick, flare, off=0., skip=lambda a: False, deep=.92, curl=.16, lift=0., short=None):
    """Locks around him, all hanging down. The tips turn outward a little, and no two are the same length."""
    out = []
    for i in range(n):
        a = tau*(i+off)/n
        if skip(a):
            continue
        s, q = sin(a), cos(a)
        l = length*(1.+.13*dice.uniform(-1, 1))*(1. if i % 2 else .86)*(1. if short is None else short(a))
        w, b = dice.uniform(-.16, .16), dice.uniform(-.20, .20)     # it sets off to one side and comes back
        out.append((np.array([r*s, y+lift*q, r*deep*q]), np.array([s*flare+w*q, -1, q*flare-w*s]), l, thick*(1.+.14*dice.uniform(-1, 1)), (s*curl+b*q, .05, q*curl-b*s)))
    return out


FEET = lambda a: .80 if cos(a) > .55 else 1.       # in front it is shorter, so that you see his shoes
COAT = [Hair(ring_of(14, .76, -.60, 1.12, .250, .30, 0., short=FEET)+ring_of(12, .56, -.66, 1.05, .23, .10, .5, short=FEET)),
        Hair(ring_of(14, .76, .10, 1.14, .245, .40, .5)),
        Hair(ring_of(12, .54, .84, 1.08, .235, .66, 0., skip=lambda a: cos(a) > .80))]
PIVOT = [(0, -.55, 0), (0, .12, 0), (0, .80, .04)]


def core():
    """What the hair grows on. You only see it when the layers swing apart."""
    c = Clay((-1.05, -1.62, -.98), (1.05, 1.16, .98), STEP)
    return c.egg((0, -.55, 0), (.80, 1.00, .74)).egg((0, .30, .02), (.74, .72, .66), k=.25).rope([(0, .70, .06), (0, 1.02, .12)], [.52, .46], k=.2, n=8)


def coat(i):
    y0, y1, r = ((-1.98, -.40, 1.50), (-1.26, .32, 1.50), (-.42, 1.06, 1.50))[i]
    c = Clay((-r, y0, -r), (r, y1, r), STEP)
    return COAT[i].grow(c)


# ---------------------------------------------------------------- the head

HOOD = Hair(ring_of(8, .12, 1.52, .84, .185, .44, 0.)
            +ring_of(11, .36, 1.12, .92, .205, .46, .5, skip=lambda a: cos(a) > .93)
            +ring_of(13, .58, .66, 1.14, .215, .36, 0., skip=lambda a: cos(a) > .46)
            +ring_of(13, .60, .22, 1.06, .215, .42, .5, skip=lambda a: cos(a) > .28), tip=.30, belly=.40)


def hood():
    """A tall cap of hair that leans back a little, with a pompom on its end."""
    c = Clay((-1.32, -1.06, -1.32), (1.32, 1.96, 1.05), STEP)
    c.egg((0, .30, -.06), (.62, .74, .56)).rope([(0, .70, -.04), (0, 1.20, -.08), (0, 1.62, -.16)], [.52, .32, .15], k=.12, n=16)
    HOOD.grow(c)
    return c


BROW = np.array([(.045, .165, .790), (.180, .400, .775), (.420, .560, .650), (.640, .690, .420), (.800, .910, .180)])
THICK = [.075, .125, .130, .100, .040]


def edge(x):
    """Where the upper lip runs: low in the middle, up at the corners like a grin."""
    return -.150+.62*np.abs(x)**1.7


# (x, length, thickness) of the teeth in the upper half, and in the jaw. No two alike, and the tusks come from below.
UP = [(-.53, .15, .050), (-.415, .22, .058), (-.285, .44, .082), (-.135, .20, .060), (-.010, .27, .062), (.120, .17, .054), (.265, .39, .078), (.405, .25, .062), (.525, .17, .050)]
LOW = [(-.45, .49, .094), (-.265, .20, .060), (-.120, .29, .066), (.030, .18, .056), (.165, .30, .066), (.300, .19, .058), (.460, .42, .090)]
BEARD = [((-.20, -.26, .20), (-.16, -1, .22), .56, .110), ((.0, -.31, .25), (.02, -1, .26), .82, .135), ((.20, -.26, .20), (.18, -1, .22), .64, .115), ((-.36, -.16, .10), (-.30, -1, .16), .40, .090), ((.36, -.16, .10), (.32, -1, .16), .46, .090)]


def front(x, y):
    """How far the mask bulges out at this place."""
    return .30+.46*np.sqrt(np.clip(1-(x/.86)**2-((y-.10)/1.06)**2, 0, 1))


def mask():
    c = Clay((-1.10, -.66, -.14), (1.10, 1.16, 1.24), FINE)
    # A shield: wide at the cheekbones, with a ridge down the middle and no nose.
    c.egg((0, .26, .30), (.78, .66, .46)).egg((0, .08, .40), (.62, .46, .36), k=.12)
    for s in (-1, 1):
        c.egg((s*.50, -.045, .44), (.235, .200, .215), k=.10)
        c.egg((s*EYE[0], EYE[1]-.01, EYE[2]+.07), (.245, .232, .190), k=.05, op=CUT)
        c.rope(BROW*np.array([s, 1, 1]), THICK, k=.050, n=30)
    c.rope([(0, .80, .56), (0, .46, .775), (0, .16, .835), (0, -.05, .800)], [.050, .085, .085, .060], k=.060, n=20)
    # Cut straight below the upper lip: the jaw is a piece of its own.
    c.field(lambda x, y, z: y-edge(x), k=.030, op=KEEP) if False else c.field(lambda x, y, z: edge(x)-y, k=.030, op=KEEP)
    c.egg((0, -.16, .46), (.46, .20, .26), k=.03, op=CUT)
    for x, l, t in UP:
        tear(c, (x, edge(x)+.05, front(x, edge(x))-.050), (x*.10, -1, .02), l+.05, t, .12, (0, 0, -.05), .010, belly=.22)
    return c


def paint_mask(v, n):
    x, y, z = v.T
    c = run(v, ((-.20, RED), (.40, '#ff2f42'), (.90, WINE)))
    c = dab(c, WINE, .75*soft(.62, .84, np.abs(x)))
    for s in (-1, 1):
        d = np.sqrt(((x-s*EYE[0])/.262)**2+((y-EYE[1])/.250)**2)
        c = dab(c, COAL, soft(1.16, .92, d)*(z > .20))
        # A ring of painted dots around each eye, and three on each cheek.
        for i in range(11):
            a = tau*i/11
            c = dab(c, IVORY, soft(1.10, .80, np.hypot(x-s*EYE[0]-.345*cos(a), y-EYE[1]+.045-.330*sin(a))/.030)*(z > .2)*(y < .52-.4*np.abs(x)+.25))
        for i, (px, py) in enumerate(((.50, -.045), (.625, .035), (.420, -.115))):
            c = dab(c, GOLD, soft(1.1, .8, np.hypot(x-s*px, y-py)/(.050-.008*i))*(z > .2))
        brow, along = lines(v, [smooth_path(BROW*np.array([s, 1, 1]), 20)], [np.interp(np.linspace(0, 1, 21), [0, .25, .5, .75, 1], THICK)])
        c = c+(run(v, ((.0, COAL), (12., INK), (17., AMBER), (19.5, GOLD)), along)-c)*soft(1.18, 1.02, brow)[:, None]
    ridge = soft(1.25, .95, np.abs(x)/.060)*soft(-.03, .05, y)*(z > .62)
    c = dab(c, GOLD, ridge*(np.sin(y*46) > -.15))
    inside = soft(1.06, .96, np.sqrt((x/.46)**2+((y+.16)/.20)**2+((z-.46)/.26)**2))
    c = dab(c, '#3a0420', inside)
    teeth = [drop_path((q, edge(q)+.05, front(q, edge(q))-.050), (q*.10, -1, .02), l+.05, (0, 0, -.05), 6) for q, l, t in UP]
    d, along = lines(v, teeth, [girth(t, .12, .22, 6) for q, l, t in UP])
    k = soft(1.55, 1.25, d)*soft(.02, -.03, y-edge(x))
    return c+(run(v, ((0, '#ffcf80'), (.25, '#ffffff')), (along % 6)/5)-c)*k[:, None]


LIP = lambda x: -.100+.50*np.abs(x)**1.7


def fang(q, l, t):
    """A tooth of the jaw. The two tusks grow out of the corners, in front of the upper half."""
    long = l > .4
    z = .30*sqrt(max(0, 1-(q/.60)**2))+(.115 if long else .045)
    return (q, LIP(q)-.06, z), (q*(.95 if long else .10), 1, .30 if long else .02), l+.05, t, (q*(-.10 if long else 0), 0, -.10 if long else 0)


def jaw():
    """The lower half of the mask, a scoop of dark wood on a hinge. Two tusks and a goat's beard hang on it."""
    c = Clay((-.86, -1.30, -.42), (.86, .84, .86), FINE)
    c.egg((0, -.200, .030), (.60, .250, .350))
    for s in (-1, 1):
        c.egg((s*.45, -.12, .20), (.155, .135, .165), k=.06)
    c.field(lambda x, y, z: y-LIP(x), k=.025, op=KEEP)
    c.egg((0, -.030, .02), (.43, .17, .24), k=.03, op=CUT)
    c.rope([(0, -.14, -.12), (0, -.095, .06), (0, -.070, .20)], [.15, .15, .11], k=.02, n=12)
    for q, l, t in LOW:
        at, way, l, t, bend = fang(q, l, t)
        tear(c, at, way, l, t, .12, bend, .012, belly=.24)
    for at, way, l, t in BEARD:
        tear(c, at, way, l, t, .20, (0, .06, .10), .030, belly=.34)
    return c


def paint_jaw(v, n):
    x, y, z = v.T
    c = run(v, ((-.44, INK), (-.20, '#4a2690'), (-.06, '#6a3ab0')))
    c = dab(c, GOLD, soft(.040, .024, np.abs(y-LIP(x)+.055))*(np.hypot(x/.60, z/.35) > .72))
    c = dab(c, '#3a0420', soft(1.08, .96, np.sqrt((x/.43)**2+((y+.030)/.17)**2+((z-.02)/.24)**2)))
    tongue, _ = lines(v, [np.array([(0, -.14, -.12), (0, -.095, .06), (0, -.070, .20)])], [np.array([.15, .15, .11])])
    c = c+(run(v, ((.0, '#c0143c'), (.22, '#ff6a84')), 2)-c)*(soft(1.12, 1.02, tongue)*soft(-.16, -.11, y))[:, None]
    d, along = lines(v, [drop_path(at, way, l, (0, .06, .10)) for at, way, l, t in BEARD], [girth(t, .20, .34) for *_, t in BEARD])
    k = soft(1.25, 1.08, d)*soft(-.24, -.32, y)
    c = c+(run(v, ((0, INK), (4, '#3a1a78'), (8, '#a01850'), (11, '#ff4a5a')), along % 12)-c)*k[:, None]
    all_ = [fang(*q) for q in LOW]
    d, along = lines(v, [drop_path(at, way, l, bend, 6) for at, way, l, t, bend in all_], [girth(t, .12, .24, 6) for *_, t, b in all_])
    k = soft(1.55, 1.22, d)*soft(-.045, .0, y-LIP(x))
    return c+(run(v, ((0, '#ffcf80'), (.25, '#ffffff')), (along % 6)/5)-c)*k[:, None]


# ---------------------------------------------------------------- horns, bells, arms and feet

CURL = np.array([(0, 0, 0), (.22, .34, -.10), (.62, .50, -.14), (1.00, .30, -.06), (1.12, -.12, .10), (.92, -.42, .30), (.66, -.40, .44)])      # it leans to +X
FAT_ = [.205, .200, .185, .160, .130, .092, .042]


def horn():
    c = Clay((-.30, -.66, -.42), (1.40, .80, .62), FINE)
    c.rope(CURL, FAT_, k=.03, n=50)
    path = smooth_path(CURL, 40)
    r = np.interp(np.linspace(0, 1, 41), np.linspace(0, 1, 7), FAT_)
    # Rings, as on the horns of a ram: fat ones at the root, none at the tip.
    for i in range(3, 33, 3):
        d = path[i+1]-path[i-1]
        c.egg(path[i], (r[i]*1.13, r[i]*1.13, .052), facing(d, (0, 0, 1) if abs(d[2]) < .9*np.linalg.norm(d) else (0, 1, 0)), k=.030)
    return c


def paint_horn(v, n):
    d, along = lines(v, [smooth_path(CURL, 40)], [np.full(41, .16)])
    return run(v, ((0, INK), (12, '#4a2690'), (24, '#a02a6a'), (32, AMBER), (38, GOLD)), along)


def bell():
    """One of the bells on his belt. It hangs from its handle."""
    c = Clay((-.36, -.74, -.36), (.36, .10, .36), FINE)
    c.rope([(0, -.16, 0), (0, -.28, 0), (0, -.44, 0), (0, -.56, 0), (0, -.62, 0)], [.155, .205, .225, .262, .310], k=.03, n=20)
    c.egg((0, -.665, 0), (.345, .066, .345), k=.03)
    c.block((0, -.80, 0), (.5, .10, .5), op=CUT, k=.02)
    c.egg((0, -.66, 0), (.225, .26, .225), k=.02, op=CUT)
    c.rope([(-.085, -.10, 0), (-.075, .0, 0), (0, .045, 0), (.075, .0, 0), (.085, -.10, 0)], .034, k=.02, n=20)
    c.rope([(0, -.30, 0), (0, -.60, 0)], .024, k=.01).egg((0, -.655, 0), (.075, .080, .075), k=.02)
    return c


def paint_bell(v, n):
    r = np.hypot(v[:, 0], v[:, 2])
    c = run(v, ((-.70, AMBER), (-.55, GOLD), (-.25, '#ffe27a'), (-.05, AMBER)))
    c = dab(c, RED, soft(.040, .026, np.abs(v[:, 1]+.315))*(r > .16)); c = dab(c, WHITE, soft(.016, .008, np.abs(v[:, 1]+.375))*(r > .16)); c = dab(c, WHITE, soft(.016, .008, np.abs(v[:, 1]+.255))*(r > .16))
    return dab(c, '#8a3a10', soft(.215, .190, r)*soft(-.20, -.28, v[:, 1]))


ARM = [(0, .02, 0), (.38, -.10, .06), (.70, -.34, .19), (.86, -.55, .26)]
# Long hair hangs from the lower side of the arm, in front and behind. On top it is smooth.
SLEEVE = Hair([(np.array([.10+.235*i, -.02-.105*i, .02+.055*i+z]), np.array([.05, -1, z*.9]), .74-.05*i, .185, (.03, 0, z*.4)) for i in range(4) for z in (-.13, .15)], tip=.30)


def arm():
    """From the shoulder down to the wrist, all hair."""
    c = Clay((-.52, -1.20, -.62), (1.30, .50, .86), STEP)
    c.rope(ARM, [.34, .31, .26, .215], k=.06, n=18)
    return SLEEVE.grow(c)


def paint_arm(v, n):
    d, along = lines(v, [smooth_path(np.array(ARM), 20)], [np.interp(np.linspace(0, 1, 21), [0, .33, .66, 1], [.34, .31, .26, .215])])
    c = run(v, ((-.30, '#b5a4ec'), (.30, '#e6def4')))
    c = SLEEVE.paint(v, c, FUR)
    k = soft(1.12, .98, d)*soft(-.35, .10, n[:, 1])
    return c+(np.tile(rgb('#e2d9f4'), (len(v), 1))-c)*k[:, None]


FINGERS = [((-.14, -.20, .10), (-.30, -1, .35)), ((.02, -.24, .13), (.02, -1, .42)), ((.17, -.18, .09), (.34, -1, .34)), ((-.20, -.04, .06), (-1, -.40, .45))]


def paw():
    c = Clay((-.62, -.86, -.34), (.62, .28, .62), FINE)
    c.egg((0, -.08, .03), (.235, .225, .205))
    for at, way in FINGERS:
        p = drop_path(at, way, .30, (0, 0, .10), 6)
        c.rope(p, [.105, .108, .106, .100, .094, .086], k=.045)
        tear(c, p[-1], (way[0]*.6, way[1], way[2]+.35), .30, .078, .12, (0, 0, .26), .012, belly=.2)
    return c


def paint_paw(v, n):
    c = run(v, ((-.45, WINE), (-.10, RED), (.15, ROSE)))
    claws = [drop_path(drop_path(at, way, .30, (0, 0, .10), 6)[-1], (way[0]*.6, way[1], way[2]+.35), .30, (0, 0, .26), 6) for at, way in FINGERS]
    d, along = lines(v, claws, [girth(.078, .12, .2, 6) for _ in FINGERS])
    return c+(run(v, ((0, AMBER), (.3, IVORY)), (along % 6)/5)-c)*soft(1.35, 1.12, d)[:, None]


def cuff():
    """A thick ring of red and white wool where the hair ends."""
    c = Clay((-.34, -.14, -.34), (.34, .14, .34), FINE)
    return c.rope([(.20*sin(a), 0, .20*cos(a)) for a in np.linspace(0, tau, 41)], .078, k=.0)


def twisted(v, turns=9, k=1.):
    """Red and white, wound around each other, as on a martenitsa."""
    a = np.arctan2(v[:, 0], v[:, 2])
    r = np.hypot(v[:, 0], v[:, 2])
    w = np.arctan2(v[:, 1], r-np.median(r))
    return soft(-.25, .25, np.sin(turns*a+w*k))


def shoe():
    """A leather shoe with a tip that curls up."""
    c = Clay((-.42, -.56, -.46), (.42, .52, 1.12), FINE)
    c.rope([(0, .22, -.04), (0, -.10, .0)], [.24, .23], k=.05, n=8).rope([(0, -.27, -.16), (0, -.27, .20), (0, -.27, .50), (0, -.18, .78), (0, .06, .90), (0, .24, .78)], [.22, .25, .21, .15, .095, .055], k=.08, n=34)
    c.block((0, -.60, .2), (.6, .14, .9), op=CUT, k=.03)
    for y in (.02, .13):
        c.rope([(.245*sin(a), y+.02*sin(3*a), -.02+.245*cos(a)) for a in np.linspace(0, tau, 31)], .034, k=.01)
    return c.egg((0, .27, .73), (.105, .105, .105), k=.015)


def paint_shoe(v, n):
    c = run(v, ((-.45, '#5a2410'), (-.20, '#c0561c'), (.05, '#e88a34')))
    c = dab(c, IVORY, soft(-.10, -.06, v[:, 1])*(v[:, 2] < .30))
    for y in (.02, .13):
        c = dab(c, RED, soft(.050, .034, np.abs(v[:, 1]-y))*(v[:, 2] < .30))
    return dab(c, RED, soft(1.15, 1., near(v, (0, .27, .73), .105)))


def belt():
    """A cord as thick as an arm, wound out of red and white wool, with room for the bells."""
    c = Clay((-1.40, -.20, -1.32), (1.40, .20, 1.32), STEP)
    return c.rope([(1.20*sin(a), .03*cos(2*a), 1.12*cos(a)) for a in np.linspace(0, tau, 73)], .100, k=.0)


def wool(turns, r, w=9.):
    """Red and white, wound around each other like a martenitsa."""
    def paint(v, n):
        a = np.arctan2(v[:, 0]/r[0], v[:, 2]/r[1])
        out = np.hypot(v[:, 0]/r[0], v[:, 2]/r[1])-1
        t = np.arctan2(v[:, 1]/.09, out*min(r)/.09)
        k = soft(-.22, .22, np.sin(turns*a+t))
        return np.tile(rgb(RED), (len(v), 1))*(1-k)[:, None]+np.tile(rgb(WHITE), (len(v), 1))*k[:, None]
    return paint


def band():
    """A thinner cord, around the top of his cap."""
    c = Clay((-.44, -.12, -.44), (.44, .12, .44), FINE)
    return c.rope([(.315*sin(a), 0, .315*cos(a)) for a in np.linspace(0, tau, 49)], .072, k=.0)


def pompoms(n=3):
    """A string of wool balls that hangs from a horn. The first one is red."""
    c = Clay((-.18, -.24-.24*n, -.18), (.18, .06, .18), FINE)
    if n > 1:
        c.rope([(0, 0, 0), (0, -.20*n, 0)], .022, k=.0)
    for i in range(n):
        for k in range(26):
            a, h = k*2.39996, 1-2*(k+.5)/26
            q = sqrt(1-h*h)
            r = .118-.010*i
            c.egg((r*.62*q*sin(a), -.15-.235*i+r*.62*h, r*.62*q*cos(a)), r*.52, k=.012)
    return c


def paint_pompoms(v, n):
    i = np.clip(np.round((-v[:, 1]-.15)/.235), 0, 9).astype(int)
    c = np.where((i % 2 == 0)[:, None], rgb(RED), rgb(WHITE))
    return np.where((np.hypot(v[:, 0], v[:, 2]) < .030)[:, None], rgb(WINE), c)


def fur(which):
    return lambda v, n: which.paint(v, np.tile(rgb(PLUM), (len(v), 1)), FUR)


def great_bell():
    """The bell he keeps for last. It is as big as his head."""
    c = Clay((-.98, -1.62, -.98), (.98, .34, .98), STEP)
    c.rope([(0, -.30, 0), (0, -.56, 0), (0, -.92, 0), (0, -1.20, 0), (0, -1.34, 0)], [.36, .50, .555, .66, .80], k=.05, n=24)
    c.egg((0, -1.42, 0), (.90, .120, .90), k=.06)
    c.block((0, -1.66, 0), (1.2, .16, 1.2), op=CUT, k=.03)
    c.egg((0, -1.42, 0), (.62, .72, .62), k=.04, op=CUT)
    c.rope([(-.20, -.16, 0), (-.19, .06, 0), (0, .17, 0), (.19, .06, 0), (.20, -.16, 0)], .078, k=.04, n=24)
    for y, r in ((-.40, .440), (-1.14, .640)):
        c.rope([(r*sin(a), y, r*cos(a)) for a in np.linspace(0, tau, 49)], .034, k=.02)
    # Suns all around it. He has caught them before.
    for i in range(6):
        a = tau*(i+.5)/6
        at = np.array([.565*sin(a), -.78, .565*cos(a)])
        c.egg(at, (.115, .115, .060), facing((sin(a), 0, cos(a))), k=.02)
        for j in range(8):
            w = tau*j/8
            q = facing((sin(a), 0, cos(a))).T@np.array([.175*cos(w), .175*sin(w), .010])
            c.egg(at+q, .034, k=.015)
    return c


def paint_great(v, n):
    r = np.hypot(v[:, 0], v[:, 2])
    c = run(v, ((-1.45, '#e8781c'), (-1.10, AMBER), (-.60, GOLD), (-.10, '#ffe88a')))
    for y in (-.40, -1.14):
        k = soft(.062, .044, np.abs(v[:, 1]-y))*(r > .38)
        a = np.arctan2(v[:, 0], v[:, 2])
        t = soft(-.2, .2, np.sin(14*a+v[:, 1]*60))[:, None]
        c = c+((rgb(RED)*(1-t)+rgb(WHITE)*t)-c)*k[:, None]
    for i in range(6):
        a = tau*(i+.5)/6
        c = dab(c, RED, soft(.25, .20, np.linalg.norm(v-np.array([.60*sin(a), -.78, .60*cos(a)]), axis=1))*soft(.545, .575, r))
    return dab(c, '#8a2a10', soft(.60, .56, r)*soft(-.95, -1.10, v[:, 1]))


def clapper():
    c = Clay((-.24, -.72, -.24), (.24, .06, .24), FINE)
    return c.rope([(0, 0, 0), (0, -.46, 0)], .050, k=.0).egg((0, -.52, 0), (.17, .18, .17), k=.04)


def bloom():
    """A snowdrop as big as a child. It grows where the costume has fallen."""
    c = Clay((-.62, -.06, -.40), (.62, 1.62, .52), FINE)
    c.rope([(0, -.04, 0), (.03, .55, -.02), (.02, 1.08, .02), (.0, 1.40, .10), (0, 1.47, .22), (0, 1.38, .32)], [.058, .054, .048, .042, .036, .032], k=.01)
    for s, l in ((-1, .92), (1, .74)):
        # Two leaves like tongues.
        path = np.array([(s*.04, 0, .02), (s*.14, .35*l, .03), (s*.27, .72*l, .02), (s*.45, .98*l, .05)])
        for t in np.linspace(0, 1, 15):
            p = np.array([np.interp(t, np.linspace(0, 1, 4), path[:, i]) for i in range(3)])
            c.egg(p, (.085*sin(pi*min(1, .22+.80*t))**.7+.016, .075, .034), k=.035)
    for i in range(3):
        # Three petals that hang down, and a small cup between them.
        a = tau*i/3+.5
        out = np.array([sin(a), 0, cos(a)])
        tear(c, (0, 1.36, .32), (out[0]*.34, -1, out[2]*.34), .44, .118, .30, tuple(out*.05), .016, belly=.62)
    return c.egg((0, 1.17, .32), (.10, .12, .10), k=.03).egg((0, 1.37, .32), (.062, .060, .062), k=.03)


def paint_bloom(v, n):
    c = run(v, ((0, '#0f7a4a'), (.60, '#2fbf5a'), (1.30, '#7be060')))
    petal = soft(.40, .36, np.linalg.norm((v-np.array([0, 1.14, .32]))*np.array([1.1, 1., 1.1]), axis=1))*soft(1.36, 1.31, v[:, 1])
    white = run(v, ((.90, '#ffffff'), (1.10, '#fffdf8'), (1.34, '#d9ffc9')))
    c = c+(white-c)*petal[:, None]
    return dab(c, '#6fe06a', petal*soft(1., .5, near(v, (0, 1.02, .32), .15))*.8)


BELLS = [(0, -.10, 1.46), (-.64, -.05, 1.08), (.64, -.05, 1.08), (-1.24, -.02, 1.), (1.24, -.02, 1.)]     # angle, height below the cord, size


if __name__ == '__main__':
    fig = Figure('Babuger', 2048)
    flat = lambda c: lambda v, n: np.tile(rgb(c), (len(v), 1))
    b = skin(core(), 1500, flat('#b9a6f0'))
    coats = [skin(coat(i), (8200, 8200, 7000)[i], fur(COAT[i])) for i in range(3)]
    h, m, j = skin(hood(), 9000, fur(HOOD)), skin(mask(), 9500, paint_mask), skin(jaw(), 5600, paint_jaw)
    fig.say('hair and mask')
    o, bl, gb, cl = skin(horn(), 3600, paint_horn), skin(bell(), 1900, paint_bell), skin(great_bell(), 5200, paint_great), skin(clapper(), 500, flat('#c0561c'))
    cord, cap, pom, one = skin(belt(), 3200, wool(17, (1.20, 1.12))), skin(band(), 1100, wool(9, (.315, .315))), skin(pompoms(3), 1300, paint_pompoms), skin(pompoms(1), 700, paint_pompoms)
    a, p, f = skin(arm(), 5200, paint_arm), skin(paw(), 3000, paint_paw), skin(shoe(), 1700, paint_shoe)
    bud = skin(bloom(), 2600, paint_bloom)
    fig.say('sculpted')
    shade([([b[0]]+[c[0] for c in coats], .46), ([h[0], m[0]], .34), ([j[0]], .22), ([o[0]], .2), ([bl[0]], .2), ([gb[0]], .5), ([cl[0]], .2), ([cord[0]], .16), ([cap[0]], .12), ([pom[0]], .10), ([one[0]], .10), ([a[0]], .30), ([p[0]], .18), ([f[0]], .22), ([bud[0]], .12)])
    fig.say('shade')
    fig.node('Body'); fig.put('Body', *b, 'Hair', .35, reach=.026)
    for i in range(3):
        fig.node('Coat%d' % i, PIVOT[i], 'Body'); fig.put('Coat%d' % i, *coats[i], 'Hair', 1., reach=.026, at=PIVOT[i])
    fig.node('Belt', (0, BELT, 0), 'Body'); fig.put('Belt', *cord, 'Skin', .8, reach=.016)
    for i, (w, y, k) in enumerate(BELLS):
        fig.node('Bell%d' % i, (1.24*sin(w), y, 1.24*.94*cos(w)), 'Belt')
    fig.put('Bell0', *bl, 'Metal', 1.2, reach=.014, first=(lambda v: v*BELLS[0][2], False), copies=[('Bell%d' % i, (lambda v, i=i: v*BELLS[i][2]), False) for i in range(1, 5)])
    fig.node('Head', HEAD, 'Body'); fig.put('Head', *h, 'Hair', 1., reach=.026); fig.put('Head', *m, 'Skin', 1.7, reach=.018)
    fig.node('Jaw', JAW, 'Head'); fig.put('Jaw', *j, 'Skin', 1.45, reach=.014)
    fig.node('Cap', (0, 1.40, -.12), 'Head'); fig.put('Cap', *cap, 'Skin', .8, reach=.012)
    fig.node('Tuft', (0, 1.96, -.16), 'Head'); fig.put('Tuft', *one, 'Skin', .8, reach=.012)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Eye'+n, (s*EYE[0], EYE[1], EYE[2]), 'Head'); fig.node('Horn'+n, (s*HORN[0], HORN[1], HORN[2]), 'Head'); fig.node('String'+n, (s*.66, .42, .42), 'Head')
        fig.node('Arm'+n, (s*SHOULDER[0], SHOULDER[1], SHOULDER[2]), 'Body'); fig.node('Paw'+n, (s*WRIST[0], WRIST[1], WRIST[2]), 'Arm'+n)
        fig.node('Foot'+n, (s*HIP[0], HIP[1], HIP[2]))
    fig.put('HornR', *o, 'Skin', 1.1, reach=.014, copies=[('HornL', mirror, True)])
    fig.put('StringR', *pom, 'Skin', .8, reach=.012, copies=[('StringL', mirror, True)])
    fig.put('ArmR', *a, 'Hair', .9, reach=.026, copies=[('ArmL', mirror, True)])
    fig.put('PawR', *p, 'Skin', 1., reach=.014, copies=[('PawL', mirror, True)])
    fig.put('FootR', *f, 'Skin', .9, reach=.014, copies=[('FootL', mirror, True)])
    fig.node('Great'); fig.put('Great', *gb, 'Metal', .9, reach=.024)
    fig.node('Clapper', (0, -.88, 0), 'Great'); fig.put('Clapper', *cl, 'Skin', .5, reach=.012)
    fig.node('Bloom'); fig.put('Bloom', *bud, 'Skin', 1.1, reach=.012)
    done(fig, 'babuger.glb', polish=10)
