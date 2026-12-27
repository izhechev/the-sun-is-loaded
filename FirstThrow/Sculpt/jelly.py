# The jelly: a gumdrop as big as you are. One body that turns into whatever its room is made of: a rose, moonlight, lava or deep sea.
# Its paint is not a colour but three numbers (how light, how deep, how pale); gel.gdshader turns them into the colours
# of the room and lets bubbles rise inside. evil_face.gd adds the lids and the mouth.
import sys
from bubble import *

DRAFT = '--draft' in sys.argv
STEP = .014 if DRAFT else .0080
rng = np.random.default_rng(31)
EYE = (.300, .135, .660)
SHELL, CORE = np.array([.80, .80, .80]), np.array([0, -.18, 0])     # the face, as evil_face.gd knows it


def dome(a, y, out=0.):
    """A point of the bell: a is the way it faces (0 is the front), y the height."""
    k = sqrt(max(.0, 1-((y-CORE[1])/SHELL[1])**2))
    return np.array([CORE[0]+(SHELL[0]*k+out)*sin(a), y, CORE[2]+(SHELL[2]*k+out)*cos(a)])


# Bubbles stuck to it, three at a time: which way they face, how high, how big.
PEARLS = [(dome(a, y, -r*.22), r) for a, y, r in (
    (1.10, .12, .125), (1.27, .29, .072), (.95, .30, .050), (2.05, .24, .135), (2.27, .05, .080), (1.82, .06, .058), (3.05, .20, .120), (2.86, .40, .070), (3.30, .38, .052),
    (-1.13, .20, .110), (-1.32, .03, .078), (-.95, .36, .056), (-2.0, .12, .130), (-2.2, .32, .078), (-1.78, .32, .054))]


def bell():
    c = Clay((-1.12, -.90, -1.12), (1.12, .84, 1.12), STEP).egg(CORE, SHELL)
    c.field(lambda x, y, z: -(y+.38), k=.12, op=KEEP)
    # The hem: thick icing that runs down in fat drops. Short in front, so the mouth stays free.
    n = 11
    for i in range(n):
        a = tau*i/n
        front = soft(1.30, .55, abs((a+pi) % tau-pi))
        l = (.16, .24, .15, .29, .12, .25, .13, .27, .16, .22, .28)[i]*(1-.60*front)
        r = (.158, .172, .150, .170, .152, .168, .150, .172, .152, .166, .160)[i]*(1-.10*front)
        c.rope([dome(a, -.22-.12*front, -.135), dome(a, -.36, -.080), dome(a, -.42-l*.5, -.030), dome(a, -.42-l, -.020)], [r*.92, r, r*.90, r], k=.085, n=18)
    c.egg((0, -.68, 0), (.54, .44, .56), k=.08, op=CUT)
    for s in (-1, 1):
        # Hollows for the eyes, a fat brow over each one, low in the middle, and round cheeks.
        c.egg((s*EYE[0], EYE[1], EYE[2]+.045), (.232, .250, .20), k=.06, op=CUT)
        c.rope([dome(s*.10, .235, .030), dome(s*.28, .345, .050), dome(s*.50, .430, .040), dome(s*.70, .455, .005)], [.074, .108, .110, .076], k=.060, n=24)
        c.egg(dome(s*.64, -.135, -.050), (.135, .110, .115), k=.09)
    pearls(c, PEARLS, .016)
    return c


def petal():
    """One drop of its crown. It stands up like whipped cream and leans over at the tip."""
    c = Clay((-.26, -.20, -.26), (.26, .76, .30), STEP*.9)
    t = np.linspace(0, 1, 14)
    path = np.c_[.0*t, -.02+t*.47, -.045*np.sin(t*pi)+.120*np.clip(t-.45, 0, 1)**1.6*2.0]
    r = np.interp(t, [0, .25, .50, .75, 1.], [.150, .188, .176, .134, .092])
    c.rope(path, r, n=40)
    return c


def arm():
    """One arm: a short, thick tentacle that hangs down and out along +X and ends in a ball."""
    c = Clay((-.20, -.70, -.22), (.52, .16, .22), STEP*.9)
    path = [(-.02, .05, 0), (.02, -.10, 0), (.085, -.25, 0), (.180, -.365, 0), (.300, -.395, 0)]
    c.rope(path, [.110, .116, .100, .084, .082], n=30)
    c.egg((.318, -.392, 0), .102, k=.04)
    for i, (x, y) in enumerate(((-.075, -.12), (-.040, -.265), (.050, -.400))):
        c.egg((x+.0, y, 0), .046-.006*i, k=.012)
    return c


def skirt():
    """What you see under the hem: a smooth inner bag."""
    c = Clay((-.76, -.70, -.76), (.76, -.06, .76), STEP)
    c.egg((0, -.28, 0), (.60, .25, .62))
    for i in range(9):
        a = tau*(i+.5)/9
        c.egg((.42*sin(a), -.40, .43*cos(a)), (.150, .150, .150), k=.06)
    return c


# ---------------------------------------------------------------- paint

def finish(h, passes, kind):
    for _ in range(passes):
        h.split()
    v, n = h.v, h.normal()
    wide = h.height(60)
    # How light the paint is: it runs from a light crown to a deep hem, and every swelling carries its own light.
    light = .50+.13*n[:, 1]
    deep, pale = np.zeros(len(v)), np.zeros(len(v))
    if kind == 'bell':
        light += .20*soft(-.10, .62, v[:, 1])-.17*soft(-.16, -.46, v[:, 1])+.20*soft(-.56, -.74, v[:, 1])
        for p, r in PEARLS:
            k = soft(1.22, .92, near(v, p, r))
            light = light+(.84-light)*k*.7; pale = np.maximum(pale, .22*k)
        for s in (-1, 1):
            # A deeper ring around the eyes, and warm cheeks.
            d = np.sqrt(((v[:, 0]-s*EYE[0])/.258)**2+((v[:, 1]-EYE[1])/.275)**2)
            deep = np.maximum(deep, .62*soft(1.18, .80, d)*(v[:, 2] > .2))
            light += .12*soft(1.2, .2, near(v, dome(s*.64, -.13, .06), .20))
    if kind == 'petal':
        light += .10+.30*soft(.10, .56, v[:, 1])
        pale = .55*soft(.36, .60, v[:, 1])
    if kind == 'arm':
        light += .02-.10*soft(.05, -.25, v[:, 1])+.34*soft(.16, .34, v[:, 0])
        pale = .45*soft(.20, .36, v[:, 0])
        for x, y in ((-.075, -.12), (-.040, -.265), (.050, -.400)):
            pale = np.maximum(pale, .5*soft(1.2, .9, near(v, (x, y, 0), .05)))
    if kind == 'skirt':
        light -= .22; deep = np.full(len(v), .45)
    light -= .16*np.clip(-wide/.05, 0, 1)
    glow = np.zeros(len(v))
    if kind == 'bell':
        for p, r in PEARLS:
            glow = np.maximum(glow, .55*soft(1.1, .5, near(v, p, r)))
    if kind == 'petal':
        glow = .60*soft(.40, .62, v[:, 1])
    if kind == 'arm':
        glow = .60*soft(.24, .38, v[:, 0])
    h.tone = np.clip(np.stack([light, deep, pale], 1), 0, 1); h.extra = {'glow': np.clip(glow, 0, 1)}
    return h


# ---------------------------------------------------------------- put together

def parts(fine):
    out = {}
    for key, clay, faces in (('bell', bell(), 13000), ('petal', petal(), 1100), ('arm', arm(), 1300), ('skirt', skirt(), 1600)):
        h = clay.hide(); h.smooth(3)
        light = lighten(h, faces)
        out[key] = [finish(h, fine, key), light]
    return out


# Where the drops of the crown grow, how far they lean, how tall and how wide they are.
PETALS = ((-.330, .390, -.09, .88, .82, .88), (-.180, .490, -.055, .44, 1.00, .96), (.008, .545, -.050, -.03, 1.18, 1.06), (.198, .485, -.078, -.48, .98, .98), (.334, .390, -.115, -.92, .80, .88))


def grown(lean, tall, wide):
    def fn(v):
        q = v*np.array([wide, tall, wide])
        return np.c_[q[:, 0]*cos(lean)-q[:, 1]*sin(lean), q[:, 0]*sin(lean)+q[:, 1]*cos(lean), q[:, 2]]
    return fn


def hung(i):
    a = pi/2+tau*i/7
    k = (.92, 1.02, 1.08, .95, 1.0, 1.06, .98)[i]
    return lambda v: np.c_[v[:, 0]*cos(a)-v[:, 2]*sin(a), v[:, 1]*k, v[:, 0]*sin(a)+v[:, 2]*cos(a)]


if __name__ == '__main__':
    fig = Figure('Jelly', 1024)
    p = parts(0)
    fig.say('sculpted', {k: len(h.f)//1000 for k, (h, _) in p.items()})
    for h, value in zip((p['bell'][0], p['skirt'][0]), shaded([p['bell'][0], p['skirt'][0]], .40, 20, 4)):
        h.extra['open'] = value
    for k, reach in (('petal', .16), ('arm', .14)):
        h = p[k][0]; h.extra['open'] = shaded([h], reach, 20, 4)[0]
    fig.say('shade')
    keep = seen([[(p[k][1].v, p[k][1].f) for k in ('bell', 'skirt')]], wide=1.6, tall=.9, columns=11)
    fig.node('Bell'); fig.node('Petticoat')
    fig.put('Bell', p['bell'][0], p['bell'][1].pick(keep[0]), 'Gel', 1.1, reach=.014)
    fig.put('Petticoat', p['skirt'][0], p['skirt'][1].pick(keep[1]), 'Gel', .7, reach=.014)
    for i, (x, y, z, *_) in enumerate(PETALS):
        fig.node('Petal%d' % i, (x, y, z))
    fig.put('Petal0', *p['petal'], 'Gel', 1., reach=.010, first=(grown(*PETALS[0][3:]), False), copies=[('Petal%d' % i, grown(*PETALS[i][3:]), False) for i in range(1, 5)])
    for i in range(7):
        a = pi/2+tau*i/7
        fig.node('Frond%d' % i, (.395*cos(a), -.286, .395*sin(a)))
    fig.put('Frond0', *p['arm'], 'Gel', 1., reach=.010, first=(hung(0), False), copies=[('Frond%d' % i, hung(i), False) for i in range(1, 7)])
    more = []
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Eye'+n, (s*EYE[0], EYE[1], EYE[2]))
        more.append(('Eye'+n, ball('Sclera', .200, .220, .140, '#ffffff', 36, 24)))
    # The small round mouth it makes when it is squashed flat.
    fig.node('Mouth')
    more.append(('Mouth', ball('Ink', .062, .074, .030, '#2a0a1c', 20, 12).move(0, -.13, .760)))
    fig.unwrap(4); fig.bake(('open', 'glow'), False); fig.save_skin(True); fig.polish()
    fig.write('jelly.glb', more)
