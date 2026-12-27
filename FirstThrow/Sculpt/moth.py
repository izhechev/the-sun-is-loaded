# The fire moth: a round head on a collar of fluffy balls, and wings like cushions that end in fat flames.
# evil_face.gd adds the lids and the mouth, so the front of the head stays a plain ellipsoid around the mouth.
from bubble import *

STEP = .0095
EYE = (.222, .285, .400)
SHELL, CORE = np.array([.50, .45, .42]), np.array([0, .21, .08])   # the face, as evil_face.gd knows it
DARK, BERRY, ROSE, FLUFF, GOLD = '#4a1440', '#94285e', '#d9527e', '#ffe59a', '#ffb02e'


def head():
    c = Clay((-.66, -.36, -.52), (.66, 1.02, .70), STEP).egg(CORE, SHELL)
    for s in (-1, 1):
        c.egg((s*EYE[0], EYE[1], EYE[2]+.035), (.188, .196, .155), k=.045, op=CUT)
        c.rope([(s*.040, .375, .480), (s*.15, .480, .465), (s*.30, .560, .370), (s*.41, .555, .230)], [.054, .080, .078, .048], k=.048, n=22)
        c.egg((s*.330, .085, .355), (.100, .085, .085), k=.06)
    # A tuft of three curls.
    for x, l, r, b in ((0, .27, .082, .0), (-.13, .19, .066, -.10), (.13, .19, .066, .10)):
        tear(c, (x, .60, .06), (x*1.6, 1, .1), l, r, .42, (b, 0, .16), .04)
    return c


def paint_head(v, n):
    c = run(v, ((-.18, DARK), (.18, BERRY), (.72, ROSE)))
    for s in (-1, 1):
        d = np.sqrt(((v[:, 0]-s*EYE[0])/.212)**2+((v[:, 1]-EYE[1])/.220)**2)
        c = dab(c, '#3a0c34', .80*soft(1.18, .86, d)*(v[:, 2] > .20))
        c = dab(c, '#ff8a7a', .6*soft(1.1, .1, near(v, (s*.34, .09, .43), .13)))
    return c


def collar():
    """Nine fluffy balls around the neck, and four smaller ones on the chest."""
    c = Clay((-.62, -.56, -.50), (.62, .14, .66), STEP)
    for i in range(10):
        a = tau*i/10
        c.egg((.36*sin(a), -.155-.045*cos(a), .06+.30*cos(a)), .150 if i % 2 else .168, k=.022)
    for x, y, z, r in ((-.15, -.32, .30, .125), (.15, -.32, .30, .125), (0, -.36, .33, .118), (-.25, -.30, .10, .13), (.25, -.30, .10, .13)):
        c.egg((x, y, z), r, k=.022)
    return c


def tail():
    c = Clay((-.40, -1.02, -.40), (.40, .20, .42), STEP)
    for y, z, r in ((-.06, 0, .22), (-.27, .0, .265), (-.47, .015, .225), (-.64, .035, .170)):
        c.egg((0, y, z), (r, r*.72, r*.94), k=.022)
    return c.egg((0, -.795, .065), .090, k=.02)


def paint_tail(v, n):
    c = run(v, ((-.66, BERRY), (-.1, BERRY)))
    for a, b in ((-.38, -.16), (-.75, -.565)):
        c = dab(c, GOLD, soft(a-.012, a+.012, v[:, 1])*soft(b+.012, b-.012, v[:, 1]))
    return dab(c, '#fff2a0', soft(-.715, -.745, v[:, 1]))


def wing(kind):
    """A cushion that lies along +X, with a wide-open eye on it."""
    c = Clay((-.14, -.66, -.18), (1.78, .72, .24), .0125)
    if kind == 'fore':
        c.egg((.26, .0, 0), (.36, .155, .075)).egg((.70, .01, 0), (.46, .320, .092), k=.10).egg((1.03, .04, 0), (.40, .405, .092), k=.10)
        middle, lobes, eye = np.array([1.02, .04, 0]), ((-1.25, .20, .155), (-.60, .36, .180), (.02, .50, .200), (.66, .44, .185), (1.30, .30, .155)), (1.00, .04, .215)
        reach = .36
    else:
        c.egg((.26, .0, 0), (.34, .150, .070)).egg((.70, .0, 0), (.42, .310, .088), k=.10).egg((.95, .0, 0), (.36, .340, .088), k=.10)
        middle, lobes, eye = np.array([.94, .0, 0]), ((-1.15, .30, .155), (-.42, .44, .180), (.32, .32, .170), (1.08, .22, .145)), (.90, .0, .165)
        reach = .31
    flat = Clay(c.low, c.low+np.array(c.size)*c.step, c.step)
    for a, l, r in lobes:
        w = np.array([cos(a), sin(a), 0])
        tear(flat, middle+w*reach*.66, w, l+reach*.40, r, .36, (0, .16 if kind == 'fore' else -.10, 0), .03, belly=.38)
    c.join(flat, .05)
    h = c.hide(1); h.smooth(3)
    # Press it: thick in the middle of every lobe, never thicker than a cushion.
    h.v[:, 2] = .096*np.tanh(h.v[:, 2]/.096)
    ex, ey, er = eye
    d = np.hypot(h.v[:, 0]-ex, h.v[:, 1]-ey)/er
    h.v[:, 2] += np.where(h.v[:, 2] > 0, .050*np.sqrt(np.clip(1-np.minimum(d/1.05, 1)**2, 0, 1)), 0)
    h.smooth(2)
    light = lighten(h, 5600 if kind == 'fore' else 4200)
    v = h.v
    out = np.linalg.norm(v[:, :2]-middle[:2], axis=1)
    edge = soft(middle[0]-.50, middle[0]-.15, v[:, 0])
    c = run(v, ((.0, '#9c0c38'), (.40, '#f0222a'), (.95, '#ff4a1c')), 0)
    c = dab(c, '#ff8a1c', soft(reach*.95, reach*1.45, out)*edge); c = dab(c, '#ffd23c', soft(reach*1.40, reach*2.05, out)*edge)
    c = dab(c, '#7a0c30', soft(1.26, 1.18, d)); c = dab(c, '#ffd83a', soft(1.02, .95, d)); c = dab(c, '#fff6b0', soft(.95, .2, d)*soft(-.05, .16, v[:, 1]-ey)*.8)
    px, py = (v[:, 0]-ex)/er, (v[:, 1]-ey)/er
    slit = np.hypot(px, np.maximum(0, np.abs(py)-.42))
    c = dab(c, '#3a0820', soft(.24, .18, slit)); c = dab(c, '#ffffff', soft(.17, .12, np.hypot(px+.36, py-.42)))
    h.tone = np.clip(c*(1+.08*h.normal()[:, 1:2]), 0, 1)
    h.extra = {'glow': np.clip(.70*soft(reach*1.10, reach*2.0, out)*edge+.42*soft(1.0, .9, d)*(1-soft(.24, .18, slit)), 0, 1), 'mask': soft(.2, .8, v[:, 0])}
    return h, light


LEGS = {0: [(0, 0, 0), (.19, -.01, .15), (.24, -.15, .30), (.15, -.30, .40)],
        1: [(0, 0, 0), (.23, -.05, .08), (.33, -.23, .18), (.29, -.42, .25)],
        2: [(0, 0, 0), (.22, -.12, .0), (.27, -.34, .06), (.20, -.51, .10)]}


def leg(k):
    p = LEGS[k]
    c = Clay((-.12, -.66, -.14), (.50, .18, .60), STEP*.85)
    return c.rope(p, [.058, .062, .054, .050], n=26).egg(p[-1], .070, k=.02), np.array(p[-1])


FEEL = [(0, 0, 0), (.08, .24, .02), (.26, .44, .05), (.46, .42, .07), (.47, .27, .08)]


def feeler():
    c = Clay((-.10, -.12, -.12), (.68, .62, .26), STEP*.85)
    return c.rope(FEEL, [.050, .046, .042, .040, .040], n=30).egg((.455, .235, .08), .092, k=.02)


if __name__ == '__main__':
    fig = Figure('Moth', 1024)
    top, ruff = skin(head(), 8000, paint_head), skin(collar(), 5200, lambda v, n: run(v, ((-.46, GOLD), (-.12, FLUFF))))
    back = skin(tail(), 2600, paint_tail, glow=lambda v: .8*soft(-.715, -.76, v[:, 1]))
    wings = [wing(k) for k in ('fore', 'hind')]
    curl = skin(feeler(), 1300, lambda v, n: dab(run(v, ((0, BERRY), (.45, ROSE))), '#fff2a0', soft(.125, .100, near(v, (.455, .235, .08), 1.))), glow=lambda v: .85*soft(.12, .08, near(v, (.455, .235, .08), 1.)))
    legs = []
    for i in range(3):
        c, end = leg(i)
        legs.append(skin(c, 700, lambda v, n, e=end: dab(run(v, ((-.4, BERRY), (0, DARK))), GOLD, soft(.105, .080, near(v, e, 1.)))))
    fig.say('sculpted')
    shade([([top[0], ruff[0]], .40), ([back[0]], .25), ([wings[0][0]], .16), ([wings[1][0]], .16), ([curl[0]], .12)]+[([l[0]], .12) for l in legs])
    keep = seen([[(top[1].v, top[1].f), (ruff[1].v, ruff[1].f)]], wide=1.35, tall=.8)
    fig.put('Moth', top[0], top[1].pick(keep[0]), 'Skin', 1.15, reach=.014)
    fig.put('Moth', ruff[0], ruff[1].pick(keep[1]), 'Skin', 1., reach=.012)
    fig.node('Tail', (0, .06, -.02)); fig.put('Tail', *back, 'Skin', .95, reach=.012)
    for s in ('L', 'R'):
        k = -1 if s == 'L' else 1
        fig.node('Wing'+s, (.18*k, 0, -.15))
        fig.node('Fore'+s, (0, 0, 0), 'Wing'+s); fig.node('Hind'+s, (0, 0, -.03), 'Wing'+s)
        fig.node('Feeler'+s, (.17*k, .56, .08))
        for i, at in enumerate(((.17, -.18, .22), (.23, -.22, .12), (.20, -.26, .02))):
            fig.node('Leg%s%d' % (s, i), (at[0]*k, at[1], at[2]))
    for name, w in zip(('Fore', 'Hind'), wings):
        fig.put(name+'R', *w, 'Wing', .85, reach=.016, copies=[(name+'L', mirror, True)])
    fig.put('FeelerR', *curl, 'Skin', .7, reach=.008, copies=[('FeelerL', mirror, True)])
    for i, l in enumerate(legs):
        fig.put('LegR%d' % i, *l, 'Skin', .8, reach=.008, copies=[('LegL%d' % i, mirror, True)])
    fig.say('shade')
    done(fig, 'moth.glb')
