# Lamya, the fourth boss: a dragon with three heads who sits at the bottom of a well and drinks it dry.
# One head is sculpted and stands there three times, each with another crown and in another green. A neck is a string of fat beads,
# so it can bend like a snake. evil_face.gd adds eyes and lids.
# Axes of the head: it turns around the origin, Z is the way it looks, Y is up.
from bubble import *

STEP = .0165
FINE = .0120
EYE = (.325, .395, .500)
JAW = (0, -.120, .060)
TEAL, DEEP, NIGHT, LIME, SAND, CREAM = '#17c7a2', '#0b6f86', '#123a78', '#7ff0a0', '#ffd98a', '#fff3cf'
CORAL, RUBY, PINK, GOLD, WINE, IVORY = '#ff6a4a', '#e0204e', '#ff4f8a', '#ffc53a', '#3c0626', '#fffaf0'


def lip(z):
    """Half the width of the snout and the height of its edge, from the corner of the mouth to the tip."""
    t = np.clip((z-.20)/1.22, 0, 1)
    return .43-.13*t+.03*np.sin(t*pi*2), -.055+.10*(1-t)**2+.075*np.sin(t*pi*1.0)-.035*np.sin(t*pi*3)


# (how far along the lip, which side, length, thickness). The four big ones are the ones you see from far away.
UP = [(.30, -1, .15, .046), (.30, 1, .19, .050), (.50, -1, .22, .056), (.52, 1, .16, .048), (.72, 1, .24, .056), (.70, -1, .17, .048), (.94, -1, .37, .078), (.92, 1, .33, .074),
      (1.12, -1, .18, .050), (1.13, 1, .21, .054), (1.30, -1, .28, .064), (1.29, 1, .24, .060)]
LOW = [(.34, -1, .16, .046), (.36, 1, .13, .044), (.56, 1, .22, .054), (.54, -1, .15, .046), (.80, -1, .20, .052), (.82, 1, .28, .064), (1.02, -1, .32, .070), (1.04, 1, .20, .054), (1.16, 1, .15, .046), (1.17, -1, .22, .054)]
BROW = np.array([(.060, .330, .800), (.180, .520, .720), (.380, .675, .540), (.570, .750, .240), (.680, .880, -.080)])
THICK = [.060, .105, .120, .095, .036]


def tooth(z, s, l, t):
    w, y = lip(z)
    front = max(0., (z-1.05)/.40)
    return (s*w*(.93-.45*front), y+.045, z+.02*front), (s*.12, -1, .10*front), l+.05, t


def head():
    c = Clay((-1.26, -.62, -.86), (1.26, 1.08, 1.72), STEP)
    c.egg((0, .20, .00), (.52, .47, .56))
    c.rope([(0, .15, .30), (0, .075, .80), (0, .080, 1.20)], [.42, .335, .290], k=.10, n=16)
    # The snout is flat on top and has two fat nostrils.
    for s in (-1, 1):
        c.egg((s*.150, .215, 1.270), (.158, .140, .175), k=.06)
        c.egg((s*.180, .275, 1.400), (.062, .054, .078), k=.03, op=CUT)
        c.egg((s*.36, .02, .20), (.25, .26, .33), k=.10)
        c.egg((s*EYE[0], EYE[1]-.01, EYE[2]+.06), (.215, .200, .190), k=.04, op=CUT)
        c.rope(BROW*np.array([s, 1, 1]), THICK, k=.045, n=30)
        # Ears like fins: three fingers with skin between them.
        for way, l, r in (((s*1., .62, -.40), .92, .135), ((s*1., .14, -.56), .80, .125), ((s*.88, -.34, -.62), .58, .105)):
            tear(c, (s*.42, .22, -.12), way, l, r, .26, (0, .02, -.10), .075, belly=.30)
    c.rope([(0, .62, .30), (0, .42, .72), (0, .33, 1.05)], [.050, .075, .050], k=.07, n=16)
    # Everything under the lip belongs to the jaw.
    c.field(lambda x, y, z: lip(z)[1]-y, k=.030, op=KEEP, low=(-1.26, -.62, .16), high=(1.26, .60, 1.72))
    c.egg((0, -.05, .74), (.295, .150, .66), k=.03, op=CUT)
    for q in UP:
        at, way, l, t = tooth(*q)
        tear(c, at, way, l, t, .12, (0, 0, -.04), .010, belly=.22)
    return c


def paint_head(v, n):
    x, y, z = v.T
    c = run(v, ((-.10, LIME), (.10, TEAL), (.42, TEAL), (.72, DEEP)))
    c = dab(c, SAND, soft(.10, -.02, y-lip(z)[1])*soft(.10, .30, z))
    c = dab(c, DEEP, .8*soft(-.10, -.42, z))
    # Spots on the bridge of the nose, big ones in the middle.
    for i, (px, pz, r) in enumerate(((.0, .60, .070), (.13, .78, .048), (-.12, .84, .055), (.03, 1.00, .060), (-.16, .62, .036), (.17, .98, .036))):
        c = dab(c, NIGHT, .85*soft(1.1, .8, np.hypot(x-px, z-pz)/r)*(y > .25))
    for s in (-1, 1):
        d = np.sqrt(((x-s*EYE[0])/.232)**2+((y-EYE[1])/.218)**2+((z-EYE[2]-.05)/.24)**2)
        c = dab(c, NIGHT, soft(1.18, .96, d))
        brow, along = lines(v, [smooth_path(BROW*np.array([s, 1, 1]), 20)], [np.interp(np.linspace(0, 1, 21), [0, .25, .5, .75, 1], THICK)])
        c = c+(run(v, ((.0, NIGHT), (10., NIGHT), (16., CORAL), (19., GOLD)), along)-c)*soft(1.18, 1.02, brow)[:, None]
        c = dab(c, WINE, soft(1.25, .95, np.sqrt(((x-s*.180)/.062)**2+((y-.275)/.054)**2+((z-1.400)/.078)**2)))
        fin = soft(.60, .80, s*x)*soft(.32, .10, z)
        c = c+(run(v, ((.50, DEEP), (.72, RUBY), (.98, CORAL), (1.22, GOLD)), np.hypot(x, z+.12))-c)*fin[:, None]
    inside = soft(1.06, .96, np.sqrt((x/.295)**2+((y+.05)/.15)**2+((z-.74)/.66)**2))
    c = dab(c, WINE, inside)
    d, along = lines(v, [drop_path_(*tooth(*q)[:3]) for q in UP], [girth_(q[3]) for q in UP])
    k = soft(1.55, 1.22, d)*soft(.015, -.035, y-lip(z)[1])
    return c+(run(v, ((0, '#ffcf80'), (.25, '#ffffff')), (along % 6)/5)-c)*k[:, None]


def drop_path_(at, way, length, bend=(0, 0, -.04), n=6):
    t = np.linspace(0, 1, n)[:, None]
    way = np.array(way, float)/np.linalg.norm(way)
    return np.array(at, float)+t*length*way+t*t*length*np.array(bend, float)


def girth_(r, tip=.12, belly=.22, n=6):
    t = np.linspace(0, 1, n)
    return r*np.where(t < belly, 1-.10*(1-t/belly)**2, tip+(1-tip)*np.cos(np.clip((t-belly)/(1-belly), 0, 1)*pi/2)**.9)


def low_tooth(z, s, l, t):
    w, y = lip(z)
    front = max(0., (z-.95)/.35)
    return (s*w*(.80-.42*front), y-.085, z-.06), (s*.14, 1, .10*front), l+.11, t


def jaw():
    """The lower half, seen from its hinge."""
    o = np.array(JAW)
    c = Clay((-.62, -.88, -.32), (.62, .52, 1.52), FINE)
    c.rope([(0, -.10, -.06), (0, -.130, .50), (0, -.075, 1.02)], [.30, .270, .225], k=.05, n=16)
    for s in (-1, 1):
        c.egg((s*.27, -.05, .06), (.150, .170, .230), k=.07)
    c.field(lambda x, y, z: y-(lip(z+o[2])[1]-o[1]-.030), k=.025, op=KEEP, low=(-.62, -.88, .06), high=(.62, .52, 1.52))
    c.egg((0, .055, .58), (.235, .130, .62), k=.03, op=CUT)
    # A tongue with two ends.
    c.rope([(0, -.05, .04), (0, .005, .50), (0, .020, .80)], [.130, .120, .085], k=.02, n=14)
    for s in (-1, 1):
        c.rope([(0, .020, .78), (s*.05, .030, .94), (s*.115, .055, 1.06)], [.070, .045, .024], k=.03, n=10)
    for q in LOW:
        at, way, l, t = low_tooth(*q)
        tear(c, np.array(at)-o, way, l, t, .12, (0, 0, -.03), .010, belly=.22)
    for at, way, l, r in (((0, -.30, .92), (0, -1, .30), .46, .095), ((.13, -.30, .66), (.22, -1, .10), .34, .080), ((-.13, -.30, .70), (-.20, -1, .12), .38, .080)):
        tear(c, at, way, l, r, .20, (0, .05, .12), .035, belly=.30)
    return c


def paint_jaw(v, n):
    x, y, z = v.T
    edge = lip(z+JAW[2])[1]-JAW[1]-.030
    c = run(v, ((-.36, SAND), (-.12, CREAM), (.02, LIME)))
    c = dab(c, TEAL, .9*soft(.20, .30, np.abs(x))*soft(.9, .6, z))
    c = dab(c, WINE, soft(1.08, .97, np.sqrt((x/.235)**2+((y-.055)/.13)**2+((z-.58)/.62)**2)))
    t1, _ = lines(v, [np.array([(0, -.05, .04), (0, .005, .50), (0, .020, .80)]), np.array([(0, .020, .78), (.05, .030, .94), (.115, .055, 1.06)]), np.array([(0, .020, .78), (-.05, .030, .94), (-.115, .055, 1.06)])], [np.array([.130, .120, .085]), np.array([.070, .045, .024]), np.array([.070, .045, .024])])
    c = c+(run(v, ((.0, '#a80f4a'), (.70, PINK), (1.05, '#ff9ac0')), 2)-c)*(soft(1.16, 1.04, t1)*soft(-.10, -.04, y))[:, None]
    beard = soft(-.34, -.46, y)
    c = c+(run(v, ((-.34, DEEP), (-.52, RUBY), (-.70, GOLD))[::-1])-c)*beard[:, None]
    d, along = lines(v, [drop_path_(np.array(low_tooth(*q)[0])-np.array(JAW), *low_tooth(*q)[1:3], bend=(0, 0, -.03)) for q in LOW], [girth_(q[3]) for q in LOW])
    k = soft(1.55, 1.22, d)*soft(-.015, .035, y-edge)
    return c+(run(v, ((0, '#ffcf80'), (.25, '#ffffff')), (along % 6)/5)-c)*k[:, None]


def crown(i):
    """What tells the three of them apart: a crest of flames, two long horns, a row of spikes."""
    c = Clay((-.86, .30, -1.10), (.86, 1.86, .50), STEP)
    if i == 0:
        for at, way, l, r in (((0, .52, .26), (0, 1, -.10), .62, .150), ((0, .56, -.02), (0, 1, -.42), .84, .180), ((0, .46, -.30), (0, .8, -.80), .66, .155)):
            tear(c, at, way, l, r, .16, (0, .12, -.26), .07, belly=.32)
    elif i == 1:
        for s in (-1, 1):
            c.rope([(s*.22, .50, -.02), (s*.40, .84, -.16), (s*.42, 1.20, -.40), (s*.26, 1.50, -.46), (s*.12, 1.66, -.34)], [.150, .135, .108, .078, .030], k=.03, n=30)
            path = smooth_path(np.array([(s*.22, .50, -.02), (s*.40, .84, -.16), (s*.42, 1.20, -.40), (s*.26, 1.50, -.46), (s*.12, 1.66, -.34)]), 24)
            for j in range(3, 16, 3):
                d = path[j+1]-path[j-1]
                r = np.interp(j/24, [0, .25, .5, .75, 1], [.150, .135, .108, .078, .030])
                c.egg(path[j], (r*1.15, r*1.15, .040), facing(d, (0, 0, 1)), k=.025)
        c.egg((0, .56, -.05), (.24, .12, .22), k=.08)
    else:
        for j, (x, w, l) in enumerate(((-.40, -.62, .54), (-.21, -.30, .70), (0, 0, .82), (.21, .30, .70), (.40, .62, .54))):
            tear(c, (x*.9, .54-.12*abs(x), -.10), (w, 1, -.30), l, .115, .14, (0, .05, -.18), .06, belly=.30)
    return c


CROWNS = [((.46, RUBY), (.86, CORAL), (1.30, GOLD), (1.6, '#fff0a0')), ((.46, '#5a2a9a'), (.95, '#a04ad8'), (1.40, '#ff8ac0'), (1.7, '#ffe0ec')), ((.42, '#0b5a9a'), (.80, '#2aa8f0'), (1.20, '#a8f0ff'), (1.5, '#ffffff'))]


def bead():
    """One link of the neck. It lies along Z, with a plate on its belly and a spike on its back."""
    c = Clay((-.62, -.60, -.44), (.62, .92, .44), STEP)
    c.egg((0, 0, 0), (.44, .43, .285)).egg((0, -.20, .02), (.33, .30, .27), k=.05)
    tear(c, (0, .34, .02), (0, 1, -.32), .44, .115, .16, (0, 0, -.18), .05, belly=.30)
    return c


def paint_bead(v, n):
    x, y, z = v.T
    c = run(v, ((-.30, LIME), (-.05, TEAL), (.25, DEEP), (.42, NIGHT)))
    c = c+(run(v, ((-.50, SAND), (-.25, CREAM)))-c)*(soft(.36, .28, np.abs(x))*soft(-.10, -.20, y))[:, None]
    c = c+(run(v, ((.40, RUBY), (.60, CORAL), (.76, GOLD)))-c)*soft(.40, .47, y)[:, None]
    for s in (-1, 1):
        c = dab(c, NIGHT, .7*soft(1.1, .8, np.sqrt((y-.14)**2+(z-.02)**2)/.085)*(s*x > .3))
    return c


def paw():
    """A hand that holds on to the edge of the pit. It hangs from its wrist, fingers toward you."""
    c = Clay((-.62, -.56, -.62), (.62, .50, .98), STEP)
    c.rope([(0, .10, -.40), (0, .12, -.06), (0, .06, .20)], [.27, .285, .275], k=.06, n=12)
    for i, (a, l) in enumerate(((-.42, .54), (-.04, .62), (.36, .52))):
        path = np.array([(sin(a)*.16, .06, .20), (sin(a)*.40, .10, .20+l*.55), (sin(a)*.54, -.08, .20+l*.92)])
        c.rope(path, [.150, .140, .125], k=.05, n=14)
        tear(c, path[-1]+np.array([0, -.02, .04]), (sin(a)*.30, -.95, .55), .34, .098, .10, (0, -.05, -.12), .02, belly=.24)
    tear(c, (.26, .04, .02), (1, -.2, .30), .40, .120, .30, (0, -.20, .16), .05, belly=.30)
    return c


CLAWS = [(sin(a)*.54, -.10, .20+l*.92+.04, sin(a)*.30) for a, l in ((-.42, .54), (-.04, .62), (.36, .52))]


def paint_paw(v, n):
    x, y, z = v.T
    c = run(v, ((-.20, LIME), (.06, TEAL), (.34, DEEP)))
    d, along = lines(v, [drop_path_((a, b, q), (w, -.95, .55), .34, (0, -.05, -.12)) for a, b, q, w in CLAWS], [girth_(.098, .10, .24) for _ in CLAWS])
    return c+(run(v, ((0, CORAL), (.3, GOLD), (.7, IVORY)), (along % 6)/5)-c)*(soft(1.30, 1.08, d)*soft(.02, -.05, y))[:, None]


def fluke():
    """The end of her tail: a fat leaf. It lies along Z."""
    c = Clay((-.96, -.34, -.40), (.96, .60, 1.56), STEP)
    c.rope([(0, 0, -.20), (0, .02, .35), (0, .02, 1.10), (0, .02, 1.42)], [.200, .170, .120, .050], k=.03, n=20)
    for s in (-1, 1):
        for way, l, r, at in (((s*1., 0, .55), .72, .165, .25), ((s*.80, 0, .95), .78, .165, .52), ((s*.52, 0, 1.), .62, .140, .82)):
            tear(c, (0, .02, at), way, l, r, .28, (0, 0, .10), .10, belly=.34)
    c.swell(lambda x, y, z: -.55*np.maximum(0, np.abs(y-.02)-.085)*np.minimum(1, np.abs(x)*3))
    return c


def paint_fluke(v, n):
    far = np.hypot(v[:, 0]*1.25, v[:, 2]-.10)
    return run(v, ((.20, DEEP), (.45, RUBY), (.85, CORAL), (1.25, GOLD)), far)


if __name__ == '__main__':
    fig = Figure('Lamya', 2048)
    h, j = skin(head(), 9800, paint_head), skin(jaw(), 5600, paint_jaw)
    fig.say('head')
    cs = [skin(crown(i), (2400, 3000, 2600)[i], (lambda i: lambda v, n: run(v, CROWNS[i]))(i)) for i in range(3)]
    b, p, t = skin(bead(), 1500, paint_bead), skin(paw(), 3400, paint_paw), skin(fluke(), 2600, paint_fluke)
    fig.say('sculpted')
    shade([([h[0]], .34), ([j[0]], .26)]+[([c[0]], .24) for c in cs]+[([b[0]], .24), ([p[0]], .20), ([t[0]], .20)])
    fig.say('shade')
    fig.node('Head'); fig.put('Head', *h, 'Skin', 1.8, reach=.018)
    fig.node('Jaw', JAW, 'Head'); fig.put('Jaw', *j, 'Skin', 1.5, reach=.014)
    for i in range(3):
        fig.node('Crown%d' % i, (0, 0, 0), 'Head'); fig.put('Crown%d' % i, *cs[i], 'Fin', .9, reach=.018)
    for s in (-1, 1):
        fig.node('Eye'+('L' if s < 0 else 'R'), (s*EYE[0], EYE[1], EYE[2]), 'Head')
    fig.node('Bead'); fig.put('Bead', *b, 'Skin', 1., reach=.018)
    fig.node('PawR'); fig.node('PawL'); fig.put('PawR', *p, 'Skin', 1., reach=.018, copies=[('PawL', mirror, True)])
    fig.node('Fluke'); fig.put('Fluke', *t, 'Fin', .9, reach=.018)
    done(fig, 'lamya.glb', polish=8)
