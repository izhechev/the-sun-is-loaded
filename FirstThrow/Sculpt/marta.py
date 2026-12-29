# Baba Marta, Grandmother March, the second boss of the Lower World. Nobody is as moody as she is: when she smiles the snow melts, and when she is angry it is winter again.
# Her head has two faces, one for each. `python3.13 marta.py`. How she moves is in Game/lower/baba_marta.gd.
from dough import *

RED, WHITE, CREAM, GOLD, NIGHT, WOOL = '#f01c3c', '#ffffff', '#fff0d6', '#ffc83e', '#241460', '#fff6ea'
WARM = [(-.7, '#e88a6a'), (.0, '#ffc09a'), (.6, '#ffe0c4')]
COLD = [(-.7, '#5a7ae0'), (.0, '#a4c4ff'), (.6, '#e4f0ff')]


def kerchief():
    """A red scarf with white dots. It is open in front and at the back."""
    h = Dough((-1.12, -1.10, -1.00), (1.12, 1.18, 1.00), .0185, .010)
    cloth = [(-.9, '#8a0a2a'), (.0, RED), (1.0, '#ff5a5a')]
    h.egg((0, .10, 0), (.86, .90, .80), cloth)
    # It comes to a point over her forehead, on both sides.
    for z in (-1, 1):
        h.egg((0, .02, z*.72), (.60, .66, .46), INK, k=.05, op=CUT)
        h.rope([(.655*sin(q), .02+.715*cos(q)+.055*(cos(q) > .85)*(cos(q)-.85)*6, z*(.63-.10*abs(sin(q)))) for q in np.linspace(0, tau, 73)], .078, cloth, k=.03, n=0)
        for s in (-1, 1):
            h.rope([(s*.30, -.66, z*.46), (s*.12, -.80, z*.56), (0, -.80, z*.60)], [.10, .12, .10], cloth, k=.05, n=12)
            h.tear((s*.05, -.84, z*.56), (s*.75, -1, z*.25), .32, .105, cloth, .3, k=.03)
        h.egg((0, -.80, z*.60), (.11, .10, .10), '#ff5a5a', k=.02)
    # Snowdrops over one ear.
    for (x, y, zz), t in (((.80, .44, .30), .3), ((.86, .24, .16), -.2), ((-.82, .40, -.28), -.3)):
        for i in range(3):
            a = tau*i/3+t
            h.tear((x, y+.02, zz), (.5*np.sign(x)+.5*cos(a), -.8, .5*np.sign(zz)+.5*sin(a)), .20, .062, WHITE, .3, k=.012)
        h.egg((x, y+.05, zz), (.055, .06, .055), '#5ad06a', k=.012)
    def dots(c, v, n):
        g = np.stack([np.arctan2(v[:, 0], v[:, 2])*2.55, v[:, 1]*3.6], 1); g[:, 0] += .5*(np.floor(g[:, 1]) % 2)
        d = np.hypot(*(g-np.floor(g)-.5).T)
        red = c[:, 0] > 2.2*c[:, 1]
        return dab(c, WHITE, soft(.25, .20, d)*red*.95)
    return h.skin(8200, dots)


def face_(cold):
    """The same face twice. It is only the weather that changes."""
    s_ = COLD if cold else WARM
    h = Dough((-.70, -.80, -.36), (.70, .80, 1.42), .0155, .010)
    h.egg((0, .02, .10), (.60, .66, .46), s_).egg((0, -.24, .22), (.46, .36, .40), s_, k=.10)
    for s in (-1, 1):
        h.egg((s*.34, -.12, .36), (.20, .17, .16), s_, k=.08)
        h.eye((s*.235, .170, .470), .165, s_[1][1], deep=.055, k=.03)
        # Wrinkles where she laughs, or where she does not.
        for k in range(2):
            h.rope([(s*(.44+.03*k), .15-.09*k, .40-.03*k), (s*(.54+.02*k), .12-.10*k, .29)], [.020, .010], s_[0][1], k=.015, n=8, op=CUT)
    if cold:
        h.brow([(.030, .235, .600), (.150, .330, .600), (.320, .440, .500), (.470, .470, .320)], [.050, .088, .080, .026], WHITE)
        # An icicle for a nose, and frost on her chin.
        h.rope([(0, .06, .50), (.02, .02, .78), (-.02, -.04, 1.06), (0, -.10, 1.34)], [.115, .090, .052, .012], [(-.1, '#7ab0ff'), (.1, '#e8f6ff')], k=.04)
        for x, l in ((-.22, .20), (-.08, .28), (.08, .22), (.22, .16)):
            h.tear((x, -.60, .34), (x*.3, -1, .1), l, .055, '#d8ecff', .10, k=.02)
        lip = lambda x: -.250-.42*np.abs(x)**1.7
    else:
        h.brow([(.050, .280, .590), (.160, .385, .580), (.310, .430, .490), (.450, .390, .330)], [.036, .070, .066, .022], '#c8b8d8')
        h.rope([(0, .07, .50), (.02, .06, .74), (0, -.02, .98), (-.04, -.12, 1.12)], [.120, .104, .092, .066], [(-.1, '#ff7a6a'), (.1, '#ffb08a')], k=.05)
        h.egg((.05, .07, .93), .040, '#c8485a', k=.012)
        lip = lambda x: -.255+.62*np.abs(x)**1.7
    o = (0, -.24, .02)
    j = Dough((-.56, -.52, -.24), (.56, .34, .72), .0140, .010)
    muzzle(h, j, (0, -.265, .245), (.395, .275, .350), lip, o,
           [(-.290, .13, .042), (-.170, .22, .056), (-.045, .12, .042), (.085, .25, .060), (.205, .14, .046), (.300, .11, .036)] if not cold else [(-.300, .16, .040), (-.190, .28, .052), (-.070, .20, .044), (.050, .32, .054), (.170, .20, .044), (.290, .18, .040)],
           [(-.225, .15, .046), (-.100, .10, .036), (.020, .17, .050), (.150, .11, .040), (.255, .14, .040)], [(-.5, s_[0][1]), (0, s_[1][1])], inside='#1a1a5a' if cold else WINE, tongue='#7a9aff' if cold else TONGUE)
    j.egg((0, -.235, .30), (.115, .085, .10), s_[1][1], k=.06)
    if not cold:
        # One long hair on her chin.
        j.rope([(.06, -.30, .36), (.10, -.40, .42), (.07, -.48, .44)], [.014, .010, .004], INK, k=.006, n=8)
    def tone(c, v, n):
        return cheeks(c, v, (.345, -.105, .47), .15, '#ff5a7a' if not cold else '#7a8aff', .75)
    return h.skin(7600, tone), j.skin(1900, lambda c, v, n: c)


HEM = lambda t: .62+.92*t**1.35


def body():
    """All her skirts, one over the other, an apron with every pattern she knows, a vest of sheepskin and a belt with two golden leaves."""
    b = Dough((-1.70, -2.05, -1.46), (1.70, .52, 1.50), .0245, .012)
    dark = [(-2., '#1a0c50'), (-.9, NIGHT), (.2, '#4a2cb0')]
    def bell(x, y, z):
        t = np.clip((-.35-y)/1.58, 0, 1)
        r = HEM(t)+.045*t*np.sin(np.arctan2(x, z)*13)
        return np.maximum((np.hypot(x, z*1.10)-r)*.78, np.maximum(y+.20, -1.93-y))
    b.field(bell, dark, k=0, op=ADD)
    b.egg((0, -.12, 0), (.78, .52, .66), dark, k=.12)
    # The vest, with wool along every edge.
    vest = [(-.7, '#c8622a'), (.3, '#ffa04a')]
    b.egg((0, .02, -.02), (.82, .50, .70), vest, k=.02)
    for s in (-1, 1):
        b.egg((s*.68, .16, 0), (.30, .28, .30), vest, k=.08)
        b.rope([(s*.13, .40, .56), (s*.16, .10, .70), (s*.20, -.22, .72), (s*.28, -.40, .66)], .085, WOOL, k=.02)
        b.rope([(s*.94+s*.03*cos(q), .16+.24*sin(q), .24*cos(q)) for q in np.linspace(0, tau, 33)], .075, WOOL, k=.02, n=0)
    b.rope([(.80*sin(q), -.42, .70*cos(q)) for q in np.linspace(0, tau, 61)], .090, WOOL, k=.02, n=0)
    b.rope([(.50*sin(q), .42, .42*cos(q)) for q in np.linspace(0, tau, 49)], .105, WOOL, k=.03, n=0)
    # The apron lies on the skirts, and the belt holds it.
    def apron(x, y, z):
        t = np.clip((-.35-y)/1.58, 0, 1)
        r = HEM(t)+.045*t*np.sin(np.arctan2(x, z)*13)+.040
        d = (np.hypot(x, z*1.10)-r)*.78
        w = .34+.40*t
        return np.maximum(np.maximum(d, np.abs(x)-w), np.maximum(np.maximum(y+.52, -1.80-y), -z))
    b.field(apron, RED, k=.012, op=ADD)
    b.rope([(.76*sin(q), -.545, .67*cos(q)+.02) for q in np.linspace(0, tau, 61)], .072, GOLD, k=.02, n=0)
    for s in (-1, 1):
        # Pafti: two leaves of gold that meet in the middle.
        b.egg((s*.175, -.545, .725), (.165, .150, .055), GOLD, k=.012).egg((s*.175, -.545, .770), (.085, .075, .035), RED, k=.008)
        b.tear((s*.30, -.60, .69), (s*.6, -1, .1), .20, .070, GOLD, .15, k=.012)
    b.rope([(1.555*sin(q), -1.875, 1.415*cos(q)) for q in np.linspace(0, tau, 91)], .085, RED, k=.02, n=0)
    def weave(c, v, n):
        t = np.clip((-.35-v[:, 1])/1.58, 0, 1); w = .34+.40*t
        inside = (v[:, 2] > .2)*(np.abs(v[:, 0]) < w-.01)*(v[:, 1] < -.66)*(c[:, 0] > 1.6*c[:, 2])
        y = -v[:, 1]
        # Bands of zigzags and diamonds.
        band = np.floor(y*4.1); u = y*4.1-band
        zig = np.abs(((v[:, 0]*5.2/(1+.55*t)) % 1)-.5)*2
        for k, colour in ((0, WHITE), (1, GOLD), (2, '#3ac8a0'), (3, WHITE)):
            on = (band % 4 == k)
            c = dab(c, colour, inside*on*soft(.17, .10, np.abs(u-.30-.40*zig)))
        c = dab(c, INK, inside*soft(.09, .05, np.minimum(u, 1-u))*.8)
        # Stitches around the dark skirt.
        ring_ = (np.abs(v[:, 1]+1.68) < .05)*(~(inside > 0))*(v[:, 1] < -.7)
        return dab(c, GOLD, ring_*soft(-.1, .2, np.sin(np.arctan2(v[:, 0], v[:, 2])*44)))
    return b.skin(13500, weave)


def hand():
    """Thin fingers that have knitted ten thousand socks."""
    skin_ = [(-.4, '#f0a080'), (.5, '#ffd8b8')]
    p = Dough((-.52, -.56, -.44), (.40, .60, .48), .0130)
    p.egg((0, 0, 0), (.190, .230, .240), skin_)
    p.rope([(.02, -.18, 0), (.03, -.36, 0)], [.120, .190], WHITE, k=.04, n=0).rope([(.03+.20*sin(q), -.42, .20*cos(q)) for q in np.linspace(0, tau, 33)], .055, RED, k=.02, n=0)
    for i, z in enumerate((-.175, -.06, .06, .175)):
        l = (.88, 1., 1., .90)[i]
        p.rope([(.04, .14, z), (-.01, .14+.24*l, z*1.15), (-.17, .16+.30*l, z*1.22), (-.28, .15+.16*l, z*1.2)], [.070, .062, .060, .050], skin_, k=.02)
        p.egg((-.01, .14+.24*l, z*1.15), .076, skin_, k=.02)
        p.tear((-.28, .16+.16*l, z*1.2), (-.5, -.85, 0), .22, .042, RED, .10, k=.010)
    p.rope([(-.04, -.06, .17), (-.18, .00, .28), (-.30, .10, .23)], [.076, .070, .056], skin_, k=.03)
    p.tear((-.30, .10, .23), (-.6, .7, -.3), .20, .040, RED, .10, k=.01)
    return p.skin(2900)


def sleeve():
    """A ring of her white sleeve, with a line of red stitches."""
    s = Dough((-.30, -.30, -.20), (.30, .30, .20), .0120)
    s.egg((0, 0, 0), (.225, .225, .155), WHITE).rope([(.222*sin(q), .222*cos(q), 0) for q in np.linspace(0, tau, 41)], .026, RED, k=.008, n=0)
    return s.skin(520)


def broom():
    """She sweeps the last snow away with it, or in. She holds it at the origin."""
    b = Dough((-.62, -2.30, -.36), (.62, 1.30, .36), .0165)
    b.rope([(0, 1.18, 0), (.02, .2, 0), (0, -1.25, 0)], [.058, .062, .066], [(-1.2, '#8a4a34'), (1.2, '#d08a54')], k=0)
    b.egg((0, 1.20, 0), .085, RED, k=.012)
    q = random.Random(4)
    b.egg((0, -1.42, 0), (.20, .20, .16), '#e0a850', k=.03)
    for i in range(17):
        a = (i-8)/8
        l = q.uniform(.72, .88)
        b.rope([(a*.10, -1.40, .05*sin(i*2.4)), (a*.30, -1.40-l*.55, .09*sin(i*2.4)), (a*.50, -1.40-l, .13*sin(i*2.4))], [.070, .072, .020], [(-2.2, '#c88a3a'), (-1.4, '#ffd88a')], k=.02, n=12)
    for y, r in ((-1.34, .175), (-1.52, .245)):
        b.rope([(r*sin(t), y, r*.72*cos(t)) for t in np.linspace(0, tau, 41)], .045, RED if y > -1.4 else WHITE, k=.012, n=0)
    return b.skin(3600)


def spindle():
    """A spindle with red yarn on it. It flies along +Z."""
    s = Dough((-.24, -.24, -.66), (.24, .24, .74), .0125)
    s.rope([(0, 0, -.56), (0, 0, .30), (0, 0, .66)], [.030, .050, .008], '#d08a54', k=0, n=0)
    for i in range(7):
        z = -.26+.075*i
        r = .165*sin(pi*(i+1)/8.)**.7
        s.rope([(r*sin(t), r*cos(t), z) for t in np.linspace(0, tau, 33)], .055, (RED, '#ff5a5a')[i % 2], k=.02, n=0)
    s.egg((0, 0, -.40), (.115, .115, .04), GOLD, k=.012)
    return s.skin(1100)


def cord():
    """A red and a white thread, wound around each other. It is what she ties around everything she likes."""
    t = Dough((-.24, -.24, -.24), (.24, .24, .24), .0105)
    for k, c in enumerate((RED, WHITE)):
        t.rope([(.070*cos(pi*k+u*pi*1.0), .070*sin(pi*k+u*pi*1.0), -.16+.32*u) for u in np.linspace(0, 1, 9)], .085, c, k=.012, n=0)
    return t.skin(420)


def puff():
    """Snow that runs away from a broom."""
    p = Dough((-.52, -.10, -.52), (.52, .82, .52), .0170)
    snow = [(-.1, '#9ab4ff'), (.4, WHITE)]
    p.egg((0, .18, 0), (.32, .24, .32), snow)
    for i in range(7):
        a = i*2.4
        p.egg((.24*cos(a), .22+.12*sin(i*1.7), .24*sin(a)), .15+.04*sin(i*2.9), snow, k=.05)
    p.egg((.06, .46, .0), (.20, .19, .20), snow, k=.06)
    p.field(lambda x, y, z: -y, None, k=.02, op=KEEP)
    return p.skin(620)


def spike():
    """Ice that comes up out of the snow."""
    s = Dough((-.46, -.12, -.46), (.46, 1.62, .46), .0170)
    ice = [(0, '#4a8aff'), (.7, '#a8d8ff'), (1.4, WHITE)]
    s.tear((0, -.06, 0), (.04, 1, .03), 1.52, .20, ice, .04, k=.0)
    for i, (l, r) in enumerate(((.95, .150), (.75, .130), (.60, .120), (.82, .135))):
        a = i*1.6+.3
        s.tear((.12*cos(a), -.06, .12*sin(a)), (.42*cos(a), 1, .42*sin(a)), l, r, ice, .05, k=.03)
    s.field(lambda x, y, z: -y-.02, None, k=.02, op=KEEP)
    return s.skin(900)


def tassel_(c):
    t = Dough((-.26, -.74, -.26), (.26, .18, .26), .0125)
    lo = '#a80a2a' if c == RED else '#c8c8f0'
    t.egg((0, -.12, 0), (.130, .125, .130), c)
    for i in range(11):
        a = tau*i/11
        t.rope([(.05*cos(a), -.20, .05*sin(a)), (.12*cos(a), -.42, .12*sin(a)), (.145*cos(a), -.66, .145*sin(a))], [.055, .058, .034], [(-.66, lo), (-.25, c)], k=.015, n=8)
    t.rope([(.095*sin(q), -.225, .095*cos(q)) for q in np.linspace(0, tau, 25)], .038, GOLD, k=.01, n=0).rope([(0, .12, 0), (0, -.02, 0)], .034, c, k=.012, n=0)
    return t.skin(1100)


def snowdrop():
    """What is left of her."""
    s = Dough((-.60, -.06, -.52), (.62, 1.46, .56), .0165)
    green = [(0, '#1a8a4a'), (.9, '#8ae06a')]
    s.rope([(0, 0, 0), (-.05, .55, 0), (.02, 1.05, .04), (.20, 1.30, .10), (.36, 1.24, .14)], [.050, .046, .042, .036, .030], green, k=0)
    for x, z, l in ((-1, .3, .92), (1, -.2, .78), (.4, .9, .6)):
        s.rope([(0, 0, 0), (.12*x, l*.5, .12*z), (.34*x, l, .30*z)], [.045, .085, .018], green, k=.03)
    s.egg((.38, 1.17, .15), (.070, .085, .070), '#4ac85a', k=.02)
    for i in range(3):
        a = tau*i/3+.5
        s.rope([(.38, 1.12, .15), (.38+.13*cos(a), .92, .15+.13*sin(a)), (.38+.17*cos(a), .68, .15+.17*sin(a))], [.060, .115, .030], WHITE, k=.02)
        s.rope([(.38, 1.10, .15), (.38+.06*cos(a+1), .86, .15+.06*sin(a+1))], [.05, .062], [(.86, '#5ad06a'), (.96, WHITE)], k=.015)
    return s.skin(1500)


if __name__ == '__main__':
    sh, sj = face_(False); wh, wj = face_(True)
    parts = [('Body', body(), (0, 0, 0), None, 1.2), ('Head', kerchief(), (0, 1.02, .04), 'Body', 1.1), ('Spring', sh, (0, 0, .30), 'Head', 1.3), ('JawS', sj, (0, -.24, .02), 'Spring', .9),
             ('Winter', wh, (0, 0, -.30), 'Head', 1.3), ('JawW', wj, (0, -.24, .02), 'Winter', .9),
             ('HandR', hand(), (1.4, -.3, .5), None, .9, [('HandL', (-1.4, -.3, .5), None, True)]), ('Sleeve', sleeve(), (0, 0, 0), None, .5),
             ('Broom', broom(), (0, 0, 0), None, .9), ('Spindle', spindle(), (0, 0, 0), None, .6), ('Cord', cord(), (0, 0, 0), None, .5), ('Puff', puff(), (0, 0, 0), None, .5), ('Spike', spike(), (0, 0, 0), None, .6),
             ('Tassel0', tassel_(RED), (-.13, .20, .80), 'Body', .6), ('Tassel1', tassel_(WHITE), (.15, .16, .80), 'Body', .6), ('Snowdrop', snowdrop(), (0, 0, 0), None, .7)]
    eyes = two_eyes((.235, .170, .470), 'Spring')+[('EyeL2', (-.235, .170, .470), 'Winter'), ('EyeR2', (.235, .170, .470), 'Winter')]
    build('Marta', 'lower/marta.glb', parts, eyes, size=1536, matte=('Body', 'Head', 'Sleeve', 'Cord', 'Tassel0', 'Tassel1'))
