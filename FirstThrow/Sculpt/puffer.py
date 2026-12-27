# The puffer: a yellow balloon with thorns that come out when it swells, small fins and a kissing mouth full of bear-trap teeth.
# The thorns are a part of their own, so the game can push them out of the skin and pull them in again.
from bubble import *

STEP = .0095
EYE = (.265, .160, .345)
SHELL, CORE = np.array([.60, .55, .54]), np.array([0, 0, .0])   # the face, as evil_face.gd knows it
LO, MID, HI, BELLY, THORN, FIN, FIN2 = '#ff6a10', '#ffb81a', '#ffe14a', '#fff6dc', '#ff3d5e', '#ff4a3c', '#ffb04a'


def spots(n=46):
    """Evenly spread over the ball, but not where the face and the belly are."""
    out = []
    for i in range(n):
        y = 1-2*(i+.5)/n; r = sqrt(1-y*y); a = i*pi*(3-sqrt(5))+.4
        d = np.array([r*cos(a), y, r*sin(a)])
        if d[2] > .30 and -.62 < d[1] < .55 and abs(d[0]) < .80:
            continue
        if d[1] < -.80:
            continue
        out.append(d)
    return out


def body():
    c = Clay((-.76, -.72, -.74), (.76, .80, .74), STEP).egg(CORE, SHELL)
    c.egg((0, -.12, .04), (.55, .47, .50), k=.12)
    for s in (-1, 1):
        # Eyes that stand out to the sides, under heavy lids.
        c.egg((s*EYE[0], EYE[1]-.01, EYE[2]-.07), (.225, .225, .205), k=.08)
        c.egg((s*EYE[0], EYE[1], EYE[2]+.045), (.186, .190, .155), k=.045, op=CUT)
        c.rope([(s*.060, .245, .475), (s*.17, .345, .470), (s*.325, .415, .360), (s*.450, .390, .205)], [.048, .074, .076, .050], k=.05, n=22)
        c.egg((s*.390, -.105, .325), (.115, .100, .100), k=.06)
    # Where the thorns come out there is a small round rim.
    for d in spots():
        p = d*SHELL; n = d/SHELL; n /= np.linalg.norm(n)
        c.egg(p-n*.030, .070, k=.045)
    return c


def paint_body(v, n):
    # Orange on top, yellow at the sides and cream below, like the real ones.
    c = run(v, ((-.52, BELLY), (-.30, BELLY), (-.14, HI), (.18, MID), (.52, LO)))
    for d in spots():
        p = d*SHELL
        c = dab(c, '#ff8a2a', .75*soft(1.25, .8, near(v, p, .085)))
    for x, y, z, r in ((0, .50, -.20, .13), (.30, .42, -.28, .10), (-.30, .42, -.28, .10), (.17, .50, .08, .075), (-.17, .50, .08, .075)):
        c = dab(c, '#e23a10', .8*soft(1.1, .85, near(v, (x, y, z), r)))
    for s in (-1, 1):
        d = np.sqrt(((v[:, 0]-s*EYE[0])/.208)**2+((v[:, 1]-EYE[1])/.212)**2)
        c = dab(c, '#8a1e10', .80*soft(1.18, .86, d)*(v[:, 2] > .18))
        c = dab(c, '#ff6a6a', .65*soft(1.1, .1, near(v, (s*.400, -.100, .410), .135)))
    return c


def thorns():
    """All of them in one piece. Scaled down they hide in the body."""
    c = Clay((-.96, -.90, -.96), (.96, .98, .70), .0105)
    for i, d in enumerate(spots()):
        p = d*SHELL; n = d/SHELL; n /= np.linalg.norm(n)
        tear(c, p-n*.10, n, .325 if i % 3 else .365, .066, .22, (0, 0, 0), 0, belly=.24)
    return c


def paint_thorns(v, n):
    r = np.linalg.norm(v/SHELL, axis=1)
    c = run(v, ((1.02, '#ff8a2a'), (1.22, THORN), (1.44, '#ff8fa0')), r)
    return dab(c, '#fff0dc', soft(1.36, 1.46, r))


def fan(points, r, thick, step=STEP):
    """A fin of a few fat rays grown together."""
    lo, hi = np.min([np.min(p, 0) for p in points], 0)-r[0]*1.6, np.max([np.max(p, 0) for p in points], 0)+r[0]*1.6
    c = Clay(lo, hi, step)
    for p in points:
        c.rope(p, r, k=.060, n=12)
    h = c.hide(1); h.v[:, 2] = thick*np.tanh(h.v[:, 2]/thick); h.smooth(3)
    return h


def fin():
    rays = [[(0, 0, 0), (.15, .02+.07*i, 0), (.30-.02*abs(i), .13*i-.01, 0)] for i in (-1, 0, 1)]
    h = fan(rays, [.050, .064, .056], .050)
    light = lighten(h, 1200)
    c = run(h.v, ((.0, HI), (.14, FIN2), (.34, FIN)), 0)
    c = dab(c, '#d81e3a', .45*soft(.030, .014, np.abs(np.abs(h.v[:, 1])-.055*np.clip(h.v[:, 0]/.2, 0, 1.4)))*soft(.10, .18, h.v[:, 0]))
    h.tone = np.clip(c, 0, 1); h.extra = {'glow': np.zeros(len(h.v)), 'mask': np.zeros(len(h.v))}
    return h, light


def tail():
    """It hangs off the back, seen from its root, pointing away from you."""
    c = Clay((-.16, -.40, -.62), (.16, .42, .14), STEP)
    c.rope([(0, 0, .06), (0, .01, -.12), (0, .01, -.24)], [.150, .105, .080], k=.03, n=14)
    for i in (-1, 0, 1):
        c.rope([(0, .01, -.22), (0, .01+.10*i, -.36), (0, .01+.21*i, -.50+.03*abs(i))], [.066, .074, .062], k=.05, n=12)
    h = c.hide(1); h.smooth(3); light = lighten(h, 1700)
    v = h.v
    c = run(v, ((-.50, FIN), (-.30, FIN2), (-.10, MID)), 2)
    h.tone = np.clip(c, 0, 1); h.extra = {'glow': np.zeros(len(v)), 'mask': np.zeros(len(v))}
    return h, light


def crest():
    """The fin on its back: three fat rays."""
    c = Clay((-.14, -.14, -.40), (.14, .36, .24), STEP)
    for i, (z, l) in enumerate(((.08, .17), (-.05, .22), (-.18, .17))):
        c.rope([(0, -.04, z), (0, l*.6, z-.05), (0, l, z-.11)], [.070, .066, .054], k=.05, n=12)
    h = c.hide(1); h.v[:, 0] = .058*np.tanh(h.v[:, 0]/.058); h.smooth(3); light = lighten(h, 1100)
    h.tone = np.clip(run(h.v, ((-.02, LO), (.10, FIN), (.24, FIN2))), 0, 1); h.extra = {'glow': np.zeros(len(h.v)), 'mask': np.zeros(len(h.v))}
    return h, light


if __name__ == '__main__':
    fig = Figure('Puffer', 1024)
    b = skin(body(), 15000, paint_body)
    t = thorns().hide(0); t.smooth(2); tl = lighten(t, 7600)
    t.tone = np.clip(paint_thorns(t.v, None), 0, 1); t.extra = {'glow': np.zeros(len(t.v)), 'mask': np.zeros(len(t.v))}
    f, a, r = fin(), tail(), crest()
    fig.say('sculpted')
    shade([([b[0]], .40), ([f[0]], .12), ([a[0]], .16), ([r[0]], .12)]); t.extra['open'] = np.ones(len(t.v))
    fig.say('shade')
    keep = seen([[(b[1].v, b[1].f)]], wide=1.4, tall=.8)
    fig.node('PufferBody')
    fig.put('PufferBody', b[0], b[1].pick(keep[0]), 'Skin', 1.2, reach=.014)
    fig.node('Spikes'); fig.put('Spikes', t, tl, 'Skin', .62, reach=.008)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Eye'+n, (s*EYE[0], EYE[1], EYE[2])); fig.node('Fin'+n, (s*.55, -.12, .05))
    fig.put('FinR', *f, 'Skin', .85, reach=.010, copies=[('FinL', mirror, True)])
    fig.node('Tail', (0, .02, -.50)); fig.put('Tail', *a, 'Skin', .8, reach=.010)
    fig.node('Crest', (0, .53, -.06)); fig.put('Crest', *r, 'Skin', .8, reach=.010)
    # One loose thorn, for shooting. It points toward you.
    c = Clay((-.12, -.12, -.24), (.12, .12, .34), .008)
    tear(c, (0, 0, -.12), (0, 0, 1), .36, .082, .20, (0, 0, 0), 0, belly=.26)
    one = skin(c, 420, lambda v, n: dab(run(v, ((-.12, '#ff8a2a'), (.02, THORN), (.20, '#ff8fa0')), 2), '#fff0dc', soft(.12, .22, v[:, 2])))
    one[0].extra['open'] = np.ones(len(one[0].v))
    fig.node('Thorn'); fig.put('Thorn', *one, 'Skin', .6, reach=.008)
    done(fig, 'puffer.glb', polish=16)
