# The cinder: a fat coal that came back to life. Its cracks have grown shut like scars, but light still comes out of them,
# and its hair is one big flame. The fists and the feet hang loose around it.
from bubble import *

STEP = .0095
EYE = (.185, .085, .355)
SHELL, CORE = np.array([.54, .50, .47]), np.array([0, 0, .02])   # the face, as evil_face.gd knows it
LO, MID, HI, SEAM = '#2c1248', '#6a3390', '#b06ad0', '#ffb02a'
rng = np.random.default_rng(5)

# The plates of the coal: big round patches with a glowing seam between them. None of them ends in the face.
SEEDS = np.array([(-.52, .34, .10), (.52, .34, .10), (-.56, -.10, -.02), (.56, -.10, -.02), (-.30, -.44, .20), (.30, -.44, .20), (0, -.50, -.10), (-.26, .30, -.42), (.26, .30, -.42), (-.34, -.18, -.42), (.34, -.18, -.42), (0, .05, -.50), (0, .52, -.06),
                  (0, .06, .56), (-.24, .20, .46), (.24, .20, .46), (-.20, -.14, .48), (.20, -.14, .48)])
FACE = 13          # from here on they all belong to the face, which is one plate


def seams(p):
    """How far a point is from the nearest seam."""
    d = np.sort(np.stack([np.linalg.norm(p-s, axis=1) for s in SEEDS[:FACE]]+[np.min([np.linalg.norm(p-s, axis=1) for s in SEEDS[FACE:]], 0)*1.02], 1), 1)
    return d[:, 1]-d[:, 0]


def body():
    c = Clay((-.72, -.68, -.66), (.72, .76, .70), STEP).egg(CORE, SHELL)
    c.egg((0, -.12, 0), (.50, .42, .45), k=.12)
    for s in (-1, 1):
        c.egg((s*EYE[0], EYE[1], EYE[2]+.040), (.164, .160, .150), k=.040, op=CUT)
        c.rope([(s*.022, .130, .500), (s*.13, .235, .480), (s*.285, .330, .370), (s*.410, .325, .215)], [.056, .082, .080, .050], k=.05, n=22)
        c.egg((s*.330, -.120, .335), (.105, .090, .090), k=.06)
    return c


def paint_body(v, n):
    c = run(v, ((-.46, LO), (.04, MID), (.56, HI)))
    q = seams(v)
    c = dab(c, '#ff5a1c', soft(.075, .040, q)); c = dab(c, SEAM, soft(.040, .018, q))
    for s in (-1, 1):
        d = np.sqrt(((v[:, 0]-s*EYE[0])/.186)**2+((v[:, 1]-EYE[1])/.184)**2)
        c = dab(c, '#1c0830', .85*soft(1.18, .86, d)*(v[:, 2] > .18))
        c = dab(c, '#ff5a4a', .60*soft(1.1, .1, near(v, (s*.335, -.110, .420), .125)))
    return c


def pebble(r, step=STEP):
    c = Clay((-r*1.5,)*3, (r*1.5,)*3, step)
    return c.egg((0, 0, 0), (r, r*.94, r))


PLATES = np.array([np.array(p, float)/np.linalg.norm(p) for p in ((.75, .55, .35), (-.55, .75, .30), (.10, -.35, .95), (-.85, -.25, .40), (.55, -.80, .20), (-.25, -.90, -.10), (.0, .55, .80), (.90, -.20, -.40), (.10, .60, -.80), (-.70, .10, -.70), (.20, -.60, -.75))])


def crust(v):
    """1 on a dark plate, 0 in the glowing cracks between them."""
    d = np.sort(np.linalg.norm((v/np.linalg.norm(v, axis=1)[:, None])[:, None]-PLATES[None], axis=2), 1)
    return soft(.12, .27, d[:, 1]-d[:, 0])


def paint_ember(v, n):
    c = run(v, ((-.1, '#4a2070'), (.1, '#7a3ca8')))
    return dab(c, '#ff9a12', soft(1., .35, crust(v)))


def fist():
    """A mitten of coal: three fat knuckles and a thumb, turned toward you."""
    c = Clay((-.24, -.24, -.24), (.26, .26, .30), STEP*.9)
    c.egg((0, 0, 0), (.150, .145, .140))
    for x in (-.090, .0, .090):
        c.egg((x, -.025, .115), (.058, .085, .070), k=.020)
    c.rope([(-.13, .02, .05), (-.155, -.055, .125), (-.105, -.085, .165)], [.052, .050, .046], k=.018, n=10)
    return c


def paint_fist(v, n):
    c = run(v, ((-.14, LO), (.02, MID), (.15, HI)))
    return dab(c, '#ff7a2a', .9*soft(-.06, -.13, v[:, 2]))


def foot():
    c = Clay((-.22, -.18, -.22), (.22, .20, .34), STEP*.9)
    c.egg((0, .0, .02), (.135, .100, .165))
    for x in (-.075, .0, .075):
        c.egg((x, -.020, .150), (.055, .058, .060), k=.018)
    return c


LOCKS = [((0, .0, .02), (0, 1, -.10), .74, .215, (0, 0, -.20)), ((-.19, -.03, .05), (-.42, 1, .0), .50, .155, (-.02, .0, -.10)), ((.20, -.03, .05), (.42, 1, .0), .54, .160, (.04, .0, -.12)),
         ((-.10, -.02, -.15), (-.18, 1, -.42), .54, .160, (0, 0, -.10)), ((.12, -.02, -.15), (.20, 1, -.42), .50, .155, (0, 0, -.10)), ((.0, -.05, .19), (.05, 1, .34), .34, .125, (.06, 0, .02))]


def hair():
    """One flame of six fat tongues. The game sways and colours it."""
    c = Clay((-.56, -.24, -.62), (.62, .92, .48), .0105)
    for at, way, l, r, bend in LOCKS:
        tear(c, at, way, l, r, .20, bend, .045, belly=.30)
    return c


def paint_hair(v, n):
    # Dark at the root, white in the middle, and red at the tips; the shader does the rest with the glow.
    up = v[:, 1]
    c = run(v, ((-.10, '#ffd21e'), (.10, '#ff9a08'), (.34, '#ff5208'), (.62, '#e8101c')))
    return dab(c, '#ffee6a', .85*soft(.20, .04, up)*soft(-.12, .16, v[:, 2]))


if __name__ == '__main__':
    fig = Figure('Cinder', 1024)
    b = skin(body(), 14000, paint_body, glow=lambda v: .95*soft(.050, .020, seams(v)))
    f = skin(fist(), 1900, paint_fist, glow=lambda v: .55*soft(-.06, -.13, v[:, 2]))
    t = skin(foot(), 1300, lambda v, n: run(v, ((-.10, LO), (.09, MID))))
    h = skin(hair(), 4200, paint_hair, glow=lambda v: .62-.17*soft(.05, .50, v[:, 1]), mask=lambda v: soft(.05, .60, v[:, 1]))
    p = skin(pebble(.115), 700, paint_ember, glow=lambda v: .85*(1-crust(v)))
    fig.say('sculpted')
    shade([([b[0]], .40), ([f[0]], .12), ([t[0]], .12), ([h[0]], .14), ([p[0]], .10)])
    fig.say('shade')
    keep = seen([[(b[1].v, b[1].f)]], wide=1.4, tall=.8)
    fig.node('CinderBody')
    fig.put('CinderBody', b[0], b[1].pick(keep[0]), 'Skin', 1.2, reach=.014)
    fig.node('Hair', (0, .40, -.02)); fig.put('Hair', *h, 'Hair', .85, reach=.012)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Eye'+n, (s*EYE[0], EYE[1], EYE[2]))
        fig.node('Fist'+n, (s*.70, -.14, .22)); fig.node('Foot'+n, (s*.24, -.56, .08))
    fig.put('FistR', *f, 'Skin', .85, reach=.010, copies=[('FistL', mirror, True)])
    fig.put('FootR', *t, 'Skin', .75, reach=.010, copies=[('FootL', mirror, True)])
    fig.node('Ember', (0, 0, 0)); fig.put('Ember', *p, 'Skin', .7, reach=.008)
    done(fig, 'cinder.glb', polish=16)
