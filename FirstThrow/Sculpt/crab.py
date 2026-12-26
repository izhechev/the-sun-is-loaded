# The coral crab: an old shell with thorns along the rim, barnacles, and coral growing out of its back.
# evil_face.gd adds the lids and the mouth, so the front of the shell stays a plain ellipsoid around the mouth.
import sys
from kit import *
from clay import *

DRAFT = '--draft' in sys.argv
STEP = .013 if DRAFT else .0066
rng = np.random.default_rng(11)
EYE = (.25, .291, .447)


def soft(a, b, x):
    k = np.clip((x-a)/(b-a), 0, 1)
    return k*k*(3-2*k)


def warp(p, amount, size, seed):
    return p+amount*np.stack([noise(p, size, 2, .5, seed+i*7) for i in range(3)], 1)


def thorn(c, at, way, length, r, bend=(0, 0, 0), k=.02):
    at, way = np.array(at, float), np.array(way, float); way /= np.linalg.norm(way)
    t = np.linspace(0, 1, 7)
    c.rope(at+np.outer(t*length, way)+np.outer(t*t*length, bend), r*(1-t)**.8+.002, k=k)


# ---------------------------------------------------------------- the shell

def shell():
    c = Clay((-1.02, -.52, -.76), (1.02, .84, .80), STEP)
    # A wide back plate over a thick body. The rim hangs over the face like the brim of a helmet.
    c.egg((0, .07, -.05), (.78, .36, .54)).egg((0, -.06, .0), (.68, .37, .53), k=.05)
    c.egg((0, -.03, 0), (.70, .46, .575), k=.02)
    c.rope([(-.76, .06, -.10), (-.71, .13, .17), (-.56, .27, .37), (-.33, .425, .44), (0, .41, .47), (.33, .425, .44), (.56, .27, .37), (.71, .13, .17), (.76, .06, -.10)], [.05, .062, .060, .050, .036, .050, .060, .062, .05], k=.06, n=60)
    for s in (-1, 1):
        # Sockets, and a heavy ridge of shell that comes down over each eye.
        c.egg((s*.25, .291, .45), (.196, .190, .19), k=.03, op=CUT)
        c.rope([(s*.035, .335, .600), (s*.13, .395, .612), (s*.29, .480, .555), (s*.45, .535, .400), (s*.55, .545, .235)], [.034, .056, .064, .056, .030], k=.028, n=24)
        c.rope([(s*.07, .165, .560), (s*.22, .105, .555), (s*.40, .15, .46), (s*.49, .25, .36)], [.012, .026, .030, .014], k=.03, n=18)
        # Shoulders for the claws and the legs.
        c.egg((s*.55, .0, .06), (.16, .15, .16), k=.05)
        for j in range(3):
            c.egg((s*.53, -.13, .25-.22*j), (.115, .105, .105), k=.04)
        # Bosses along the back.
        for x, z, r in ((.17, .16, .075), (.40, .06, .090), (.22, -.18, .095), (.50, -.20, .070), (.08, -.34, .070)):
            y = .07+.36*sqrt(max(0, 1-(x/.78)**2-((z+.05)/.54)**2))
            c.egg((s*x, y-.01, z), (r, r*.62, r), k=.05)
    # Thorns: along the rim, over the eyes, and three between them.
    for s in (-1, 1):
        for x, y, z, w, l, r in ((.77, .08, -.12, (1, .25, -.15), .17, .050), (.75, .10, .06, (1, .30, .25), .20, .054), (.66, .17, .24, (.85, .35, .6), .17, .050), (.54, .26, .37, (.6, .45, .8), .13, .042), (.735, .08, -.30, (1, .2, -.6), .13, .044)):
            thorn(c, (s*x, y, z), (s*w[0], w[1], w[2]), l*rng.uniform(.9, 1.1), r, (0, .22, 0), .03)
        for x, y, z, l, r in ((.16, .440, .600, .085, .028), (.30, .525, .545, .13, .036), (.44, .580, .400, .20, .042), (.55, .575, .240, .15, .034)):
            thorn(c, (s*x, y, z), (s*(.2+x), 1., .30), l, r, (s*.10, 0, -.40), .02)
    thorn(c, (0, .40, .50), (0, .80, .60), .19, .040, (0, .3, -.35), .03)
    # The belly: broad plates with grooves between them, and a ridge down the middle.
    for y in (-.185, -.262, -.335):
        c.rope([(x, y-.03*(x/.6)**2+.012, .56*sqrt(max(.02, 1-(x/.70)**2-((y+.03)/.46)**2))+.004) for x in np.linspace(-.56, .56, 23)], .010, k=.022, op=CUT)
    for y in (-.215, -.292, -.365):
        for s in (-1, 1):
            c.rope([(s*.10, y, .555*sqrt(max(.02, 1-(.1/.70)**2-((y+.03)/.46)**2))+.002), (s*.35, y-.012, .56*sqrt(max(.02, 1-(.35/.70)**2-((y+.03)/.46)**2)))], [.018, .012], k=.03)
    return c


def crust(c):
    """Barnacles and a tube worm or two."""
    names = []
    for i, (x, z, r) in enumerate(((.30, .30, .060), (.375, .245, .040), (.245, .245, .034), (-.46, .10, .066), (-.53, .185, .042), (-.41, .195, .036), (.56, -.02, .050), (-.18, .02, .040), (-.60, -.05, .040))):
        y = .07+.36*sqrt(max(0, 1-(x/.78)**2-((z+.05)/.54)**2))
        n = np.array([x/.78**2, (y-.07)/.36**2, (z+.05)/.54**2]); n /= np.linalg.norm(n)
        p = np.array([x, y, z])
        m = facing(n, (0, 0, 1) if abs(n[1]) > .8 else (0, 1, 0))
        for a in np.linspace(0, tau, 8)[:-1]+i:
            q = p+r*.95*(m[0]*cos(a)+m[1]*sin(a))
            c.rope([q-n*.02, p+r*.50*(m[0]*cos(a)+m[1]*sin(a))+n*r*1.15], [r*.40, r*.17], k=.008)
        c.egg(p+n*r*1.05, (r*.42, r*.42, r*.80), m, k=.008, op=CUT)
        names.append((p, n, r))
    return names


def coral():
    """Two trees of coral, gnarled and hollow at the tips."""
    c = Clay((-.84, .16, -.44), (.84, 1.02, .22), STEP)
    for s in (-1, 1):
        dice = random.Random(3 if s < 0 else 8)
        def grow(p, way, l, r, depth):
            way = way/np.linalg.norm(way)
            t = np.linspace(0, 1, 7)
            side = np.array([dice.uniform(-.4, .4), .0, dice.uniform(-.3, .3)])
            path = p+np.outer(t*l, way)+np.outer(np.sin(t*pi)*l*.16, side)+np.outer(t*t*l*.22, [0, 1, 0])
            c.rope(path, r*(1-.32*t)*(1+.10*np.sin(t*21+depth)), k=.014)
            end = path[-1]
            c.egg(end, r*.86, k=.012); c.egg(end+way*r*.75, r*.40, k=.008, op=CUT)
            if depth:
                for q, spin in ((path[3], -1), (path[-2], 1), (path[4], dice.choice((-1, 1)))):
                    w = way+np.array([spin*dice.uniform(.55, 1.05), dice.uniform(.10, .5), dice.uniform(-.45, .45)])
                    grow(q, w, l*dice.uniform(.52, .74), r*.70, depth-1)
        grow(np.array([s*.31, .33, -.13]), np.array([s*.35, 1., -.10]), .27, .054, 2)
        grow(np.array([s*.46, .28, -.20]), np.array([s*.9, 1., -.2]), .15, .040, 1)
    return c


# ---------------------------------------------------------------- arms and legs

def pincer():
    """The right claw, from its shoulder. Heavy, with a saw along the edge it cuts with."""
    c = Clay((-.18, -.26, -.22), (.98, .92, .68), STEP)
    c.rope([(0, 0, 0), (.20, .0, .09), (.37, .03, .16)], [.125, .092, .105], k=.02, n=8)
    c.egg((.38, .035, .17), (.125, .115, .120), k=.02).rope([(.38, .04, .17), (.47, .15, .26)], [.085, .125], k=.03)
    for z in (.04, .12):
        c.rope([(z*2.0+.03, .11, z-.05), (z*2.0+.05, .0, z+.11), (z*2.0+.03, -.11, z-.05)], .008, k=.014, n=10, op=CUT)
    c.egg((.50, .26, .32), (.245, .245, .195), k=.05).egg((.57, .17, .33), (.18, .17, .17), k=.06)
    # The fixed finger: a hooked blade.
    path = [(.62, .30, .31), (.745, .47, .30), (.735, .64, .285), (.60, .775, .265)]
    c.rope(path, [.165, .118, .078, .006], k=.05, n=26)
    p = smooth_path(path, 26)
    for i in range(7, 24, 2):
        r = .034*(1-.55*(i-7)/17)*(1.25 if i % 4 == 3 else .85)
        c.rope([p[i]+np.array([-.045*(1-(i-7)/26), -.01, .0]), p[i]+np.array([-.125*(1-.55*(i-7)/17), -.030, .012])], [r, .003], k=.008)
    # Thorns along the outside, and knobs on the palm.
    for q, w, l, r in (((.73, .22, .33), (1, .1, .2), .09, .036), ((.79, .36, .31), (1, .35, .1), .11, .038), ((.80, .50, .295), (1, .6, .1), .09, .032), ((.66, .10, .36), (.8, -.6, .3), .08, .034), ((.47, .06, .20), (.2, -1, .1), .07, .030)):
        thorn(c, q, w, l, r, (0, .25, 0), .02)
    for q, r in (((.42, .33, .495), .042), ((.52, .385, .490), .034), ((.60, .30, .490), .030), ((.44, .20, .50), .030), ((.54, .22, .505), .026)):
        c.egg(q, r, k=.02)
    return c


def snap():
    """The finger that moves."""
    c = Clay((-.34, -.20, -.20), (.20, .46, .22), STEP)
    path = [(.02, -.02, 0), (-.115, .13, .028), (-.115, .25, .03), (-.03, .355, .03)]
    c.egg((0, 0, 0), (.125, .115, .12)).rope(path, [.120, .092, .060, .005], k=.03, n=22)
    p = smooth_path(path, 22)
    for i in range(7, 20, 2):
        r = .027*(1-.5*(i-7)/14)*(1.2 if i % 4 == 1 else .85)
        c.rope([p[i]+np.array([.035, .0, 0]), p[i]+np.array([.105*(1-.5*(i-7)/14), .022, .005])], [r, .003], k=.008)
    for i in (6, 10, 14):
        thorn(c, p[i]+np.array([-.06, 0, .02]), (-1, .35, .2), .055, .024, (0, .2, 0), .014)
    return c


def leg():
    """One leg pointing along +X. The three on each side are the same leg, turned."""
    c = Clay((-.13, -.68, -.18), (.66, .32, .20), STEP*.85)
    path = [(0, 0, 0), (.20, .125, 0), (.40, .125, 0), (.455, .070, 0)]
    c.rope(path, [.088, .090, .072, .066], k=.01, n=14)
    c.egg((.455, .060, 0), (.080, .080, .078), k=.02)
    c.rope([(.455, .055, 0), (.500, -.17, .012), (.440, -.38, .015)], [.060, .055, .038], k=.012, n=14)
    c.egg((.437, -.385, .015), .043, k=.012)
    c.rope([(.437, -.39, .015), (.400, -.48, .012), (.330, -.565, 0)], [.037, .025, .003], k=.008, n=10)
    for x, l in ((.14, .055), (.24, .070), (.34, .075), (.44, .085)):
        thorn(c, (x, .185-.9*(x-.27)**2, 0), (.35, 1, 0), l, .024, (.25, 0, 0), .014)
    for y in (-.04, -.14, -.24, -.33):
        thorn(c, (.540-.35*abs(y+.16), y, .01), (1, -.25, 0), .055, .020, (0, -.3, 0), .012)
    for x in (.070, .375):
        c.rope([(x, .20, .06), (x+.01, .10, .10), (x, .0, .06)], .007, k=.014, n=8, op=CUT)
    return c


# ---------------------------------------------------------------- the fine surface

def finish(h, passes, kind, spots=()):
    """Shell: a skin of small bumps in groups, worn bright on the edges, with the sea in its folds."""
    for _ in range(passes):
        h.split()
    v = h.v
    mouth = np.sqrt((v[:, 0]/.36)**2+((v[:, 1]-.0)/.15)**2) if kind == 'shell' else np.full(len(v), 9.)
    calm = np.where(v[:, 2] > .25, soft(.80, 1.25, mouth), 1.) if kind == 'shell' else np.ones(len(v))
    belly = (soft(-.10, -.17, v[:, 1])*soft(.05, .25, v[:, 2])*soft(.66, .58, np.abs(v[:, 0]))) if kind == 'shell' else np.zeros(len(v))
    f1, f2, name, _ = cells(warp(v, .02, .12, 21), .058, 22, .95)
    bump = np.exp(-(f1/.020)**2)*(name > .35)
    f1b, _, nameb, _ = cells(v, .024, 23, .95)
    grit = np.exp(-(f1b/.0085)**2)*(nameb > .4)
    crease = ridges(v, .30, 3, .5, 24)
    h.push(calm*((1-belly)*(.0105*bump*(.5+name)+.0032*grit)+.006*crease+.0035*noise(v, .05, 3, .55, 25)))
    tall, wide = h.height(8), h.height(40)
    n = h.normal()
    tone = noise(v, .34, 3, .5, 26)
    c = mix('#4e0a16', '#a8161f', .42+.55*tone+.38*n[:, 1])
    # Darker blotches, and orange toward the points.
    c = c+(rgb('#26060f')-c)*(soft(.06, .38, noise(warp(v, .05, .2, 27), .20, 2, .5, 28))*.70)[:, None]
    c = c+(rgb('#e8622a')-c)*(np.clip((wide-.010)/.050, 0, 1)*.80)[:, None]
    c = c+(rgb('#ffc27a')-c)*(np.clip((wide-.036)/.040, 0, 1)*.85)[:, None]
    c = c+(rgb('#e8794a')-c)*(np.clip(tall/.0075, 0, 1)**1.4*.42)[:, None]
    c = c*(1-.80*np.clip(-wide/.026, 0, 1))[:, None]
    c = c+(rgb('#12383a')-c)*(np.clip(-wide/.022, 0, 1)*.35)[:, None]
    c = c*(1-.45*np.clip(-tall/.005, 0, 1))[:, None]
    if kind == 'shell':
        cream = mix('#9a6a44', '#e0bd84', .5+.6*noise(v, .16, 3, .5, 29)+.4*(v[:, 1]+.25))*(1-.75*np.clip(-tall/.005, 0, 1)-.35*np.clip(-wide/.02, 0, 1))[:, None]
        c = c+(np.clip(cream, 0, 1)-c)*belly[:, None]
        for s in (-1, 1):
            d = np.sqrt(((v[:, 0]-s*EYE[0])/.235)**2+((v[:, 1]-EYE[1])/.225)**2)
            c = c*(1-.80*soft(1.12, .72, d)*(v[:, 2] > .15))[:, None]
        c = c+(rgb('#4a0a14')-c)*(.70*soft(1.35, .75, mouth)*(v[:, 2] > .3))[:, None]
        for p, m, r in spots:
            d = np.linalg.norm(v-p-m*r*.4, axis=1)/r
            k = soft(1.45, 1.10, d)
            chalk = mix('#8f8a78', '#e9e2cc', .5+.5*noise(v, .02, 2, .5, 30))*(1-.85*soft(.52, .34, np.linalg.norm(np.cross(v-p, m), axis=1)/r)*(np.einsum('ij,j->i', v-p, m) > .3*r))[:, None]
            c = c+(np.clip(chalk, 0, 1)-c)*k[:, None]
    h.tone = np.clip(c, 0, 1); h.extra = {'fire': np.zeros(len(v))}
    return h


def finish_coral(h, passes):
    for _ in range(passes):
        h.split()
    v = h.v
    f1, _, _, _ = cells(v, .021, 31, .85)
    cup = np.exp(-(f1/.0062)**2)
    h.push(.005*noise(v, .05, 3, .55, 32)-.0065*cup+.0025*np.exp(-((f1-.0095)/.003)**2))
    tall = h.height(8)
    up = soft(.34, .92, v[:, 1]+.10*noise(v, .2, 2, .5, 33))
    c = mix('#8a2a34', '#ff7a4a', soft(0, .55, up))
    c = c+(rgb('#ffd9b0')-c)*soft(.62, 1., up)[:, None]
    c = c*(1-.72*cup)[:, None]*(1-.4*np.clip(-tall/.004, 0, 1))[:, None]
    h.tone = np.clip(c, 0, 1); h.extra = {'fire': np.zeros(len(v))}
    return h


# ---------------------------------------------------------------- put together

def parts(fine):
    c = shell(); spots = crust(c)
    out = {}
    for key, clay, faces in (('shell', c, 9000), ('coral', coral(), 3600), ('pincer', pincer(), 3600), ('snap', snap(), 1300), ('leg', leg(), 1500)):
        h = clay.hide(8 if key == 'coral' else 1); h.smooth(1)
        light = lighten(h, faces)
        out[key] = [(finish_coral(h, fine) if key == 'coral' else finish(h, fine, key, spots)), light]
    return out


def mirror(v):
    return v*np.array([-1., 1., 1.])


def about(a, side=1):
    """Turn a leg forward or back, for the left or the right."""
    def fn(v):
        x, z = v[:, 0]*cos(a)+v[:, 2]*sin(a), -v[:, 0]*sin(a)+v[:, 2]*cos(a)
        return np.c_[x*side, v[:, 1], z]
    return fn


TURN = (-.30, .06, .54)      # how far each pair of legs points forward

if __name__ == '__main__':
    fig = Figure('Crab', 1024)
    p = parts(0 if DRAFT else 1)
    fig.say('sculpted', {k: len(h.f)//1000 for k, (h, _) in p.items()})
    for h, value in zip((p['shell'][0], p['coral'][0]), shaded([p['shell'][0], p['coral'][0]], .40, 20, 4)):
        h.extra['open'] = h.extra['shut'] = value
    for k in ('pincer', 'snap', 'leg'):
        h = p[k][0]; h.extra['open'] = h.extra['shut'] = shaded([h], .22, 20, 4)[0]
    fig.say('shade')
    keep = seen([[(p[k][1].v, p[k][1].f) for k in ('shell', 'coral')]], wide=1.35, tall=.75)
    fig.node('CrabBody')
    fig.put('CrabBody', p['shell'][0], p['shell'][1].pick(keep[0]), 'Shell', 1.15, reach=.014)
    fig.put('CrabBody', p['coral'][0], p['coral'][1].pick(keep[1]), 'Coral', .85, reach=.012)
    for s in (-1, 1):
        n = 'L' if s < 0 else 'R'
        fig.node('Eye'+n, (s*EYE[0], EYE[1], EYE[2]))
        fig.node('Pincer'+n, (s*.55, 0, .03)); fig.node('Snap'+n, (s*.42, .29, .33), 'Pincer'+n)
        for j in range(3):
            fig.node('Leg%s%d' % (n, j), (s*.51, -.12, .25-.22*j))
    # The left claw is the bigger one.
    big = lambda v: mirror(v)*1.10
    fig.put('PincerR', *p['pincer'], 'Shell', 1., reach=.012, copies=[('PincerL', big, True)])
    fig.put('SnapR', *p['snap'], 'Shell', 1., reach=.010, copies=[('SnapL', big, True)])
    where = [('Leg%s%d' % (n, j), about(TURN[j], s), s < 0) for s, n in ((1, 'R'), (-1, 'L')) for j in range(3)]
    fig.put(where[0][0], *p['leg'], 'Shell', .9, reach=.010, first=where[0][1:], copies=where[1:])
    fig.unwrap(4); fig.bake(); fig.save_maps()
    fig.write('coral_crab.glb')
