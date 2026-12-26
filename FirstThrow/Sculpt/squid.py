# The lantern squid: something from very deep down. Wrinkled hood, torn fins, eight arms with suckers and hooks,
# and a lamp that it holds up to see who is there. evil_face.gd adds the lids and the mouth.
import sys
from kit import *
from clay import *

DRAFT = '--draft' in sys.argv
STEP = .012 if DRAFT else .0060
rng = np.random.default_rng(23)
EYE = (.222, -.027, .509)
SHELL, CORE = np.array([.48, .346, .323]), np.array([0, -.052, .241])   # the face, as evil_face.gd knows it


def soft(a, b, x):
    k = np.clip((x-a)/(b-a), 0, 1)
    return k*k*(3-2*k)


def warp(p, amount, size, seed):
    return p+amount*np.stack([noise(p, size, 2, .5, seed+i*7) for i in range(3)], 1)


def thorn(c, at, way, length, r, bend=(0, 0, 0), k=.02):
    at, way = np.array(at, float), np.array(way, float); way /= np.linalg.norm(way)
    t = np.linspace(0, 1, 7)
    c.rope(at+np.outer(t*length, way)+np.outer(t*t*length, bend), r*(1-t)**.8+.002, k=k)


# ---------------------------------------------------------------- hood and face

def hood():
    c = Clay((-.72, -.56, -.68), (.72, 1.06, .72), STEP)
    c.rope([(0, -.06, -.02), (0, .22, -.03), (.01, .50, -.06), (.03, .74, -.10), (.07, .92, -.17)], [.44, .50, .385, .20, .035], k=.06, n=26)
    c.egg(CORE, SHELL, k=.05)
    for s in (-1, 1):
        # Loose folds of skin run back from the eyes and hang down at the sides.
        for i, (y, l) in enumerate(((.215, .80), (.345, .95), (.50, .62))):
            r = .50-.30*max(0, y-.25)
            c.rope([(s*.06, y+.05, r*1.0), (s*r*.62, y-.01, r*.80), (s*r*.99, y-.06, r*.18), (s*r*1.0, y-.03, -.25)], [.010, .024*l, .030*l, .012], k=.055, n=20)
        c.egg((s*.222, -.027, .515), (.184, .180, .18), k=.03, op=CUT)
        # The brow: thick, folded, low in the middle.
        c.rope([(s*.02, .045, .595), (s*.13, .115, .625), (s*.28, .195, .560), (s*.42, .245, .420), (s*.52, .24, .24)], [.030, .054, .062, .052, .024], k=.03, n=24)
        c.rope([(s*.04, .135, .570), (s*.17, .215, .575), (s*.33, .285, .470)], [.012, .030, .018], k=.03, n=14)
        c.rope([(s*.07, -.135, .590), (s*.20, -.205, .575), (s*.36, -.17, .46), (s*.45, -.06, .34)], [.010, .024, .028, .012], k=.03, n=16)
        # Gills.
        for i in range(3):
            c.rope([(s*(.47+.012*i), -.02-.02*i, .20-.10*i), (s*(.50+.010*i), -.14, .16-.10*i), (s*(.45+.010*i), -.27, .13-.09*i)], [.004, .018, .004], k=.022, n=12, op=CUT)
        for x, y, z, l in ((.31, .245, .52, .075), (.42, .285, .395, .095), (.17, .175, .61, .055), (.49, .27, .25, .070)):
            thorn(c, (s*x, y, z), (s*.4, 1, .25), l, .022, (s*.2, 0, -.3), .018)
    # Warts and horns up the ridge of the hood.
    for i, (y, z, l) in enumerate(((.30, .485, .070), (.42, .43, .085), (.54, .345, .080), (.655, .22, .070), (.76, .09, .055))):
        thorn(c, (.004*i, y, z), (0, .75, .8), l, .030-.003*i, (0, .3, -.3), .025)
    for i in range(46):
        a, y = rng.uniform(-2.2, 2.2), rng.uniform(.10, .78)
        r = np.interp(y, [0, .22, .5, .74, .92], [.47, .50, .385, .20, .04])
        q = rng.uniform(.010, .026)
        c.egg((r*sin(a), y, -.03-.10*max(0, y-.3)+r*cos(a)*.98), q, k=.016)
    # A torn collar where the arms begin.
    for i in range(30):
        a = tau*i/30+rng.uniform(-.05, .05)
        l = rng.uniform(.07, .15)
        c.rope([(.36*cos(a), -.27, .36*sin(a)), (.43*cos(a), -.33, .43*sin(a)), ((.42+l*.35)*cos(a+.05), -.33-l, (.42+l*.35)*sin(a+.05))], [.050, .040, .006], k=.022, n=8)
    c.egg((0, -.35, 0), (.36, .13, .36), k=.05)
    # Keep the skin around the mouth on the plain ellipsoid.
    return c


# ---------------------------------------------------------------- arms: the same one, eight times

def sucker(c, p, n, r, k=.006):
    n = np.array(n, float); n /= np.linalg.norm(n)
    m = facing(n, (0, 0, 1) if abs(n[2]) < .8 else (1, 0, 0))
    c.egg(p, (r, r, r*.62), m, k=.008)
    c.egg(np.array(p)+n*r*.62, (r*.62, r*.62, r*.52), m, k=k, op=CUT)


def upper_arm():
    c = Clay((-.16, -.60, -.16), (.32, .12, .16), STEP)
    path = [(-.02, .05, 0), (.04, -.10, 0), (.098, -.25, 0), (.161, -.48, 0)]
    c.rope(path, [.105, .108, .090, .068], n=20)
    p = smooth_path(path, 20)
    for i in range(4, 20, 2):
        r = .030-.0009*i
        for z in (-1, 1):
            w = np.array([-.80, -.18, z*.62]); w /= np.linalg.norm(w)
            sucker(c, p[i]+w*(.108-.0019*i)*.93, w, r)
    for i in range(3, 19, 3):
        c.rope([p[i]+np.array([.05, .02, -.075]), p[i]+np.array([.098-.0018*i, .004, 0]), p[i]+np.array([.05, .02, .075])], .006, k=.014, n=8, op=CUT)
    return c


def lower_arm():
    c = Clay((-.14, -.36, -.13), (.50, .14, .13), STEP)
    path = [(0, 0, 0), (.075, -.14, 0), (.195, -.215, 0), (.315, -.165, 0), (.345, -.060, 0), (.285, .000, 0), (.235, -.045, 0)]
    c.rope(path, [.072, .062, .049, .037, .026, .017, .006], n=34)
    c.egg((0, 0, 0), .073, k=.01)
    p = smooth_path(path, 34); _, t, _, _ = frames(p, False)
    for i in range(3, 31, 2):
        rad = np.interp(i, [0, 6, 12, 17, 23, 28, 34], [.072, .062, .049, .037, .026, .017, .006])
        side = np.array([t[i][1], -t[i][0], 0]); side = -side if np.dot(side, [-.4, .9, 0]) < 0 and i < 22 else side
        inner = np.array([-t[i][1], t[i][0], 0])
        for z in (-1, 1):
            w = inner+np.array([0, 0, z*.70]); w /= np.linalg.norm(w)
            if i < 25:
                sucker(c, p[i]+w*rad*.92, w, rad*.36, .004)
        if i % 4 == 3 and i < 28:
            thorn(c, p[i]+inner*rad*.9, inner+t[i]*.5, rad*1.05+.012, rad*.26, t[i]*.6, .006)
    return c


# ---------------------------------------------------------------- fins

RAYS = ((1.42, .52), (1.02, .64), (.60, .66), (.17, .56), (-.28, .40))


def fin():
    """Five spines with torn skin between them, spread to the right."""
    c = Clay((-.14, -.30, -.16), (.72, .72, .10), STEP*.8)
    x, y = np.meshgrid(c.low[0]+np.arange(c.size[0])*c.step, c.low[1]+np.arange(c.size[1])*c.step, indexing='ij')
    a, r = np.arctan2(y, x+1e-9), np.hypot(x, y)
    ang, tip = np.array([q for q, _ in RAYS])[::-1], np.array([q for _, q in RAYS])[::-1]
    reach = np.zeros_like(r); near = np.full_like(r, 9.)
    for i in range(len(ang)-1):
        t = np.clip((a-ang[i])/(ang[i+1]-ang[i]), 0, 1)
        edge = (tip[i]*(1-t)+tip[i+1]*t)*(1-.34*np.sin(pi*t)**.75)*(1-.10*np.abs(np.sin(t*9+i*2.3))**4-.16*np.exp(-((t-.35-.1*i)/.05)**2))
        reach = np.where((a >= ang[i]) & (a <= ang[i+1]), edge, reach)
    out = np.where((a > ang[0]) & (a < ang[-1]), r-reach, np.maximum(r-.10, 0)+.01)
    hole = np.min([np.hypot(x-hx, (y-hy)*1.3)-hr for hx, hy, hr in ((.36, .30, .026), (.42, .06, .022), (.24, .42, .018))], 0)
    out = np.maximum(out, -hole)
    z0 = -.05*np.sin(a*8.6)*np.clip(r/.4, 0, 1)-.10*r*r
    thick = .0065+.010*np.clip(1-r/.3, 0, 1)
    c.field(lambda X, Y, Z: np.maximum(np.abs(Z-z0[:, :, None])-thick[:, :, None], out[:, :, None]*.8))
    for q, l in RAYS:
        t = np.linspace(0, 1, 9)
        p = np.c_[t*l*1.05*cos(q), t*l*1.05*sin(q), -.10*(t*l)**2-.05*np.sin(q*8.6)*np.clip(t*l/.4, 0, 1)]
        c.rope(p, .030*(1-t)**.7+.003, k=.014, n=18)
    c.egg((0, .02, -.01), (.13, .15, .09), k=.05)
    return c


# ---------------------------------------------------------------- the lamp

def stalk():
    c = Clay((-.24, -.24, -.12), (.24, .44, .78), STEP*.9)
    c.rope([(0, -.04, 0), (.02, .13, .06), (.035, .27, .20), (.02, .30, .36), (0, .22, .49), (0, .15, .54)], [.052, .036, .027, .025, .032, .046], k=.02, n=30)
    p = smooth_path([(0, -.04, 0), (.02, .13, .06), (.035, .27, .20), (.02, .30, .36), (0, .22, .49), (0, .15, .54)], 30)
    for i in range(3, 27, 3):
        thorn(c, p[i]+np.array([0, .02, 0]), (.25*(-1)**i, 1, -.2), .045, .013, (0, 0, -.3), .010)
    # Six bony fingers close around the light.
    for i in range(6):
        a = tau*i/6+.26
        q = [(.03*cos(a), .165, .54+.03*sin(a)), (.115*cos(a), .115, .54+.115*sin(a)), (.158*cos(a), .01, .54+.158*sin(a)), (.128*cos(a), -.10, .54+.128*sin(a)), (.070*cos(a), -.150, .54+.070*sin(a))]
        c.rope(q, [.030, .024, .018, .013, .002], k=.012, n=18)
        c.egg(q[2], .024, k=.010)
    return c


def bulb():
    return Clay((-.17, -.16, .38), (.17, .18, .70), STEP).egg((0, .01, .54), (.122, .130, .122))


# ---------------------------------------------------------------- the fine surface

def finish(h, passes, kind):
    for _ in range(passes):
        h.split()
    v = h.v
    if kind == 'hood':
        lip = np.sqrt((v[:, 0]/.30)**2+((v[:, 1]+.215)/.125)**2)
        calm = np.where(v[:, 2] > .25, soft(.85, 1.35, lip), 1.)
    else:
        lip, calm = np.full(len(v), 9.), np.ones(len(v))
    fold = ridges(v*np.array([1., 2.1, 1.]), .22, 3, .5, 41)
    f1, _, name, _ = cells(v, .046, 42, .95)
    spot = soft(.021, .012, f1)*(name > .35)
    f1b, _, _, _ = cells(v, .017, 43, .9)
    if kind == 'fin':
        a, r = np.arctan2(v[:, 1], v[:, 0]), np.hypot(v[:, 0], v[:, 1])
        h.push(.0024*noise(np.c_[a*10, r*1.5, a*0], .06, 3, .6, 44)+.0020*np.sin(r*95+3*noise(v, .1, 2, .5, 45)))
    else:
        h.push(calm*(.0085*fold+.0022*np.exp(-(f1b/.006)**2)+.0045*noise(v, .05, 3, .55, 46)))
    tall, wide = h.height(8), h.height(40)
    n = h.normal()
    # Ink blue above, violet in the middle, raw pink underneath.
    up = np.clip(.5+.45*n[:, 1]+(.55*(v[:, 1]-.15) if kind == 'hood' else 0), 0, 1)
    c = mix('#4a1454', '#181042', soft(.15, .9, up+.18*noise(v, .3, 3, .5, 47)))
    c = c+(rgb('#6a34a4')-c)*(np.clip(wide/.032, 0, 1)*.50)[:, None]
    c = c+(rgb('#b276dc')-c)*(np.clip(tall/.0062, 0, 1)**1.5*.38)[:, None]
    c = c+(rgb('#0b0724')-c)*(np.clip(-wide/.020, 0, 1)*.82)[:, None]
    c = c+(rgb('#100a30')-c)*(spot*.60)[:, None]
    c = c+(rgb('#a24ad0')-c)*(np.exp(-(f1/.0055)**2)*(name > .35)*.55)[:, None]
    fire = np.zeros(len(v))
    if kind == 'hood':
        for s in (-1, 1):
            d = np.sqrt(((v[:, 0]-s*EYE[0])/.225)**2+((v[:, 1]-EYE[1])/.215)**2)
            c = c*(1-.78*soft(1.12, .72, d)*(v[:, 2] > .2))[:, None]
        c = c+(rgb('#241046')-c)*(.55*soft(1.35, .75, lip)*(v[:, 2] > .3))[:, None]
        # Lights along the folds, like a ship at night.
        for s in (-1, 1):
            for i in range(9):
                t = i/8
                y = .30+.44*t; r = np.interp(y, [.22, .5, .74, .92], [.50, .385, .20, .04])
                a = s*(1.25-.55*t)
                p = np.array([r*sin(a), y, -.03-.10*max(0, y-.3)+r*cos(a)])
                p = v[np.argmin(((v-p)**2).sum(1))]
                g = np.linalg.norm(v-p, axis=1)/(.017-.006*t)
                fire = np.maximum(fire, soft(1.1, .75, g)); c = c*(1-.7*soft(2., 1.1, g)*(g > 1))[:, None]
        torn = soft(-.36, -.46, v[:, 1])*soft(.36, .40, np.hypot(v[:, 0], v[:, 2]))
        c = c+(rgb('#b03a86')-c)*(torn*.6)[:, None]
    if kind in ('upper', 'lower'):
        if kind == 'upper':
            path = smooth_path([(-.02, .05, 0), (.04, -.10, 0), (.098, -.25, 0), (.161, -.48, 0)], 20)
            i = np.argmin(((v[:, None]-path[None])**2).sum(2), 1); q = v-path[i]
            under = soft(.020, .060, -q[:, 0])
        else:
            path = smooth_path([(0, 0, 0), (.075, -.14, 0), (.195, -.215, 0), (.315, -.165, 0), (.345, -.060, 0), (.285, .000, 0), (.235, -.045, 0)], 34)
            _, t, _, _ = frames(path, False)
            i = np.argmin(((v[:, None]-path[None])**2).sum(2), 1); q = v-path[i]
            under = soft(.004, .024, q[:, 0]*-t[i][:, 1]+q[:, 1]*t[i][:, 0])*soft(1., 11., i+6*noise(v, .05, 2, .5, 55))
        pink = mix('#7c2a66', '#f0b4c8', .45+.5*np.clip(tall/.004, -1, 1)+.35*np.clip(wide/.012, -1, 1))
        c = c+(np.clip(pink, 0, 1)-c)*(under*.92)[:, None]
        if kind == 'lower':
            end = np.linalg.norm(v-np.array([.250, -.030, 0]), axis=1)
            fire = np.maximum(fire, .85*soft(.050, .014, end))
    if kind == 'fin':
        ray = np.min([np.abs(np.sin(a-q))*r for q, _ in RAYS], 0)
        skin = soft(.010, .030, ray)
        c = c+(mix('#b0309a', '#3c1a72', soft(.12, .60, r+.06*noise(v, .1, 2, .5, 48)))-c)*(skin*.85)[:, None]
        c = c+(rgb('#12092e')-c)*((1-skin)*.55)[:, None]
        vein = np.exp(-(np.abs(noise(np.c_[a*5, r, a*0], .13, 2, .5, 49))/.035)**2)*skin
        c = c+(rgb('#5a0f52')-c)*(vein*.65)[:, None]
    if kind == 'stalk':
        c = c+(rgb('#c8a86a')-c)*(soft(.44, .54, v[:, 2])*soft(.13, .02, v[:, 1])*.75)[:, None]
    h.tone = np.clip(c, 0, 1); h.extra = {'fire': np.clip(fire, 0, 1)}
    return h


def finish_bulb(h, passes):
    for _ in range(passes):
        h.split()
    v = h.v-np.array([0, .01, .54])
    vein = np.exp(-(np.abs(noise(warp(v, .03, .1, 51), .075, 2, .5, 52))/.045)**2)
    h.push(.003*vein+.0015*noise(v, .03, 2, .5, 53))
    c = mix('#ffcf6a', '#fff3b8', .5+.5*noise(v, .08, 2, .5, 54))
    h.tone = np.clip(c*(1-.65*vein)[:, None], 0, 1); h.extra = {'fire': np.clip(.80-.62*vein, 0, 1)}
    return h


# ---------------------------------------------------------------- put together

def parts(fine):
    out = {}
    for key, clay, faces in (('hood', hood(), 9500), ('upper', upper_arm(), 1500), ('lower', lower_arm(), 1700), ('fin', fin(), 1500), ('stalk', stalk(), 2000), ('bulb', bulb(), 420)):
        h = clay.hide(); h.smooth(1)
        light = lighten(h, faces)
        out[key] = [finish_bulb(h, fine) if key == 'bulb' else finish(h, fine, key), light]
    return out


def around(i):
    a = tau*i/8
    return lambda v: np.c_[v[:, 0]*cos(a)-v[:, 2]*sin(a), v[:, 1], v[:, 0]*sin(a)+v[:, 2]*cos(a)]


def mirror(v):
    return v*np.array([-1., 1., 1.])


if __name__ == '__main__':
    fig = Figure('Squid', 1024)
    p = parts(0 if DRAFT else 1)
    fig.say('sculpted', {k: len(h.f)//1000 for k, (h, _) in p.items()})
    for k, reach in (('hood', .40), ('upper', .14), ('lower', .12), ('fin', .10), ('stalk', .14)):
        h = p[k][0]; h.extra['open'] = h.extra['shut'] = shaded([h], reach, 20, 4)[0]
    p['bulb'][0].extra['open'] = p['bulb'][0].extra['shut'] = np.ones(len(p['bulb'][0].v))
    fig.say('shade')
    keep = seen([[(p['hood'][1].v, p['hood'][1].f)]], wide=1.35, tall=.8)
    fig.node('SquidBody')
    fig.put('SquidBody', p['hood'][0], p['hood'][1].pick(keep[0]), 'Skin', 1.15, reach=.014)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Orb'+n, (s*EYE[0], EYE[1], EYE[2])); fig.node('Fin'+n, (s*.31, .17, -.05))
    fig.put('FinR', *p['fin'], 'Fin', .75, reach=.010, copies=[('FinL', mirror, True)])
    for i in range(8):
        x, z = .26*cos(tau*i/8), .26*sin(tau*i/8)
        fig.node('Frill%d' % i, (x, -.32, z)); fig.node('Curl%d' % i, (.62*x, -.48, .61*z), 'Frill%d' % i)
    fig.put('Frill0', *p['upper'], 'Skin', 1., reach=.010, copies=[('Frill%d' % i, around(i), False) for i in range(1, 8)])
    fig.put('Curl0', *p['lower'], 'Skin', 1.05, reach=.008, copies=[('Curl%d' % i, around(i), False) for i in range(1, 8)])
    fig.node('Lure', (0, .82, -.12))
    fig.put('Lure', *p['stalk'], 'Skin', .9, reach=.008)
    fig.put('Lure', *p['bulb'], 'Lamp', .8, reach=.010)
    fig.unwrap(4); fig.bake(); fig.save_maps()
    fig.write('lantern_squid.glb')
