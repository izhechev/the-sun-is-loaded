# The coral crab: a fat red bun with eyes on top, boxing gloves for claws and bubbles of coral on its back.
# evil_face.gd adds the lids and the mouth, so the front stays a plain ellipsoid around the mouth.
from bubble import *

STEP = .0095
EYE = (.268, .345, .440)
SHELL, CORE = np.array([.80, .56, .62]), np.array([0, -.03, 0])     # the face, as evil_face.gd knows it
LO, RED, HI, CREAM, SPOT = '#b80c30', '#ff2f3f', '#ff7a4c', '#ffe2a4', '#ffb457'


def on(x, z, out=0.):
    """A point on top of the shell."""
    y = CORE[1]+SHELL[1]*sqrt(max(0, 1-(x/SHELL[0])**2-(z/SHELL[2])**2))
    n = np.array([x/SHELL[0]**2, (y-CORE[1])/SHELL[1]**2, z/SHELL[2]**2]); n /= np.linalg.norm(n)
    return np.array([x, y, z])+n*out


SPOTS = [(on(s*x, z, -r*.42), r) for s in (-1, 1) for x, z, r in ((.52, .10, .115), (.36, -.14, .085), (.60, -.20, .078), (.16, -.30, .100))]+[(on(0, -.02, -.035), .080)]


def shell():
    c = Clay((-1.02, -.68, -.84), (1.02, .80, .86), STEP).egg(CORE, SHELL)
    # A fat roll around the middle, where the red shell sits on the pale belly.
    t = np.linspace(0, tau, 65)
    c.rope(np.c_[.775*np.sin(t), -.105+.02*np.cos(2*t), .598*np.cos(t)], .062, k=.05)
    for s in (-1, 1):
        # Each eye sits in a round bulge under a heavy brow.
        c.egg((s*EYE[0], EYE[1]-.02, EYE[2]-.10), (.245, .235, .225), k=.07)
        c.egg((s*EYE[0], EYE[1], EYE[2]+.055), (.205, .212, .175), k=.045, op=CUT)
        c.rope([(s*.045, .385, .585), (s*.17, .490, .560), (s*.34, .565, .465), (s*.50, .560, .330)], [.058, .080, .078, .050], k=.050, n=22)
        c.egg((s*.60, .0, .10), (.17, .15, .17), k=.06)
        c.egg((s*.415, -.02, .535), (.125, .10, .10), k=.07)
        for j in range(3):
            c.egg((s*.55, -.13, .25-.22*j), (.125, .115, .115), k=.05)
    pearls(c, SPOTS, .018)
    return c


def paint_shell(v, n):
    c = run(v, ((-.18, LO), (.04, RED), (.52, HI)))
    belly = soft(-.13, -.18, v[:, 1])
    c = dab(c, CREAM, belly); c = dab(c, '#f7b974', belly*soft(-.30, -.56, v[:, 1]))
    for p, r in SPOTS:
        c = dab(c, SPOT, soft(1.20, .98, near(v, p, r)))
    for s in (-1, 1):
        d = np.sqrt(((v[:, 0]-s*EYE[0])/.232)**2+((v[:, 1]-EYE[1])/.236)**2)
        c = dab(c, '#8a0a2c', .75*soft(1.16, .86, d)*(v[:, 2] > .30))
        c = dab(c, '#ff8a6a', .8*soft(1.15, .1, near(v, (s*.43, -.01, .62), .15)))
    return c


def coral():
    """Two bunches of fat stems with a ball on each end."""
    c = Clay((-.86, .10, -.52), (.86, .98, .16), STEP)
    for s in (-1, 1):
        for (x, z), (dx, dz), l, r in (((.40, -.20), (.10, -.04), .36, .068), ((.50, -.12), (.42, .02), .27, .058), ((.30, -.28), (-.18, -.14), .26, .056)):
            a = np.array([s*x, .30, z]); b = a+np.array([s*dx, 1., dz])/np.linalg.norm([dx, 1., dz])*l
            m = (a+b)/2+np.array([s*.03, 0, 0])
            c.rope([a, m, b], [r*1.1, r*.92, r], k=.03, n=12); c.egg(b, r*1.62, k=.03)
    return c


def pincer():
    """The right claw, from its shoulder: a boxing glove with a fat hooked finger."""
    c = Clay((-.18, -.26, -.22), (1.00, .98, .66), STEP)
    c.rope([(0, 0, 0), (.20, -.02, .09), (.36, .02, .17)], [.125, .118, .128], k=.03, n=10)
    c.egg((.545, .235, .325), (.275, .275, .215), k=.05)
    c.rope([(.66, .34, .315), (.785, .52, .305), (.745, .70, .295), (.61, .80, .285)], [.175, .158, .118, .070], k=.06, n=26)
    for x, y, r in ((.60, .56, .050), (.625, .665, .042)):
        c.egg((x, y, .30), r, k=.02)
    return c


def snap():
    """The thumb."""
    c = Clay((-.34, -.22, -.22), (.22, .56, .24), STEP)
    c.rope([(.01, -.02, 0), (-.125, .13, .02), (-.125, .29, .03), (-.03, .405, .03)], [.135, .130, .100, .062], k=.03, n=24)
    c.egg((.005, .20, .03), .042, k=.02)
    return c


def leg():
    """One leg pointing along +X. The three on each side are the same leg, turned."""
    c = Clay((-.14, -.70, -.18), (.68, .32, .18), STEP*.9)
    c.rope([(0, 0, 0), (.20, .125, 0), (.41, .110, 0), (.515, -.08, .008), (.480, -.32, .012), (.385, -.515, .005)], [.100, .108, .104, .090, .070, .046], n=34)
    return c


def paint_claw(tip):
    def fn(v, n):
        c = run(v, ((-.15, LO), (.12, RED), (.70, HI)))
        return dab(c, CREAM, soft(.24, .08, near(v, tip, 1.)))
    return fn


def about(a, side=1):
    """Turn a leg forward or back, for the left or the right."""
    def fn(v):
        x, z = v[:, 0]*cos(a)+v[:, 2]*sin(a), -v[:, 0]*sin(a)+v[:, 2]*cos(a)
        return np.c_[x*side, v[:, 1], z]
    return fn


TURN = (-.30, .06, .54)      # how far each pair of legs points forward


def parts():
    teeth = lambda spots, base: (lambda v, n: np.where(np.any([near(v, p, r) < 1.12 for p, r in spots], 0)[:, None], rgb(CREAM), base(v, n)))
    return {'shell': skin(shell(), 17000, paint_shell),
            'coral': skin(coral(), 3600, lambda v, n: run(v, ((.36, '#ff5a7a'), (.62, '#ffa06a'), (.80, '#ffe08a'))), keep=8),
            'pincer': skin(pincer(), 4200, teeth(((np.array([.60, .56, .30]), .050), (np.array([.625, .665, .30]), .042)), paint_claw(np.array([.60, .80, .285])))),
            'snap': skin(snap(), 1500, teeth(((np.array([.005, .20, .03]), .042),), lambda v, n: dab(run(v, ((-.15, LO), (.05, RED), (.40, HI))), CREAM, soft(.20, .06, near(v, (-.03, .405, .03), 1.))))),
            'leg': skin(leg(), 1500, lambda v, n: dab(run(v, ((-.45, LO), (-.05, RED), (.22, HI))), CREAM, soft(-.38, -.50, v[:, 1])))}


if __name__ == '__main__':
    fig = Figure('Crab', 1024)
    p = parts()
    fig.say('sculpted', {k: len(h.f)//1000 for k, (h, _) in p.items()})
    shade([([p['shell'][0], p['coral'][0]], .40)]+[([p[k][0]], .22) for k in ('pincer', 'snap', 'leg')])
    fig.say('shade')
    keep = seen([[(p[k][1].v, p[k][1].f) for k in ('shell', 'coral')]], wide=1.35, tall=.75)
    fig.node('CrabBody')
    fig.put('CrabBody', p['shell'][0], p['shell'][1].pick(keep[0]), 'Skin', 1.15, reach=.014)
    fig.put('CrabBody', p['coral'][0], p['coral'][1].pick(keep[1]), 'Skin', .85, reach=.012)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Eye'+n, (s*EYE[0], EYE[1], EYE[2]))
        fig.node('Pincer'+n, (s*.55, 0, .03)); fig.node('Snap'+n, (s*.42, .29, .33), 'Pincer'+n)
        for j in range(3):
            fig.node('Leg%s%d' % (n, j), (s*.51, -.12, .25-.22*j))
    # The left claw is the bigger one.
    big = lambda v: mirror(v)*1.10
    fig.put('PincerR', *p['pincer'], 'Skin', 1., reach=.012, copies=[('PincerL', big, True)])
    fig.put('SnapR', *p['snap'], 'Skin', 1., reach=.010, copies=[('SnapL', big, True)])
    where = [('Leg%s%d' % (n, j), about(TURN[j], s), s < 0) for s, n in ((1, 'R'), (-1, 'L')) for j in range(3)]
    fig.put(where[0][0], *p['leg'], 'Skin', .9, reach=.010, first=where[0][1:], copies=where[1:])
    done(fig, 'coral_crab.glb')
