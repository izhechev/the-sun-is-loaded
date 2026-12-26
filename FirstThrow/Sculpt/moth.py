# The fire moth. Its wings are paper that never stops burning: torn along the edge, charred, and glowing where the fire eats on.
# evil_face.gd adds the lids and the mouth, so the front of the head stays a plain ellipsoid.
import sys
from kit import *
from clay import *

DRAFT = '--draft' in sys.argv
STEP = .012 if DRAFT else .0062
rng = np.random.default_rng(7)


def soft(a, b, x):
    k = np.clip((x-a)/(b-a), 0, 1)
    return k*k*(3-2*k)


# ---------------------------------------------------------------- wings

PX = 420          # pixels per metre for the flat drawing of a wing
CORNER = np.array([-.12, -.78])
SHEET = (int(1.95*PX), int(1.45*PX))

FORE = [(-.02, .09), (.18, .20), (.45, .30), (.80, .38), (1.15, .455), (1.42, .50), (1.60, .49), (1.70, .40), (1.655, .28), (1.60, .14), (1.565, 0), (1.51, -.14), (1.41, -.27), (1.24, -.37), (1.02, -.42), (.76, -.40), (.48, -.31), (.22, -.18), (-.02, -.09)]
HIND = [(-.02, .08), (.25, .22), (.60, .36), (.95, .42), (1.25, .38), (1.46, .25), (1.56, .06), (1.54, -.12), (1.60, -.28), (1.70, -.46), (1.76, -.66), (1.62, -.55), (1.44, -.42), (1.22, -.42), (.92, -.44), (.62, -.38), (.30, -.22), (-.02, -.08)]
VEINS = {
    'fore': [[(0, .06), (.45, .24), (.95, .36), (1.50, .47)], [(0, .05), (.45, .18), (.95, .26), (1.64, .38)], [(0, .03), (.42, .11), (.86, .15), (1.24, .19), (1.62, .22)], [(.42, .11), (.90, .02), (1.60, .04)], [(0, 0), (.42, .02), (.80, -.06), (1.50, -.13)],
             [(.42, .02), (.78, -.16), (1.32, -.30)], [(0, -.03), (.40, -.09), (.74, -.25), (1.10, -.40)], [(0, -.05), (.34, -.16), (.70, -.38)], [(.86, .15), (.90, .02), (.80, -.06)]],
    'hind': [[(0, .05), (.40, .23), (.80, .36), (1.10, .40)], [(0, .04), (.42, .16), (.90, .24), (1.42, .27)], [(0, .02), (.42, .07), (.90, .10), (1.54, .02)], [(.42, .07), (.85, -.04), (1.35, -.14), (1.72, -.58)], [(0, -.02), (.40, -.06), (.80, -.18), (1.35, -.38)], [(0, -.04), (.36, -.14), (.90, -.42)], [(.90, .10), (.85, -.04), (.80, -.18)]]}
SPOT = {'fore': (1.12, .055, .265), 'hind': (1.06, .06, .25)}


def drawing(kind):
    """The outline with everything the fire has eaten, as distances: to the edge, and to the nearest vein."""
    dice = np.random.default_rng(5 if kind == 'fore' else 9)
    px = lambda p: np.round((np.asarray(p, float)-CORNER)*PX*16).astype(np.int32)
    line = catmull(FORE if kind == 'fore' else HIND, 160)
    m = np.zeros((SHEET[1], SHEET[0]), np.uint8)
    cv2.fillPoly(m, [px(line)], 255, cv2.LINE_AA, 4)
    outer = [p for p in line if p[0] > .95 and (p[1] < .40 or kind == 'hind')]
    # Tears that run in along the veins, bites, and holes with crisp edges.
    for k in np.linspace(4, len(outer)-5, 9 if kind == 'fore' else 8).astype(int):
        p = np.array(outer[k]); q = np.array(outer[min(k+1, len(outer)-1)])-np.array(outer[k-1]); q /= np.linalg.norm(q)
        into = np.array([-q[1], q[0]]); into = into if into[0] < 0 or abs(into[0]) < .2 else -into
        if np.dot(into, np.array([.75, 0])-p) < 0:
            into = -into
        long, wide = dice.uniform(.05, .21), dice.uniform(.022, .060)
        pts = [p-into*.05-q*wide*1.3]
        for t in (.25, .55, .8):
            pts.append(p+into*long*t-q*wide*(1-t)*dice.uniform(.6, 1.2)+q*dice.uniform(-.012, .012))
        pts.append(p+into*long+q*dice.uniform(-.02, .02))
        for t in (.8, .5, .2):
            pts.append(p+into*long*t+q*wide*(1-t)*dice.uniform(.6, 1.2)+q*dice.uniform(-.012, .012))
        pts.append(p-into*.05+q*wide*1.3)
        cv2.fillPoly(m, [px(pts)], 0, cv2.LINE_AA, 4)
    for x, y, r in (((1.40, .30, .045), (1.45, -.03, .030), (.98, -.29, .040), (.72, -.25, .022), (1.27, -.24, .026)) if kind == 'fore' else ((1.38, .10, .038), (.86, -.30, .036), (1.22, -.28, .024))):
        a = np.linspace(0, tau, 22)[:-1]
        cv2.fillPoly(m, [px(np.c_[x+r*np.cos(a)*(1+.35*np.sin(a*3+x*9)+dice.uniform(-.14, .14, 21))*1.25, y+r*np.sin(a)*(1+.3*np.sin(a*2+y*31)+dice.uniform(-.14, .14, 21))])], 0, cv2.LINE_AA, 4)
    m = cv2.GaussianBlur(m, (0, 0), 1.2)
    inside = (m > 127).astype(np.uint8)
    edge = (cv2.distanceTransform(1-inside, cv2.DIST_L2, 5)-cv2.distanceTransform(inside, cv2.DIST_L2, 5))/PX
    edge = cv2.GaussianBlur(edge.astype(np.float32), (0, 0), 1.5)
    ink = np.full((SHEET[1], SHEET[0]), 255, np.uint8)
    for v in VEINS[kind]:
        cv2.polylines(ink, [px(catmull(v, 40))], False, 0, 1, cv2.LINE_8, 4)
    vein = cv2.distanceTransform(ink, cv2.DIST_L2, 5)/PX
    return edge, cv2.GaussianBlur(vein.astype(np.float32), (0, 0), 1.0)


def catmull(points, n):
    q = smooth_path([(x, y, 0) for x, y in points], n)
    return q[:, :2]


def read(image, x, y):
    u = (np.asarray(x, np.float32)-CORNER[0])*PX; v = (np.asarray(y, np.float32)-CORNER[1])*PX
    s = u.shape
    # OpenCV wants maps with fewer than 32768 columns.
    u, v = (np.resize(k, (-(-k.size//4096), 4096)).astype(np.float32) for k in (u, v))
    return cv2.remap(image, u, v, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE).ravel()[:int(np.prod(s))].reshape(s)


def bow(x, y):
    """The sheet curls: down along the back edge, and in waves where it has burnt."""
    return .05*x-.16*(y/.5)**2*soft(.1, .9, x)+.030*np.sin(x*7.5+y*5)*soft(.7, 1.5, x)-.035*x*x


def wing(kind, passes):
    edge, vein = drawing(kind)
    c = Clay((-.10, -.76, -.36), (1.80, .60, .16), STEP)
    x, y = np.meshgrid(c.low[0]+np.arange(c.size[0])*STEP, c.low[1]+np.arange(c.size[1])*STEP, indexing='ij')
    e, v = read(edge, x, y), read(vein, x, y)
    size = .012*(1-.5*soft(.2, 1.6, x))+.006
    thick = .009+size*np.exp(-(v/(.016-.005*x/1.7))**2)*1.25
    z0 = bow(x, y)
    def solid(X, Y, Z):
        return np.maximum(np.abs(Z-z0[:, :, None])-thick[:, :, None], e[:, :, None]*.9)
    c.field(solid)
    # A joint of muscle at the root.
    c.rope([(-.04, 0, -.0), (.10, .02, .0), (.30, .05, .01)], [.075, .060, .018], k=.05, n=8)
    h = c.hide()
    h = h.pick(h.normal()[h.f].mean(1)[:, 2] > -.15).biggest()
    h.smooth(1)
    fine = h
    for _ in range(passes):
        fine.split()
    p = fine.v
    x, y = p[:, 0], p[:, 1]
    e, v = read(edge, x, y), read(vein, x, y)
    a = np.arctan2(y, x+.25)
    r = np.hypot(x+.25, y)
    grain = noise(np.c_[a*9., r*1.1, x*0], .06, 3, .6, 3)
    rows = np.sin(r*150+3*noise(np.c_[a*6, r*2, x*0], .3, 2, .5, 4))
    curl = noise(np.c_[x, y, y*0], .10, 3, .55, 5)
    burnt = soft(.16, .0, -e)*soft(.35, .75, x)
    fine.push(.0035*grain+.0010*rows*(1-burnt)+.012*curl*burnt+.004*ridges(np.c_[x, y, x*0], .05, 3, .6, 6)*burnt)
    tall = fine.height(8)
    # Orange at the root, wine red, then black. The two big spots stare back at you.
    t = np.clip((x-.05)/1.5+.10*curl, 0, 1)
    c = mix('#ff8a1c', '#c02a16', soft(.10, .42, t))
    c = c+(mix('#5a1020', '#2a0a18', soft(.6, 1., t))-c)*soft(.34, .72, t)[:, None]
    c = c*(1+.35*grain)[:, None]
    sx, sy, sr = SPOT[kind]
    d = np.hypot((x-sx)/1.12, y-sy)/sr+.03*curl
    ring_ = [(1.04, '#12060c'), (.86, '#e2481a'), (.72, '#ffb52e'), (.34, '#ffdf7a')]
    for k, tone in ring_:
        c = c+(rgb(tone)-c)*(1-soft(k-.035, k+.035, d))[:, None]
    # The spot has a pupil too: a blade.
    blade = np.abs(x-sx)/(.046*np.sqrt(np.clip(1-((y-sy)/(sr*.74))**2, 0, 1))+1e-6)
    c = c+(rgb('#08030a')-c)*(soft(1.12, .90, blade)*(d < .80))[:, None]
    for i in range(7):
        q = np.array([1.50-.05*(i-3)**2*.35, -.24+.105*i]) if kind == 'fore' else np.array([1.40-.03*(i-3)**2, -.26+.085*i])
        c = c+(rgb('#ffdc8a')-c)*(1-soft(.014, .021, np.hypot(x-q[0], y-q[1])))[:, None]
    ink = np.exp(-(v/(.0135-.004*x/1.7))**4)*soft(.80, 1.02, d)
    c = c*(1-.90*ink)[:, None]
    # Char, ash and the burning line.
    c = c+(rgb('#0c0708')-c)*(burnt**1.3*.95)[:, None]
    c = c+(rgb('#8a8088')-c)*(soft(.0010, .0035, tall)*burnt*.55)[:, None]
    live = soft(-.22, .30, noise(np.c_[x, y, x*0], .17, 2, .5, 11))
    fire = np.clip(1.15*np.exp(-((-e-.003)/(.0045+.0055*live))**2)*soft(.30, .62, x)*(.15+.85*live), 0, 1)
    fire = np.maximum(fire, .85*soft(.25, .55, ridges(np.c_[x, y, x*0], .11, 2, .5, 8)-.30)*burnt*soft(.10, .02, -e))
    fire = np.maximum(fire, .62*np.exp(-(v/.0045)**2)*np.exp(-np.maximum(x-.1, 0)/.55))
    fire = np.maximum(fire, .10*soft(.95, .80, d)*soft(.55, .64, d))
    fine.tone = np.clip(c, 0, 1)
    fine.extra = {'fire': fire, 'open': np.clip(1-.35*soft(0, .003, -tall)-.25*np.exp(-(np.abs(v-.022)/.012)**2), 0, 1)}
    fine.extra['shut'] = fine.extra['open']
    return fine, lighten(h if not passes else fine, 1500 if kind == 'fore' else 1300, 5.)


# ---------------------------------------------------------------- body

def tuft(at, way, length, r, droop=.35, n=8):
    """A clump of hair: a curved cone."""
    at, way = np.array(at, float), np.array(way, float); way /= np.linalg.norm(way)
    t = np.linspace(0, 1, n)
    p = at+np.outer(t*length, way)+np.outer(t*t*length*droop, [0, -1., 0])
    return p, r*(1-t)**.75+.003


def head():
    h = Clay((-.62, -.20, -.36), (.62, .78, .62), STEP)
    h.egg((0, .27, .12), (.48, .374, .375))
    # Armour over the eyes, a crest along the middle and hollow cheeks.
    for s in (-1, 1):
        h.egg((s*.245, .455, .345), (.215, .060, .135), turned(z=s*.42, x=.35), k=.05)
        h.egg((s*.40, .36, .22), (.10, .22, .20), turned(z=-s*.25), k=.08)
        h.egg((s*.213, .275, .44), (.172, .186, .15), k=.03, op=CUT)
        h.rope([(s*.06, .20, .505), (s*.14, .125, .475), (s*.30, .115, .400), (s*.40, .17, .30)], [.010, .022, .026, .015], k=.035, n=14)
        h.rope([(s*.11, .56, .30), (s*.16, .66, .16), (s*.15, .68, -.02)], [.040, .035, .02], k=.05, n=10)
    h.rope([(0, .40, .485), (0, .52, .42), (0, .63, .26), (0, .66, .04), (0, .60, -.14)], [.018, .036, .046, .046, .03], k=.045, n=16)
    for i, (y, z) in enumerate(((.545, .405), (.625, .30), (.675, .17), (.69, .03))):
        h.rope([(0, y, z), (0, y+.055, z+.03), (0, y+.10+.02*i, z+.0)], [.030, .020, .003], k=.02, n=6)
    # Furrows over the brow.
    for s in (-1, 1):
        for i in range(3):
            h.rope([(s*(.05+.03*i), .47+.035*i, .47-.02*i), (s*(.16+.03*i), .545+.03*i, .40-.03*i), (s*(.30+.02*i), .585+.02*i, .27-.03*i)], [.004, .009, .004], k=.018, n=10, op=CUT)
    return h


def ruff():
    """The collar: four rows of clumps, longest at the bottom."""
    c = Clay((-.72, -.62, -.42), (.72, .26, .58), STEP)
    c.egg((0, -.08, .02), (.33, .20, .25))
    rows = ((-.30, .24, .17, .34, .046, 15, -1.5), (-.23, .31, .22, .34, .045, 19, -1.0), (-.16, .36, .26, .31, .044, 21, -.70), (-.09, .39, .29, .27, .042, 23, -.42), (-.03, .40, .30, .20, .038, 21, -.20))
    tips = []
    for y, rx, rz, long, r, n, down in rows:
        for i in range(n):
            a = (i/(n-1)-.5)*4.1+rng.uniform(-.08, .08)
            p = np.array([rx*sin(a)*.80, y, rz*cos(a)*.80])
            way = np.array([sin(a), down, cos(a)*.85])
            path, rad = tuft(p, way+np.array([rng.uniform(-.22, .22), rng.uniform(-.18, .18), 0]), long*rng.uniform(.72, 1.22), r*rng.uniform(.80, 1.15), rng.uniform(.30, .75))
            c.rope(path, rad, k=.012); tips.append((path, rad))
    return c, tips


def tail(passes):
    """Seven plates that slide over each other, with embers in the gaps, and a sting."""
    c = Clay((-.40, -1.02, -.40), (.40, .24, .42), STEP)
    c.egg((0, -.23, .0), (.25, .50, .22))
    ys = [.14, -.02, -.17, -.31, -.44, -.56, -.67]
    for i, y in enumerate(ys):
        w = .325*sqrt(max(.03, 1-((y+.18)/.62)**2))
        s = Clay((-.40, -1.02, -.40), (.40, .24, .42), STEP).egg((0, y-.02, .0), (w, .125, w*.90))
        s.field(lambda X, Y, Z, y=y: (y-.085+.020*np.cos(np.arctan2(X, Z)*7))-Y, k=.012, op=KEEP)
        c.join(s, .006)
        for a in np.linspace(-1.9, 1.9, 6):
            c.rope([(w*sin(a)*.96, y-.05, w*.9*cos(a)*.96), (w*sin(a)*1.07, y-.105, w*.9*cos(a)*1.07)], [.022, .004], k=.012)
    c.rope([(0, -.72, .0), (0, -.82, .035), (0, -.92, .10), (0, -.98, .185)], [.060, .040, .022, .003], k=.03, n=12)
    h = c.hide(); h.smooth(1)
    for _ in range(passes):
        h.split()
    v = h.v
    up = v[:, 1]
    gap = np.min([np.abs(up-(y-.095+.020*np.cos(np.arctan2(v[:, 0], v[:, 2])*7))) for y in ys[:-1]], 0)
    h.push(.004*ridges(v*np.array([1, .35, 1]), .05, 3, .5, 31)+.003*noise(v, .03, 2, .5, 32))
    tall, wide = h.height(10), h.height(40)
    c = mix('#22101a', '#4a1a2a', .5+.5*noise(v, .22, 3, .5, 33))
    c = c+(rgb('#b0522a')-c)*(np.clip(wide/.020, 0, 1)*.55)[:, None]
    c = c+(rgb('#e8a060')-c)*(np.clip(tall/.004, 0, 1)*.35)[:, None]
    c = c*(1-.8*np.clip(-wide/.014, 0, 1))[:, None]
    fire = np.clip(-wide/.013, 0, 1)*np.exp(-(gap/.022)**2)
    sting = soft(-.80, -.95, up)
    c = c+(mix('#2a1012', '#ffd070', sting)-c)*soft(-.74, -.80, up)[:, None]
    h.tone = np.clip(c, 0, 1); h.extra = {'fire': np.clip(1.2*fire+.75*sting, 0, 1)}
    return h, lighten(h, 2600)


def leg(k, passes):
    """Thigh, shin and a hooked foot, with thorns. k is 0 for the raised front pair."""
    path = {0: [(0, 0, 0), (.20, -.02, .16), (.27, .04, .22), (.22, -.16, .36), (.20, -.26, .42), (.13, -.33, .43)],
            1: [(0, 0, 0), (.24, -.05, .08), (.33, -.03, .12), (.36, -.27, .20), (.35, -.38, .24), (.28, -.45, .25)],
            2: [(0, 0, 0), (.22, -.12, .0), (.29, -.13, .02), (.27, -.37, .06), (.25, -.47, .09), (.18, -.53, .10)]}[k]
    rad = [.040, .048, .034, .026, .018, .004]
    c = Clay((-.10, -.64, -.12), (.46, .16, .56), STEP*.8)
    c.rope(path, rad, n=26)
    p = smooth_path(path, 26)
    for i in range(12, 23, 2):
        w = np.array([.8, -.2, .5*(-1)**i])
        c.rope([p[i], p[i]+w/np.linalg.norm(w)*.052+np.array([0, -.02, 0])], [.014, .002], k=.008)
    c.rope([path[4], (path[4][0]+.05, path[4][1]-.06, path[4][2]+.03)], [.014, .002], k=.01)
    c.egg(path[2], .044, k=.02)
    h = c.hide(); h.smooth(1)
    for _ in range(passes):
        h.split()
    v = h.v
    h.push(.003*ridges(v, .04, 3, .5, 41))
    tall = h.height(8)
    c = mix('#1a0d14', '#3c1826', .5+.6*noise(v, .10, 2, .5, 42))
    c = c+(rgb('#c06a3a')-c)*(np.clip(tall/.004, 0, 1)*.45)[:, None]
    h.tone = c*(1-.6*np.clip(-tall/.004, 0, 1))[:, None]; h.extra = {'fire': np.zeros(len(v))}
    return h, lighten(h, 620)


def feeler(passes):
    """A comb, like the ones real moths smell with."""
    stem = smooth_path([(0, 0, 0), (.07, .16, .05), (.18, .33, .06), (.33, .45, .02), (.47, .47, -.06)], 24)
    fine, light = [], []
    def add_(path, r, sides, rows):
        fine.append(swept(path, r, 12)); light.append(swept(path, r, sides))
    add_(stem, np.linspace(.024, .007, 25), 6, 25)
    _, t, a, b = frames(stem, False)
    for i in range(3, 25):
        k = sin(pi*min(1., (i-1)/25))**.7
        for s in (-1, 1):
            side = np.array([-t[i][1], t[i][0], 0]); side /= np.linalg.norm(side)
            q = stem[i]+np.outer(np.linspace(0, 1, 5), side*s*.135*k)+np.outer(np.linspace(0, 1, 5)**2, t[i]*.075*k+np.array([0, 0, .02]))
            add_(q, np.linspace(.0085, .0025, 5), 4, 5)
    fine, light = whole(fine), whole(light)
    r = np.linalg.norm(fine.v, axis=1)
    fine.tone = mix('#2a1018', '#e8762a', soft(.25, .72, r)); fine.extra = {'fire': .25*soft(.5, .75, r)}
    return fine, light


def whole(parts):
    out = parts[0]
    for q in parts[1:]:
        out = out+q
    return out


def finish_head(h, passes):
    for _ in range(passes):
        h.split()
    v = h.v
    mouth = np.sqrt((v[:, 0]/.27)**2+((v[:, 1]-.085)/.13)**2)
    calm = soft(.85, 1.35, mouth)*np.where(v[:, 2] > .2, 1, 1)
    f1, f2, name, _ = cells(warp(v, .02, .1, 21), .070, 22, .9)
    scale_ = soft(0, .012, f2-f1)
    h.push(calm*(.0055*scale_*(.6+.8*name)-.003+.004*noise(v, .05, 2, .5, 23)))
    tall, wide = h.height(8), h.height(36)
    c = mix('#2c0f1c', '#5a1c30', .5+.5*noise(v, .25, 3, .5, 24)+.25*(name-.5))
    c = c+(rgb('#c25a34')-c)*(np.clip(wide/.018, 0, 1)*.55)[:, None]
    c = c+(rgb('#f0b080')-c)*(np.clip(tall/.0045, 0, 1)*.30)[:, None]
    c = c*(1-.75*np.clip(-wide/.016, 0, 1))[:, None]
    # Dark around the eyes and the mouth.
    for s in (-1, 1):
        d = np.sqrt(((v[:, 0]-s*.213)/.20)**2+((v[:, 1]-.275)/.215)**2)
        c = c*(1-.70*soft(1.25, .80, d)*(v[:, 2] > .15))[:, None]
    c = c+(rgb('#1c0710')-c)*(.75*soft(1.5, .7, mouth)*(v[:, 2] > .2))[:, None]
    h.tone = np.clip(c, 0, 1); h.extra = {'fire': np.zeros(len(v))}
    return h


def warp(p, amount, size, seed):
    return p+amount*np.stack([noise(p, size, 2, .5, seed+i*7) for i in range(3)], 1)


def finish_ruff(h, tips, passes):
    for _ in range(passes):
        h.split()
    v = h.v
    far, along = lines(v, [p for p, _ in tips], [r for _, r in tips])
    t = np.clip((along % 8)/7., 0, 1)
    who = np.floor(along/8)
    # Strands inside every clump.
    comb = noise(np.c_[v[:, 0]*3.2, v[:, 1]*.6, v[:, 2]*3.2]+who[:, None]*3.1, .05, 3, .6, 51)
    h.push(.0065*comb*soft(.02, .25, t)*(1-.5*t))
    tall, wide = h.height(8), h.height(30)
    c = mix('#4a1a1c', '#d8772c', soft(.10, .62, t+.12*np.sin(who*2.3)))
    c = c+(rgb('#ffe2a4')-c)*soft(.55, .98, t+.10*np.sin(who*1.7))[:, None]
    c = c*(1+.45*comb)[:, None]
    c = c*(1-.70*np.clip(-wide/.018, 0, 1))[:, None]
    h.tone = np.clip(c, 0, 1); h.extra = {'fire': np.zeros(len(v))}
    return h


# ---------------------------------------------------------------- put together

if __name__ == '__main__':
    fine = 0 if DRAFT else 1
    fig = Figure('Moth', 1024)
    skull = head().hide(); skull.smooth(2)
    collar, tips = ruff(); collar = collar.hide(); collar.smooth(1)
    small = lighten(skull, 3600), lighten(collar, 4600)
    finish_head(skull, fine); finish_ruff(collar, tips, fine)
    for h, value in zip((skull, collar), shaded([skull, collar], .35, 24, 5)):
        h.extra['open'] = h.extra['shut'] = value
    keep = seen([[(h.v, h.f) for h in small]], wide=1.25, tall=.8)
    fig.say('head and collar', [len(h.f)//1000 for h in (skull, collar)])
    fig.put('Moth', skull, small[0].pick(keep[0]), 'Chitin', 1.15, reach=.015)
    fig.put('Moth', collar, small[1].pick(keep[1]), 'Fur', 1., reach=.014)
    back, light = tail(fine)
    back.extra['open'] = back.extra['shut'] = shaded([back], .25, 24, 4)[0]
    fig.node('Tail', (0, .06, -.02))
    fig.put('Tail', back, light.pick(seen([[(light.v, light.f)]], wide=1.2, tall=1.1)[0]), 'Chitin', .95, reach=.012)
    mirror = lambda v: v*np.array([-1., 1., 1.])
    for s in ('L', 'R'):
        k = -1 if s == 'L' else 1
        fig.node('Wing'+s, (.18*k, 0, -.15))
        fig.node('Fore'+s, (0, 0, 0), 'Wing'+s); fig.node('Hind'+s, (0, 0, -.03), 'Wing'+s)
        fig.node('Feeler'+s, (.15*k, .60, .05))
        for i, at in enumerate(((.17, -.14, .22), (.23, -.18, .12), (.20, -.24, .02))):
            fig.node('Leg%s%d' % (s, i), (at[0]*k, at[1], at[2]))
    for kind in ('fore', 'hind'):
        high, low = wing(kind, fine)
        name = kind.capitalize()
        fig.put(name+'R', high, low, 'Wing', .80 if kind == 'fore' else .62, reach=.012, copies=[(name+'L', mirror, True)])
    fig.say('wings', len(fig.parts[-2]['high'].f)//1000, [len(p['low'].f) for p in fig.parts])
    high, low = feeler(fine)
    fig.put('FeelerR', high, low, 'Fur', .7, reach=.008, copies=[('FeelerL', mirror, True)])
    for i in range(3):
        high, low = leg(i, fine)
        fig.put('LegR%d' % i, high, low, 'Chitin', .9, reach=.008, copies=[('LegL%d' % i, mirror, True)])
    for p in fig.parts:
        h = p['high']
        if 'open' not in h.extra:
            h.extra['open'] = h.extra['shut'] = shaded([h], .12, 24, 3)[0]
    fig.say('shade')
    fig.unwrap(4); fig.bake(); fig.save_maps()
    fig.write('moth.glb')
