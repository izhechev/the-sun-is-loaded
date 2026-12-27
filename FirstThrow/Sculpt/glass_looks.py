# What the Glasshouse needs for its night and its winter: mushrooms like lamps, hanging bells, heaps of snow, icicles and a snowman.
from toy import *


def mushroom(cap, dots, stem, gill):
    """Knee to head high, with a fat stem and a cap like a bun."""
    o = turned_('Skin', [(0, 0), (.24, .02), (.20, .30), (.15, .72), (.17, 1.02), (0, 1.10)], two(gill, stem, 0, 1.), 22)
    o += turned_('Skin', [(.16, .98), (.40, .92), (.66, .90), (.70, .97)], gill, 34)
    o += turned_('Crystal', [(.60, .90), (.75, .95), (.77, 1.08), (.64, 1.32), (.36, 1.50), (0, 1.56)], two(mix(cap, '#101040', .35), cap, .90, 1.30), 34)
    for i, (a, u, k) in enumerate(((.2, .35, .15), (1.5, .62, .13), (2.7, .40, .16), (3.9, .66, .12), (5.0, .42, .14), (5.9, .72, .10), (.9, .82, .10), (3.3, .88, .09), (2.1, .04, .13))):
        r, y = .77*sin(u*pi/2)*.97, 1.02+.53*cos(u*pi/2)
        way = np.array([cos(a)*sin(u*1.45), cos(u*1.45), sin(a)*sin(u*1.45)])
        o += ball('Glow', k, k, k*.42, dots, 14, 8).aim((r*cos(a), y, r*sin(a)), way, (0, 1, .1))
    for i in range(3):
        a = 1.+2.1*i
        s = .30+.08*i
        o += turned_('Skin', [(0, 0), (.09, .01), (.07, .30), (0, .34)], stem, 14).size(s*2.2).move(.42*cos(a), 0, .42*sin(a))
        o += turned_('Crystal', [(.05, .26), (.20, .28), (.19, .38), (0, .48)], cap, 20).size(s*2.2).move(.42*cos(a), 0, .42*sin(a))
    return o


def mushrooms():
    for file, *c in (('mushrooms.glb', '#30dcd6', '#e4fffa', '#9df2e2', '#58b8d8'), ('mushrooms_pink.glb', '#ff58c8', '#fff0fc', '#f4c0f0', '#b070e0')):
        r = Room('Mushrooms'); r.put(mushroom(*c)); r.write(file, reach=.5)


def bells():
    """A garland that hangs from the roof: four fat bells with a light in each."""
    r = Room('Bells')
    p = smooth_path([(0, 0, 0), (.07, -.45, .04), (-.06, -.95, -.03), (.03, -1.45, .02)], 18)
    r.put(sausage('Leaf', p, np.linspace(.040, .022, 19), '#2f9a62', 8))
    for i in range(7):
        q = p[2+int(i*2.3)]
        r.put(ball('Leaf', .10, .065, .10, two('#1f8a58', '#7ce8a0', -.05, .06), 12, 8).move(q[0]+.09*sin(i*2.4), q[1]+.03, q[2]+.09*cos(i*2.4)))
    for i, k in enumerate((5, 9, 13, 18)):
        q = p[k]; a = i*2.2
        at = (q[0]+(.17 if i < 3 else 0)*sin(a), q[1]-.10, q[2]+(.17 if i < 3 else 0)*cos(a))
        r.put(turned_('Petal', [(0, .16), (.070, .13), (.105, .02), (.150, -.12), (.175, -.17), (.150, -.185)], two('#ff8ae0', '#b06aff', -.18, .14), 20).move(*at))
        r.put(ball('Glow', .075, .075, .075, '#fff4c8', 14, 10).move(at[0], at[1]-.13, at[2]))
    r.write('night_bells.glb', reach=.3)


def heaps():
    """Snow as it settles in a room without a roof: round, and deep in every corner."""
    r = Room('Frost')
    q = random.Random(12)
    lo, hi = '#b8d2f6', '#ffffff'
    for s in (-1, 1):
        for i in range(9):
            z = -2.4+1.6*i
            k = q.uniform(.34, .62)
            r.put(ball('Snow', k*1.5, k*.62, k*1.1, two(lo, hi, 0, k*.6), 22, 8, 0.).move(s*(3.62+q.uniform(-.12, .22)), -.06, z))
        for x, z, k in ((3.9, -6.7, 1.0), (7.6, -6.7, 1.2), (10.9, -6.6, 1.4), (5.7, -6.9, .8), (9.3, -6.9, .9), (9.6, 5.4, 1.3), (10.2, 9.0, 1.2), (8.6, 2.6, .9)):
            r.put(ball('Snow', k*1.25, k*.72, k*.95, two(lo, hi, 0, k*.7), 26, 9, 0.).move(s*x, -.16, z))
        for x, z, k in ((5.2, -3.6, .8), (6.8, 1.0, .9), (5.8, 6.2, .8), (7.9, -4.4, 1.0)):
            r.put(ball('Snow', k*1.4, k*.34, k*1.1, two(lo, hi, 0, k*.34), 24, 7, 0.).move(s*x, -.17, z))
    r.write('frost_house.glb', reach=.8)


def icicles():
    """Fat drops of ice, a metre and a half of them."""
    r = Room('Icicles')
    q = random.Random(5)
    for i in range(6):
        x = -.62+.25*i; l = (.34, .62, .42, .78, .36, .55)[i]; k = q.uniform(.075, .105)
        r.put(turned_('Gloss', [(0, .05), (k, .02), (k*.96, -l*.25), (k*.55, -l*.72), (0, -l)], two('#ffffff', '#8ed4ff', -l, .05), 14, 16).move(x, 0, q.uniform(-.02, .02)))
    r.write('icicles.glb', reach=.3)


def snowman():
    """Three fat balls and a bad temper."""
    r = Room('Snowman')
    white = lambda lo, hi: two('#bcd4f8', '#ffffff', lo, hi)
    r.put(ball('Snow', .52, .47, .50, white(-.4, .3), 30, 20).move(0, .42, 0)+ball('Snow', .39, .36, .37, white(-.3, .2), 28, 18).move(0, 1.05, 0)+ball('Snow', .30, .29, .29, white(-.2, .15), 26, 18).move(0, 1.56, 0))
    for s in (-1, 1):
        r.put(ball('Glow', .062, .062, .04, '#ffb02a', 14, 10).move(s*.110, 1.60, .262)+ball('Gloss', .030, .046, .03, '#241828', 10, 8).move(s*.106, 1.60, .294))
        r.put(sausage('Gloss', [(s*.045, 1.645, .30), (s*.20, 1.725, .245)], .026, '#3a2440', 8))
        r.put(sausage('Bark', smooth_path([(s*.34, 1.12, 0), (s*.62, 1.32, .06), (s*.80, 1.62, .10)], 8), .042, '#8a5434', 8)+sausage('Bark', [(s*.70, 1.46, .08), (s*.88, 1.44, .14)], .034, '#8a5434', 8))
    r.put(turned_('Skin', [(0, 0), (.062, .01), (.045, .12), (.022, .24), (0, .27)], '#ff8a2a', 14).turn(x=pi/2).move(0, 1.53, .28))
    for i, (x, y) in enumerate(((-.10, 1.425), (-.05, 1.40), (0, 1.392), (.05, 1.40), (.10, 1.425))):
        r.put(ball('Gloss', .020, .020, .018, '#241828', 8, 6).move(x, y, .268-.3*x*x))
    for y in (.90, 1.05, 1.20):
        r.put(ball('Gloss', .038, .038, .025, '#ff5a78', 12, 8).move(0, y, .360-.6*(y-1.05)**2))
    r.put(ring('Cloth', .235, .070, '#ff4a6a', 30, 10).move(0, 1.32, 0)+sausage('Cloth', smooth_path([(.16, 1.30, .20), (.22, 1.08, .34), (.20, .88, .40)], 6), .062, '#ff4a6a', 10))
    r.put(turned_('Gloss', [(0, 0), (.34, .0), (.36, .035), (.22, .06), (.205, .10), (.215, .34), (.18, .39), (0, .40)], '#4a3a78', 28, 44).turn(z=-.16).move(.02, 1.78, 0)+ring('Gloss', .212, .030, '#ff4a6a', 28, 8).turn(z=-.16).move(.035, 1.88, 0))
    r.write('snowman.glb', reach=.5)


if __name__ == '__main__':
    mushrooms(); bells(); heaps(); icicles(); snowman()
