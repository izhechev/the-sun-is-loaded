# The lantern squid: a big drop of a head on eight curled arms, with a lamp hanging in front of its face.
# evil_face.gd adds the lids and the mouth, so the lower front stays a plain ellipsoid around the mouth.
from bubble import *

STEP = .0095
EYE = (.232, -.010, .500)
SHELL, CORE = np.array([.545, .400, .440]), np.array([0, -.060, .110])   # the face, as evil_face.gd knows it
LO, MID, HI, PINK, SPOT = '#3a18a8', '#8038ff', '#cf96ff', '#ff9ae4', '#7af4ff'


def on(a, y, out=0.):
    """A point on the head: which way it faces and how high."""
    k = np.interp(y, [-.2, .1, .4, .65, .85, .96], [.56, .565, .50, .36, .20, .0])
    return np.array([(k+out)*sin(a), y, -.03-.06*max(0, y)+(k*.94+out)*cos(a)])


SPOTS = [(on(s*a, y, -r*.35), r) for s in (-1, 1) for a, y, r in ((.62, .47, .070), (1.05, .30, .092), (1.45, .52, .062), (1.65, .14, .080), (2.3, .36, .090))]+[(on(0, .56, -.03), .062)]


def hood():
    c = Clay((-.80, -.70, -.76), (.80, 1.10, .80), STEP)
    c.egg((0, .06, -.03), (.565, .47, .53)).egg((0, .40, -.06), (.45, .46, .43), k=.16).egg((0, .78, -.11), (.20, .24, .20), k=.14)
    c.egg(CORE, SHELL, k=.05)
    # A fat collar where the arms begin.
    t = np.linspace(0, tau, 49)
    c.rope(np.c_[.36*np.sin(t), np.full(49, -.36), .02+.35*np.cos(t)], .135, k=.09)
    for s in (-1, 1):
        c.egg((s*EYE[0], EYE[1], EYE[2]+.040), (.190, .194, .16), k=.045, op=CUT)
        c.rope([(s*.045, .085, .585), (s*.16, .185, .575), (s*.31, .265, .490), (s*.43, .275, .355)], [.060, .086, .084, .052], k=.050, n=22)
        c.egg((s*.350, -.185, .420), (.105, .085, .09), k=.06)
    pearls(c, SPOTS, .016)
    return c


def paint_hood(v, n):
    c = run(v, ((-.42, '#2f1494'), (-.02, MID), (.70, HI)))
    lip = np.sqrt((v[:, 0]/.42)**2+((v[:, 1]+.21)/.20)**2)
    c = dab(c, '#a25cff', .7*soft(1.3, .5, lip)*(v[:, 2] > .2))
    for p, r in SPOTS:
        c = dab(c, SPOT, .92*soft(1.18, .96, near(v, p, r)))
    for s in (-1, 1):
        d = np.sqrt(((v[:, 0]-s*EYE[0])/.215)**2+((v[:, 1]-EYE[1])/.218)**2)
        c = dab(c, '#28107c', .80*soft(1.18, .86, d)*(v[:, 2] > .25))
        c = dab(c, PINK, .55*soft(1.1, .1, near(v, (s*.36, -.18, .50), .13)))
    return c


UPPER = [(-.01, .06, 0), (.035, -.10, 0), (.095, -.27, 0), (.161, -.48, 0)]
LOWER = [(0, 0, 0), (.070, -.15, 0), (.195, -.225, 0), (.320, -.170, 0), (.350, -.030, 0), (.262, .045, 0)]
CUPS = [(np.array(p), r) for p, r in (((-.060, -.130, 0), .052), ((-.012, -.300, 0), .050))]
CUPS2 = [(np.array(p), r) for p, r in (((-.022, -.115, 0), .046), ((.095, -.290, 0), .044), ((.330, -.255, 0), .040))]


def upper_arm():
    c = Clay((-.22, -.66, -.22), (.36, .24, .22), STEP*.9)
    c.rope(UPPER, [.128, .130, .118, .106], n=26)
    return pearls(c, CUPS, .012)


def lower_arm():
    c = Clay((-.20, -.42, -.20), (.54, .22, .20), STEP*.9)
    c.rope(LOWER, [.106, .102, .092, .080, .068, .060], n=34)
    c.egg((.255, .050, 0), .074, k=.03)
    return pearls(c, CUPS2, .012)


def fin():
    """An ear like a cloud: three lobes."""
    c = Clay((-.16, -.20, -.18), (.66, .56, .18), STEP*.9)
    c.egg((.10, .04, 0), (.17, .14, .075)).egg((.29, .24, 0), (.165, .155, .070), k=.05).egg((.36, .04, 0), (.170, .115, .070), k=.05).egg((.27, -.08, 0), (.12, .09, .06), k=.05)
    return c


def stalk():
    c = Clay((-.24, -.26, -.16), (.24, .48, .80), STEP*.9)
    c.rope([(0, -.10, 0), (.0, .10, .04), (.0, .27, .20), (.0, .30, .38), (0, .235, .52)], [.105, .082, .062, .052, .056], n=30)
    c.egg((0, .165, .54), (.120, .060, .120), k=.03)
    return c


def bulb():
    return Clay((-.22, -.22, .30), (.22, .22, .78), STEP).egg((0, .0, .54), (.165, .172, .165))


def around(i):
    a = tau*i/8
    return lambda v: np.c_[v[:, 0]*cos(a)-v[:, 2]*sin(a), v[:, 1], v[:, 0]*sin(a)+v[:, 2]*cos(a)]


def parts():
    cups = lambda spots, base: (lambda v, n: dab(base(v, n), PINK, np.max([soft(1.2, .95, near(v, p, r)) for p, r in spots], 0)))
    return {'hood': skin(hood(), 11000, paint_hood, glow=lambda v: np.max([.62*soft(1.05, .5, near(v, p, r)) for p, r in SPOTS], 0)),
            'upper': skin(upper_arm(), 1400, cups(CUPS, lambda v, n: run(v, ((-.55, MID), (.10, '#4c20c0'))))),
            'lower': skin(lower_arm(), 1800, cups(CUPS2, lambda v, n: dab(run(v, ((-.25, '#a35cff'), (.05, MID))), PINK, soft(.17, .05, near(v, (.262, .045, 0), 1.))))),
            'fin': skin(fin(), 1500, lambda v, n: run(v, ((.05, MID), (.48, PINK)), np.hypot(v[:, 0], v[:, 1])), mask=lambda v: soft(.1, .4, v[:, 0])),
            'stalk': skin(stalk(), 1400, lambda v, n: run(v, ((-.10, HI), (.40, MID)), 2)),
            'bulb': skin(bulb(), 900, lambda v, n: np.tile(rgb('#ffe9a0'), (len(v), 1)), glow=lambda v: np.full(len(v), .80))}


if __name__ == '__main__':
    fig = Figure('Squid', 1024)
    p = parts()
    fig.say('sculpted', {k: len(h.f)//1000 for k, (h, _) in p.items()})
    shade([([p[k][0]], reach) for k, reach in (('hood', .40), ('upper', .14), ('lower', .12), ('fin', .10), ('stalk', .14))])
    p['bulb'][0].extra['open'] = np.ones(len(p['bulb'][0].v))
    fig.say('shade')
    keep = seen([[(p['hood'][1].v, p['hood'][1].f)]], wide=1.35, tall=.8)
    fig.node('SquidBody')
    fig.put('SquidBody', p['hood'][0], p['hood'][1].pick(keep[0]), 'Skin', 1.15, reach=.014)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Orb'+n, (s*EYE[0], EYE[1], EYE[2])); fig.node('Fin'+n, (s*.40, .22, -.05))
    fig.put('FinR', *p['fin'], 'Fin', .75, reach=.010, copies=[('FinL', mirror, True)])
    for i in range(8):
        x, z = .26*cos(tau*i/8), .26*sin(tau*i/8)
        fig.node('Frill%d' % i, (x, -.32, z)); fig.node('Curl%d' % i, (.62*x, -.48, .61*z), 'Frill%d' % i)
    fig.put('Frill0', *p['upper'], 'Skin', 1., reach=.010, copies=[('Frill%d' % i, around(i), False) for i in range(1, 8)])
    fig.put('Curl0', *p['lower'], 'Skin', 1.05, reach=.008, copies=[('Curl%d' % i, around(i), False) for i in range(1, 8)])
    fig.node('Lure', (0, .94, -.12))
    fig.put('Lure', *p['stalk'], 'Skin', .9, reach=.008)
    fig.put('Lure', *p['bulb'], 'Lamp', .8, reach=.010)
    done(fig, 'lantern_squid.glb')
