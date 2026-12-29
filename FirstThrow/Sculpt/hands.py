# The hands of everybody else you can play, and what they throw. The skeleton, the throw and the way a hand is made come from glove.py.
# Every weapon is modelled once, as big as it flies: X right, Y up, Z toward you. In the hand it is small.
# `python3.13 Sculpt/hands.py` makes all of them, or name some: moon bell corn mic yoyo weapons.
import sys
from glove import *
from items import star, cone
import glove

HELD = .150          # so much smaller is a weapon while you hold it
OUT = ART/'heroes'


# --- What they throw ---

def crescent():
    """A fat moon with two sharp ends. It opens to the left."""
    q = np.linspace(-2.18, 2.18, 34)
    path = [(.200*cos(a)-.03, .222*sin(a), 0) for a in q]
    r = [.004+.112*cos(a/2.18*pi/2)**.72 for a in q]
    o = sausage('Glow', path, r, lambda v: mix('#fff7c4', '#9fd0ff', ease(-.10, .20, v[:, 0]+.35*v[:, 1])), 20).size(1, 1, .72)
    for x, y, k in ((.185, .055, .024), (.150, -.085, .031), (.205, -.030, .014)):
        o += ring('Gloss', k, .0085, '#7fa8ee', 18, 7).turn(x=pi/2, y=.45).move(x, y, .066-.012*(x > .18))
    o += star('Glow', .062, '#fff0a0', 5, .5).move(-.075, .015, 0)
    return o


def bell():
    """A herdsman's bell, as heavy as it looks, with a clapper and a red strap."""
    o = turned_('Gilt', [(.215, -.215), (.236, -.200), (.228, -.150), (.196, -.030), (.170, .080), (.128, .150), (.052, .178), (0, .180)], lambda v: mix('#c87a1c', '#ffd45c', ease(-.20, .16, v[:, 1])), 34, 30)
    o += turned_('Void', [(.205, -.212), (.186, -.10), (.12, .08), (0, .10)], '#3a1c10', 26, 12)
    o += ring('Gilt', .222, .020, '#ffe08a', 36, 9).move(0, -.196, 0)+ring('Gilt', .196, .012, '#ffe08a', 32, 8).move(0, -.036, 0)
    o += ball('Gloss', .056, .056, .056, '#7a3a24', 16, 11).move(.02, -.235, 0)
    o += sausage('Cloth', bow_(.082, (0, .165), 0, 14, -.25, pi+.25), .026, '#f0304a', 10)
    for i in range(6):
        a = tau*i/6
        o += ball('Gloss', .024, .024, .014, '#f0304a' if i % 2 else '#fff0d4', 12, 7).turn(y=a).move(.186*sin(a), .010, .186*cos(a))
    return o


def puffed(k=0):
    """One popped corn."""
    dice = np.random.default_rng(5+k)
    spots = [(0, 0, 0, .062)]
    for i in range(6):
        a = i*2.39996; y = 1-2*(i+.5)/6
        spots.append((.058*cos(a)*sqrt(1-y*y), .058*y, .058*sin(a)*sqrt(1-y*y), .040+.016*dice.random()))
    return blob('Snow', spots, lambda v: mix('#ffd45a', '#fffbe8', ease(.030, .086, np.linalg.norm(v, axis=1))), .020, .012, 420)


def bucket():
    """A striped box, full to the brim. It shoots."""
    n = 40
    prof = [(.158, -.250), (.172, -.240), (.212, .070), (.224, .090), (.214, .104), (.196, .096)]
    p = smooth_path([(x, y, 0) for x, y in prof], 26)
    o = lathe('Gloss', [(q[0], q[1]) for q in p], lambda v: np.where((np.floor((np.arctan2(v[:, 0], v[:, 2])/tau+.5)*12) % 2 == 0)[:, None], rgb('#ff3a52'), rgb('#fff6e4')), 72, cap=True)
    o += ring('Gilt', .215, .014, GOLD, 40, 9).move(0, .096, 0)
    for i in range(15):
        a = i*2.39996; k = .036*sqrt(i)*1.32
        o += puffed(i % 5).turn(x=i*1.7, y=i*2.1).move(k*cos(a), .118+.055*(1-(k/.19)**2)+.016*(i % 3), k*sin(a))
    o += star('Gloss', .064, '#ffd23e', 5, .3).turn(x=.13).move(0, -.075, .196)
    return o


def mic():
    """All gold, with a grille you can hear from the last row."""
    o = turned_('Gilt', [(0, -.40), (.044, -.392), (.056, -.36), (.066, -.10), (.088, .02), (.094, .055), (0, .058)], lambda v: mix('#ff9a2c', '#ffd45c', ease(-.40, .05, v[:, 1])), 30, 26)
    o += ring('Gilt', .102, .022, '#ffe9a0', 34, 10).move(0, .060, 0)
    o += ball('Gloss', .128, .136, .128, '#5a3fd0', 30, 18).move(0, .160, 0)
    for i in range(5):
        y = -.072+.036*i
        o += ring('Gilt', sqrt(max(1e-4, .134**2-y*y)), .0082, '#ffd45c', 34, 6).move(0, .160+y*1.04, 0)
    for i in range(6):
        o += ring('Gilt', .134, .0082, '#ffd45c', 34, 6).turn(x=pi/2).size(1, 1.04, 1).turn(y=pi*i/6).move(0, .160, 0)
    o += ball('Glow', .020, .020, .012, '#ff4a7a', 12, 7).move(0, -.04, .074)
    return o


def note():
    """A fat note that flies out of it."""
    o = ball('Glow', .098, .076, .070, '#ffe27a', 22, 14).turn(z=.42).move(-.070, -.130, 0)
    o += sausage('Glow', [(.010, -.115, 0), (.018, .05, 0), (.018, .175, 0)], .022, '#ffc23c', 10)
    o += sausage('Glow', [(.018, .172, 0), (.085, .120, 0), (.118, .040, 0), (.092, -.015, 0)], [.028, .034, .026, .010], '#ff8ac8', 10, 14)
    return o


def yoyo():
    """Two halves with a string between them, and a star on each side."""
    o = Shape()
    for s in (1, -1):
        half = turned_('Gloss', [(0, .018), (.120, .020), (.214, .044), (.232, .086), (.200, .124), (.110, .138), (0, .140)],
                       lambda v: np.where((np.hypot(v[:, 0], v[:, 2]) > .165)[:, None], rgb('#ff4a8a'), np.where((np.hypot(v[:, 0], v[:, 2]) > .128)[:, None], rgb('#fff0d4'), rgb('#36c8f0'))), 44, 30)
        half += star('Glow', .088, '#ffd23e', 5, .3).turn(x=-pi/2).move(0, .140, 0)
        o += half.turn(x=0 if s > 0 else pi)
    o += ring('Cloth', .070, .024, '#fff7e0', 26, 8)
    return o.turn(x=pi/2)


WEAPONS = {'Crescent': crescent, 'Bell': bell, 'Popcorn': puffed, 'Bucket': bucket, 'Mic': mic, 'Note': note, 'Yoyo': yoyo}


# --- The hands ---

def tinted(bones, tip, mid, base, bands=None, bare=0.):
    """The glove in other colours. `bare` leaves the ends of the fingers out of it, `bands` are stripes around the hand."""
    keep = glove.MINT, glove.AQUA, glove.TEAL
    glove.MINT, glove.AQUA, glove.TEAL = tip, mid, base
    o = hand(bones)
    glove.MINT, glove.AQUA, glove.TEAL = keep
    f, v, q, c, s = o.parts[0]
    d = np.min([np.linalg.norm(v-bones['R_%s_3' % n][1], axis=1) for n in FAT], 0)
    if bare:
        skin, edge = bare
        c = mix(skin, c, ease(.038, .041, d))
        c = mix(c, edge, ease(.0365, .0385, d)*(1-ease(.0425, .0445, d)))
    if bands:
        wrist, grip = bones['R_hand']
        way = (bones['R_middle_1'][0]-wrist); way = way/np.linalg.norm(way)
        t = (v-wrist)@way
        for at, wide, tone in bands:
            c = mix(c, tone, ease(at-wide-.0012, at-wide+.0012, t)*(1-ease(at+wide-.0012, at+wide+.0012, t)))
    return Shape([(f, v, q, np.clip(c, 0, 1), s)])


def arm_of(bones, shape):
    elbow, wrist = bones['R_forearm']
    return along(shape, wrist, elbow-wrist)


def tube_sleeve(low, high, seams=None, wide=1., finish='Leather'):
    prof = [(.0330*wide, .024), (.0350*wide, .034)]
    for i in range(7):
        y = .042+.040*i; r = (.0400+.0034*i)*wide
        prof += [(r*.95, y), (r*1.05, y+.012), (r*1.05, y+.026), (r*.95, y+.037)]
    def tone(v):
        c = mix(low, high, ease(.040, .052, np.hypot(v[:, 0], v[:, 2])-.09*np.clip(v[:, 1]-.05, 0, 1)))
        if seams is not None:
            c = np.where(((np.floor((v[:, 1]-.024)/.020) % 2) == 0)[:, None], c, rgb(seams))
        return c
    return lathe(finish, [(p[0], p[1]) for p in smooth_path([(x, y, 0) for x, y in prof], 110)], tone, 40, cap=False)


def fur(rows, r, long, y, low, high, n=15, lean=.95, seed=0):
    """Tufts around the wrist, one row over the other."""
    dice = np.random.default_rng(seed); o = Shape()
    for j in range(rows):
        for i in range(n):
            a = tau*(i+.5*(j % 2))/n
            k = long*(.82+.36*dice.random())
            t = cone('Leather', .0115, k, two(low, high, 0, k), .2, 9).turn(z=-lean+.22*j+.12*dice.normal()).move(r, 0, 0).turn(y=a)
            o += t.move(0, y+.010*j, 0)
    return o


def on_hand(bones, shape, at='R_index_1', lift=(.016, -.0245, .012)):
    """On the back of the hand, facing you."""
    p = (bones['R_hand'][0]+bones[at][0])/2
    return shape.map(lambda v: np.c_[v[:, 0], -v[:, 2], v[:, 1]]).move(*(p+np.array(lift)))


def held(shape, size=HELD, at=(0, 0, 0), turn=(0, 0, 0)):
    """A weapon in the fingers, in the finishes of the hand."""
    o = shape.turn(x=turn[0], y=turn[1], z=turn[2]).size(size).move(*at)
    swap = {'Glow': 'Amber', 'Gilt': 'Brass', 'Gloss': 'Brass', 'Cloth': 'Leather', 'Snow': 'Leather', 'Void': 'Leather'}
    o = Shape([(swap.get(f, f), v, q, c, s) for f, v, q, c, s in o.parts])
    return o.map(lambda v: np.c_[v[:, 0], -v[:, 2], v[:, 1]])


def moon_hand(b):
    sleeve = tube_sleeve('#2a2f9a', '#7f8cf4')+ring('Brass', .0385, .0080, '#cfe2ff', 44, 10).move(0, .031, 0)
    sleeve += ring('Leather', .0370, .0180, '#e9f0ff', 40, 14).move(0, .010, 0)
    for i in range(9):
        a = tau*i/9
        sleeve += ball('Leather', .0135, .0125, .0135, '#ffffff' if i % 2 else '#dbe6ff', 14, 9).move(.0405*cos(a), .010, .0405*sin(a))
    button = ball('Brass', .0150, .0150, .0060, '#8fb2ff', 26, 10)+star('Amber', .0105, '#fff4b0', 5, .4).move(0, 0, .0052)
    return dict(hand=tinted(b, '#dfe9ff', '#6f86f2', '#2b2f9e'), sleeve=sleeve, button=on_hand(b, button), dial=held(crescent(), .170, (.004, .004, 0), (0, 0, .35)))


def bell_hand(b):
    sleeve = tube_sleeve('#7a2030', '#f0506a', '#fff0d4', .96)+fur(4, .030, .030, .002, '#6a3a1e', '#e8b06a', 16)
    for i in range(5):
        a = -2.2+.62*i
        sleeve += ball('Brass', .0085, .0085, .0085, GOLD, 16, 10).move(.049*cos(a), .044, .049*sin(a))
    button = ball('Brass', .0145, .0145, .0060, '#f0304a', 24, 10)+ring('Brass', .0145, .0030, '#fff0d4', 30, 8).turn(x=pi/2)+ball('Brass', .0055, .0055, .0040, GOLD, 14, 8).move(0, 0, .0050)
    return dict(hand=tinted(b, '#f6c98c', '#c07a3c', '#7a4220'), sleeve=sleeve, button=on_hand(b, button), dial=held(bell(), .185, (-.004, .000, 0), (.15, 0, -.12)))


def corn_hand(b):
    sleeve = tube_sleeve('#8a1230', '#ff4a5e')+ring('Leather', .0375, .0150, '#ffffff', 44, 12).move(0, .006, 0)
    sleeve += ring('Brass', .0420, .0050, GOLD, 44, 9).move(0, .040, 0)+ring('Brass', .0425, .0050, GOLD, 44, 9).move(0, .056, 0)
    for i in range(3):
        sleeve += ball('Brass', .0072, .0072, .0072, '#ffe08a', 14, 9).move(0, .010, .0520).turn(y=-.75+.75*i+2.6)
    button = ball('Brass', .0125, .0125, .0050, '#ff4a5e', 24, 10)+star('Brass', .0085, '#ffd23e', 5, .4).move(0, 0, .0042)
    return dict(hand=tinted(b, '#ffffff', '#f4f2ff', '#c3bcf0'), sleeve=sleeve, button=on_hand(b, button), dial=held(bucket(), .235, (-.012, .012, .004), (-.35, 0, .10)))


def mic_hand(b):
    sleeve = tube_sleeve('#1a1430', '#5a4a9a')+ring('Leather', .0360, .0130, '#2a2140', 44, 12).move(0, .010, 0)
    for i in range(12):
        a = tau*i/12
        sleeve += ring('Brass', .0072, .0026, GOLD, 16, 7).turn(x=pi/2*(i % 2)).turn(y=-a).move(.0455*cos(a), .036, .0455*sin(a))
    rings = Shape()
    for n in ('index', 'ring'):
        p, q = b['R_%s_1' % n]
        rings += along(ring('Brass', FAT[n]*1.08, .0036, GOLD, 26, 9)+ball('Amber', .0052, .0052, .0052, '#ff4a7a' if n == 'index' else '#5ae0ff', 12, 8).move(0, 0, FAT[n]*1.22), p+(q-p)*.55, q-p)
    button = star('Brass', .0135, '#ff4a8a', 5, .34)
    return dict(hand=tinted(b, '#ffc49a', '#33264e', '#1c1430', None, ('#ffb48a', '#6a58a8')), sleeve=sleeve, button=on_hand(b, button), rings=rings, dial=held(mic(), .215, (-.006, .030, .004), (-.30, 0, .62)))


def yoyo_hand(b):
    sleeve = tube_sleeve('#ff9a3c', '#ffd27a', '#ff5a9a', .98)
    for i in range(16):
        a = tau*i/16
        sleeve += pill('Leather', .0085, .030, '#fff6e0' if i % 2 else '#ffd9ec', 12, 4).move(.0365, -.006, 0).turn(y=a)
    button = star('Brass', .0145, '#ffd23e', 5, .34)
    d = held(yoyo(), .180, (-.004, 0, 0), (0, .55, 0))
    return dict(hand=tinted(b, '#ff9ac4', '#ff6aa4', '#e0407e', ((.016, .0045, '#fff6e0'), (.032, .0030, '#ffd23e'), (.046, .0045, '#fff6e0'))), sleeve=sleeve, button=on_hand(b, button), dial=d)


HANDS = {'moon': moon_hand, 'bell': bell_hand, 'corn': corn_hand, 'mic': mic_hand, 'yoyo': yoyo_hand}


def dress(name):
    arm, bones = skeleton()
    parts = HANDS[name](bones)
    parts['sleeve'] = arm_of(bones, parts['sleeve'])
    skins = {'hand': [], 'sleeve': ['R_forearm'], 'button': ['R_hand'], 'rings': ['R_index_1', 'R_ring_1'], 'dial': None}
    pack(arm, bones, [(k.capitalize(), parts[k], skins[k]) for k in skins if k in parts], str(OUT/('%s.glb' % name)))


def weapons():
    r = Room('weapons')
    for name, make_ in WEAPONS.items():
        r.put(make_(), r.node(name))
    r.write("heroes/weapons.glb")


if __name__ == '__main__':
    OUT.mkdir(exist_ok=True)
    for name in sys.argv[1:] or [*HANDS, 'weapons']:
        weapons() if name == 'weapons' else dress(name)
