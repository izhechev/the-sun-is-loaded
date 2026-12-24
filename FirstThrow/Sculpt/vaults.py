# The two vaults: one rotunda, then a treasury for the light and a bramble for the dark.
from kit import *

CENTRE = (0., 0., 3.4)
WALL = 8.5
IVORY, GOLD, DEEP = '#c9b48a', '#d9982f', '#7a4313'


def curve(shape):
    """Wrap something built flat (X along the wall, Z into the room) onto the round wall."""
    def fn(v):
        a, r = v[:, 0]/WALL, WALL-v[:, 2]
        return np.c_[r*np.sin(a), v[:, 1], -r*np.cos(a)]
    return shape.bend(fn)


def spin(shape, bay, radius=0.):
    return shape.move(z=-radius).turn(y=-bay*tau/12).move(*CENTRE)


def gilt(a=DEEP, b=GOLD, lo=0., hi=1.):
    return lambda v: mix(a, b, ease(lo, hi, v[:, 1]))


def laurel(length, width, rng, curl=.55):
    t = rng.uniform(.75, 1.15)
    return leaf('Gilt', length, width, lambda v: mix('#8a5316', '#e6ad45', ease(0, length*.8, v[:, 2]))*t, curl, .35, 4)


def column(rng):
    s = box('Stone', 1.02, .20, 1.02, '#a18e6d', .03).move(y=.10)
    s += lathe('Gilt', [(.50, .20), (.57, .235), (.585, .30), (.555, .365), (.47, .40), (.455, .44)], [DEEP, GOLD, '#eab652', GOLD, DEEP, DEEP], 32)
    shaft = [(.425, .44), (.415, .60), (.41, 1.6), (.395, 2.6), (.375, 3.4), (.36, 3.86), (.385, 3.94)]
    s += lathe('Stone', shaft, ['#0e2350', '#173a78', '#1f4c93', '#2456a0', '#1f4c93', '#173a78', '#0e2350'], 56, flutes=14, depth=.13, flute_range=(.55, 3.88))
    s += lathe('Gilt', [(.37, 3.92), (.43, 3.95), (.44, 4.0), (.40, 4.05), (.34, 4.07)], GOLD, 32)
    s += lathe('Stone', [(.33, 4.05), (.36, 4.35), (.50, 4.72)], '#173a78', 24)
    for tier, (count, y, r, long) in enumerate([(9, 4.03, .33, .58), (9, 4.22, .36, .60)]):
        for i in range(count):
            s += laurel(long, .15, rng, .95).turn(x=-1.32).move(y=y, z=r).turn(y=tau*(i+.5*tier)/count)
    return s+box('Stone', 1.0, .20, 1.0, '#b9a57c', .035).move(y=4.84)+box('Gilt', 1.06, .05, 1.06, GOLD, .015).move(y=4.71)


def arch(w, foot, spring, n=26):
    return [(-w, foot, 0), (-w, (foot+spring)/2, 0)]+[(-w*cos(pi*i/n), spring+w*sin(pi*i/n), 0) for i in range(n+1)]+[(w, (foot+spring)/2, 0), (w, foot, 0)]


def bay():
    """One twelfth of the wall: skirting, plaster and a mosaic panel in a gilded arch."""
    half = WALL*tau/24
    wall = grid('Stone', lambda u, v: ((u*2-1)*half, v*5., 0.), 10, 14, lambda v: mix('#8f7c59', '#cbb68c', ease(.2, 3.2, v[:, 1])))
    skirt = rail('Stone', [(-half, 0, 0), (-half/2, 0, 0), (0, 0, 0), (half/2, 0, 0), (half, 0, 0)], [(0, .0), (0, .16), (-.38, .16), (-.44, .10), (-.50, .10), (-.52, .0)], (0, 0, 1), '#54425c')
    line = tube('Gilt', [(-half+half*2*i/8, .54, .10) for i in range(9)], .028, GOLD, 6)
    w, foot, spring = 1.36, .74, 2.72
    panel = grid('Mosaic', lambda u, v: ((u*2-1)*w, foot+(spring-foot+sqrt(max(0, 1-(u*2-1)**2))*w)*v, .02), 20, 14, '#ffffff')
    frame = rail('Gilt', arch(w, foot, spring), [(-.03, 0), (-.03, .07), (.03, .13), (.08, .10), (.13, .15), (.19, .12), (.21, .0)], (0, 0, 1), GOLD)
    sill = box('Gilt', 2*w+.62, .10, .26, GOLD, .02).move(y=foot-.05, z=.10)
    boss = lathe('Gilt', [(.0, .16), (.10, .15), (.17, .09), (.19, .0)], ['#f0c465', GOLD, DEEP, DEEP], 20).turn(x=pi/2).move(y=spring+w+.09, z=.12)
    return curve(wall+skirt+line+panel+frame+sill+boss)


def rotunda():
    rng = random.Random(12)
    r = Room('Rotunda')
    for b in range(12):
        r.put(spin(bay(), b))
        r.put(spin(column(rng), b+.5, 7.75))
    ledge = [(8.5, 4.94), (8.02, 4.94), (7.97, 5.02), (7.97, 5.22), (7.84, 5.30), (7.80, 5.44), (7.62, 5.52), (7.58, 5.64), (7.66, 5.72), (8.5, 5.74)]
    r.put(lathe('Stone', ledge, '#bda87d', 96, cap=False).flip().move(*CENTRE))
    r.put(ring('Gilt', 7.95, .035, GOLD, 96, 6).move(y=5.06).move(*CENTRE)+ring('Gilt', 7.60, .055, GOLD, 96, 6).move(y=5.60).move(*CENTRE))
    for i in range(108):
        r.put(box('Gilt', .20, .13, .14, '#b87a25', .02).move(y=5.33, z=-7.82).turn(y=tau*i/108).move(*CENTRE))
    # A cage of gilded laurel instead of a solid dome, so the sky shows through.
    def dome(a, t):
        k = 1.7+5.95*cos(t)
        return np.array([k*sin(a), 5.72+4.9*sin(t), -k*cos(a)])
    for b in range(12):
        a = (b+.5)*tau/12
        r.put(tube('Gilt', [dome(a, pi/2*i/16) for i in range(17)], np.linspace(.15, .09, 17), '#b57a26', 8).move(*CENTRE))
        a = b*tau/12
        for lane, (lo, hi) in {-.155: (.04, .92), 0.: (.04, 1.34), .155: (.04, .92)}.items():
            n = 17 if lane == 0 else 13
            path = [dome(a+lane*(1-.35*t), t) for t in np.linspace(lo, hi, n)]
            r.put(tube('Gilt', path, np.linspace(.040, .016, n), '#8a5a1c', 5).move(*CENTRE))
            for i in range(1, n):
                p, d = path[i], path[i]-path[i-1]
                inward = np.array([-p[0], 7.2-p[1], -p[2]])
                side = np.cross(d/np.linalg.norm(d), inward/np.linalg.norm(inward))
                for s in (-1, 1):
                    r.put(laurel(rng.uniform(.56, .74), .145, rng, .42).aim(p, d/np.linalg.norm(d)*1.0+side*s*rng.uniform(.62, .95), inward).move(*CENTRE))
                if i % 4 == 2:
                    r.put(ball('Gilt', .055, .055, .055, '#f0c465', 8, 6).move(*(p+inward/np.linalg.norm(inward)*.08+side*.1)).move(*CENTRE))
    for t, k in [(.36, .055), (.80, .05)]:
        q = dome(0, t)
        r.put(ring('Gilt', -q[2], k, '#b57a26', 96, 6).move(y=q[1]).move(*CENTRE))
    r.put(ring('Gilt', 1.7, .17, GOLD, 48, 10).move(y=10.62).move(*CENTRE))
    # The gilded door behind the player.
    door = grid('Wood', lambda u, v: ((u*2-1)*1.22, .74+(1.98+sqrt(max(0, 1-(u*2-1)**2))*1.22)*v, .10), 16, 12, '#4a2417')
    for x in (-.62, .62):
        for y in (1.25, 2.15):
            door += ring('Gilt', .33, .032, GOLD, 32, 6).turn(x=pi/2).move(x, y, .13)+lathe('Gilt', [(0, .07), (.10, .06), (.16, 0)], GOLD, 16).turn(x=pi/2).move(x, y, .11)
        door += ring('Gilt', .10, .022, '#f0c465', 20, 6).turn(x=pi/2).move(x*.22, 1.72, .19)
    door += box('Gilt', .07, 3.1, .10, GOLD, .015).move(y=2.25, z=.13)
    r.put(spin(curve(door), 6))
    # Three steps under the treasure.
    steps = [(1.62, 0), (1.62, .13), (1.30, .14), (1.30, .28), (1.05, .29), (1.05, .45), (1.02, .47)]
    dais = lathe('Stone', steps, ['#8f7c59', '#cbb68c', '#a08c66', '#cbb68c', '#a08c66', '#cbb68c', '#cbb68c'], 64)
    dais += ring('Gilt', 1.61, .024, GOLD, 64, 6).move(y=.12)+ring('Gilt', 1.29, .024, GOLD, 64, 6).move(y=.27)+ring('Gilt', 1.04, .030, GOLD, 64, 6).move(y=.455)
    r.put(dais.move(z=2.42))
    r.write('rotunda.glb', reach=1.5)


def coin(rng, r=.088, finish='Gilt'):
    c = mix('#b8741c', '#f3c055', rng.random())
    return lathe(finish, [(r*.96, -.011), (r, -.006), (r, .006), (r*.90, .011), (r*.78, .008)], c, 12)


def urn(rng, glaze):
    s = lathe('Gloss', [(.13, .05), (.17, .10), (.30, .34), (.33, .52), (.27, .72), (.14, .86), (.115, .98), (.17, 1.06)], [mix(glaze, '#000000', .45), glaze, glaze, mix(glaze, '#ffffff', .12), glaze, glaze, glaze, glaze], 28)
    s += lathe('Gilt', [(.20, 0), (.20, .03), (.13, .06)], GOLD, 24)+ring('Gilt', .335, .018, GOLD, 32, 6).move(y=.50)+ring('Gilt', .17, .02, GOLD, 28, 6).move(y=1.06)
    for side in (-1, 1):
        s += tube('Gilt', smooth_path([(side*.12, .97, 0), (side*.32, .98, 0), (side*.37, .80, 0), (side*.27, .66, 0)], 12), .021, GOLD, 6)
    return s


def goblet():
    return lathe('Gilt', [(.10, 0), (.10, .02), (.03, .05), (.022, .15), (.05, .19), (.11, .26), (.13, .38), (.12, .38), (.09, .26)], GOLD, 20)


def crown(rng):
    s = lathe('Gilt', [(.17, 0), (.18, .02), (.175, .10), (.165, .10), (.165, .0)], GOLD, 24, cap=False)
    for i in range(8):
        s += spike('Gilt', .16, .05, .02, '#f0c465').move(y=.09, z=.172).turn(y=tau*i/8)+ball('Gloss', .022, .022, .022, ['#c3122f', '#1467c8'][i % 2], 8, 6).move(y=.055, z=.182).turn(y=tau*i/8)
    return s


def hoard(seed, wide=1.25):
    rng = random.Random(seed)
    high = rng.uniform(.50, .82)
    def top(x, z):
        d = sqrt((x/wide)**2+(z/.85)**2)
        return high*max(0, 1-d)**.82*(1+.16*sin(x*5+seed)+.1*sin(z*9))
    s = grid('Gilt', lambda u, v: ((lambda x, z: (x, top(x, z), z))(wide*v*cos(tau*u), .85*v*sin(tau*u))), 30, 9, lambda v: mix('#8a4d12', '#d9982f', ease(0, high, v[:, 1])*.8+.2*np.sin(v[:, 0]*31)*np.sin(v[:, 2]*37)), True).flip()
    for i in range(58):
        a, d = rng.uniform(0, tau), rng.random()**.6*1.18
        x, z = wide*d*cos(a), .85*d*sin(a)
        s += coin(rng).turn(x=rng.uniform(-.75, .75), z=rng.uniform(-.75, .75)).move(x, top(x, z)+.015, z)
    for i in range(5):
        a, d = rng.uniform(0, tau), rng.uniform(.2, .8)
        x, z = wide*d*cos(a), .85*d*sin(a)
        tone = rng.choice(['#d11437', '#14a05e', '#1c64d6', '#8d2bd0'])
        s += crystal('Crystal', .20, .085, tone, tone, 6, rng.randrange(999), .55).turn(x=rng.uniform(-.8, .8), z=rng.uniform(-.8, .8)).move(x, top(x, z)-.02, z)
    s += urn(rng, rng.choice(['#0f5a72', '#7a1230', '#e2d3aa', '#1b3f8a'])).size(rng.uniform(.8, 1.1)).turn(y=rng.random()*3, z=rng.uniform(-.1, .1)).move(rng.choice([-.72, .72])*wide*.8, .12, -.28)
    s += goblet().turn(z=rng.uniform(-.4, .4)).move(rng.uniform(-.3, .3), top(0, .2)+.0, .22)
    if seed % 2:
        s += crown(rng).turn(x=-.22, z=.2).move(.12, top(.12, 0)+.0, 0)
    else:
        for k in range(3):
            s += box('Gilt', .34, .09, .15, '#e6ad45', .018).turn(y=.35*k+.4).move(-.15+.12*k, top(-.15, .1)+.03+.075*k, .1)
    return s


def chest(r):
    wood = lambda v: mix('#3a170c', '#7c3a1b', .5+.5*np.sin(v[:, 1]*21+np.sin(v[:, 0]*3)*.8))
    base = 'Chest'
    r.node(base, (0, .76, 2.42)); r.node('Lid', (0, .30, -.42), base)
    s = Shape()
    for k in range(4):
        s += box('Wood', 1.42, .138, .82, mix('#4a1f10', '#7d3b1c', [.2, .8, .4, .9][k]), .012).move(y=-.215+.142*k)
    for x in (-.60, 0, .60):
        s += box('Gilt', .115, .60, .885, GOLD, .02).move(x=x)
        for y in (-.2, -.02, .16):
            s += ball('Gilt', .021, .021, .021, '#f4cf78', 8, 6).move(x, y, .446)
    for y in (-.265, .262):
        s += box('Gilt', 1.50, .075, .90, GOLD, .018).move(y=y)
    for x in (-.68, .68):
        for z in (-.37, .37):
            s += ball('Gilt', .085, .07, .085, '#b87a25', 12, 8).move(x, -.335, z)
        s += tube('Gilt', [(x*1.105, .02+.085*sin(a), .10*cos(a)) for a in np.linspace(-pi, 0, 12)], .016, '#f0c465', 6)
    # The hoard inside, glowing up through the gap.
    hoard = grid('Hoard', lambda u, v: ((u*2-1)*.66, .235+.10*sin(pi*u)*sin(pi*v), (1-v*2)*.37), 8, 6, '#d98a1e')
    rng = random.Random(4)
    for i in range(60):
        x, z = rng.uniform(-.62, .62), rng.uniform(-.34, .34)
        hoard += coin(rng, .07, 'Hoard').turn(x=rng.uniform(-.7, .7), z=rng.uniform(-.7, .7)).move(x, .27+.10*cos(x*2.2)*cos(z*3.4), z)
    r.put(s, base); r.put(hoard, base)
    lid = Shape()
    # A barrel lid: staves round a half cylinder, hinged at its back edge.
    n = 9
    for i in range(n):
        a = pi*(i+.5)/n
        lid += box('Wood', 1.42, .052, .148, mix('#4a1f10', '#8a4320', [.3, .8, .5, .9, .6, 1, .4, .8, .3][i]), .010).move(y=.405).turn(x=a-pi/2).move(z=.42)
    for x in (-.60, 0, .60):
        lid += rail('Gilt', [(x, .435*sin(a), .42+.435*cos(a)) for a in np.linspace(0, pi, 24)], [(-.02, -.06), (.022, -.06), (.03, -.04), (.03, .04), (.022, .06), (-.02, .06)], (1, 0, 0), GOLD)
        for a in (.5, 1.1, 2.0, 2.6):
            lid += ball('Gilt', .021, .021, .021, '#f4cf78', 8, 6).move(x, .468*sin(a), .42+.468*cos(a))
    for x in (-.705, .705):
        cap = [(0, 0, .42)]+[(0, .425*sin(a), .42+.425*cos(a)) for a in np.linspace(0, pi, 20)]
        lid += make('Wood', [(x, y, z) for _, y, z in cap], [tuple(range(len(cap)))] if x > 0 else [tuple(reversed(range(len(cap))))], '#5a2812')
        lid += tube('Gilt', [(x, .425*sin(a), .42+.425*cos(a)) for a in np.linspace(0, pi, 24)], .032, GOLD, 8)
    # The inside is lined with crimson velvet, tufted with gold buttons. You see it for half a second, up close.
    lid += grid('Lining', lambda u, v: ((v*2-1)*.688, .374*sin(pi*u), .42+.374*cos(pi*u)), 18, 6, '#9c1c38')
    for x in (-.692, .692):
        ends = [(x, 0, .42)]+[(x, .374*sin(a), .42+.374*cos(a)) for a in np.linspace(0, pi, 20)]
        lid += make('Lining', ends, [tuple(reversed(range(len(ends))))] if x > 0 else [tuple(range(len(ends)))], '#84152d')
    for i in range(5):
        for k in range(6):
            a = pi*(i+.75)/5.5
            lid += ball('Hoard', .017, .017, .017, '#e8a93a', 7, 5).move(-.56+.224*k+(.112 if i % 2 else 0)-.056, .366*sin(a), .42+.366*cos(a))
    lock = Shape()
    for i in range(16):
        lock += spike('Gilt', .115 if i % 2 else .085, .026, .018, '#f0c465').move(y=.095).turn(z=tau*i/16)
    lock += lathe('Gilt', [(0, .05), (.055, .045), (.095, .018), (.10, 0)], ['#ffe09a', '#f0c465', GOLD, DEEP], 24).turn(x=pi/2)
    lid += lock.move(y=-.02, z=.875)
    r.put(lid, 'Lid')


def brazier():
    s = lathe('Gilt', [(.10, .92), (.22, .95), (.36, 1.08), (.40, 1.20), (.43, 1.22), (.43, 1.25), (.37, 1.25), (.30, 1.14)], ['#6b3b10', DEEP, GOLD, '#f0c465', GOLD, GOLD, DEEP, DEEP], 32, cap=False)
    s += ball('Glow', .33, .09, .33, '#ff7a1c', 16, 6, 0, 1).move(y=1.14)
    for i in range(3):
        a = tau*i/3+.4
        p = smooth_path([(.24, .98, 0), (.12, .62, 0), (.20, .30, 0), (.42, .04, 0), (.47, .10, 0)], 18)
        s += tube('Gilt', p, np.linspace(.030, .018, 19), GOLD, 7).turn(y=a)
    s += ring('Gilt', .165, .016, '#f0c465', 24, 6).move(y=.44)+ball('Gilt', .06, .06, .06, GOLD, 12, 8).move(y=.80)
    for i in range(12):
        s += laurel(.17, .05, random.Random(i), .7).turn(x=-1.0).move(y=1.0, z=.25).turn(y=tau*i/12)
    return s


def pediment(dark=False):
    """The great relief above the far arch: a sun, or the same sun eclipsed."""
    s = Shape()
    for i in range(32):
        long = i % 2 == 0
        k = spike('Gilt', 1.18 if long else .82, .135 if long else .11, .10, lambda v: mix('#a8691c', '#f0bd58', ease(0, 1, v[:, 1])), 0 if long else .055, 12, tail=1)
        s += k.move(y=.80).turn(z=tau*i/32)
    s += lathe('Gilt', [(.86, 0), (.88, .05), (.80, .11), (.74, .08), (.70, .08)], ['#8a4d12', GOLD, '#f0c465', DEEP, DEEP], 64).turn(x=pi/2)
    if dark:
        return s
    s += lathe('Glow', [(.70, .06), (.55, .16), (.30, .24), (0, .27)], ['#ff9a1e', '#ffb43c', '#ffcf66', '#ffe08a'], 48).turn(x=pi/2)
    return s


def sun_vault():
    r = Room('SunVault')
    chest(r)
    for b, seed in {1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 7: 6, 8: 7, 9: 8, 10: 9, 11: 10}.items():
        r.put(spin(hoard(seed), b+.0, 6.75))
    for x, z in [(-2.5, .55), (2.5, .55), (-3.6, 5.6), (3.6, 5.6)]:
        r.put(brazier().move(x, 0, z))
    r.put(curve(pediment().move(y=5.02, z=.30)).move(*CENTRE))
    r.write('sun_vault.glb', reach=.7, no_bake=('Glow', 'Hoard', 'Lining'))


def heart_outline(n=40):
    pts = []
    for i in range(n):
        t = tau*i/n
        pts.append((16*sin(t)**3/17, (13*cos(t)-5*cos(2*t)-2*cos(3*t)-cos(4*t)+2)/17))
    return pts


def heart_gem():
    """A brilliant-cut heart: girdle, crown and table, faceted on both sides."""
    base = [heart_outline(20)[i] for i in range(20)]
    rows = [(.50, .30), (.80, .20), (1., .0), (.72, -.22), (.12, -.40)]
    rng = random.Random(3)
    v, f, c = [], [], []
    lo, mid, hi = rgb('#5a0530'), rgb('#e0187a'), rgb('#ff7cc4')
    def pt(i, k):
        s, z = rows[k]
        x, y = base[i % 20]
        return (x*s, y*s+.04*(1-s), z)
    for k in range(len(rows)-1):
        for i in range(20):
            a, b, d, e = pt(i, k), pt(i+1, k), pt(i+1, k+1), pt(i, k+1)
            for tri in ([a, e, b], [b, e, d]):
                n = len(v); v += tri; f.append((n, n+1, n+2))
                w = rng.random()
                c += [lo+(mid-lo)*min(1, w*1.5) if w < .62 else mid+(hi-mid)*(w-.62)/.38]*3
    n = len(v); v += [pt(i, 0) for i in range(20)]; f.append(tuple(range(n, n+20))[::-1]); c += [mid*1.1]*20
    n = len(v); v += [pt(i, 4) for i in range(20)]; f.append(tuple(range(n, n+20))); c += [lo]*20
    s = make('Crystal', v, f, '#ffffff', False)
    k, a, b, _, d = s.parts[0]; s.parts[0] = (k, a, b, np.array(c), d)
    return s


def thorn_vault():
    r = Room('ThornVault')
    rng = random.Random(31)
    bark, hook = '#1b1020', '#8a4a86'
    # Brambles climb every column, then cross the arches.
    for b in range(12):
        x, z = 7.2*sin((b+.5)*tau/12), -7.2*cos((b+.5)*tau/12)
        turns, lift = rng.uniform(1.3, 2.1), rng.uniform(4.2, 5.4)
        for k in range(2):
            a0 = rng.uniform(0, tau)
            path = [((.56+.10*sin(t*9+k))*cos(a0+turns*tau*t), lift*t, (.56+.10*sin(t*9+k))*sin(a0+turns*tau*t)) for t in np.linspace(0, 1, 13)]
            ang = (b+.5)*tau/12
            cx, cz = 7.75*sin(ang), -7.75*cos(ang)
            r.put(vine('Bark', [(p[0]+cx, p[1], p[2]+cz) for p in path], rng.uniform(.085, .13), .035, bark, hook, 54, rng.randrange(99), .24, .9).move(*CENTRE))
        if b not in (0,):
            a = b*tau/12
            y = rng.uniform(4.2, 4.9)
            path = [(7.3*sin(a+d), y-1.25*(1-(d/.26)**2)+rng.uniform(-.2, .2), -7.3*cos(a+d)) for d in (-.26, -.17, -.08, 0, .08, .17, .26)]
            r.put(vine('Bark', path, .075, .05, bark, hook, 40, rng.randrange(99), .20).move(*CENTRE))
    # A thorn gate leaning over the way out.
    for side in (-1, 1):
        for k in range(3):
            path = [(side*(2.35+.22*k), 0, -.9-.25*k), (side*(2.62+.1*k), 1.2, -1.1-.2*k), (side*(2.45-.1*k), 2.6, -1.25-.2*k), (side*(1.45-.25*k), 3.75+.12*k, -1.4-.15*k), (side*(.10-.1*k), 4.02+.20*k, -1.45), (side*(-.95+.15*k), 3.72+.15*k, -1.45)]
            r.put(vine('Bark', path, .15-.03*k, .03, bark, hook, 66, 5*k+side+3, .19, 1.15))
        for t, y, x in [(0, 3.86, .55), (1, 3.35, 1.72), (2, 2.35, 2.5), (3, 1.15, 2.62), (4, .55, 2.45)]:
            r.put(rose('Petal', .25-.02*(t % 2), '#ff2f8e', '#4b0a3a', t+side, 15).turn(x=1.15, y=side*-.35).move(side*x, y, -1.12))
            for q in range(2):
                r.put(leaf('Leaf', .34, .11, lambda v: mix('#140c1c', '#3b2148', ease(0, .3, v[:, 2])), .7).turn(x=.5, y=q*2.4+t).move(side*x, y-.02, -1.16))
    # Crystals push up through the floor.
    for i in range(30):
        a = rng.uniform(0, tau)
        d = rng.uniform(4.3, 7.0)
        x, z = d*sin(a), 3.4-d*cos(a)
        if abs(x) < 1.9:
            continue
        for k in range(rng.randint(3, 6)):
            h = rng.uniform(.35, 1.75)*(1 if k else 1.25)
            tilt = rng.uniform(.05, .55); w = rng.uniform(0, tau)
            r.put(crystal('Crystal', h, h*.17+.04, '#2a0a4a', rng.choice(['#a51de0', '#d72bc4', '#7a2cf0']), 6, rng.randrange(9999)).turn(x=tilt).turn(y=w).move(x+.22*sin(w), -.05, z+.22*cos(w)))
    # The altar: claws of thorn holding a cut heart.
    for i in range(7):
        a = tau*i/7+.22
        path = [(.92, .30, 0), (1.02, .75, 0), (.88, 1.22, 0), (.62, 1.52, 0), (.50, 1.60+.12*(i % 2), 0)]
        r.put(vine('Bark', path, .085, .012, bark, hook, 30, i, .15, 1.).turn(y=a).move(0, 0, 2.42))
    for i in range(9):
        a = tau*i/9
        r.put(rose('Petal', .15+.05*(i % 3), '#ff2f8e', '#4b0a3a', i+40, 13).turn(x=.45).move(0, .44, .84).turn(y=a).move(0, 0, 2.42))
    for i in range(26):
        a, d = rng.uniform(0, tau), rng.uniform(1.6, 5.8)
        r.put(leaf('Petal', .15, .07, rng.choice(['#8f1558', '#5a0f45', '#c22277']), .9, .3, 4).turn(y=a*3).move(d*sin(a), .02, 3.4+d*cos(a)))
    r.node('Stone', (0, 1.68, 2.42))
    r.put(heart_gem().size(.50), 'Stone')
    # The same sun as next door, put out.
    r.put(curve((pediment(True)+lathe('Void', [(.72, .07), (.55, .15), (.3, .2), (0, .22)], '#020104', 48).turn(x=pi/2)+ring('Glow', .735, .030, '#ff2fa8', 72, 8).turn(x=pi/2).move(z=.12)).move(y=5.02, z=.30)).move(*CENTRE))
    r.write('thorn_vault.glb', reach=.8)


if __name__ == '__main__':
    rotunda(); sun_vault(); thorn_vault()
