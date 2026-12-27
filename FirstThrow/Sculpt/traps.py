# The five traps: the crescent of Moon Court, the fire lanes of the forge, the eye in the temple's gate,
# the creeper in the pond of the Glasshouse, and the thorns in front of the crystal.
from toy import *
from vaults import briar, rosebud

GOLD, CREAM, RED, NIGHT = '#ffc23c', '#fff0d8', '#f0304a', '#1c1040'


def look_at(r, iris=('#ff4a10', '#ffe05a'), white='#fffaf0', light='Glow'):
    """An eye that looks along +Z: a fat ball with a slit in it."""
    o = ball('Gloss', r, r, r, white, 30, 20)
    o += ball(light, r*.60, r*.60, r*.26, lambda v: mix(iris[0], iris[1], ease(.58*r, .12*r, np.hypot(v[:, 0], v[:, 1]))), 28, 10).move(0, 0, r*.78)
    return o+ball('Void', r*.12, r*.45, r*.11, '#000000', 16, 10).move(0, 0, r*.98)+ball(light, r*.13, r*.13, r*.06, '#ffffff', 11, 7).move(-r*.24, r*.28, r*.96)


def crescent():
    """A fat moon with a face on both sides, lying in the floor until it wakes up."""
    R, r, off = .625, .505, .300
    c = Clay((-.74, -.74, -.18), (.74, .74, .18), .0085)
    def blade(x, y, z):
        d = np.maximum(np.sqrt(x*x+y*y)-R, r-np.sqrt((x-off)**2+y*y))
        thick = .105*(1-np.exp(np.minimum(d, 0)*8.5))+.004
        return np.maximum(d, np.abs(z)-thick)*.8
    c.field(blade)
    for s in (-1, 1):
        # A heavy brow and a round cheek.
        c.rope([(-.565, .245, s*.035), (-.45, .245, s*.085), (-.335, .165, s*.095), (-.245, .085, s*.060)], [.020, .042, .042, .020], k=.02, n=14)
        c.egg((-.415, -.075, s*.055), (.075, .055, .055), k=.05)
    h = lighten(c.hide(0).smooth(4), 5200)
    def gold(v):
        edge = ease(-.075, -.005, np.hypot(v[:, 0], v[:, 1])-R)
        return mix('#ffa62a', '#ffd25a', ease(-.5, .5, v[:, 1]))*(1-edge)[:, None]+rgb('#fff6d0')*edge[:, None]
    o = make('Gilt', h.v, [tuple(q) for q in h.f.tolist()], gold)
    for s in (-1, 1):
        eye = look_at(.088).size(1, .92, .62)
        o += (eye if s > 0 else eye.turn(y=pi)).turn(z=-.25).move(-.425, .115, s*.060)
        # A crooked grin with three fat fangs.
        grin = smooth_path([(-.545, -.120, s*.080), (-.460, -.225, s*.108), (-.345, -.255, s*.108), (-.245, -.205, s*.075)], 12)
        o += sausage('Gloss', grin, np.interp(np.linspace(0, 1, 13), [0, .5, 1], [.014, .034, .014]), '#7a1430', 9)
        for i, (k, long) in enumerate(((3, .060), (6, .075), (9, .060))):
            p = grin[k]
            o += turned_('Bone', [(.024, -.008), (.022, long*.4), (0, long)], CREAM, 11, 8).turn(z=pi+.25-.16*i).move(p[0], p[1]+.016, p[2]+s*.014)
    # Fat teeth like a saw round the back.
    for i in range(13):
        a = pi*.44+pi*1.12*i/12
        d = np.array([cos(a), sin(a), 0]); t = np.array([-sin(a), cos(a), 0]); b = d*(R-.03)
        o += sausage('Gilt', smooth_path([b-t*.02, b+d*.045+t*.004, b+d*.072+t*.048], 5), [.042, .040, .034, .026, .016, .007], '#fff2c0', 9)
    return o


def lane_of_fire(length=9.6, pitch=.80):
    """A gutter with a row of round burners. It lies along Z, from the furnace toward you."""
    n = int(length/pitch)
    o = grid('Iron', lambda u, v: ((u-.5)*.34, .008, (v-.5)*length), 2, 4, '#1c1040').flip()
    for s in (-1, 1):
        o += sausage('Iron', [(s*.190, .012, -length/2+.05), (s*.190, .012, length/2-.05)], .050, '#8a5ae0', 10)
    for i in range(n):
        z = -length/2+pitch*(i+.5)
        o += ring('Gilt', .098, .034, GOLD, 22, 9).move(0, .022, z)
        for k in range(6):
            a = tau*k/6
            o += ball('Iron', .020, .016, .020, '#3a2070', 8, 5).move(.098*cos(a), .054, z+.098*sin(a))
        for s in (-1, 1):
            o += ball('Gilt', .040, .036, .040, GOLD, 11, 7).move(s*.190, .050, z+pitch/2)
    return o


def coals(length=9.6, pitch=.80):
    """What glows in the gutter before the fire comes."""
    n = int(length/pitch)
    o = Shape()
    for i in range(n):
        z = -length/2+pitch*(i+.5)
        o += ball('Glow', .072, .034, .072, lambda v: mix('#ff6a1a', '#ffe69a', ease(.07, .01, np.hypot(v[:, 0], v[:, 2]))), 16, 7).move(0, .014, z)
        if i < n-1:
            for k in (-.17, 0, .17):
                o += ball('Glow', .062, .020, .062, '#e0441a', 11, 6).move(.02*(1 if k else -1), .012, z+pitch/2+k)
    return o


def sun_eye(r=1.12):
    """The pearl in the gate has golden lids. Behind them is an eye."""
    room = Room('sun_eye')
    room.node('Ball'); room.put(look_at(r*.98, ('#ff7a14', '#ffe86a')), 'Ball')
    for name, s in (('Upper', 1), ('Lower', -1)):
        room.node(name)
        lid = ball('Gilt', r*1.06, r*1.06, r*1.06, two('#ff9a2a', '#ffd25a', 0, r), 40, 11, 0., 1.)
        lid += sausage('Gilt', [(r*1.085*cos(pi+pi*i/28), 0, -r*1.085*sin(pi+pi*i/28)) for i in range(29)], r*.095, '#ffe08a', 12)
        for i in range(7):
            a = pi+pi*(i+1.)/8
            lid += turned_('Gilt', [(r*.105, 0), (r*.090, r*.16), (0, r*(.40 if i % 2 else .30))], '#ffb02e' if i % 2 else '#ff8a4a', 13, 9).turn(x=pi/2).turn(y=pi/2-a+pi).move(r*1.12*cos(a), r*.04, -r*1.12*sin(a))
        for i in range(5):
            a = pi+pi*(i+.5)/5
            lid += ball('Gilt', r*.075, r*.075, r*.075, '#ff8a4a', 11, 7).move(r*1.06*cos(a)*cos(.62), r*1.06*sin(.62), -r*1.06*sin(a)*cos(.62))
        room.put(lid if s > 0 else lid.size(1, -1, 1), name)
    room.write('sun_eye.glb', reach=.3, samples=32)


def maw(size=1.):
    """The head of a flytrap: two cupped leaves like a pair of cushions, with fat fangs along their edges. It opens along +X."""
    half = .47
    def leaf_at(r, a, lift):
        x = .02+r*.96*max(0., cos(a))**.62
        return x, .245*sin(min(1., r*1.02)*pi*.86)*(1-.35*abs(sin(a)))+lift, half*sin(a)*r**.8*(1.02+.10*cos(3*a))
    o = Shape()
    for s in (-1, 1):
        lobe = grid('Creeper', lambda u, v: leaf_at(v, (u-.5)*pi*.985, .035), 26, 9, lambda v: mix('#2f9a3c', '#a8ec5a', ease(.05, 1.0, v[:, 0])))
        lobe += grid('Gloss', lambda u, v: leaf_at(v, (u-.5)*pi*.985, -.030), 26, 9, lambda v: mix('#ff6a8a', '#b0143c', ease(.75, .10, v[:, 0]))).flip()
        lobe += sausage('Gloss', [leaf_at(1., (u-.5)*pi*.985, .003) for u in np.linspace(0, 1, 33)], .056, '#ff4a6a', 11)
        for i in range(9):
            w = (i-4)/8*pi*.86
            p = np.array(leaf_at(1., w, .0)); d = np.array([cos(w), 0, sin(w)*.8]); d /= np.linalg.norm(d)
            long = .24 if i % 2 else .17
            lobe += sausage('Bone', smooth_path([p, p+d*long*.40+(0, -long*.30, 0), p+d*long*.50+(0, -long*.95, 0)], 5), [.044, .043, .038, .030, .019, .007], CREAM, 9)
        for x, z, k in ((.40, .16, .040), (.55, -.13, .048), (.34, -.20, .032), (.66, .06, .030)):
            lobe += ball('Creeper', k, k*.6, k, '#d6ff8a', 10, 6).move(x, .035+.245*sin(min(1., x*1.06)*pi*.86)*.94, z)
        o += (lobe if s > 0 else lobe.size(1, -1, 1)).turn(z=s*.46)
    # Two eyes just over the upper lip, under one angry brow each, so it looks at you while it opens its mouth.
    for s in (-1, 1):
        o += look_at(.150, ('#ff9a00', '#fff08a'), light='Bone').turn(z=-.10).turn(y=pi/2-s*.16).turn(z=-.22).move(.60, .605, s*.205)
        o += sausage('Creeper', [(.775, .620, s*.045), (.735, .725, s*.185), (.600, .775, s*.350)], [.046, .064, .042], '#1f7a30', 11, 8)
    # Where the leaves meet: a knuckle and a collar of small leaves.
    o += ball('Creeper', .21, .20, .18, '#3cae48', 16, 10).move(-.03, 0, 0)+ball('Void', .16, .17, .24, '#000000', 14, 9).move(.13, 0, 0)
    for i in range(7):
        o += fat_leaf('Creeper', .38, .22, .07, two('#2f9a3c', '#a8ec5a', .0, .34), .9, 5, 7).turn(x=.55).turn(y=tau*i/7).turn(z=pi/2).move(-.10, 0, 0)
    return o.size(size)


def creeper(length=12.8):
    """Something that lives under the lilies. The stem lies along X, so the game only has to turn and bend it, and its head is a flytrap."""
    q = random.Random(21)
    n = 72
    path = np.array([(length*t, .10*sin(t*17)*t*(1-t)*2, .16*sin(t*13+1)*t*(1-t)*2) for t in np.linspace(0, 1, n+1)])
    rad = np.interp(np.linspace(0, 1, n+1), [0, .10, .55, .82, .95, 1], [.350, .340, .300, .235, .160, .165])
    o = tube('Creeper', path, rad, lambda v: mix('#1f8a3a', '#8ee65a', ease(-.22, .26, v[:, 1])), 16)
    # Paler rings, like on a caterpillar.
    for i in range(5, n-3, 5):
        d = path[i+1]-path[i-1]
        o += ring('Creeper', rad[i]*.94, rad[i]*.20, '#c4f47a', 22, 8).turn(z=pi/2).turn(y=-math.atan2(d[2], d[0])).move(*path[i])
    _, t, a, b = frames(path, False)
    for i in range(4, n-4, 2):
        w = q.uniform(0, tau); d = a[i]*cos(w)+b[i]*sin(w)
        if i % 4 == 0:
            h = rad[i]*1.05
            o += sausage('Bone', [path[i]+d*rad[i]*.8, path[i]+d*(rad[i]+h*.45)-t[i]*h*.10, path[i]+d*(rad[i]+h)-t[i]*h*.40], [rad[i]*.40, rad[i]*.26, .012], lambda v, p=path[i], k=rad[i]: mix('#ff8ab0', '#fff0e0', ease(k*1.0, k*1.9, np.linalg.norm(v-p, axis=1))), 9)
        else:
            s = q.uniform(.42, .62)
            o += fat_leaf('Creeper', s, s*.52, .09, lambda v, s=s: mix('#2f9a3c', '#a8ec5a', ease(0, s, np.linalg.norm(v, axis=1))), .8, 6, 8).map(lambda v, i=i, d=d: v@np.stack([np.cross(d, t[i]), d*.85-t[i]*.5, d*.5+t[i]*.85])+path[i]+d*rad[i]*.85)
    return o+maw(1.65).move(length+.05, 0, 0)


def thorn_row(width=3.8):
    """Fat canes that shoot out of the floor side by side, as high as your eyes, leaning into each other."""
    q = random.Random(77)
    o = Shape()
    n = 9
    for i in range(n):
        x = -width/2+width*(i+.5)/n+q.uniform(-.05, .05); h = q.uniform(1.66, 2.16); lean = q.uniform(.16, .40)*(-1)**i; z = .06*(-1)**i
        path = [(x-lean*.3, -.45, z), (x, 0, z), (x+lean*.30, h*.36, z*.6), (x+lean*.85, h*.72, -z*.6), (x+lean*1.15, h, -z)]
        o += briar(path, .115, i*7+2, .30, .185)
        if i % 3 == 1:
            o += rosebud(.150).turn(x=1.0).move(x+lean*.62, h*.60, z+.14)
    return o


def thorn_bed(width=3.8):
    """Where they come through: a split in the floor between cushions that have been pushed up, so you can see it before it happens."""
    q = random.Random(4)
    o = ball('Void', width/2, .012, .17, '#000000', 40, 4)
    for s in (-1, 1):
        for i in range(11):
            x = -width/2+width*(i+.5)/11
            o += bun('Stone', width/11*.94, .11, .24, ('#7a4ad0', '#a47af0')[(i+(s > 0)) % 2], .9, 5).turn(x=s*.28, z=q.uniform(-.08, .08)).move(x, .035, s*(.24-.05*abs(x)/width*2))
    for i in range(8):
        x = -width/2+width*(i+.5)/8
        o += sausage('Bark', smooth_path([(x, -.10, 0), (x+.03, .05, q.uniform(-.05, .05)), (x+q.uniform(-.10, .10), .15, q.uniform(-.08, .08))], 5), [.062, .058, .050, .038, .024, .010], lambda v: mix('#8a3ab8', '#ff9ae0', ease(.02, .15, v[:, 1])), 8)
    return o


def sheet(name, shape, **how):
    r = Room(name); r.put(shape); r.write('%s.glb' % name, **how)


def blade(): sheet('moon_blade', crescent(), reach=.12, samples=32)
def fire(): sheet('fire_lane', lane_of_fire(), reach=.12, samples=32); sheet('fire_coals', coals(), bake=False)
def gaze(): sun_eye()
def vines(): sheet('creeper', creeper(), reach=.35, samples=32)
def thorns(): sheet('thorn_row', thorn_row(), reach=.25, samples=32); sheet('thorn_bed', thorn_bed(), reach=.25, samples=32)


if __name__ == '__main__':
    import sys
    for name in sys.argv[1:] or ['blade', 'fire', 'gaze', 'vines', 'thorns']:
        globals()[name]()
