# The anglerfish from the temple: all mouth, needles for teeth, and a lantern on a rod that it holds in front of your nose.
# evil_face.gd adds eyes and lids.
from bubble import *

STEP = .0125
FINE = .0105
EYE = (.330, .300, .330)
JAW = (0, -.080, -.120)
ROD = (0, .420, .120)                      # where the rod grows out of its forehead
NIGHT, DEEP, SEA, GLOW, CORAL, PINK, GOLD, WINE, INK, IVORY = '#1a1258', '#3a2aa8', '#5a62e8', '#5affe0', '#ff6a7a', '#ff9ad0', '#ffd24a', '#3c0626', '#0c0830', '#fffaf0'


def lip(x):
    return -.030+.34*np.abs(x)**1.5


UP = ((-.48, .20, .040), (-.36, .34, .048), (-.23, .24, .042), (-.11, .42, .052), (.02, .28, .044), (.14, .38, .050), (.26, .22, .040), (.38, .36, .050), (.49, .18, .038))
LOW = ((-.46, .30, .046), (-.33, .20, .038), (-.19, .40, .050), (-.05, .24, .042), (.09, .34, .048), (.22, .20, .038), (.34, .38, .050), (.47, .24, .042))
SPOTS = [((.46, .30, -.16), .055), ((.58, .10, -.22), .070), ((.52, -.10, -.42), .055), ((.40, .22, -.46), .048), ((.30, .02, -.68), .044)]


def body():
    c = Clay((-.86, -.70, -1.12), (.86, .74, .82), STEP)
    c.egg((0, .060, -.04), (.640, .520, .600)).rope([(0, .04, -.40), (0, .06, -.72), (0, .08, -.94)], [.36, .20, .105], k=.10, n=14)
    for s in (-1, 1):
        c.egg((s*EYE[0], EYE[1]-.02, EYE[2]-.06), (.205, .200, .180), k=.06)
        c.egg((s*EYE[0], EYE[1], EYE[2]+.045), (.158, .152, .138), k=.03, op=CUT)
        c.rope([(s*.085, .300, .555), (s*.225, .425, .520), (s*.400, .500, .400), (s*.540, .550, .220)], [.044, .068, .066, .026], k=.03, n=20)
        for (x, y, z), r in SPOTS:
            c.egg((s*x, y, z), r, k=.02)
    # The upper lip, and everything under it is gone in front.
    c.field(lambda x, y, z: lip(x)-y, k=.03, op=KEEP, low=(-.86, -.70, -.16), high=(.86, .74, .82))
    c.egg((0, -.05, .22), (.480, .170, .400), k=.03, op=CUT)
    for x, l, t in UP:
        z = -.04+.590*sqrt(max(0, 1-(x/.66)**2))-.050
        tear(c, (x, lip(x)+.05, z), (x*.10, -1, .05), l+.05, t, .06, (0, 0, -.06), .008, belly=.18)
    return c


def paint_body(v, n):
    x, y, z = v.T
    c = run(v, ((-.20, PINK), (-.02, SEA), (.24, DEEP), (.56, NIGHT)))
    c = dab(c, DEEP, .7*soft(-.35, -.75, z))
    for s in (-1, 1):
        d = np.sqrt(((x-s*EYE[0])/.168)**2+((y-EYE[1])/.162)**2+((z-EYE[2]-.045)/.16)**2)
        c = dab(c, INK, soft(1.18, .96, d))
        c = dab(c, INK, rope_ink(v, [(s*.085, .300, .555), (s*.225, .425, .520), (s*.400, .500, .400), (s*.540, .550, .220)], [.044, .068, .066, .026]))
        for p, r in SPOTS:
            c = dab(c, GLOW, soft(1.25, 1.02, near(v, (s*p[0], p[1], p[2]), r)))
    c = dab(c, WINE, soft(1.06, .96, np.sqrt((x/.48)**2+((y+.05)/.17)**2+((z-.22)/.40)**2)))
    fangs = np.zeros(len(v))
    for q, l, t in UP:
        fangs = np.maximum(fangs, soft(1.5, 1.15, np.abs(x-q)/t))
    return dab(c, IVORY, soft(-.005, -.035, y-lip(x))*(z > .16)*fangs)


def glow_body(v):
    g = np.zeros(len(v))
    for s in (-1, 1):
        for p, r in SPOTS:
            g = np.maximum(g, .8*soft(1.2, 1., near(v, (s*p[0], p[1], p[2]), r)))
    return g


def jaw():
    """A lower jaw like a bucket, much too big. Seen from its hinge."""
    o = np.array(JAW)
    c = Clay((-.80, -.66, -.26), (.80, .62, 1.02), FINE)
    c.egg((0, -.120, .20), (.640, .400, .620))
    c.field(lambda x, y, z: lip(x)-o[1]-.075-y, k=.03, op=CUT)
    c.egg((0, -.010, .22), (.500, .250, .480), k=.03, op=CUT)
    c.rope([(0, -.20, .0), (0, -.17, .30), (0, -.12, .50)], [.17, .165, .11], k=.03, n=12)
    for x, l, t in LOW:
        z = .20+.610*sqrt(max(0, 1-(x/.64)**2))-.060
        tear(c, (x, lip(x)-o[1]-.075-.05, z), (x*.12, 1, .06), l+.05, t, .06, (0, 0, -.06), .008, belly=.18)
    return c


def paint_jaw(v, n):
    x, y, z = v.T
    c = run(v, ((-.50, PINK), (-.26, CORAL), (-.02, SEA)))
    e = lip(x)-JAW[1]-.075
    c = dab(c, WINE, soft(1.06, .97, np.sqrt((x/.50)**2+((y+.010)/.25)**2+((z-.22)/.48)**2)))
    tongue = rope_ink(v, [(0, -.20, .0), (0, -.17, .30), (0, -.12, .50)], [.17, .165, .11])
    c = dab(c, '#ff5a9a', tongue*soft(-.32, -.22, y))
    fangs = np.zeros(len(v))
    for q, l, t in LOW:
        fangs = np.maximum(fangs, soft(1.5, 1.15, np.abs(x-q)/t))
    return dab(c, IVORY, soft(.0, .03, y-e)*(z > .28)*fangs)


def fin():
    c = Clay((-.10, -.44, -.42), (.74, .46, .34), FINE)
    for (a, b, d), l, r in (((1, .55, -.35), .58, .100), ((1, .05, -.45), .66, .110), ((1, -.45, -.40), .52, .095)):
        tear(c, (.02, 0, 0), (a, b, d), l, r, .30, (0, 0, -.12), .08, belly=.34)
    return c


def tail():
    c = Clay((-.16, -.58, -.66), (.16, .62, .18), FINE)
    for b, l, r in ((.95, .62, .105), (.05, .50, .100), (-.85, .58, .100)):
        tear(c, (0, 0, .06), (0, b, -1), l, r, .28, (0, 0, -.05), .08, belly=.34)
    return c


FIN = lambda v, n: run(v, ((.05, DEEP), (.28, CORAL), (.60, GOLD)), np.linalg.norm(v, axis=1))


def lamp():
    """Its lantern: a fat drop with a cap, seen from where it hangs."""
    c = Clay((-.26, -.42, -.26), (.26, .12, .26), FINE)
    return c.egg((0, -.20, 0), (.170, .180, .170)).egg((0, -.045, 0), (.095, .060, .095), k=.03)


if __name__ == '__main__':
    fig = Figure('Angler', 1024)
    b, j, f, t, l = skin(body(), 7600, paint_body, glow=glow_body), skin(jaw(), 5200, paint_jaw), skin(fin(), 1300, FIN), skin(tail(), 1300, FIN), skin(lamp(), 900, lambda v, n: run(v, ((-.30, '#fff6b0'), (-.10, '#ffd84a'), (-.03, INK))), glow=lambda v: soft(-.05, -.10, v[:, 1]))
    fig.say('sculpted')
    shade([([b[0]], .30), ([j[0]], .26), ([f[0]], .16), ([t[0]], .16), ([l[0]], .10)])
    fig.node('Fish'); fig.put('Fish', *b, 'Skin', 1.3, reach=.014)
    fig.node('Jaw', JAW, 'Fish'); fig.put('Jaw', *j, 'Skin', 1.2, reach=.012)
    fig.node('Tail', (0, .08, -.92), 'Fish'); fig.put('Tail', *t, 'Skin', .8, reach=.012)
    fig.node('Rod', ROD, 'Fish')
    fig.node('Lamp'); fig.put('Lamp', *l, 'Lamp', .8, reach=.010)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Eye'+n, (s*EYE[0], EYE[1], EYE[2]), 'Fish'); fig.node('Fin'+n, (s*.58, -.02, -.10), 'Fish')
    fig.put('FinR', *f, 'Skin', .8, reach=.012, copies=[('FinL', mirror, True)])
    done(fig, 'angler.glb', polish=8)
