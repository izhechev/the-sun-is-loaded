# The far end of the Glasshouse: citrus trees, benches and pots inside, and a garden with a fountain beyond the open doors.
from kit import *

GREEN, BRASS, CREAM, TERRA = '#0f5a4c', '#d9a247', '#efe6d2', '#c0632f'
rng = random.Random(64)


def citrus(h, seed, fruit='#ff9a1f'):
    """A clipped orange tree in a white Versailles box."""
    q = random.Random(seed)
    o = box('Gloss', .74, .62, .74, CREAM, .03).move(0, .36, 0)
    for sx in (-1, 1):
        for sz in (-1, 1):
            o += box('Gloss', .10, .74, .10, GREEN, .015).move(sx*.36, .39, sz*.36)+ball('Gilt', .062, .070, .062, BRASS, 12, 8).move(sx*.36, .81, sz*.36)
    for k in range(4):
        side = Shape()
        for x in (-.18, 0, .18):
            side += box('Gloss', .025, .46, .02, '#d8ccb2', .005).move(x, .36, .375)
        side += box('Gloss', .66, .05, .035, GREEN, .01).move(0, .62, .378)+box('Gloss', .66, .05, .035, GREEN, .01).move(0, .10, .378)
        o += side.turn(y=k*pi/2)
    o += lathe('Bark', [(.33, .64), (0, .67)], '#2a1a10', 14)
    o += tube('Bark', smooth_path([(0, .64, 0), (.02, h*.38, .01), (-.02, h*.62, 0)], 8), np.linspace(.050, .036, 9), '#5b4028', 8)
    c = np.array([0, h*.80, 0]); r = h*.25
    n = 300
    for i in range(n):
        y = 1-2*(i+.5)/n; a = i*2.399963
        d = np.array([sqrt(1-y*y)*cos(a), y, sqrt(1-y*y)*sin(a)])
        k = r*q.uniform(.80, 1.06)
        o += leaf('Leaf', r*.36, r*.11, q.choice(['#1d6b34', '#2f8a3f', '#4da04a', '#14552c']), .7, .3, 3).aim(c+d*k*.82, d+np.array([q.uniform(-.6, .6), q.uniform(-.7, .3), q.uniform(-.6, .6)]), d+np.array([.1, .3, .0]))
    o += ball('Leaf', r*.86, r*.86, r*.86, '#0f3f22', 16, 10).move(*c)
    for i in range(15):
        a, y = i*2.4+.4, q.uniform(-.75, .75)
        d = np.array([sqrt(1-y*y)*cos(a), y, sqrt(1-y*y)*sin(a)])
        o += ball('Skin', r*.115, r*.115, r*.115, fruit, 12, 8).move(*(c+d*r*1.0))
    for i in range(9):
        a, y = i*2.4+1.4, q.uniform(-.5, .8)
        d = np.array([sqrt(1-y*y)*cos(a), y, sqrt(1-y*y)*sin(a)])
        f = Shape()
        for k in range(5):
            f += leaf('Petal', r*.15, r*.045, '#fff8ea', .4, .2, 2).turn(x=-.5, y=tau*k/5)
        o += f.turn(x=pi/2).aim(c+d*r*1.05, d, (0, 1, .2))
    return o


def bench():
    o = Shape()
    for x in (-.85, .85):
        o += tube('Gloss', smooth_path([(x, 0, .30), (x, .22, .24), (x, .44, .26)], 8), .028, GREEN, 7)+tube('Gloss', smooth_path([(x, 0, -.26), (x, .30, -.20), (x, .50, -.20), (x, .98, -.32)], 10), .028, GREEN, 7)
        o += tube('Gilt', smooth_path([(x, .68, -.24), (x, .76, .08), (x, .70, .30), (x, .60, .30), (x, .60, .22)], 14), .022, BRASS, 7)
    for i in range(5):
        o += box('Wood', 1.86, .034, .085, '#a8743c', .010).move(0, .455, .26-.105*i)
    for i in range(4):
        o += box('Wood', 1.86, .075, .030, '#a8743c', .010).turn(x=-.20).move(0, .60+.115*i, -.235-.026*i)
    o += tube('Gloss', smooth_path([(-.85, .98, -.32), (-.4, 1.10, -.34), (0, 1.16, -.35), (.4, 1.10, -.34), (.85, .98, -.32)], 16), .026, GREEN, 7)
    return o


def pot(r, h, tone):
    return lathe('Bark', [(r*.62, 0), (r*.70, .02), (r*.90, h*.74), (r*1.06, h*.76), (r*1.08, h), (r*.94, h), (r*.86, h*.84)], tone, 22)+lathe('Bark', [(r*.88, h*.85), (0, h*.87)], '#2a1a10', 14)


def can():
    o = lathe('Gilt', [(.13, 0), (.14, .02), (.13, .27), (.10, .30), (.10, .32)], '#c98a3a', 22)
    o += tube('Gilt', smooth_path([(.12, .06, 0), (.26, .16, 0), (.40, .34, 0)], 10), np.linspace(.030, .017, 11), '#c98a3a', 8)+lathe('Gilt', [(.02, 0), (.055, .05), (0, .055)], '#c98a3a', 14).turn(z=-.9).move(.40, .34, 0)
    return o+tube('Gilt', smooth_path([(-.12, .08, 0), (-.27, .20, 0), (-.20, .40, 0), (0, .45, 0), (.09, .31, 0)], 16), .014, '#c98a3a', 7)


def cage(r):
    """A brass birdcage hung from the ribs, door open, nobody home."""
    o = lathe('Gilt', [(r*1.04, -.03), (r*1.06, 0), (r, .03)], BRASS, 32)
    for i in range(22):
        a = tau*i/22
        if i in (5, 6):
            continue
        o += tube('Gilt', smooth_path([(r*cos(a), .02, r*sin(a)), (r*cos(a), r*1.4, r*sin(a)), (r*.72*cos(a), r*2.05, r*.72*sin(a)), (.02*cos(a), r*2.42, .02*sin(a))], 12), .0085, BRASS, 4)
    for y in (r*.7, r*1.4):
        o += ring('Gilt', r, .012, BRASS, 36, 5).move(y=y)
    return o+ring('Gilt', .05, .012, BRASS, 16, 6).turn(x=pi/2).move(0, r*2.42+.05, 0)+tube('Wood', [(-r*.7, r*.72, 0), (r*.7, r*.72, 0)], .014, '#a8743c', 6)+tube('Iron', [(0, r*2.5, 0), (0, r*2.5+3.2, 0)], .008, '#4a3a24', 4)


def fountain(r):
    o = lathe('Stone', [(r*1.10, 0), (r*1.10, .12), (r, .16), (r*.98, .50), (r*1.06, .56), (r*1.06, .64), (r*.94, .64), (r*.90, .40), (0, .38)], ['#b9b19c', '#cfc7b0', '#cfc7b0', '#c4bca6', '#e2dac4', '#efe7d2', '#d8d0ba', '#8fa8a0', '#6f9a98'], 48)
    o += lathe('Stone', [(.34, .36), (.30, .52), (.17, .64), (.14, 1.12), (.22, 1.22), (.62, 1.36), (.82, 1.52), (.80, 1.56), (.62, 1.45), (.12, 1.40)], '#ddd5bf', 36, flutes=12, depth=.06)
    o += lathe('Stone', [(.10, 1.40), (.08, 1.80), (.13, 1.86), (.34, 1.95), (.42, 2.05), (.40, 2.08), (.07, 2.0)], '#ddd5bf', 28, flutes=10, depth=.06)
    o += ball('Gilt', .11, .13, .11, BRASS, 16, 10).move(0, 2.17, 0)
    for i in range(16):
        o += spike('Gilt', .16, .035, .02, BRASS, 0., 5, 1.).move(0, .10, 0).turn(z=tau*i/16).move(0, 2.20, .02)
    return o


def hedge(w, h, d):
    s = ball('Leaf', 1, 1, 1, '#2f7a3a', 20, 12)
    q = np.array([w/2, h/2, d/2])
    def soften(v):
        k = np.sign(v)*np.abs(v)**.42
        n = 1+.035*np.sin(v[:, 0]*31)*np.sin(v[:, 1]*27)*np.sin(v[:, 2]*29)
        return k*q*n[:, None]
    return s.bend(soften).tint(lambda v, c: mix('#164a28', '#5a9e44', ease(-h/2, h/2, v[:, 1]))).move(0, h/2, 0)


def topiary(h):
    o = box('Bark', .44, .42, .44, TERRA, .03).move(0, .21, 0)+tube('Bark', [(0, .4, 0), (0, h, 0)], .035, '#5b4028', 7)
    for y, r in ((.78, .36), (1.38, .28), (1.86, .20)):
        s = ball('Leaf', r, r, r, '#2f7a3a', 16, 10)
        o += s.tint(lambda v, c, r=r: mix('#16502a', '#66a84a', ease(-r, r, v[:, 1]))).move(0, y*h/1.9, 0)
    return o


def orangery():
    r = Room('Orangery')
    for i, (x, z) in enumerate([(-4.55, 9.6), (4.55, 9.6), (-8.4, 6.6), (8.4, 6.6), (-8.6, 2.2), (8.6, 2.2)]):
        r.put(citrus(2.5+.25*(i % 3), i, '#ffb31f' if i % 2 else '#ff8d1c').move(x, -.12, z))
    # Paving the side trees stand on, just above the water.
    for sx in (-1, 1):
        r.put(box('Stone', 3.0, .34, 15.2, '#8fa596', .04).move(sx*9.35, -.24, 3.4)); r.put(tube('Gilt', [(sx*7.85, -.06, -4.2), (sx*7.85, -.06, 11.0)], .022, BRASS, 6))
        r.put(box('Stone', 4.2, .34, 1.6, '#8fa596', .04).move(sx*5.7, -.24, 10.3))
        r.put(bench().turn(y=-sx*pi/2).move(sx*9.9, -.07, 4.4))
        for z, s, t in ((-.4, .30, TERRA), (.35, .22, '#d8895a'), (5.75, .26, TERRA), (6.0, .17, '#b5532a')):
            r.put(pot(s, s*1.5, t).move(sx*(9.9+.3*sin(z*7)), -.07, z))
        r.put(cage(.34).move(sx*6.3, 3.3, 3.0))
    r.put(can().turn(y=.7).move(-8.9, -.07, 5.5)); r.put(can().turn(y=2.4).move(8.7, -.07, .9))
    stack = Shape()
    for i in range(5):
        stack += pot(.20, .28, TERRA).move(.01*i, .10*i, 0)
    r.put(stack.turn(z=.05).move(-10.2, -.07, 7.6)); r.put(stack.turn(y=2).move(10.3, -.07, 7.4))
    # Beyond the doors: steps, a gravel walk between hedges, and a fountain.
    for i in range(3):
        r.put(box('Stone', 7.6-.2*i, .16, .55, '#cdbf9e', .03).move(0, -.12-.14*i, 11.9+.5*i))
    r.put(grid('Stone', lambda u, v: ((u-.5)*7.4, -.52, 13.0+20*v), 6, 16, '#d9c79c').flip())
    r.put(fountain(1.9).move(0, -.52, 18.6))
    for sx in (-1, 1):
        for i in range(4):
            r.put(hedge(1.0, 1.1, 3.6).move(sx*4.6, -.6, 15.0+4.2*i)); r.put(topiary(2.3).move(sx*3.7, -.52, 13.1+4.2*i))
        r.put(grid('Leaf', lambda u, v, s=sx: (s*(3.7+26*u), -.60+.25*sin(u*9)*sin(v*7), 12.0+34*v), 14, 18, lambda v: mix('#5a9a4a', '#8fbf5c', .5+.5*np.sin(v[:, 0]*.9)*np.sin(v[:, 2]*.7))).flip() if sx > 0 else grid('Leaf', lambda u, v, s=sx: (s*(3.7+26*u), -.60+.25*sin(u*9)*sin(v*7), 12.0+34*v), 14, 18, lambda v: mix('#5a9a4a', '#8fbf5c', .5+.5*np.sin(v[:, 0]*.9)*np.sin(v[:, 2]*.7))))
    # Water falling from the bowls.
    r.write('orangery.glb', reach=.8)


def butterfly():
    r = Room('Butterfly')
    s = Shape()
    for sx in (-1, 1):
        w = grid('Petal', lambda u, v, s=sx: (s*(.004+.050*u*(1-.25*abs(v-.35))), 0, (.030-.075*v)+.012*sin(u*pi)*(1 if v < .5 else -1)), 4, 5, lambda v: mix('#ffd23c', '#e2571a', ease(.012, .050, np.abs(v[:, 0]))))
        s += w if sx > 0 else w.flip()
    s += ball('Bark', .004, .004, .022, '#2a1a10', 6, 5)
    r.put(s.finish('Petal')); r.write('butterfly.glb', bake=False)


if __name__ == '__main__':
    orangery(); butterfly()
