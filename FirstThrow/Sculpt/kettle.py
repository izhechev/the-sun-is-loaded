# The kettle from the forge: cast iron, four fat feet, and a lid that is the upper half of its mouth. Whistles before it spits steam.
# evil_face.gd adds eyes and lids, which sit on the lid.
from bubble import *

STEP = .0125
FINE = .0105
LID = (0, .235, -.30)                      # the hinge, at the back
EYE = (.200, .205, .560)                   # seen from the hinge
SPOUT = (.560, .02, .10)
HIP = [(-.36, -.40, .26), (.36, -.40, .26), (-.36, -.40, -.28), (.36, -.40, -.28)]
IRON, COAL, STEEL, EMBER, GOLD, RED, WINE, INK, IVORY = '#4a4fa8', '#262a6a', '#8f98f0', '#ff6a1c', '#ffc84a', '#ee2a3a', '#3c0626', '#120c34', '#fffaf0'


def edge(x):
    """Where the lid meets the pot: a wave."""
    return .235-.040*np.cos(x*9.)


def pot():
    c = Clay((-1.12, -.70, -.78), (1.32, .62, .92), STEP)
    c.egg((0, -.060, 0), (.700, .520, .640))
    c.rope([(.640*sin(a), .170, .585*cos(a)) for a in np.linspace(0, tau, 49)], .078, k=.05)
    c.field(lambda x, y, z: edge(x)-y, k=.03, op=CUT)
    c.egg((0, .200, .02), (.560, .300, .500), k=.03, op=CUT)
    # The spout grows out of its side and curls up like a trunk.
    c.rope([(.52, -.20, .06), (.80, -.16, .14), (.93, .08, .22), (.98, .30, .34)], [.190, .155, .125, .110], k=.07, n=26)
    c.egg((.985, .335, .365), (.150, .085, .150), k=.03)
    c.egg((.990, .395, .385), (.086, .110, .086), k=.02, op=CUT)
    # A handle on the other side.
    c.rope([(-.60, .06, .0), (-.92, .16, .02), (-.98, -.12, .02), (-.66, -.30, .0)], [.080, .085, .085, .075], k=.05, n=26)
    for x, l, t in ((-.44, .16, .052), (-.27, .25, .064), (-.09, .15, .050), (.10, .22, .060), (.27, .14, .050), (.43, .23, .062)):
        z = .600*sqrt(max(0, 1-(x/.68)**2))-.030
        tear(c, (x, edge(x)-.05, z), (x*.12, 1, .10), l+.05, t, .12, (0, 0, -.05), .010, belly=.22)
    return c


def paint_pot(v, n):
    x, y, z = v.T
    c = run(v, ((-.56, EMBER), (-.42, '#c8306a'), (-.24, IRON), (.10, STEEL)))
    # It glows from below, where the fire was.
    ring = soft(.060, .035, np.abs(y-.170))*soft(.60, .66, np.hypot(x, z*1.1))
    c = dab(c, GOLD, ring*(np.abs(x) < .72))
    inside = soft(1.06, .97, np.sqrt((x/.56)**2+((y-.20)/.30)**2+((z-.02)/.50)**2))
    c = c+(run(v, ((-.10, '#ff8a2a'), (.12, WINE)))-c)*inside[:, None]
    c = dab(c, INK, soft(1.10, .95, near(v, (.990, .40, .385), .090)))
    lip = soft(1.35, 1.05, np.sqrt(((x-.985)/.150)**2+((y-.335)/.085)**2+((z-.365)/.150)**2))
    c = dab(c, RED, lip*(y < .40)*soft(1.0, 1.15, near(v, (.990, .40, .385), .090)))
    teeth = np.zeros(len(v))
    for q, l, t in ((-.44, .16, .052), (-.27, .25, .064), (-.09, .15, .050), (.10, .22, .060), (.27, .14, .050), (.43, .23, .062)):
        teeth = np.maximum(teeth, soft(1.4, 1.1, np.abs(x-q)/t))
    return dab(c, IVORY, teeth*soft(.005, .035, y-edge(x)+.02)*(z > .25)*(np.abs(x) < .55))


def lid():
    """Seen from its hinge at the back. A knob, two eyes and the upper teeth."""
    o = np.array(LID)
    c = Clay((-.80, -.44, -.42), (.80, .80, 1.12), FINE)
    c.egg(np.array([0, .185, 0])-o, (.640, .330, .600))
    c.field(lambda x, y, z: y+o[1]-edge(x), k=.03, op=CUT)
    c.egg(np.array([0, .16, .02])-o, (.520, .220, .480), k=.03, op=CUT)
    c.rope([np.array([.625*sin(a), .262, .575*cos(a)])-o for a in np.linspace(0, tau, 49)], .055, k=.045)
    c.egg(np.array([0, .585, -.04])-o, (.130, .110, .130), k=.05).egg(np.array([0, .500, -.04])-o, (.080, .06, .080), k=.04)
    for s in (-1, 1):
        c.egg((s*EYE[0], EYE[1]-.02, EYE[2]-.07), (.215, .205, .190), k=.06)
        c.egg((s*EYE[0], EYE[1], EYE[2]+.045), (.166, .160, .145), k=.03, op=CUT)
        c.rope([(s*.050, .255, .700), (s*.165, .370, .675), (s*.330, .455, .560), (s*.450, .520, .400)], [.044, .068, .066, .026], k=.03, n=20)
    for x, l, t in ((-.36, .20, .058), (-.18, .13, .046), (.01, .22, .060), (.19, .15, .048), (.35, .23, .060)):
        z = .585*sqrt(max(0, 1-(x/.66)**2))-o[2]-.030
        tear(c, (x, edge(x)-o[1]+.055, z), (x*.12, -1, .08), l+.055, t, .12, (0, 0, -.05), .010, belly=.22)
    return c


def paint_lid(v, n):
    x, y, z = v.T
    c = run(v, ((.02, IRON), (.22, STEEL), (.34, '#b0b8ff')))
    c = dab(c, RED, soft(.27, .30, y)*soft(.20, .14, np.hypot(x, z-.26)))
    c = dab(c, GOLD, soft(.055, .030, np.abs(y-.030))*soft(.52, .60, np.hypot(x, (z-.30)*1.1)))
    for s in (-1, 1):
        d = np.sqrt(((x-s*EYE[0])/.176)**2+((y-EYE[1])/.170)**2+((z-EYE[2]-.045)/.17)**2)
        c = dab(c, INK, soft(1.18, .96, d))
        c = dab(c, INK, rope_ink(v, [(s*.050, .255, .700), (s*.165, .370, .675), (s*.330, .455, .560), (s*.450, .520, .400)], [.044, .068, .066, .026]))
    under = soft(1.06, .97, np.sqrt((x/.52)**2+((y+.075)/.22)**2+((z-.32)/.48)**2))
    c = dab(c, WINE, under)
    return dab(c, IVORY, soft(-.030, -.055, y+LID[1]-edge(x)+.0)*(z > .55))


def leg():
    c = Clay((-.22, -.36, -.24), (.22, .16, .30), FINE)
    return c.rope([(0, 0, 0), (0, -.14, .02), (0, -.24, .06)], [.150, .120, .135], k=.04, n=12).egg((0, -.265, .10), (.150, .080, .170), k=.04)


if __name__ == '__main__':
    fig = Figure('Kettle', 1024)
    p, l, g = skin(pot(), 7000, paint_pot, glow=lambda v: .9*soft(-.34, -.54, v[:, 1])+.7*soft(1.0, .8, np.sqrt((v[:, 0]/.56)**2+((v[:, 1]-.20)/.30)**2+((v[:, 2]-.02)/.50)**2))*soft(.10, -.08, v[:, 1])), skin(lid(), 6500, paint_lid), skin(leg(), 1000, lambda v, n: run(v, ((-.30, GOLD), (-.20, RED), (-.06, IRON))))
    fig.say('sculpted')
    shade([([p[0]], .30), ([l[0]], .26), ([g[0]], .14)])
    fig.node('Pot'); fig.put('Pot', *p, 'Skin', 1.2, reach=.014)
    fig.node('Lid', LID, 'Pot'); fig.put('Lid', *l, 'Skin', 1.4, reach=.012)
    for s in (-1, 1):
        fig.node('Eye'+('L' if s < 0 else 'R'), (s*EYE[0], EYE[1], EYE[2]), 'Lid')
    fig.node('Mouth', (.99, .42, .40), 'Pot')
    for i, at in enumerate(HIP):
        fig.node('Leg%d' % i, at)
    fig.put('Leg0', *g, 'Skin', .8, reach=.010, copies=[('Leg%d' % i, lambda v: v, False) for i in (1, 2, 3)])
    done(fig, 'kettle.glb', polish=8)
