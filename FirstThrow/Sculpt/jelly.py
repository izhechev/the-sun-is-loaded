# The jelly. One body that turns into whatever its room is made of: a rose, moonlight, molten rock or deep sea.
# Its paint is not a colour but three numbers (how light, how much vein, how much freckle); gel.gdshader turns them
# into the colours of the room. evil_face.gd adds the lids and the mouth.
import sys
from kit import *
from clay import *

DRAFT = '--draft' in sys.argv
STEP = .013 if DRAFT else .0066
rng = np.random.default_rng(31)
EYE = (.286, .118, .625)
SHELL, CORE = np.array([.70, .857, .75]), np.array([0, -.235, .009])     # the face, as evil_face.gd knows it


def soft(a, b, x):
    k = np.clip((x-a)/(b-a), 0, 1)
    return k*k*(3-2*k)


def warp(p, amount, size, seed):
    return p+amount*np.stack([noise(p, size, 2, .5, seed+i*7) for i in range(3)], 1)


def dome(a, y, out=0.):
    """A point of the bell: a is the way it faces (0 is the front), y the height."""
    k = sqrt(max(.0, 1-((y-CORE[1])/SHELL[1])**2))
    return np.array([CORE[0]+(SHELL[0]*k+out)*sin(a), y, CORE[2]+(SHELL[2]*k+out)*cos(a)])


BLISTERS, LIGHTS = [], []


def bell():
    c = Clay((-1.0, -.86, -1.0), (1.0, .82, 1.0), STEP).egg(CORE, SHELL)
    c.field(lambda x, y, z: -(y+.33), k=.05, op=KEEP)
    # The hem: it runs down like wax, in long and short drips. Short in front, so the mouth stays free.
    n = 26
    for i in range(n):
        a = tau*i/n+rng.uniform(-.05, .05)
        front = soft(1.0, .45, abs((a+pi) % tau-pi))
        l = rng.uniform(.07, .27)*(1-.66*front)
        r = rng.uniform(.050, .082)*(1-.22*front)
        # In front they start below the mouth.
        p = [dome(a, -.10-.20*front, -.02), dome(a, -.27-.06*front, .035-.022*front), dome(a, -.36, .060-.020*front), dome(a, -.385-l*.55, .070+l*.06), dome(a, -.385-l, .055)]
        c.rope(p, [.050, r*1.15, r*1.05, r*.62, r*.50], k=.055, n=16)
        c.egg(dome(a, -.385-l-.004, .055), r*.58, k=.02)
        LIGHTS.append(dome(a, -.385-l-.004, .055))
    c.egg((0, -.60, 0), (.60, .44, .62), k=.05, op=CUT)
    for s in (-1, 1):
        # Sockets with swollen rims, and a heavy fold over each eye, low in the middle.
        c.egg((s*.286, .118, .640), (.200, .222, .17), k=.035, op=CUT)
        c.rope([(s*.030, .165, .735), (s*.14, .255, .730), (s*.30, .345, .650), (s*.47, .405, .490), (s*.58, .40, .28)], [.036, .066, .074, .060, .025], k=.045, n=24)
        c.rope([(s*.06, .305, .690), (s*.20, .395, .630), (s*.36, .455, .490)], [.014, .034, .018], k=.04, n=14)
        c.rope([(s*.095, -.035, .745), (s*.24, -.105, .715), (s*.42, -.075, .590), (s*.53, .035, .460)], [.012, .030, .036, .016], k=.035, n=16)
        c.rope([(s*.17, -.135, .725), (s*.34, -.165, .660), (s*.47, -.120, .560)], [.010, .024, .012], k=.03, n=14)
        # Folds that run from the corner of the mouth down to the hem.
        c.rope([(s*.335, -.105, .665), (s*.385, -.20, .655), (s*.375, -.31, .665)], [.008, .024, .012], k=.03, n=12)
    # Pleats over the back and the sides.
    for i in range(15):
        a = 1.02+(tau-2.04)*i/14
        p = [dome(a+.10*sin(t*3+i), .56-.86*t, .004) for t in np.linspace(0, 1, 8)]
        c.rope(p, [.006, .020, .028, .032, .034, .034, .030, .02], k=.05, n=20)
    # Blisters. Some of them glow.
    for i in range(34):
        a, y = rng.uniform(-pi, pi), rng.uniform(.02, .56)
        if abs(a) < .75 and y < .46:
            continue
        r = rng.uniform(.018, .052)*(1-.3*(abs(a) < 1.2))
        p = dome(a, y)
        c.egg(p, (r, r, r), k=.012 if r > .03 else .02)
        if r > .030:
            BLISTERS.append((p, r))
    return c


def petal():
    """A tongue of flesh with a comb along its edge, half a metre tall. It grows up and curls forward at the tip."""
    c = Clay((-.26, -.12, -.30), (.26, .70, .26), STEP*.9)
    t = np.linspace(0, 1, 9)
    spine = np.c_[.020*np.sin(t*6), t*.56, -.10*np.sin(t*pi)+.10*t**3]
    wide = .135*np.sin(pi*np.clip(t*.86+.14, 0, 1))**.75+.012
    for i in range(26):
        k = i/25*8; j = min(int(k), 7); f = k-j
        p = spine[j]*(1-f)+spine[j+1]*f; w = wide[j]*(1-f)+wide[j+1]*f
        c.egg(p, (w, .036, .026+.022*(1-i/25)), k=.020)
    c.rope(spine, [.052, .050, .044, .038, .032, .026, .020, .015, .008], k=.030, n=24)
    for i in range(3, 24, 2):
        k = i/25*8; j = min(int(k), 7); f = k-j
        p = spine[j]*(1-f)+spine[j+1]*f; w = wide[j]*(1-f)+wide[j+1]*f
        for s in (-1, 1):
            q = p+np.array([s*w*.93, 0, 0])
            l = .055*rng.uniform(.7, 1.35)
            c.rope([q-np.array([s*.02, 0, 0]), q+np.array([s*l*.7, l*.55, .012]), q+np.array([s*l*.95, l*1.35, .035])], [.022, .013, .003], k=.012, n=8)
    return c


def arm():
    """One arm, hanging down and out along +X, with a ruffle on both sides and a sting at the end."""
    c = Clay((-.18, -.66, -.20), (.42, .12, .20), STEP*.9)
    path = [(-.01, .06, 0), (.03, -.10, 0), (.095, -.24, .01), (.165, -.37, 0), (.255, -.465, -.012), (.315, -.440, -.01)]
    c.rope(path, [.092, .088, .070, .050, .030, .006], n=28)
    p = smooth_path(path, 28)
    for i in range(3, 25):
        r = np.interp(i, [0, 6, 12, 18, 24, 28], [.092, .088, .070, .050, .030, .006])
        for s in (-1, 1):
            w = np.array([.25*sin(i*2.1), .0, s]); w /= np.linalg.norm(w)
            l = .045*(1-.5*i/28)*(1+.55*sin(i*1.9+s))
            c.rope([p[i]+w*r*.72, p[i]+w*(r+l*.55), p[i]+w*(r+l)+np.array([0, -.022, 0])], [.024, .016, .006], k=.018, n=6)
    for i in range(5, 24, 3):
        r = np.interp(i, [0, 6, 12, 18, 24, 28], [.092, .088, .070, .050, .030, .006])
        c.egg(p[i]+np.array([r*.80, r*.30, 0]), r*.34, k=.014)
    return c


def skirt():
    """What you see under the hem: ragged inner folds."""
    c = Clay((-.72, -.66, -.72), (.72, -.10, .72), STEP)
    for i in range(22):
        a = tau*i/22
        l = .12+.10*abs(sin(i*2.7))
        w = .50+.045*(-1)**i
        c.rope([(w*sin(a), -.18, w*cos(a)), ((w+.02)*sin(a), -.33, (w+.02)*cos(a)), ((w-.02)*sin(a+.04), -.36-l, (w-.02)*cos(a+.04))], [.070, .056, .010], k=.05, n=10)
    return c


# ---------------------------------------------------------------- the fine surface

def finish(h, passes, kind):
    for _ in range(passes):
        h.split()
    v = h.v
    if kind == 'bell':
        lip = np.sqrt((v[:, 0]/.36)**2+((v[:, 1]+.145)/.155)**2)
        calm = np.where(v[:, 2] > .3, soft(.85, 1.35, lip), 1.)
    else:
        lip, calm = np.full(len(v), 9.), np.ones(len(v))
    fold = ridges(v*np.array([1., .62, 1.]), .26, 3, .5, 61)
    f1, _, name, _ = cells(v, .040, 62, .95)
    vein_at = np.abs(noise(warp(v, .06, .2, 63), .24, 3, .55, 64))
    vein = np.exp(-(vein_at/.026)**2)
    fine = np.exp(-(np.abs(noise(v, .085, 2, .5, 65))/.05)**2)
    h.push(calm*(.0065*fold+.0060*vein+.0020*fine+.0040*noise(v, .055, 3, .55, 66)+.0040*np.exp(-(f1/.0095)**2)*(name > .55)))
    tall, wide = h.height(8), h.height(44)
    n = h.normal()
    # How light the paint is: light on top and on every swelling, dark in the folds and toward the hem.
    light = .46+.20*n[:, 1]+.12*noise(v, .4, 3, .5, 67)
    if kind == 'bell':
        light += .16*soft(-.25, .55, v[:, 1])-.10*soft(-.30, -.55, v[:, 1])
    if kind == 'petal':
        light += .30*soft(.10, .60, v[:, 1])-.12
    if kind == 'arm':
        light += .10-.20*soft(-.05, -.50, v[:, 1])
    if kind == 'skirt':
        light -= .20
    light += .24*np.clip(wide/.035, 0, 1)+.13*np.clip(tall/.006, 0, 1)
    light -= .42*np.clip(-wide/.026, 0, 1)+.20*np.clip(-tall/.005, 0, 1)
    accent = np.clip(vein*.75*calm+.35*fine*calm*soft(.1, .4, noise(v, .3, 2, .5, 68)), 0, 1)
    pale = soft(.0125, .0085, f1)*(name > .62)*calm*(1. if kind != 'skirt' else .3)
    if kind == 'bell':
        for s in (-1, 1):
            d = np.sqrt(((v[:, 0]-s*EYE[0])/.245)**2+((v[:, 1]-EYE[1])/.265)**2)
            light = light*(1-.80*soft(1.10, .70, d)*(v[:, 2] > .2))
            pale = pale*(1-soft(1.3, 1.0, d)*(v[:, 2] > .2))
        light = light*(1-.45*soft(1.25, .7, lip)*(v[:, 2] > .3))
    fire = np.zeros(len(v))
    if kind == 'bell':
        for p, r in BLISTERS:
            fire = np.maximum(fire, .85*soft(1.25, .55, np.linalg.norm(v-p, axis=1)/r))
        for p in LIGHTS:
            fire = np.maximum(fire, .70*soft(.075, .020, np.linalg.norm(v-p, axis=1)))
    if kind == 'arm':
        fire = np.maximum(fire, .80*soft(.075, .015, np.linalg.norm(v-np.array([.315, -.440, -.01]), axis=1)))
    if kind == 'petal':
        fire = np.maximum(fire, .55*soft(.40, .64, v[:, 1])*soft(.02, .05, np.abs(v[:, 0])))
    h.tone = np.clip(np.stack([light, accent, pale], 1), 0, 1); h.extra = {'fire': np.clip(fire, 0, 1)}
    return h


# ---------------------------------------------------------------- put together

def parts(fine):
    out = {}
    for key, clay, faces in (('bell', bell(), 10000), ('petal', petal(), 1400), ('arm', arm(), 1500), ('skirt', skirt(), 1800)):
        h = clay.hide(); h.smooth(1)
        light = lighten(h, faces)
        out[key] = [finish(h, fine, key), light]
    return out


# Where the petals grow, how far they lean, how tall and how wide they are.
PETALS = ((-.255, .42, -.09, .80, .86, 1.0), (-.151, .495, -.055, .38, 1.06, .96), (.021, .562, -.052, -.06, 1.20, 1.05), (.179, .479, -.084, -.46, 1.02, .98), (.253, .423, -.122, -.86, .84, 1.0))


def grown(lean, tall, wide):
    def fn(v):
        q = v*np.array([wide, tall, 1.])
        return np.c_[q[:, 0]*cos(lean)-q[:, 1]*sin(lean), q[:, 0]*sin(lean)+q[:, 1]*cos(lean), q[:, 2]]
    return fn


def hung(i):
    a = pi/2+tau*i/7
    k = (.92, 1.04, 1.12, .95, 1.0, 1.10, .98)[i]
    return lambda v: np.c_[v[:, 0]*cos(a)-v[:, 2]*sin(a), v[:, 1]*k, v[:, 0]*sin(a)+v[:, 2]*cos(a)]


if __name__ == '__main__':
    fig = Figure('Jelly', 1024)
    p = parts(0 if DRAFT else 1)
    fig.say('sculpted', {k: len(h.f)//1000 for k, (h, _) in p.items()})
    for h, value in zip((p['bell'][0], p['skirt'][0]), shaded([p['bell'][0], p['skirt'][0]], .40, 20, 4)):
        h.extra['open'] = h.extra['shut'] = value
    for k, reach in (('petal', .16), ('arm', .14)):
        h = p[k][0]; h.extra['open'] = h.extra['shut'] = shaded([h], reach, 20, 4)[0]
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
        more.append(('Eye'+n, ball('Sclera', .164, .189, .117, '#ffffff', 32, 20)))
    # The small round mouth it makes when it is squashed flat.
    fig.node('Mouth')
    more.append(('Mouth', ball('Ink', .062, .074, .030, '#2a0a1c', 20, 12).move(0, -.13, .752)))
    fig.unwrap(4); fig.bake(); fig.save_maps(True)
    fig.write('jelly.glb', more)
