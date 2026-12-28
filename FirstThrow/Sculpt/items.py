# The treasures: one node for each item in Game/items.gd, under the same name without spaces.
# Coins, hearts, pills, the Twinflare and the shield are in treasures.py. Each thing fits into a ball of .27.
from toy import *
from clay import CUT
from vaults import heart

GOLD, CREAM, CORAL, RED, NAVY = '#ffc23c', '#fff4dc', '#ff7a4a', '#f0304a', '#1c1650'


def cone(finish, r, long, colour, tip=.30, n=12):
    """A fat drop that grows up from the origin and ends in a round point."""
    return turned_(finish, [(0, -r*.5), (r*.92, -r*.12), (r, long*.16), (r*(.55+.45*tip), long*.62), (r*tip*.8, long*.93), (0, long)], colour, n, 14)


def rays(r, count, size, colour, finish='Gilt', short=.72, start=0.):
    """A ring of fat rays around +Z, long and short in turn."""
    return group([cone(finish, size*.52, size*(1.5 if i % 2 == 0 else 1.5*short), colour).move(0, r, 0).turn(z=start+tau*i/count) for i in range(count)])


def star(finish, r, colour, points=5, thick=.42, inner=.50):
    """A pillow in the shape of a star, facing +Z."""
    n = points*8
    v = []
    m = 8
    for j in range(m+1):
        a = pi*j/m
        for i in range(n):
            w = tau*i/n+pi/2
            k = r*(inner+(1-inner)*(.5+.5*cos(points*(w-pi/2)))**1.35)
            v.append((k*sin(a)**.62*cos(w), k*sin(a)**.62*sin(w), r*thick*cos(a)))
    f = [(j*n+i, (j+1)*n+i, (j+1)*n+(i+1) % n, j*n+(i+1) % n) for j in range(m) for i in range(n)]
    return make(finish, v, f, colour)


def small_sun(r, body, hot, finish='Glow', n=9):
    return ball(finish, r, r, r, hot, 20, 13)+group([cone('Gilt', r*.34, r*.62, body, n=9).move(0, r*.90, 0).turn(z=tau*i/n) for i in range(n)])


def eclipse(r):
    """A black moon in front of a sun, with one last bead of light."""
    s = ball('Glow', .162, .162, .050, '#c8f6ff', 40, 10).move(0, 0, -.035)
    s += group([cone('Glow', .026 if i % 2 else .034, .062 if i % 2 else .092, '#7fdcff', n=10).move(0, .152, -.035).turn(z=tau*i/14) for i in range(14)])
    s += ball('Gloss', .136, .136, .120, two('#0c0a2c', '#2c2470', -.12, .14), 36, 18)
    s += ball('Glow', .034, .034, .030, '#ffffff', 14, 9).move(.092, .092, .060)
    for x, y, q in ((-.046, .030, .026), (.022, -.052, .034), (-.062, -.046, .017)):
        s += ring('Gloss', q, .0085, '#3a3090', 20, 7).turn(x=pi/2-.30*y/.1, y=.5*x/.1).move(x, y, .108-.9*(x*x+y*y)/.136)
    r.put(s, r.node('SolarEclipse'))


def nova(r):
    """A star that has just gone off: a loud splash, a hot one on top of it and a white heart."""
    s = star('Gloss', .232, lambda v: mix('#ff8a1c', '#ff3a1c', ease(.08, .22, np.hypot(v[:, 0], v[:, 1]))), 9, .36, .52)
    s += star('Gloss', .160, lambda v: mix('#fff08a', '#ffc02a', ease(.05, .15, np.hypot(v[:, 0], v[:, 1]))), 9, .66, .50).turn(z=pi/9)
    s += ball('Glow', .066, .066, .118, '#fff6b0', 22, 13)
    for i in range(6):
        a = tau*i/6+.35; k = .238 if i % 2 else .222
        s += ball('Glow', .019-.005*(i % 2), .019-.005*(i % 2), .019-.005*(i % 2), '#ffb040', 12, 8).move(k*cos(a), k*sin(a), .02*(-1)**i)
    r.put(s, r.node('Supernova'))


def triple(r):
    """Three suns that hold each other."""
    s = ring('Gilt', .108, .024, GOLD, 36, 10).turn(x=pi/2)
    for i, (hot, body) in enumerate((('#ffe05a', '#ff8a1c'), ('#fff0a0', '#ffb21e'), ('#ffc83a', '#ff6a2a'))):
        a = pi/2+tau*i/3
        s += small_sun(.076, body, hot, n=9).turn(z=.4*i).move(.128*cos(a), .128*sin(a)-.012, .012)
    r.put(s, r.node('TripleSun'))


def fat(r):
    """A sun that had a big lunch."""
    s = ball('Gloss', .178, .158, .150, two('#ff9a1c', '#ffd84a', -.14, .12), 40, 20)
    s += group([ball('Gloss', .038, .045, .036, '#ff7a22', 14, 9).move(0, .198, -.01).turn(z=tau*(i+.5)/11) for i in range(11)]).size(1.04, .93, 1)
    for k in (-1, 1):
        # Happy, closed eyes and full cheeks.
        s += sausage('Gloss', [(k*.098, .030, .127), (k*.082, .052, .137), (k*.060, .056, .142), (k*.040, .034, .147)], .0098, '#5a2010', 8, 8)
        s += ball('Gloss', .036, .029, .020, '#ff8a7a', 16, 9).move(k*.108, -.014, .117)
    s += sausage('Gloss', [(-.044, -.022, .147), (-.024, -.044, .146), (0, -.050, .146), (.024, -.044, .146), (.044, -.022, .147)], .0098, '#5a2010', 8, 10)
    r.put(s.move(0, -.004, 0), r.node('FatSun'))


def coffee(r):
    """A small strong one."""
    c = turned_('Gloss', [(0, -.125), (.070, -.122), (.100, -.085), (.122, -.020), (.130, .045), (.124, .058), (.112, .052), (.106, .020), (0, .014)], two('#e8443a', '#ff7a5a', -.12, .06), 34, 40)
    c += ring('Gilt', .124, .012, GOLD, 40, 9).move(0, .055, 0)
    c += ball('Gloss', .110, .016, .110, lambda v: mix('#5a2a14', '#c88a4a', ease(.060, .104, np.hypot(v[:, 0], v[:, 2]))), 30, 7).move(0, .034, 0)
    c += tube('Gloss', smooth_path([(.108, .030, 0), (.172, .036, 0), (.188, -.018, 0), (.150, -.062, 0), (.098, -.060, 0)], 18), .020, '#ff7a5a', 11)
    c += turned_('Gloss', [(0, -.150), (.110, -.148), (.178, -.120), (.186, -.106), (.172, -.104), (.100, -.128), (0, -.130)], two(CREAM, '#ffffff', -.15, -.10), 36, 30)
    c += small_sun(.024, GOLD, '#fff2b4', n=8).move(0, -.030, .122)
    # One fat curl of steam.
    c += sausage('Gloss', smooth_path([(-.030, .070, 0), (.016, .108, 0), (-.030, .152, 0), (.022, .200, 0), (.008, .236, 0)], 26), np.interp(np.linspace(0, 1, 27), [0, .35, .75, 1], [.012, .026, .021, .008]), two('#ffe8d8', '#ffffff', .07, .16), 14)
    r.put(c.turn(x=.30).move(0, -.030, 0), r.node('Espresso'))


def lens(r):
    """A magnifying glass that catches a sunbeam."""
    s = ring('Gilt', .122, .026, GOLD, 46, 13).turn(x=pi/2)
    s += ball('Glass', .112, .112, .034, '#ffffff', 34, 11)
    s += star('Glow', .040, '#fff6c0', 4, .30, .30).move(.012, .010, 0)
    h = turned_('Gilt', [(0, -.118), (.030, -.120), (.034, -.140), (.026, -.156), (0, -.158)], GOLD, 20, 14)
    h += turned_('Gloss', [(0, -.150), (.030, -.152), (.040, -.190), (.036, -.250), (.024, -.272), (0, -.276)], two('#5a2ad0', '#9a6aff', -.28, -.16), 22, 24)
    r.put((s+h).turn(z=.66).move(-.052, .062, 0), r.node('MagnifyingGlass'))


def big_heart(r):
    """A heart with wings."""
    s = heart().size(.170, .170, .195).finish('Gloss').tint(lambda v, c: mix('#e0184a', '#ff6a86', ease(-.15, .15, v[:, 1])))
    for k in (-1, 1):
        for j, (long, lean, y) in enumerate(((.155, .62, .052), (.128, 1.05, .018), (.096, 1.50, -.012))):
            s += ball('Gloss', .036-.004*j, long*.5, .026, two(CREAM, '#ffffff', -.05, .05), 14, 11).move(0, long*.5, 0).turn(z=-k*lean).move(k*.118, y, -.034+.006*j)
    s += ring('Gilt', .052, .013, GOLD, 26, 9).turn(x=.42).move(0, .182, 0)
    r.put(s.move(0, -.016, 0), r.node('BigHeart'))


def magnet(r):
    """A fat red horseshoe with bright ends."""
    path = [(-.098, .150, 0), (-.100, .060, 0)]+[(-.100*cos(pi*i/14), -.030-.100*sin(pi*i/14), 0) for i in range(15)]+[(.100, .060, 0), (.098, .150, 0)]
    s = tube('Gloss', smooth_path(path, 44), .050, lambda v: mix('#ff3a4a', '#fff6e8', ease(.076, .080, v[:, 1])), 18)
    for k in (-1, 1):
        s += ball('Gloss', .050, .016, .050, '#ffffff', 18, 7).move(k*.098, .150, 0)
        s += ring('Gilt', .049, .010, GOLD, 26, 8).move(k*.099, .078, 0)
        for j in range(2):
            a = (.35+.75*j)
            s += star('Glow', .026-.006*j, '#fff0a0', 4, .4, .30).move(k*(.060+.050*j), .206+.018*j, 0)
    r.put(s.turn(z=.26).move(.010, -.030, 0), r.node('Magnet'))


def clover(r):
    """Four fat hearts on a stalk."""
    s = Shape()
    for i in range(4):
        leaf = heart(44, 16).size(.066, .066, .062).finish('Leaf').tint(lambda v, c: mix('#1fae52', '#8cf07a', ease(-.05, .06, v[:, 1])))
        s += leaf.move(0, .074, 0).turn(z=tau*i/4+pi/4)
        s += sausage('Leaf', [(0, .030, .034), (0, .070, .040), (0, .104, .034)], [.008, .007, .004], '#b8ffa0', 7, 6).turn(z=tau*i/4+pi/4)
    s += ball('Gilt', .026, .026, .024, GOLD, 16, 9).move(0, 0, .030)
    s += sausage('Leaf', smooth_path([(0, -.020, -.01), (.022, -.100, -.01), (-.004, -.170, 0), (.034, -.220, .01)], 14), np.linspace(.017, .012, 15), '#2fbe5c', 10)
    r.put(s.move(0, .042, 0), r.node('LuckyClover'))


def springs(r):
    """Wound up and ready."""
    turns, n = 3.6, 86
    coil = [(.098*cos(tau*turns*i/n), -.118+.236*i/n, .098*sin(tau*turns*i/n)) for i in range(n+1)]
    s = tube('Gilt', coil, .0215, two('#28c8d8', '#a0fff0', -.12, .12), 11)
    for y, c in ((-.142, '#ff5a8a'), (.142, '#ff8ab0')):
        s += turned_('Gloss', [(0, -.026), (.110, -.026), (.136, -.006), (.136, .008), (.110, .026), (0, .026)], c, 34, 26).move(0, y, 0)
        s += ring('Gloss', .134, .010, CREAM, 36, 8).move(0, y, 0)
    s += star('Glow', .044, '#fff2a0', 5, .30, .52).turn(x=-pi/2).move(0, .172, 0)
    r.put(s.turn(z=-.20, x=.24), r.node('Springs'))


def shoes(r):
    """One fat sneaker, with a wing on its heel."""
    c = Clay((-.30, -.16, -.14), (.30, .20, .14), .0066)
    c.rope([(-.130, -.045, 0), (-.03, -.052, 0), (.080, -.064, 0), (.150, -.070, 0)], [.080, .078, .074, .066], k=.05, n=18)
    c.rope([(-.128, .000, 0), (-.112, .080, 0)], [.076, .066], k=.05, n=8)
    c.egg((.152, -.066, 0), (.082, .058, .080), k=.03)
    c.egg((-.106, .150, 0), (.052, .060, .044), k=.018, op=CUT)
    h = lighten(c.hide(0).smooth(3), 2600)
    body = lambda v: np.where((v[:, 0] > .098)[:, None], mix(CREAM, '#ffffff', ease(-.10, -.02, v[:, 1])), mix('#d81f7a', '#ff6ab4', ease(-.08, .10, v[:, 1])))
    s = make('Gloss', h.v, [tuple(q) for q in h.f.tolist()], body)
    t = np.linspace(0, tau, 40, endpoint=False)
    line = lambda k, y: [(.014+k*.214*cos(a), y-.012*cos(a), k*(.086+.006*cos(a))*sin(a)) for a in t]
    s += tube('Gloss', line(1., -.116), .030, CREAM, 12, True)+tube('Gloss', line(1.02, -.098), .0085, '#38c8ff', 8, True)
    s += ball('Gloss', .196, .026, .078, CREAM, 34, 6).move(.014, -.122, 0)
    for i, (x, y) in enumerate(((.056, .024), (.012, .052), (-.030, .082))):
        s += sausage('Gloss', [(x-.010, y-.030, -.060), (x+.006, y+.012, -.026), (x+.008, y+.018, 0), (x+.006, y+.012, .026), (x-.010, y-.030, .060)], .0098, '#ffffff', 9, 12)
    s += ball('Gloss', .030, .050, .040, '#ff4a9a', 14, 9).turn(z=.5).move(-.050, .112, 0)
    for k in (-1, 1):
        for j, (long, lean) in enumerate(((.110, .55), (.092, .95), (.070, 1.38))):
            s += ball('Gilt', .020-.002*j, long*.5, .013, '#ffd86a', 12, 9).move(0, long*.5, 0).turn(z=lean).move(-.130, .022-.022*j, k*.078)
    r.put(s.turn(y=-.42, z=.13).move(.008, .010, 0), r.node('Sneakers'))


def ice(r):
    """A cold block with bubbles in it, already melting a little."""
    s = bun('Crystal', .270, .270, .270, lambda v: mix('#1c86dc', '#9ae4ff', ease(-.16, .16, v[:, 1]+.45*v[:, 0])), .42, 13, .02)
    s += ball('Gloss', .172, .026, .150, '#7cd0ff', 30, 7).move(.01, -.140, .02)
    for x, y, z, q in ((.070, .055, .139, .022), (.032, .088, .139, .013), (-.070, -.060, .139, .017), (.139, -.030, .050, .018), (-.139, .060, .040, .016), (.139, .070, -.020, .012)):
        s += ball('Gloss', q if abs(x) < .13 else .006, q, q if abs(z) < .13 else .006, '#ffffff', 14, 8).move(x, y, z)
    # A drop runs down the front.
    s += turned_('Gloss', [(0, -.042), (.018, -.034), (.022, -.016), (.010, .014), (0, .034)], '#ffffff', 14, 12).size(1, 1, .5).move(-.030, -.030, .139)
    r.put(s.turn(x=.42, y=.62).move(0, .006, 0), r.node('IceCube'))


def fang(r):
    """A tooth on a chain. There is still something on it."""
    path = smooth_path([(-.030, .100, 0), (-.026, .020, 0), (.004, -.070, 0), (.066, -.150, 0)], 26)
    t = np.linspace(0, 1, 27)
    s = tube('Bone', path, .068*(1-t**1.7)**.72+.010, lambda v: mix('#ffffff', '#ffe2a8', ease(.02, .11, v[:, 1])), 20)
    s += ball('Bone', .0105, .0105, .0105, '#ffffff', 9, 6).move(*path[-1])
    s += turned_('Gilt', [(0, .066), (.082, .070), (.088, .092), (.078, .128), (.040, .152), (0, .156)], GOLD, 28, 26).move(-.030, 0, 0)
    s += ball('Crystal', .032, .032, .024, '#ff2a4a', 18, 10).move(-.030, .106, .078)
    s += ring('Gilt', .036, .012, GOLD, 26, 9).turn(x=pi/2).move(-.030, .186, 0)
    s += turned_('Gloss', [(0, -.044), (.020, -.036), (.024, -.016), (.012, .014), (0, .036)], '#ff1f3e', 16, 14).move(.076, -.196, 0)
    r.put(s.move(-.002, .012, 0), r.node('VampireFang'))


def cactus(r):
    """Small, round and in a bad mood."""
    p = pot(.092, .110, two('#c8502a', '#ff8a5a', 0, .1), '#ffa070').move(0, -.235, 0)
    green = two('#1f9a56', '#7ae878', -.14, .14)
    def ribs(v):
        a = np.arctan2(v[:, 2], v[:, 0]); k = 1-.075*(.5-.5*np.cos(a*9))
        return v*np.c_[k, np.ones(len(v)), k]
    s = ball('Leaf', .100, .140, .100, green, 45, 18).bend(ribs).move(0, .000, 0)
    for k, y, up in ((-1, -.006, .078), (1, .030, .066)):
        s += sausage('Leaf', smooth_path([(k*.080, y-.012, 0), (k*.146, y-.006, 0), (k*.158, y+.034, 0), (k*.156, y+up, 0)], 12), .034, green, 14)
    q = random.Random(3)
    for i in range(34):
        y = q.uniform(-.09, .115); a = i*2.399963
        k = .100*sqrt(max(0, 1-(y/.140)**2))
        if sin(a) > .35 and -.05 < y < .07 and abs(cos(a)) < .8:
            continue
        d = np.array([cos(a), y/.14*.6, sin(a)]); d /= np.linalg.norm(d)
        s += cone('Gloss', .0072, .032, '#fffbe8', .2, 6).turn(x=pi/2).aim((k*cos(a), y, k*sin(a)), d, (0, 1, 0))
    for k in (-1, 1):
        s += ball('Gloss', .0125, .0165, .009, '#1a1438', 12, 8).move(k*.034, .016, .096)
        s += ball('Gloss', .0042, .0050, .004, '#ffffff', 7, 5).move(k*.034-.004, .023, .104)
        s += sausage('Gloss', [(k*.056, .054, .088), (k*.018, .036, .099)], .0085, '#0f5a34', 8)
    s += sausage('Gloss', [(-.020, -.030, .098), (0, -.020, .101), (.020, -.030, .098)], .0070, '#1a1438', 7, 8)
    s += flower(.060, '#ff5aa8', '#ffe05a', 6, .30).move(.004, .128, 0)
    r.put((p+s).move(0, .040, 0).size(.94), r.node('Cactus'))


def prism(r):
    """Light goes in on one side and comes out in colours."""
    n, m = 60, 10
    a = np.linspace(0, tau, n, endpoint=False)+pi/2
    # A triangle with round corners, as a pillow.
    k = np.cos(pi/3)/np.cos((a-pi/2+pi/3) % (tau/3)-pi/3)
    line = .172*np.c_[np.cos(a), np.sin(a)]*k[:, None]
    for _ in range(5):
        line = .5*line+.25*(np.roll(line, 1, 0)+np.roll(line, -1, 0))
    v = []
    for j in range(m+1):
        w = pi*j/m
        for x, y in line:
            q = sin(w)**.34
            v.append((x*q, y*q, .082*cos(w)))
    f = [(j*n+i, (j+1)*n+i, (j+1)*n+(i+1) % n, j*n+(i+1) % n) for j in range(m) for i in range(n)]
    s = make('Crystal', v, f, lambda v: mix('#a884ff', '#ffffff', ease(-.10, .14, v[:, 1]+.4*v[:, 0])))
    edge = [(x*1.0, y*1.0, .0) for x, y in line]
    s += tube('Gilt', edge, .0145, GOLD, 9, True)
    s += sausage('Glow', [(-.262, -.052, 0), (-.090, .004, 0)], .0135, '#ffffff', 9)
    for i, c in enumerate(('#ff4a5a', '#ffa030', '#ffe85a', '#5aec7a', '#4aa8ff', '#a86aff')):
        y0, y1 = .032-.0125*i, .070-.040*i
        s += sausage('Gloss', smooth_path([(.066, y0, 0), (.150, (y0+y1)/2+.010, 0), (.250, y1-.020, 0)], 12), np.linspace(.0085, .0205, 13), c, 10)
    r.put(s.move(-.004, .006, 0), r.node('Prism'))


def chili(r):
    """Red, bent and very bright."""
    path = smooth_path([(-.120, .118, 0), (-.058, .060, 0), (.004, -.022, 0), (.060, -.104, 0), (.150, -.142, 0), (.214, -.118, 0)], 34)
    t = np.linspace(0, 1, 35)
    w = np.interp(t, [0, .10, .30, .62, .88, 1], [.050, .067, .070, .050, .024, .007])
    s = sausage('Gloss', path, w, lambda v: mix('#ff2a1c', '#ffb02a', ease(.10, .24, v[:, 0]-.25*v[:, 1])), 20)
    cap = turned_('Leaf', [(0, .034), (.030, .034), (.064, .010), (.070, -.018), (.056, -.022), (0, -.010)], '#3cc85a', 22, 22)
    cap += group([ball('Leaf', .021, .034, .014, '#3cc85a', 10, 7).move(0, -.030, .062).turn(y=tau*i/6) for i in range(6)])
    cap += sausage('Leaf', smooth_path([(0, .024, 0), (.006, .064, 0), (.036, .100, 0)], 8), np.linspace(.017, .013, 9), '#5ae070', 10)
    d = path[0]-path[2]
    s += cap.turn(z=math.atan2(d[1], d[0])-pi/2).move(*(path[0]+d*.10))
    # Two small flames say what it does.
    drop = lambda k, c: turned_('Glow', [(0, -.040), (.026, -.030), (.031, -.006), (.017, .024), (0, .054)], c, 14, 14).size(k)
    for x, y, k in ((.128, -.030, 1.05), (.190, -.012, .72)):
        s += drop(k, '#ff7a1c').move(x, y, 0)+drop(k*.55, '#fff0a0').move(x, y-.012*k, .012)
    r.put(s.move(-.034, .010, 0), r.node('Chili'))


def baby(r):
    """A sun that has only just risen. It has a curl and a dummy, and it means business."""
    s = ball('Gloss', .150, .145, .140, two('#ffa21e', '#ffe06a', -.12, .11), 36, 19)
    s += group([ball('Gloss', .030, .040, .030, '#ff8a2a', 12, 9).move(0, .172, -.012).turn(z=tau*(i+.5)/10) for i in range(10)])
    for k in (-1, 1):
        s += ball('Gloss', .034, .044, .020, '#ffffff', 16, 10).move(k*.052, .032, .124)+ball('Gloss', .019, .028, .012, '#1c1650', 12, 8).move(k*.050, .030, .142)+ball('Gloss', .007, .008, .004, '#ffffff', 7, 5).move(k*.050-.007, .040, .153)
        s += ball('Gloss', .028, .020, .012, '#ff7a6a', 14, 8).move(k*.098, -.014, .102)
        s += sausage('Gloss', [(k*.090, .092, .108), (k*.040, .076, .128)], .0085, '#a8481c', 8)
    s += ball('Gloss', .046, .032, .014, '#38d0e8', 20, 8).move(0, -.046, .140)+ring('Gloss', .024, .0085, '#ffffff', 22, 8).turn(x=pi/2-.3).move(0, -.066, .160)+ball('Gloss', .013, .013, .012, '#ffffff', 10, 7).move(0, -.046, .156)
    s += sausage('Gloss', smooth_path([(0, .138, .030), (.012, .188, .044), (.044, .200, .040), (.046, .170, .036), (.026, .166, .036)], 20), np.linspace(.014, .009, 21), '#ff8a2a', 9)
    r.put(s, r.node('BabySun'))


def butter(r):
    """A stick of it, already a little soft, with one slice cut off."""
    s = turned_('Gloss', [(0, -.120), (.130, -.118), (.205, -.098), (.215, -.082), (.195, -.080), (.120, -.098), (0, -.100)], two('#3aa8e8', '#a8e8ff', -.12, -.08), 38, 30).size(1.12, 1, .82)
    s += ring('Gilt', .208, .008, GOLD, 40, 7).size(1.12, 1, .82).move(0, -.084, 0)
    gold = two('#ff9c00', '#ffd84a', -.09, .08)
    s += bun('Gloss', .250, .150, .150, gold, .42, 10, .05).move(.030, -.016, 0)
    s += bun('Gloss', .042, .146, .148, gold, .46, 8, .03).turn(z=.52).move(-.150, -.028, 0)
    s += blob('Gloss', [(.030, -.088, 0, .150, .018, .098), (.130, -.090, .050, .060, .015, .044), (-.070, -.090, .050, .070, .015, .046), (-.150, -.092, -.010, .050, .013, .070)], '#ffb81c', .03, .012, 700)
    for x, y in ((-.02, .056), (.07, .058)):
        s += ball('Gloss', .030, .007, .010, '#fffbe0', 12, 6).move(x, y, .036)
    s += sausage('Gloss', smooth_path([(.150, .030, .050), (.158, -.030, .058), (.156, -.066, .058)], 10), np.interp(np.linspace(0, 1, 11), [0, .7, 1], [.018, .014, .020]), '#ffc42a', 10)
    r.put(s.turn(x=.34).move(0, .020, 0), r.node('Butter'))


def cob(r):
    """Three rows more than you can eat."""
    s = ball('Gloss', .070, .200, .070, '#ff9000', 22, 14)
    rows, n = 13, 11
    for j in range(rows):
        t = (j+.5)/rows*2-1
        k = .078*sqrt(max(0, 1-(t*.98)**2))**.62
        for i in range(n):
            a = tau*(i+.5*(j % 2))/n
            q = .0195*(.62+.38*sqrt(max(0, 1-t*t)))
            s += ball('Gloss', q, q*.86, q*.80, '#ffc000' if (i*3+j*5) % 7 else '#ffe88a', 8, 6).move(0, .200*t, k).turn(y=a)
    s = s.move(0, .040, 0)
    for i, (turn, lean, long) in enumerate(((.5, .52, .30), (2.4, .60, .27), (4.5, .56, .29), (1.4, .34, .22), (3.5, .34, .22))):
        s += fat_leaf('Leaf', long, .130, .030, two('#168a3a', '#7ce05a', -.16, .10), lean, 10, 11, .5).turn(y=turn).move(.030*sin(turn), -.180, .030*cos(turn))
    s += sausage('Leaf', [(0, -.150, 0), (.006, -.215, 0), (.018, -.250, 0)], [.036, .026, .022], '#7ad060', 12)
    r.put(s.turn(z=-.42).move(-.010, .010, 0).size(.94), r.node('CornCob'))


def chart(r):
    """X marks the spot. Somebody has sat on it."""
    w, h = .200, .140
    def at(u, v):
        x = (u*2-1)*w; y = (v*2-1)*h
        return (x, y, .020*sin(u*9.)*.6-.055*(u*2-1)**2+.03)
    s = grid('Cloth', at, 26, 12, lambda v: mix('#e8b878', '#ffe6b0', ease(-.12, .13, v[:, 1]+.05*np.sin(v[:, 0]*24))))
    s += grid('Cloth', lambda u, v: tuple(np.array(at(1-u, v))-np.array([0, 0, .012])), 26, 12, '#d8a060')
    z = lambda x: .020*sin((x/w+1)/2*9.)*.6-.055*(x/w)**2+.03
    for k in (-1, 1):
        s += lathe('Cloth', [(.001, -h-.022), (.030, -h-.022), (.036, -h-.012), (.036, h+.012), (.030, h+.022), (.001, h+.022)], '#ffd89a', 20).move(k*(w+.010), 0, z(k*w)+.004)
        s += ring('Gloss', .030, .0085, '#b8743a', 18, 7).move(k*(w+.010), h+.022, z(k*w)+.004)+ring('Gloss', .030, .0085, '#b8743a', 18, 7).move(k*(w+.010), -h-.022, z(k*w)+.004)
    path = [(-.150, -.090), (-.110, -.040), (-.060, -.052), (-.016, -.010), (.010, .044), (.060, .052)]
    for i, p in enumerate(smooth_path([(*q, 0) for q in path], 9)):
        s += ball('Gloss', .0115, .0115, .008, '#8a3a1c', 9, 6).move(p[0], p[1], z(p[0])+.004)
    for a in (pi/4, -pi/4):
        s += sausage('Gloss', [(.112-.034*cos(a), .058-.034*sin(a), z(.112)+.010), (.112+.034*cos(a), .058+.034*sin(a), z(.112)+.010)], .0125, RED, 9)
    s += small_sun(.024, GOLD, '#fff0a0', n=8).move(-.128, .078, z(-.128)+.010)
    for x, y in ((.060, -.076), (.096, -.064), (.130, -.080)):
        s += ball('Gloss', .022, .026, .010, '#3aa86a', 10, 7).move(x, y, z(x)+.004)
    r.put(s.turn(x=-.16, z=-.10), r.node('TreasureMap'))


def piggy(r):
    """Round, pink and expecting a coin."""
    pink = two('#ff6a9a', '#ffc0d4', -.14, .13)
    s = ball('Gloss', .185, .150, .145, pink, 40, 22)
    for x in (-.095, .095):
        for z in (-.070, .070):
            s += pill('Gloss', .038, .125, '#ff6a9a', 14).move(x, -.194, z)
    s += ball('Gloss', .072, .064, .052, '#ff8ab0', 24, 13).turn(y=pi/2).move(.178, -.010, 0)
    for k in (-1, 1):
        s += ball('Gloss', .008, .017, .010, '#c83a6a', 9, 6).move(.226, -.008, k*.020)
        s += ball('Gloss', .013, .020, .013, '#2a1438', 11, 8).move(.148, .056, k*.070)+ball('Gloss', .005, .006, .005, '#ffffff', 7, 5).move(.156, .064, k*.074)
        s += ball('Gloss', .044, .058, .018, '#ff7aa4', 14, 9).turn(x=k*.5, z=-.35).move(.078, .142, k*.084)
        s += ball('Gloss', .020, .015, .012, '#ff5a8a', 10, 7).move(.150, .010, k*.100)
    s += sausage('Gloss', smooth_path([(-.176, .020, 0), (-.212, .034, .012), (-.222, .064, 0), (-.200, .070, -.014), (-.196, .046, -.004), (-.226, .036, .006)], 22), .0105, '#ff6a9a', 9)
    s += bun('Gloss', .080, .012, .020, '#8a2a4a', .9, 6).move(-.010, .148, 0)
    coin = lathe('Gilt', [(0, -.010), (.056, -.010), (.062, 0), (.056, .010), (0, .010)], GOLD, 30).turn(x=pi/2)+star('Gilt', .030, '#ffe08a', 5, .3, .5).move(0, 0, .008)
    s += coin.move(-.010, .198, 0)
    r.put(s.turn(y=-.62).move(0, .010, 0), r.node('PiggyBank'))


def egg(r):
    """Warm. Something in there gives you a second go."""
    line = [(0, -.170), (.080, -.160), (.136, -.090), (.144, -.010), (.112, .092), (.060, .154), (0, .172)]
    s = turned_('Gloss', line, two('#ff4a1c', '#ffc23a', -.15, .14), 40, 34)
    q = random.Random(4)
    # Tongues of fire painted on the shell.
    for i in range(7):
        a = tau*i/7
        for k, (tone, size) in enumerate((('#ffe05a', 1.), ('#fff6c8', .52))):
            t = ball('Glow' if k else 'Gloss', .026*size, .062*size, .010, tone, 12, 9)
            y = -.052-.020*(i % 2)
            t = t.turn(x=-.16).move(0, y, .134+.006*k)
            s += t.turn(y=a)
        s += ball('Gloss', .014, .020, .008, '#ff8a1c', 9, 6).turn(x=-.55).move(0, .078, .114).turn(y=a+.45)
    # A nest of flames.
    for i in range(9):
        a = tau*i/9; h = .110+.034*(i % 3)
        flame = turned_('Glow', [(0, -.030), (.030, -.018), (.034, .010), (.020, h*.55), (0, h)], two('#ff5a14', '#ffd24a', 0, h*.8), 12, 12)
        s += flame.turn(x=.62).move(0, -.176, .104).turn(y=a)
    s += ring('Gloss', .098, .034, '#a8481c', 30, 9).move(0, -.190, 0)
    r.put(s.move(0, .030, 0).size(.98), r.node('PhoenixEgg'))


def umbrella(r):
    """It has holes in the weather."""
    n, m = 40, 9
    tones = ('#ff4a6a', '#fff4dc', '#38b8ff', '#ffd23f', '#ff4a6a', '#fff4dc', '#38b8ff', '#ffd23f')
    def at(u, v):
        a = tau*u; seg = (u*8) % 1
        dip = 1-.055*(1-abs(seg*2-1))*v**2
        rad = .235*sin(v*1.42)*(.90+.10*abs(seg*2-1)**.5*v+.0)
        return (rad*cos(a), .150*cos(v*1.42)*1.0-.030*(1-abs(seg*2-1)**2)*v**3+.02, -rad*sin(a))
    s = Shape()
    for k in range(8):
        s += grid('Cloth', lambda u, v, k=k: at((k+u)/8, max(.02, v)), 7, m, tones[k])+grid('Cloth', lambda u, v, k=k: tuple(np.array(at((k+1-u)/8, max(.02, v)))-np.array([0, .010, 0])), 7, m, mix(tones[k], '#3a2a6a', .35))
        rib = [at(k/8, t) for t in np.linspace(.03, 1, 9)]
        s += tube('Gilt', rib, .0062, GOLD, 7)+ball('Gilt', .012, .012, .012, GOLD, 9, 7).move(*at(k/8, 1.))
    s += turned_('Gilt', [(0, .156), (.018, .160), (.014, .184), (.005, .206), (0, .208)], GOLD, 14, 12)
    stick = [(0, .150, 0), (0, -.060, 0), (0, -.170, 0)]+[(.034-.034*cos(pi*i/10), -.172-.036*sin(pi*i/10), 0) for i in range(1, 11)]+[(.068, -.150, 0)]
    s += tube('Gilt', [(0, .150, 0), (0, -.090, 0)], .0095, '#ffe08a', 9)
    s += sausage('Gloss', smooth_path(stick[1:], 30), .0155, '#ff7a4a', 11)
    r.put(s.turn(z=-.44, x=.20).move(-.006, .016, 0), r.node('Umbrella'))


def globe(r):
    """A very small winter."""
    s = turned_('Gloss', [(0, -.190), (.128, -.188), (.146, -.170), (.136, -.128), (.112, -.112), (0, -.110)], two('#a8243c', '#ff5a6a', -.19, -.12), 34, 26)+ring('Gilt', .112, .013, GOLD, 34, 9).move(0, -.112, 0)
    s += small_sun(.022, GOLD, '#fff0b0', n=8).move(0, -.152, .140)
    s += ball('Snow', .126, .058, .126, two('#c8dcff', '#ffffff', -.12, -.05), 28, 8, 0.).move(0, -.112, 0)
    # A house with a light in it, and two trees.
    s += bun('Gloss', .070, .060, .056, '#ffb070', .4, 6).move(-.020, -.036, .010)+bun('Gloss', .094, .022, .080, '#ffffff', .9, 6).turn(z=.62).move(-.046, .008, .010)+bun('Gloss', .094, .022, .080, '#ffffff', .9, 6).turn(z=-.62).move(.006, .008, .010)
    s += ball('Glow', .012, .015, .006, '#ffe08a', 10, 7).move(-.020, -.034, .040)
    for x, z, k in ((.058, .000, 1.), (-.084, -.014, .74), (.030, -.060, .8)):
        for j, (rad, y) in enumerate(((.036, 0), (.029, .026), (.020, .050))):
            s += turned_('Leaf', [(0, 0), (rad, .002), (rad*.5, .024), (0, .038)], two('#1f8a5a', '#5ad890', 0, .04), 12, 9).size(k).move(x, -.058+y*k, z)
        s += ball('Snow', .010*k, .010*k, .010*k, '#ffffff', 8, 6).move(x, .034*k-.020, z)
    q = random.Random(2)
    for i in range(24):
        a = i*2.39996; d = .118*sqrt((i+.5)/24); y = q.uniform(-.02, .11)
        if d*d+(y-.020)**2 < .0155:
            s += ball('Snow', .0072, .0072, .0072, '#ffffff', 7, 5).move(d*cos(a), y, d*sin(a))
    s += ball('Glass', .148, .148, .148, '#ffffff', 36, 20).move(0, .018, 0)
    r.put(s.move(0, .012, 0), r.node('SnowGlobe'))


def honey(r):
    """Nobody gets away from it in a hurry."""
    s = turned_('Gloss', [(0, -.170), (.088, -.168), (.146, -.120), (.158, -.040), (.142, .034), (.112, .066), (0, .066)], two('#c8641c', '#ffb04a', -.16, .04), 38, 34)
    s += ring('Gloss', .112, .026, '#ffd08a', 36, 11).move(0, .070, 0)
    amber = two('#ffa010', '#ffd850', -.08, .09)
    drip = [(0, .080, 0, .108, .030, .108)]
    s += blob('Gloss', drip, amber, .02, .012, 420)
    for a, long, k in ((.35, .100, 1.), (1.35, .056, .8), (2.7, .074, .9), (4.0, .050, .8), (5.2, .084, .9)):
        pts = [(0, .088, .100), (0, .070, .140), (0, .030, .158), (0, .066-long, .166)]
        s += sausage('Gloss', smooth_path(pts, 12), np.interp(np.linspace(0, 1, 13), [0, .6, 1], [.026*k, .019*k, .027*k]), amber, 11).turn(y=a)
    # The spoon.
    d = sausage('Gloss', [(0, .02, 0), (0, .180, 0)], .0115, '#d9823e', 9)
    for j in range(5):
        d += ring('Gloss', .022+.010*sin(pi*(j+.5)/5), .0095, '#f0a45a', 20, 7).move(0, .190+.017*j, 0)
    s += d.turn(z=-.46).move(.030, .040, 0)
    bee = ball('Gloss', .036, .028, .026, '#ffd23f', 16, 11)+ring('Gloss', .024, .0075, '#2a1c38', 16, 7).turn(z=pi/2).move(-.006, 0, 0)+ring('Gloss', .019, .0070, '#2a1c38', 16, 7).turn(z=pi/2).move(-.022, 0, 0)
    for k in (-1, 1):
        bee += ball('Gloss', .016, .030, .006, '#ffffff', 11, 8).turn(z=.35, x=k*.5).move(-.002, .034, k*.012)+ball('Gloss', .0055, .007, .005, '#1c1430', 7, 5).move(.028, .008, k*.014)
    s += bee.turn(y=-.5, z=.2).move(-.120, .150, .060)
    r.put(s.move(0, -.004, 0).size(.98), r.node('Honey'))


def firework(r):
    """Light it and count to five."""
    s = lathe('Gloss', [(.001, -.090), (.062, -.090), (.066, -.082), (.066, .078), (.062, .086), (.001, .086)], '#3a5af0', 30)
    for y in (-.056, .008, .062):
        s += ring('Gilt', .066, .0085, GOLD, 30, 8).move(0, y, 0)
    for i in range(5):
        a = tau*i/5
        s += star('Gloss', .026, '#ffe05a', 5, .35, .5).move(0, -.024, .068).turn(y=a)+ball('Gloss', .009, .009, .006, '#ffffff', 8, 6).move(0, .036, .068).turn(y=a+.6)
    s += turned_('Gloss', [(0, .078), (.086, .080), (.080, .100), (.040, .158), (.010, .200), (0, .204)], two('#e8284a', '#ff7a8a', .08, .20), 30, 24)
    for k in range(3):
        a = tau*k/3+.5
        s += ball('Gloss', .046, .058, .015, '#ff3a5a', 16, 9).turn(z=.45).move(.080, -.082, 0).turn(y=a)
    s += sausage('Gloss', [(-.040, -.060, -.050), (-.040, -.250, -.050)], .0095, '#d9a060', 8)
    # The fuse is already burning.
    s += sausage('Gloss', smooth_path([(0, -.088, 0), (.010, -.124, .008), (.034, -.144, .012), (.052, -.176, .010)], 12), .0075, '#fff0d0', 7)+star('Glow', .042, '#ffd24a', 6, .4, .42).move(.054, -.186, .012)+ball('Glow', .016, .016, .016, '#ffffff', 9, 7).move(.054, -.186, .024)
    for x, y, k, t in ((.140, .120, .030, '#5ae0ff'), (-.140, .080, .024, '#ff8ad8'), (.150, -.020, .020, '#ffe05a'), (-.120, .180, .020, '#a8ff7a')):
        s += star('Glow', k, t, 4, .4, .34).move(x, y, 0)
    r.put(s.turn(z=-.40).move(-.010, .020, 0), r.node('Firework'))


def syrup():
    """Honey that has been poured over a monster: it sits on its head and runs down. One unit wide each way."""
    r = Room('Syrup')
    amber = two('#ff9a10', '#ffd850', -.6, .4)
    s = blob('Gloss', [(0, .30, 0, .66, .22, .60), (.30, .22, .22, .34, .18, .30), (-.34, .22, .14, .34, .18, .30), (.02, .24, -.32, .40, .18, .28)], amber, .14, .05, 700)
    for a, long, k in ((.2, .62, 1.), (1.2, .40, .8), (2.1, .52, .9), (3.1, .44, .9), (4.2, .56, 1.), (5.3, .36, .8)):
        s += sausage('Gloss', smooth_path([(0, .30, .46), (0, .16, .64), (0, -.08, .72), (0, .20-long, .74)], 12), np.interp(np.linspace(0, 1, 13), [0, .6, 1], [.13*k, .085*k, .125*k]), amber, 11).turn(y=a)
    r.put(s)
    r.write('syrup.glb', bake=False)


def block():
    """The ice a monster gets frozen in: a big round cube around it, one unit wide each way from the middle."""
    r = Room('IceBlock')
    s = bun('Ice', 2., 2., 2., '#ffffff', .46, 15, .03)
    q = random.Random(8)
    for i in range(16):
        side = i % 3; at = [q.uniform(-.70, .70) for _ in range(3)]; at[side] = (1 if i % 2 else -1)*.90
        k = q.uniform(.045, .120)
        s += ball('Ice', k, k, k, '#ffffff', 14, 9).move(*at)
    r.put(s)
    r.write('ice_block.glb', bake=False)


if __name__ == '__main__':
    room = Room('Treasures')
    for thing in (eclipse, nova, triple, fat, coffee, lens, big_heart, magnet, clover, springs, shoes, ice, fang, cactus, prism, chili,
                  baby, butter, cob, chart, piggy, egg, umbrella, globe, honey, firework):
        thing(room)
    room.write('items.glb', reach=.12, samples=32)
    block()
    syrup()
