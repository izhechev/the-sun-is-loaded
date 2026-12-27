# What only one look of the temple has. Black Abyss: glowing jellyfish, the ribs of something huge and an eye where the sun was. Kelp Forest: kelp.
from kit import *
from court_looks import ribbon


def medusa(seed):
    """A jellyfish, one unit across. The shader makes it breathe and lets its strings trail."""
    q = random.Random(seed)
    rim = lambda a: 1+.05*sin(a*8)+.02*sin(a*16+1)
    def bell(u, v):
        a = tau*u
        t = v*1.72
        r = .50*sin(min(t, 1.72))**.86*(rim(a) if v > .75 else 1+(rim(a)-1)*max(0, v-.35)*2.5)
        y = .40*cos(t)-.03*max(0, v-.8)*(1+cos(a*8))
        return (r*cos(a), y, -r*sin(a))
    o = grid('Medusa', bell, 48, 16, lambda v: mix('#ffffff', '#6f7f96', ease(.0, .42, v[:, 1]))*(.62+.38*np.cos(np.arctan2(v[:, 2], v[:, 0])*16)[:, None]), True)
    # What you see through it.
    for k in range(4):
        a = tau*k/4+.4
        loop = [(.17*cos(a)+.085*cos(b), .10+.05*sin(b*2), .17*sin(a)+.085*sin(b)) for b in np.linspace(0, tau, 15)[:-1]]
        o += tube('Medusa', loop, .022, '#ffffff', 6, True)
    o += ball('Medusa', .10, .13, .10, '#c9d6ea', 14, 9).move(0, .10, 0)
    # Four frilled arms and a curtain of strings.
    for k in range(4):
        a = tau*k/4+q.uniform(-.2, .2)
        n = 26
        path = [(.07*cos(a)+.06*sin(i*.9+k), -.04-1.05*i/n, .07*sin(a)+.06*cos(i*.8+k)) for i in range(n+1)]
        o += ribbon('Medusa', path, [.050*(1-.75*i/n)*(1+.35*sin(i*2.1)) for i in range(n+1)], lambda v: mix('#eef4ff', '#3a4660', ease(-.1, -1.05, v[:, 1])), (cos(a+1.2), 0, sin(a+1.2)))
    for k in range(18):
        a = tau*k/18
        long = q.uniform(1.1, 2.1)
        n = 14
        path = [(.47*cos(a)*(1-.16*i/n)+.03*sin(i*.7+k), -.02-long*i/n, .47*sin(a)*(1-.16*i/n)+.03*cos(i*.6+k*2)) for i in range(n+1)]
        o += tube('Medusa', path, np.linspace(.0085, .0030, n+1), lambda v: mix('#dfe9ff', '#222b40', ease(-.1, -1.9, v[:, 1])), 3)
    return o


def rib(z, w, h, thick, seed):
    """One pair of ribs, from the backbone down into the sand."""
    q = random.Random(seed)
    o = Shape()
    bone = lambda v: mix('#5c7078', '#cfdcd4', .5+.5*np.sin(v[:, 1]*2.3+v[:, 2]*3+seed))*(.72+.28*np.sin(v[:, 1]*11+v[:, 0]*4))[:, None]
    for s in (-1, 1):
        broken = q.random() < .18
        pts = [(s*.35, h, z), (s*w*.55, h*1.03, z+.1), (s*w*.96, h*.72, z+.25), (s*w*1.06, h*.36, z+.3), (s*w*.92, -.5, z+.1)]
        p = smooth_path(pts, 30)
        if broken:
            p = p[:20]
        r = thick*np.interp(np.linspace(0, 1, len(p)), [0, .15, .6, 1], [1.2, .85, .75, .42 if not broken else .7])
        o += tube('Bone', p, r, bone, 9)
    vert = ball('Bone', .62, .50, .52, bone, 14, 9).move(0, h, z)+tube('Bone', [(0, h+.2, z), (0, h+1.25, z-.35)], [.22, .08], bone, 7)
    for s in (-1, 1):
        vert += tube('Bone', [(s*.3, h+.1, z), (s*1.15, h+.42, z-.2)], [.20, .07], bone, 6)
    return o+vert


def abyss_eye(r):
    """It looks at you from the middle of the old sun wheel. The lids close now and then."""
    room = Room('abyss_eye')
    white = lambda v: mix('#c9d8c8', '#7a1230', np.clip(ease(.35*r, -.9*r, v[:, 2])*1.1+.35*np.maximum(0, np.sin(np.arctan2(v[:, 1], v[:, 0])*13+np.sin(v[:, 2]*9)*2))**6, 0, 1))
    o = ball('Gloss', r, r, r, white, 44, 26)
    def iris_tone(v):
        d = np.hypot(v[:, 0], v[:, 1])/r
        a = np.arctan2(v[:, 1], v[:, 0])
        c = mix('#fff3a0', '#ff7a10', ease(.10, .34, d))
        c = np.where((d > .40)[:, None], mix('#ff5a08', '#5a0a06', ease(.40, .50, d)), c)
        return c*(.70+.30*np.sin(a*46+np.sin(a*7)*3))[:, None]
    o += grid('Glow', lambda u, v: (r*.50*v*cos(tau*u), r*.50*v*sin(tau*u), r*sqrt(max(0, 1-(.50*v)**2))*1.012), 60, 9, iris_tone, True)
    o += grid('Void', lambda u, v: (r*.075*v*cos(tau*u)*(1-.0*v), r*.41*v*sin(tau*u), r*sqrt(max(0, 1-(.41*v*sin(tau*u))**2-(.075*v)**2))*1.026), 26, 4, '#000000', True)
    room.node('Ball'); room.put(o, 'Ball')
    hide = lambda v: mix('#0b0a16', '#3a2a52', .5+.5*np.sin(np.arctan2(v[:, 0], v[:, 2])*17+v[:, 1]*9))
    for name, s in (('Upper', 1), ('Lower', -1)):
        room.node(name)
        lid = ball('Skin', r*1.055, r*1.055, r*1.055, hide, 36, 10, 0., 1.)
        lid += tube('Skin', [(r*1.06*cos(pi+pi*i/24), 0, -r*1.06*sin(pi+pi*i/24)) for i in range(25)], r*.050, '#4a3460', 8)
        for i in range(9):
            a = pi+pi*(i+1.)/10
            lid += tube('Skin', [(r*1.07*cos(a), 0, -r*1.07*sin(a)), (r*1.24*cos(a), r*.03, -r*1.24*sin(a)), (r*1.36*cos(a), r*.12, -r*1.36*sin(a))], [r*.040, r*.024, .002], '#1a1026', 5)
        room.put(lid if s > 0 else lid.size(1, -1, 1), name)
    room.write('abyss_eye.glb', reach=.3)


def abyss():
    r = Room('medusa'); r.put(medusa(5)); r.write('medusa.glb', bake=False)
    abyss_eye(1.12)
    r = Room('leviathan')
    # You stand inside it.
    for i, (z, w, h) in enumerate(((-13.5, 5.2, 7.6), (-10.6, 6.4, 8.6), (-7.9, 7.3, 9.3), (-3.6, 7.9, 9.8), (.6, 8.2, 10.), (4.8, 8.2, 10.), (9.0, 7.8, 9.7), (13.0, 6.8, 9.0))):
        r.put(rib(z, w, h, .34, i+1))
    r.put(tube('Bone', smooth_path([(0, 7.0, -17), (0, 8.7, -10.6), (0, 9.9, 0), (0, 9.8, 7), (0, 8.7, 15)], 30), .30, '#8fa0a0', 9))
    r.write('leviathan.glb', reach=.9)


def kelp_tree(seed, h, blades):
    """One strand of giant kelp, long enough to leave the picture."""
    q = random.Random(seed)
    bend = [(0, -.1, 0), (.25*sin(seed), h*.25, .18), (-.22, h*.5, -.2*cos(seed)), (.20, h*.75, .15), (-.1, h, 0)]
    p = smooth_path(bend, 40)
    o = tube('Leaf', p, np.linspace(.050, .020, 41), lambda v: mix('#4a4a14', '#a89a3a', ease(0, h, v[:, 1])), 6)
    # It holds on with a fist of roots.
    for k in range(7):
        a = tau*k/7
        o += tube('Leaf', smooth_path([(0, .25, 0), (.16*cos(a), .12, .16*sin(a)), (.34*cos(a+.3), -.05, .34*sin(a+.3))], 5), [.040, .034, .028, .022, .016, .010], '#5a4a1c', 4)
    for i in range(blades):
        t = (i+.8)/blades
        k = t*40; j = min(39, int(k))
        at = p[j]*(1-(k-j))+p[j+1]*(k-j)
        a = i*2.399963+q.uniform(-.3, .3)
        out = np.array([cos(a), 0, sin(a)])
        long = q.uniform(1.0, 1.55)*(1.1-.35*t)
        rise = q.uniform(.10, .45)
        n = 9
        leafy = [at+out*(.05+long*s)*(1-.10*s)+np.array([0, long*(rise*s-.55*s*s), 0])+np.cross(out, (0, 1, 0))*.05*sin(s*9+i) for s in np.linspace(0, 1, n+1)]
        wide = [.125*(sin(pi*min(1, .10+.86*s))**.8)*(1+.14*sin(s*22+i)) if s < 1 else .002 for s in np.linspace(0, 1, n+1)]
        tone = q.uniform(0, 1)
        o += ribbon('Leaf', leafy, wide, lambda v, at=at, tone=tone, long=long: mix(mix('#6f6a1c', '#8f8a2a', tone), mix('#b9a83c', '#d8c65a', tone), ease(.1, long, np.linalg.norm(v-at, axis=1))))
        o += ball('Leaf', .040, .058, .040, '#c9b24a', 7, 5).turn(z=-out[0]*.9, x=out[2]*.9).move(*(at+out*.075+(0, .02, 0)))
    return o


def forest():
    r = Room('kelp_tree'); r.put(kelp_tree(2, 10.5, 34)); r.write('kelp_tree.glb', reach=.3, samples=32)


if __name__ == '__main__':
    import sys
    for name in sys.argv[1:] or ['abyss', 'forest']:
        globals()[name]()
