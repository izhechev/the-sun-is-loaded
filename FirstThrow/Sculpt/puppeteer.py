# The Puppeteer, the second boss of the fair, and the king he plays with. A white mask with a jaw like a ventriloquist's doll, a ruff, a cloak full of night,
# and two gloves that belong to nobody. `python3 puppeteer.py`. How he moves is in Game/fair/puppeteer.gd.
from dough import *

RED, CREAM, GOLD, NIGHT, VIOLET, WHITE, PORCELAIN, ROSE = '#f01c3c', '#fff0d6', '#ffc83e', '#1c0a5a', '#5a22c8', '#ffffff', '#fdf3ea', '#ff5a94'
WOOD = [(-.6, '#b0582a'), (.6, '#f0a058')]


def head():
    """The mask, and the hood around it. Two pieces of the mask can fall out: under them is nothing but dark wood."""
    h = Dough((-1.22, -1.12, -1.02), (1.22, 1.62, 1.06), .0175, .010)
    # A hood that ends in two points like a crescent moon.
    cloth = [(-.9, '#2a0f7a'), (.2, '#4a1cb8'), (1.2, '#7a3af0')]
    h.egg((0, .06, -.20), (.98, 1.02, .74), cloth)
    for s in (-1, 1):
        h.rope([(s*.50, .72, -.18), (s*.86, 1.02, -.16), (s*1.02, 1.32, -.06), (s*.86, 1.50, .06)], [.34, .24, .15, .06], cloth, k=.12)
        h.egg((s*.85, 1.50, .06), .085, GOLD, k=.02)
    h.egg((0, .02, .30), (.80, .86, .46), INK, k=.04, op=CUT)
    h.rope([(.84*sin(q), .02+.90*cos(q), .36-.10*abs(sin(q))) for q in np.linspace(0, tau, 81)], .080, GOLD, k=.02, n=0)
    # The mask itself.
    h.egg((0, .04, .16), (.735, .800, .560), PORCELAIN, k=.01)
    for s in (-1, 1):
        h.egg((s*.44, -.10, .50), (.215, .175, .165), PORCELAIN, k=.09)
        h.eye((s*.300, .215, .590), .205, PORCELAIN, deep=.06, k=.03)
    h.brow([(.050, .290, .775), (.200, .435, .760), (.420, .560, .625), (.610, .600, .400)], [.052, .090, .084, .030])
    # A star over one eye, and what is left of a tear under the other.
    h.star((.395, .615, .575), .105, .034, GOLD)
    h.tear((-.335, -.035, .705), (0, -1, .1), .190, .046, '#3a6aff', .12, k=.012)
    h.star((0, .690, .520), .150, .040, ROSE, points=8, sharp=.35)
    # Where the two pieces are missing.
    for at, r in SHARDS:
        h.egg(at, r, [(-1, '#3a1430'), (1, '#6a2a3a')], k=.012, op=CUT)
    # The mouth: a straight cut with a jaw under it.
    lip = lambda x: -.300+.34*np.abs(x)**1.5
    h.field(lambda x, y, z: np.maximum(np.maximum(np.abs(x)-.415, y-lip(x)), .10-z), WINE, k=.012, op=CUT, low=(-.50, -1.05, .05), high=(.50, -.10, 1.0))
    h.rope([(x, lip(x)+.030, .165+.560*sqrt(max(0, 1-(x/.735)**2-((lip(x)-.04)/.80)**2))) for x in np.linspace(-.40, .40, 21)], [.030]+[.052]*19+[.030], RED, k=.012, n=0)
    for x, l, t in ((-.310, .15, .050), (-.185, .25, .064), (-.050, .14, .048), (.085, .27, .066), (.215, .15, .050), (.325, .18, .048)):
        z = .165+.560*sqrt(max(0, 1-(x/.735)**2-((lip(x)-.04)/.80)**2))
        h.tooth((x, lip(x)+.020, z-.055), (x*.2, -1, .02), l+.03, t)
    def blush(c, v, n):
        c = cheeks(c, v, (.500, -.075, .640), .175, ROSE, .8)
        return c
    return h.skin(12500, blush)


SHARDS = [((-.330, .545, .545), (.200, .170, .150)), ((.535, -.215, .505), (.165, .150, .165))]


def jaw():
    """Seen from its hinge at the height of his ears. Two seams run down from the corners of his mouth."""
    o = np.array([0, -.26, .10])
    j = Dough((-.50, -.72, -.12), (.50, .16, .78), .0135)
    lip = lambda x: -.300+.34*np.abs(x)**1.5
    j.egg(np.array([0, .04, .16])-o, (.735, .800, .560), PORCELAIN, k=0)
    j.field(lambda x, y, z: np.maximum(np.maximum(np.abs(x)-.392, y+o[1]-lip(x)+.022), .06-(z+o[2])), None, k=.02, op=KEEP)
    j.egg(np.array([0, -.40, .30])-o, (.330, .200, .330), WINE, k=.02, op=CUT)
    j.egg(np.array([0, -.47, .42])-o, (.200, .070, .250), TONGUE, k=.02)
    f = lambda x: .165+.560*sqrt(max(0, 1-(x/.735)**2-((lip(x)-.04)/.80)**2))
    j.rope([np.array([x, lip(x)-.050, f(x)-.012])-o for x in np.linspace(-.365, .365, 19)], [.026]+[.048]*17+[.026], RED, k=.012, n=0)
    for x, l, t in ((-.250, .15, .050), (-.115, .11, .042), (.020, .16, .052), (.150, .11, .042), (.275, .15, .050)):
        j.tooth(np.array([x, lip(x)-.055, f(x)-.060])-o, (x*.2, 1, .02), l+.03, t)
    j.egg(np.array([0, -.700, .520])-o, (.12, .07, .10), PORCELAIN, k=.06)
    return j.skin(2600)


def shard(k):
    """A piece of the mask, seen from its own middle."""
    at, r = np.array(SHARDS[k][0]), np.array(SHARDS[k][1])
    s = Dough(-r*1.35-.02, r*1.35+.02, .0115)
    s.egg(np.array([0, .04, .16])-at, (.738, .803, .563), PORCELAIN, k=0)
    if k == 1:
        s.egg(np.array([.44, -.10, .50])-at, (.215, .175, .165), PORCELAIN, k=.09)
    s.egg((0, 0, 0), r*.97, None, k=.01, op=KEEP)
    if k == 0:
        s.star(np.array([-.395, .600, .585])-at, .080, .030, GOLD)
    def blush(c, v, n):
        return dab(c, ROSE, .8*soft(1.05, .15, near(v, np.array([.500, -.075, .640])-at, .175))) if k == 1 else c
    return s.skin(620, blush)


def body():
    """A cloak like a bell, and a ruff as wide as a wheel."""
    b = Dough((-1.62, -2.20, -1.24), (1.62, .30, 1.28), .0235, .012)
    sky = [(-2.2, '#0e0440'), (-1.2, NIGHT), (-.2, '#3a14a0')]

    def bell(x, y, z):
        t = np.clip((-.15-y)/1.95, 0, 1)
        fold = .055*t*np.sin(np.arctan2(x, z)*11)
        r = .52+.86*t**1.3+fold
        return np.maximum((np.hypot(x, z*1.22)-r)*.8, np.maximum(y+.02, -2.12-y))
    b.field(bell, sky, k=0, op=ADD)
    # The ruff: a disc in deep pleats.
    def ruff(x, y, z):
        r = np.hypot(x, z*1.12); a = np.arctan2(x, z*1.12)
        return np.maximum(np.maximum(np.abs(y+.02-.10*(r-.6)-.085*np.sin(a*22)*soft(.35, .85, r))-.055, r-1.16), .30-r)*.7
    b.field(ruff, [(-.2, '#d8d0ff'), (.05, WHITE)], k=.02, op=ADD)
    b.rope([(0, -.12, .52), (0, -.60, .72), (0, -1.40, .98)], [.10, .10, .10], '#4a1cc0', k=.06)
    for y, z in ((-.42, .700), (-.78, .835), (-1.16, .975)):
        b.egg((0, y, z), (.105, .105, .060), GOLD, k=.012)
    q = np.random.default_rng(4)
    stars = []
    for i in range(46):
        a, t = q.uniform(-3.1, 3.1), q.uniform(.10, .96)
        r = .52+.86*t**1.3+.055*t*sin(a*11)
        if abs(a) > .22:
            stars.append((r*sin(a), -.15-1.95*t, r*cos(a)/1.22, q.uniform(.022, .060)))
    def night(c, v, n):
        for x, y, z, k in stars:
            c = dab(c, '#ffe89a', soft(1.15, .85, near(v, (x, y, z), k)))
        return c
    return b.skin(12000, night)


def palm():
    """The right glove without its fingers. They hang at the knuckles, and the thumb has a place of its own. Its palm looks toward -X."""
    p = Dough((-.42, -.86, -.50), (.42, .32, .50), .0145)
    p.egg((0, -.10, 0), (.215, .300, .330), WHITE).egg((.02, -.36, 0), (.200, .200, .255), WHITE, k=.10)
    p.rope([(0, -.50, .215*0), (0, -.72, 0)], [.205, .270], WHITE, k=.05, n=0).rope([(.250*sin(q), -.60, .290*cos(q)) for q in np.linspace(0, tau, 41)], .075, WHITE, k=.02, n=0)
    p.egg((.235, -.58, 0), (.05, .075, .075), GOLD, k=.01)
    for z in (-.16, 0, .16):
        p.rope([(.205, .06, z), (.235, -.10, z), (.205, -.26, z)], [.012, .022, .012], '#3a1a8a', k=.012, n=12)
    return p.skin(2100)


def fingers():
    f = Dough((-.42, -.20, -.46), (.30, .72, .46), .0135)
    for z, l, r in ((-.255, .40, .098), (-.085, .52, .108), (.085, .55, .110), (.250, .47, .104)):
        f.rope([(0, -.06, z), (-.01, l*.5, z*1.08), (-.09, l, z*1.14)], [r, r*1.02, r*.92], WHITE, k=.02, n=14)
    return f.skin(1800)


def thumb():
    t = Dough((-.44, -.18, -.18), (.18, .44, .44), .0125)
    t.rope([(0, 0, 0), (-.08, .12, .14), (-.18, .28, .20)], [.110, .112, .092], WHITE, k=.02, n=14)
    return t.skin(620)


def cross():
    """What the strings hang on. One good throw and he drops it."""
    c = Dough((-.62, -.14, -.62), (.62, .22, .62), .0125)
    for a in (.0, pi/2):
        c.rope([(-.50*cos(a), 0, -.50*sin(a)), (.50*cos(a), 0, .50*sin(a))], .062, WOOD, k=.01, n=0)
        for s in (-1, 1):
            c.egg((s*.52*cos(a), 0, s*.52*sin(a)), .082, GOLD, k=.01)
    c.egg((0, .05, 0), (.13, .10, .13), RED, k=.02).star((0, .10, 0), .001, .001, GOLD)
    return c.skin(1100)


def king():
    """A king of wood. He has a crown, a sword, a moustache and nothing to say."""
    b = Dough((-.42, -.40, -.34), (.42, .40, .36), .0125)
    b.drum((0, 0, 0), .300, .210, .300, [(-.3, '#a00a2a'), (.3, RED)], edge=.06).rope([(.31*sin(q), -.27, .31*cos(q)) for q in np.linspace(0, tau, 41)], .055, WHITE, k=.015, n=0)
    b.rope([(.250*sin(q), -.02, .250*cos(q)) for q in np.linspace(0, tau, 41)], .040, GOLD, k=.012, n=0)
    for y in (.10, .20):
        b.egg((0, y, .225), .036, GOLD, k=.008)
    h = Dough((-.42, -.28, -.40), (.42, .78, .44), .0125)
    h.egg((0, .12, 0), (.275, .300, .265), '#ffcf9a').egg((0, .03, .16), (.20, .15, .15), '#ffcf9a', k=.06)
    h.drum((0, .47, 0), .235, .285, .115, GOLD, edge=.03)
    for i in range(7):
        a = tau*i/7
        h.tear((.255*sin(a), .53, .255*cos(a)), (sin(a)*.2, 1, cos(a)*.2), .17, .062, GOLD, .2, k=.012).egg((.292*sin(a), .47, .292*cos(a)), .034, (RED, '#3a9aff')[i % 2], k=.006)
    for s in (-1, 1):
        h.rope([(0, .045, .315), (s*.12, .055, .310), (s*.23, .125, .250)], [.052, .050, .016], '#5a2a1a', k=.015, n=16)
        h.egg((s*.105, .190, .235), (.052, .064, .034), WHITE, k=.008).egg((s*.098, .183, .266), (.026, .034, .018), INK, k=.006)
        h.rope([(s*.035, .235, .270), (s*.10, .285, .258), (s*.17, .300, .215)], [.020, .030, .014], '#5a2a1a', k=.01, n=12)
    for i, x in enumerate((-.09, -.03, .03, .09)):
        h.tooth((x, .005, .285), (0, -1, .1), (.07, .10)[i % 2], .028)
    a = Dough((-.16, -.52, -.16), (.16, .12, .16), .0115)
    a.rope([(0, 0, 0), (0, -.36, .0)], [.075, .066], RED, k=0, n=0).egg((0, -.41, 0), .078, '#ffcf9a', k=.02).rope([(.085*sin(q), -.33, .085*cos(q)) for q in np.linspace(0, tau, 25)], .026, GOLD, k=.008, n=0)
    l = Dough((-.16, -.50, -.18), (.16, .10, .28), .0115)
    l.rope([(0, 0, 0), (0, -.34, 0)], [.080, .070], '#fff0d6', k=0, n=0).egg((0, -.40, .06), (.095, .075, .160), '#2a1a5a', k=.02)
    s = Dough((-.18, -.16, -.10), (.18, .86, .10), .0115)
    s.rope([(0, -.10, 0), (0, .06, 0)], .032, '#5a2a1a', k=0, n=0).rope([(-.12, .07, 0), (.12, .07, 0)], .032, GOLD, k=.01, n=0).tear((0, .06, 0), (0, 1, 0), .74, .072, [(.1, '#cfe0ff'), (.8, WHITE)], .22, k=.01).egg((0, -.12, 0), .044, RED, k=.008)
    return b.skin(1300), h.skin(3000), a.skin(520), l.skin(520), s.skin(420)


if __name__ == '__main__':
    kb, kh, ka, kl, ks = king()
    parts = [('Body', body(), (0, 0, 0), None, 1.1), ('Head', head(), (0, .62, .10), 'Body', 1.5), ('Jaw', jaw(), (0, -.26, .10), 'Head', 1.1),
             ('Shard0', shard(0), SHARDS[0][0], 'Head', .7), ('Shard1', shard(1), SHARDS[1][0], 'Head', .7),
             ('GloveR', palm(), (1.9, -.4, .6), None, .9, [('GloveL', (-1.9, -.4, .6), None, True)]),
             ('FingersR', fingers(), (0, .14, 0), 'GloveR', .8, [('FingersL', (0, .14, 0), 'GloveL', True)]),
             ('ThumbR', thumb(), (-.10, -.12, .26), 'GloveR', .6, [('ThumbL', (.10, -.12, .26), 'GloveL', True)]),
             ('Cross', cross(), (0, 0, 0), None, .7),
             ('King', kb, (0, 0, 0), None, .8), ('KingHead', kh, (0, .30, 0), 'King', .9),
             ('KingArmR', ka, (.29, .20, 0), 'King', .5, [('KingArmL', (-.29, .20, 0), 'King', True)]), ('KingLegR', kl, (.13, -.30, 0), 'King', .5, [('KingLegL', (-.13, -.30, 0), 'King', True)]),
             ('Sword', ks, (0, -.42, .02), 'KingArmR', .5)]
    build('Puppeteer', 'fair/puppeteer.glb', parts, two_eyes((.300, .215, .590), 'Head'), size=1536, matte=('Body',))
