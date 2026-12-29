# MDMA, six stamps. They are pressed tablets with a picture on them, and every picture is invented here.
# Each fits into a ball of .27 like everything else you can pick up. The capsules for the other pills are in treasures.py.
from toy import *
from items import star


def outline(points, n=96, soft=3):
    """A closed, soft line through some corners, with evenly spaced points."""
    p = np.asarray(points, float)
    d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(np.r_[p, p[:1]], axis=0), axis=1))]
    t = np.linspace(0, d[-1], n, endpoint=False)
    q = np.c_[np.interp(t, d, np.r_[p[:, 0], p[0, 0]]), np.interp(t, d, np.r_[p[:, 1], p[0, 1]])]
    for _ in range(soft):
        q = .5*q+.25*(np.roll(q, 1, 0)+np.roll(q, -1, 0))
    return q


def pressed(line, thick, colour, finish='Gloss', middle=(0, 0), flat=.42, m=14):
    """A tablet: the line, blown up a little, with a flat face and round edges."""
    n = len(line); mid = np.array(middle, float)

    def skin(u, v):
        a = pi*v
        p = mid+(line[int(round(u*n)) % n]-mid)*(sin(a)**flat if 1e-6 < v < 1-1e-6 else 0)
        c = cos(a)
        return p[0], p[1], thick*np.sign(c)*abs(c)**.62
    return grid(finish, skin, n, m, colour, close_u=True)


def round_box(w, h, r, k=7):
    p = []
    for cx, cy, a0 in ((w-r, h-r, 0), (r-w, h-r, pi/2), (r-w, r-h, pi), (w-r, r-h, 3*pi/2)):
        p += [(cx+r*cos(a0+pi/2*i/k), cy+r*sin(a0+pi/2*i/k)) for i in range(k+1)]
    return p


def speck(points, low=.0):
    """Pressed sugar: a few darker dots all over."""
    def tone(v):
        c = np.tile(rgb(points[0]), (len(v), 1))
        k = np.sin(v[:, 0]*181+v[:, 1]*97)*np.sin(v[:, 1]*163-v[:, 2]*131+v[:, 0]*71)
        return mix(points[0], points[1], np.clip((k-.45)*3, 0, 1)*.6)
    return tone


def networker():
    """A square one in a good blue, with a tie. It wants to connect."""
    o = pressed(outline(round_box(.205, .205, .062)), .070, speck(('#2f7de0', '#9cc8ff')))
    o += pressed(outline(round_box(.160, .160, .045)), .012, '#5ea4f6', flat=.12).move(0, 0, .062)
    o += pressed(outline([(-.042, .118), (.042, .118), (.026, .066), (-.026, .066)], 48, 1), .016, '#ffffff', flat=.25, middle=(0, .092)).move(0, 0, .076)
    o += pressed(outline([(-.024, .058), (.024, .058), (.052, -.070), (0, -.128), (-.052, -.070)], 60, 1), .016, '#ffffff', flat=.25, middle=(0, -.03)).move(0, 0, .076)
    for i in range(3):
        o += sausage('Gloss', [(-.030-.004*i, .020-.042*i, .093), (.034+.004*i, .040-.042*i, .093)], .0055, '#2f7de0', 6)
    return o


def volt():
    """Silver, with corners, and a red bolt. The battery is full."""
    six = [(.225*cos(pi/6+pi/3*i), .225*sin(pi/6+pi/3*i)) for i in range(6)]
    o = pressed(outline(six, 96, 5), .068, speck(('#cfd6e4', '#ffffff')))
    o += pressed(outline([(.8*x, .8*y) for x, y in six], 96, 5), .012, '#eef2fa', flat=.12).move(0, 0, .060)
    bolt = [(.030, .150), (-.082, -.010), (-.014, -.010), (-.034, -.150), (.082, .026), (.012, .026)]
    return o+pressed(outline(bolt, 90, 1), .020, '#ff2e4a', 'Glow', flat=.20, middle=(0, 0)).move(0, 0, .072)


def love():
    t = tau*np.arange(72)/72
    line = np.c_[16*np.sin(t)**3, 13*np.cos(t)-5*np.cos(2*t)-2*np.cos(3*t)-np.cos(4*t)]/16.
    big = outline(line*.225+(0, .015), 96, 2)
    o = pressed(big, .070, speck(('#ff6aa8', '#ffd0e4')), middle=(0, -.01))
    return o+pressed(outline(line*.120+(0, .012), 72, 2), .020, '#ff2468', 'Glow', middle=(0, 0), flat=.35).move(0, 0, .070)


def ghost():
    top = [(.165*cos(a), .055+.165*sin(a)) for a in np.linspace(0, pi, 15)]
    hem = [(-.165, -.165), (-.110, -.205), (-.055, -.160), (0, -.205), (.055, -.160), (.110, -.205), (.165, -.165)]
    o = pressed(outline(top+hem, 110, 2), .070, speck(('#f2f0ff', '#c8c0f4')), middle=(0, 0))
    for s in (-1, 1):
        o += ball('Gloss', .030, .046, .016, '#3a2a7a', 16, 10).move(.058*s, .055, .072)
        o += ball('Gloss', .026, .015, .010, '#ff9ac8', 12, 7).move(.098*s, .004, .068)
    return o+ball('Gloss', .022, .030, .014, '#3a2a7a', 14, 9).move(0, -.020, .074)


def crown():
    line = [(-.205, -.120), (.205, -.120), (.225, .120), (.110, .020), (0, .185), (-.110, .020), (-.225, .120)]
    o = pressed(outline(line, 110, 2), .070, speck(('#ffc22e', '#fff0a0')), middle=(0, -.03))
    o += sausage('Gloss', [(-.170, -.080, .070), (.170, -.080, .070)], .020, '#ff8a2a', 10)
    for x, y, c in ((-.205, .105, '#ff4a6a'), (0, .160, '#4ad0ff'), (.205, .105, '#6af08a')):
        o += ball('Glow', .030, .030, .024, c, 14, 9).move(x, y, .046)
    for x, c in ((-.10, '#ff4a6a'), (0, '#ffffff'), (.10, '#4ad0ff')):
        o += ball('Glow', .017, .017, .012, c, 10, 7).move(x, -.080, .090)
    return o


def diamond():
    line = [(-.120, .150), (.120, .150), (.215, .045), (0, -.205), (-.215, .045)]
    o = pressed(outline(line, 110, 1), .068, speck(('#3ad8f4', '#c4fbff')), middle=(0, 0))
    for a, b in (((-.200, .045), (.200, .045)), ((-.085, .045), (0, -.170)), ((.085, .045), (0, -.170)), ((-.110, .135), (-.085, .045)), ((.110, .135), (.085, .045)), ((-.085, .045), (0, .138)), ((.085, .045), (0, .138))):
        o += sausage('Gloss', [(*a, .066), (*b, .066)], .0085, '#e8ffff', 7)
    return o+star('Glow', .040, '#ffffff', 4, .4, .35).move(-.115, .085, .080)


STAMPS = {'Networker': networker, 'Volt': volt, 'Love': love, 'Ghost': ghost, 'Crown': crown, 'Diamond': diamond}

if __name__ == '__main__':
    r = Room('pills')
    for name, make_ in STAMPS.items():
        r.put(make_(), r.node(name))
    r.write('pills.glb')
