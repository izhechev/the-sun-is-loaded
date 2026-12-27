# Kukurigu, the second boss: a weathercock that woke up and doesn't want to let the morning come.
# A chest like a barrel in the colour of the night, a mane and a crown of fire, a hooked beak with crooked teeth, a red balloon
# under it that fills before he crows, wings with two joints and a tail that he loses piece by piece.
# evil_face.gd adds eyes and lids. Game axes, seen from his middle: X to his left, Y up, Z toward the player.
from bubble import *

STEP = .0165
FINE = .0120
HEAD = (0, 1.26, .26)                       # where the head sits on the neck
EYE = (.345, .175, .400)                    # from there
JAW = (0, -.265, .340)                      # and where the lower beak turns
SACK = (0, -.400, .360)                     # and where the balloon hangs
SHOULDER, WRIST = (.98, .40, -.10), (.86, .22, 0)
HIP = (.44, -.98, .06)
ROOT = (0, .30, -.86)                       # the tail
INK, NIGHT, INDIGO, LILAC = '#170b46', '#2c1b86', '#4a36c8', '#8f7cff'
GOLD, AMBER, FLAME, RED, WINE, CREAM, IVORY = '#ffdc4a', '#ffa41c', '#ff5a14', '#ee1838', '#8a0838', '#fff2cc', '#fffaf0'


def drop_path(at, way, length, bend=(0, 0, 0), n=12):
    t = np.linspace(0, 1, n)[:, None]
    way = np.array(way, float)/np.linalg.norm(way)
    return np.array(at, float)+t*length*way+t*t*length*np.array(bend, float)


# The mane: two rows of fat feathers around the neck, like the collar of a king. (from, way, length, thickness, row)
MANE = []
for row, (n, y, r0, l, t, out, down) in enumerate(((15, .50, .84, .88, .205, .80, .62), (13, .84, .56, .74, .180, .84, .46))):
    for i in range(n):
        a = tau*(i+.5*row)/n
        if row and cos(a) > .72:
            continue        # in front his throat stays bare, there hang the wattles and the balloon
        MANE.append((np.array([r0*sin(a), y, .10+r0*.92*cos(a)]), np.array([sin(a)*out, -down, cos(a)*out]), l*(1.+.08*cos(a))*(1. if i % 2 else .90), t, row))


def girth(r, tip, belly, n=12):
    """How thick a tear is along its way, the same as in bubble.py."""
    t = np.linspace(0, 1, n)
    return r*np.where(t < belly, 1-.10*(1-t/belly)**2, tip+(1-tip)*np.cos(np.clip((t-belly)/(1-belly), 0, 1)*pi/2)**.9)


def body():
    c = Clay((-1.86, -1.46, -1.80), (1.86, 1.36, 2.00), STEP)
    # Wide at the shoulders and narrow at the hips.
    c.egg((0, .08, .04), (1.10, .88, .98)).egg((0, -.50, -.04), (.80, .64, .78), k=.30).egg((0, .20, .40), (.86, .70, .68), k=.24)
    c.rope([(0, .50, .06), (0, .86, .12), (0, 1.16, .22)], [.66, .54, .47], k=.20, n=12)
    c.egg((0, .20, -.78), (.46, .42, .46), k=.24)
    for s in (-1, 1):
        c.egg((s*.45, -.84, .08), (.34, .42, .38), k=.12)
    for at, way, l, t, row in MANE:
        tear(c, at, way, l, t, .20, (0, .16, 0), .030, belly=.34)
    return c


def paint_body(v, n):
    c = run(v, ((-1.25, INK), (-.55, NIGHT), (.30, INDIGO)))
    c = dab(c, LILAC, .42*soft(.55, 1.05, v[:, 2])*soft(-.75, .0, v[:, 1]))
    # Feather by feather: gold at the neck, red at the tips.
    for row in (0, 1):
        some = [m for m in MANE if m[4] == row]
        paths = [drop_path(at, way, l, (0, .16, 0)) for at, way, l, t, r in some]
        d, along = lines(v, paths, [girth(t, .20, .34) for *_, t, r in some])
        k = (along % 12)/11
        tone = run(v, ((.0, AMBER), (.40, FLAME), (.90, RED)) if row == 0 else ((.0, GOLD), (.48, AMBER), (.95, FLAME)), k)
        c = c+(tone*(1-.30*soft(.80, 1.08, d))[:, None]-c)*soft(1.20, 1.08, d)[:, None]
    return dab(c, GOLD, soft(.98, 1.10, v[:, 1]))


# ---------------------------------------------------------------- the head

def edge(z):
    """The rim of the beak: how far out it is at this depth."""
    return .275*np.sqrt(np.clip(1-((z-.32)/.92)**2, 0, 1))


UP = [(.48, .28, .070), (.69, .20, .062), (.86, .37, .076), (1.03, .23, .060)]    # (z, length, thickness) of the teeth in the upper beak
LOW = [(.22, .20, .060), (.40, .31, .068), (.57, .19, .054), (.71, .26, .056)]    # and in the lower one, from its joint
BROW = np.array([(.060, .145, .640), (.185, .300, .625), (.400, .455, .470), (.610, .560, .210), (.760, .740, -.060)])
THICK = [.082, .124, .126, .096, .040]


def head():
    c = Clay((-1.02, -.86, -.80), (1.02, 1.00, 1.56), FINE).egg((0, 0, 0), (.74, .62, .60))
    # The beak: broad at the root, short, and hooked like that of a hawk.
    c.egg((0, -.115, .52), (.33, .245, .34), k=.10)
    c.rope([(0, -.090, .56), (0, -.020, .86), (0, -.070, 1.10), (0, -.235, 1.275), (0, -.430, 1.290)], [.285, .250, .200, .135, .055], k=.05, n=30)
    c.block((0, -.73, .80), (.62, .50, .50), edge=.06, k=.03, op=CUT)
    c.rope([(0, -.230, 1.190), (0, -.350, 1.285), (0, -.470, 1.292)], [.130, .098, .045], k=.03, n=10)
    c.egg((0, -.245, .74), (.215, .125, .40), k=.04, op=CUT)
    c.egg((0, -.275, .40), (.27, .20, .26), k=.05, op=CUT)
    for s in (-1, 1):
        c.egg((s*EYE[0], EYE[1], EYE[2]+.055), (.250, .250, .200), k=.05, op=CUT)
        # Brows like two horns: down to the beak and up at the outside.
        c.rope(BROW*np.array([s, 1, 1]), THICK, k=.055, n=30)
        c.egg((s*.52, -.140, .370), (.150, .140, .130), k=.08)
    for z, l, t in UP:
        for s in (-1, 1):
            tear(c, (s*edge(z), -.200, z), (s*.16, -1, .04), l*(1.15 if s > 0 and z < .8 else .92), t, .14, (0, 0, -.06), .010, belly=.20)
    return c


def paint_head(v, n):
    x, y, z = v.T
    c = run(v, ((-.60, AMBER), (-.05, GOLD), (.50, AMBER)))
    # A red mask around the eyes, as every rooster has.
    mask = np.min([np.hypot((x-s*.36)/.44, (y-.10)/.40) for s in (-1, 1)], 0)
    c = dab(c, RED, soft(1.12, .92, mask)*soft(.02, .20, z)); c = dab(c, WINE, .85*soft(.82, .62, mask)*soft(.08, .28, z))
    for s in (-1, 1):
        brow, _ = lines(v, [smooth_path(BROW*np.array([s, 1, 1]), 20)], [np.interp(np.linspace(0, 1, 21), [0, .25, .5, .75, 1], THICK)])
        k = soft(1.16, 1.02, brow)
        c = c+(run(v, ((.05, '#5a0430'), (.40, RED), (.90, FLAME), (1.05, AMBER)), np.abs(x)+.35*y)-c)*k[:, None]
        d = np.sqrt(((x-s*EYE[0])/.272)**2+((y-EYE[1])/.272)**2)
        c = dab(c, '#2a0220', .90*soft(1.14, .84, d)*(z > .18)*(1-k))
    beak = soft(.52, .62, z+.30*np.abs(x))*soft(.30, .22, y)*(np.abs(x) < .36)
    tone = run(v, ((.55, FLAME), (.82, AMBER), (1.06, GOLD), (1.20, AMBER), (1.31, '#7a1c1c')), z-.30*np.minimum(0, y+.20))
    c = c+(tone-c)*beak[:, None]
    # Inside the beak it is dark and red.
    inside = soft(1.10, .98, np.sqrt((x/.215)**2+((y+.245)/.125)**2+((z-.74)/.40)**2))
    inside = np.maximum(inside, soft(1.08, .98, np.sqrt((x/.27)**2+((y+.275)/.20)**2+((z-.40)/.26)**2)))
    c = dab(c, '#6a0220', inside); c = dab(c, '#ff4a70', .5*inside*soft(.6, 1.1, z))
    teeth = [drop_path((s*edge(q), -.200, q), (s*.16, -1, .04), l*(1.15 if s > 0 and q < .8 else .92), (0, 0, -.06), 6) for q, l, t in UP for s in (-1, 1)]
    d, along = lines(v, teeth, [girth(t, .14, .20, 6) for q, l, t in UP for s in (-1, 1)])
    k = soft(1.55, 1.25, d)*soft(-.205, -.235, y)
    return c+(run(v, ((0, '#ffd890'), (.16, '#ffffff')), (along % 6)/5)-c)*k[:, None]


def rim(z):
    return .218-.16*max(0, z-.30)**1.2


def jaw():
    """The lower beak: a scoop with teeth, and a tongue in it. It turns at its back end."""
    c = Clay((-.44, -.42, -.18), (.44, .40, 1.00), FINE*.92)
    c.rope([(0, -.060, .0), (0, -.095, .28), (0, -.090, .56), (0, -.030, .79)], [.250, .225, .165, .070], k=.04, n=24)
    c.block((0, .36, .45), (.60, .36, .80), edge=.05, k=.03, op=CUT)
    c.egg((0, -.005, .34), (.180, .105, .38), k=.03, op=CUT)
    c.rope([(0, -.055, .0), (0, -.040, .28), (0, -.030, .48), (0, .000, .60)], [.120, .120, .105, .070], k=.02, n=16)
    for z, l, t in LOW:
        for s in (-1, 1):
            tear(c, (s*rim(z), -.030, z), (s*.16, 1, .04), l*(1. if s > 0 else .84), t, .14, (0, 0, 0), .010, belly=.20)
    return c


def paint_jaw(v, n):
    x, y, z = v.T
    c = run(v, ((.0, FLAME), (.30, AMBER), (.74, GOLD)), 2)
    tongue, _ = lines(v, [np.array([(0, -.055, .0), (0, -.040, .28), (0, -.030, .48), (0, .000, .60)])], [np.array([.120, .120, .105, .070])])
    c = dab(c, '#6a0220', soft(1.12, 1.0, np.sqrt((x/.180)**2+((y+.005)/.105)**2+((z-.34)/.38)**2)))
    c = c+(run(v, ((.0, '#c0143c'), (.6, '#ff6a84')), 2)-c)*(soft(1.14, 1.02, tongue)*soft(-.09, -.05, y))[:, None]
    teeth = [drop_path((s*rim(q), -.030, q), (s*.16, 1, .04), l*(1. if s > 0 else .84), n=6) for q, l, t in LOW for s in (-1, 1)]
    d, along = lines(v, teeth, [girth(t, .14, .20, 6) for q, l, t in LOW for s in (-1, 1)])
    k = soft(1.55, 1.25, d)*soft(-.030, .000, y)
    return c+(run(v, ((0, '#ffd890'), (.16, '#ffffff')), (along % 6)/5)-c)*k[:, None]


# The crown: nine flames that fan out to both sides, so it is wide from the front as well.
FLAMES = [((0, .02, .16), (0, 1, .30), .62, .150, (0, 0, -.10)), ((-.17, .02, .06), (-.30, 1, .12), .74, .160, (-.06, 0, -.16)), ((.17, .02, .06), (.30, 1, .12), .82, .165, (.06, 0, -.16)),
          ((0, .06, -.10), (.04, 1, -.12), 1.06, .195, (0, 0, -.22)), ((-.36, -.05, -.04), (-.72, 1, -.02), .66, .145, (-.02, .04, -.16)), ((.36, -.05, -.04), (.72, 1, -.02), .60, .145, (.02, .04, -.16)),
          ((-.20, .0, -.26), (-.42, 1, -.40), .70, .150, (0, 0, -.16)), ((.20, .0, -.26), (.42, 1, -.40), .76, .150, (0, 0, -.16)), ((0, -.06, -.42), (0, .8, -.80), .56, .140, (0, 0, -.16))]


def comb():
    c = Clay((-1.06, -.36, -1.24), (1.06, 1.26, .66), FINE*1.1)
    c.egg((0, -.10, -.06), (.50, .17, .44))
    for at, way, l, r, bend in FLAMES:
        tear(c, at, way, l, r, .20, bend, .055, belly=.30)
    h = c.hide(1); h.smooth(3)
    light = lighten(h, 6200)
    v = h.v
    up = v[:, 1]+.30*np.abs(v[:, 0])+.20*np.maximum(0, -v[:, 2])
    c = run(v, ((-.15, WINE), (.18, '#d80e34'), (.62, '#ff2a24'), (.92, FLAME), (1.18, AMBER)), up)
    h.tone = np.clip(c*(1+.08*h.normal()[:, 1:2]), 0, 1); h.extra = {'glow': .62*soft(.25, .95, up), 'mask': soft(.1, .9, up)}
    return h, light


def wattle():
    c = Clay((-.22, -.64, -.22), (.22, .14, .22), FINE)
    c.rope([(0, 0, 0), (0, -.17, .01), (0, -.33, .02)], [.075, .135, .180], k=.04, n=14).egg((0, -.36, .02), (.185, .205, .165), k=.05)
    return c


def sack():
    """The balloon. The game blows it up from a third to all of its size."""
    return Clay((-.62, -.86, -.34), (.62, .16, .86), STEP).egg((0, -.33, .24), (.52, .46, .50)).rope([(0, .02, 0), (0, -.12, .10)], [.12, .22], k=.10, n=6)


# ---------------------------------------------------------------- wings, tail and feet

def plume(c, at, a, length, r, k=.022, bend=0.):
    """One feather in the plane of the wing: `a` is its angle, 0 points outward."""
    way = np.array([cos(a), sin(a), 0])
    side = np.array([-sin(a), cos(a), 0])
    tear(c, at, way, length, r, .40, side*bend, k, belly=.55)


# Three layers: short feathers on top, middle ones under the arm, long ones at the hand. (from, angle, length, thickness)
TOP_ARM = [((-.02+.150*i, .06+.030*i), -1.58+.05*i, .46, .150) for i in range(6)]
ARMS = [((.06+.130*i, .02+.030*i), -1.64+.055*i, .84+.045*i, .150) for i in range(7)]
TOP_HAND = [((.02, .02), -1.45, .50, .140), ((.06, .06), -1.02, .54, .140), ((.10, .09), -.60, .54, .135), ((.12, .11), -.18, .50, .125), ((.08, .12), .22, .40, .110)]
HANDS = [((.02+.012*i, .0+.012*i), -1.44+.270*i, 1.16+.12*sin(i*.6), .158-.005*i) for i in range(6)]


def wing(half):
    low, high = ((-.40, -1.46, -.30), (1.30, .56, .30)) if half == 'arm' else ((-.46, -1.50, -.30), (1.56, .70, .30))
    out = []
    for layer, rows in enumerate((ARMS, TOP_ARM) if half == 'arm' else (HANDS, TOP_HAND)):
        c = Clay(low, high, STEP)
        for (x, y), a, l, r in rows:
            plume(c, (x, y, 0), a, l, r, bend=0. if half == 'arm' else .10)
        if layer:
            c.rope([(-.10, .02, 0), (.40, .14, 0), (.86, .22, 0)] if half == 'arm' else [(0, .02, 0), (.20, .12, 0), (.40, .18, 0)], [.17, .17, .16] if half == 'arm' else [.175, .15, .12], k=.05, n=16)
        flat = .165 if layer else .080
        h = c.hide(1); h.smooth(3); h.v[:, 2] = flat*np.tanh(h.v[:, 2]/flat); h.smooth(2)
        light = lighten(h, 3400 if layer else 5000)
        v = h.v
        paths = [drop_path((x, y, 0), (cos(a), sin(a), 0), l*1.02, tuple(np.array([-sin(a), cos(a), 0])*(0. if half == 'arm' else .10))) for (x, y), a, l, r in rows]
        d, along = lines(v, paths, [np.full(12, r) for *_, r in rows])
        k = (along % 12)/11
        tones = {('arm', 0): ((.30, INK), (.60, NIGHT), (.82, INDIGO), (.96, LILAC)), ('arm', 1): ((.0, WINE), (.45, RED), (.90, FLAME)),
                 ('hand', 0): ((.35, WINE), (.60, RED), (.80, FLAME), (.95, AMBER)), ('hand', 1): ((.0, INK), (.45, NIGHT), (.90, INDIGO))}[(half, layer)]
        tone = run(v, tones, k)*(1-.45*soft(.70, 1.05, d))[:, None]
        h.tone = np.clip(tone*(1+.06*h.normal()[:, 1:2]), 0, 1); h.extra = {'glow': np.zeros(len(v)), 'mask': np.zeros(len(v))}
        out.append((h, light))
    return out


SICKLE = [(0, 0, 0), (.02, .70, -.24), (.14, 1.40, -.34), (.48, 2.02, -.26), (1.06, 2.28, -.04), (1.56, 1.98, .12), (1.72, 1.50, .16)]     # it leans to +X


def sickle(tones):
    """One long tail feather. It starts straight and falls over at the top."""
    c = Clay((-.34, -.24, -.70), (2.02, 2.66, .46), STEP*1.05)
    c.rope(SICKLE, [.120, .185, .220, .225, .205, .150, .062], k=.04, n=50)
    h = c.hide(1); h.smooth(3); light = lighten(h, 2600)
    d, along = lines(h.v, [smooth_path(np.array(SICKLE, float), 40)], [np.full(41, .16)])
    h.tone = np.clip(run(h.v, tuple(zip((0., .36, .68, .96), tones)), along/40)*(1+.07*h.normal()[:, 1:2]), 0, 1); h.extra = {'glow': np.zeros(len(h.v)), 'mask': np.zeros(len(h.v))}
    return h, light


def dart():
    """One feather that he shoots. The quill is a needle and points toward the player, the feather trails behind it."""
    c = Clay((-.50, -.20, -.98), (.50, .20, .86), FINE)
    for i in range(6):
        z, wide = .14-.125*i, (.30, .40, .43, .42, .38, .32)[i]
        for s in (-1, 1):
            tear(c, (s*.02, 0, z), (s*sin(.86-.07*i), 0, -cos(.86-.07*i)), wide, .098, .30, (-s*.05, 0, -.06), .016, belly=.45)
    tear(c, (0, 0, -.42), (0, 0, -1), .48, .125, .34, (0, 0, 0), .02, belly=.4)
    h = c.hide(1); h.smooth(2); h.v[:, 1] = .058*np.tanh(h.v[:, 1]/.058); h.smooth(1)
    q = Clay((-.16, -.16, -.86), (.16, .16, .86), FINE)
    q.rope([(0, 0, -.74), (0, 0, -.30), (0, 0, .12)], [.026, .050, .066], k=.01, n=20)
    tear(q, (0, 0, .10), (0, 0, 1), .66, .074, .10, (0, 0, 0), .02, belly=.10)
    p = q.hide(1); p.smooth(1)
    v = h.v; far = np.abs(v[:, 0])
    c = run(v, ((-.86, RED), (-.46, FLAME), (-.10, AMBER), (.20, GOLD)), 2)
    c = dab(c, WINE, .55*soft(.30, .46, far)*soft(-.10, -.45, v[:, 2]))
    h.tone = np.clip(c, 0, 1)
    p.tone = np.clip(run(p.v, ((-.7, AMBER), (.05, CREAM), (.50, '#fff6e6'), (.74, '#ff4a5a')), 2), 0, 1)
    out = []
    for part, faces in ((h, 1500), (p, 420)):
        part.extra = {'glow': np.zeros(len(part.v)), 'mask': np.zeros(len(part.v)), 'open': np.ones(len(part.v))}
        out.append((part, lighten(part, faces)))
    return out


TOES = [(-.62, .40), (0., .46), (.62, .40), (pi, .26)]


def leg():
    c = Clay((-.46, -.74, -.46), (.46, .22, .72), FINE)
    c.rope([(0, .10, 0), (0, -.16, .0), (0, -.44, .02)], [.150, .115, .120], k=.03, n=14)
    for y in (-.13, -.24, -.35):
        c.egg((0, y, .005), (.133, .060, .133), k=.03)
    for a, l in TOES:
        c.rope([(0, -.485, .02), (l*.55*sin(a), -.470, .02+l*.55*cos(a)), (l*sin(a), -.515, .02+l*cos(a))], [.105, .092, .080], k=.03, n=10)
        tear(c, (l*sin(a), -.515, .02+l*cos(a)), (sin(a), -.45, cos(a)), .20, .066, .22, (0, -.25, 0), .012)
    # The spur.
    tear(c, (0, -.26, -.10), (0, .25, -1), .26, .070, .20, (0, .16, 0), .015)
    return c


def paint_leg(v, n):
    c = run(v, ((-.55, AMBER), (-.10, GOLD)))
    tips = [((l+.11)*sin(a), -.570, .02+(l+.11)*cos(a)) for a, l in TOES]+[(0, -.235, -.28)]
    for p in tips:
        c = dab(c, '#2a0f5a', soft(.145, .100, near(v, p, 1.)))
    return c


if __name__ == '__main__':
    fig = Figure('Kukurigu', 2048)
    b = skin(body(), 20000, paint_body); h = skin(head(), 17000, paint_head); j = skin(jaw(), 5600, paint_jaw)
    fig.say('body and head')
    k = comb(); w = skin(wattle(), 1100, lambda v, n: run(v, ((-.55, '#ff4a4a'), (-.05, WINE))))
    s_ = skin(sack(), 2600, lambda v, n: run(v, ((-.75, '#ff6a5a'), (-.30, '#ff2a40'), (.05, WINE))), glow=lambda v: .35+0*v[:, 0])
    arm, hand = wing('arm'), wing('hand')
    tails = [sickle(t) for t in ((INK, NIGHT, INDIGO, LILAC), (WINE, RED, FLAME, GOLD), (INK, '#5a1a9a', '#a02ad8', '#f08aff'))]
    l = skin(leg(), 4200, paint_leg)
    fig.say('sculpted')
    shade([([b[0]], .60), ([h[0]], .34), ([j[0]], .18), ([k[0]], .25), ([w[0]], .12), ([s_[0]], .2), ([arm[0][0], arm[1][0]], .2), ([hand[0][0], hand[1][0]], .2), ([l[0]], .2)]+[([t[0]], .2) for t in tails])
    fig.say('shade')
    fig.node('Body'); fig.put('Body', *b, 'Skin', 1., reach=.024)
    fig.node('Head', HEAD, 'Body'); fig.put('Head', *h, 'Skin', 1.45, reach=.018)
    fig.node('Jaw', JAW, 'Head'); fig.put('Jaw', *j, 'Skin', 1.35, reach=.014)
    fig.node('Comb', (0, .490, -.02), 'Head'); fig.put('Comb', *k, 'Comb', 1., reach=.016)
    fig.node('Sack', SACK, 'Head'); fig.put('Sack', *s_, 'Sack', .7, reach=.020)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Eye'+n, (s*EYE[0], EYE[1], EYE[2]), 'Head'); fig.node('Wattle'+n, (s*.225, -.340, .600), 'Head')
        fig.node('Wing'+n, (s*SHOULDER[0], SHOULDER[1], SHOULDER[2]), 'Body'); fig.node('Hand'+n, (s*WRIST[0], WRIST[1], 0), 'Wing'+n)
        fig.node('Leg'+n, (s*HIP[0], HIP[1], HIP[2]), 'Body')
    fig.put('WattleR', *w, 'Skin', .8, reach=.012, copies=[('WattleL', mirror, True)])
    for part in arm:
        fig.put('WingR', *part, 'Skin', .95, reach=.018, copies=[('WingL', mirror, True)])
    for part in hand:
        fig.put('HandR', *part, 'Skin', .95, reach=.018, copies=[('HandL', mirror, True)])
    fig.put('LegR', *l, 'Skin', .9, reach=.014, copies=[('LegL', mirror, True)])
    # Six tail feathers, a pair in each colour, from the outside in.
    fig.node('Tail', ROOT, 'Body')
    for i in range(3):
        for s in (-1, 1):
            fig.node('Tail%s%d' % ('L' if s < 0 else 'R', i), (s*(.20-.07*i), 0, -.05*i), 'Tail')
        fig.put('TailR%d' % i, *tails[i], 'Skin', .8, reach=.018, copies=[('TailL%d' % i, mirror, True)])
    fig.node('Dart')
    for part in dart():
        fig.put('Dart', *part, 'Skin', .8, reach=.010)
    done(fig, 'kukurigu.glb', polish=12)
