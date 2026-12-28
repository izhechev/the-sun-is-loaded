# The hare from the moon. It pounds rice cakes up there with a hammer as big as itself, and it does not like visitors.
# evil_face.gd adds eyes and lids. The hammer lies along Y, its head up, and turns around its grip.
from bubble import *

STEP = .0125
FINE = .0105
HEAD = (0, .34, .06)
EYE = (.205, .195, .335)
JAW = (0, .045, .185)
SHOULDER, HIP = (.36, .08, .06), (.27, -.42, .02)
MILK, PEARL, LILAC, DUSK, ROSE, PINK, INK, WOOD, BARK, RED, GOLD, IVORY = '#ffffff', '#e9e4ff', '#b7a8f4', '#6a58c8', '#ff9ac4', '#ff5a94', '#241058', '#e09a4a', '#9a4a24', '#ef2342', '#ffc83e', '#fffaf0'


def body():
    c = Clay((-.62, -.72, -.62), (.62, .42, .58), STEP)
    c.egg((0, -.26, 0), (.410, .400, .360)).egg((0, .08, .02), (.285, .290, .255), k=.16)
    for i in range(7):
        # A bib of soft tufts.
        a = -1.0+2.0*i/6
        tear(c, (.20*sin(a), .20, .14+.10*cos(a)), (sin(a)*.8, -1, .55), .24+.06*(i == 3), .080, .30, (0, 0, -.10), .035, belly=.32)
    c.egg((0, -.36, -.38), (.170, .165, .165), k=.05)
    return c


def paint_body(v, n):
    c = run(v, ((-.62, LILAC), (-.30, PEARL), (.10, MILK)))
    # The bib is dark, so that you see its teeth.
    c = dab(c, DUSK, soft(.16, .27, v[:, 2])*soft(-.26, -.06, v[:, 1])*soft(.36, .22, np.abs(v[:, 0])))
    return dab(c, LILAC, .8*soft(-.05, -.34, v[:, 2])*soft(.35, .0, v[:, 1]))


EAR = [((.13, .36, -.06), (.24, .70, -.12), (.30, 1.06, -.10), (.44, 1.30, .06)), ((.13, .36, -.06), (.20, .72, -.14), (.17, 1.10, -.22), (.24, 1.42, -.30))]


def head():
    c = Clay((-.66, -.30, -.42), (.66, 1.62, .62), FINE)
    c.egg((0, .150, .030), (.380, .330, .345))
    for s in (-1, 1):
        # Fat cheeks, and ears that are not the same: one is folded over.
        c.egg((s*.215, .010, .190), (.190, .155, .170), k=.08)
        path = np.array(EAR[0 if s > 0 else 1])*np.array([s, 1, 1])
        c.rope(path, [.105, .135, .125, .050], k=.05, n=26)
        c.rope(path+np.array([0, 0, .095]), [.03, .080, .070, .015], k=.03, n=26, op=CUT)
        c.egg((s*EYE[0], EYE[1], EYE[2]+.045), (.142, .136, .120), k=.03, op=CUT)
        c.rope([(s*.040, .245, .395), (s*.125, .335, .370), (s*.265, .400, .270), (s*.370, .440, .120)], [.034, .056, .058, .024], k=.030, n=20)
        # Whiskers like thorns.
        for w, up in ((.02, .10), (-.05, -.08)):
            tear(c, (s*.36, .02+w, .20), (s*1., up, .05), .20, .030, .16, (0, 0, -.12), .012, belly=.2)
    c.field(lambda x, y, z: (.030+.55*np.abs(x)**1.8)-y, k=.022, op=KEEP, low=(-.66, -.30, .10), high=(.66, .30, .62))
    c.egg((0, .020, .250), (.262, .105, .180), k=.025, op=CUT)
    for x, l, t in ((-.245, .10, .032), (-.130, .25, .052), (-.020, .10, .032), (.105, .29, .054), (.235, .13, .034)):
        z = .19+.170*sqrt(max(0, 1-(x/.35)**2))
        tear(c, (x, .030+.55*abs(x)**1.8+.040, z), (x*.25, -1, .05), l+.04, t, .10, (0, 0, -.04), .008, belly=.22)
    return c


def paint_head(v, n):
    x, y, z = v.T
    c = run(v, ((-.14, PEARL), (.10, MILK), (.80, MILK), (1.10, LILAC), (1.40, DUSK)))
    c = dab(c, LILAC, .7*soft(-.02, -.32, z)*(y < .5))
    for s in (-1, 1):
        d = np.sqrt(((x-s*EYE[0])/.150)**2+((y-EYE[1])/.144)**2+((z-EYE[2]-.045)/.14)**2)
        c = dab(c, INK, soft(1.18, .96, d))
        # Dark make-up that runs back from the eyes.
        c = dab(c, '#8a5af0', .55*soft(1.5, .8, np.sqrt(((x-s*(EYE[0]+.04))/.19)**2+((y-EYE[1]-.02)/.17)**2))*(z > .05))
        c = dab(c, INK, soft(1.18, .96, d))
        c = dab(c, INK, rope_ink(v, [(s*.040, .245, .395), (s*.125, .335, .370), (s*.265, .400, .270), (s*.370, .440, .120)], [.034, .056, .058, .024]))
        path = smooth_path(np.array(EAR[0 if s > 0 else 1])*np.array([s, 1, 1])+np.array([0, 0, .085]), 20)
        e, along = lines(v, [path], [np.interp(np.linspace(0, 1, 21), [0, .33, .66, 1], [.03, .085, .075, .02])])
        c = c+(run(v, ((0, ROSE), (12, PINK), (20, '#c03a8a')), along)-c)*(soft(1.12, .90, e)*(y > .42))[:, None]
        c = dab(c, ROSE, .75*soft(1.1, .2, near(v, (s*.300, .045, .300), .105)))
    c = dab(c, PINK, soft(1.15, .85, np.sqrt((x/.052)**2+((y-.075)/.036)**2))*(z > .30))
    c = dab(c, '#4a0830', soft(1.06, .94, np.sqrt((x/.262)**2+((y-.020)/.105)**2+((z-.250)/.180)**2)))
    edge = .030+.55*np.abs(x)**1.8
    c = dab(c, '#8a72ea', .95*soft(.105, .050, np.abs(y-edge-.020))*soft(.10, .20, z)*soft(.40, .32, np.abs(x)))
    # The back of the mouth.
    c = dab(c, '#4a0830', soft(.2, .6, n[:, 2])*soft(.0, -.04, y-edge)*soft(.17, .13, z)*(z > .0)*soft(.31, .26, np.abs(x)))
    # Only what hangs below the lip is a tooth.
    fangs = np.zeros(len(v))
    for q, l, t in ((-.245, .10, .032), (-.130, .25, .052), (-.020, .10, .032), (.105, .29, .054), (.235, .13, .034)):
        fangs = np.maximum(fangs, soft(1.5, 1.15, np.abs(x-q)/t))
    return dab(c, IVORY, soft(.0, -.03, y-edge)*(z > .14)*fangs)


def jaw():
    c = Clay((-.38, -.24, -.18), (.38, .24, .34), FINE)
    c.egg((0, -.075, .035), (.295, .140, .220))
    c.field(lambda x, y, z: (-.045+.55*np.abs(x)**1.8)-y, k=.02, op=CUT)
    c.egg((0, -.050, .035), (.215, .080, .160), k=.02, op=CUT)
    c.egg((0, -.095, .055), (.110, .045, .105), k=.02)
    for x, l, t in ((-.190, .13, .034), (-.050, .09, .028), (.065, .11, .030), (.190, .15, .036)):
        z = .035+.220*sqrt(max(0, 1-(x/.295)**2))-.040
        tear(c, (x, -.085+.55*abs(x)**1.8, z), (x*.2, 1, .05), l+.04, t, .10, (0, 0, -.02), .008, belly=.22)
    return c


def paint_jaw(v, n):
    x, y, z = v.T
    c = run(v, ((-.22, DUSK), (-.06, '#8a72ea')))
    c = dab(c, '#ff4a80', soft(1.12, .98, np.sqrt((x/.215)**2+((y+.050)/.080)**2+((z-.035)/.160)**2)))
    return dab(c, IVORY, soft(-.040, -.012, y-.55*np.abs(x)**1.8)*soft(.08, .13, z+.3*np.abs(x)))


def arm():
    c = Clay((-.16, -.52, -.20), (.36, .18, .34), FINE)
    c.rope([(0, 0, 0), (.10, -.16, .03), (.12, -.32, .12)], [.105, .098, .105], k=.03, n=14)
    c.egg((.12, -.36, .15), (.125, .115, .125), k=.04)
    for a in (-.55, 0., .55):
        c.egg((.12+.10*sin(a), -.40, .15+.105*cos(a)), .056, k=.03)
    return c


def foot():
    """A long foot, from the hip. It thumps when it is angry."""
    c = Clay((-.24, -.44, -.26), (.34, .22, .62), FINE)
    c.egg((.03, -.03, -.02), (.190, .200, .230)).rope([(.05, -.26, -.06), (.06, -.285, .20), (.07, -.275, .40)], [.105, .112, .118], k=.06, n=12)
    for a in (-.42, 0., .42):
        c.egg((.07+.115*sin(a), -.275, .40+.115*cos(a)), .062, k=.03)
    return c


def paint_limb(tips):
    def fn(v, n):
        c = run(v, ((-.36, LILAC), (-.18, PEARL), (.05, MILK)))
        for p in tips:
            c = dab(c, ROSE, .9*soft(.085, .060, near(v, p, 1.)))
        return c
    return fn


def hammer():
    """A mallet like the ones for pounding rice: a fat piece of a trunk on a stick, tied with a red ribbon."""
    c = Clay((-.62, -.62, -.42), (.62, 1.06, .42), STEP)
    c.rope([(0, -.52, 0), (0, .70, 0)], .068, k=.02).egg((0, -.53, 0), .092, k=.03)
    c.rope([(-.42, .72, 0), (-.30, .72, 0), (0, .72, 0), (.30, .72, 0), (.42, .72, 0)], [.250, .285, .262, .285, .250], k=.02, n=22)
    for s in (-1, 1):
        c.block((s*.60, .72, 0), (.13, .5, .5), op=CUT, k=.03)
        c.rope([(s*.36+0*sin(a), .72+.285*sin(a), .285*cos(a)) for a in np.linspace(0, tau, 25)], .040, k=.02)
    return c


def paint_hammer(v, n):
    x, y, z = v.T
    c = run(v, ((-.55, RED), (-.44, GOLD), (-.36, WOOD), (.30, WOOD), (.60, '#f4b868')))
    end = soft(.42, .46, np.abs(x))
    rings = np.hypot(y-.72, z)
    c = dab(c, '#ffe0a8', end)
    c = dab(c, BARK, end*soft(.35, .6, np.sin(rings*62))*.7)
    c = dab(c, RED, soft(.060, .045, np.abs(np.abs(x)-.36))*soft(.262, .285, rings)*(y > .3))
    # Moons burned into the wood.
    for s in (-1, 1):
        d = np.hypot(x, y-.72)
        c = dab(c, BARK, soft(1.1, .9, d/.110)*soft(.9, 1.1, np.hypot(x-.045, y-.745)/.092)*(s*z > .15))
    return c


if __name__ == '__main__':
    fig = Figure('Hare', 1024)
    b, h, j = skin(body(), 3400, paint_body), skin(head(), 7600, paint_head), skin(jaw(), 1500, paint_jaw)
    a, f = skin(arm(), 1500, paint_limb([(.12+.10*sin(q), -.40, .15+.105*cos(q)) for q in (-.55, 0., .55)])), skin(foot(), 2000, paint_limb([(.07+.115*sin(q), -.275, .40+.115*cos(q)) for q in (-.42, 0., .42)]))
    m = skin(hammer(), 3000, paint_hammer)
    fig.say('sculpted')
    shade([([b[0]], .26), ([h[0]], .24), ([j[0]], .12), ([a[0]], .14), ([f[0]], .16), ([m[0]], .18)])
    fig.node('Body'); fig.put('Body', *b, 'Skin', 1., reach=.014)
    fig.node('Head', HEAD); fig.put('Head', *h, 'Skin', 1.4, reach=.012)
    fig.node('Jaw', JAW, 'Head'); fig.put('Jaw', *j, 'Skin', 1.2, reach=.010)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Eye'+n, (s*EYE[0], EYE[1], EYE[2]), 'Head')
        fig.node('Arm'+n, (s*SHOULDER[0], SHOULDER[1], SHOULDER[2])); fig.node('Foot'+n, (s*HIP[0], HIP[1], HIP[2]))
    fig.put('ArmR', *a, 'Skin', .9, reach=.010, copies=[('ArmL', mirror, True)])
    fig.put('FootR', *f, 'Skin', .9, reach=.012, copies=[('FootL', mirror, True)])
    fig.node('Hammer'); fig.put('Hammer', *m, 'Skin', 1., reach=.012)
    done(fig, 'moon_hare.glb', polish=8)
