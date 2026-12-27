# The pond toad: one huge mouth with a body behind it, eyes on top, and a throat that fills up like a balloon before it jumps.
# evil_face.gd adds the lids and the mouth, so the front stays a plain ellipsoid around the mouth.
from bubble import *

STEP = .0100
EYE = (.345, .430, .300)
SHELL, CORE = np.array([.80, .53, .70]), np.array([0, -.075, .02])   # the face, as evil_face.gd knows it
LO, MID, HI, BELLY, WART, RING = '#4a1690', '#8a34e0', '#c88aff', '#ffcf7a', '#d6ff3c', '#3a0f78'


def on(x, z, out=0.):
    """A point on top of the body."""
    y = CORE[1]+SHELL[1]*sqrt(max(0, 1-(x/SHELL[0])**2-((z-CORE[2])/SHELL[2])**2))
    n = np.array([x/SHELL[0]**2, (y-CORE[1])/SHELL[1]**2, (z-CORE[2])/SHELL[2]**2]); n /= np.linalg.norm(n)
    return np.array([x, y, z])+n*out


WARTS = [(on(s*x, z, -r*.45), r) for s in (-1, 1) for x, z, r in ((.60, .22, .080), (.68, -.10, .098), (.50, -.30, .085), (.28, -.22, .070), (.20, -.46, .095))]+[(on(0, -.10, -.03), .078)]


def body():
    c = Clay((-1.10, -.74, -.92), (1.10, .86, .92), STEP).egg(CORE, SHELL)
    # It sits: a heavy seat, and a roll of fat under the mouth.
    c.egg((0, -.30, -.12), (.86, .36, .70), k=.16)
    t = np.linspace(-1.25, 1.25, 41)
    c.rope(np.c_[.76*np.sin(t), -.395+.05*np.cos(t), .02+.665*np.cos(t)], .092, k=.07)
    for s in (-1, 1):
        # Each eye is a ball of its own on top of the head, under a heavy brow.
        c.egg((s*EYE[0], EYE[1]-.03, EYE[2]-.11), (.265, .265, .245), k=.10)
        c.egg((s*EYE[0], EYE[1], EYE[2]+.050), (.212, .216, .175), k=.045, op=CUT)
        c.rope([(s*.100, .455, .425), (s*.22, .590, .400), (s*.37, .665, .300), (s*.485, .625, .165)], [.050, .082, .084, .060], k=.085, n=22)
        c.egg((s*.62, -.10, .42), (.15, .12, .13), k=.08)
    # Two nostrils on a small bump.
    c.egg((0, .175, .635), (.130, .070, .070), k=.08)
    return pearls(c, WARTS, .018)


def paint_body(v, n):
    c = run(v, ((-.40, LO), (-.05, MID), (.62, HI)))
    c = dab(c, BELLY, soft(-.215, -.275, v[:, 1]-.10*(1-soft(.2, .7, v[:, 2])))*soft(-.25, .10, v[:, 2]))
    for p, r in WARTS:
        c = dab(c, RING, .55*soft(1.62, 1.20, near(v, p, r))); c = dab(c, WART, soft(1.14, .98, near(v, p, r)))
    for s in (-1, 1):
        d = np.sqrt(((v[:, 0]-s*EYE[0])/.238)**2+((v[:, 1]-EYE[1])/.242)**2)
        c = dab(c, '#2e0a66', .78*soft(1.16, .86, d)*(v[:, 2] > .16))
        c = dab(c, '#ff7ad0', .55*soft(1.1, .1, near(v, (s*.62, -.08, .53), .16)))
        c = dab(c, '#2e0a66', soft(1.25, .8, np.hypot((v[:, 0]-s*.060)/.026, (v[:, 1]-.180)/.018))*(v[:, 2] > .55))
    return c


def sac():
    """The throat. Its node is where it hangs from, so it swells down and forward."""
    return Clay((-.52, -.60, -.30), (.52, .26, .62), STEP).egg((0, -.17, .17), (.42, .345, .37))


def arm():
    """A front leg, from the shoulder: short, fat and turned in, with three round toes."""
    c = Clay((-.22, -.66, -.22), (.42, .20, .52), STEP*.95)
    c.rope([(0, 0, 0), (.085, -.17, .05), (.060, -.36, .12), (.035, -.46, .17)], [.135, .118, .098, .092], k=.03, n=22)
    for a in (-.62, 0., .62):
        c.rope([(.035, -.475, .17), (.035+.17*sin(a), -.500, .17+.17*cos(a))], [.066, .062], k=.035, n=6); c.egg((.035+.215*sin(a), -.496, .17+.215*cos(a)), .076, k=.02)
    return c


def thigh():
    """A folded hind leg, from the hip: a ham and a long foot under it."""
    c = Clay((-.30, -.62, -.50), (.56, .34, .72), STEP)
    c.egg((.06, -.04, -.04), (.235, .275, .345), turned(x=-.35), k=.03)
    c.rope([(.12, -.20, .20), (.20, -.36, .02), (.20, -.42, -.10)], [.115, .100, .092], k=.05, n=16)
    c.rope([(.20, -.430, -.10), (.22, -.445, .20), (.24, -.450, .36)], [.080, .078, .072], k=.04, n=12)
    for a in (-.50, .02, .54):
        c.rope([(.24, -.450, .34), (.24+.20*sin(a), -.455, .34+.20*cos(a))], [.062, .058], k=.035, n=6); c.egg((.24+.250*sin(a), -.450, .34+.250*cos(a)), .072, k=.02)
    return c


def paint_limb(tips):
    def fn(v, n):
        c = run(v, ((-.44, MID), (-.10, MID), (.20, HI)))
        for p in tips:
            c = dab(c, WART, soft(.100, .078, near(v, p, 1.)))
        return c
    return fn


ARM_TIPS = [(.035+.215*sin(a), -.496, .17+.215*cos(a)) for a in (-.62, 0., .62)]
FOOT_TIPS = [(.24+.250*sin(a), -.450, .34+.250*cos(a)) for a in (-.50, .02, .54)]

if __name__ == '__main__':
    fig = Figure('Toad', 1024)
    b = skin(body(), 17000, paint_body)
    s_ = skin(sac(), 1800, lambda v, n: dab(run(v, ((-.45, '#ff8a6a'), (.05, '#ffb87a'))), '#ffe9b0', .7*soft(.30, .52, v[:, 2])))
    a_ = skin(arm(), 2200, paint_limb(ARM_TIPS)); t_ = skin(thigh(), 2600, paint_limb(FOOT_TIPS))
    fig.say('sculpted')
    shade([([b[0]], .40), ([s_[0]], .20), ([a_[0]], .20), ([t_[0]], .22)])
    fig.say('shade')
    keep = seen([[(b[1].v, b[1].f)]], wide=1.4, tall=.8)
    fig.node('ToadBody')
    fig.put('ToadBody', b[0], b[1].pick(keep[0]), 'Skin', 1.15, reach=.014)
    fig.node('Sac', (0, -.22, .36)); fig.put('Sac', *s_, 'Sac', .8, reach=.012)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Eye'+n, (s*EYE[0], EYE[1], EYE[2]))
        fig.node('Arm'+n, (s*.52, -.16, .34)); fig.node('Thigh'+n, (s*.64, -.20, -.16))
    fig.put('ArmR', *a_, 'Skin', .9, reach=.012, copies=[('ArmL', mirror, True)])
    fig.put('ThighR', *t_, 'Skin', .9, reach=.012, copies=[('ThighL', mirror, True)])
    done(fig, 'pond_toad.glb', polish=26)
