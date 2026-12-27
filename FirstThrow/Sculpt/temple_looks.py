# What only one look of the temple has. Black Abyss: glowing jellyfish, the ribs of something huge and an eye where the pearl was. Kelp Forest: kelp.
from toy import *


def medusa():
    """A round jellyfish, one unit across. The shader makes it breathe and lets its arms trail."""
    def bell(u, v):
        a = tau*u; t = v*1.66
        return .50*sin(t)**.80*cos(a)*(1+.05*cos(a*8)*max(0, v-.5)), .40*cos(t), -.50*sin(t)**.80*sin(a)*(1+.05*cos(a*8)*max(0, v-.5))
    o = grid('Medusa', bell, 32, 11, lambda v: mix('#d0d0d0', '#ffffff', ease(.0, .42, v[:, 1])), True)
    for i in range(16):
        a = tau*i/16
        o += ball('Medusa', .062, .055, .062, '#ffffff', 9, 6).move(.49*cos(a), -.025, .49*sin(a))
    for i in range(5):
        a = tau*i/5; long = .95+.25*(i % 2)
        p = [(.16*cos(a)*(1+.5*t)+.05*sin(t*8+i), -.02-long*t, .16*sin(a)*(1+.5*t)+.05*cos(t*7+i)) for t in np.linspace(0, 1, 10)]
        o += sausage('Medusa', p, np.linspace(.070, .030, 10), lambda v: mix('#ffffff', '#9a9a9a', ease(-.1, -1.2, v[:, 1])), 8)
    for i in range(8):
        a = tau*(i+.5)/8; long = 1.0+.5*(i % 2)
        p = [(.44*cos(a)*(1-.16*t)+.03*sin(t*6+i), -.03-long*t, .44*sin(a)*(1-.16*t)) for t in np.linspace(0, 1, 9)]
        o += sausage('Medusa', p, .017, '#e0e0e0', 6)+ball('Medusa', .034, .034, .034, '#ffffff', 8, 6).move(*p[-1])
    return o


def rib(z, w, h, thick, seed):
    """One pair of ribs, from the backbone down into the sand."""
    q = random.Random(seed)
    o = blob('Bone', [(0, h, z, .62, .48, .50), (0, h+.65, z-.12, .24, .55, .24), (-.75, h+.18, z, .55, .22, .26), (.75, h+.18, z, .55, .22, .26)], '#c8dcf0', .2, .09, 700)
    for s in (-1, 1):
        p = smooth_path([(s*.35, h, z), (s*w*.55, h*1.03, z+.1), (s*w*.96, h*.72, z+.25), (s*w*1.06, h*.36, z+.3), (s*w*.92, -.5, z+.1)], 22)
        if q.random() < .2:
            p = p[:15]
        o += sausage('Bone', p, thick*np.interp(np.linspace(0, 1, len(p)), [0, .15, .6, 1], [1.25, .95, .90, .72]), two('#6a90b8', '#e8f2ff', 0, 8), 10)
    return o


def abyss_eye(r):
    """It looks at you from the middle of the old ring. The lids close now and then."""
    room = Room('abyss_eye')
    o = ball('Gloss', r, r, r, lambda v: mix('#fff6ee', '#ff8a8a', ease(.3*r, -.9*r, v[:, 2])), 40, 24)
    o += ball('Glow', r*.56, r*.56, r*.24, lambda v: mix('#ff6a10', '#ffe86a', ease(.55*r, .12*r, np.hypot(v[:, 0], v[:, 1]))), 36, 12).move(0, 0, r*.81)
    o += ball('Void', r*.105, r*.42, r*.10, '#000000', 20, 12).move(0, 0, r*1.0)+ball('Glow', r*.13, r*.13, r*.05, '#ffffff', 16, 8).move(-r*.23, r*.27, r*.97)
    room.node('Ball'); room.put(o, 'Ball')
    for name, s in (('Upper', 1), ('Lower', -1)):
        room.node(name)
        lid = ball('Skin', r*1.07, r*1.07, r*1.07, two('#4a2a8e', '#9a6af0', 0, r), 34, 10, 0., 1.)
        lid += sausage('Skin', [(r*1.09*cos(pi+pi*i/24), 0, -r*1.09*sin(pi+pi*i/24)) for i in range(25)], r*.105, '#b088fa', 12)
        for i in range(5):
            a = pi+pi*(i+1.)/6
            lid += turned_('Skin', [(r*.085, 0), (r*.07, r*.16), (0, r*.34)], '#5a34a8', 12, 8).turn(x=pi/2).turn(y=pi/2-a+pi).move(r*1.12*cos(a), r*.03, -r*1.12*sin(a))
        room.put(lid if s > 0 else lid.size(1, -1, 1), name)
    room.write('abyss_eye.glb', reach=.3, samples=32)


def abyss():
    r = Room('medusa'); r.put(medusa()); r.write('medusa.glb', bake=False)
    abyss_eye(1.12)
    r = Room('leviathan')
    # You stand inside it.
    for i, (z, w, h) in enumerate(((-13.5, 5.2, 7.6), (-10.6, 6.4, 8.6), (-7.9, 7.3, 9.3), (-3.6, 7.9, 9.8), (.6, 8.2, 10.), (4.8, 8.2, 10.), (9.0, 7.8, 9.7), (13.0, 6.8, 9.0))):
        r.put(rib(z, w, h, .42, i+1))
    r.put(sausage('Bone', smooth_path([(0, 7.0, -17), (0, 8.7, -10.6), (0, 9.9, 0), (0, 9.8, 7), (0, 8.7, 15)], 24), .34, '#a8c4e0', 10))
    r.write('leviathan.glb', reach=.9, samples=32)


def kelp_tree(h, blades):
    """One strand of giant kelp, long enough to leave the picture."""
    p = smooth_path([(0, -.1, 0), (.25, h*.25, .18), (-.22, h*.5, -.1), (.20, h*.75, .15), (-.1, h, 0)], 24)
    lo, hi = '#8a7a1c', '#e8d85a'
    o = tube('Leaf', p, np.linspace(.090, .045, 25), two('#6a5a14', '#c8b440', 0, h), 7)
    for i in range(blades):
        t = (i+.8)/blades; at = p[min(24, int(t*24))]; a = i*2.399963
        l = 1.25*(1.1-.35*t)
        o += fat_leaf('Leaf', l, .34, .07, lambda v, l=l: mix(lo, hi, ease(.1, l, np.linalg.norm(v, axis=1))), .75, 5, 6).turn(x=1.05).turn(y=a).move(*at)
        out = np.array([sin(a), 0, cos(a)])
        o += ball('Leaf', .085, .10, .085, '#ffd84a', 7, 5).move(*(at+out*.12+(0, .02, 0)))
    return o


def forest():
    r = Room('kelp_tree'); r.put(kelp_tree(10.5, 20)); r.write('kelp_tree.glb', reach=.3, samples=32)


if __name__ == '__main__':
    import sys
    for name in sys.argv[1:] or ['abyss', 'forest']:
        globals()[name]()
