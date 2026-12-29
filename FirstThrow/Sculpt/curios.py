# More treasures: one node for each item in Game/items.gd from the trophy on, under the same name without spaces. Each thing fits into a ball of .27.
import sys
from items import *
from toy import *

WOOD, SILVER, SKY, LEAF = '#c8783a', '#c8d4f0', '#58b8ff', '#4acb6a'
INK = '#1c1650'


def eyes(x, y, z, r=.017, tall=1.25, gap=None):
    """Two black beads with a light in them."""
    s = Shape()
    for k in (-1, 1):
        s += ball('Gloss', r, r*tall, r*.7, INK, 12, 8).move(k*x, y, z)+ball('Gloss', r*.36, r*.42, r*.3, '#ffffff', 7, 5).move(k*x-.35*r, y+.45*r, z+.55*r)
    return s


def trophy(r):
    """For whoever has seen worse than this."""
    s = turned_('Gilt', [(0, -.030), (.070, -.010), (.118, .060), (.136, .150), (.142, .176), (.128, .178), (.110, .120), (0, .060)], two('#e8901c', '#ffe27a', -.03, .17), 38, 34)
    s += turned_('Gilt', [(0, -.120), (.030, -.115), (.024, -.080), (.040, -.050), (.030, -.025), (0, -.020)], GOLD, 24, 24)
    for k in (-1, 1):
        s += tube('Gilt', smooth_path([(k*.120, .140, 0), (k*.200, .150, 0), (k*.206, .080, 0), (k*.150, .036, 0), (k*.096, .020, 0)], 20), .0155, '#ffd35a', 10)
    s += turned_('Gloss', [(0, -.205), (.100, -.205), (.108, -.190), (.090, -.130), (.060, -.120), (0, -.118)], two('#3a1a8a', '#6a4ae0', -.2, -.12), 30, 22)
    s += star('Glow', .052, '#fff2a8', 5, .36, .52).move(0, .078, .118).turn(x=-.05)
    r.put(s, r.node('Trophy'))


def sunflower(r):
    """It turns its head after you when you stand still."""
    s = Shape()
    for ring_, (n, long, c, z) in enumerate(((13, .110, '#ffab1c', -.010), (13, .092, '#ffd23f', .012))):
        for i in range(n):
            s += ball('Petal', .031, long*.62, .013, two(c, '#ffe98a', .08, .2), 12, 9).move(0, .098+long*.42, 0).turn(x=-.16).move(0, 0, z).turn(z=tau*(i+.5*ring_)/n)
    s += ball('Gloss', .108, .108, .050, two('#5a2a14', '#a8602a', -.08, .08), 30, 14).move(0, 0, .012)
    q = 0
    for i in range(34):
        a = i*2.39996; d = .094*sqrt((i+.5)/34)
        s += ball('Gloss', .0085, .0085, .006, '#ffcf7a' if i % 3 else '#7a3a1c', 7, 5).move(d*cos(a), d*sin(a), .012+.049*sqrt(max(0, 1-(d/.108)**2)))
    s += eyes(.034, .018, .064, .015)+sausage('Gloss', [(-.026, -.026, .060), (0, -.038, .062), (.026, -.026, .060)], .0065, INK, 7, 8)
    s = s.move(0, .060, 0)
    s += sausage('Leaf', smooth_path([(0, .02, -.03), (.014, -.10, -.02), (-.006, -.22, 0)], 14), .017, '#3aa85a', 10)
    for k in (-1, 1):
        s += ball('Leaf', .070, .026, .012, '#5ad06a', 14, 9).turn(z=k*.45).move(k*.070, -.130, 0)
    r.put(s.size(.93), r.node('Sunflower'))


def cape(r):
    """It has been waiting for somebody who jumps."""
    def at(u, v):
        x = (u*2-1)*(.085+.135*v**.8); y = .165-.345*v
        return (x, y+.018*cos(u*tau*2.)*v, -.020-.055*sin(u*tau*1.5+.4)*v-.05*v*v+.06*(1-v)*(1-(u*2-1)**2))
    s = grid('Cloth', at, 34, 16, two('#c80a2a', '#ff5a5a', -.17, .15))
    s += grid('Cloth', lambda u, v: tuple(np.array(at(1-u, v))-np.array([0, 0, .012])), 34, 16, two('#ffb01c', '#ffe07a', -.17, .15))
    hem = [at(u, 1.) for u in np.linspace(0, 1, 40)]
    s += tube('Gilt', [(x, y, z-.006) for x, y, z in hem], .0085, GOLD, 8)
    s += tube('Gilt', smooth_path([(-.092, .160, -.02), (-.050, .196, .05), (0, .204, .074), (.050, .196, .05), (.092, .160, -.02)], 22), .019, GOLD, 11)
    s += ball('Gloss', .034, .034, .018, '#38b8ff', 20, 11).move(0, .196, .094)+star('Gilt', .020, '#ffffff', 5, .4, .5).move(0, .196, .112)
    r.put(s.move(0, .010, .02).turn(y=.35), r.node('Cape'))


def broken_heart(r):
    """It has a plaster on, and it hits harder than ever."""
    s = Shape()
    crack = [(.012, .142), (-.026, .080), (.028, .022), (-.022, -.036), (.016, -.090), (-.004, -.168)]
    base = heart(56, 22).size(.170, .170, .170).finish('Gloss').tint(lambda v, c: mix('#c8143a', '#ff6a86', ease(-.15, .15, v[:, 1])))
    s += base
    # The crack lies on its skin, in front and behind.
    skin = np.concatenate([v for _, v, *_ in base.parts])
    def on(x, y, side):
        near = skin[np.argsort(np.hypot(skin[:, 0]-x, skin[:, 1]-y))[:60]]
        return (x, y, side*(np.abs(near[:, 2]).max()-.004))
    for side in (1, -1):
        line = [on(a[0]+(b[0]-a[0])*t, a[1]-.012+(b[1]-a[1])*t, side) for a, b in zip(crack, crack[1:]) for t in (0, .5)]
        s += sausage('Gloss', line, .0105, '#4a0420', 8)
    p = bun('Gloss', .150, .046, .016, '#ffd0a0', .8, 8).turn(z=.55)+bun('Gloss', .050, .046, .020, '#fff0dc', .7, 7).turn(z=.55)
    for k in (-1, 1):
        p += ball('Gloss', .004, .004, .004, '#c88a5a', 6, 4).move(k*.052, k*.032, .010)+ball('Gloss', .004, .004, .004, '#c88a5a', 6, 4).move(k*.046-.012*k, k*.044, .010)
    s += p.turn(x=-.10).move(.012, .040, .094)
    r.put(s.turn(z=-.08), r.node('BrokenHeart'))


def crown_(r):
    """Heavy, until somebody knocks it off."""
    n = 60
    def at(u, v):
        a = tau*u; k = .128+.026*v
        top = .062+.082*(.5+.5*cos(a*5.))**1.6
        return (k*cos(a), -.080+v*(top+.062), -k*sin(a))
    s = grid('Gilt', at, n, 8, two('#f09a1c', '#ffe27a', -.08, .12), True)+grid('Gilt', lambda u, v: tuple(np.array(at(1-u, v))*np.array([.90, 1, .90])), n, 8, '#c8741c', True)
    s += ring('Gilt', .130, .024, '#ffcf4a', 44, 10).move(0, -.080, 0)
    for i in range(5):
        a = tau*i/5
        s += ball('Gloss', .023, .023, .023, ('#ff4a5a', '#3ad0ff', '#7ae05a', '#ff7ad8', '#ffffff')[i], 14, 9).move(.158*cos(a), .076, -.158*sin(a))
        b = a+tau/10
        s += ball('Crystal', .021, .021, .014, ('#38c8ff', '#ff5a7a', '#ffd23f', '#8a6aff', '#5ae07a')[i], 14, 9).turn(y=b+pi/2).move(.150*cos(b), -.076, -.150*sin(b))
    s += ball('Cloth', .118, .070, .118, two('#a80a4a', '#ff4a8a', -.05, .05), 28, 14).move(0, -.040, 0)
    r.put(s.turn(x=.26, z=-.10).move(0, -.004, 0), r.node('HeavyCrown'))


def diploma(r):
    """Signed by somebody who can't write."""
    s = lathe('Cloth', [(.001, -.170), (.044, -.170), (.050, -.160), (.050, .160), (.044, .170), (.001, .170)], two('#e8c888', '#fff4d8', -.17, .17), 26).turn(z=pi/2-.42)
    for k in (-1, 1):
        s += ring('Gloss', .030, .0075, '#c8a05a', 18, 6).turn(z=pi/2-.42).move(-k*.170*cos(.42), k*.170*sin(.42), 0)
    s += ring('Gloss', .053, .0155, '#ff3a4a', 26, 9).turn(z=pi/2-.42)
    for k in (-1, 1):
        s += ball('Gloss', .046, .028, .018, '#ff4a5a', 16, 9).turn(z=k*.35-.42).move(k*.042-.004, .010+k*-.010, .066)
        s += sausage('Gloss', smooth_path([(k*.008, 0, .066), (k*.030, -.052, .070), (k*.026, -.108, .064)], 10), [.012, .014, .015, .016, .017, .018, .018, .018, .017, .016, .012], '#ff3a4a', 9)
    s += ball('Gloss', .036, .036, .016, '#c80a2a', 20, 9).move(0, 0, .078)+small_sun(.016, GOLD, '#ffe08a', n=8).move(0, 0, .094)
    r.put(s.size(1.08), r.node('Diploma'))


def album(r):
    """Every one you find has a place in it."""
    s = bun('Gloss', .250, .300, .050, two('#1c7ad8', '#5ac0ff', -.14, .14), .28, 9)+bun('Cloth', .236, .284, .034, '#fff8e8', .2, 7).move(.012, 0, 0)
    s += sausage('Gloss', [(-.122, -.140, 0), (-.122, .140, 0)], .027, '#1454b0', 12)
    for x, y, what in ((-.045, .070, 0), (.060, .080, 1), (.004, -.012, 2), (.072, -.074, 3), (-.052, -.086, 4)):
        z = .030
        if what == 0: q = small_sun(.022, '#ffb01c', '#fff0a0', n=8)
        elif what == 1: q = star('Gloss', .036, '#ff5a8a', 5, .30, .52)
        elif what == 2: q = heart(28, 10).size(.038, .038, .030).finish('Gloss').tint(lambda v, c: mix('#ff3a4a', '#ff8a9a', ease(-.03, .03, v[:, 1])))
        elif what == 3: q = ball('Gloss', .030, .030, .014, '#8a5aff', 16, 8)+eyes(.011, .004, .012, .006)
        else: q = flower(.034, '#ffd23f', '#ff8a3a', 5, .2).turn(x=pi/2)
        s += ball('Gloss', .042, .042, .008, '#ffffff', 20, 6).move(x, y, z-.004)+q.move(x, y, z+.004)
    r.put(s.turn(y=-.38, z=.09), r.node('StickerAlbum'))


def deal(r):
    """Read the small print. There is none."""
    def at(u, v):
        return ((u*2-1)*.110, (v*2-1)*.165, .016*sin(v*7.)+.012*sin(u*4.))
    s = grid('Cloth', at, 14, 22, two('#c89a5a', '#ffe8b8', -.17, .12))+grid('Cloth', lambda u, v: tuple(np.array(at(1-u, v))-np.array([0, 0, .010])), 14, 22, '#a8743a')
    for k, y in ((1, .172), (-1, -.172)):
        s += lathe('Cloth', [(.001, -.125), (.020, -.125), (.024, -.118), (.024, .118), (.020, .125), (.001, .125)], '#ffdca0', 16).turn(z=pi/2).move(0, y, .010)
        for q in (-1, 1): s += ball('Gloss', .016, .016, .016, '#7a1a2a', 10, 7).move(q*.130, y, .010)
    z = lambda x, y: .016*sin((y/.165+1)/2*7.)+.012*sin((x/.110+1)/2*4.)+.006
    for i, (y, a, b) in enumerate(((.105, -.070, .070), (.074, -.070, .046), (.043, -.070, .064), (.012, -.070, .020))):
        s += sausage('Gloss', [(x, y, z(x, y)) for x in np.linspace(a, b, 9)], .0055, '#8a4a2a', 6)
    s += sausage('Gloss', [(x, -.062+.016*sin(x*110), z(x, -.062)) for x in np.linspace(-.070, .010, 22)], .0050, '#c80a2a', 6)
    c = ball('Gloss', .040, .040, .016, '#e01030', 22, 9)
    c += ball('Gloss', .025, .022, .010, '#ff5a6a', 16, 8).move(0, -.002, .012)
    for k in (-1, 1):
        c += cone('Gloss', .009, .026, '#ff5a6a', .1, 8).turn(z=-k*.4).move(k*.016, .014, .014)+ball('Gloss', .0045, .0060, .003, '#2a0410', 7, 5).move(k*.009, .001, .022)
    s += c.move(.052, -.098, .020)
    r.put(s.turn(y=-.30, z=.10), r.node('Contract'))


def panel(r):
    """It drinks light and gives it back in one go."""
    s = bun('Gloss', .330, .230, .026, '#e8ecff', .5, 8)
    for i in range(4):
        for j in range(3):
            s += bun('Crystal', .070, .064, .012, two('#142a9a', '#3a8aff', -.1, .1), .3, 6).move((i-1.5)*.076, (j-1)*.069, .013)
            s += sausage('Gloss', [((i-1.5)*.076-.022, (j-1)*.069+.014, .021), ((i-1.5)*.076+.006, (j-1)*.069+.022, .021)], .0036, '#a8dcff', 6)
    s = s.turn(x=-.62).move(0, .035, 0)
    s += sausage('Gilt', [(0, -.030, -.020), (0, -.170, -.050)], .015, GOLD, 10)+turned_('Gloss', [(0, -.200), (.080, -.198), (.088, -.184), (.050, -.170), (0, -.166)], two('#2a8a4a', '#6ae07a', -.2, -.16), 26, 16).move(0, 0, -.050)
    s += small_sun(.034, GOLD, '#fff2b0', n=9).move(.130, .170, .060)
    r.put(s.turn(y=-.35), r.node('SolarPanel'))


def darts(r):
    """The middle is what counts."""
    s = lathe('Gloss', [(0, -.022), (.196, -.022), (.206, -.010), (.206, .010), (.196, .022), (0, .022)], INK, 44).turn(x=pi/2)
    for i, (k, c) in enumerate(((.186, '#fff4dc'), (.150, '#ff3a4a'), (.114, '#fff4dc'), (.078, '#ff3a4a'), (.042, '#ffd23f'))):
        s += lathe('Gloss', [(0, 0), (k-.006, 0), (k, -.005), (k-.004, -.010), (0, -.010)], c, 40).turn(x=pi/2).move(0, 0, .026+.0055*i)
    d = cone('Gilt', .008, .070, SILVER, .1, 8).turn(z=pi)+pill('Gloss', .017, .080, '#2a6af0', 14).move(0, .060, 0)+sausage('Gloss', [(0, .10, 0), (0, .150, 0)], .007, '#ffffff', 8)
    for i in range(3):
        d += ball('Petal', .030, .036, .006, '#ffb01c', 12, 8).move(.026, .152, 0).turn(y=tau*i/3)
    s += d.turn(x=pi/2-.24, z=0).move(.004, .004, .088).turn(y=.0)
    r.put(s.turn(y=-.42, x=-.08), r.node('Dartboard'))


def bowling(r):
    """It never stops at the first one."""
    s = ball('Gloss', .172, .172, .172, lambda v: mix('#3a1ad0', '#8a5aff', .5+.5*np.sin(v[:, 0]*17+3*np.sin(v[:, 1]*13+v[:, 2]*9))), 44, 26)
    for x, y in ((-.030, .088), (.032, .094), (.004, .034)):
        d = np.array([x, y, sqrt(max(.001, .172**2-x*x-y*y))])
        s += ball('Gloss', .0185, .0185, .008, '#12083a', 16, 8).aim(tuple(d*.985), d, (0, 1, 0))
    p = turned_('Gloss', [(0, -.095), (.024, -.092), (.040, -.050), (.032, 0), (.016, .036), (.020, .062), (.014, .080), (0, .084)], '#fffaf0', 20, 30)+ring('Gloss', .019, .0055, '#ff3a4a', 18, 7).move(0, .024, 0)+ring('Gloss', .0165, .0055, '#ff3a4a', 18, 7).move(0, .040, 0)
    s = s.move(-.040, -.030, 0)+p.turn(z=-.52).move(.168, .070, .02)+p.size(.9).turn(z=-1.15).move(.140, -.120, .080)
    r.put(s.size(.98), r.node('BowlingBall'))


def drill(r):
    """The second time in the same place is better."""
    n, m = 60, 40
    def at(u, v):
        a = tau*u; k = .082*(1-v)**.80+.004
        k *= 1+.17*sin(a*2+v*26.)*(1-v)**.3
        return (k*cos(a), .030+.215*v, -k*sin(a))
    bit = grid('Gilt', at, 36, m, two('#8a9ad8', '#ffffff', .03, .24), True)
    bit += turned_('Gloss', [(0, -.030), (.074, -.030), (.098, -.010), (.098, .020), (.080, .036), (0, .040)], two('#c86a0a', '#ffc24a', -.03, .04), 30, 20)
    b = bun('Gloss', .130, .110, .130, two('#e8721c', '#ffc84a', -.06, .06), .6, 9).move(0, -.082, 0)+bun('Gloss', .062, .160, .070, '#3a3a8a', .7, 8).turn(z=.25).move(-.110, -.090, 0)
    b += ball('Glow', .013, .013, .008, '#7affc8', 10, 7).move(.034, -.074, .066)+bun('Gloss', .040, .026, .014, '#ff3a4a', .8, 6).move(-.020, -.100, .066)
    r.put((bit+b).turn(z=-.85).move(-.030, -.020, 0), r.node('Drill'))


def icecream(r):
    """Best on somebody who is frozen already."""
    c = turned_('Gloss', [(0, -.245), (.014, -.236), (.050, -.130), (.088, -.020), (.094, .000), (0, .004)], lambda v: mix('#d98a3a', '#ffcf8a', .5+.5*np.sign(np.sin(np.arctan2(v[:, 2], v[:, 0])*9+v[:, 1]*70)*np.sin(np.arctan2(v[:, 2], v[:, 0])*9-v[:, 1]*70))), 54, 46)
    s = c+blob('Gloss', [(0, .046, 0, .104, .080, .104), (.082, -.004, .040, .030, .036, .030), (-.070, -.006, .056, .028, .040, .028), (-.016, -.004, -.090, .030, .034, .030), (.030, -.006, .088, .026, .032, .026)], two('#ff6aa8', '#ffc0dc', -.02, .10), .03, .012, 800)
    s += blob('Gloss', [(0, .136, 0, .080, .062, .080), (.056, .100, .034, .022, .026, .022), (-.054, .098, .030, .020, .026, .020)], two('#5ad8c8', '#c8fff0', .09, .19), .025, .012, 600)
    for i in range(9):
        a = i*2.39996
        s += pill('Gloss', .0052, .024, ('#ff4a5a', '#ffd23f', '#6a5aff')[i % 3], 7).turn(z=a, x=.6).move(.056*cos(a), .172-.010*(i % 3), .056*sin(a))
    s += ball('Gloss', .028, .028, .028, '#ff1f3e', 16, 11).move(0, .212, 0)+sausage('Leaf', smooth_path([(0, .232, 0), (.012, .254, 0), (.034, .262, 0)], 7), .0050, '#4ab85a', 6)
    r.put(s.turn(z=-.16).move(-.006, -.004, 0).size(.98), r.node('IceCream'))


def slots(r):
    """One more, and then you stop."""
    s = bun('Gloss', .260, .310, .170, two('#a80ab0', '#ff6ad8', -.15, .15), .30, 11)+bun('Gilt', .222, .118, .024, GOLD, .4, 8).move(0, .034, .080)
    for i, x in enumerate((-.066, 0, .066)):
        s += bun('Gloss', .058, .090, .020, '#fffaf0', .4, 7).move(x, .034, .090)
        s += (star('Gloss', .024, '#ffb01c', 5, .3, .5) if i == 1 else ball('Gloss', .013, .013, .008, '#ff2a4a', 12, 8).move(-.010, -.008, 0)+ball('Gloss', .013, .013, .008, '#ff2a4a', 12, 8).move(.012, -.010, 0)+sausage('Leaf', [(-.010, 0, 0), (.004, .020, 0), (.012, 0, 0)], .0036, '#3aa84a', 6)).move(x, .034, .104)
    s += bun('Gilt', .150, .040, .030, '#e8a01c', .6, 7).move(0, -.092, .084)+bun('Gloss', .110, .018, .010, INK, .8, 6).move(0, -.090, .100)
    for i in range(9):
        a = pi*(i/8)
        s += ball('Glow', .0125, .0125, .0125, ('#fff0a0', '#ff8ad8')[i % 2], 9, 7).move(-.112*cos(a), .128+.040*sin(a), .060)
    s += ball('Gilt', .026, .026, .026, GOLD, 14, 9).move(.140, -.004, 0)+sausage('Gilt', [(.150, 0, 0), (.186, .090, 0)], .0105, SILVER, 9)+ball('Gloss', .029, .029, .029, '#ff2a3a', 16, 11).move(.190, .108, 0)
    r.put(s.turn(y=-.42).move(-.012, 0, 0).size(.96), r.node('SlotMachine'))


def domino(r):
    """It always takes somebody with it."""
    s = Shape()
    for i, (x, lean, spots) in enumerate(((-.105, -.62, 5), (-.006, -.36, 3), (.092, -.12, 6))):
        t = bun('Gloss', .110, .210, .044, two('#d8d0ff', '#ffffff', -.1, .1), .35, 9)
        t += bun('Gloss', .092, .008, .010, '#6a5ac8', .6, 5).move(0, 0, .021)
        for k, (n, y) in enumerate(((spots, .050), ((spots+1) % 6+1, -.052))):
            for (a, b) in {1: ((0, 0),), 2: ((-1, 1), (1, -1)), 3: ((-1, 1), (0, 0), (1, -1)), 4: ((-1, 1), (1, 1), (-1, -1), (1, -1)), 5: ((-1, 1), (1, 1), (0, 0), (-1, -1), (1, -1)), 6: ((-1, 1), (1, 1), (-1, 0), (1, 0), (-1, -1), (1, -1))}[n]:
                t += ball('Gloss', .0115, .0115, .005, ('#ff3a5a', '#2a6af0', '#1c1650')[i], 10, 6).move(a*.026, y+b*.027, .022)
        s += t.turn(y=pi/2-.55).move(0, .105, 0).turn(z=lean).move(x, -.110, .0)
    r.put(s.turn(y=-.25), r.node('Domino'))


def punch(r):
    """Left, right, good night."""
    c = Clay((-.24, -.24, -.20), (.26, .26, .22), .0085)
    c.egg((.030, .066, 0), (.128, .118, .110), k=.03).egg((-.010, -.030, 0), (.098, .100, .092), k=.05).rope([(-.060, .010, .078), (-.010, .060, .118), (.050, .080, .120)], [.046, .050, .040], k=.022, n=14)
    q = lighten(c.hide(0).smooth(3), 2600)
    s = make('Gloss', q.v, [tuple(f) for f in q.f.tolist()], two('#c80a24', '#ff5a5a', -.12, .16))
    s += turned_('Gloss', [(0, -.190), (.084, -.190), (.098, -.178), (.098, -.128), (.084, -.112), (0, -.110)], '#fff4dc', 30, 22).move(-.014, .0, 0)
    s += ring('Gloss', .097, .010, '#ff3a4a', 32, 8).move(-.014, -.152, 0)
    for i in range(2):
        s += sausage('Gloss', [(-.062, -.100+.030*i, .084), (.020, -.090+.030*i, .098)], .0070, '#ffffff', 7)
    s += star('Glow', .040, '#ffe05a', 5, .34, .42).move(.186, .186, .03)+star('Glow', .024, '#ffffff', 4, .3, .4).move(.216, .096, .03)
    r.put(s.turn(z=-.22, y=-.30).move(-.018, -.006, 0), r.node('BoxingGlove'))


def cat(r):
    """It has been waving since before you were born."""
    s = turned_('Gloss', [(0, -.200), (.112, -.196), (.132, -.140), (.110, -.050), (.080, .000), (0, .010)], two('#fff0d8', '#ffffff', -.2, 0), 36, 30)+ball('Gloss', .108, .096, .094, two('#fff4e0', '#ffffff', -.02, .14), 32, 18).move(0, .066, .004)
    for k in (-1, 1):
        s += cone('Gloss', .038, .062, '#fffaf0', .2, 12).turn(z=-k*.42).move(k*.064, .124, 0)+cone('Gloss', .021, .042, '#ff9ab0', .2, 10).turn(z=-k*.42).move(k*.066, .124, .020)
        s += sausage('Gloss', [(k*.066, .082, .084), (k*.048, .094, .092), (k*.030, .082, .094)], .0062, INK, 7, 8)
        for j in range(2): s += sausage('Gloss', [(k*.074, .040-.016*j, .076), (k*.128, .046-.028*j, .060)], .0030, '#8a5a4a', 5)
        s += ball('Gloss', .020, .014, .008, '#ffa0b0', 10, 7).move(k*.066, .048, .080)
    s += ball('Gloss', .012, .009, .007, '#ff5a7a', 10, 7).move(0, .056, .098)+sausage('Gloss', [(-.022, .034, .094), (-.010, .028, .097), (0, .040, .098), (.010, .028, .097), (.022, .034, .094)], .0048, INK, 6, 12)
    s += ring('Gloss', .086, .013, '#ff2a3a', 34, 9).move(0, -.008, 0)+ball('Gilt', .021, .021, .021, GOLD, 14, 10).move(0, -.026, .094)
    s += sausage('Gloss', smooth_path([(.094, -.060, .010), (.150, -.010, .020), (.146, .080, .034)], 12), np.linspace(.040, .036, 13), '#ffffff', 14)+ball('Gloss', .046, .050, .038, '#ffffff', 16, 11).move(.144, .116, .040)
    for i in range(3): s += ball('Gloss', .009, .012, .006, '#ff9ab0', 8, 6).move(.122+.021*i, .136, .072)
    coin = lathe('Gilt', [(0, -.010), (.052, -.010), (.058, 0), (.052, .010), (0, .010)], GOLD, 28).turn(x=pi/2).size(.72, 1.15, 1)+star('Gilt', .024, '#fff0a0', 5, .3, .5).move(0, 0, .010)
    s += coin.turn(z=.18).move(-.050, -.108, .142)+ball('Gloss', .042, .040, .036, '#ffffff', 14, 10).move(-.092, -.134, .118)
    for k in (-1, 1): s += ball('Gloss', .042, .026, .050, '#fff4e0', 14, 9).move(k*.064, -.192, .066)
    r.put(s.move(-.010, .012, 0), r.node('LuckyCat'))


def snuffer(r):
    """The last light goes out by itself."""
    s = turned_('Gilt', [(0, -.180), (.128, -.176), (.150, -.156), (.146, -.140), (.120, -.156), (0, -.160)], '#ffcf5a', 36, 24)+tube('Gilt', smooth_path([(.120, -.160, 0), (.190, -.166, 0), (.206, -.120, 0), (.160, -.106, 0), (.140, -.140, 0)], 18), .0110, GOLD, 9)
    s += turned_('Gloss', [(0, -.160), (.052, -.158), (.054, -.060), (.050, .010), (.040, .020), (0, .010)], two('#ffe0b0', '#fff8ec', -.15, .02), 26, 26)
    for a, long in ((.4, .07), (2.1, .10), (4.0, .055)):
        s += sausage('Gloss', [(.046, .008, 0), (.056, -.02, 0), (.056, .0-long, 0)], [.014, .013, .017], '#fff4e0', 9, 8).turn(y=a)
    s += sausage('Gloss', [(0, .010, 0), (.004, .036, 0)], .0055, '#3a2a3a', 7)+ball('Glow', .008, .008, .008, '#ff7a2a', 8, 6).move(.005, .040, 0)
    s += sausage('Gloss', smooth_path([(.004, .058, 0), (-.022, .096, 0), (.020, .138, 0), (-.010, .180, 0), (.016, .214, 0)], 24), np.interp(np.linspace(0, 1, 25), [0, .3, .8, 1], [.007, .017, .014, .005]), two('#a8a0d8', '#e8e4ff', .06, .2), 11)
    b = turned_('Gilt', [(0, .070), (.012, .066), (.034, .010), (.040, -.004), (.032, -.004), (.026, .008), (0, .050)], '#ffe08a', 24, 24)+sausage('Gilt', [(0, .064, 0), (.030, .090, 0), (.150, .092, 0)], .0085, GOLD, 8, 14)+ball('Gilt', .014, .014, .014, GOLD, 10, 7).move(.152, .092, 0)
    s += b.turn(z=.30).move(.066, .064, .060)
    r.put(s.move(-.020, -.012, 0), r.node('CandleSnuffer'))


def paint(r):
    """Whatever it touches looks worse, and feels worse."""
    s = turned_('Gloss', [(0, -.180), (.098, -.178), (.118, -.060), (.126, .050), (.132, .058), (.120, .064), (.112, .044), (0, .040)], two('#c0ccf0', '#ffffff', -.18, .06), 38, 30)
    s += ball('Gloss', .116, .014, .116, '#2ae08a', 30, 7).move(0, .050, 0)
    for a, long, k in ((.7, .150, 1.), (1.5, .084, .85), (2.3, .118, .95), (4.6, .100, .9)):
        s += sausage('Gloss', smooth_path([(.100, .056, 0), (.132, .058, 0), (.134, .02, 0), (.130, .058-long, 0)], 12), np.interp(np.linspace(0, 1, 13), [0, .6, 1], [.026*k, .021*k, .029*k]), two('#0ab868', '#5affb0', -.1, .06), 11).turn(y=a-pi/2-.6)
    s += tube('Gilt', [(.128*cos(t), .050+.150*sin(t), 0) for t in np.linspace(0, pi, 24)], .0068, SILVER, 8)+pill('Gloss', .014, .070, '#ff7a3a', 11).turn(z=pi/2).move(.035, .200, 0)
    b = sausage('Gloss', [(0, .02, 0), (0, .170, 0)], [.013, .017], '#ff5a8a', 10)+bun('Gilt', .062, .040, .034, '#d8e0ff', .5, 6)+blob('Gloss', [(0, -.040, 0, .034, .040, .018), (-.018, -.066, 0, .014, .024, .012), (.016, -.070, 0, .014, .026, .012)], '#ff3aa0', .02, .009, 300)
    s += b.turn(z=-2.5).move(.092, .114, .080)
    r.put(s.turn(y=-.2).move(-.014, .012, 0), r.node('PaintBucket'))


def boomerang(r):
    """It likes it out there."""
    path = smooth_path([(-.190, -.110, 0), (-.110, .050, 0), (0, .140, 0), (.110, .050, 0), (.190, -.110, 0)], 40)
    t = np.linspace(0, 1, 41)
    s = tube('Gloss', path, np.interp(t, [0, .06, .5, .94, 1], [.026, .046, .062, .046, .026]), lambda v: mix('#ff7a1c', '#ffc23f', ease(-.10, .15, v[:, 1])), 16).size(1, 1, .52)
    for q in (path[0], path[-1]): s += ball('Gloss', .028, .028, .016, '#ff7a1c', 14, 9).move(*q)
    for i, c in ((7, '#fff4dc'), (10, '#2ab8d8'), (30, '#2ab8d8'), (33, '#fff4dc')):
        d = path[i+1]-path[i-1]; k = np.interp(i/40, [0, .06, .5, .94, 1], [.026, .046, .062, .046, .026])
        s += ring('Gloss', 1., .13, c, 26, 8).size(k*1.03, .055, k*.56).turn(z=math.atan2(d[1], d[0])-pi/2).move(*path[i])
    s += small_sun(.026, '#fff4dc', '#ffe05a', n=8).move(0, .138, .030)
    for a, k in ((2.6, 1.), (2.95, .8), (.54, 1.), (.19, .8)):
        s += sausage('Glow', [((.235+.0*k)*cos(x), .235*sin(x)-.01, 0) for x in np.linspace(a-.13*k, a+.13*k, 7)], .0060, '#fff0b0', 7)
    r.put(s.turn(z=.30).move(0, -.012, 0), r.node('Boomerang'))


def cloud(r):
    """It takes your side."""
    s = blob('Gloss', [(0, .060, 0, .110, .090, .090), (-.100, .026, .010, .080, .066, .070), (.104, .030, 0, .084, .070, .074), (.040, .100, -.020, .070, .062, .060), (-.050, .096, 0, .064, .056, .058), (0, .010, .020, .130, .044, .076)], two('#4a4ab8', '#c0c8ff', -.03, .15), .045, .011, 1500)
    for k in (-1, 1):
        s += ball('Gloss', .019, .023, .010, '#ffffff', 14, 9).move(k*.042, .058, .096)+ball('Gloss', .009, .015, .006, INK, 10, 7).move(k*.040, .054, .106)+sausage('Gloss', [(k*.066, .094, .088), (k*.022, .078, .100)], .0085, '#2a2478', 8)
    s += sausage('Gloss', [(-.024, .020, .092), (0, .028, .096), (.024, .020, .092)], .0062, INK, 7, 8)
    zig = [(.030, -.020), (-.026, -.104), (.012, -.100), (-.014, -.200), (.066, -.082), (.026, -.086), (.064, -.016)]
    s += plate('Glow', [(x, y) for x, y in zig[::-1]], .034, '#ffe04a', .01).move(-.010, 0, 0)
    s += plate('Glow', [(x*.62, y*.62) for x, y in zig[::-1]], .024, '#fff6b0', .01).move(-.120, -.024, .0)
    for x, y in ((.092, -.060), (.120, -.110)):
        s += turned_('Gloss', [(0, -.030), (.012, -.024), (.014, -.010), (.007, .010), (0, .026)], '#6ad0ff', 12, 12).move(x, y, .01)
    r.put(s.move(.004, .020, 0), r.node('StormCloud'))


def mirror(r):
    """Now and then it sees something it doesn't like."""
    s = ring('Gilt', .112, .024, GOLD, 48, 12).turn(x=pi/2).size(1, 1.14, 1)
    s += ball('Crystal', .108, .122, .016, two('#7ac8ff', '#f0fbff', -.1, .1), 40, 10)
    for a in (-.010, .030): s += sausage('Gloss', [(-.050+a, .010, .016), (.010+a, .074, .014)], .0068, '#ffffff', 7)
    for i in range(10):
        a = tau*i/10+.31
        s += ball('Gloss', .012, .012, .010, ('#ff7ad8', '#8ae0ff')[i % 2], 9, 7).move(.113*cos(a), .128*sin(a), .022)
    s += heart(30, 12).size(.040, .040, .042).finish('Gloss').tint(lambda v, c: mix('#ff3a7a', '#ff9ac0', ease(-.03, .03, v[:, 1]))).move(0, .158, .010)
    s += turned_('Gilt', [(0, -.128), (.030, -.130), (.018, -.156), (.024, -.200), (.030, -.244), (.018, -.266), (0, -.270)], two('#e8901c', '#ffe08a', -.27, -.13), 22, 30)
    s = s.move(0, .052, 0)
    r.put(s.turn(z=-.34).move(.010, 0, 0).size(.94), r.node('HandMirror'))


def pillow(r):
    """You could stay down for a moment."""
    n, m = 40, 24
    def at(u, v):
        x = u*2-1; y = v*2-1
        k = (1-abs(x)**2.6)**.5*(1-abs(y)**2.6)**.5
        q = 1-.10*(1-abs(y)**2)*abs(x)**3; p = 1-.10*(1-abs(x)**2)*abs(y)**3
        return (x*.200*q, y*.145*p, .098*k)
    tone = lambda v: mix('#a88aff', '#f0e8ff', .5+.5*np.sign(np.sin(v[:, 0]*62)))
    s = grid('Cloth', at, n, m, tone)+grid('Cloth', lambda u, v: tuple(np.array(at(1-u, v))*np.array([1, 1, -1])), n, m, tone)
    edge = [at(u, 0) for u in np.linspace(0, 1, 18)]+[at(1, v) for v in np.linspace(0, 1, 14)]+[at(u, 1) for u in np.linspace(1, 0, 18)]+[at(0, v) for v in np.linspace(1, 0, 14)]
    s += tube('Gilt', edge, .0095, GOLD, 8, True)
    for x in (-1, 1):
        for y in (-1, 1): s += ball('Gilt', .021, .021, .018, '#ffe08a', 12, 9).move(x*.206, y*.150, 0)
    for k in (-1, 1): s += sausage('Gloss', [(k*.068, .010, .100), (k*.048, -.002, .103), (k*.028, .010, .104)], .0068, '#5a3ab0', 7, 8)
    s += ball('Gloss', .010, .008, .006, '#5a3ab0', 9, 6).move(0, -.030, .102)
    for x, y, k in ((.092, .170, .9), (.140, .204, .62)):
        s += tube('Glow', [(x-.024*k, y+.022*k, .05), (x+.024*k, y+.022*k, .05), (x-.024*k, y-.022*k, .05), (x+.024*k, y-.022*k, .05)], .0072*k, '#fff0a0', 7)
    r.put(s.turn(x=-.20, z=-.12).move(0, -.020, 0), r.node('Pillow'))


def moon(r):
    """It has taken a liking to you."""
    s = ball('Gloss', .165, .165, .160, two('#b0b8f0', '#ffffff', -.15, .12), 42, 24)
    for x, y, k in ((-.080, .070, .034), (.090, .062, .024), (.076, -.090, .030), (-.096, -.050, .020), (.012, .118, .020)):
        d = np.array([x, y, sqrt(max(.001, .162**2-x*x-y*y))])
        s += ring('Gloss', k, .0095, '#a0a8e8', 22, 7).turn(x=pi/2).aim(tuple(d*.985), d, (0, 1, 0))+ball('Gloss', k*.9, k*.9, .006, '#bcc4f4', 16, 6).aim(tuple(d*.985), d, (0, 1, 0))
    s += eyes(.044, .006, .154, .019)
    for k in (-1, 1): s += ball('Gloss', .024, .016, .008, '#ffa8c0', 12, 7).move(k*.084, -.026, .140)
    s += sausage('Gloss', [(-.022, -.032, .160), (0, -.044, .161), (.022, -.032, .160)], .0062, INK, 7, 8)
    s += turned_('Gloss', [(0, .0), (.070, .004), (.062, .040), (.036, .092), (.010, .130), (0, .134)], two('#3a4af0', '#8aa8ff', 0, .12), 26, 26).turn(z=-.36).move(.050, .134, 0)+ball('Snow', .024, .024, .024, '#ffffff', 13, 9).move(.106, .252, 0)+ring('Snow', .070, .018, '#ffffff', 28, 9).turn(z=-.36).move(.050, .138, 0)
    r.put(s.move(-.008, -.026, 0).size(.96), r.node('LittleMoon'))


def gong(r):
    """Everybody hears when you say no."""
    s = Shape()
    for k in (-1, 1): s += sausage('Gloss', [(k*.190, -.200, 0), (k*.186, .150, 0)], .021, '#b0243a', 12)+ball('Gilt', .027, .027, .027, GOLD, 14, 9).move(k*.186, .172, 0)+bun('Gloss', .050, .026, .120, '#8a1430', .7, 6).move(k*.190, -.204, 0)
    s += sausage('Gloss', smooth_path([(-.225, .150, 0), (-.10, .132, 0), (.10, .132, 0), (.225, .150, 0)], 16), .019, '#d83048', 11)
    s += lathe('Gilt', [(0, .030), (.034, .028), (.046, .012), (.110, .012), (.136, .002), (.140, -.012), (.120, -.014), (0, -.004)], lambda v: mix('#e8901c', '#ffe48a', .5+.5*np.cos(np.hypot(v[:, 0], v[:, 2])*95)), 44).turn(x=pi/2).move(0, -.040, 0)
    for k in (-1, 1): s += sausage('Gloss', [(k*.070, .130, 0), (k*.060, .076, 0)], .0062, '#fff0d0', 6)
    b = sausage('Gloss', [(0, 0, 0), (0, .150, 0)], .0100, '#ffcf8a', 9)+ball('Cloth', .034, .038, .034, '#ff5a7a', 16, 11).move(0, .166, 0)
    s += b.turn(z=.75, x=.35).move(.150, -.130, .070)
    r.put(s.size(.94), r.node('Gong'))


def helmet(r):
    """It has seen a boss or two."""
    s = turned_('Gilt', [(.150, -.110), (.160, -.090), (.158, 0), (.130, .090), (.070, .144), (0, .160)], two('#5a7ae0', '#e8f0ff', -.1, .15), 42, 34)
    s += turned_('Gloss', [(.138, -.112), (.146, -.080), (.140, 0), (.110, .084), (.058, .130), (0, .144)], '#2a1c58', 30, 22).size(.98)
    s += ring('Gilt', .160, .016, GOLD, 46, 10).move(0, -.098, 0)+sausage('Gilt', [(0, .162*cos(t), .162*sin(t)) for t in np.linspace(-.5, 1.62, 22)], .0135, GOLD, 9)
    s += bun('Gloss', .200, .036, .030, '#140a3a', .8, 8).move(0, -.004, .148)+bun('Gilt', .026, .110, .030, GOLD, .8, 7).move(0, -.050, .160)
    for k in (-1, 1):
        s += ball('Glow', .014, .010, .008, '#7affd8', 10, 7).move(k*.050, -.004, .164)
        for y in (-.062, -.040): s += ball('Gloss', .0072, .0072, .005, '#140a3a', 8, 5).move(k*.060, y-.006, .152)+ball('Gloss', .0072, .0072, .005, '#140a3a', 8, 5).move(k*.088, y-.006, .138)
    pl = Shape()
    for i in range(6):
        t = i/5
        pl += ball('Petal', .026, .056-.012*t, .026, two('#e01038', '#ff7a8a', 0, .06), 12, 9).turn(x=-.9*t-.2).move(0, .186-.020*t-.05*t*t, -.010-.150*t)
    s += pl
    r.put(s.turn(y=-.46, x=.10).move(0, -.036, 0), r.node('Helmet'))


def teddy(r):
    """It knew you when you were small."""
    fur = lambda a, b: two('#b0642c', '#f0b070', a, b)
    s = ball('Cloth', .092, .098, .082, fur(-.18, -.02), 28, 16).move(0, -.096, 0)+ball('Cloth', .100, .092, .088, fur(-.02, .16), 30, 17).move(0, .062, 0)+ball('Cloth', .054, .060, .020, '#ffe0b0', 18, 10).move(0, -.096, .068)
    for k in (-1, 1):
        s += ball('Cloth', .040, .040, .022, '#c87a3a', 16, 10).move(k*.080, .136, 0)+ball('Cloth', .024, .024, .012, '#ffd0a0', 12, 8).move(k*.080, .136, .018)
        s += sausage('Cloth', smooth_path([(k*.070, -.050, .010), (k*.128, -.060, .050), (k*.142, -.036, .096)], 10), .032, '#d08a4a', 12)
        s += ball('Cloth', .044, .040, .054, '#d08a4a', 16, 11).move(k*.066, -.176, .056)+ball('Cloth', .024, .024, .008, '#ffd0a0', 12, 7).move(k*.068, -.174, .108)
    s += ball('Cloth', .044, .034, .034, '#ffe0b0', 18, 11).move(0, .034, .078)+ball('Gloss', .016, .012, .010, INK, 11, 8).move(0, .050, .110)+eyes(.040, .076, .082, .012)
    s += sausage('Gloss', [(0, .038, .110), (0, .026, .108), (.014, .020, .104)], .0036, INK, 6, 7)
    for k in (-1, 1): s += ball('Gloss', .038, .024, .014, '#ff3a5a', 14, 9).turn(z=-k*.3).move(k*.034, -.018, .086)
    s += ball('Gloss', .014, .014, .012, '#c8143a', 10, 7).move(0, -.018, .092)
    s += heart(28, 12).size(.044, .044, .046).finish('Gloss').tint(lambda v, c: mix('#ff2a4a', '#ff9aa8', ease(-.03, .03, v[:, 1]))).move(0, -.070, .128)
    r.put(s.move(0, .020, 0), r.node('Teddy'))


def anchor(r):
    """You weren't going anywhere."""
    s = sausage('Gloss', [(0, -.190, 0), (0, .110, 0)], .026, two('#1c3a9a', '#5a9aff', -.2, .1), 14)+ring('Gloss', .042, .015, '#5a9aff', 28, 10).turn(x=pi/2).move(0, .152, 0)
    s += sausage('Gloss', [(-.090, .070, 0), (.090, .070, 0)], .021, '#4a86f0', 12)
    for k in (-1, 1): s += ball('Gloss', .025, .025, .025, '#7ab0ff', 13, 9).move(k*.096, .070, 0)
    arc = [(.150*sin(t), -.045-.150*cos(t), 0) for t in np.linspace(-1.25, 1.25, 24)]
    s += tube('Gloss', arc, np.interp(np.linspace(0, 1, 24), [0, .5, 1], [.018, .030, .018]), '#2a5ad0', 13)
    for k in (-1, 1): s += cone('Gloss', .040, .080, '#3a72e8', .1, 12).turn(z=-k*.38).move(k*.144, -.096, 0)
    rope = smooth_path([(.0, .176, .0), (.070, .150, .05), (.050, .070, .06), (-.050, .030, .05), (-.050, -.050, .04), (.040, -.090, .05), (.110, -.030, .04), (.170, .020, .02)], 54)
    s += tube('Cloth', rope, .0125, lambda v: mix('#ffb86a', '#fff0d0', .5+.5*np.sin((v[:, 0]+v[:, 1]*1.7)*190)), 9)
    r.put(s.turn(z=-.18).move(0, .012, 0), r.node('Anchor'))


def duck(r):
    """It volunteers."""
    c = Clay((-.24, -.18, -.18), (.26, .24, .18), .0085)
    c.egg((-.010, -.060, 0), (.158, .098, .116), k=.02).egg((.074, .090, 0), (.092, .088, .086), k=.045).rope([(-.105, -.040, 0), (-.165, .000, 0), (-.206, .062, 0)], [.066, .044, .015], k=.045, n=12)
    q = lighten(c.hide(0).smooth(3), 2600)
    s = make('Gloss', q.v, [tuple(f) for f in q.f.tolist()], two('#ffb400', '#ffe95a', -.14, .14))
    for k in (-1, 1):
        s += ball('Gloss', .074, .042, .020, '#ffc81c', 18, 10).turn(z=.30, y=k*.12).move(-.036, -.040, k*.112)
        s += ball('Gloss', .014, .019, .009, INK, 11, 8).turn(y=k*.75).move(.118, .112, k*.062)+ball('Gloss', .005, .006, .004, '#ffffff', 7, 5).move(.126, .121, k*.064)
    s += ball('Gloss', .046, .016, .036, '#ff6a1c', 18, 9).move(.168, .076, 0)+ball('Gloss', .036, .010, .028, '#e84a0a', 16, 8).move(.160, .062, 0)
    s += sausage('Gloss', smooth_path([(.060, .170, 0), (.052, .206, 0), (.080, .222, 0)], 8), np.linspace(.014, .006, 9), '#ffc81c', 8)
    r.put(s.turn(y=-.62).move(-.006, -.012, 0).size(1.02), r.node('RubberDuck'))


def snap(r):
    """There is cheese. Nobody has ever learned."""
    s = bun('Gloss', .340, .036, .200, two('#c87a3a', '#ffc88a', -.02, .02), .5, 9)
    for z in (-.05, .02, .07): s += sausage('Gloss', [(-.150, .018, z), (-.02, .019, z+.006), (.150, .018, z)], .0032, '#a85a24', 6, 8)
    for z in (-.034, .034):
        s += tube('Gilt', [(-.010+.013*cos(t*tau*4), .030+.013*sin(t*tau*4), z-.020+.040*t) for t in np.linspace(0, 1, 60)], .0048, SILVER, 7)
    s += tube('Gilt', smooth_path([(-.010, .034, -.070), (-.080, .120, -.070), (-.092, .134, 0), (-.080, .120, .070), (-.010, .034, .070)], 26), .0070, '#e8f0ff', 8)
    ch = plate('Gloss', [(-.055, -.030), (.055, -.030), (.055, .020), (-.055, .034)], .070, '#ffd23f', .006)
    for x, y, k in ((-.020, .002, .013), (.026, -.010, .010), (.006, .014, .007)): ch += ball('Gloss', k, k, .006, '#e8a01c', 11, 7).move(x, y, .036)
    s += ch.turn(y=.35).move(.090, .056, 0)
    s += sausage('Gilt', [(-.150, .030, 0), (.030, .036, 0)], .0052, '#e8f0ff', 7)+ball('Gloss', .016, .016, .016, '#ff3a4a', 10, 7).move(-.150, .032, 0)
    r.put(s.turn(x=.62, y=-.35).move(0, -.030, 0), r.node('Mousetrap'))


def garlic(r):
    """Nobody comes too close any more."""
    n = 8
    def skin(v):
        a = np.arctan2(v[:, 2], v[:, 0]); k = 1-.13*(.5+.5*np.cos(a*n))**3*ease(.18, .02, v[:, 1])
        return v*np.c_[k, np.ones(len(v)), k]
    s = turned_('Bone', [(0, -.150), (.060, -.150), (.132, -.100), (.146, -.030), (.110, .046), (.048, .092), (.026, .140), (.020, .210), (0, .222)], lambda v: mix('#fffaf0', '#d8a0e0', (.5+.5*np.cos(np.arctan2(v[:, 2], v[:, 0])*n))**6*.7), 56, 46).bend(skin)
    s += ring('Gloss', .038, .013, '#d8b88a', 20, 8).move(0, -.152, 0)
    for i in range(9):
        a = i*.7; s += sausage('Gloss', [(.030*cos(a), -.150, .030*sin(a)), (.050*cos(a), -.184-.006*(i % 3), .050*sin(a))], .0036, '#e8d8b0', 5)
    s += eyes(.036, -.012, .136, .013)+sausage('Gloss', [(-.034, -.052, .140), (0, -.040, .146), (.034, -.052, .140)], .0056, INK, 6, 8)
    for k in (-1, 1): s += sausage('Gloss', [(k*.060, .028, .120), (k*.020, .012, .138)], .0072, '#8a5a9a', 7)
    c = ball('Bone', .032, .058, .030, two('#f0d0f0', '#fffaf0', -.05, .03), 16, 11)
    s += c.turn(z=-.7).move(.158, -.128, .040)
    for x, y in ((-.150, .090), (-.176, .024), (.160, .070)): s += sausage('Gloss', smooth_path([(x, y, 0), (x+.018, y+.022, 0), (x, y+.044, 0), (x+.018, y+.066, 0)], 14), .0062, '#b8e07a', 7)
    r.put(s.move(0, -.012, 0), r.node('Garlic'))


def hourglass(r):
    """They can wait."""
    s = Shape()
    for y in (-1, 1):
        s += turned_('Gloss', [(0, -.020), (.116, -.020), (.130, -.008), (.130, .008), (.116, .020), (0, .020)], two('#c8501c', '#ffa04a', -.02, .02), 36, 20).move(0, y*.186, 0)+ring('Gilt', .108, .0085, GOLD, 34, 7).move(0, y*.162, 0)
    for i in range(3):
        a = tau*i/3+.5; s += turned_('Gilt', [(.009, -.170), (.014, -.120), (.009, -.05), (.015, 0), (.009, .05), (.014, .120), (.009, .170)], GOLD, 12, 24).move(.108*cos(a), 0, .108*sin(a))
    s += turned_('Glass', [(.080, -.160), (.090, -.110), (.062, -.040), (.018, 0), (.062, .040), (.090, .110), (.080, .160)], '#ffffff', 34, 40)
    s += turned_('Gloss', [(0, -.158), (.074, -.156), (.078, -.120), (.040, -.076), (.008, -.050), (0, -.048)], two('#ff8ac8', '#ffd0ea', -.16, -.05), 28, 24)+turned_('Gloss', [(0, .006), (.012, .012), (.050, .046), (.072, .084), (.066, .092), (0, .080)], two('#ff8ac8', '#ffd0ea', 0, .09), 28, 22)+sausage('Gloss', [(0, .010, 0), (0, -.060, 0)], .0045, '#ffb8e0', 6)
    r.put(s.turn(z=-.20).size(.98), r.node('Hourglass'))


def cuckoo(r):
    """When it calls, everybody listens."""
    s = bun('Gloss', .210, .200, .130, two('#8a3a1c', '#d8803a', -.1, .1), .25, 9).move(0, -.020, 0)
    for k in (-1, 1): s += bun('Gloss', .190, .034, .164, '#3aa85a', .6, 8).turn(z=-k*.70).move(k*.066, .122, 0)
    s += lathe('Gloss', [(0, -.008), (.070, -.008), (.076, 0), (.070, .008), (0, .008)], '#fff8e8', 36).turn(x=pi/2).move(0, -.034, .068)+ring('Gilt', .074, .010, GOLD, 36, 8).turn(x=pi/2).move(0, -.034, .070)
    for i in range(12):
        a = tau*i/12; s += ball('Gloss', .0055 if i % 3 else .0085, .0055 if i % 3 else .0085, .004, '#c8143a' if i % 3 == 0 else INK, 7, 5).move(.056*cos(a), -.034+.056*sin(a), .078)
    s += sausage('Gloss', [(0, -.034, .080), (.0, .004, .080)], .0050, INK, 6)+sausage('Gloss', [(0, -.034, .080), (.030, -.046, .080)], .0050, INK, 6)
    s += ball('Gloss', .036, .036, .008, '#3a1408', 18, 7).move(0, .076, .066)
    b = ball('Gloss', .028, .025, .034, '#5ab8ff', 14, 10)+ball('Gloss', .021, .020, .020, '#7ad0ff', 13, 9).move(0, .022, .026)+cone('Gloss', .009, .026, '#ffb01c', .1, 8).turn(x=pi/2).move(0, .020, .044)+eyes(.013, .030, .042, .0045)
    s += b.move(0, .076, .100)+sausage('Gilt', [(0, .070, .040), (0, .070, .090)], .0070, GOLD, 7)
    for x, y in ((-.050, -.200), (.050, -.180)):
        s += sausage('Gilt', [(x, -.110, .02), (x, y+.02, .02)], .0032, GOLD, 5)+ball('Gloss', .015, .032, .015, '#7a4a2a', 10, 8).move(x, y, .02)
    for i in range(5): s += ball('Leaf', .026, .014, .008, '#7ae07a', 9, 6).turn(z=.6-.3*i).move(-.076+.038*i, .150-.022*abs(i-2), .070)
    r.put(s.turn(y=-.30).move(0, .030, 0).size(.98), r.node('CuckooClock'))


def feather(r):
    """You weigh about as much as it does."""
    spine = smooth_path([(-.110, -.220, 0), (-.060, -.090, .014), (.010, .040, .020), (.100, .210, 0)], 40)
    s = Shape()
    for k in (-1, 1):
        def at(u, v, k=k):
            i = u*40; j = min(39, int(i)); p = spine[j]+(spine[j+1]-spine[j])*(i-j); d = spine[j+1]-spine[j]; d = d/np.linalg.norm(d); w = np.array([-d[1], d[0], 0])
            fat = .078*sin(pi*(.10+.90*u)**.8)**.75*ease(.12, .30, u)*(1-.12*(sin(u*31.)*.5+.5)**6)
            return tuple(p+k*w*fat*v+np.array([0, 0, .026*(1-(v-.35)**2)*ease(.1, .4, u)])-np.array([0, .05*v*fat*4, 0]))
        c = lambda v: mix('#6ab0ff', '#ffffff', ease(-.12, .10, v[:, 1]))
        a = grid('Petal', at, 44, 7, c); s += a+a.flip().move(0, 0, -.012)
    s += tube('Gloss', spine, np.interp(np.linspace(0, 1, 41), [0, .4, 1], [.0095, .0085, .002]), '#fff4dc', 8).move(0, 0, .024)
    r.put(s.size(1.02), r.node('Feather'))


def skateboard(r):
    """Shift, and you're gone."""
    def at(u, v):
        x = (u*2-1)*.235; up = .050*max(0, abs(x)-.150)**1.0/.085*1.1
        w = .070*(1-max(0, (abs(x)-.180)/.055)**2.2)**.5 if abs(x) < .2349 else .002
        return (x, up+.008*(v*2-1)**2, (v*2-1)*w)
    s = grid('Gloss', at, 50, 12, lambda v: mix('#2ad8a0', '#a0ffe0', ease(-.2, .2, v[:, 0])))+grid('Gloss', lambda u, v: tuple(np.array(at(1-u, v))-np.array([0, .016, 0])), 50, 12, lambda v: mix('#ff4a8a', '#ffb01c', ease(-.2, .2, v[:, 0])))
    s += tube('Gloss', [(np.array(at(u, 0))-np.array([0, .008, 0])) for u in np.linspace(0, 1, 40)]+[(np.array(at(u, 1))-np.array([0, .008, 0])) for u in np.linspace(1, 0, 40)], .0095, '#ffcf8a', 8, True)
    for x in (-.125, .125):
        s += bun('Gilt', .050, .026, .060, SILVER, .6, 6).move(x, -.034, 0)+sausage('Gilt', [(x, -.052, -.062), (x, -.052, .062)], .0085, '#e8f0ff', 8)
        for z in (-.066, .066):
            s += lathe('Gloss', [(0, -.018), (.028, -.018), (.034, -.008), (.034, .008), (.028, .018), (0, .018)], '#ff7a2a', 22).turn(x=pi/2).move(x, -.054, z)+ball('Gloss', .012, .012, .022, '#fff4dc', 10, 7).move(x, -.054, z)
    s += small_sun(.024, '#ffffff', '#ffe05a', n=8).turn(x=-pi/2).move(0, .012, 0)
    for z in (-.030, .010, .050): s += sausage('Glow', [(-.330+abs(z), .010, z), (-.262+abs(z)*.3, .010, z)], .0056, '#c8fff0', 6)
    r.put(s.turn(x=.50, z=.30, y=-.28).move(.024, .006, 0).size(.96), r.node('Skateboard'))


def drum(r):
    """With your feet."""
    s = lathe('Gloss', [(0, -.095), (.150, -.095), (.158, -.085), (.158, .085), (.150, .095), (0, .095)], lambda v: mix('#e01c3a', '#ff5a5a', ease(-.09, .09, v[:, 1])), 40)
    for y in (-1, 1): s += ring('Gilt', .158, .0165, GOLD, 44, 10).move(0, y*.090, 0)+ball('Cloth', .146, .014, .146, '#fff4e0', 34, 7).move(0, y*.098, 0)
    for i in range(10):
        a, b = tau*i/10, tau*(i+.5)/10
        for p, q in ((a, b), (b, a+tau/10)):
            hi, lo = (p, q) if p == a else (q, p)
            s += sausage('Gloss', [(.164*cos(hi), .078, .164*sin(hi)), (.166*cos((hi+lo)/2), 0, .166*sin((hi+lo)/2)), (.164*cos(lo), -.078, .164*sin(lo))], .0055, '#fff4dc', 6)
    for k in (-1, 1):
        st = sausage('Gloss', [(0, 0, 0), (0, .200, 0)], [.0105, .0085], '#ffcf8a', 9)+ball('Gloss', .019, .024, .019, '#ffe8c0', 12, 9).move(0, .206, 0)
        s += st.turn(z=k*1.02, x=.20).move(k*.110, .112, .040+k*.010)
    r.put(s.turn(x=.46).move(0, -.040, 0).size(.98), r.node('Drum'))


def soup(r):
    """Good for everything."""
    s = turned_('Gloss', [(0, -.120), (.070, -.118), (.086, -.100), (.150, -.030), (.176, .040), (.180, .054), (.166, .056), (.150, .036), (0, .032)], two('#e8501c', '#ffa04a', -.12, .05), 40, 34)+ring('Gloss', .172, .0115, '#fff4dc', 44, 8).move(0, .052, 0)
    s += ball('Gloss', .154, .012, .154, two('#ffb01c', '#ffd84a', 0, .05), 34, 7).move(0, .040, 0)
    for x, z in ((-.070, .040), (.020, .080), (.070, .010)): s += lathe('Gloss', [(0, -.006), (.022, -.006), (.026, 0), (.022, .006), (0, .006)], '#ff7a1c', 16).turn(x=.2).move(x, .052, z)
    for a in (.3, 1.7, 3.0): s += sausage('Gloss', [(.09*cos(a+t)*(.6+.1*t), .050+.006*sin(t*6), .09*sin(a+t)*(.6+.1*t)) for t in np.linspace(0, 1.4, 14)], .0085, '#fff4c8', 8)
    for x, z in ((-.030, -.030), (.050, -.060), (-.090, -.020)): s += ball('Leaf', .012, .005, .008, '#3ac85a', 8, 5).move(x, .054, z)
    # A drumstick sticks out.
    d = ball('Gloss', .050, .064, .046, two('#c8641c', '#f0a04a', -.05, .06), 18, 13)+sausage('Bone', [(0, .050, 0), (0, .124, 0)], .0140, '#fff8ec', 9)
    for k in (-1, 1): d += ball('Bone', .018, .016, .014, '#ffffff', 11, 8).move(k*.013, .132, 0)
    s += d.turn(z=-.60, x=-.2).move(.040, .080, -.040)
    for x, k in ((-.100, 1.), (-.040, .8)): s += sausage('Gloss', smooth_path([(x, .090, 0), (x+.024*k, .122, 0), (x-.012*k, .158, 0), (x+.016*k, .200*k+.02, 0)], 18), np.interp(np.linspace(0, 1, 19), [0, .4, 1], [.006, .016*k, .004]), '#ffffff', 9)
    s += heart(26, 10).size(.036, .036, .030).finish('Gloss').tint(lambda v, c: mix('#fff4dc', '#ffffff', v[:, 1]*0)).turn(x=.62).move(0, -.034, .138)
    r.put(s.turn(x=.36).move(0, -.030, 0), r.node('ChickenSoup'))


def lunchbox(r):
    """Somebody still cuts off the crusts for you."""
    s = bun('Gloss', .320, .100, .210, two('#e83a4a', '#ff8a8a', -.05, .05), .4, 10).move(0, -.070, 0)+bun('Gloss', .326, .018, .216, '#fff4dc', .5, 8).move(0, -.018, 0)
    lid = bun('Gloss', .320, .076, .210, two('#ff5a6a', '#ffb0b0', -.04, .04), .5, 10)+star('Gilt', .044, '#ffe05a', 5, .3, .5).turn(x=-pi/2).move(0, .040, 0)
    s += lid.move(0, .038, .105).turn(x=-.95).move(0, -.010, -.105)
    sand = plate('Gloss', [(-.074, -.040), (.074, -.040), (0, .064)], .030, '#ffe0a8', .004)+plate('Gloss', [(-.080, -.046), (.080, -.046), (0, .070)], .010, '#6ad05a', .002).move(0, 0, -.022)+plate('Gloss', [(-.076, -.042), (.076, -.042), (0, .066)], .010, '#ff5a4a', .002).move(0, 0, -.034)+plate('Gloss', [(-.074, -.040), (.074, -.040), (0, .064)], .026, '#ffe0a8', .004).move(0, 0, -.054)
    s += sand.turn(x=-.35, y=.2).move(-.066, .030, .030)
    s += ball('Gloss', .046, .044, .046, two('#ff2a3a', '#ff8a6a', -.04, .04), 18, 12).move(.082, .010, .030)+sausage('Gloss', [(.082, .048, .030), (.088, .072, .030)], .0045, '#6a3a1c', 6)+ball('Leaf', .020, .008, .010, '#5ad06a', 9, 6).turn(z=.4).move(.104, .066, .030)
    s += bun('Gilt', .050, .030, .014, GOLD, .7, 6).move(0, -.040, .108)
    r.put(s.turn(x=.34, y=-.36).move(0, .004, 0).size(.98), r.node('Lunchbox'))


def thread(r):
    """Wear it until you see a stork."""
    s = Shape()
    for k, c, lo in ((-1, '#ff2a40', '#c80a24'), (1, '#ffffff', '#d8d8f4')):
        t = ball('Cloth', .036, .034, .036, c, 16, 11)
        for i in range(12):
            a = tau*i/12; t += sausage('Cloth', [(.014*cos(a), -.018, .014*sin(a)), (.036*cos(a), -.070, .036*sin(a)), (.046*cos(a), -.128, .046*sin(a))], [.0145, .0150, .0085], two(lo, c, -.13, -.03), 7, 8)
        t += ring('Gilt', .027, .0088, GOLD, 18, 7).move(0, -.026, 0)
        s += t.turn(z=k*.24).move(k*.068, -.056, .010*k)
    # Two threads, wound around each other, tied in a bow.
    for j, c in enumerate(('#ff2a40', '#ffffff')):
        off = lambda i, j=j: np.array([.0085*cos(i*.95+pi*j), .0085*sin(i*.95+pi*j), .0085*cos(i*.95+pi*j+1.6)])
        for k in (-1, 1):
            loop = smooth_path([(0, .060, .02), (k*.060, .150, .03), (k*.150, .160, .01), (k*.170, .080, 0), (k*.080, .050, .01), (0, .060, .02)], 44)
            s += tube('Cloth', [p+off(i) for i, p in enumerate(loop)], .0088, c, 7)
            fall = smooth_path([(0, .060, .02), (k*.036, .010, .02), (k*.066, -.034, .010*k)], 18)
            s += tube('Cloth', [p+off(i) for i, p in enumerate(fall)], .0088, c, 7)
    s += ball('Cloth', .026, .024, .022, '#ff4a5a', 14, 10).move(0, .062, .026)
    r.put(s.move(0, .016, 0).size(1.05), r.node('Martenitsa'))


def basket(r):
    """The first one is on him."""
    def side(u, v):
        x = (u*2-1)*.112*(1+.04*v); y = -.165+.250*v
        return (x, y+.010*sin(u*21.)*(v > .93), .060*(1-.25*(u*2-1)**4)*(1-.10*v))
    c = two('#ff8a6a', '#ffd8c0', -.16, .08)
    s = grid('Cloth', side, 26, 12, c)+grid('Cloth', lambda u, v: tuple(np.array(side(1-u, v))*np.array([1, 1, -1])), 26, 12, c)+bun('Cloth', .222, .240, .092, c, .2, 6).move(0, -.046, 0)
    for z in (-.056, .056):
        s += tube('Gilt', smooth_path([(-.056, .070, z), (-.050, .150, z*.7), (0, .186, z*.6), (.050, .150, z*.7), (.056, .070, z)], 22), .0085, '#ff5a7a', 8)
    s += small_sun(.040, '#ffffff', '#ffe05a', n=9).move(0, -.060, .064)
    s += ball('Gloss', .036, .044, .032, '#ff3a4a', 16, 11).move(-.052, .096, 0)+ball('Leaf', .022, .008, .010, '#5ad06a', 9, 6).turn(z=.5).move(-.036, .146, 0)
    s += sausage('Gloss', [(.040, .060, 0), (.058, .150, 0), (.086, .186, 0)], [.024, .024, .020], '#f0b060', 12, 10)
    for i in range(3): s += sausage('Gloss', [(.030+.013*i, .096+.026*i, .022), (.066+.010*i, .100+.024*i, .020)], .0042, '#fff0c8', 6)
    s += fat_leaf('Leaf', .110, .060, .016, two('#2aa84a', '#a0f07a', 0, .1), .4).move(0, .080, -.016)
    t = bun('Gloss', .076, .044, .012, '#7ae05a', .5, 6)+ball('Gloss', .007, .007, .008, '#ffffff', 7, 5).move(-.026, 0, .002)
    s += t.turn(z=-.35).move(.104, .024, .076)
    r.put(s.turn(y=-.30).move(0, -.004, 0), r.node('ShoppingBag'))


def gloves(r):
    """Roses are no problem."""
    s = Shape()
    for k in (-1, 1):
        c = Clay((-.13, -.20, -.10), (.15, .22, .10), .0085)
        c.egg((0, -.010, 0), (.066, .070, .040), k=.02)
        for i, (x, l) in enumerate(((-.044, .088), (-.014, .106), (.018, .100), (.046, .078))): c.rope([(x*.9, .030, 0), (x*1.25, .050+l*.9, 0)], [.022, .021], k=.012, n=8)
        c.rope([(.044, -.020, .010), (.092, .020, .018), (.104, .050, .018)], [.026, .023, .021], k=.018, n=8)
        q = lighten(c.hide(0).smooth(2), 1500)
        g = make('Cloth', q.v, [tuple(f) for f in q.f.tolist()], two('#2a9a4a', '#a0f07a', -.06, .14))
        g += turned_('Cloth', [(0, -.150), (.066, -.150), (.076, -.138), (.062, -.080), (.050, -.062), (0, -.060)], '#fff0d0', 24, 18).size(1, 1, .70)+ring('Cloth', .066, .010, '#ff7a5a', 26, 8).size(1, 1, .72).move(0, -.138, 0)
        g += flower(.030, '#ff6aa8', '#ffe05a', 5, .2).turn(x=pi/2).move(0, -.004, .042)
        s += g.size(k, 1, 1).turn(z=-k*.30).move(k*.074, -.004+.010*k, -.02*k) if k > 0 else g.size(k, 1, 1).flip().turn(z=-k*.30).move(k*.074, -.004, .03)
    r.put(s.size(1.04), r.node('GardenGloves'))


def credit(r):
    """He writes it down."""
    s = bun('Gloss', .340, .220, .020, lambda v: mix('#1c5af0', '#5ae0ff', ease(-.16, .16, v[:, 0]+.5*v[:, 1])), .22, 9)
    s += bun('Gilt', .054, .042, .008, GOLD, .5, 6).move(-.098, .030, .011)
    for y in (-.010, .010): s += sausage('Gloss', [(-.122, .030+y, .016), (-.074, .030+y, .016)], .0026, '#a8641c', 5)
    s += sausage('Gloss', [(-.098, .012, .016), (-.098, .048, .016)], .0026, '#a8641c', 5)
    for i in range(4):
        for j in range(4): s += ball('Gloss', .0068, .0078, .004, '#ffffff', 7, 5).move(-.128+.066*i+.0145*j, -.030, .012)
    s += sausage('Gloss', [(-.128, -.072, .012), (-.040, -.072, .012)], .0062, '#c8f0ff', 6)
    s += star('Gloss', .038, '#ff7ad8', 5, .28, .55).move(.108, -.060, .013)
    s += small_sun(.024, GOLD, '#fff0a0', n=8).move(.118, .066, .014)
    s += bun('Gloss', .342, .036, .006, INK, .1, 5).move(0, .062, -.011)
    r.put(s.turn(y=-.46, z=.16, x=-.12), r.node('CreditCard'))


def wishbone(r):
    """Pull."""
    path = smooth_path([(-.120, -.190, 0), (-.110, -.070, .010), (-.046, .060, .014), (0, .110, .010), (.046, .060, .014), (.110, -.070, .010), (.120, -.190, 0)], 46)
    s = tube('Bone', path, np.interp(np.linspace(0, 1, 47), [0, .07, .3, .5, .7, .93, 1], [.030, .021, .018, .027, .018, .021, .030]), two('#f0d8b0', '#fffdf4', -.2, .1), 13)
    for k in (-1, 1): s += ball('Bone', .032, .030, .026, '#fff8e8', 14, 10).move(k*.121, -.194, 0)
    s += turned_('Bone', [(0, .100), (.028, .104), (.034, .140), (.020, .176), (0, .184)], '#fffdf4', 18, 20).size(1, 1, .6)
    for k in (-1, 1): s += ball('Gloss', .040, .026, .016, '#ff4a8a', 15, 9).turn(z=k*.35).move(k*.040, .092, .028)
    s += ball('Gloss', .016, .016, .014, '#c81c5a', 11, 8).move(0, .088, .036)
    for x, y, k in ((-.190, .080, .030), (.180, .120, .024), (.0, -.060, .022)): s += star('Glow', k, '#ffe88a', 4, .3, .34).move(x, y, 0)
    r.put(s.turn(z=.14).move(0, .010, 0).size(1.0), r.node('Wishbone'))


def ribbon(r):
    """There is always one more in there."""
    s = bun('Gloss', .250, .190, .210, two('#8a3ae8', '#d8a0ff', -.1, .1), .22, 10).move(0, -.074, 0)+bun('Gloss', .274, .056, .234, two('#a85aff', '#ecc8ff', -.02, .03), .35, 9).move(0, .040, 0)
    for q in (0, pi/2):
        s += (bun('Gloss', .052, .196, .216, '#ff4a9a', .2, 6).move(0, -.074, 0)+bun('Gloss', .054, .062, .240, '#ff6ab0', .3, 6).move(0, .040, 0)).turn(y=q).size(1.0 if q == 0 else 1.14, 1, 1.0 if q == 0 else .9)
    for k in (-1, 1):
        l = smooth_path([(0, .076, 0), (k*.050, .150, 0), (k*.120, .150, .0), (k*.110, .092, 0), (0, .078, 0)], 26)
        s += tube('Gloss', l, .023, two('#ff3a8a', '#ff9ac8', .07, .16), 11).size(1, 1, 1.35)
        s += sausage('Gloss', [(k*.010, .076, .02), (k*.060, .080, .080), (k*.080, .050, .124)], [.017, .018, .014], '#ff4a9a', 9, 10)
    s += ball('Gloss', .028, .024, .028, '#ffc0dc', 15, 10).move(0, .084, 0)
    for x, y, z in ((-.080, -.050, .106), (.078, -.100, .106), (-.070, -.130, .106), (.076, -.024, .106)): s += ball('Gloss', .015, .015, .005, '#ffe05a', 12, 6).move(x, y, z)
    r.put(s.turn(y=-.42, x=.20).move(0, .006, 0).size(.96), r.node('GiftRibbon'))


def matryoshka(r):
    """And in the smallest one there is another one."""
    def doll(k, c, scarf, face_=True):
        d = turned_('Gloss', [(0, -.190), (.090, -.188), (.108, -.170), (.120, -.090), (.106, -.010), (.076, .040), (.082, .090), (.066, .150), (.030, .178), (0, .182)], lambda v: mix(c, scarf, ease(-.01, .02, v[:, 1])), 38, 44)
        d += ball('Gloss', .060, .064, .034, '#ffe0c0', 24, 13).move(0, .090, .052)
        d += eyes(.021, .096, .084, .0085)+sausage('Gloss', [(-.010, .070, .086), (0, .065, .087), (.010, .070, .086)], .0040, '#c8143a', 6, 7)
        for q in (-1, 1): d += ball('Gloss', .012, .008, .005, '#ff8a8a', 9, 6).move(q*.034, .078, .080)+sausage('Gloss', [(q*.004, .142, .072), (q*.034, .128, .072), (q*.050, .098, .066)], .0085, '#6a2a14', 7, 8)
        d += flower(.046, '#ff5a7a', '#ffe05a', 6, .2).turn(x=pi/2-.1).move(0, -.074, .122)
        for q in (-1, 1): d += ball('Leaf', .024, .011, .006, '#4ad06a', 10, 6).turn(z=q*.5).move(q*.050, -.100, .110)
        d += ring('Gilt', .118, .0075, GOLD, 38, 7).move(0, -.128, 0)
        return d.size(k)
    s = doll(1., '#e8283a', '#ffb01c').move(-.052, .010, -.040)+doll(.62, '#2a7af0', '#ff6ab0').move(.088, -.064, .060)+doll(.38, '#2ab86a', '#ffe05a').move(-.024, -.110, .134)
    r.put(s.size(.98), r.node('Matryoshka'))


def dice(r):
    """Something else, please."""
    pips = {1: ((0, 0),), 2: ((-1, 1), (1, -1)), 3: ((-1, 1), (0, 0), (1, -1)), 4: ((-1, 1), (1, 1), (-1, -1), (1, -1)), 5: ((-1, 1), (1, 1), (0, 0), (-1, -1), (1, -1)), 6: ((-1, 1), (1, 1), (-1, 0), (1, 0), (-1, -1), (1, -1))}
    def die(w, c, ink, faces):
        d = bun('Gloss', w, w, w, c, .34, 11, .02)
        for n, (rx, ry) in zip(faces, ((0, 0), (0, pi/2), (0, -pi/2), (-pi/2, 0), (pi/2, 0), (0, pi))):
            f = Shape()
            for a, b in pips[n]: f += ball('Gloss', w*.085, w*.085, w*.030, ink, 13, 7).move(a*w*.25, b*w*.25, w*.505)
            d += f.turn(x=rx).turn(y=ry)
        return d
    s = die(.205, two('#ff2a4a', '#ff8a8a', -.1, .1), '#ffffff', (5, 3, 4, 6, 1, 2)).turn(x=.46, y=.62).move(-.056, -.030, 0)+die(.140, two('#d8e0ff', '#ffffff', -.07, .07), '#3a2ad0', (2, 6, 1, 3, 4, 5)).turn(x=.30, y=-.52, z=.35).move(.122, .080, .040)
    for a in (.55, .95): s += sausage('Glow', [(.122+.130*cos(t), .080+.130*sin(t), .04) for t in np.linspace(a, a+.26, 6)], .0055, '#fff0a0', 6)
    r.put(s.size(1.02), r.node('Dice'))


def salt(r):
    """Popcorn without it is only corn."""
    s = turned_('Crystal', [(0, -.190), (.090, -.188), (.104, -.170), (.092, -.060), (.074, .040), (.072, .060), (0, .064)], two('#a8d8ff', '#f0faff', -.18, .06), 36, 30)
    s += turned_('Snow', [(0, -.176), (.084, -.174), (.088, -.150), (.082, -.080), (0, -.070)], '#ffffff', 30, 18).size(1.02)
    s += turned_('Gilt', [(0, .050), (.082, .050), (.086, .066), (.082, .110), (.060, .146), (0, .158)], two('#8a9ad8', '#ffffff', .05, .15), 34, 24)
    for i in range(7):
        a = tau*i/6; d = 0 if i == 6 else .034
        s += ball('Gloss', .0072, .005, .0072, INK, 8, 5).move(d*cos(a), .157-.010*(d > 0), d*sin(a))
    s += bun('Gloss', .070, .058, .010, '#38a0ff', .6, 6).move(0, -.040, .084)+sausage('Gloss', [(.014, -.028, .092), (-.006, -.024, .093), (-.012, -.034, .093), (.010, -.046, .093), (.004, -.058, .092), (-.014, -.054, .092)], .0050, '#ffffff', 7, 16)
    s = s.turn(z=-.72).move(-.020, .030, 0)
    q = random.Random(5)
    for i in range(16):
        t = i/15
        s += bun('Snow', .013, .013, .013, '#ffffff', .4, 4).turn(x=q.random()*3, y=q.random()*3).move(.128+.05*q.random()+.02*t, .100-.300*t, .06*(q.random()-.5))
    r.put(s.size(.98), r.node('SaltShaker'))


def sugar(r):
    """Whatever it is, now it tastes good."""
    s = Shape()
    q = random.Random(9)
    for w, at, rot, seed in ((.150, (-.074, -.090, .010), (.10, .42, 0), 1), (.146, (.092, -.096, -.030), (.05, -.30, 0), 2), (.140, (.008, .044, .010), (.12, .14, .16), 3)):
        c = bun('Snow', w, w, w, two('#d8e4ff', '#ffffff', -.08, .08), .22, 9)
        for i in range(26):
            side = i % 3; p = [q.uniform(-.42, .42)*w for _ in range(3)]; p[side] = (1 if (i//3) % 2 else -1)*w*.498
            c += ball('Glow' if i % 9 == 0 else 'Snow', .0052, .0052, .0052, '#ffffff', 6, 4).move(*p)
        s += c.turn(*rot).move(*at)
    s += eyes(.024, .054, .084, .011)+sausage('Gloss', [(-.016, .026, .086), (0, .018, .087), (.016, .026, .086)], .0048, INK, 6, 7)
    for k in (-1, 1): s += ball('Gloss', .013, .009, .005, '#ff9ab8', 9, 6).move(k*.044, .034, .082)
    for x, y, k, c in ((-.150, .090, .032, '#ffe88a'), (.150, .100, .026, '#ff9ad8'), (.110, .180, .020, '#8ae8ff')): s += star('Glow', k, c, 4, .3, .34).move(x, y, 0)
    r.put(s.move(0, .012, 0), r.node('SugarCube'))


def train(r):
    """All aboard. Everybody else: mind your feet."""
    wheel = lambda k, c: lathe('Gloss', [(0, -.012), (k-.006, -.012), (k, -.006), (k, .006), (k-.006, .012), (0, .012)], c, 22).turn(x=pi/2)+ball('Gilt', k*.36, k*.36, .016, GOLD, 10, 7)
    e = bun('Gloss', .210, .030, .110, '#2a2a78', .5, 7).move(0, -.050, 0)+pill('Gloss', .046, .160, '#ff3a3a', 22).turn(z=pi/2).move(.122, .006, 0)+ring('Gilt', .047, .0075, GOLD, 26, 7).turn(z=pi/2).move(.010, .006, 0)+ring('Gilt', .047, .0075, GOLD, 26, 7).turn(z=pi/2).move(.066, .006, 0)
    e += bun('Gloss', .084, .120, .104, two('#2a6af0', '#6ab0ff', -.05, .08), .3, 8).move(-.064, .020, 0)+bun('Gloss', .108, .022, .128, '#ffc23c', .7, 7).move(-.064, .088, 0)
    for z in (-.053, .053): e += bun('Glow', .040, .040, .006, '#fff0b0', .5, 5).move(-.064, .034, z)
    e += turned_('Gilt', [(0, 0), (.015, 0), (.015, .034), (.026, .056), (.022, .062), (0, .060)], GOLD, 18, 18).move(.082, .044, 0)+ball('Glow', .017, .017, .010, '#fff6c0', 12, 8).turn(y=pi/2).move(.126, .012, 0)
    for k in (-1, 1): e += ball('Gloss', .009, .012, .006, INK, 9, 6).turn(y=pi/2).move(.122, .030, k*.020)
    for z in (-.058, .058):
        for x, k in ((-.066, .034), (.012, .024), (.072, .024)): e += wheel(k, '#ff7a2a').move(x, -.064+(.034-.024 if k < .03 else 0)*-1, z)
    w = bun('Gloss', .130, .062, .100, two('#2aa85a', '#8af07a', -.03, .03), .35, 7).move(0, -.012, 0)
    for x, z, c in ((-.030, 0, '#ffd23f'), (.026, .012, '#ff6ab0'), (0, -.018, '#6ad0ff')): w += ball('Gloss', .030, .030, .030, c, 13, 9).move(x, .030, z)
    for z in (-.054, .054):
        for x in (-.036, .036): w += wheel(.022, '#ffb01c').move(x, -.052, z)
    s = e.move(.080, 0, 0)+w.move(-.110, -.010, 0)+sausage('Gilt', [(-.040, -.050, 0), (-.030, -.050, 0)], .008, GOLD, 6)
    for x, y, k in ((.150, .150, .022), (.120, .186, .030), (.070, .214, .024)): s += ball('Snow', k, k, k, '#ffffff', 12, 9).move(x, y, 0)
    r.put(s.turn(y=-.46, x=.12).move(-.010, -.030, 0).size(1.06), r.node('ToyTrain'))


def horseshoe(r):
    """The right way up."""
    path = [(-.100, .150, 0), (-.128, .040, 0)]+[(-.120*cos(t), -.050-.110*sin(t), 0) for t in np.linspace(.15, pi-.15, 13)]+[(.128, .040, 0), (.100, .150, 0)]
    s = tube('Gilt', smooth_path(path, 50), .040, lambda v: mix('#7a8ad8', '#f0f4ff', ease(-.16, .15, v[:, 1])), 16).size(1, 1, .62)
    for k in (-1, 1): s += ball('Gilt', .044, .032, .028, '#e0e8ff', 16, 10).move(k*.098, .156, 0)
    pts = smooth_path(path, 50)
    for i in (6, 13, 20, 30, 37, 44): s += ball('Gloss', .0110, .0110, .006, '#2a2478', 10, 6).move(pts[i][0], pts[i][1], .024)
    leaf = lambda: heart(22, 9).size(.030, .030, .030).finish('Leaf').tint(lambda v, c: mix('#1fae52', '#8cf07a', ease(-.02, .03, v[:, 1]))).move(0, .034, 0)
    c = Shape()
    for i in range(4): c += leaf().turn(z=tau*i/4+pi/4)
    s += c.size(1.15).move(0, -.158, .040)+ball('Gilt', .010, .010, .010, GOLD, 8, 6).move(0, -.158, .058)
    for x, y, k in ((0, .070, .034), (-.034, .000, .018), (.040, .012, .020)): s += star('Glow', k, '#ffe88a', 4, .3, .34).move(x, y, 0)
    r.put(s.turn(z=-.10).move(0, .010, 0), r.node('Horseshoe'))


ALL = (trophy, sunflower, cape, broken_heart, crown_, diploma, album, deal, panel, darts, bowling, drill, icecream, slots, domino, punch, cat, snuffer, paint, boomerang,
       cloud, mirror, pillow, moon, gong, helmet, teddy, anchor, duck, snap, garlic, hourglass, cuckoo, feather, skateboard, drum, soup, lunchbox, thread, basket,
       gloves, credit, wishbone, ribbon, matryoshka, dice, salt, sugar, train, horseshoe)

if __name__ == '__main__':
    room = Room('Curios')
    names = sys.argv[1:]
    for thing in ALL:
        if names and thing.__name__ not in names: continue
        try:
            thing(room)
        except Exception as wrong:
            if not names: raise
            import traceback; traceback.print_exc(limit=-3); print('IN', thing.__name__)
    room.write('curios/curios.glb' if not names else '/tmp/curios.glb', reach=.12, samples=32)
