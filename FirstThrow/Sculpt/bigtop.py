# The Big Top, the boss of the fair: a circus tent that has pulled up its pegs. Its roof has eyes, its entrance has teeth, and it walks in shoes
# that a clown has left behind. `python3 bigtop.py`. How it moves and what it does is in Game/fair/big_top.gd.
from dough import *

RED, CREAM, GOLD, AMBER, PLUM, GRAPE, TEAL, WHITE = '#f01c3c', '#fff0d6', '#ffc83e', '#ff9a1e', '#3a1070', '#7a2ad0', '#12b0a4', '#ffffff'


def bands(n, a, b, phase=0., low=None, dark=.35, height=1.):
    """Broad stripes around, with one in the middle of the front. They get darker toward `low`."""
    A, B, D = rgb(a), rgb(b), rgb('#2a0850')

    def colour(v):
        c = A+(B-A)*soft(-.045, .045, np.sin(np.arctan2(v[:, 0], v[:, 2])*n+pi/2*(0 if phase else -1)))[:, None]
        if low is not None:
            c = c+(D-c)*(dark*soft(low+height, low, v[:, 1]))[:, None]
        return c
    return colour


def roof():
    """A round roof of cloth, higher in the middle, and its lip hangs down in rounds."""
    R, H = 1.70, 1.66
    h = Dough((-2.08, -.62, -2.08), (2.08, 1.95, 2.12), .0225, .010)
    n = 8
    cloth = bands(n, RED, CREAM)
    edge = lambda y: R*np.clip(1-y/H, 0, 1)**1.28
    h.field(lambda x, y, z: np.maximum((np.hypot(x, z)-edge(y))*.72, -.04-y), cloth, k=0, op=ADD)
    h.rope([(0, 1.30, 0), (0, 1.72, 0)], [.14, .10], GOLD, k=.05, n=0)
    # Under a band of gold hang sixteen points, each in the colour of its stripe, with a bell on it.
    m = 2*n
    saw = lambda x, z: np.abs(((np.arctan2(x, z)/tau*m+.5) % 1)-.5)*2       # 0 in the middle of a point, 1 between two of them
    h.field(lambda x, y, z: np.maximum(np.maximum(np.abs(np.hypot(x, z)-1.655)-.052, y-.04), (-.12-.42*(1-saw(x, z))-y)*.62), cloth, k=.012, op=ADD, low=(-1.8, -.62, -1.8), high=(1.8, .10, 1.8))
    for i in range(m):
        a = tau*i/m
        h.egg((1.665*sin(a), -.535, 1.665*cos(a)), .066, GOLD, k=.012)
    h.rope([(1.70*sin(q), .015, 1.70*cos(q)) for q in np.linspace(0, tau, 97)], .082, GOLD, k=.015, n=0)
    h.egg((0, -.30, 0), (1.46, .30, 1.46), WINE, k=.02, op=CUT)
    # Its eyes sit where the cloth is steepest.
    for s in (-1, 1):
        h.eye((s*.440, .520, .985), .290, '#c80a34', deep=.07, k=.03)
    h.brow([(.060, .600, 1.290), (.260, .800, 1.220), (.560, .960, .960), (.840, 1.040, .640)], [.078, .130, .125, .045], '#1a0a4a')
    # Two small towers on its shoulders carry the flags that it loses.
    for s in (-1, 1):
        h.rope([(s*1.02, .50, -.10), (s*1.10, .92, -.10)], [.15, .12], GRAPE, k=.05, n=0).egg((s*1.10, .96, -.10), (.17, .07, .17), GOLD, k=.015)
    return h.skin(14000)


def body():
    """The wall, with the entrance cut into it. What should be a door is a mouth."""
    b = Dough((-1.50, -1.62, -1.46), (1.50, .22, 1.62), .0205, .010)
    wall = bands(9, GRAPE, PLUM, 1., -1.5, .45, 1.2)
    b.drum((0, -.66, 0), 1.24, 1.30, .80, wall, edge=.12, k=0)
    b.rope([(1.265*sin(q), -1.40, 1.265*cos(q)) for q in np.linspace(0, tau, 81)], .070, GOLD, k=.02, n=0)
    lip = [(.66*cos(a), -.66+.66*sin(a)) for a in np.linspace(-.35, pi+.35, 40)]
    lip = [(.60, -1.36), (.64, -1.05)]+lip+[(-.64, -1.05), (-.60, -1.36)]
    front = lambda x: sqrt(max(0, 1.285**2-x*x))
    # The arch is hollow.
    inside = lambda x, y, z: np.maximum(np.maximum(np.where(y > -.70, np.hypot(x, (y+.70)), np.abs(x))-.62, -1.30-y), .12-z)
    b.field(inside, [(-1.3, '#7a0a3a'), (-.4, '#2a0430')], k=.03, op=CUT)
    b.rope([(x, y, front(x)+.02) for x, y in lip], .098, [(-1.4, '#c80a4a'), (0, '#ff4a7a')], k=.03, n=0)
    # Teeth: a few long ones, and short ones between them.
    for a, l, t in ((.18, .20, .060), (.52, .34, .078), (.92, .22, .062), (1.28, .42, .086), (1.66, .20, .060), (2.04, .38, .082), (2.42, .22, .062), (2.78, .32, .076)):
        x, y = .62*cos(a), -.70+.62*sin(a)
        b.tooth((x, y, front(x)-.04), (-cos(a)*.55, -sin(a)*.8-.25, .06), l, t, k=.012)
    for x, l, t in ((-.42, .24, .070), (-.15, .36, .080), (.14, .22, .066), (.40, .32, .076)):
        b.tooth((x, -1.40, front(x)-.05), (-x*.2, 1, .04), l+.08, t, k=.012)
    # A carpet that hangs out like a tongue.
    b.egg((0, -1.28, .72), (.40, .085, .62), TONGUE, k=.04).egg((.02, -1.36, 1.24), (.33, .105, .26), TONGUE, k=.10)
    return b.skin(11000)


def flap():
    """One half of the curtain, seen from the ring it hangs on. The other half is its mirror image."""
    f = Dough((-.80, -1.42, -.20), (.16, .16, .30), .0135)
    teal = [(-1.35, '#0a6a7a'), (-.2, TEAL), (.1, '#3ad8c0')]
    for i, x in enumerate((-.06, -.23, -.40, -.57)):
        f.rope([(x*.55, .02, .02), (x*.92, -.50, .03+.02*(i % 2)), (x*1.02, -1.18, .05)], [.085, .115, .130], teal, k=.03, n=14)
    f.rope([(.04, -1.19, .05), (-.30, -1.23, .10), (-.64, -1.19, .06)], .062, GOLD, k=.02, n=16)
    f.star((-.30, -.62, .145), .150, .050, '#ffe25a')
    return f.skin(2600)


def shoe():
    """A clown's shoe on a pole that was made for holding up a tent."""
    s = Dough((-.40, -1.0, -.42), (.40, .16, .86), .0135)
    pole = lambda v: rgb('#fff0d6')+(rgb('#f01c3c')-rgb('#fff0d6'))*soft(-.10, .10, np.sin(np.arctan2(v[:, 0], v[:, 2])*2+v[:, 1]*15))[:, None]
    s.rope([(0, .06, 0), (0, -.66, 0)], .085, pole, k=0, n=0)
    s.egg((0, -.76, .06), (.215, .165, .270), RED, k=.05).egg((0, -.79, .40), (.300, .180, .330), RED, k=.09)
    s.egg((0, -.76, .555), (.245, .150, .205), '#ffd23a', k=.03)
    s.field(lambda x, y, z: np.maximum(np.hypot(x/.31, (z-.24)/.54)-1, np.abs(y+.935)-.045)*.4, CREAM, k=.02, op=ADD)
    s.field(lambda x, y, z: y+.985, None, k=.02, op=CUT)
    for z in (.13, .27):
        s.rope([(-.13, -.625, z), (0, -.600+.02, z+.03), (.13, -.625, z)], .032, WHITE, k=.01, n=10)
    return s.skin(2300)


def peg():
    """A mallet for driving pegs into the ground. It has more than one use. It hits with its lower end."""
    p = Dough((-.46, -.52, -.46), (.46, .62, .46), .013)
    wood = [(-.4, '#a8502a'), (.3, '#e08a4a')]
    p.rope([(0, .56, 0), (0, .02, 0)], .062, '#ffd8a0', k=0, n=0)
    p.drum((0, -.14, 0), .325, .300, .255, wood, edge=.07)
    for y in (-.31, .04):
        p.rope([(.322*sin(q), y, .322*cos(q)) for q in np.linspace(0, tau, 41)], .050, GOLD, k=.012, n=0)
    p.star((0, -.135, .315), .120, .040, '#ffe25a')
    return p.skin(1700)


def link():
    """A piece of rope. The game lays them out in a line."""
    l = Dough((-.18, -.18, -.24), (.18, .18, .24), .0115)
    hemp = lambda v: rgb('#ffe0a8')+(rgb('#d8944a')-rgb('#ffe0a8'))*soft(-.3, .3, np.sin(np.arctan2(v[:, 0], v[:, 1])*3+v[:, 2]*26))[:, None]
    l.egg((0, 0, 0), (.108, .108, .165), hemp, k=0)
    return l.skin(300)


def flag(colour):
    """A pennant on a pole. The pole is where it turns."""
    f = Dough((-.10, -.06, -.12), (.86, 1.02, .12), .0125)
    f.rope([(0, 0, 0), (0, .90, 0)], .030, CREAM, k=0, n=0).egg((0, .93, 0), .062, GOLD, k=.01)
    f.field(lambda x, y, z: np.maximum(np.maximum(np.abs(y-.66)-.225*np.clip(1-x/.80, 0, 1), np.abs(z-.045*np.sin(x*8))-.022), -x)*.8, colour, k=.015, op=ADD, low=(0, .38, -.12), high=(.84, .92, .12))
    return f.skin(700)


def ball():
    """What it shoots: striped, and heavier than it looks."""
    b = Dough((-.52, -.52, -.52), (.52, .70, .52), .0135)
    b.egg((0, 0, 0), .44, bands(3, RED, CREAM), k=0).drum((0, .43, 0), .13, .12, .05, GOLD, edge=.02).rope([(0, .46, 0), (.05, .56, .02), (.13, .60, .03)], [.035, .032, .028], CREAM, k=.01, n=10)
    b.star((0, .02, .435), .175, .05, '#ffe25a')
    return b.skin(1500)


def club():
    """A juggling club that comes down with its fat end first."""
    c = Dough((-.24, -.62, -.24), (.24, .62, .24), .0125)
    c.rope([(0, -.40, 0), (0, -.20, 0), (0, .10, 0), (0, .46, 0)], [.120, .165, .075, .050], lambda v: rgb(CREAM)+(rgb('#ff3a8a')-rgb(CREAM))*(soft(-.34, -.30, v[:, 1])*soft(-.02, -.06, v[:, 1])+soft(.20, .24, v[:, 1])*soft(.36, .32, v[:, 1]))[:, None], k=0)
    c.egg((0, .50, 0), .075, GOLD, k=.02).egg((0, -.50, 0), (.09, .06, .09), GOLD, k=.02)
    return c.skin(700)


def car():
    """One of the little cars that come out of it, two at a time. Its lamps are eyes, and it is never late."""
    c = Dough((-.62, -.12, -.72), (.62, 1.0, .86), .0155)
    pink = [(.1, '#c8107a'), (.6, '#ff5ab0')]
    c.block((0, .36, .0), (.455, .235, .60), pink, edge=.19, k=0).egg((0, .60, -.14), (.36, .30, .38), '#ffd23a', k=.05).egg((0, .66, .06), (.285, .185, .24), '#7ae0ff', k=.02)
    for s in (-1, 1):
        for z in (.36, -.36):
            c.egg((s*.44, .17, z), (.10, .185, .185), INK, k=.02).egg((s*.515, .17, z), (.05, .10, .10), GOLD, k=.012)
        # Lamps with lids, and a brow that is a piece of the bonnet.
        c.egg((s*.225, .47, .50), (.135, .135, .11), WHITE, k=.02).egg((s*.205, .455, .595), (.050, .062, .035), INK, k=.01)
        c.rope([(s*.06, .53, .60), (s*.22, .62, .57), (s*.37, .64, .44)], [.036, .056, .026], '#4a0a5a', k=.015)
    c.egg((0, .245, .57), (.33, .105, .10), WINE, k=.02, op=CUT)
    for i, x in enumerate((-.24, -.12, 0, .12, .24)):
        c.tooth((x, .325, .565), (0, -1, .1), (.12, .17)[i % 2], .042)
    c.rope([(0, .88, -.14), (.03, 1.0-.03, -.14)], [.035, .030], CREAM, k=.01, n=0).egg((.03, .955, -.14), .045, RED, k=.01)
    return c.skin(3000)


if __name__ == '__main__':
    parts = [('Body', body(), (0, 0, 0), None, 1.35), ('Roof', roof(), (0, .16, 0), 'Body', 1.45),
             ('FlapR', flap(), (.60, -.10, 1.21), 'Body', .9, [('FlapL', (-.60, -.10, 1.21), 'Body', True)]),
             ('LegFR', shoe(), (.74, -1.42, .52), 'Body', .8, [('LegFL', (-.74, -1.42, .52), 'Body', True), ('LegBR', (.84, -1.42, -.62), 'Body', False), ('LegBL', (-.84, -1.42, -.62), 'Body', True)]),
             ('Peg', peg(), (2.2, -.4, .6), None, .8), ('Link', link(), (0, 0, 0), None, .5), ('Ball', ball(), (0, 0, 0), None, .8), ('Club', club(), (0, 0, 0), None, .6), ('Car', car(), (0, 0, 0), None, .8),
             ('Flag0', flag('#ffd23a'), (0, 1.70, 0), 'Roof', .7), ('Flag1', flag('#3ad8ff'), (1.10, .98, -.10), 'Roof', .7), ('Flag2', flag('#3ad8ff'), (-1.10, .98, -.10), 'Roof', .7)]
    build('BigTop', 'fair/big_top.glb', parts, two_eyes((.440, .520, .985), 'Roof'), size=1536)
