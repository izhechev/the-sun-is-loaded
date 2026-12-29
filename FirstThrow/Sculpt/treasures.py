# The portal frame with its emblems, the horns of the boss's door, and everything you can pick up.
from toy import *
from temple import shell
from vaults import heart

GOLD, CREAM, CORAL, RED, NAVY = '#ffc23c', '#fff0d0', '#ff7a4a', '#f0304a', '#1c2a6a'
X, Y = 1.56, 1.83


def frame():
    """An oval ring like a swimming ring, set with stones the colour of the place it leads to."""
    r = Room('Portal')
    n = 88
    oval = lambda k, t, c, z=0., f='Gilt', m=14: tube(f, [(X*k*cos(tau*i/n), Y*k*sin(tau*i/n), z) for i in range(n)], t, c, m, True)
    s = oval(1.0, .175, GOLD)+oval(.905, .060, CREAM, .07, 'Gloss', 10)
    m = 26
    for i in range(m):
        a = tau*(i+.5)/m
        if abs(a-pi/2) < .20:
            continue
        out = math.atan2(sin(a)/Y, cos(a)/X); long = i % 2 == 0
        s += turned_('Gilt' if long else 'Gloss', [(.095, 0), (.085, .10), (.035, .24 if long else .17), (0, .29 if long else .21)], GOLD if long else CORAL, 12, 9).move(0, .10, 0).turn(z=out-pi/2).move(X*cos(a), Y*sin(a), 0)
    for i in range(12):
        a = tau*i/12
        if i == 3:
            continue
        s += (ring('Gloss', .098, .034, CREAM, 22, 8).turn(x=pi/2)+ball('Glow', .092, .092, .060, '#ffffff', 18, 9)).move(X*cos(a), Y*sin(a), .165)
    r.put(s)
    # The disc at the top holds the emblem of the room beyond.
    top = Y+.02
    r.put((ball('Gloss', .275, .275, .085, NAVY, 34, 9)+ring('Gilt', .285, .062, GOLD, 40, 11).turn(x=pi/2)).move(0, top, .10))
    em = {}
    # 1 Glasshouse: an arched window.
    g = sausage('Gilt', [(-.125, -.125, 0), (-.125, .02, 0)]+[(-.125*cos(pi*i/12), .02+.125*sin(pi*i/12), 0) for i in range(1, 12)]+[(.125, .02, 0), (.125, -.125, 0)], .027, GOLD, 9)
    g += sausage('Gilt', [(-.125, -.125, 0), (.125, -.125, 0)], .027, GOLD, 9)+sausage('Gilt', [(0, -.12, 0), (0, .13, 0)], .021, GOLD, 8)+sausage('Gilt', [(-.12, -.01, 0), (.12, -.01, 0)], .021, GOLD, 8)
    em[1] = g
    # 2 Moon Court: a crescent.
    t = np.linspace(.75, tau-.75, 22)
    em[2] = sausage('Gilt', [(.105*cos(a)+.02, .105*sin(a), 0) for a in t], .064*np.sin(np.linspace(.12, pi-.12, 22))**.8, GOLD, 12)
    # 3 Treasure: a sun.
    o = ball('Gilt', .078, .078, .045, GOLD, 20, 9)
    for i in range(8):
        o += ball('Gilt', .026, .036, .026, GOLD, 10, 7).move(0, .135, 0).turn(z=tau*i/8)
    em[3] = o
    # 4 Cursed: a crystal between two small ones.
    gem = lambda k: lathe('Gilt', [(0, -.155), (.082, -.02), (.070, .075), (0, .145)], GOLD, 6).size(k, k, k*.62)
    em[4] = gem(1.)+gem(.52).turn(z=-.5).move(.105, -.065, 0)+gem(.52).turn(z=.5).move(-.105, -.065, 0)
    # 5 Ember Forge: a drop of fire.
    drop = lambda k, c: turned_('Gilt' if c == GOLD else 'Gloss', [(0, -.135), (.085, -.105), (.105, -.02), (.060, .075), (0, .175)], c, 20, 18).size(k, k, k*.5)
    em[5] = drop(1., GOLD)+drop(.52, CORAL).move(0, -.045, .045)
    # 6 Green Room: a leaf with five fingers.
    o = Shape()
    for k in range(-2, 3):
        o += ball('Gilt', .032, .090-.010*abs(k), .024, GOLD, 12, 8).move(0, .092-.012*abs(k), 0).turn(z=-k*.62).move(0, -.045, 0)
    em[6] = o+sausage('Gilt', [(0, -.05, 0), (.01, -.15, 0)], .017, GOLD, 8)
    # 7 Sunken Temple: a scallop.
    em[7] = shell(.255, (GOLD, GOLD), 7).move(0, -.125, 0).size(1, 1, .7).finish('Gilt')
    # 8 Boss: a covered sun with slanted eyes.
    b = ring('Gilt', .105, .026, GOLD, 32, 9).turn(x=pi/2)
    for i in range(9):
        b += turned_('Gilt', [(.028, 0), (.022, .03), (0, .066)], GOLD, 9, 7).move(0, .122, 0).turn(z=tau*i/9)
    for k in (-1, 1):
        b += ball('Glow', .042, .022, .018, RED, 14, 7).turn(z=k*.48).move(k*.045, .018, .012)
    b += sausage('Gilt', [(-.055, -.030, .01), (-.028, -.052, .01), (0, -.032, .01), (.028, -.052, .01), (.055, -.030, .01)], .012, GOLD, 7)
    em[8] = b
    # 9 Secret: a bag of popcorn.
    b = turned_('Gilt', [(0, -.150), (.070, -.148), (.088, -.06), (.108, .025), (0, .030)], GOLD, 20, 16).size(1, 1, .55)
    for i, (x, y, k) in enumerate(((-.082, .052, .046), (-.030, .088, .052), (.032, .070, .048), (.084, .048, .044), (.010, .128, .040), (.0, .040, .050))):
        b += ball('Gloss', k, k, k*.8, '#fff6e0', 12, 8).move(x, y, .008*(i % 2))
    em[9] = b
    # The Night Fair. 101 Candy Row: a lollipop. 102 The Carousel: a horse. 105 The theatre: a mask. 107 The mirrors: one of them.
    from fairground import swirl, star
    em[101] = swirl(.115, .07, (CORAL, '#fff6e0'), 10, 1.5, 6).move(0, .045, 0)+pill('Gilt', .016, .16, GOLD, 8).move(0, -.205, 0)
    h = sausage('Gilt', [(.055, -.135, 0), (.050, -.02, 0), (.015, .055, 0)], [.075, .060, .050], GOLD, 12, 8)+ball('Gilt', .048, .100, .044, GOLD, 14, 9).turn(z=1.05).move(-.045, .045, 0)
    h += ball('Gilt', .018, .045, .015, GOLD, 8, 6).move(.035, .125, 0)
    for i in range(4):
        h += ball('Gloss', .030, .030, .028, CORAL, 9, 7).move(.075+.024*min(i, 2), .080-.058*i, 0)
    em[102] = h+ball('Gloss', .012, .014, .010, NAVY, 7, 6).move(-.020, .062, .044)
    m = grid('Gilt', lambda u, v: (.135*(2*u-1)*(1-.42*v**2.2), .115-.250*v, .050*(1-(2*u-1)**2)), 16, 12, GOLD)
    for k in (-1, 1):
        m += ball('Gloss', .034, .017, .012, NAVY, 12, 7).turn(z=-k*.35).move(k*.058, .035, .048)
    em[105] = m+sausage('Gloss', [(-.062, -.040, .046), (0, -.085, .052), (.062, -.040, .046)], .014, NAVY, 7, 8)
    em[107] = ball('Glow', .088, .120, .014, '#d8f0ff', 24, 8).move(0, .035, 0)+tube('Gilt', [(.095*cos(tau*i/32), .035+.128*sin(tau*i/32), 0) for i in range(32)], .024, GOLD, 9, True)+pill('Gilt', .020, .10, GOLD, 9).move(0, -.185, 0)+star(.040, .03, '#ffffff', 'Glow').move(.035, .085, .02)
    # The Lower World. 201 The cellar: a mushroom. 202 The mill: its wheel. 205 The meadow: a flower. 207 The mine: a pickaxe.
    em[201] = turned_('Gilt', [(.135, .010), (.128, .055), (.070, .115), (0, .130)], GOLD, 22, 12).size(1, 1, .6)+turned_('Gloss', [(.045, -.140), (.036, -.06), (.040, .015), (0, .02)], '#fff6e0', 14, 10)+ball('Gloss', .026, .022, .012, CORAL, 9, 6).move(-.045, .070, .062)+ball('Gloss', .020, .018, .012, CORAL, 9, 6).move(.050, .055, .064)
    w = ring('Gilt', .105, .020, GOLD, 30, 8).turn(x=pi/2)+ball('Gloss', .030, .030, .026, CORAL, 12, 8)
    for i in range(8):
        w += bun('Gilt', .022, .115, .030, GOLD, .6, 4).move(0, .075, 0).turn(z=tau*i/8)
    em[202] = w
    f = ball('Gloss', .042, .042, .030, CORAL, 14, 8).move(0, 0, .02)
    for i in range(6):
        f += ball('Gilt', .040, .062, .024, GOLD, 12, 8).move(0, .092, 0).turn(z=tau*i/6)
    em[205] = f
    em[207] = sausage('Gilt', [(-.145, .035, 0), (-.06, .105, 0), (.06, .105, 0), (.145, .035, 0)], [.012, .030, .030, .012], GOLD, 10, 12)+pill('Gloss', .020, .25, CORAL, 9).move(0, -.150, 0)
    for k, shape in em.items():
        r.node('Emblem%d' % k, (0, top, .205)); r.put(shape, 'Emblem%d' % k)
    r.write('portal.glb', bake=True, reach=.25, samples=32)


def horns():
    """What marks the way to the boss: two horns on the frame and teeth all the way around the opening."""
    r = Room('Horns')
    for i in range(24):
        a = tau*(i+.5)/24
        x, y = X*.90*cos(a), Y*.90*sin(a)
        # Long at the top and the bottom, short at the sides, like a mouth.
        long = (.17+.30*abs(sin(a))**1.6)*(1. if i % 2 == 0 else .70); w = .080+.040*abs(sin(a))
        inward = math.atan2(-sin(a)/X, -cos(a)/Y)
        r.put(turned_('Gloss', [(w, -.04), (w*.98, long*.25), (w*.55, long*.75), (0, long)], two('#ffe2b0', '#fffaf0', 0, long*.5), 14, 14).turn(z=inward-pi/2).move(x, y, .06))
        r.put(ball('Gloss', w*1.25, w*.9, w*1.05, '#d8304a', 12, 8).turn(z=inward-pi/2).move(x, y, .05))
    for s in (-1, 1):
        path = smooth_path([(s*.66, 1.70, .02), (s*1.05, 2.06, .06), (s*1.56, 2.32, .10), (s*2.04, 2.24, .20), (s*2.20, 1.90, .32)], 18)
        r.put(sausage('Gloss', path, np.interp(np.linspace(0, 1, 19), [0, .5, 1], [.215, .165, .045]), lambda v: mix('#5a2a7a', '#fff0d0', ease(1.35, 2.10, np.abs(v[:, 0]))), 16))
        for k in (3, 6):
            d = path[k+1]-path[k]
            r.put(ring('Gilt', .200-.012*k, .045, GOLD, 24, 9).turn(z=math.atan2(d[1], d[0])-pi/2).move(*path[k]))
    r.write('horns.glb', reach=.3, samples=32)


def pickups():
    r = Room('Pickups')
    # A sun coin with a sleepy face on both sides.
    r.node('Coin')
    c = lathe('Gilt', [(0, -.040), (.150, -.040), (.150, .040), (0, .040)], '#ffbe34', 40).turn(x=pi/2)+ring('Gilt', .165, .048, GOLD, 44, 12).turn(x=pi/2)
    f = ball('Gilt', .078, .078, .030, '#ffd86a', 22, 9).move(0, 0, .040)
    for i in range(8):
        f += ball('Gilt', .017, .026, .017, '#ffd86a', 9, 6).move(0, .108, .042).turn(z=tau*i/8)
    for s in (-1, 1):
        f += sausage('Gilt', [(s*.014, .020, .068), (s*.032, .010, .066), (s*.050, .020, .060)], .0065, '#a8521c', 7, 5)
    f += sausage('Gilt', [(-.030, -.020, .066), (0, -.036, .066), (.030, -.020, .066)], .0065, '#a8521c', 7, 6)
    r.put(c+f+f.turn(y=pi), 'Coin')
    r.node('Heart')
    r.put(heart().size(.235, .235, .27).finish('Gloss').tint(lambda v, c: mix('#d8102a', '#ff5a6a', ease(-.2, .2, v[:, 1]))), 'Heart')
    # A round shield with a star on it.
    r.node('Shield')
    s = ball('Gloss', .185, .185, .085, two('#2a7af0', '#5ad8ff', -.17, .17), 34, 14)+ring('Gilt', .185, .046, GOLD, 44, 12).turn(x=pi/2)
    k = Clay((-.2, -.2, -.1), (.2, .2, .1), .009)
    k.egg((0, 0, 0), (.055, .055, .040))
    for i in range(5):
        a = tau*i/5+pi/2
        k.rope([(0, 0, 0), (.060*cos(a), .060*sin(a), 0), (.120*cos(a), .120*sin(a), -.012)], [.040, .032, .015], k=.02, n=7)
    h = lighten(k.hide(0).smooth(2), 900)
    star = make('Gilt', h.v, [tuple(q) for q in h.f.tolist()], '#ffd86a')
    s += star.move(0, 0, .072)+star.turn(y=pi).move(0, 0, -.072)
    for i in range(8):
        a = tau*(i+.5)/8
        s += ball('Gloss', .024, .024, .024, CORAL, 9, 6).move(.188*cos(a), .188*sin(a), .038)
    r.put(s, 'Shield')
    # Twinflare: two suns that belong together.
    r.node('Flare')
    f = ring('Gilt', .085, .024, GOLD, 26, 9).turn(x=pi/2)
    for q, tone, hot in ((-1, '#ff8a1c', '#fff0b0'), (1, '#ffc02e', '#fffbe0')):
        sun = ball('Glow', .098, .098, .098, hot, 20, 13)
        for i in range(9):
            sun += turned_('Glow', [(.032, 0), (.027, .025), (0, .064)], tone, 9, 7).move(0, .088, 0).turn(z=tau*i/9)
        f += sun.move(q*.170, 0, 0)
    r.put(f, 'Flare')
    # A capsule, half clear, with the beads showing.
    r.node('Pill')
    cap = lambda s: [(max(1e-4, .118*sin(a)), s*(.092+.118*cos(a))) for a in np.linspace(0, pi/2, 9)]
    p = lathe('Tint', cap(1)+[(.118, -.004), (.110, -.010)], '#ffffff', 30)+lathe('Glass', [(.112, .0)]+cap(-1)[::-1], '#ffffff', 30)
    q = random.Random(4)
    for i in range(20):
        a, d, y = i*2.4, .066*sqrt((i % 7+.5)/7), -.165+.140*(i/20)
        p += ball('Glow', .026, .026, .026, ('#ffd24a', '#ff6fae', '#6ff0ff', '#ffffff')[i % 4], 9, 6).move(d*min(1., max(.4, (y+.21)/.08))*cos(a), y, d*sin(a))
    p += ring('Gilt', .118, .013, GOLD, 32, 8).move(y=-.002)
    r.put(p.turn(z=-.62), 'Pill')
    r.write('pickups.glb', reach=.12, samples=32)


if __name__ == '__main__':
    import sys
    wanted = sys.argv[1:]
    for part in (frame, horns, pickups):
        if not wanted or part.__name__ in wanted:
            part()
