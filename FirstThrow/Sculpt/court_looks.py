# What only one look of Moon Court has. Blood Moon: spider lilies, round crows, bats and trees that curl. Blossom Court: cherry trees and petals on the lake.
from toy import *
from court import WATER, on, CZ


def lily(h):
    """A red spider lily: a bare stem, fat petals that curl right back, and whiskers with a ball on the end."""
    o = sausage('Leaf', smooth_path([(0, -.05, 0), (.02, h*.5, .01), (0, h, 0)], 6), .020, two('#4a1a3a', '#8a2440', 0, h), 7)
    for i in range(7):
        a = tau*i/7
        d = np.array([cos(a), 0, sin(a)])
        curl = [d*.01+(0, h, 0), d*.09+(0, h+.060, 0), d*.17+(0, h+.052, 0), d*.205+(0, h-.010, 0), d*.165+(0, h-.050, 0)]
        o += sausage('Petal', curl, [.022, .036, .040, .034, .024], lambda v, h=h: mix('#c4102c', '#ff5a5a', ease(.02, .20, np.hypot(v[:, 0], v[:, 2]))), 8, 8)
        b = a+tau/14; d = np.array([cos(b), 0, sin(b)])
        w = [d*.02+(0, h+.02, 0), d*.13+(0, h+.10, 0), d*.22+(0, h+.20, 0)]
        o += sausage('Petal', w, .0075, '#ff7a6a', 5, 5)+ball('Petal', .022, .022, .022, '#ffd27a', 8, 6).move(*w[-1])
    return o+ball('Petal', .040, .034, .040, '#ff8a5a', 10, 7).move(0, h+.03, 0)


def crow():
    """A round crow. It sits on a post and looks at you."""
    ink = lambda v: mix('#1c1030', '#5a3a78', ease(-.05, .30, v[:, 1]))
    o = blob('Gloss', [(0, .13, -.01, .115, .115, .125), (0, .27, .035, .098), (0, .10, -.13, .055, .040, .090)], ink, .05, .018, 1300)
    for s in (-1, 1):
        o += ball('Gloss', .030, .085, .100, two('#160c28', '#46306a', -.08, .08), 14, 9).turn(x=-.35).move(s*.112, .14, -.02)
        o += ball('Glow', .030, .030, .018, '#ff3a1c', 14, 9).turn(y=s*.42).move(s*.046, .285, .112)+ball('Gloss', .010, .020, .010, '#120410', 8, 6).turn(y=s*.42).move(s*.050, .284, .128)
        o += sausage('Gloss', [(s*.012, .298, .128), (s*.046, .322, .122), (s*.084, .336, .092)], .0135, '#120a22', 7)
        o += sausage('Gloss', [(s*.045, .03, .02), (s*.045, .006, .05)], .014, '#ff9a3c', 7)
    o += turned_('Gloss', [(0, .115), (.012, .095), (.034, .03), (.030, .0), (0, -.01)][::-1], '#ffb03c', 14).turn(x=pi/2).move(0, .252, .118)
    for x in (-.02, .02, 0):
        o += sausage('Gloss', [(x, .355, .03), (x*2.2, .405, .0)], [.016, .009], '#2a1840', 7)
    return o


def bat():
    """Wings along X, flying toward -Z."""
    o = ball('Wing', .050, .046, .060, '#6a1a4a', 14, 9)
    for s in (-1, 1):
        o += sausage('Wing', [(s*.020, .030, -.030), (s*.030, .072, -.040)], [.016, .006], '#8a2a58', 6)
        for x, rx, rz, z in ((.11, .10, .075, .010), (.215, .085, .062, .002), (.310, .070, .046, -.012), (.375, .040, .028, -.030)):
            o += ball('Wing', rx, .014, rz, lambda v: mix('#c42a5a', '#6a1a4a', ease(-.02, .06, v[:, 2])), 14, 6).move(s*x, 0, z)
        o += sausage('Wing', [(s*.04, .004, -.040), (s*.22, .008, -.060), (s*.40, .0, -.040)], [.016, .015, .009], '#4a1038', 6)
    return o


def curl_tree(h, seed):
    """A bare tree whose branches roll up at the end."""
    q = random.Random(seed)
    c = lambda v: mix('#3a1038', '#9a3a5a', ease(0, h*.9, v[:, 1]))
    trunk = smooth_path([(0, -.06*h, 0), (.06*h, .18*h, 0), (-.05*h, .40*h, .02*h), (.02*h, .62*h, 0)], 12)
    o = sausage('Bark', trunk, np.linspace(.085, .045, 13)*h, c, 12)+ball('Bark', .14*h, .06*h, .14*h, c, 16, 8)
    for i in range(5):
        a = seed+i*2.399963
        d = np.array([cos(a), 0, sin(a)]); root = trunk[[12, 9, 11, 7, 12][i]]
        out, up, k = h*q.uniform(.22, .34), h*q.uniform(.16, .34), h*q.uniform(.060, .085)
        eye = root+d*out+np.array([0, up, 0])
        roll = [eye+d*(-k*(1-t*.75)*cos(t*8.2-.2))+np.array([0, k*(1-t*.75)*sin(t*8.2-.2), 0]) for t in np.linspace(0, 1, 12)]
        o += sausage('Bark', smooth_path([root, root+d*out*.35+np.array([0, up*.25, 0])]+roll, 26), np.linspace(.038, .016, 27)*h, c, 9)
        for j in range(2):
            b = q.uniform(0, tau); s = h*q.uniform(.022, .034)
            o += ball('Petal', s, s, s, '#ff3a4a', 10, 7).move(*(eye+np.array([k*1.3*cos(b), k*1.4*sin(b)-k, k*.6])))
    return o


def sheet(name, shape, **bake):
    r = Room(name)
    r.put(shape)
    r.write('%s.glb' % name, **bake)


def blood():
    sheet('spider_lily', lily(.60), reach=.12, samples=32)
    sheet('crow', crow(), reach=.10, samples=40)
    sheet('bat', bat(), bake=False)
    r = Room('blood_moon')
    for seed, h, x, z, turn in ((21, 5.0, -4.7, -8.4, .4), (24, 5.4, 5.4, -9.0, 2.2), (28, 4.4, -7.7, -2.0, 1.0), (29, 4.2, 7.9, -6.4, 3.0), (33, 3.9, -7.6, 7.2, 1.0)):
        with coarse(.8):
            r.put(curl_tree(h, seed).turn(y=turn).move(x, WATER+.2, z)); r.put(islet(1.25, 1.05, '#5a1230', '#c03a4a', ('#4a1440', '#b04a6a'), seed).move(x, WATER, z))
    r.write('blood_moon.glb', reach=.8, samples=32)


def blossom():
    sheet('cherry', puff_tree(5.2, 71, '#ff8cba', '#fff0f6', ('#7a4a4a', '#c48a7a'), 6), reach=.7, samples=32)
    r = Room('blossom_court')
    # The trees stand on these islets (moon_court.gd).
    for seed, x, z in ((71, -4.9, -8.5), (75, 5.4, -9.1), (73, -7.8, -2.3), (78, -7.7, 7.2), (79, 8.3, -6.9)):
        with coarse(.8):
            r.put(islet(1.35, 1.15, '#4aa84a', '#b8ec7c', seed=seed).move(x, WATER, z))
    # Petals lie on the lake.
    q = random.Random(12)
    for i in range(230):
        a = q.uniform(0, tau); d = 5.0+q.expovariate(.36)
        x, z = d*cos(a), CZ+d*sin(a)*1.05
        if (abs(x) < 2.9 and z > 3.) or d > 15:
            continue
        s = q.uniform(.075, .125)
        r.put(ball('Petal', s, .018, s*.66, q.choice(['#ffb4d0', '#ffe4ee', '#ff94bc']), 9, 4).turn(y=q.uniform(0, tau)).move(x, WATER+.012, z))
    r.write('blossom_court.glb', reach=.7, samples=32)


if __name__ == '__main__':
    import sys
    for name in sys.argv[1:] or ['blood', 'blossom']:
        globals()[name]()
