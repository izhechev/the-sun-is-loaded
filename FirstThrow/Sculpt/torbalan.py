# Torbalan, the man with the sack, the first boss of the Lower World. Everybody's grandmother knew him: he comes at night and puts whoever is still awake into his sack.
# `python3.13 torbalan.py`. How he moves is in Game/lower/torbalan.gd.
from dough import *

SKIN = [(-.7, '#5a4ac8'), (.0, '#8a7af0'), (.7, '#b8aaff')]
COAT = [(-1.6, '#8a1a2a'), (-.6, '#d83a2a'), (.4, '#ff6a3a')]
HAT, BEARD, BURLAP, BLUE, GOLD, RED, CREAM = '#241460', '#3a1c9a', '#f0c070', '#2a7ad8', '#ffc83e', '#f01c3c', '#fff0d6'


def head():
    """A face like a potato that has been awake for three hundred years, and ears for hearing who whispers under his blanket."""
    h = Dough((-1.62, -.86, -.86), (1.62, .98, 1.10), .0175, .010)
    h.egg((0, .04, 0), (.70, .72, .64), SKIN).egg((0, -.24, .18), (.62, .46, .54), SKIN, k=.12)
    for s in (-1, 1):
        # Long ears that hang a little.
        h.rope([(s*.60, .06, -.05), (s*.92, .16, -.10), (s*1.24, .10, -.12), (s*1.50, -.10, -.10)], [.17, .19, .125, .025], SKIN, k=.09)
        h.rope([(s*.74, .08, .06), (s*.96, .14, .02), (s*1.22, .08, -.02)], [.06, .085, .03], '#ff8ac0', k=.03, op=CUT)
        h.rope([(s*1.00, .02, -.12), (s*1.02, -.10, -.10), (s*1.00, -.20, -.08)], .026, GOLD, k=.01)
        h.egg((s*.44, -.10, .42), (.22, .18, .17), SKIN, k=.09)
        h.eye((s*.275, .205, .530), .195, '#8a7af0', deep=.06, k=.03)
        # Bags under his eyes. He carries bags everywhere.
        h.rope([(s*.10, .015, .640), (s*.28, -.050, .655), (s*.46, .030, .560)], [.020, .058, .020], '#4a3ab8', k=.03, n=18)
    h.brow([(.035, .270, .715), (.175, .400, .700), (.390, .530, .560), (.580, .560, .340)], [.060, .105, .095, .030], BEARD)
    h.egg((-.52, -.33, .46), .058, '#4a3ab8', k=.02)
    h.tear((-.52, -.33, .50), (-.3, .2, 1), .10, .014, INK, .3, k=.006)
    j = Dough((-.86, -1.42, -.42), (.86, .30, 1.02), .0165, .010)
    muzzle(h, j, (0, -.250, .235), (.520, .400, .470), lambda x: -.215+.34*np.abs(x)**1.7, (0, -.22, -.02),
           [(-.415, .13, .050), (-.300, .25, .072), (-.160, .14, .056), (-.030, .30, .078), (.115, .15, .056), (.245, .24, .070), (.375, .15, .052)],
           [(-.350, .17, .058), (-.205, .12, .050), (-.075, .20, .062), (.075, .13, .050), (.200, .19, .062), (.330, .13, .050)], [(-.5, '#4a3ab8'), (0, '#8a7af0')], reach=.76)
    # A beard in fat curls, down to his belt.
    dark = [(-1.05, '#9a6aff'), (-.55, '#5a34d0'), (-.1, '#2a1478')]
    for i, a in enumerate(np.linspace(-1.35, 1.35, 9)):
        x, z = .50*sin(a), .40*cos(a)+.16
        l = .46+.40*cos(a*.95)
        curl = .13*(1 if i % 2 else -1)
        j.rope([(x*.96, -.16, z*.92), (x*1.12, -.16-l*.45, z*1.10), (x*1.02+curl, -.16-l*.86, z*1.12+.05), (x*.90-curl*.4, -.16-l*1.03, z*1.08+.13)], [.105, .150, .110, .035], dark, k=.045)
    def tone(c, v, n):
        c = cheeks(c, v, (.480, -.080, .560), .17, '#ff7ab8', .55)
        return c
    return h.skin(11500, tone), j.skin(5200)


def hat():
    """Wide enough to sleep under. It has been stolen too."""
    o = Dough((-1.40, -.32, -1.36), (1.46, 1.42, 1.40), .0215, .012)
    felt = [(-.3, '#140a40'), (.2, HAT), (1.2, '#4a2cb0')]
    def brim(x, y, z):
        r = np.hypot(x, z*1.04); a = np.arctan2(x, z)
        droop = -.20*np.clip(r-.55, 0, 1)**1.5+.075*np.sin(a*3+.6)*np.clip(r-.4, 0, 1)
        return np.maximum(np.abs(y-droop)-.062, r-(1.22+.05*np.sin(a*5+1)))*.72
    o.field(brim, felt, k=0, op=ADD)
    o.rope([(0, .0, 0), (0, .34, -.02), (.08, .66, -.06), (.36, .92, -.10), (.72, .90, -.06), (.96, .70, .0)], [.62, .55, .44, .30, .18, .06], felt, k=.05)
    o.rope([(.60*sin(q), .145, .60*cos(q)) for q in np.linspace(0, tau, 61)], .085, RED, k=.02, n=0)
    # A patch with four stitches, and a feather that belonged to somebody.
    o.egg((-.26, .44, .42), (.17, .15, .10), '#ffb03a', k=.012)
    for a in range(6):
        q = tau*a/6
        o.rope([(-.26+.13*cos(q), .44+.115*sin(q), .520), (-.26+.22*cos(q), .44+.195*sin(q), .475)], .016, CREAM, k=.006, n=6)
    o.rope([(.52, .14, .30), (.66, .50, .32), (.98, .82, .28)], [.030, .100, .012], '#3ae0c8', k=.02)
    return o.skin(6200)


def body():
    """A coat that has been buttoned by somebody in a hurry, trousers, and boots for walking softly."""
    b = Dough((-1.40, -1.86, -1.16), (1.40, .62, 1.24), .0225, .012)
    b.egg((0, -.38, 0), (.98, .92, .82), COAT).egg((0, .18, -.10), (.80, .46, .62), COAT, k=.14)
    # Its skirts hang to his knees.
    def skirts(x, y, z):
        a = np.arctan2(x, z)
        r = .88+.18*np.clip((-.5-y)/.75, 0, 1)+.035*np.sin(a*9)*np.clip((-.6-y)/.5, 0, 1)
        slit = np.abs(x)-.035-.16*np.clip((-.55-y)/.7, 0, 1)
        return np.maximum(np.maximum(np.hypot(x, z*1.14)-r, np.maximum(y+.45, -1.24-y)), np.where(z > 0, .02-slit, -1))*.8
    b.field(skirts, COAT, k=.06, op=ADD)
    for s in (-1, 1):
        b.rope([(s*.42, -1.05, .04), (s*.45, -1.42, .06)], [.30, .26], [(-1.5, '#1a2a8a'), (-1.0, '#3a5ae0')], k=.03, n=0)
        b.egg((s*.47, -1.64, .24), (.30, .20, .46), '#6a3420', k=.03).egg((s*.47, -1.50, .06), (.28, .16, .26), '#8a4a2a', k=.03)
        b.rope([(s*.47+.27*sin(q), -1.76, .24+.43*cos(q)) for q in np.linspace(0, tau, 41)], .050, '#2a1430', k=.02, n=0)
        b.egg((s*.80, .16, -.02), (.32, .30, .32), COAT, k=.10)
    # Buttons, one of them forgotten. A belt made of rope with a gold buckle, and two patches.
    for (x, y), c in zip(((.05, .20), (.02, -.08), (.07, -.38)), (GOLD, '#3ae0c8', GOLD)):
        z = .82*sqrt(max(.05, 1-((y+.38)/.95)**2))
        b.egg((x, y, z+.02), (.088, .088, .050), c, k=.01)
    b.rope([(1.00*sin(q)*.99, -.66, .84*cos(q)) for q in np.linspace(0, tau, 61)], .080, BURLAP, k=.02, n=0)
    b.block((0, -.66, .90), (.17, .14, .05), GOLD, edge=.04, k=.01).block((0, -.66, .95), (.09, .065, .05), '#6a3420', edge=.02, k=.006)
    for (x, y, z), r, c in (((.52, -.20, .66), .20, BLUE), ((-.56, -.92, .66), .21, '#ffb03a')):
        b.egg((x, y, z), (r, r*.95, r*.62), c, k=.012)
        for a in range(7):
            q = tau*a/7
            b.rope([(x+r*.80*cos(q), y+r*.76*sin(q), z+.105), (x+r*1.22*cos(q), y+r*1.15*sin(q), z+.045)], .017, CREAM, k=.006, n=6)
    # A scarf, wound twice around his neck.
    b.rope([(.52*sin(q), .46+.05*sin(q*2), .46*cos(q)-.02) for q in np.linspace(0, tau, 61)], .135, '#3ae0c8', k=.03, n=0)
    return b.skin(12000, lambda c, v, n: dab(c, CREAM, .9*soft(-.1, .1, np.sin(np.arctan2(v[:, 0], v[:, 2])*9))*soft(.16, .12, np.abs(np.hypot(v[:, 0]/.52, (v[:, 2]+.02)/.46)-1.)*.5+np.abs(v[:, 1]-.46)*.9)))


def hand():
    """The right one. It is closed around something, and its palm looks toward -X."""
    p = Dough((-.52, -.52, -.48), (.44, .56, .52), .0135)
    p.egg((0, 0, 0), (.235, .260, .285), SKIN[2][1])
    p.rope([(.03, -.20, 0), (.04, -.36, 0)], [.17, .20], '#ff6a3a', k=.04, n=0).rope([(.04+.20*sin(q), -.38, .20*cos(q)) for q in np.linspace(0, tau, 33)], .070, '#d83a2a', k=.02, n=0)
    for i, z in enumerate((-.21, -.07, .075, .215)):
        l = (.88, 1., 1., .90)[i]
        p.rope([(.05, .16, z), (-.02, .16+.20*l, z*1.10), (-.20, .16+.22*l, z*1.14), (-.30, .14+.06*l, z*1.12)], [.088, .092, .086, .070], '#a89aff', k=.02)
        p.tear((-.30, .16+.07*l, z*1.12), (-.45, -.9, 0), .20, .050, IVORY, .12, k=.010)
    p.rope([(-.04, -.06, .20), (-.20, -.02, .30), (-.33, .08, .24)], [.092, .092, .072], '#a89aff', k=.03)
    p.tear((-.33, .08, .24), (-.6, .7, -.3), .18, .048, IVORY, .12, k=.01)
    return p.skin(3000)


def sleeve():
    """One ring of his sleeve. A row of them makes an arm as long as he needs it."""
    s = Dough((-.30, -.30, -.20), (.30, .30, .20), .0125)
    s.egg((0, 0, 0), (.215, .215, .150), '#e8482e')
    return s.skin(420)


LUMPS = ((.55, -.30, .62, .30), (-.62, -.05, .55, .26), (.10, -.62, .62, .30), (.72, .30, .25, .24), (-.30, .48, .66, .22), (-.80, -.42, -.10, .28), (.0, -.2, -.8, .4))


def sack():
    """Full to the brim, and not everything in it lies still."""
    b = Dough((-1.34, -1.30, -1.26), (1.34, 1.62, 1.26), .0240, .012)
    cloth = [(-1.1, '#b0703a'), (-.2, BURLAP), (.9, '#ffe0a0')]
    b.egg((0, -.10, 0), (.98, .98, .92), cloth)
    for x, y, z, r in LUMPS:
        b.egg((x, y, z), r*1.05, cloth, k=.16)
    # Two hands press against it from the inside.
    for cx, cy, cz, s in ((.30, .02, .93, 1), (-.36, -.52, .83, -1)):
        b.egg((cx, cy, cz-.05), (.125, .125, .10), cloth, k=.03)
        for w in (-.75, -.25, .25, .75):
            b.rope([(cx+.07*sin(w), cy+.07*cos(w), cz-.02), (cx+.24*sin(w), cy+.24*cos(w), cz-.05)], [.042, .038], cloth, k=.02, n=6)
        b.rope([(cx+s*.08, cy-.02, cz-.02), (cx+s*.21, cy+.02, cz-.05)], .042, cloth, k=.02, n=6)
    b.rope([(0, .74, 0), (0, 1.02, 0), (0, 1.16, 0)], [.42, .20, .19], cloth, k=.10, n=0)
    b.rope([(.215*sin(q), 1.10, .215*cos(q)) for q in np.linspace(0, tau, 41)], .070, RED, k=.02, n=0)
    for i in range(9):
        a = tau*i/9
        b.rope([(.12*sin(a), 1.16, .12*cos(a)), (.24*sin(a), 1.34, .24*cos(a)), (.40*sin(a+.15), 1.46, .40*cos(a+.15))], [.10, .095, .040], cloth, k=.04, n=10)
    for (x, y, z), r, c, t in (((-.10, .36, .86), .24, '#c83aa0', .1), ((.62, -.66, .56), .22, BLUE, .4)):
        n_ = np.array([x, y, z])/np.linalg.norm([x, y, z])
        b.egg(np.array([x, y, z])-n_*.02, (r, r*.92, r*.8), c, k=.012)
    def weave(c, v, n):
        k = .5+.5*np.sin(v[:, 0]*46)*np.sin(v[:, 1]*46)
        return c*(1-.10*k)[:, None]
    return b.skin(9000, weave)


PATCH = np.array((.02, -.12, .93))


def patch():
    p = Dough((-.42, -.42, -.30), (.42, .42, .26), .0130)
    p.egg((0, 0, -.06), (.34, .34, .17), '#ff5a94')
    for a in range(9):
        q = tau*a/9
        p.rope([(.24*cos(q), .24*sin(q), .070), (.37*cos(q), .37*sin(q), -.02)], .022, CREAM, k=.008, n=6)
    return p.skin(900)


def hole():
    """What is behind the patch: a hole, and somebody's teddy bear who looks out of it."""
    h = Dough((-.52, -.52, -.30), (.52, .62, .62), .0135)
    h.egg((0, 0, -.06), (.33, .33, .14), '#1a0a2a')
    h.rope([(.33*cos(q), .33*sin(q), .03) for q in np.linspace(0, tau, 41)], .055, '#b0703a', k=.02, n=0)
    fur = [(-.2, '#b85a2a'), (.4, '#ffa050')]
    h.egg((0, .04, .16), (.215, .200, .190), fur, k=.02)
    for s in (-1, 1):
        h.egg((s*.17, .20, .14), (.085, .085, .05), fur, k=.02).egg((s*.17, .20, .175), (.05, .05, .03), '#ffd0a0', k=.01)
        h.egg((s*.080, .090, .330), (.030, .034, .02), INK, k=.006)
        h.rope([(s*.16, -.12, .14), (s*.25, -.16, .24), (s*.27, -.06, .30)], [.070, .070, .062], fur, k=.02, n=10)
    h.egg((0, -.015, .335), (.080, .060, .05), '#ffd0a0', k=.015).egg((0, .012, .385), (.032, .024, .02), INK, k=.006)
    return h.skin(1500)


def gullet():
    """The sack with its mouth wide open. It has teeth of its own."""
    g = Dough((-1.62, -1.62, -1.50), (1.62, 1.62, .96), .0265, .014)
    cloth = [(-1.3, '#b0703a'), (.0, BURLAP), (1.3, '#ffe0a0')]
    g.egg((0, 0, -.30), (1.28, 1.26, 1.08), cloth)
    g.egg((0, 0, .34), (1.06, 1.04, 1.24), [(-1, '#3a0a3a'), (1, '#6a1450')], k=.03, op=CUT)
    g.field(lambda x, y, z: z-.42, None, k=.02, op=KEEP)
    ring_ = [((1.10+.06*sin(q*9))*cos(q), (1.08+.06*sin(q*9))*sin(q), .40+.10*sin(q*9+1)) for q in np.linspace(0, tau, 181)]
    g.rope(ring_, .150, cloth, k=.04, n=0)
    g.rope([(1.17*cos(q), 1.15*sin(q), .22) for q in np.linspace(0, tau, 91)], .065, RED, k=.02, n=0)
    q_ = random.Random(3)
    for i in range(15):
        a = tau*(i+.5)/15
        l = q_.uniform(.30, .46)
        g.tooth((1.04*cos(a), 1.02*sin(a), .40), (-cos(a), -sin(a), .22), l, .105, bend=(0, 0, -.10), k=.012)
    g.rope([(0, -.62, -.30), (.04, -.80, .20), (-.06, -1.02, .66), (.10, -1.30, .80)], [.34, .34, .27, .11], TONGUE, k=.04)
    return g.skin(8200)


def twist():
    """A piece of the neck of the sack, wrung out like a towel."""
    t = Dough((-.30, -.30, -.26), (.30, .30, .26), .0120)
    t.rope([(0, 0, -.12), (0, 0, .12)], .120, BURLAP, k=0, n=0)
    for k in range(3):
        a = tau*k/3
        t.rope([(.095*cos(a+u*2.6), .095*sin(a+u*2.6), -.15+.30*u) for u in np.linspace(0, 1, 9)], .085, [(-.2, '#c8843a'), (.2, '#ffd890')], k=.02, n=0)
    return t.skin(420)


def marble():
    """As big as you are, if you live under the bed."""
    m = Dough((-.56, -.56, -.56), (.56, .56, .56), .0150)
    m.egg((0, 0, 0), .50, '#7ae8ff')
    def swirl_(c, v, n):
        a = np.arctan2(v[:, 1], v[:, 2])+v[:, 0]*3.4
        w = np.sin(a*2)
        c = dab(c, '#ff4a9a', soft(.10, .30, w)); c = dab(c, '#fff4d0', soft(.25, .12, np.abs(w-.05))); return dab(c, '#ffd23a', soft(-.55, -.75, w))
    return m.skin(1500, swirl_)


def teddy():
    t = Dough((-.42, -.46, -.34), (.42, .52, .36), .0135)
    fur = [(-.4, '#a04a20'), (.4, '#ffa050')]
    t.egg((0, -.12, 0), (.215, .235, .19), fur).egg((0, .20, .02), (.205, .190, .18), fur, k=.03)
    for s in (-1, 1):
        t.egg((s*.16, .36, .0), (.08, .08, .05), fur, k=.02).rope([(s*.17, -.02, .02), (s*.33, .06, .06)], [.075, .07], fur, k=.03, n=6).rope([(s*.11, -.28, .03), (s*.17, -.36, .16)], [.085, .08], fur, k=.03, n=6)
        t.egg((s*.075, .24, .185), (.028, .032, .02), INK, k=.006)
    t.egg((0, .145, .185), (.075, .058, .05), '#ffd0a0', k=.015).egg((0, .17, .232), (.03, .022, .02), INK, k=.006)
    return t.skin(1100)


def duck():
    d = Dough((-.36, -.30, -.46), (.36, .56, .56), .0135)
    d.egg((0, -.04, -.02), (.25, .20, .32), [(-.2, '#ffa82a'), (.2, '#ffe04a')]).egg((0, .24, .14), .175, '#ffe04a', k=.05).tear((0, .02, -.26), (0, .6, -1), .22, .10, '#ffe04a', .3, k=.05)
    d.egg((0, .20, .34), (.12, .042, .12), '#ff5a2a', k=.012)
    for s in (-1, 1):
        d.egg((s*.23, -.02, -.04), (.06, .12, .19), '#ffc83a', k=.03).egg((s*.085, .30, .275), (.028, .034, .02), INK, k=.006)
    return d.skin(900)


def block():
    b = Dough((-.36, -.36, -.36), (.36, .36, .36), .0130)
    b.block((0, 0, 0), (.27, .27, .27), '#3ac8a0', edge=.06, k=0)
    for s in (-1, 1):
        b.star((0, 0, s*.275), .19, .05, CREAM, k=.01)
        b.egg((s*.29, 0, 0), (.04, .17, .17), RED, k=.01).egg((0, s*.29, 0), (.17, .04, .17), GOLD, k=.01)
    return b.skin(800)


def bulge():
    """Where he lands on the bed, the mattress comes down. Its middle hangs at the origin."""
    m = Dough((-1.36, -.42, -1.36), (1.36, 1.16, 1.36), .0250, .014)
    m.field(lambda x, y, z: (y-(-.20+1.18*(1-np.exp(-(x*x+z*z)/.50))))*-.62, CREAM, k=0, op=ADD)
    m.field(lambda x, y, z: np.maximum(np.maximum(np.hypot(x, z)-1.24, y-1.06), (-.24+1.18*(1-np.exp(-(x*x+z*z)/.50)))-y), None, k=.02, op=KEEP)
    # A spring has come through.
    m.rope([(.13*cos(a), -.26-.022*a/tau*2.0+.02, .13*sin(a)) for a in np.linspace(0, tau*2.2, 60)], .026, '#8a9ae8', k=.008, n=0)
    return m.skin(3000, lambda c, v, n: dab(c, '#3a7af0', soft(-.15, .15, np.sin(v[:, 0]*13.5))*.85))


if __name__ == '__main__':
    h, j = head()
    parts = [('Body', body(), (0, 0, 0), None, 1.1), ('Head', h, (0, .82, .22), 'Body', 1.5), ('Jaw', j, (0, -.22, -.02), 'Head', 1.1), ('Hat', hat(), (0, .56, -.06), 'Head', 1.0),
             ('HandR', hand(), (1.5, -.3, .4), None, .9, [('HandL', (-1.5, -.3, .4), None, True)]), ('Sleeve', sleeve(), (0, 0, 0), None, .5),
             ('Sack', sack(), (0, 0, 0), None, 1.2), ('Patch', patch(), tuple(PATCH), 'Sack', .6), ('Hole', hole(), tuple(PATCH-np.array((0, 0, .03))), 'Sack', .7),
             ('Gullet', gullet(), (0, 0, 0), None, 1.1), ('Twist', twist(), (0, 0, 0), None, .5), ('Marble', marble(), (0, 0, 0), None, .8),
             ('Teddy', teddy(), (0, 0, 0), None, .6), ('Duck', duck(), (0, 0, 0), None, .5), ('Block', block(), (0, 0, 0), None, .5), ('Bulge', bulge(), (0, 0, 0), None, .8)]
    build('Torbalan', 'lower/torbalan.glb', parts, two_eyes((.275, .205, .530), 'Head'), size=1536, matte=('Body', 'Hat', 'Sack', 'Gullet', 'Twist', 'Sleeve', 'Bulge', 'Patch'))
