# The five traps: the crescent of Moon Court, the fire lanes of the forge, the eye in the temple's sun wheel,
# the creeper in the pond of the Glasshouse, and the thorns in front of the crystal.
from kit import *
from clay import Clay, CUT, turned, noise, lines
from forge_looks import skinned
from court_looks import ribbon


def crescent():
    """A moon with an edge. The inside of the sickle is a pair of jaws, and above them sits one narrow eye on each side."""
    R, r, off = .640, .560, .270
    c = Clay((-.72, -.72, -.13), (.72, .72, .13), .0062)
    def blade(x, y, z):
        d = np.maximum(np.sqrt(x*x+y*y)-R, r-np.sqrt((x-off)**2+y*y))
        thick = .060*(1-np.exp(np.minimum(d, 0)*10.))+.002
        return np.maximum(d, np.abs(z)-thick)
    c.field(blade)
    # Two hooked jaws, like a snapping bird's.
    c.rope([(-.40, .080, 0), (-.300, .092, 0), (-.205, .070, 0), (-.140, .012, 0), (-.128, -.052, 0)], [.050, .058, .046, .026, .003], k=.05, n=18)
    c.rope([(-.40, -.215, 0), (-.315, -.262, 0), (-.225, -.262, 0), (-.160, -.215, 0), (-.140, -.150, 0)], [.045, .054, .040, .022, .003], k=.05, n=18)
    up = lambda x: -.060+.085*np.clip((x+.505)/.32, 0, 1)**.55-.10*np.clip((x+.24)/.10, 0, 1)**2
    low = lambda x: -.090-.120*np.clip((x+.505)/.32, 0, 1)**.65+.05*np.clip((x+.22)/.08, 0, 1)**2
    c.field(lambda x, y, z: np.maximum(np.maximum(y-up(x), low(x)-y), np.maximum(-.505-x, np.abs(z)-.12))*.8, k=.008, op=CUT)
    for s in (-1, 1):
        # A deep slit for the eye, and a brow that presses down on it.
        c.egg((-.350, .158, s*.060), (.074, .021, .036), turned(z=-.50), k=.008, op=CUT)
        c.rope([(-.470, .262, s*.040), (-.385, .222, s*.058), (-.305, .162, s*.056), (-.245, .118, s*.034)], [.010, .023, .023, .010], k=.012, n=14)
        c.rope([(-.440, .165, s*.046), (-.375, .118, s*.056), (-.310, .098, s*.050)], [.006, .013, .008], k=.016, n=10)
        # Creases that run back from the corner of the mouth.
        for i, (y1, y2) in enumerate(((.045, .13), (-.075, -.055), (-.17, -.26))):
            c.rope([(-.500, -.075+.35*(y1+.075), s*.058), (-.555, y1, s*.050), (-.585, y2, s*.036)], [.004, .010, .003], k=.010, n=8, op=CUT)
    h = c.hide(1).smooth(3).split()
    v = h.v
    # Engraved: rays along the back, two waves on the horns, a line that follows the edge.
    paths = []
    for s in (-1, 1):
        for i in range(19):
            a = pi*.46+pi*1.08*i/18
            q0, q1 = (.606, .548) if i % 2 else (.606, .500)
            paths.append(np.array([(q*cos(a+.4*(q0-q)), q*sin(a+.4*(q0-q)), s*.05) for q in np.linspace(q0, q1, 6)]))
        paths.append(np.array([((R-.026)*cos(a), (R-.026)*sin(a), s*.025) for a in np.linspace(pi*.38, pi*1.62, 90)]))
        for way in (-1, 1):
            a = way*np.linspace(pi*.40, pi*.58, 26)
            m = .548+.012*np.sin(np.linspace(0, tau*2.5, 26))
            paths.append(np.c_[m*np.cos(a), m*np.sin(a), np.full(26, s*.045)])
    far = lines(v, paths, [.0040]*len(paths))[0]
    cut = np.exp(-far**2)
    pit = np.clip(noise(v, .16, 3, seed=5), 0, 1)
    nick = np.clip(noise(v, .045, 2, seed=8)-.25, 0, 1)
    h.push(-.0045*cut-.0024*pit-.0030*nick)
    def gold(v, bend, n):
        d = np.maximum(np.hypot(v[:, 0], v[:, 1])-R, r-np.hypot(v[:, 0]-off, v[:, 1]))
        edge = ease(-.050, -.010, np.hypot(v[:, 0], v[:, 1])-R)
        t = mix('#7a3f12', '#f2b04e', np.clip(.60+bend*65+.24*noise(v, .11, 3, seed=2)-.35*nick, 0, 1))
        t = t*(1-.85*cut)[:, None]
        mouth = np.exp(-np.maximum(0, np.maximum(np.abs(v[:, 1]+.095)-.13, np.abs(v[:, 0]+.36)-.14))/.016)
        t = t*(1-.45*mouth)[:, None]
        return t*(1-edge)[:, None]+mix('#dfe9ff', '#ffffff', .5)*edge[:, None]
    o = skinned('Gilt', h, 17000, gold)
    for s in (-1, 1):
        o += ball('Glow', .068, .0165, .012, lambda v: mix('#fff0a0', '#ff3a10', ease(.006, .062, np.abs(v[:, 0]))), 22, 9).turn(z=-.50).move(-.350, .158, s*.036)
        o += ball('Void', .0052, .0160, .0135, '#000000', 9, 7).turn(z=-.50).move(-.336, .150, s*.0375)
    # Gums and fangs. Uneven, rooted, bent back into the mouth.
    q = random.Random(12)
    xs = np.linspace(-.482, -.158, 26)
    for s in (-1, 1):
        o += tube('Gloss', [(x, float(up(x))+.004, s*.016) for x in xs], np.interp(xs, [-.482, -.40, -.158], [.010, .017, .008]), mix('#3a0508', '#9c2420', .55), 7)
        o += tube('Gloss', [(x, float(low(x))-.004, s*.016) for x in xs], np.interp(xs, [-.482, -.40, -.158], [.010, .017, .008]), mix('#3a0508', '#9c2420', .45), 7)
    stain = lambda y0, way, long: (lambda v: mix('#6a3c16', '#f4ead0', ease(-.004, .030, (v[:, 1]-y0)*way)))
    for way, line, n, first in ((-1, up, 9, -.455), (1, low, 8, -.440)):
        for i in range(n):
            x = first+(-.178-first)*i/(n-1)+q.uniform(-.006, .006)
            y = float(line(x))
            room = max(.0, float(up(x)-low(x)))
            long = min(room*.80, (.082 if i in (2, 5) else .056)*q.uniform(.78, 1.18))
            z = .012*(-1)**i
            o += tube('Bone', smooth_path([(x+.004, y-way*.012, z), (x, y+way*long*.45, z*.9), (x-.016, y+way*long, z*.5)], 5), np.array([.0125, .0118, .0096, .0070, .0040, .0008])*(.72+long*5), stain(y, way, long), 8)
    # A saw of small sickles round the back.
    for i in range(25):
        a = pi*.41+pi*1.18*i/24
        d = np.array([cos(a), sin(a), 0]); t = np.array([-sin(a), cos(a), 0])
        base = d*(R-.014)
        path = smooth_path([base-t*.024, base+d*.032+t*.002, base+d*.054+t*.044], 5)
        for s in (-1, 1):
            o += ribbon('Gilt', path, [.021, .019, .015, .010, .005, .0008], '#f4f8ff', (0, 0, s))
    return o


def lane_of_fire(length=9.6, pitch=.80):
    """An iron gutter with a row of brass burners. It lies along Z, from the furnace toward you."""
    n = int(length/pitch)
    o = Shape()
    # The trough: two rails and a glowing bed.
    for s in (-1, 1):
        o += box('Iron', .050, .040, length, '#2c2836', .012).move(s*.185, .016, 0)
        o += box('Gilt', .014, .010, length, '#cf8a34', .003).move(s*.185, .038, 0)
    o += grid('Iron', lambda u, v: ((u-.5)*.34, .006, (v-.5)*length), 2, 24, '#0c0a10').flip()
    for i in range(n):
        z = -length/2+pitch*(i+.5)
        rose = lathe('Gilt', [(.128, .008), (.128, .020), (.104, .034), (.072, .036), (.062, .024), (.0, .020)], ['#7a4a1c', '#cf8a34', '#f0b45a', '#cf8a34', '#5a3414', '#1a0e08'], 24)
        for k in range(8):
            a = tau*k/8
            rose += lathe('Iron', [(.013, .030), (.013, .046), (.007, .050), (0, .044)], '#1a1620', 8).move(.086*cos(a), 0, .086*sin(a))
            rose += spike('Gilt', .060, .020, .012, '#e0a044', 0., 4).turn(x=-pi/2).turn(y=a).move(.110*sin(a), .012, .110*cos(a))
        o += rose.move(0, 0, z)
        for s in (-1, 1):
            o += ball('Iron', .016, .011, .016, '#5a5468', 7, 4).move(s*.185, .040, z+pitch/2)
    return o


def coals(length=9.6, pitch=.80):
    """What glows in the gutter before the fire comes."""
    n = int(length/pitch)
    o = Shape()
    for i in range(n):
        z = -length/2+pitch*(i+.5)
        o += lathe('Glow', [(.070, .026), (.045, .030), (0, .031)], ['#ff5a14', '#ffb04a', '#ffe6a0'], 18, cap=False).move(0, 0, z)
        if i < n-1:
            o += box('Glow', .110, .006, pitch-.30, '#c2300a', .002).move(0, .010, z+pitch/2)
    return o


def sun_eye(r=1.12):
    """The drowned sun has bronze lids. Behind them is an eye."""
    from temple_looks import abyss_eye
    room = Room('sun_eye')
    q = random.Random(2)
    white = lambda v: mix('#f2ead2', '#a8402a', np.clip(ease(.45*r, -.9*r, v[:, 2])*.9+.32*np.maximum(0, np.sin(np.arctan2(v[:, 1], v[:, 0])*13+np.sin(v[:, 2]*9)*2))**6, 0, 1))
    o = ball('Gloss', r*.97, r*.97, r*.97, white, 40, 24)
    k = r*.97
    def iris(v):
        d = np.hypot(v[:, 0], v[:, 1])/k; a = np.arctan2(v[:, 1], v[:, 0])
        c = mix('#fff6b0', '#ffae1a', ease(.10, .36, d))
        c = np.where((d > .40)[:, None], mix('#ff8a10', '#6a2204', ease(.40, .50, d)), c)
        return c*(.70+.30*np.sin(a*40+np.sin(a*7)*3))[:, None]
    o += grid('Glow', lambda u, v: (k*.50*v*cos(tau*u), k*.50*v*sin(tau*u), k*sqrt(max(0, 1-(.50*v)**2))*1.012), 60, 9, iris, True)
    o += grid('Void', lambda u, v: (k*.075*v*cos(tau*u), k*.41*v*sin(tau*u), k*sqrt(max(0, 1-(.41*v*sin(tau*u))**2-(.075*v)**2))*1.026), 26, 4, '#000000', True)
    room.node('Ball'); room.put(o, 'Ball')
    bronze = lambda v: mix('#3a5a4a', '#c98a3c', np.clip(.55+.45*np.sin(np.arctan2(v[:, 0], v[:, 2])*12)*np.clip(1-v[:, 1]/r, 0, 1)+.25*np.sin(v[:, 0]*9+v[:, 1]*7), 0, 1))
    for name, s in (('Upper', 1), ('Lower', -1)):
        room.node(name)
        lid = ball('Gilt', r*1.055, r*1.055, r*1.055, bronze, 48, 12, 0., 1.)
        lid += tube('Gilt', [(r*1.065*cos(pi+pi*i/36), 0, -r*1.065*sin(pi+pi*i/36)) for i in range(37)], r*.048, '#f0b85a', 9)
        # Flutes like the rays of a shell, and lashes that are rays too.
        for i in range(13):
            a = pi+pi*(i+.5)/13
            arc = [(r*1.07*cos(a)*cos(b), r*1.07*sin(b), -r*1.07*sin(a)*cos(b)) for b in np.linspace(.10, 1.25, 9)]
            lid += tube('Gilt', arc, np.linspace(r*.020, r*.006, 9), '#e8b04e', 6)
        for i in range(11):
            a = pi+pi*(i+1.)/12
            b = .30 if i % 2 else .22
            lid += tube('Gilt', [(r*1.07*cos(a), 0, -r*1.07*sin(a)), (r*(1.07+b*.6)*cos(a), r*.02, -r*(1.07+b*.6)*sin(a)), (r*(1.07+b)*cos(a), r*.08, -r*(1.07+b)*sin(a))], [r*.040, r*.026, .003], '#f0b85a', 6)
        room.put(lid if s > 0 else lid.size(1, -1, 1), name)
    room.write('sun_eye.glb', reach=.3)


def maw(size=1.):
    """The head of a flytrap: two cupped leaves with fangs along their edges. It opens along +X."""
    q = random.Random(5)
    o = Shape()
    out = lambda v: mix(mix('#24480f', '#6fa836', .5+.5*np.sin(np.arctan2(v[:, 2], v[:, 0]+.02)*9)), '#d2e86a', .5*ease(.55, 1.05, np.hypot(v[:, 0], v[:, 2]*1.6)))
    flesh = lambda v: mix(mix('#b8281c', '#7a0820', ease(.15, .85, v[:, 0])), '#2a0208', .55*(.5+.5*np.sin(np.arctan2(v[:, 2], v[:, 0]+.02)*15))*ease(.2, .7, v[:, 0])+.35*ease(.30, .0, v[:, 0]))
    half = .47
    def leaf_at(r, a, lift):
        # r runs from the hinge to the rim, a along the rim. The leaf is cupped, and its rim turns out a little.
        x = .02+r*.96*cos(a)**.62 if abs(a) < pi/2 else .02
        z = half*sin(a)*r**.8*(1.02+.10*cos(3*a))
        y = .235*sin(min(1., r*1.02)*pi*.86)*(1-.35*abs(sin(a)))+lift+.03*r**6*sin(a*14)
        return (x, y, z)
    for s in (-1, 1):
        lobe = grid('Creeper', lambda u, v: leaf_at(v, (u-.5)*pi*.985, .018), 34, 12, out)
        lobe += grid('Gloss', lambda u, v: leaf_at(v, (u-.5)*pi*.985, -.012), 34, 12, flesh).flip()
        rim = [leaf_at(1., (u-.5)*pi*.985, .004) for u in np.linspace(0, 1, 41)]
        lobe += tube('Gloss', rim, .024, '#8a1a2a', 7)
        # Small red glands that look wet.
        for i in range(26):
            r, w = q.uniform(.30, .88), q.uniform(-1.15, 1.15)
            p = leaf_at(r, w, -.022)
            lobe += ball('Gloss', .013, .010, .013, '#ffb08a', 6, 4).move(*p)
        n = 15
        for i in range(n):
            w = (i-(n-1)/2)/(n-1)*pi*.93
            p = np.array(leaf_at(1., w, .0))
            d = np.array([cos(w)*1.0, 0, sin(w)*.8]); d /= np.linalg.norm(d)
            long = (.25 if i % 2 else .18)*q.uniform(.85, 1.15)
            path = smooth_path([p-d*.02, p+d*long*.55+(0, -long*.16, 0), p+d*long*.80+(0, -long*.72, 0)], 6)
            lobe += tube('Bone', path, [.024, .023, .019, .014, .009, .004, .0008], lambda v, p=p: mix('#6a3010', '#fff2d0', ease(.0, .09, np.linalg.norm(v-p, axis=1))), 7)
        o += (lobe if s > 0 else lobe.size(1, -1, 1)).turn(z=s*.46)
    # Where the leaves meet: a knuckle and a collar of small leaves.
    o += ball('Creeper', .20, .19, .17, '#3f7a20', 14, 9).move(-.03, 0, 0)+ball('Void', .16, .17, .24, '#000000', 14, 9).move(.13, 0, 0)
    for i in range(8):
        a = tau*i/8
        d = np.array([-.35, cos(a), sin(a)])
        o += leaf('Creeper', .40, .10, mix('#2a5a18', '#8cc040', (i % 3)/2), .9, .25, 7).aim(np.array([-.12, .13*cos(a), .13*sin(a)]), d, (1, 0, 0))
    return o.size(size)


def creeper(length=12.8):
    """Something that lives under the lilies. The stem lies along X, so the game only has to turn and bend it, and its head is a flytrap."""
    q = random.Random(21)
    n = 108
    path = np.array([(length*t, .10*sin(t*17)*t*(1-t)*2, .16*sin(t*13+1)*t*(1-t)*2) for t in np.linspace(0, 1, n+1)])
    rad = np.interp(np.linspace(0, 1, n+1), [0, .10, .55, .82, .95, 1], [.330, .320, .270, .200, .120, .135])*np.array([1+.07*sin(i*.9) for i in range(n+1)])
    bark = lambda v: mix(mix('#1c3410', '#5c9430', .5+.5*np.sin(v[:, 0]*7+np.arctan2(v[:, 2], v[:, 1])*3)), '#c4e264', .45*ease(.02, .24, v[:, 1]))
    o = tube('Creeper', path, rad, bark, 14)
    # A second, thinner one winds around it.
    twist = [path[i]+np.array([0, (rad[i]+.03)*cos(i*.42), (rad[i]+.03)*sin(i*.42)]) for i in range(0, int(n*.96))]
    o += tube('Creeper', twist, np.linspace(.070, .030, len(twist)), '#9a3448', 7)
    _, t, a, b = frames(path, False)
    i = 3
    while i < n-5:
        w = q.uniform(0, tau)
        d = a[i]*cos(w)+b[i]*sin(w)
        h = rad[i]*q.uniform(.80, 1.15)+.07
        o += tube('Bone', [path[i]+d*rad[i]*.7, path[i]+d*(rad[i]+h*.5)-t[i]*h*.10, path[i]+d*(rad[i]+h)-t[i]*h*.42], [rad[i]*.32+.012, rad[i]*.16+.006, .001], mix('#5a7a2a', '#f0e2b0', .75), 6)
        if q.random() < .40:
            w2 = w+q.uniform(1.5, 4)
            d2 = a[i]*cos(w2)+b[i]*sin(w2)
            size = q.uniform(.34, .60)
            o += leaf('Creeper', size, size*.34, mix('#24521a', '#7ab03a', q.random()), .8, .25, 7).aim(path[i]+d2*rad[i]*.9, d2*.8-t[i]*.5, d2+t[i]*.4)
        i += q.choice((1, 1, 2))
    return o+maw(1.65).move(length+.05, 0, 0)


def thorn_row(width=3.8):
    """Canes that shoot out of the floor side by side, as high as your eyes, leaning into each other."""
    q = random.Random(77)
    o = Shape()
    n = 12
    skin = lambda v: mix('#3a1446', '#b0509a', ease(-.2, 1.7, v[:, 1])*(.72+.28*np.sin(v[:, 1]*27)))
    for i in range(n):
        x = -width/2+width*(i+.5)/n+q.uniform(-.05, .05)
        h = q.uniform(1.62, 2.16)
        lean = q.uniform(.14, .40)*(-1)**i
        z = .06*(-1)**i
        path = [(x-lean*.3, -.45, z), (x, 0, z), (x+lean*.30, h*.36, z*.6+q.uniform(-.05, .05)), (x+lean*.85, h*.72, -z*.6), (x+lean*1.15, h, -z)]
        o += vine('Bark', path, .092, .014, skin, '#ffc4d2', 28, i*7+2, .125, 1.0)
        if i % 4 == 1:
            o += rose('Petal', .100, '#5a0420', '#ff3a6a', i).turn(x=.5).move(x+lean*.62, h*.60, z+.09)
    return o


def thorn_bed(width=3.8):
    """Where they come through: a split in the floor with its edges pushed up, so you can see it before it happens."""
    q = random.Random(4)
    edge = lambda s: [(x, .010, s*(.13+.07*sin(x*3.1+s)+.05*sin(x*7.7+s*2))) for x in np.linspace(-width/2, width/2, 40)]
    a, b = edge(-1), edge(1)
    taper = lambda i: sin(pi*(i+.5)/40)**.35
    v = [(x, y, z*taper(i)) for i, (x, y, z) in enumerate(a)]+[(x, y, z*taper(i)) for i, (x, y, z) in enumerate(b)]
    o = make('Void', v, [(i, i+1, 41+i, 40+i) for i in range(39)], '#000000')
    for i in range(34):
        x = q.uniform(-width/2+.05, width/2-.05); s = q.choice((-1, 1))
        o += box('Stone', q.uniform(.13, .32), .055, q.uniform(.10, .22), mix('#4a2a86', '#8a50c8', q.random()), .012).turn(z=q.uniform(-.25, .25), y=q.uniform(-.7, .7)).turn(x=s*q.uniform(.12, .55)).move(x, .035, s*q.uniform(.20, .32))
    for i in range(9):
        x = -width/2+width*(i+.5)/9+q.uniform(-.1, .1)
        o += tube('Bark', smooth_path([(x, -.10, 0), (x+.05, .04, q.uniform(-.1, .1)), (x+q.uniform(-.14, .14), .13, q.uniform(-.16, .16))], 5), [.042, .036, .028, .018, .010, .001], '#5a2a5e', 6)
    return o


def sheet(name, shape, **how):
    r = Room(name); r.put(shape); r.write('%s.glb' % name, **how)


def blade(): sheet('moon_blade', crescent(), reach=.12, samples=40)
def fire(): sheet('fire_lane', lane_of_fire(), reach=.12, samples=32); sheet('fire_coals', coals(), bake=False)
def gaze(): sun_eye()
def vines(): sheet('creeper', creeper(), reach=.35, samples=40)
def thorns(): sheet('thorn_row', thorn_row(), reach=.25, samples=40); sheet('thorn_bed', thorn_bed(), reach=.25, samples=40)


if __name__ == '__main__':
    import sys
    for name in sys.argv[1:] or ['blade', 'fire', 'gaze', 'vines', 'thorns']:
        globals()[name]()
