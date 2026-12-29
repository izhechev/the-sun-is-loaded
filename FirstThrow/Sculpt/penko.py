# Bai Penko, who keeps the Green Room, on a day when he has had enough. `python3.13 penko.py`. How he moves is in Game/dens/penko.gd.
from dough import *

# He boils: the redness climbs up into his head.
SKIN = [(-.75, '#f0a070'), (-.1, '#ff7a4a'), (.55, '#f0281e')]
HAND = [(-.3, '#ff9a64'), (.4, '#ff7a4a')]
HOOD, HAIR, CREAM, GREEN, LIME, GOLD, RED = '#8a4cc8', '#4a2014', '#fff2d8', '#2aa45c', '#b4e84c', '#ffc83e', '#f01c3c'


def head():
    """The same round face as behind the counter, only that nobody is smiling."""
    h = Dough((-1.12, -.92, -.96), (1.12, 1.10, 1.18), .0170, .010)
    h.egg((0, .06, 0), (.80, .78, .70), SKIN).egg((0, -.28, .16), (.76, .50, .58), SKIN, k=.12)
    for s in (-1, 1):
        # Ears like handles, and cheeks full of what he doesn't say.
        h.egg((s*.82, .02, -.04), (.17, .25, .12), SKIN, k=.05).egg((s*.86, .02, .05), (.085, .15, .07), '#c81e3a', k=.02, op=CUT)
        h.rope([(s*.88, -.24, .0), (s*.90, -.34, .02), (s*.86, -.42, .0)], .030, GOLD, k=.01)
        h.egg((s*.50, -.16, .46), (.27, .22, .20), '#ff5a3e', k=.09)
        h.eye((s*.300, .200, .590), .205, '#ff5a34', deep=.06, k=.03)
        h.rope([(s*.10, -.005, .690), (s*.30, -.075, .700), (s*.50, .010, .590)], [.018, .046, .018], '#c8203a', k=.03, n=18)
        # Hair at the sides, that stands up by itself.
        for i, (y, l, a) in enumerate(((.24, .30, .55), (.06, .34, .15), (-.13, .30, -.25), (-.30, .24, -.6))):
            h.rope([(s*.72, y, -.22), (s*(.72+l*.55), y+.10*a, -.30), (s*(.72+l), y+.30*a, -.26)], [.14, .115, .020], HAIR, k=.04, n=16)
    h.brow([(.030, .300, .790), (.170, .420, .780), (.400, .590, .640), (.640, .640, .420)], [.080, .125, .115, .030], HAIR)
    # The vein, and the nose of somebody who likes his rakia.
    h.rope([(.30, .82, .36), (.40, .70, .46), (.34, .62, .52), (.44, .53, .52)], [.022, .040, .040, .022], '#c81030', k=.02).rope([(.40, .70, .46), (.52, .72, .38), (.60, .66, .34)], [.036, .030, .014], '#c81030', k=.02)
    h.egg((0, -.08, .76), (.235, .195, .215), '#ff4a34', k=.05)
    for s in (-1, 1):
        h.egg((s*.115, -.155, .84), (.060, .045, .05), '#8a1030', k=.02, op=CUT).egg((s*.17, -.10, .74), (.10, .09, .11), '#ff4a34', k=.04)
    j = Dough((-.94, -1.14, -.46), (.94, .34, 1.06), .0165, .010)
    muzzle(h, j, (0, -.400, .220), (.660, .500, .540), lambda x: -.375+.10*np.abs(x)-.36*np.abs(x)**2.4, (0, -.30, -.02),
           [(-.45, .13, .066), (-.275, .17, .084), (-.090, .18, .090), (.100, .15, .084), (.285, .19, .084), (.45, .13, .066)],
           [(-.37, .13, .070), (-.185, .17, .080), (.0, .13, .082), (.19, .18, .080), (.375, .13, .070)], [(-.6, '#f0a070'), (0, '#ff7a4a')], reach=.80)
    # The moustache is combed for war.
    for s in (-1, 1):
        h.rope([(s*.02, -.245, .800), (s*.24, -.305, .800), (s*.52, -.255, .650), (s*.80, -.060, .470), (s*.86, .130, .440), (s*.74, .190, .480)], [.105, .150, .135, .090, .055, .022], HAIR, k=.03)
    # Stubble that nobody had time for.
    def tone(c, v, n):
        c = cheeks(c, v, (.52, -.12, .60), .20, '#ff2a2a', .5)
        return c
    def shadow(c, v, n):
        return dab(c, '#b0583e', .55*soft(.0, .5, v[:, 2])*soft(.05, -.25, v[:, 1])*(n[:, 2] > 0))
    return h.skin(11500, tone), j.skin(5400, shadow)


def hat():
    """His knitted hat. It sits lower when he is in a good mood."""
    o = Dough((-.98, -.22, -.94), (.98, 1.10, .98), .0180, .011)
    wool = [(.0, '#1f8a4c'), (.7, '#4cc878')]
    def cap(x, y, z):
        a = np.arctan2(x, z)
        r = .80*np.sqrt(np.clip(1-np.clip(y/.86, 0, 1)**2.4, 0, 1))+.020*np.sin(a*26)
        return np.maximum(np.hypot(x, z*1.10)-r, -y)*.75
    o.field(cap, wool, k=0, op=ADD)
    o.rope([(.81*sin(q), .02, .74*cos(q)) for q in np.linspace(0, tau, 81)], .165, LIME, k=.02, n=0)
    o.egg((0, .92, -.02), .185, LIME, k=.02)
    for i in range(9):
        a = i*2.4
        o.egg((.15*cos(a), .92+.12*sin(a*1.7), -.02+.15*sin(a)), .085, LIME, k=.02)
    o.egg((.0, .04, .885), (.165, .165, .06), GOLD, k=.01)
    for k in range(-2, 3):
        a = -k*.62
        o.tear((.02*sin(a), .02, .930), (sin(a), cos(a), 0), .135-.015*abs(k), .030, GREEN, .2, k=.006)
    def ribs(c, v, n):
        a = np.arctan2(v[:, 0], v[:, 2])
        return dab(c, '#8ac830', .5*soft(.2, -.4, np.sin(a*34))*soft(.17, .12, np.abs(v[:, 1]-.02)))
    return o.skin(6000, ribs)


def body():
    """A hoodie, an apron on top, and slippers, because this is his house."""
    b = Dough((-1.44, -1.86, -1.16), (1.44, .66, 1.30), .0225, .012)
    hood = [(-1.2, '#5a2a9a'), (.3, HOOD)]
    b.egg((0, -.46, .02), (1.10, .96, .90), hood).egg((0, .12, -.06), (.90, .48, .66), hood, k=.14)
    b.rope([(.60*sin(q), .42+.05*cos(q), .50*cos(q)-.04) for q in np.linspace(0, tau, 61)], .165, '#a468e0', k=.04, n=0)
    for s in (-1, 1):
        b.rope([(s*.46, -1.12, .04), (s*.50, -1.46, .06)], [.32, .27], [(-1.5, '#2a3a8a'), (-1.0, '#4a6ae0')], k=.03, n=0)
        b.egg((s*.54, -1.66, .30), (.32, .19, .52), '#e84a6a', k=.03).egg((s*.54, -1.58, .52), (.27, .20, .28), '#ff7a92', k=.03)
        b.egg((s*.54, -1.42, .62), (.10, .09, .09), CREAM, k=.01)
        b.egg((s*.90, .12, .0), (.32, .30, .32), hood, k=.10)
        b.rope([(s*.17, .30, .54), (s*.20, .12, .80), (s*.19, -.02, .84)], [.030, .032, .036], CREAM, k=.01)
    # The apron: a fat sheet in front, tied behind.
    def apron(x, y, z):
        r = np.sqrt((x/1.10)**2+((y+.46)/.96)**2+((z-.02)/.90)**2)
        w = .46+.36*np.clip((.05-y)/.5, 0, 1)
        side = np.maximum(np.abs(x)-w, np.maximum(y-.13, -1.34-y))
        low = np.maximum(np.abs(np.hypot(x*.86, z-.02)-.86)-.05, np.maximum(y+.42, -1.34-y))
        return np.maximum(np.minimum(np.abs(r-1.02)*.86-.045, low), np.maximum(side, .12-z))*.8
    b.field(apron, CREAM, k=.012, op=ADD)
    b.rope([(1.13*sin(q), -.50, .94*cos(q)+.02) for q in np.linspace(.75, tau-.75, 61)], .050, CREAM, k=.02, n=0)
    for s in (-1, 1):
        b.rope([(s*.42, .12, .80), (s*.46, .36, .56), (s*.40, .56, .20)], .050, CREAM, k=.02)
    # Its pocket, with two pencils, a comb and a bill that somebody still has to pay.
    b.block((0, -.74, .93), (.40, .24, .09), '#ffd89a', edge=.05, k=.02)
    for x, c, l, t in ((-.24, '#ffb02a', .44, -.10), (-.10, '#3aa8ff', .36, .06), (.24, '#ff5a94', .40, .12)):
        b.rope([(x, -.62, .98), (x+t, -.62+l, 1.02)], .048, c, k=.008, n=0).tear((x+t, -.62+l, 1.02), (t, l, .05), .11, .045, '#ffe0b0', .2, k=.004)
    b.block((.075, -.46, .985), (.085, .16, .018), '#ffffff', edge=.012, k=.004)
    def cloth(c, v, n):
        k = (np.abs(v[:, 0]) < .84)*(v[:, 2] > .3)
        white = soft(.25, .12, np.linalg.norm(c-rgb(CREAM), axis=1))
        c = dab(c, GREEN, .95*k*white*soft(-.35, -.05, np.sin(v[:, 0]*19.))*(v[:, 1] < .15))
        for (x, y), r in (((-.42, -1.02), .13), ((.50, -.30), .10), ((.36, -1.12), .08)):
            c = dab(c, '#e8662a', .8*soft(r, r*.7, np.hypot(v[:, 0]-x, v[:, 1]-y))*(v[:, 2] > .4))
        return c
    return b.skin(12500, cloth)


def hand():
    """The right one, open and ready to grab somebody by the collar. Its palm looks toward -X."""
    p = Dough((-.56, -.54, -.52), (.46, .62, .56), .0140)
    p.egg((0, 0, 0), (.250, .280, .310), HAND)
    p.rope([(.03, -.22, 0), (.04, -.40, 0)], [.18, .22], HOOD, k=.04, n=0).rope([(.04+.215*sin(q), -.36, .215*cos(q)) for q in np.linspace(0, tau, 33)], .085, '#a468e0', k=.02, n=0)
    for i, z in enumerate((-.23, -.08, .08, .235)):
        l = (.88, 1., 1., .88)[i]
        p.rope([(.05, .18, z), (.02, .18+.22*l, z*1.16), (-.12, .20+.31*l, z*1.24), (-.27, .18+.28*l, z*1.24)], [.100, .104, .098, .082], HAND, k=.02)
    p.rope([(-.04, -.06, .22), (-.20, -.02, .36), (-.34, .10, .36)], [.105, .105, .086], HAND, k=.03)
    for z in (-.17, 0., .17):
        p.rope([(.24, .02, z), (.27, .10, z)], .010, HAIR, k=.004, n=4)
    return p.skin(3000)


def sleeve():
    s = Dough((-.32, -.32, -.20), (.32, .32, .20), .0130)
    s.egg((0, 0, 0), (.235, .235, .155), HOOD)
    return s.skin(420)


def till():
    """An old cash register. It has opened its drawer at people before."""
    t = Dough((-.92, -.62, -.74), (.92, 1.02, .82), .0185, .010)
    red = [(-.5, '#a0122e'), (.4, '#f0304a')]
    t.block((0, -.12, 0), (.78, .40, .56), red, edge=.12).block((0, .34, -.16), (.70, .30, .36), red, edge=.12, k=.06)
    t.block((0, -.24, .56), (.64, .21, .12), '#2a0a1e', edge=.05, k=.012, op=CUT)
    t.block((0, .74, -.24), (.52, .20, .16), GOLD, edge=.08, k=.02).block((0, .75, -.09), (.42, .125, .05), '#0e2a1e', edge=.03, k=.008)
    # NO in green light, which is what he thinks of your offer.
    for pts in ([(-.27, .66), (-.27, .84), (-.10, .66), (-.10, .84)], [(.27, .75), (.235, .835), (.17, .85), (.105, .835), (.07, .75), (.105, .665), (.17, .65), (.235, .665), (.27, .75)]):
        t.rope([(x, y, -.035) for x, y in pts], .024, '#7aff6a', k=.004, n=0, glow=1.)
    for r in range(3):
        for i in range(5):
            y, z = .52-.125*r, .10+.115*r
            t.egg((-.46+.23*i, y, z), (.078, .055, .062), ('#fff2d8', '#ffd23e', '#5ad8ff')[(i+r) % 3], k=.006)
    t.rope([(-.74, -.30, .60), (.74, -.30, .60)], .045, GOLD, k=.01, n=0).rope([(-.74, .10, .58), (.74, .10, .58)], .045, GOLD, k=.01, n=0)
    # A crank on its side.
    t.egg((.80, .16, -.05), (.07, .12, .12), GOLD, k=.01)
    for s in (-1, 1):
        for z in (-.36, .36):
            t.egg((s*.62, -.52, z), (.12, .07, .12), GOLD, k=.02)
    return t.skin(5200)


def drawer():
    """What comes out of it, on a spring. Its front is at the origin."""
    d = Dough((-.80, -.34, -.92), (.80, .36, .26), .0180, .010)
    d.block((0, 0, -.42), (.60, .17, .42), '#8a4a2a', edge=.05).block((0, .09, -.42), (.51, .15, .34), '#3a140e', edge=.04, k=.01, op=CUT)
    d.block((0, .0, .05), (.70, .245, .11), GOLD, edge=.09, k=.015)
    d.egg((0, .0, .17), (.15, .10, .08), RED, k=.01)
    # It has a mouth too, painted on by somebody who knew him.
    for s in (-1, 1):
        d.egg((s*.38, .09, .145), (.095, .095, .05), '#fff8ec', k=.006).egg((s*.36, .075, .185), (.040, .052, .03), INK, k=.004)
        d.rope([(s*.22, .165, .175), (s*.50, .235, .150)], [.035, .024], INK, k=.004, n=0)
    q = random.Random(4)
    for i in range(26):
        x, z = q.uniform(-.44, .44), q.uniform(-.72, -.14)
        d.egg((x, .10+.05*q.random(), z), (.085, .024, .085), GOLD, k=.004)
    return d.skin(3200)


def coil():
    c = Dough((-.34, -.34, -.16), (.34, .34, .16), .0120)
    c.rope([(.24*cos(a), .24*sin(a), -.10+.20*a/tau) for a in np.linspace(0, tau, 41)], .048, '#c4ccff', k=0, n=0)
    return c.skin(420)


def tag():
    """A price tag as sharp as his tongue. It faces +Z."""
    t = Dough((-.62, -.62, -.18), (.62, .62, .28), .0135)
    t.star((0, 0, 0), .50, .15, '#ffd23e', points=11, sharp=.30, k=0)
    t.egg((0, .0, .10), (.345, .345, .095), RED, k=.008)
    # 99, as always.
    for x in (-.15, .15):
        ring_ = [(x+.080*sin(q), .085+.085*cos(q), .195) for q in np.linspace(0, tau, 25)]
        t.rope(ring_, .032, '#fff8ec', k=.004, n=0).rope([(x+.080, .085, .195), (x+.070, -.04, .195), (x-.03, -.155, .185)], .032, '#fff8ec', k=.004)
    return t.skin(1700)


def roll():
    """Receipt paper, enough for everything you ever wanted. It lies across, and it rolls."""
    r = Dough((-2.35, -.44, -.44), (2.35, .44, .44), .0260, .012)
    def tube(x, y, z):
        d = np.hypot(y, z)
        return np.maximum(np.maximum(d-.36, np.abs(x)-2.20), .11-d)*.9
    r.field(tube, '#fff6e4', k=0, op=ADD)
    def print_(c, v, n):
        a = np.arctan2(v[:, 1], v[:, 2])
        d = np.hypot(v[:, 1], v[:, 2])
        lines = soft(.2, .7, np.sin(a*9))*soft(-.1, .35, np.sin(v[:, 0]*7.3+np.floor(a*9/tau)*2.1)+.45)
        c = dab(c, '#6a5ad0', .75*lines*(d > .30)*(np.abs(v[:, 0]) < 2.05))
        return dab(c, '#e8a86a', soft(.20, .16, d))
    return r.skin(2600, print_)


def crate():
    c = Dough((-.62, -.58, -.62), (.62, .74, .62), .0165, .010)
    c.block((0, -.06, 0), (.50, .46, .50), '#c87a3a', edge=.05)
    for s in (-1, 1):
        for y in (-.44, .30):
            c.block((0, y, s*.50), (.56, .085, .055), '#f0a85a', edge=.03, k=.008).block((s*.50, y, 0), (.055, .085, .56), '#f0a85a', edge=.03, k=.008)
        for x in (-1, 1):
            c.block((x*.50, -.06, s*.50), (.075, .50, .075), '#f0a85a', edge=.03, k=.008)
        c.star((0, -.08, s*.52), .22, .07, RED, k=.008)
    q = random.Random(6)
    for i in range(14):
        x, z = q.uniform(-.34, .34), q.uniform(-.34, .34)
        c.egg((x, .44+.06*q.random(), z), .155, ('#ff4a3a', '#ff8a2a', '#8ad83a')[i % 3], k=.01)
    return c.skin(3000)


def tin():
    t = Dough((-.52, -.62, -.52), (.52, .62, .52), .0150, .010)
    t.drum((0, 0, 0), .40, .40, .50, '#c8d0f0', edge=.06, k=0)
    t.drum((0, 0, 0), .415, .415, .36, RED, edge=.03, k=.006)
    t.egg((0, .02, .36), (.24, .24, .10), '#ff8a3a', k=.008).egg((0, .0, .43), (.15, .13, .05), '#ffd23e', k=.006)
    return t.skin(1500)


def melon():
    m = Dough((-.66, -.58, -.58), (.66, .58, .58), .0170, .010)
    m.egg((0, 0, 0), (.58, .49, .49), '#4ab83a')
    def rind(c, v, n):
        a = np.arctan2(v[:, 1], v[:, 2])
        return dab(c, '#1a6a2e', soft(-.15, .25, np.sin(a*8+1.4*np.sin(v[:, 0]*9))))
    return m.skin(1300, rind)


def cigar():
    """It has gone out twice today, and each time he has lit it again. It starts at the origin and points toward +Z."""
    c = Dough((-.16, -.16, -.12), (.16, .16, .62), .0095)
    c.rope([(0, 0, -.04), (0, 0, .44)], [.070, .082], '#8a4a24', k=0, n=0).rope([(.080*sin(q), .080*cos(q), .12) for q in np.linspace(0, tau, 25)], .020, GOLD, k=.006, n=0)
    c.egg((0, 0, .47), (.080, .080, .06), '#ff6a1a', k=.01, glow=1.)
    return c.skin(700)


if __name__ == '__main__':
    h, j = head()
    parts = [('Body', body(), (0, 0, 0), None, 1.1), ('Head', h, (0, 1.04, .22), 'Body', 1.5), ('Jaw', j, (0, -.30, -.02), 'Head', 1.1), ('Hat', hat(), (0, .52, -.06), 'Head', 1.0),
             ('Cigar', cigar(), (.34, -.30, .60), 'Head', .5),
             ('HandR', hand(), (1.5, -.3, .4), None, .9, [('HandL', (-1.5, -.3, .4), None, True)]), ('Sleeve', sleeve(), (0, 0, 0), None, .5),
             ('Till', till(), (0, 0, 0), None, 1.0), ('Drawer', drawer(), (0, 0, 0), None, .8), ('Coil', coil(), (0, 0, 0), None, .4), ('Tag', tag(), (0, 0, 0), None, .8),
             ('Roll', roll(), (0, 0, 0), None, .8), ('Crate', crate(), (0, 0, 0), None, .8), ('Tin', tin(), (0, 0, 0), None, .5), ('Melon', melon(), (0, 0, 0), None, .5)]
    build('Penko', 'dens/penko.glb', parts, two_eyes((.300, .200, .590), 'Head'), size=1536, matte=('Body', 'Hat', 'Sleeve', 'Roll', 'Crate'))
