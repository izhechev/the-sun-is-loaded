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
    for thing in (eclipse, nova, triple, fat, coffee, lens, big_heart, magnet, clover, springs, shoes, ice, fang, cactus, prism, chili):
        thing(room)
    room.write('items.glb', reach=.12, samples=32)
    block()
