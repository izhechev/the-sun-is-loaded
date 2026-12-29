# The stage where you choose who you are: a velvet curtain, a floor of planks, footlights, and six drums to stand on.
# The figures are in heroes.py. Game/lineup.gd puts them on the drums.
from toy import *
from items import star
from vaults import heart

GOLD = '#ffc23c'
STEP, DEEP = 1.30, .16       # how far the drums stand apart, and how much further back the outer ones are


def spot(i):
    k = i-2.5
    return k*STEP, -DEEP*abs(k)**1.35


def curtain():
    def fn(u, v):
        x = (u-.5)*11.5
        y = 5.4*v
        fold = .15*cos(u*tau*19)+.05*cos(u*tau*38+1.)
        return x, y, -2.1+.16*(x/5.75)**2*3+fold*(1-.35*v)
    o = grid('Cloth', fn, 240, 10, lambda v: mix('#3a1476', '#8a3ad8', ease(-.12, .16, v[:, 2]+2.1-.16*(v[:, 0]/5.75)**2*3)*(.55+.09*v[:, 1])[:]))
    # A row of swags above it, with tassels.
    for i in range(7):
        a = (i-3)*1.62
        p = [(a-.86, 3.62, -1.70), (a-.45, 3.22, -1.60), (a, 3.08, -1.56), (a+.45, 3.22, -1.60), (a+.86, 3.62, -1.70)]
        for k in range(4):
            o += sausage('Cloth', [(x, y+.13*k, z-.03*k) for x, y, z in p], .105-.012*k, two('#6a1f9e', '#c45af0', 3.0+.13*k, 3.6+.13*k), 12, 26)
        o += sausage('Gilt', [(x, y-.09, z+.05) for x, y, z in p], .030, GOLD, 8, 26)
        for s in (-1, 1):
            if (i == 0 and s < 0) or s > 0:
                x = a+.86*s-(.05 if s > 0 else -.05)
                o += ball('Gilt', .075, .075, .075, GOLD, 16, 10).move(x, 3.55, -1.55)
                o += turned_('Gilt', [(0, 0), (.05, -.02), (.085, -.24), (.062, -.27), (0, -.27)], '#ffd45c', 14, 12).move(x, 3.50, -1.55)
    return o


def floor():
    o = Shape()
    for i in range(23):
        x = (i-11)*.52
        o += bun('Wood', .505, .12, 6.0, '#6a3f9a' if i % 2 else '#7a4cb0', .3, 6).move(x, -.065, .55)
    # The edge of the stage, with its lamps.
    o += bun('Wood', 12.2, .34, .24, '#4a2478', .7, 7).move(0, -.16, 3.0)+sausage('Gilt', [(-6., .015, 3.10), (6., .015, 3.10)], .035, GOLD, 9)
    for i in range(15):
        x = (i-7)*.78
        o += turned_('Gilt', [(0, 0), (.13, .0), (.15, .06), (.10, .10), (0, .10)], '#e08a2a', 18, 12).move(x, .02, 2.86)
        o += ball('Glow', .082, .092, .082, '#ffe9a0', 16, 11).move(x, .155, 2.86)
    return o


def drum(i):
    """What somebody stands on, in a colour of its own."""
    low, high = (('#c8741c', '#ffc23c'), ('#3a4ab8', '#8fa6ff'), ('#a83a1e', '#ff8a4a'), ('#a81238', '#ff5a70'), ('#4a22a0', '#a678ff'), ('#b8286a', '#ff7ab4'))[i]
    o = turned_('Gloss', [(0, 0), (.52, .0), (.545, .04), (.525, .10), (.500, .22), (.515, .30), (.480, .335), (0, .338)], two(low, high, 0, .32), 44, 26)
    o += ring('Gilt', .520, .028, GOLD, 48, 9).move(0, .062, 0)+ring('Gilt', .492, .022, '#ffe08a', 48, 9).move(0, .300, 0)
    for k in range(10):
        a = tau*(k+.5)/10
        o += ball('Glow', .034, .034, .020, '#fff0b0', 12, 8).move(0, .180, .508).turn(y=a)
    o += star('Gilt', .30, '#ffe9a0' if i % 2 else '#fff4d0', 5, .06).turn(x=-pi/2).move(0, .335, 0)
    return o


def build():
    r = Room('wardrobe')
    r.put(curtain()); r.put(floor())
    for i in range(6):
        x, z = spot(i)
        r.put(drum(i), r.node('Drum%d' % i, (x, 0, z)))
    # Two paper suns and a moon hang from the ceiling.
    for name, x, y, z, k in (('Star0', -4.3, 2.75, -.9, .26), ('Star1', 4.35, 2.55, -.9, .30), ('Star2', -2.6, 2.95, -1.2, .17), ('Star3', 2.55, 3.0, -1.2, .19)):
        s = star('Gilt', k, '#ffe08a', 5, .4)+sausage('Gilt', [(0, k*.9, 0), (0, 2.2, 0)], .010, GOLD, 6)
        r.put(s, r.node(name, (x, y, z)))
    r.write('wardrobe.glb')


if __name__ == '__main__':
    build()
