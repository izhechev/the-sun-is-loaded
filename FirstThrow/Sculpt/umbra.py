# Umbra, the boss: a dead moon whose crust has cracked open into eyes and a mouth. Under the crust it is alive.
# It wears a crown of rays torn off the suns it has swallowed.
import sys
from kit import *
from clay import *

DRAFT = '--draft' in sys.argv
STEP = .024 if DRAFT else .0125
E = np.array([1.62, 1.66, 1.44])       # radii of the moon
THICK = .24                            # of its crust
HINGE = np.array([0., -.55, -.60])     # the jaw turns around X here
SHUT, OPEN = .10, .86                  # angles of the jaw, for the shade between the teeth
EYES = {'EyeL': (-.60, .60, .47, .185, -.50), 'EyeR': (.60, .60, .47, .185, .50),      # x, y, half width, half height, tilt
        'EyeA': (-1.13, .33, .20, .085, -.75), 'EyeB': (1.10, .30, .17, .075, .70), 'EyeC': (.02, 1.13, .27, .115, 1.50), 'EyeD': (-.36, 1.26, .15, .065, -.95)}
rng = np.random.default_rng(41)


def soft(a, b, x):
    k = np.clip((x-a)/(b-a), 0, 1)
    return k*k*(3-2*k)


def egg_d(p, r=E):
    x, y, z = (p[:, i] for i in range(3)) if isinstance(p, np.ndarray) and p.ndim == 2 else p
    a = np.sqrt((x/r[0])**2+(y/r[1])**2+(z/r[2])**2); b = np.sqrt((x/r[0]**2)**2+(y/r[1]**2)**2+(z/r[2]**2)**2)
    return a*(a-1)/np.maximum(b, 1e-6)


# ---------------------------------------------------------------- where the crust broke

def crack(x, z):
    """The height of the mouth: a crescent in front, running back and down to the hinge."""
    s = np.minimum(np.abs(x)/1.32, 1.)
    return -.80+.86*s**2-.62*soft(.62, -.50, z)


def gap(x, z):
    return (.115-.075*soft(.75, 1.3, np.abs(x)))*soft(-.62, .35, z)


def torn(x, z, s):
    """A broken edge: big bites, small chips."""
    k = np.clip((1.45-np.abs(x))*2, 0, 1)
    front = .052*np.sin(x*7.3+s)*np.sin(x*3.1+2*s+z)+.026*np.sin(x*17.+3*s+z*3)+.012*np.sin(x*33+s)+.030*np.abs(np.sin(x*11.+s*5))**6
    q = z*np.sign(x)
    return k*front+(1-k)*(.030*np.sin(q*9.+s*3)+.018*np.sin(q*21.+s)+.022*np.abs(np.sin(q*7.+s))**5)


def slit(x, y, e, wide=0.):
    cx, cy, w, h, tilt = e
    c, s = cos(tilt), sin(tilt)
    u, v = (x-cx)*c+(y-cy)*s, -(x-cx)*s+(y-cy)*c
    top = (h+wide)*(1-np.clip(np.abs(u)/(w+wide), 0, 1.4)**1.7)
    return np.maximum(v-top, -v-top*.62)+.018*np.sin(u*23+cx*9)*np.sin(u*9+1)+.008*np.sin(u*51+cx*5)


def on(x, y, r=E):
    return np.array([x, y, r[2]*sqrt(max(0., 1-(x/r[0])**2-(y/r[1])**2))])


# ---------------------------------------------------------------- teeth

def tooth_row(xs, lengths, side):
    """One tooth: root, direction, length, width. side is 1 for the upper row, -1 for the lower."""
    out = []
    for i, (x, l) in enumerate(zip(xs, lengths)):
        s = on(x, float(crack(x, 1.))); n = s/E**2; n /= np.linalg.norm(n)
        root = on(x, float(crack(x, s[2]))+side*.13*(1-.4*abs(x)))-n*.165
        d = np.array([.10*x+rng.normal()*.075, -side, 0.])+n*(.13 if side > 0 else .10); d /= np.linalg.norm(d)
        out.append((root, d, n, l, .036+.066*l))
    return out


n = 21
xs = np.linspace(-1.15, 1.15, n)
UPPER = tooth_row(xs, [(.30+.27*abs(sin(i*2.1+.6))+(.20 if i % 4 == 2 else 0))*(1-.34*abs(x)/1.15) for i, x in enumerate(xs)], 1)
n = 20
xs = np.linspace(-1.09, 1.09, n)
LOWER = tooth_row(xs, [(.29+.24*abs(sin(i*1.7+.2))+(.22 if i % 5 == 1 else 0))*(1-.34*abs(x)/1.15) for i, x in enumerate(xs)], -1)


def tooth(spec, sides, rows, fine):
    root, d, n, l, w = spec
    t = np.linspace(0, 1, rows)**.85
    end = .62 if .62 < abs(root[0]) < .80 and l > .36 else 1.      # one or two are snapped off
    path = root+np.outer(t*l*end-.10, d)+np.outer((t*end)**2, n)*(-.12*l)
    r = w*(1-t*end)**.74*(1-.14*np.exp(-t*9))+.0015
    h = swept(path, r, sides, .82)
    a, o = h.extra['along'], h.extra['round']
    if fine:
        k = root[0]*31.+root[2]*7
        lines_ = np.sin(o*tau*17+k+np.sin(a*9+k)*.6)*.5+np.sin(o*tau*29+k*2)*.3
        h.push(w*(.030*lines_*(1-a)**.5*soft(.10, .3, a)-.05*np.exp(-((a-.17)/.02)**2)))
        q = noise(h.v, .05, 3, .5, 5)
        h.push(w*.05*q)
        # Hairlines and stains. The root is brown, the point is almost clear.
        split = np.exp(-(np.abs(noise(np.c_[o*3+k, a*1.4+k, a*0], .55, 2, .5, 9))/.028)**2)*soft(.15, .35, a)
        c = mix('#e9dcb4', '#f7f0dc', soft(.25, .8, a)+.25*q)
        c = c+(rgb('#6e4a1e')-c)*(np.clip(.95*np.exp(-np.maximum(a-.13, 0)/.10)+.28*soft(.15, .6, noise(h.v, .09, 3, .6, 12)), 0, .95))[:, None]
        c = c*(1-.55*split)[:, None]*(1-.12*np.clip(-lines_, 0, 1)*(1-a))[:, None]
        h.tone = c
        h.extra['rough'] = np.clip(.22+.25*split+.3*np.exp(-np.maximum(a-.13, 0)/.10), .1, .9)
    return h


def whole(parts):
    out = parts[0]
    for q in parts[1:]:
        out = out+q
    return out


# ---------------------------------------------------------------- the solid shapes

BOX = ((-2., -1.85, -1.), (2., 2.35, 1.95))


def upper_crust():
    c = Clay(*BOX, STEP).egg((0, 0, 0), E)
    for s in (-1, 1):
        # The crust has been pushed up over the eyes. It hangs over them like a ledge.
        c.egg((s*.58, .93, 1.05), (.62, .19, .40), turned(z=s*.46, x=.25), k=.24)
        c.egg((s*1.05, 1.10, .74), (.30, .15, .26), turned(z=s*.55), k=.12)
        c.egg((s*.92, .36, 1.00), (.30, .10, .18), turned(z=s*.62), k=.16)
    # Slabs of crust stand up along the top of the head.
    dice = np.random.default_rng(12)
    for a, l, w, back in ((-1.12, .26, .15, -.02), (-.84, .46, .20, .08), (-.62, .30, .13, .22), (-.50, .62, .20, -.12), (-.24, .40, .16, .16), (-.10, .78, .22, -.08), (.13, .46, .15, .14), (.30, .66, .21, -.14), (.52, .36, .16, .18), (.72, .56, .20, -.04), (.98, .34, .18, .10), (1.24, .24, .13, .0)):
        up = np.array([sin(a), cos(a), .10+.5*back]); up /= np.linalg.norm(up)
        root = up*E*.95; m = facing(np.cross([1., 0, 0], up)+np.array([dice.uniform(-.5, .5), dice.uniform(-.25, .25), 0]), up+np.array([dice.uniform(-.22, .22), 0, 0]))
        s = Clay(*BOX, STEP).block(root+m[1]*l*.30, (w, l*.80, dice.uniform(.07, .12)), m, .008)
        steep = dice.choice((-1, 1))
        for side, tilt, high in ((steep, dice.uniform(.95, 1.25), .52), (-steep, dice.uniform(.25, .50), .92), (steep, dice.uniform(-.1, .2), 1.02)):
            e = m[1]*cos(tilt)+m[0]*side*sin(tilt)+m[2]*dice.uniform(-.45, .45); e /= np.linalg.norm(e)
            q = root+m[1]*l*high+m[0]*side*w*.45
            s.field(lambda x, y, z, e=e, q=q: (x-q[0])*e[0]+(y-q[1])*e[1]+(z-q[2])*e[2], k=.008, op=KEEP)
        c.join(s, .045)
    # Craters that change the outline.
    for x, y, r, deep in ((-1.12, .92, .24, .09), (1.33, .60, .26, .10), (-1.42, .10, .20, .08), (.42, 1.36, .20, .07), (1.50, -.10, .19, .07), (-.62, 1.42, .17, .06)):
        s = on(x, y); m = s/E**2; m /= np.linalg.norm(m)
        c.rope([s+r*(cos(a)*np.cross(m, [0, 1, 0])+sin(a)*np.cross(m, np.cross(m, [0, 1, 0])))-m*.02 for a in np.linspace(0, tau, 25)], .038, k=.07)
        c.egg(s+m*(r*.75-deep), r*1.02, k=.03, op=CUT)
    c.egg((0, 0, -.02), E-THICK, k=.02, op=CUT)
    for name, e in EYES.items():
        deep = .35 if name in ('EyeL', 'EyeR') else .70
        c.field(lambda x, y, z, e=e, deep=deep: np.maximum(slit(x, y, e), -(z-deep)), k=.025, op=CUT)
    c.field(lambda x, y, z: crack(x, z)+gap(x, z)+torn(x, z, 1.)-y, k=.015, op=KEEP)
    return c


def upper_flesh():
    f = Clay(*BOX, STEP).egg((0, -.02, -.05), E-np.array([.29, .31, .35]))
    f.egg((0, -.70, .95), (1.17, .68, 1.27), k=.12, op=CUT)
    f.rope([(0, -.72, .2), (0, -.70, -.4), (0, -.60, -.95)], [.62, .50, .40], k=.16, op=CUT, n=8)
    f.field(lambda x, y, z: np.maximum(-(z+.12), y-crack(x, z)-.04), k=.10, op=CUT)
    for s in (-1, 1):
        f.egg((s*1.26, -.42, -.28), (.17, .62, .50), k=.10)
    # Rings of muscle down the gullet.
    for i, z in enumerate((.10, -.08, -.26, -.44, -.62)):
        r = .60-.05*i
        f.rope([(r*cos(a)*(1+.04*sin(3*a+i)), -.71+.025*i+r*sin(a), z+.03*sin(2*a+i)) for a in np.linspace(0, tau, 33)], .052, k=.06)
    f.block((0, -.6, -.98), (.8, .8, .06), k=.05)
    # Ridges across the palate.
    for i, z in enumerate((1.02, .88, .74, .60, .46)):
        p = [(x, 0, z-.10*(x/.7)**2*1.4) for x in np.linspace(-.74, .74, 15)]
        p = [(x, -.70+.68*sqrt(max(.02, 1-(x/1.17)**2-((zz-.95)/1.27)**2))+.012, zz) for x, _, zz in p]
        f.rope(p, .034, k=.045)
    # Gums: a thick rim with a swelling around every tooth.
    line_ = [r-n*.03-d*.02 for r, d, n, l, w in UPPER]
    f.rope([line_[0]+np.array([-.10, .06, -.16])]+line_+[line_[-1]+np.array([.10, .06, -.16])], .066, k=.08, n=60)
    for r, d, n, l, w in UPPER:
        f.rope([r-n*.012-d*.12, r-n*.012+d*(-.035+.020*l)], [w*1.26, w*1.10], k=.024)
    return f


def lower_crust():
    c = Clay((-1.78, -1.85, -1.), (1.78, .35, 1.8), STEP).egg((0, 0, 0), E)
    for x, y, r, deep in ((-.62, -1.28, .22, .08), (.95, -1.02, .24, .09), (.12, -1.45, .16, .06), (-1.20, -.62, .16, .06)):
        s = on(x, y); m = s/E**2; m /= np.linalg.norm(m)
        c.rope([s+r*(cos(a)*np.cross(m, [0, 1, 0])+sin(a)*np.cross(m, np.cross(m, [0, 1, 0])))-m*.02 for a in np.linspace(0, tau, 25)], .034, k=.07)
        c.egg(s+m*(r*.75-deep), r*1.02, k=.03, op=CUT)
    c.egg((0, 0, -.02), E-THICK, k=.03, op=CUT)
    c.field(lambda x, y, z: y-crack(x, z)+gap(x, z)-torn(x, z, 4.), k=.015, op=KEEP)
    return c


def lower_flesh():
    f = Clay((-1.78, -1.85, -1.), (1.78, .35, 1.8), STEP).egg((0, 0, 0), E-THICK+.03)
    f.field(lambda x, y, z: y-crack(x, z)+.16, k=.05, op=KEEP)
    f.egg((0, -.60, .55), (1.07, .50, .78), k=.08, op=CUT).egg((0, -.60, -.55), (1.25, .95, .72), k=.08, op=CUT)
    line_ = [r-n*.055-d*.06 for r, d, n, l, w in LOWER]
    f.rope([line_[0]+np.array([-.10, .02, -.16])]+line_+[line_[-1]+np.array([.10, .02, -.16])], .066, k=.08, n=60)
    for r, d, n, l, w in LOWER:
        f.rope([r-n*.030-d*.12, r-n*.018+d*(-.035+.020*l)], [w*1.20, w*1.12], k=.024)
    # Two folds under the tongue.
    for s in (-1, 1):
        f.rope([(s*.10, -1.12, .95), (s*.34, -1.12, .70), (s*.52, -1.06, .30)], [.03, .07, .06], k=.08, n=10)
    return f


def tongue():
    f = Clay((-.7, -1.35, -.6), (.7, -.35, 1.45), STEP)
    spine = [(0, -1.02, -.40), (0, -.95, 0), (0, -.88, .40), (.02, -.86, .78), (.04, -.80, 1.02), (.03, -.68, 1.16)]
    for s in (-1, 1):
        f.rope([(p[0]+s*w, p[1], p[2]) for p, w in zip(spine, (.17, .17, .16, .13, .085, .03))], [.20, .20, .18, .145, .10, .045], k=.10, n=24)
    f.rope([(p[0], p[1]+h, p[2]) for p, h in zip(spine, (.24, .24, .215, .175, .125, .06))], [.045, .045, .042, .036, .028, .016], k=.10, n=24, op=CUT)
    return f


def strings():
    """Strings of flesh between the jaws, modelled with the mouth wide open. `slack` is how much each point belongs to the jaw."""
    out = []
    for side in (-1, 1):
        for i, (x0, y0, z0, x1, y1, z1, r) in enumerate(((1.14, .02, .50, 1.16, -.16, .52, .055), (1.02, -.02, .66, 1.02, -.26, .72, .034), (1.20, .00, .26, 1.22, -.22, .26, .070), (1.10, -.05, .40, 1.05, -.22, .42, .030), (1.22, -.10, .04, 1.24, -.34, .0, .080), (.86, -.12, .84, .90, -.42, .88, .020))):
            a = np.array([side*x0, y0, z0]); b = swing(np.array([[side*x1, y1, z1]]), OPEN)[0]
            t = np.linspace(0, 1, 40)
            sag = np.array([side*-.05, 0, -.05])*rng.uniform(.4, 1.6)
            p = a+np.outer(t, b-a)+np.outer(np.sin(t*pi), sag)
            rad = r*(.42+1.5*np.exp(-t*7)+1.5*np.exp(-(1-t)*7))*(1+.10*np.sin(t*23+i))
            h = swept(p, rad, 28, .72, .035)
            h.extra['slack'] = h.extra['along']
            STRINGS[0].append(p); STRINGS[1].append(rad)
            out.append(h)
    return whole(out)


def slack_of(v):
    """Which string a point is on, and how far down it hangs."""
    _, k = lines(v, *STRINGS)
    return np.clip((k % 40)/39., 0, 1)


STRINGS = ([], [])


def swing(v, a):
    c, s = cos(a), sin(a)
    q = v-HINGE
    return np.c_[q[:, 0], q[:, 1]*c-q[:, 2]*s, q[:, 1]*s+q[:, 2]*c]+HINGE


# ---------------------------------------------------------------- the fine surface

def warp(p, amount, size, seed):
    return p+amount*np.stack([noise(p, size, 2, .5, seed+i*7) for i in range(3)], 1)


def crust_finish(h, passes, moon=True, size=1.):
    """Plates, craters, cracks and chips for the crust, and the paint that goes with them."""
    def layers(v):
        n = h.normal()
        outside = soft(-.10, -.03, egg_d(v)) if moon else np.ones(len(v))
        slab = soft(.10, .18, egg_d(v))*soft(1.05, 1.25, v[:, 1]) if moon else np.zeros(len(v))
        v = v/size
        w = warp(v, .10, .45, 3)
        f1, f2, plate, _ = cells(w, .62, 11, .92)
        e = f2-f1
        f1b, f2b, chip, _ = cells(warp(v, .05, .2, 8), .23, 23, .95)
        eb = f2b-f1b
        busy = soft(-.25, .35, noise(v, .8, 2, .5, 31))
        # Cracks run between the plates and die out in the rock. A few of them are hot.
        alive = soft(-.16, .16, noise(v, .60, 2, .5, 35))
        e = e+.10*(1-alive)
        main = np.exp(-(e/.020)**2)
        fine = np.exp(-(eb/.0085)**2)*busy
        near = np.full(len(v), 9.)
        for q in EYES.values() if moon else ():
            near = np.minimum(near, np.where(v[:, 2] > .2, slit(v[:, 0], v[:, 1], q), 9.))
        hot = np.clip(soft(.22, .46, noise(v, .60, 2, .5, 77))*(soft(-.55, .1, v[:, 1]) if moon else 1.)+soft(.30, .05, near)*.95, 0, 1)
        return n, outside, slab, e, plate, eb, chip, busy, main, fine, near, hot
    v = h.v
    n, outside, slab, e, plate, eb, chip, busy, main, fine, near, hot = layers(v)
    mouth = np.where(v[:, 2] > 0, np.abs(v[:, 1]-crack(v[:, 0], v[:, 2])), 9.) if moon else np.full(len(v), 9.)
    rest = soft(.05, .28, mouth)
    v = v/size
    big = (.050*(plate-.5)*soft(0, .06, e)-.050*main)*(1-slab)
    dents = .95*pits(v, .46, 5, .55, .16, .42)+.75*pits(v, .20, 6, .5, .16, .44)
    rock = .016*ridges(v, .34, 4, .55, 2)+.010*noise(v, .10, 3, .55, 4)
    bump = outside*(big*(.35+.65*rest)+dents*(.25+.75*rest)*(1-slab)*soft(.0, .05, e)+rock*(1-.55*slab)-.012*fine+.010*(chip-.5)*busy*soft(0, .02, eb))
    # Broken faces show layers, like slate.
    broken = 1-outside
    bump += broken*(.012*np.sin(egg_d(v)*150+3*noise(v, .25, 2))+.022*ridges(v, .16, 3, .55, 14))
    h.push(bump*size)
    for _ in range(passes):
        h.split()
    v = h.v
    n, outside, slab, e, plate, eb, chip, busy, main, fine, near, hot = layers(v)
    mouth = np.where(v[:, 2] > 0, np.abs(v[:, 1]-crack(v[:, 0], v[:, 2])), 9.) if moon else np.full(len(v), 9.)
    grit = .0055*noise(v, .035, 3, .6, 19)+.0030*ridges(v, .05, 2, .5, 21)
    h.push(outside*(grit-.010*np.exp(-(e/.008)**2)-.005*np.exp(-(eb/.0045)**2)*busy)+(1-outside)*grit*1.6)
    tall = h.height(10); wide = h.height(60) if not DRAFT else h.height(24)
    n = h.normal()
    c = mix('#1a1b24', '#2f303b', .5+.4*noise(v, .9, 2, .4, 40)+.30*(plate-.5))
    c = c*(1+.20*(chip-.5)*busy)[:, None]
    c = c+(rgb('#6c6e80')-c)*(np.clip(wide/.050, 0, 1)*.30)[:, None]
    c = c+(rgb('#a5a8ba')-c)*(np.clip(tall/.0085, 0, 1)**1.8*.42)[:, None]
    c = c+(rgb('#0b0b12')-c)*(np.clip(-wide/.030, 0, 1)*.80)[:, None]
    c = c+(rgb('#050508')-c)*(np.clip(-tall/.0060, 0, 1)*.62)[:, None]
    # Dust settles on whatever faces up.
    c = c+(rgb('#5f6173')-c)*(np.clip(n[:, 1], 0, 1)**2*.20*outside)[:, None]
    c = c*(.42+.58*outside)[:, None]
    # Scorched around the eyes, the mouth and the hot cracks.
    c = c*(1-.72*np.exp(-np.maximum(near, 0)/.075))[:, None]*(1-.50*np.exp(-(mouth/.13)**2))[:, None]
    fire = outside*hot*np.clip(1.15*np.exp(-(e/.0115)**2)+.55*np.exp(-(eb/.0050)**2)*busy*soft(.12, .02, e), 0, 1)
    ember = outside*hot*np.exp(-(e/.055)**2)
    if moon:
        lit = np.full(len(v), 9.)
        for q in ('EyeL', 'EyeR'):
            lit = np.minimum(lit, np.where(v[:, 2] > .2, np.abs(slit(v[:, 0], v[:, 1], EYES[q])), 9.))
        fire = np.maximum(fire, (1-outside)*.42*np.exp(-(lit/.05)**2))
    c = c*(1-.75*ember)[:, None]+rgb('#8a1a08')*(.42*ember)[:, None]
    h.tone = np.clip(c, 0, 1)
    h.extra['fire'] = np.clip(fire, 0, 1)
    h.extra['rough'] = np.clip(.78-.16*np.clip(tall/.006, 0, 1), .3, 1)
    return h


def flesh_finish(h, passes, kind):
    v = h.v
    fold = ridges(v*np.array([1., 1., 1.8]), .30, 3, .5, 50)
    h.push(.016*fold+.010*noise(v, .12, 2, .5, 51))
    for _ in range(passes):
        h.split()
    v = h.v
    vein_at = np.abs(noise(warp(v, .06, .2, 60), .34, 2, .5, 61))
    vein = np.exp(-(vein_at/.030)**2)
    web_ = np.exp(-(np.abs(noise(v, .13, 2, .5, 62))/.045)**2)
    grain = noise(v*np.array([1., 1., 2.2]), .040, 3, .6, 63)
    if kind == 'tongue':
        # Rough little bumps all over, a clean groove along the middle.
        f1, _, _, _ = cells(v, .042, 70, .9)
        h.push(.0085*np.exp(-(f1/.013)**2)*soft(.03, .10, np.abs(v[:, 0]))+.004*grain)
    else:
        h.push(.0075*vein+.0025*web_+.0045*grain)
    tall, wide = h.height(8), h.height(50 if not DRAFT else 20)
    c = mix('#430a14', '#741620', .5+.6*noise(v, .5, 3, .5, 64))
    c = c+(rgb('#a83a40')-c)*(np.clip(wide/.030, 0, 1)*.50)[:, None]
    c = c+(rgb('#e08a7c')-c)*(np.clip(tall/.006, 0, 1)*.40)[:, None]
    c = c+(rgb('#1c0408')-c)*(np.clip(-wide/.026, 0, 1)*.85)[:, None]
    c = c+(rgb('#3b0a22')-c)*(vein*.55)[:, None]
    # Gums are paler where they are stretched over the teeth.
    for spec in UPPER+LOWER:
        r, d, n, l, w = spec
        k = np.exp(-(np.linalg.norm(v-r-d*.01, axis=1)/(w*1.7))**4)
        c = c+(rgb('#8a3a48')-c)*(k*.45)[:, None]
    # It gets darker toward the gullet.
    if kind == 'upper':
        c = c*(.30+.70*soft(-.55, .75, v[:, 2]))[:, None]
    h.tone = np.clip(c, 0, 1)
    h.extra['rough'] = np.clip(.30+.12*grain, .12, .7)
    return h


# ---------------------------------------------------------------- hands

def claw(path, r, fine):
    h = swept(smooth_path(path, 40 if fine else 9), r*(1-np.linspace(0, 1, 41 if fine else 10)**1.6)+.002, 40 if fine else 9, .80)
    if fine:
        a, o = h.extra['along'], h.extra['round']
        grooves = np.sin(o*tau*13+np.sin(a*7)*.5)*(1-a)
        h.push(r*(.035*grooves+.09*noise(h.v, .09, 3, .5, 81)-.05*np.exp(-((np.abs(np.sin(a*15))-.0)/.10)**2)*(1-a)))
        c = mix('#b9a88a', '#15100f', soft(.12, .75, a+.10*noise(h.v, .1, 2, .5, 82)))
        h.tone = c*(1-.22*np.clip(-grooves, 0, 1))[:, None]
        h.extra['fire'] = np.zeros(len(h.v))
    return h


def bones(parts, passes, brand=False):
    """Rock on top, living flesh underneath, joined into one fine surface and one light one."""
    rock, meat, nails = parts
    rock, meat = rock.hide(6), meat.hide()
    rock.smooth(2); meat.smooth(2)
    crust_finish(rock, passes, False, .34)
    v = meat.v
    meat.push(.0045*ridges(v*np.array([.55, 1., 1.6]), .05, 3, .5, 90)+.004*noise(v, .05, 2, .5, 91))
    for _ in range(passes):
        meat.split()
    grain, tall = noise(meat.v, .02, 3, .6, 92), meat.height(8)
    c = mix('#1c0a10', '#40131a', .5+.6*noise(meat.v, .12, 2, .5, 93))
    c = c+(rgb('#7a3238')-c)*(np.clip(tall/.003, 0, 1)*.5)[:, None]
    c = c*(1-.6*np.clip(-tall/.003, 0, 1))[:, None]
    fire = np.zeros(len(meat.v))
    if brand:
        # A burning crescent, branded into the palm.
        x, z = meat.v[:, 0], meat.v[:, 2]+.03
        moon = np.maximum(np.hypot(x, z)-.185, .150-np.hypot(x-.062, z-.045))+.010*noise(meat.v, .03, 2, .5, 97)
        under = soft(-.03, -.09, meat.v[:, 1])
        fire = under*np.clip(1.1*np.exp(-(np.maximum(moon, 0)/.010)**2)*soft(.012, -.012, moon)+.25*np.exp(-(np.abs(moon)/.02)**2), 0, 1)
        c = c*(1-.75*under*np.exp(-(np.abs(moon)/.035)**2))[:, None]
        meat.push(-.012*under*soft(.012, -.012, moon))
    meat.tone, meat.extra['fire'] = c, fire
    rock.extra = {'fire': rock.extra['fire']}
    fine = rock+meat
    light = lighten(rock, 700)+lighten(meat, 420)
    for path, r in nails:
        q = claw(path, r, True); q.extra = {'fire': q.extra['fire']}
        fine, light = fine+q, light+claw(path, r, False)
    return fine, light


def finger_first(step):
    """From the knuckle to the middle joint, .35 long."""
    rock = Clay((-.2, -.2, -.2), (.2, .22, .5), step)
    rock.egg((0, .030, 0), (.125, .105, .125)).block((0, .045, .115), (.098, .066, .058), turned(x=-.10), .03, k=.02).block((.004, .040, .235), (.090, .060, .052), turned(x=.06, z=.06), .03, k=.012)
    rock.field(lambda x, y, z: -(y+.030+.018*np.sin(z*40)), k=.01, op=KEEP)
    for z in (.052, .178, .296):
        rock.block((0, .10, z), (.2, .075, .0065), turned(x=.12), k=.006, op=CUT)
    meat = Clay((-.2, -.2, -.2), (.2, .22, .5), step).rope([(0, -.008, 0), (0, .004, .17), (0, 0, .35)], [.098, .078, .076])
    for z in (.075, .235, .275):
        meat.rope([(-.09, -.02, z), (0, -.098, z+.008), (.09, -.02, z)], .009, k=.02, n=10, op=CUT)
    return rock, meat, ()


def finger_second(step):
    """The last joint and the claw. The claw starts at .25."""
    rock = Clay((-.2, -.2, -.2), (.2, .22, .45), step)
    rock.egg((0, .022, 0), (.104, .092, .104)).block((0, .034, .100), (.080, .056, .054), turned(x=-.06), .03, k=.012).block((0, .030, .205), (.070, .050, .050), turned(x=.10), .03, k=.01)
    rock.field(lambda x, y, z: -(y+.026+.014*np.sin(z*46+1)), k=.01, op=KEEP)
    for z in (.046, .152):
        rock.block((0, .10, z), (.2, .075, .006), turned(x=.12), k=.006, op=CUT)
    meat = Clay((-.2, -.2, -.2), (.2, .22, .45), step).rope([(0, -.006, 0), (0, 0, .13), (0, .006, .25)], [.084, .066, .056])
    for z in (.060, .165):
        meat.rope([(-.08, -.02, z), (0, -.086, z+.008), (.08, -.02, z)], .008, k=.02, n=10, op=CUT)
    return rock, meat, ([((0, .010, .205), (0, .065, .34), (0, .070, .47), (0, -.010, .60), (0, -.165, .69)), .072],)


def palm(step):
    """The back of the right hand: a plate of moon crust over a fist of flesh."""
    rock = Clay((-.62, -.34, -.62), (.62, .46, .56), step)
    rock.egg((0, .02, -.05), (.47, .20, .42))
    for x, z in ((-.30, .22), (-.105, .30), (.105, .30), (.30, .21)):
        rock.egg((x, .085, z), (.115, .105, .13), k=.05)
        rock.rope([(x, .10, z), (x*.75, .17, z-.22), (x*.5, .14, -.34)], [.055, .050, .04], k=.07, n=8)
    rock.field(lambda x, y, z: -(y+.045+.03*np.sin(x*17)+.02*np.sin(z*23+x*9)), k=.012, op=KEEP)
    # A few splinters stand up on the back of the hand.
    for x, z, l, lean in ((-.24, -.16, .17, -.5), (.02, -.08, .24, .05), (.25, -.18, .15, .5), (.14, .10, .11, .3)):
        m = turned(x=-.5, y=x, z=-lean)
        rock.block((x, .19+l*.35, z), (.050, l*.62, .035), m, .006, k=.02)
        rock.block((x+.06, .22+l, z), (.09, l*.5, .2), turned(z=.55-lean), op=CUT)
    meat = Clay((-.62, -.34, -.62), (.62, .46, .56), step)
    meat.egg((0, -.045, -.05), (.44, .175, .41))
    for x, z in ((-.30, .22), (-.105, .30), (.105, .30), (.30, .21)):
        meat.rope([(x, -.03, z+.02), (x*.6, -.07, -.10)], [.098, .10], k=.06)
    # The ball of the thumb, the heel of the hand, and the lines between them.
    meat.egg((-.25, -.14, -.10), (.17, .10, .22), turned(y=.5), k=.05).egg((.24, -.15, -.12), (.15, .09, .22), turned(y=-.2), k=.05).egg((0, -.15, .16), (.34, .075, .09), k=.05)
    for line in ([(-.36, -.20, .10), (-.12, -.215, .06), (.06, -.215, -.10), (.04, -.20, -.32)], [(-.30, -.19, .10), (0, -.21, .06), (.34, -.19, .02)], [(-.16, -.20, .24), (.10, -.215, .21), (.36, -.18, .10)]):
        meat.rope(line, [.008, .016, .014, .008][:len(line)], k=.03, n=20, op=CUT)
    return rock, meat, ()


FINGERS = {'0': (-.30, .02, .26, .30, .25), '1': (-.105, .02, .335, .36, .30), '2': (.105, .02, .335, .35, .29), '3': (.30, .02, .25, .28, .23), 'T': (-.36, -.03, -.06, .28, .24)}


def hands(fig, passes, step):
    pieces = {k: bones(fn(step*(1.6 if k == 'palm' else 1.)), passes, k == 'palm') for k, fn in (('palm', palm), ('A', finger_first), ('B', finger_second))}
    where = {'palm': [], 'A': [], 'B': []}
    for side in (-1, 1):
        n = 'L' if side < 0 else 'R'
        root = fig.node('Hand'+n, (side*2.05, -1.25, 1.45))
        where['palm'].append((root, lambda v, side=side: v*np.array([side, 1., 1.]), side < 0))
        for name, (x, y, z, a, b) in FINGERS.items():
            yaw = side*(x*.42) if name != 'T' else -side*.98
            wide = 1. if name != 'T' else 1.08
            first = fig.node('F%s%sA' % (n, name), (side*x, y, z), root)
            second = fig.node('F%s%sB' % (n, name), (a*sin(yaw), 0, a*cos(yaw)), first)
            def lay(v, k, yaw=yaw, side=side, wide=wide):
                q = v*np.array([side*wide, wide, k])
                return np.c_[q[:, 0]*cos(yaw)+q[:, 2]*sin(yaw), q[:, 1], -q[:, 0]*sin(yaw)+q[:, 2]*cos(yaw)]
            where['A'].append((first, lambda v, lay=lay, k=a/.35: lay(v, k), side < 0))
            where['B'].append((second, lambda v, lay=lay, k=b/.25: lay(v, k), side < 0))
    for k, (fine, light) in pieces.items():
        node, fn, flip = where[k][0]
        fig.put(node, fine, light, 'Claw', 1.15, reach=.02, first=(fn, flip), copies=where[k][1:])


def cuffs(fig):
    """What it was once chained by."""
    out = []
    for side in (-1, 1):
        old = lambda v: mix('#5a3820', '#f0b048', .4+.5*np.sin(v[:, 0]*8+v[:, 2]*6))
        cuff = lathe('Gilt', [(.29, -.10), (.33, -.09), (.35, 0), (.33, .09), (.29, .10)], old, 40, cap=False).turn(x=pi/2).size(1.1, .72, 1).move(0, 0, -.42)
        for k in range(8):
            a = tau*k/8
            cuff += spike('Gilt', .20, .055, .05, '#f0b048', 0., 6, 1.).turn(z=a-pi/2).move(.36*cos(a), .24*sin(a), -.42)
        for k in range(3):
            cuff += ring('Iron', .085, .024, '#5a5f78', 14, 6).size(1, 1, 1.4).turn(x=pi/2, y=.9*k+.4).move(side*.10, -.30-.17*k, -.44)
        out.append(('Hand'+('L' if side < 0 else 'R'), cuff))
    return out


# ---------------------------------------------------------------- crown

def crown(fig):
    """Rays torn off suns, hammered into a crown. Three small suns still burn in it."""
    dark, gold = '#5a3820', '#f0b048'
    dice = random.Random(41)
    fig.node('Crown', (0, 0, -.34))
    band = ring('Gilt', 1.70, .075, lambda v: mix(dark, gold, .35+.45*np.sin(v[:, 0]*5+v[:, 1]*4)), 96, 9).turn(x=pi/2)+ring('Gilt', 1.84, .030, gold, 96, 6).turn(x=pi/2)
    for i in range(48):
        a = tau*i/48
        band += ball('Gilt', .035, .035, .035, gold, 8, 5).move(1.77*cos(a), 1.77*sin(a), .03)
    n = 22
    for i in range(n):
        a = tau*i/n+pi/2
        long = i % 2 == 0
        length = (.98 if long else .60)*dice.uniform(.88, 1.10)
        s = spike('Gilt', length, .20 if long else .14, .11, '#ffffff', 0. if long else .06, 10, 1.)
        if i in (3, 8, 13, 18):
            # Snapped off, with a jagged end.
            k = length*.52
            s = s.bend(lambda v, k=k: np.c_[v[:, 0], np.where(v[:, 1] > k, k+.10*np.sin(v[:, 0]*60+1.), v[:, 1]), np.where(v[:, 1] > k, v[:, 2]*.6, v[:, 2])])
        s = s.turn(x=dice.uniform(-.10, .06), z=a-pi/2+dice.uniform(-.05, .05)).move(1.76*cos(a), 1.76*sin(a), .0)
        band += s.tint(lambda v, c, length=length: mix(dark, gold, ease(1.74, 1.74+length*.75, np.hypot(v[:, 0], v[:, 1]))))
    out = []
    for i, a in enumerate((pi/2+.86, pi/2, pi/2-.86)):
        name = fig.node('Sun%d' % i, (1.97*cos(a), 1.97*sin(a), .15), 'Crown')
        s = ball('Glow', .150, .150, .150, '#ffe7a0', 24, 14)
        for k in range(12):
            s += spike('Glow', .13 if k % 2 == 0 else .085, .045, .03, '#ff9a2a', 0. if k % 2 == 0 else .014, 5, 1.).move(0, .135, 0).turn(z=tau*k/12)
        out.append((name, s))
        for k in range(4):
            w = tau*k/4+pi/4
            band += tube('Gilt', smooth_path([(.05*cos(w), .05*sin(w), -.18), (.20*cos(w), .20*sin(w), -.08), (.17*cos(w), .17*sin(w), .10), (.08*cos(w), .08*sin(w), .16)], 8), np.linspace(.034, .008, 9), gold, 7).move(1.97*cos(a), 1.97*sin(a), .15)
    return [('Crown', gathered(band))]+[(k, gathered(s)) for k, s in out]


def gathered(shape):
    """One mesh per finish."""
    kinds = {}
    for finish, v, f, c, soft_ in shape.parts:
        kinds.setdefault(finish, []).append((v, f, c))
    out = Shape()
    for finish, chunks in kinds.items():
        faces, base = [], 0
        for v, f, _ in chunks:
            faces += [tuple(i+base for i in q) for q in f]; base += len(v)
        out.parts.append((finish, np.concatenate([v for v, *_ in chunks]), faces, np.concatenate([c for *_, c in chunks]), True))
    return out


# ---------------------------------------------------------------- put together

if __name__ == '__main__':
    fig = Figure('Umbra', 1024 if DRAFT else 2048)
    fig.node('Jaw', HINGE)
    for name, e in EYES.items():
        # Just behind the crust. umbra.gd lights a fire there.
        q = on(e[0], e[1]); n = q/E**2
        fig.node(name, q-n/np.linalg.norm(n)*(.15 if e[2] > .4 else .10))
    fine = 0 if DRAFT else 1
    crust, meat, jaw, gum, lick, cords = upper_crust().hide(), upper_flesh().hide(), lower_crust().hide(), lower_flesh().hide(), tongue().hide(), strings()
    for h in (crust, meat, jaw, gum, lick):
        h.smooth(2)
    fig.say('clay', [len(h.f)//1000 for h in (crust, meat, jaw, gum, lick)])
    up, lo = (whole([tooth(t, 40, 36, True) for t in row]) for row in (UPPER, LOWER))
    up_light, lo_light = (whole([tooth(t, 9, 8, False) for t in row]) for row in (UPPER, LOWER))
    # How much light gets in with the mouth open, and with it shut.
    fixed, loose = [crust, meat, up], [jaw, gum, lick, lo]
    for key, a in (('open', OPEN), ('shut', SHUT)):
        slack = cords.extra['slack'][:, None]
        hung = cords.moved(lambda v: v+(swing(swing(v, -OPEN), a)-v)*slack)
        group = fixed+[h.moved(lambda v: swing(v, a)) for h in loose]+[hung]
        for h, value in zip(fixed+loose+[cords], shaded(group, .75, 16 if DRAFT else 28, 5)):
            h.extra[key] = value
    fig.say('shade')
    light = [lighten(crust, 13000), lighten(meat, 6000), up_light, lighten(jaw, 7000), lighten(gum, 3600), lighten(lick, 900), lo_light]
    cords_light = lighten(cords, 1700)
    # Faces that nobody can ever see get no texture.
    poses = []
    for a in (0., SHUT, .45, OPEN):
        poses.append([(h.v if i < 3 else swing(h.v, a), h.f) for i, h in enumerate(light)])
    for h, k in zip(range(len(light)), seen(poses)):
        light[h] = light[h].pick(k)
    fig.say('seen', [len(h.f) for h in light])
    crust_finish(crust, fine); crust_finish(jaw, fine)
    flesh_finish(meat, fine, 'upper'); flesh_finish(gum, fine, 'lower'); flesh_finish(lick, fine, 'tongue'); flesh_finish(cords, fine, 'cord')
    fig.say('surface', [len(h.f)//1000 for h in (crust, meat, jaw, gum, lick)])
    fig.put('Umbra', crust, light[0], 'Crust', reach=.05)
    fig.put('Umbra', meat, light[1], 'Flesh', .80, reach=.04)
    fig.put('Umbra', up, light[2], 'Teeth', 1.25, reach=.012)
    fig.put('Jaw', jaw, light[3], 'Crust', .95, reach=.05, at=HINGE)
    fig.put('Jaw', gum, light[4], 'Flesh', .85, reach=.04, at=HINGE)
    fig.put('Jaw', lick, light[5], 'Flesh', .85, reach=.03, at=HINGE)
    fig.put('Jaw', lo, light[6], 'Teeth', 1.25, reach=.012, at=HINGE)
    # `slack` says how far along its string a point is. The shader stretches it with the jaw.
    fig.put('Umbra', cords, cords_light, 'Cords', .70, reach=.02, vertex=lambda v: np.c_[slack_of(v), np.ones((len(v), 3))])
    hands(fig, fine, .010 if DRAFT else .0060)
    for p in fig.parts:
        h = p['high']
        for key in ('open', 'shut'):
            if key not in h.extra:
                h.extra[key] = shaded([h], .12, 24, 4)[0]
        h.extra.setdefault('fire', np.zeros(len(h.v)))
    fig.say('hands')
    fig.unwrap(5); fig.bake(); fig.save_maps()
    fig.write('umbra.glb', crown(fig)+cuffs(fig))
