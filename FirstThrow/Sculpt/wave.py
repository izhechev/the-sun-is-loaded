# The crab's wave: a fat roll of water that curls over in round lobes, with a lip and a foot of foam. Writes art/wave.glb.
from toy import *

DEEP, SEA, PALE, FOAM, SHADE = '#1a78ee', '#24b4f6', '#9df4ff', '#ffffff', '#c4ebff'
WIDE, LOBE = 3.2, .64


def height(x):
    """How high it stands at x: round lobes, lower between them, and rounded off at both ends."""
    return (.70+.30*abs(cos(pi*x/LOBE))**.55)*(1-min(1., abs(x)/(WIDE+.02))**7)**.5


def swell():
    side = smooth_path([(-.68, 0, 0), (-.50, .13, 0), (-.27, .38, 0), (-.03, .54, 0), (.17, .53, 0), (.275, .41, 0), (.20, .315, 0), (.07, .29, 0), (0, .17, 0), (.09, .05, 0), (.34, 0, 0)], 30)

    def skin(u, v):
        x = (u*2-1)*WIDE
        z, y, _ = side[int(round(v*30))]
        k = height(x)
        return (x, y*k, z*(.55+.45*k)-.05*(1-k))

    def tone(v):
        # Pale along the crest, deep at the back and inside the curl.
        t = ease(.02, .52, v[:, 1])
        c = mix(DEEP, SEA, t)
        c = c+(rgb(PALE)-c)*(ease(.34, .52, v[:, 1])*ease(-.30, .05, v[:, 2]))[:, None]
        inside = (ease(.0, .10, v[:, 2])*(1-ease(.20, .30, v[:, 2]))*(1-ease(.27, .34, v[:, 1])))[:, None]
        return c+(rgb(DEEP)-c)*inside*.7
    return grid('Sea', skin, lod(150), 30, tone).flip()


def foam():
    r = random.Random(3)
    froth = lambda s, squash=.86: ball('Foam', s, s*squash, s, two(SHADE, FOAM, -s, s*.5), 14, 9)
    o = Shape()
    n = int(WIDE/LOBE)
    for i in range(-n+1, n):
        x = i*LOBE; k = height(x)
        o += froth(.118).move(x, .475*k, .215)
        for s in (-1, 1):
            o += froth(.080).move(x+s*.155, .455*k, .190)
    x = -WIDE+.10
    while x < WIDE-.08:
        s = r.uniform(.070, .125)
        o += froth(s, .74).move(x, s*.52, .33+r.uniform(-.05, .07))
        if r.random() < .55:
            t = r.uniform(.040, .062)
            o += froth(t).move(x+r.uniform(-.06, .06), t*.6, .47+r.uniform(-.02, .06))
        x += s*1.35
    # Drops thrown up along the crest.
    for i in range(-n+1, n):
        s = r.uniform(.026, .048)
        o += froth(s, 1.).move(i*LOBE+r.uniform(-.26, .26), .66+r.uniform(-.03, .13), r.uniform(-.02, .20))
    return o


if __name__ == '__main__':
    r = Room('Wave')
    r.put(swell())
    r.put(foam())
    r.write('wave.glb', reach=.35)
