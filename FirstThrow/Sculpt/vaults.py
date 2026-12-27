# The two vaults: one round hall of cushions, then a treasury for the light and a bramble for the dark.
from toy import *

CENTRE = (0., 0., 3.4)
WALL = 8.5
CREAM, PEACH, BLUE, NAVY, SKY = '#fff0d4', '#ffd0a4', '#3f74f4', '#2446b8', '#8cb8ff'
GOLD, RED, PINK, HOT = '#ffc23c', '#f0405a', '#ff5cb0', '#ffae3a'


def curve(shape):
    """Wrap something built flat (X along the wall, Z into the room) onto the round wall."""
    def fn(v):
        a, r = v[:, 0]/WALL, WALL-v[:, 2]
        return np.c_[r*np.sin(a), v[:, 1], -r*np.cos(a)]
    return shape.bend(fn)


def spin(shape, bay, radius=0.):
    return shape.move(z=-radius).turn(y=-bay*tau/12).move(*CENTRE)


def column():
    o = bun('Stone', 1.25, .36, 1.25, PEACH, .9).move(0, .14, 0)+ring('Gilt', .52, .13, GOLD, 32, 10).move(0, .42, 0)
    o += lathe('Gloss', [(.42, .4), (.43, 1.8), (.38, 4.2)], two(NAVY, BLUE, .4, 3.8), 26, cap=False)
    for y, k in ((1.5, .43), (2.9, .41)):
        o += ring('Gilt', k, .085, GOLD, 28, 9).move(0, y, 0)
    o += ring('Gilt', .42, .12, GOLD, 30, 10).move(0, 4.10, 0)+turned_('Gloss', [(.34, 4.1), (.50, 4.45), (.60, 4.62), (0, 4.66)], SKY, 26)
    return o+bun('Stone', 1.25, .34, 1.25, CREAM, .9).move(0, 4.80, 0)


def bay():
    """One twelfth of the wall: cushions around an arched window with a star in it."""
    half = WALL*tau/24
    o = grid('Stone', lambda u, v: ((u*2-1)*half, v*5.2, -.04), 6, 4, '#ffb070')
    w, foot, spring = 1.24, .78, 2.60
    for j in range(5):
        y = .50+1.0*j; n = 4 if j % 2 else 3
        for i in range(n):
            x = (i-(n-1)/2)*(2*half/3)
            if abs(x) < w+.12 and foot-.1 < y < spring+w or abs(x) > half:
                continue
            o += bun('Stone', 2*half/3*.95, .95, .36, CREAM if (i+j) % 2 else PEACH, .9, 5, .12).move(x, y, .02)
    path = [(-w, foot, 0), (-w, (foot+spring)/2, 0)]+[(-w*cos(pi*i/20), spring+w*sin(pi*i/20), 0) for i in range(21)]+[(w, (foot+spring)/2, 0), (w, foot, 0)]
    o += grid('Gloss', lambda u, v: ((u*2-1)*w, foot+(spring-foot+sqrt(max(0, 1-(u*2-1)**2))*w)*v, .02), 16, 8, two(NAVY, BLUE, .6, 3.6))
    o += sausage('Gilt', [(x, y, .12) for x, y, _ in path], .16, GOLD, 12)+sausage('Gilt', [(-w-.2, foot-.02, .18), (w+.2, foot-.02, .18)], .17, GOLD, 12)
    # A fat star and a few small ones.
    for i in range(8):
        a = tau*i/8
        o += ball('Gilt', .105, .30 if i % 2 == 0 else .20, .08, GOLD, 12, 8).move(0, .30, 0).turn(z=a).move(0, 2.45, .10)
    o += ball('Gilt', .26, .26, .14, GOLD, 18, 10).move(0, 2.45, .10)
    for x, y, k in ((-.62, 1.55, .085), (.55, 1.40, .07), (.70, 2.95, .075), (-.58, 3.10, .065), (.10, 1.20, .06)):
        o += ball('Glow', k, k, k*.5, '#fff0b8', 10, 7).move(x, y, .06)
    return curve(o)


def rotunda():
    r = Room('Rotunda')
    for b in range(12):
        with coarse(.85 if b in (10, 11, 0, 1, 2) else .65):
            r.put(spin(bay(), b)); r.put(spin(column(), b+.5, 7.75))
    r.put(ring('Stone', 7.95, .32, PEACH, 84, 12).move(0, 5.22, 0).move(*CENTRE)+ring('Gloss', 7.80, .20, BLUE, 84, 10).move(0, 5.66, 0).move(*CENTRE)+ring('Gilt', 7.60, .11, GOLD, 84, 9).move(0, 5.40, 0).move(*CENTRE))
    for i in range(48):
        r.put(ball('Gilt', .115, .115, .115, GOLD, 10, 7).move(0, 5.24, -7.66).turn(y=tau*i/48).move(*CENTRE))
    # A cage of fat ribs instead of a solid dome, so the sky shows through.
    dome = lambda a, t: np.array([(1.7+5.95*cos(t))*sin(a), 5.72+4.9*sin(t), -(1.7+5.95*cos(t))*cos(a)])
    for b in range(12):
        r.put(tube('Gilt' if b % 2 else 'Gloss', [dome((b+.5)*tau/12, pi/2*i/12) for i in range(13)], np.linspace(.24, .15, 13), GOLD if b % 2 else BLUE, 10).move(*CENTRE))
    for t, k, c in ((.36, .14, CREAM), (.80, .12, CREAM)):
        q = dome(0, t)
        r.put(ring('Stone', -q[2], k, c, 72, 9).move(y=q[1]).move(*CENTRE))
        for i in range(24):
            p = dome((i+.5)*tau/24, t)
            r.put(ball('Gilt', .16, .16, .16, GOLD if i % 2 else '#ff8a4a', 10, 7).move(*p).move(*CENTRE))
    r.put(ring('Gilt', 1.7, .30, GOLD, 44, 12).move(y=10.62).move(*CENTRE))
    # The door behind the player.
    door = grid('Wood', lambda u, v: ((u*2-1)*1.10, .74+(1.86+sqrt(max(0, 1-(u*2-1)**2))*1.10)*v, .16), 14, 9, '#c8602c')
    for x in (-.55, .55):
        for y in (1.30, 2.25):
            door += bun('Wood', .82, .74, .22, '#f08a4a', .9, 7).move(x, y, .20)
        door += ring('Gilt', .13, .045, GOLD, 22, 8).turn(x=pi/2).move(x*.36, 1.78, .36)
    door += sausage('Gilt', [(0, .80, .20), (0, 3.60, .20)], .07, GOLD, 9)
    r.put(spin(curve(door), 6))
    # Three cushions under the treasure.
    for y, k, c in ((.10, 1.52, PEACH), (.25, 1.24, CREAM), (.40, .96, PEACH)):
        r.put((ring('Stone', k, .13, c, 60, 11)+ball('Stone', k, .11, k, c, 40, 6)).move(0, y-.02, 2.42))
    r.put(ring('Gilt', 1.02, .055, GOLD, 56, 8).move(0, .50, 2.42))
    for i in range(16):
        a = tau*i/16
        r.put(ball('Gloss', .10, .10, .10, BLUE if i % 2 else RED, 12, 8).move(1.40*cos(a), .22, 2.42+1.40*sin(a)))
    r.write('rotunda.glb', reach=1.2, samples=32)


def coin(r=.12, finish='Gilt'):
    return lathe(finish, [(0, 0), (r*.80, 0), (r, r*.14), (r, r*.30), (r*.80, r*.44), (0, r*.44)], GOLD, 14)


def gem(r, tone, seed=0):
    """A round cut stone, more candy than glass."""
    o = lathe('Crystal', [(0, -r*.95), (r*.55, -r*.42), (r*.98, r*.10), (r*.80, r*.42), (r*.42, r*.58), (0, r*.60)], lambda v: mix(mix(tone, '#000000', .25), mix(tone, '#ffffff', .35), ease(-r*.8, r*.6, v[:, 1])), 8)
    return o


def goblet(k=1.):
    return (turned_('Gilt', [(0, 0), (.17, .02), (.06, .10), (.05, .24), (.17, .36), (.20, .54)], GOLD, 20)+ring('Gilt', .20, .035, GOLD, 22, 8).move(0, .55, 0)+ball('Gloss', .18, .04, .18, RED, 16, 5).move(0, .52, 0)).size(k)


def crown(k=1.):
    o = ring('Gilt', .24, .06, GOLD, 30, 9)+lathe('Gilt', [(.24, 0), (.27, .18)], GOLD, 26, cap=False)
    for i in range(7):
        a = tau*i/7
        o += turned_('Gilt', [(.075, .12), (.055, .24), (0, .36)], GOLD, 10, 8).move(.265*cos(a), 0, .265*sin(a))+ball('Gloss', .045, .045, .045, (RED, BLUE)[i % 2], 9, 6).move(.265*cos(a), .40, .265*sin(a))+ball('Gloss', .035, .035, .02, (BLUE, RED)[i % 2], 8, 5).move(.30*cos(a+.45), .06, .30*sin(a+.45))
    return o.size(k)


def urn(tone):
    r = .30
    o = turned_('Gloss', [(0, 0), (.16, .01), (.33, .36), (.30, .62), (.14, .84), (.17, .98)], tone, 26)+ring('Gilt', .17, .055, GOLD, 26, 9).move(0, 1.0, 0)+ring('Gilt', .335, .04, GOLD, 30, 8).move(0, .46, 0)
    for s in (-1, 1):
        o += sausage('Gilt', [(s*.15, .92, 0), (s*.37, .92, 0), (s*.36, .66, 0)], .038, GOLD, 8, 8)
    return o


def hoard(seed, wide=1.15):
    q = random.Random(seed)
    high = q.uniform(.55, .80)
    top = lambda x, z: high*max(0, 1-sqrt((x/wide)**2+(z/.85)**2))**.75
    o = grid('Gilt', lambda u, v: (wide*v*cos(tau*u), top(wide*v*cos(tau*u), .85*v*sin(tau*u)), .85*v*sin(tau*u)), 24, 7, two('#e8942a', GOLD, 0, high), True).flip()
    for i in range(34):
        a, d = i*2.399963, sqrt((i+.5)/34)*1.08
        x, z = wide*d*cos(a), .85*d*sin(a)
        o += coin(q.uniform(.11, .15)).turn(x=q.uniform(-.7, .7), z=q.uniform(-.7, .7)).move(x, top(x, z)+.02, z)
    for i in range(5):
        a, d = i*1.3+seed, q.uniform(.35, .75)
        x, z = wide*d*cos(a), .85*d*sin(a)
        o += gem(q.uniform(.12, .17), ('#ff3a5a', '#2ad07a', '#3f8cff', '#b45cff')[(i+seed) % 4]).turn(x=q.uniform(-.6, .6), z=q.uniform(-.6, .6)).move(x, top(x, z)+.09, z)
    o += urn((BLUE, RED, '#22b8a0', '#a45cf0')[seed % 4]).turn(z=q.uniform(-.1, .1)).move((-1 if seed % 2 else 1)*wide*.66, .08, -.24)
    o += (crown(1.05).turn(x=.22, z=.2).move(.05, top(.05, .1)+.02, .1) if seed % 2 else goblet(1.1).turn(z=q.uniform(-.3, .3)).move(-.1, top(-.1, .2)-.03, .2))
    return o


def chest(r):
    r.node('Chest', (0, .76, 2.42)); r.node('Lid', (0, .30, -.42), 'Chest')
    wood, dark = '#e0803c', '#a8481c'
    s = Shape()
    for k in range(3):
        s += bun('Wood', 1.42, .215, .84, wood if k % 2 else '#f0964a', .75, 8, .02).move(0, -.205+.195*k, 0)
    s += bun('Wood', 1.30, .50, .74, dark, .4).move(0, 0, 0)
    for x in (-.52, .52):
        s += bun('Gilt', .18, .66, .93, GOLD, .75, 8, .02).move(x, -.01, 0)
        for y in (-.18, .14):
            s += ball('Gilt', .045, .045, .035, '#ffe08a', 10, 7).move(x, y, .475)
    for y in (-.27, .262):
        s += tube('Gilt', [(.72*cos(a)**1 if abs(cos(a)) > .7 else .72*np.sign(cos(a))*min(1, abs(cos(a))*1.4), y, .42*(np.sign(sin(a))*min(1, abs(sin(a))*1.4))) for a in np.linspace(0, tau, 41)[:-1]], .055, GOLD, 9, True)
    for x in (-.62, .62):
        for z in (-.33, .33):
            s += ball('Gilt', .12, .10, .12, GOLD, 14, 9).move(x, -.345, z)
        s += tube('Gilt', [(x*1.19, .02+.10*sin(a), .13*cos(a)) for a in np.linspace(-pi, 0, 12)], .032, GOLD, 8)
    hoard_ = grid('Hoard', lambda u, v: ((u*2-1)*.64, .235+.11*sin(pi*u)*sin(pi*v), (1-v*2)*.36), 8, 6, '#ffb02a')
    q = random.Random(4)
    for i in range(30):
        x, z = q.uniform(-.56, .56), q.uniform(-.30, .30)
        hoard_ += coin(.10, 'Hoard').turn(x=q.uniform(-.7, .7), z=q.uniform(-.7, .7)).move(x, .27+.11*cos(x*2.2)*cos(z*3.4), z)
    for x, z, c in ((-.35, .12, '#ff3a5a'), (.30, .16, '#3f8cff'), (.02, -.10, '#2ad07a')):
        hoard_ += gem(.12, c).move(x, .42, z)
    r.put(s, 'Chest'); r.put(hoard_, 'Chest')
    # A barrel lid, hinged at its back edge.
    lid = Shape()
    for i in range(6):
        a = pi*(i+.5)/6
        lid += bun('Wood', 1.42, .13, .245, wood if i % 2 else '#f0964a', .8, 7, .03).move(0, .375, 0).turn(x=a-pi/2).move(0, 0, .42)
    for x in (-.52, .52):
        lid += tube('Gilt', [(x, .415*sin(a), .42+.415*cos(a)) for a in np.linspace(-.04, pi+.04, 22)], .095, GOLD, 11)
        for a in (.6, 1.55, 2.5):
            lid += ball('Gilt', .045, .045, .045, '#ffe08a', 10, 7).move(x, .505*sin(a), .42+.505*cos(a))
    for x in (-.69, .69):
        cap = [(0, 0, .42)]+[(0, .40*sin(a), .42+.40*cos(a)) for a in np.linspace(0, pi, 18)]
        lid += make('Wood', [(x, y, z) for _, y, z in cap], [tuple(range(len(cap)))] if x > 0 else [tuple(reversed(range(len(cap))))], dark)
        lid += tube('Gilt', [(x, .405*sin(a), .42+.405*cos(a)) for a in np.linspace(0, pi, 20)], .06, GOLD, 10)
    # You see the red velvet inside for half a second, up close.
    lid += grid('Lining', lambda u, v: ((v*2-1)*.68, .345*sin(pi*u), .42+.345*cos(pi*u)), 18, 6, '#e8405a')
    for x in (-.682, .682):
        ends = [(x, 0, .42)]+[(x, .345*sin(a), .42+.345*cos(a)) for a in np.linspace(0, pi, 18)]
        lid += make('Lining', ends, [tuple(reversed(range(len(ends))))] if x > 0 else [tuple(range(len(ends)))], '#c02c4a')
    for i in range(4):
        for k in range(5):
            a = pi*(i+.75)/4.5
            lid += ball('Hoard', .030, .030, .030, GOLD, 9, 6).move(-.54+.27*k+(.13 if i % 2 else 0)-.065, .335*sin(a), .42+.335*cos(a))
    lock = ball('Gilt', .16, .18, .075, GOLD, 22, 11)+ball('Gloss', .038, .038, .03, '#5a2410', 12, 7).move(0, .035, .068)+ball('Gloss', .022, .055, .026, '#5a2410', 10, 7).move(0, -.035, .066)
    r.put(lid+lock.move(0, -.03, .90), 'Lid')


def brazier():
    o = turned_('Gilt', [(0, 0), (.36, .02), (.30, .12), (.12, .26), (.11, .62), (.26, .86), (.42, 1.02), (.46, 1.18)], GOLD, 28, 40)+ring('Gilt', .46, .075, GOLD, 32, 10).move(0, 1.20, 0)+ring('Gloss', .13, .06, RED, 22, 9).move(0, .46, 0)
    o += ball('Glow', .40, .12, .40, '#ff8a2a', 22, 7).move(0, 1.16, 0)
    for i in range(6):
        o += ball('Gloss', .075, .075, .075, BLUE if i % 2 else RED, 12, 8).move(0, 1.0, .415).turn(y=tau*i/6)
    return o


def sun_face(dark=False):
    """The sun over the far arch. In the other vault it has gone out."""
    o = Shape()
    for i in range(16):
        long = i % 2 == 0
        o += turned_('Gilt' if long else 'Gloss', [(.20, 0), (.19, .20), (.08, .58 if long else .40), (0, .76 if long else .54)], GOLD if long else '#ff8a3c', 14, 12).size(1, 1, .62).move(0, .92, .05).turn(z=tau*i/16)
    o += ring('Gilt', .84, .15, GOLD, 48, 12).turn(x=pi/2).move(0, 0, .08)
    if dark:
        return o+ball('Void', .80, .80, .26, '#050008', 36, 12).move(0, 0, .04)+ring('Glow', .82, .055, '#ff4fb8', 56, 9).turn(x=pi/2).move(0, 0, .22)
    o += ball('Glow', .80, .80, .30, lambda v: mix('#ff9a2e', '#ffe28a', ease(.85, .15, np.hypot(v[:, 0], v[:, 1]))), 36, 14).move(0, 0, .04)
    for s in (-1, 1):
        o += sausage('Gloss', [(s*.14, .20, .33), (s*.30, .09, .31), (s*.48, .20, .24)], .042, '#8a2a10', 9, 8)+ball('Gloss', .13, .09, .04, '#ff7a3a', 14, 7).move(s*.48, -.10, .24)
    return o+sausage('Gloss', [(-.30, -.20, .29), (0, -.38, .30), (.30, -.20, .29)], .042, '#8a2a10', 9, 10)


def sun_vault():
    r = Room('SunVault')
    chest(r)
    for b, seed in {1: 1, 2: 2, 3: 3, 4: 4, 5: 5, 7: 6, 8: 7, 9: 8, 10: 9, 11: 10}.items():
        with coarse(.9 if b in (1, 2, 10, 11) else .65):
            r.put(spin(hoard(seed), b, 6.65))
    for x, z in [(-2.5, .55), (2.5, .55), (-3.6, 5.6), (3.6, 5.6)]:
        r.put(brazier().move(x, 0, z))
    r.put(curve(sun_face().size(1.25).move(y=5.02, z=.50)).move(*CENTRE))
    r.write('sun_vault.glb', reach=.7, samples=32, no_bake=('Glow', 'Hoard', 'Lining'))


def heart(n=56, m=22):
    """A blown-up heart, about two units tall: full in front, with a dent only at the top."""
    t = tau*np.arange(n)/n
    line = np.c_[16*np.sin(t)**3, 13*np.cos(t)-5*np.cos(2*t)-2*np.cos(3*t)-np.cos(4*t)]/16.
    for _ in range(3):
        line = .5*line+.25*(np.roll(line, 1, 0)+np.roll(line, -1, 0))
    mid = np.array([0, -.06])

    def skin(u, v):
        a = pi*v
        p = mid+(line[int(round(u*n)) % n]-mid)*max(1e-3, sin(a))**.80*1.08
        return (p[0], p[1]+.06, .60*cos(a))
    return grid('Crystal', skin, n, m, two('#c4106a', '#ff8ac8', -.9, .8), close_u=True)


def briar(path, r, seed=0, gap=.42, size=.26):
    """A fat vine with fat thorns."""
    q = random.Random(seed)
    p = smooth_path(path, max(12, len(path)*4))
    lo, hi = '#5a2a86', '#9a4ac8'
    o = sausage('Bark', p, r, lambda v: mix(lo, hi, .5+.5*np.sin(v[:, 1]*2.3+v[:, 0]*1.7)), 10)
    along = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]
    _, t, a, b = frames(p, False)
    for i in range(int(along[-1]/gap)):
        k = min(len(p)-1, int(np.searchsorted(along, (i+.5)*gap))); w = q.uniform(0, tau)
        d = a[k]*cos(w)+b[k]*sin(w)
        s = size*q.uniform(.8, 1.15)
        root = p[k]+d*r*.7
        o += sausage('Bark', [root, root+d*s*.55+t[k]*s*.10, root+d*s+t[k]*s*.30], [r*.62, r*.38, .012], lambda v, root=root, s=s: mix(hi, '#ff9ae0', ease(.2*s, .9*s, np.linalg.norm(v-root, axis=1))), 7)
    return o


def rosebud(r, tone='#ff4fa8', deep='#a01468'):
    """A fat rose: round petals wrapped around each other. Faces up."""
    o = ball('Petal', r*.42, r*.46, r*.42, deep, 14, 9).move(0, r*.30, 0)
    for k, (n, d, lean, s) in enumerate(((3, .26, .22, .52), (5, .52, .62, .60))):
        for i in range(n):
            o += ball('Petal', r*s, r*s*.86, r*.17, lambda v, s=s: mix(deep, tone, ease(-r*s*.6, r*s*.7, v[:, 1])), 12, 8).move(0, r*.42, 0).turn(x=lean).move(0, 0, r*d).turn(y=tau*(i+.5*k)/n)
    return o


def spar(h, r, tone, seed=0):
    """A crystal like a boiled sweet: six soft sides and a blunt point."""
    o = lathe('Crystal', [(r*.86, 0), (r*1.0, h*.50), (r*.96, h*.70), (r*.50, h*.92), (0, h)], lambda v: mix('#5a1a9a', tone, ease(0, h*.8, v[:, 1])), 6, start=seed)
    return o


def thorn_vault():
    r = Room('ThornVault')
    q = random.Random(31)
    for b in range(12):
        ang = (b+.5)*tau/12
        cx, cz = 7.75*sin(ang), -7.75*cos(ang)
        turns, lift, a0 = q.uniform(1.1, 1.7), q.uniform(4.2, 5.2), q.uniform(0, tau)
        path = [(.62*cos(a0+turns*tau*t)+cx, lift*t, .62*sin(a0+turns*tau*t)+cz) for t in np.linspace(0, 1, 9)]
        with coarse(.85):
            r.put(briar(path, .13, b, .60, .30).move(*CENTRE))
        if b % 2:
            a = b*tau/12; y = q.uniform(4.3, 4.9)
            path = [(7.2*sin(a+d), y-1.2*(1-(d/.26)**2), -7.2*cos(a+d)) for d in (-.26, -.13, 0, .13, .26)]
            with coarse(.8):
                r.put(briar(path, .11, b+20, .55, .26).move(*CENTRE))
    # A thorn gate leaning over the way out.
    for side in (-1, 1):
        for k in range(2):
            path = [(side*(2.45+.30*k), 0, -.9-.35*k), (side*(2.75+.1*k), 1.2, -1.1-.3*k), (side*(2.55-.1*k), 2.6, -1.25-.3*k), (side*(1.50-.25*k), 3.80+.20*k, -1.4-.2*k), (side*(.10-.1*k), 4.10+.30*k, -1.45), (side*(-.85+.15*k), 3.80+.20*k, -1.45)]
            r.put(briar(path, .20-.04*k, 5*k+side+3, .50, .34))
        for t, y, x in [(0, 3.95, .55), (1, 3.40, 1.80), (2, 2.35, 2.62), (3, 1.15, 2.75), (4, .50, 2.50)]:
            r.put(rosebud(.27-.02*(t % 2)).turn(x=1.15, y=side*-.35).move(side*x, y, -1.05))
            for k in range(2):
                r.put(fat_leaf('Leaf', .34, .20, .06, two('#1c7a5a', '#5ad48a', 0, .3), .8, 5, 7).turn(x=1.0, y=k*2.6+t).move(side*x, y-.05, -1.12))
    # Crystals push up through the floor.
    n = 0
    for i in range(40):
        a = q.uniform(0, tau); d = q.uniform(4.5, 6.9)
        x, z = d*sin(a), 3.4-d*cos(a)
        if abs(x) < 2.0 or n > 21:
            continue
        n += 1
        for k in range(q.randint(3, 4)):
            h = q.uniform(.45, 1.30)*(1 if k else 1.35); w = q.uniform(0, tau); tilt = q.uniform(.10, .50) if k else .06
            r.put(spar(h, h*.20+.08, ('#d86aff', '#ff6ad0', '#8a7aff')[(i+k) % 3], w).turn(x=tilt).turn(y=w).move(x+.26*sin(w)*(k > 0), -.05, z+.26*cos(w)*(k > 0)))
    # The altar: claws of thorn around a heart.
    for i in range(6):
        path = [(.95, .30, 0), (1.10, .78, 0), (.95, 1.25, 0), (.68, 1.55, 0)]
        r.put(briar(path, .105, i, .42, .20).turn(y=tau*i/6+.22).move(0, 0, 2.42))
    for i in range(8):
        r.put(rosebud(.19+.04*(i % 2)).turn(x=.45).move(0, .46, .86).turn(y=tau*i/8).move(0, 0, 2.42))
    for i in range(20):
        a, d = q.uniform(0, tau), q.uniform(1.8, 5.8)
        r.put(ball('Petal', .11, .020, .075, q.choice(['#ff6ab8', '#d83a94', '#ffa0d4']), 9, 5).turn(y=a*3).move(d*sin(a), .02, 3.4+d*cos(a)))
    r.node('Stone', (0, 1.68, 2.42))
    r.put(heart().size(.50), 'Stone')
    r.put(curve(sun_face(True).size(1.25).move(y=5.02, z=.50)).move(*CENTRE))
    r.write('thorn_vault.glb', reach=.8, samples=32)


if __name__ == '__main__':
    rotunda(); sun_vault(); thorn_vault()
