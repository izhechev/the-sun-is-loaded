# The snail from the glasshouse: a cinnamon roll with a bad temper. It pulls everything in and comes at you as a wheel.
# Its shell turns around its own middle, the rest of it hangs on two joints that slide inside. evil_face.gd adds eyes and lids.
from bubble import *

STEP = .0125
FINE = .0105
HUB = (0, .16, -.26)                       # the middle of the shell
NECK = (0, -.36, .34)                      # from here the head stands up
EYE = (.255, .700, .120)                   # seen from there, on top of two stalks
JAW = (0, .150, .150)
R = .74
SLIME, MOSS, LEAF, BELLY, PLUM, BERRY, ROSE, CREAM, GOLD, INK, IVORY = '#7fd23a', '#35a83e', '#167a4a', '#ffdf8a', '#5a1a8a', '#b03ad8', '#ff7ab8', '#ffe9c4', '#ffc63c', '#2a0a4a', '#fffaf0'


def swirl(n=150):
    """A fat tube rolled up two and a half times, seen from the side: it lies in the plane of Y and Z."""
    t = np.linspace(0, 1, n)
    a = 2.45*tau*t+.5
    r = .06+.50*t**.92
    return np.c_[np.zeros(n), r*np.sin(a), -r*np.cos(a)], .13+.135*t


def shell():
    c = Clay((-.62, -.92, -.92), (.62, .92, .92), STEP)
    p, r = swirl()
    c.rope(p, r, k=.02)
    c.egg((0, 0, 0), (.36, .60, .60), k=.05)
    # The heart of the roll stands out on both sides.
    for s in (-1, 1):
        q = p.copy(); q[:, 0] = s*(.16+.20*(1-np.linspace(0, 1, len(p)))**1.3)
        c.rope(q[:110], r[:110]*.92, k=.022)
    for i in range(7):
        # Round knobs along the outside, as on a wheel of a tractor.
        a = 2.45*tau+.5-.62*i
        at = np.array([0, (.56-.018*i)*sin(a), -(.56-.018*i)*cos(a)])
        c.egg(at*(1.0+.42), (.105, .100, .100), k=.05)
    return c


def paint_shell(v, n):
    p, _ = swirl(150)
    flat = v.copy(); flat[:, 0] = 0
    d, along = lines(flat, [p], [np.full(150, .2)])
    t = along/149
    c = run(v, ((0, ROSE), (.35, BERRY), (.75, PLUM), (1., PLUM)), t)
    # A stripe of icing that runs along the roll.
    c = dab(c, CREAM, .95*soft(.55, .35, np.abs(((t*26) % 1)-.5)*2)*soft(.10, .24, np.abs(v[:, 0])))
    knob = np.zeros(len(v))
    for i in range(7):
        a = 2.45*tau+.5-.62*i
        at = np.array([0, (.56-.018*i)*sin(a), -(.56-.018*i)*cos(a)])*1.42
        knob = np.maximum(knob, soft(1.35, 1.0, near(v, at, .105)))
    return dab(c, GOLD, knob)


def foot():
    """What it crawls on: a long tongue with a frill, from the tail to the chin."""
    c = Clay((-.62, -.66, -1.12), (.62, .06, .78), STEP)
    c.rope([(0, -.50, -1.0), (0, -.47, -.55), (0, -.43, .0), (0, -.44, .40), (0, -.46, .60)], [.075, .22, .285, .250, .180], k=.05, n=22)
    for s in (-1, 1):
        for i in range(9):
            z = -.72+.155*i
            c.egg((s*(.27+.06*sin(pi*(i+.5)/9)), -.565, z), (.105, .058, .092), k=.045)
    return c


def paint_foot(v, n):
    c = run(v, ((-.58, BELLY), (-.48, SLIME), (-.28, MOSS), (-.05, LEAF)))
    return dab(c, LEAF, .5*soft(-.4, -1.0, v[:, 2]))


def head():
    """It stands on its neck. The jaw is cut away."""
    c = Clay((-.62, -.22, -.42), (.62, 1.02, .72), FINE)
    c.rope([(0, -.10, -.12), (0, .08, .02), (0, .26, .12)], [.24, .26, .30], k=.06, n=14)
    c.egg((0, .270, .150), (.375, .270, .340), k=.08)
    for s in (-1, 1):
        # Stalks, and on each a ball with a heavy brow.
        c.rope([(s*.15, .42, .06), (s*.21, .55, .06), (s*EYE[0], EYE[1]-.12, EYE[2]-.05)], [.088, .076, .090], k=.045, n=12)
        c.egg((s*EYE[0], EYE[1]-.005, EYE[2]-.055), (.180, .178, .160), k=.03)
        c.egg((s*EYE[0], EYE[1], EYE[2]+.045), (.142, .138, .125), k=.03, op=CUT)
        c.rope([(s*.075, EYE[1]+.035, EYE[2]+.135), (s*.19, EYE[1]+.135, EYE[2]+.110), (s*.33, EYE[1]+.195, EYE[2]+.03), (s*.43, EYE[1]+.235, EYE[2]-.08)], [.038, .058, .054, .022], k=.03, n=18)
        c.egg((s*.29, .20, .24), (.12, .10, .13), k=.06)
    c.field(lambda x, y, z: (.135+.30*np.abs(x)**1.6)-y, k=.025, op=KEEP, low=(-.62, -.22, .10), high=(.62, .60, .72))
    c.egg((0, .125, .30), (.27, .10, .24), k=.03, op=CUT)
    for x, l, t in ((-.265, .09, .030), (-.170, .17, .044), (-.060, .10, .032), (.050, .13, .036), (.155, .19, .046), (.262, .08, .028)):
        z = .15+.335*sqrt(max(0, 1-(x/.38)**2))-.035
        tear(c, (x, .135+.30*abs(x)**1.6+.035, z), (x*.2, -1, .06), l+.035, t, .12, (0, 0, -.03), .008, belly=.22)
    return c


def paint_head(v, n):
    x, y, z = v.T
    c = run(v, ((-.10, LEAF), (.10, MOSS), (.34, SLIME), (.60, SLIME)))
    c = dab(c, BELLY, soft(.05, .22, z)*soft(.24, .15, y-.30*np.abs(x)**1.6)*.8)
    for s in (-1, 1):
        d = np.sqrt(((x-s*EYE[0])/.150)**2+((y-EYE[1])/.146)**2+((z-EYE[2]-.045)/.15)**2)
        c = dab(c, INK, soft(1.18, .96, d))
        c = dab(c, INK, rope_ink(v, [(s*.075, EYE[1]+.035, EYE[2]+.135), (s*.19, EYE[1]+.135, EYE[2]+.110), (s*.33, EYE[1]+.195, EYE[2]+.03), (s*.43, EYE[1]+.235, EYE[2]-.08)], [.038, .058, .054, .022]))
        c = dab(c, ROSE, .55*soft(1.1, .2, near(v, (s*.30, .21, .34), .11)))
    c = dab(c, '#4a0830', soft(1.06, .94, np.sqrt((x/.27)**2+((y-.125)/.10)**2+((z-.30)/.24)**2)))
    teeth = soft(.115+.30*.0, .090, y-.30*np.abs(x)**1.6)*soft(.30, .36, z+.35*np.abs(x))*(y < .135+.30*np.abs(x)**1.6)
    return dab(c, IVORY, teeth)


def jaw():
    """The lower lip, seen from its hinge: a fat smile with teeth of its own."""
    c = Clay((-.46, -.26, -.18), (.46, .24, .48), FINE)
    c.egg((0, -.045, .06), (.330, .150, .285))
    c.field(lambda x, y, z: (-.035+.30*np.abs(x)**1.6)-y, k=.02, op=CUT)
    c.egg((0, -.02, .06), (.235, .085, .200), k=.02, op=CUT)
    c.egg((0, -.085, .10), (.150, .060, .150), k=.02)
    for x, l, t in ((-.225, .10, .032), (-.110, .07, .028), (.0, .11, .034), (.105, .08, .028), (.215, .13, .036)):
        z = .06+.285*sqrt(max(0, 1-(x/.33)**2))-.045
        tear(c, (x, -.075+.30*abs(x)**1.6, z), (x*.2, 1, .05), l+.045, t, .12, (0, 0, -.02), .008, belly=.22)
    return c


def paint_jaw(v, n):
    x, y, z = v.T
    c = run(v, ((-.18, MOSS), (-.08, SLIME)))
    c = dab(c, BELLY, .8*soft(.10, .22, z)*soft(-.16, -.06, y))
    c = dab(c, '#ff5a8a', soft(1.12, .98, np.sqrt((x/.235)**2+((y+.02)/.085)**2+((z-.06)/.20)**2)))
    return dab(c, IVORY, soft(-.030, -.005, y-.30*np.abs(x)**1.6)*soft(.16, .22, z+.4*np.abs(x)))


if __name__ == '__main__':
    fig = Figure('Snail', 1024)
    a, b, h, j = skin(shell(), 6500, paint_shell), skin(foot(), 2600, paint_foot), skin(head(), 5200, paint_head), skin(jaw(), 1700, paint_jaw)
    fig.say('sculpted')
    shade([([a[0]], .26), ([b[0]], .22), ([h[0]], .22), ([j[0]], .14)])
    fig.node('Shell', HUB); fig.put('Shell', *a, 'Skin', 1.2, reach=.014)
    fig.node('Foot'); fig.put('Foot', *b, 'Skin', .9, reach=.014)
    fig.node('Head', NECK); fig.put('Head', *h, 'Skin', 1.4, reach=.012)
    fig.node('Jaw', JAW, 'Head'); fig.put('Jaw', *j, 'Skin', 1.2, reach=.010)
    for s in (-1, 1):
        fig.node('Eye'+('L' if s < 0 else 'R'), (s*EYE[0], EYE[1], EYE[2]), 'Head')
    done(fig, 'shell_snail.glb', polish=8)
