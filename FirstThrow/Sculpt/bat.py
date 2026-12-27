# The night bat: a ball of fur with ears as big as its head, and wings like two umbrellas that somebody has blown up.
# Each wing has two joints, so it can fold them for the dive. evil_face.gd adds the lids and the mouth.
from bubble import *

STEP = .0095
EYE = (.205, .125, .345)
SHELL, CORE = np.array([.56, .52, .47]), np.array([0, 0, .04])   # the face, as evil_face.gd knows it
LO, MID, HI, BIB, ROSE, PINK, CLAW = '#1a2cc0', '#3f6bff', '#93c6ff', '#fff0f6', '#ff2f86', '#ffa8cf', '#fff0c4'
BIBS = [(a, .27-.04*abs(i-3)) for i, a in enumerate(np.linspace(-1.15, 1.15, 7))]


def body():
    c = Clay((-.74, -.80, -.62), (.74, .92, .70), STEP).egg(CORE, SHELL)
    c.egg((0, -.24, -.02), (.45, .34, .40), k=.14)
    for s in (-1, 1):
        c.egg((s*EYE[0], EYE[1], EYE[2]+.035), (.178, .186, .150), k=.045, op=CUT)
        c.rope([(s*.034, .205, .474), (s*.14, .318, .462), (s*.290, .415, .352), (s*.405, .405, .205)], [.052, .080, .078, .048], k=.05, n=22)
        c.egg((s*.345, -.085, .325), (.110, .095, .095), k=.06)
    # Three curls that lean back.
    for z, l, r in ((.22, .20, .088), (.04, .26, .100), (-.15, .22, .092)):
        tear(c, (0, .42-.5*max(0, z-.1)-.35*max(0, -.05-z), z), (0, 1, -.22), l, r, .44, (0, 0, -.18), .05)
    # A bib of seven fat tufts.
    for a, l in BIBS:
        tear(c, (.34*sin(a), -.375-.02*cos(a), .03+.29*cos(a)), (.50*sin(a), -1, .22*cos(a)), l, .112, .40, (0, 0, -.06), .035)
    return c


def paint_body(v, n):
    c = run(v, ((-.42, LO), (.02, MID), (.60, HI)))
    # The bib: everything below a round neckline in front.
    line = -.255-.085*(1-soft(.10, .46, np.abs(v[:, 0])))
    c = dab(c, BIB, soft(line+.012, line-.018, v[:, 1])*soft(-.06, .04, v[:, 2])); c = dab(c, PINK, .85*soft(-.46, -.64, v[:, 1])*soft(-.06, .04, v[:, 2]))
    for s in (-1, 1):
        d = np.sqrt(((v[:, 0]-s*EYE[0])/.200)**2+((v[:, 1]-EYE[1])/.208)**2)
        c = dab(c, '#0e1470', .80*soft(1.18, .86, d)*(v[:, 2] > .18))
        c = dab(c, '#ff6fb4', .65*soft(1.1, .1, near(v, (s*.350, -.080, .415), .13)))
    return c


EAR = np.array([.16, 1, 0])


def ear():
    """A cup that you could catch rain in."""
    c = Clay((-.34, -.20, -.30), (.46, .86, .30), STEP)
    tear(c, (0, 0, 0), EAR, .70, .240, .24, (.10, 0, 0), 0, belly=.40)
    tear(c, (.010, .075, .185), EAR, .52, .185, .22, (.08, 0, 0), .035, belly=.40, op=CUT)
    h = c.hide(1); h.v[:, 2] *= .66; h.smooth(3)
    light = lighten(h, 1900)
    v = h.v
    t = np.linspace(0, 1, 14)[:, None]
    way = EAR/np.linalg.norm(EAR)
    path = np.array([.010, .075, .122])+t*.52*way+t*t*np.array([.08, 0, 0])
    d, along = lines(v, [path], [np.interp(t[:, 0], [0, .4, 1], [.165, .185, .050])])
    c = run(v, ((-.05, MID), (.62, HI)))
    inner = soft(1.02, .92, d)*soft(-.2, .1, h.normal()[:, 2])
    c = dab(c, ROSE, inner); c = dab(c, PINK, inner*soft(.10, .62, v[:, 1]))
    h.tone = np.clip(c, 0, 1); h.extra = {'glow': np.zeros(len(v)), 'mask': np.zeros(len(v))}
    return h, light


def scallop(a, b, to, deep, n=14):
    """The edge of the skin between two finger tips, pulled in toward the wrist."""
    a, b, to = (np.array(p, float) for p in (a, b, to))
    mid = (a+b)/2; mid = mid+(to-mid)*deep*2
    t = np.linspace(0, 1, n)[:, None]
    return (1-t)**2*a+2*t*(1-t)*mid+t*t*b


WRIST = np.array([.50, .32])                       # seen from the shoulder
ARM = [(-.08, -.02, 0), (.24, .20, 0), (.50, .32, 0)]
LAST = [(.50, .32, 0), (.50, -.06, 0), (.50, -.40, 0)]                      # the finger that both halves hang on
LONG = [(0, 0, 0), (.26, .115, 0), (.52, .050, 0), (.74, -.13, 0)]          # seen from the wrist
MIDDLE = [(0, 0, 0), (.22, -.17, 0), (.37, -.36, 0), (.44, -.55, 0)]


def cushions(low, high, outline, bones, thick=.060, wide=.13, res=.003):
    """Skin between bones: a cushion in every gap, with a round edge."""
    low2, w = np.array(low[:2]), np.ceil((np.array(high[:2])-np.array(low[:2]))/res).astype(int)+1
    img, bone = np.zeros((w[1], w[0]), np.uint8), np.full((w[1], w[0]), 255, np.uint8)
    pix = lambda p: np.round((np.array(p, float)[:, :2]-low2)/res).astype(np.int32)
    cv2.fillPoly(img, [pix(outline)], 255)
    for b in bones:
        cv2.polylines(bone, [pix(smooth_path(np.array(b, float), 24))], False, 0, 3)
    s = (cv2.distanceTransform(img, cv2.DIST_L2, 5)-cv2.distanceTransform(255-img, cv2.DIST_L2, 5))*res
    gap = np.minimum(s, cv2.distanceTransform(bone, cv2.DIST_L2, 5)*res)
    s, gap = cv2.GaussianBlur(s.astype(np.float32), (0, 0), 3), cv2.GaussianBlur(gap.astype(np.float32), (0, 0), 3)

    def fn(x, y, z):
        i, j = (x[:, 0, 0]-low2[0])/res, (y[0, :, 0]-low2[1])/res
        mx, my = np.meshgrid(i, j, indexing='ij')
        a, g = (cv2.remap(m, mx.astype(np.float32), my.astype(np.float32), cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)[:, :, None] for m in (s, gap))
        rim = .024*np.sqrt(np.clip(1-(1-np.clip(a/.024, 0, 1))**2, 0, 1))
        t = rim+thick*np.sqrt(np.clip(1-(1-np.clip(g/wide, 0, 1))**2, 0, 1))
        return np.where(a > 0, (np.abs(z)-t)*.7, np.sqrt(z*z+a*a))
    return fn


def wing(half):
    low, high = ((-.16, -.62, -.16), (.66, .50, .16)) if half == 'arm' else ((-.10, -.84, -.16), (.88, .30, .24))
    c = Clay(low, high, .0105)
    if half == 'arm':
        bones = [ARM, LAST]
        outline = np.concatenate([np.array(ARM)[:, :2], [(.50, .32), (.50, -.40)], scallop((.50, -.40), (-.06, -.34), (.44, .20), .24)])
        c.field(cushions(low, high, outline, bones))
        c.rope(ARM, [.076, .066, .056], k=.028, n=20).rope(LAST, [.050, .046, .040], k=.022, n=18).egg((.50, -.415, 0), .050, k=.015)
    else:
        last = [(0, 0, 0), (0, -.38, 0), (0, -.72, 0)]
        bones = [LONG, MIDDLE, last]
        outline = np.concatenate([smooth_path(np.array(LONG, float), 20)[:, :2], scallop((.74, -.13), (.44, -.55), (0, 0), .20), scallop((.44, -.55), (0, -.72), (0, 0), .20), [(0, 0)]])
        c.field(cushions(low, high, outline, bones))
        c.rope(LONG, [.056, .050, .044, .036], k=.022, n=24).rope(MIDDLE, [.048, .043, .039, .034], k=.022, n=24)
        for p in (LONG[-1], MIDDLE[-1]):
            c.egg(p, .048, k=.015)
        c.egg((0, 0, 0), .078, k=.03)
        tear(c, (0, .03, .03), (-.10, 1, .55), .19, .050, .30, (0, 0, .06), .018)
    h = c.hide(1); h.smooth(3)
    light = lighten(h, 3000 if half == 'arm' else 3800)
    v = h.v
    if half == 'arm':
        ropes, thick, away = [smooth_path(np.array(b, float), 20) for b in (ARM, LAST)], [np.linspace(.076, .056, 21), np.linspace(.050, .040, 21)], v[:, 0]*.55+.10
    else:
        ropes = [smooth_path(np.array(b, float), 20) for b in (LONG, MIDDLE)]; thick = [np.linspace(.056, .036, 21), np.linspace(.048, .034, 21)]
        away = np.linalg.norm(v[:, :2], axis=1)+.36
    d, _ = lines(v, ropes, thick)
    c = run(v, ((.10, '#c4105e'), (.50, ROSE), (1.05, PINK)), away)
    c = dab(c, '#7a0a4a', .55*soft(2.1, 1.1, d))
    bone = run(v, ((.0, MID), (.9, HI)), away)
    if half == 'hand':
        d = np.minimum(d, near(v, (0, 0, 0), .076))
    c = c+(bone-c)*soft(1.26, 1.10, d)[:, None]
    if half == 'hand':
        c = dab(c, CLAW, soft(.070, .100, v[:, 1]+.5*v[:, 2])*soft(.10, .07, np.abs(v[:, 0]+.02))*soft(.045, .065, v[:, 2]))
        for p in (LONG[-1], MIDDLE[-1]):
            c = dab(c, HI, soft(.062, .050, near(v, p, 1.)))
    else:
        c = dab(c, HI, soft(.064, .052, near(v, (.50, -.415, 0), 1.)))
    h.tone = np.clip(c*(1+.06*h.normal()[:, 1:2]), 0, 1)
    h.extra = {'glow': np.zeros(len(v)), 'mask': np.zeros(len(v))}
    return h, light


CLAWS = [(-.075, -.165, .060), (0, -.180, .085), (.075, -.165, .060)]


def leg():
    c = Clay((-.24, -.40, -.16), (.24, .16, .34), STEP*.85)
    c.egg((0, -.04, 0), (.10, .12, .10)).rope([(0, -.06, 0), (0, -.15, .03)], [.075, .070], k=.03, n=8)
    for p in CLAWS:
        tear(c, p, (p[0]*2.2, -.75, .55), .165, .050, .32, (0, -.03, .04), .018)
    return c


if __name__ == '__main__':
    fig = Figure('Bat', 1024)
    b = skin(body(), 13000, paint_body)
    e = ear(); a = wing('arm'); w = wing('hand')
    l = skin(leg(), 1500, lambda v, n: dab(run(v, ((-.16, LO), (.05, MID))), CLAW, soft(-.172, -.205, v[:, 1]-.10*v[:, 2])))
    fig.say('sculpted')
    shade([([b[0]], .40), ([e[0]], .20), ([a[0]], .14), ([w[0]], .14), ([l[0]], .12)])
    fig.say('shade')
    keep = seen([[(b[1].v, b[1].f)]], wide=1.4, tall=.8)
    fig.node('BatBody')
    fig.put('BatBody', b[0], b[1].pick(keep[0]), 'Skin', 1.15, reach=.014)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Eye'+n, (s*EYE[0], EYE[1], EYE[2]))
        fig.node('Ear'+n, (s*.265, .37, .02)); fig.node('Leg'+n, (s*.19, -.44, .06))
        fig.node('Wing'+n, (s*.42, .06, -.12)); fig.node('Hand'+n, (s*WRIST[0], WRIST[1], 0), 'Wing'+n)
    fig.put('EarR', *e, 'Skin', .95, reach=.012, copies=[('EarL', mirror, True)])
    fig.put('LegR', *l, 'Skin', .8, reach=.010, copies=[('LegL', mirror, True)])
    fig.put('WingR', *a, 'Wing', .85, reach=.014, copies=[('WingL', mirror, True)])
    fig.put('HandR', *w, 'Wing', .85, reach=.014, copies=[('HandL', mirror, True)])
    done(fig, 'night_bat.glb', polish=14)
