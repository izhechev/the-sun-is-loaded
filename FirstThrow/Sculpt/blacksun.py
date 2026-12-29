# The Black Sun, the last boss of all. Somebody put the sun out and closed it up in a shell of cold night, and the shell has learned to hate.
# In between the cracks you can see that there is still somebody in there. `python3.13 blacksun.py`. How it moves is in Game/sky/black_sun.gd.
from dough import *

R, INNER, CORE = 1.30, 1.11, 1.07          # the shell from outside, from inside, and the sun it is closed around
FINE = .0125
NIGHT = [(-1.2, '#070314'), (-.2, '#0e0628'), (.7, '#1c0c4a'), (1.3, '#341a80')]
GOLD, HOT, RIM = '#ffc23a', '#ffa020', '#ffdc7a'

# The plates of the shell, each around one of these directions. The first twelve lie where the face needs them.
FRONT = [(-.40, .24, .88), (.40, .24, .88), (.0, .66, .75), (-.84, -.16, .52), (.84, -.10, .53), (0, -.80, .60), (-.80, .42, .30), (.78, .46, .42), (-.40, .88, .24), (.38, .90, .20), (-.56, -.78, .30), (.58, -.76, .28)]
BACK = [(-.98, .02, -.20), (.97, .05, -.24), (-.62, .55, -.56), (.60, .62, -.50), (0, .80, -.60), (0, .20, -.98), (-.60, -.10, -.79), (.62, -.16, -.77), (-.40, -.72, -.56), (.42, -.70, -.58), (0, -.98, -.16)]
SEEDS = [np.array(s, float)/np.linalg.norm(s) for s in FRONT+BACK]
FIRST, SECOND = (2, 6, 8, 14, 12), (4, 7, 9, 13, 16)      # what breaks off at two thirds of its health, and at one third


def near_edge(x, y, z):
    """How far a point is from the crack between two plates."""
    x, y, z = np.broadcast_arrays(np.float32(x), np.float32(y), np.float32(z))
    l = np.sqrt(x*x+y*y+z*z)+1e-6
    a, b = np.full(x.shape, -9., np.float32), np.full(x.shape, -9., np.float32)
    # No crack is straight.
    q = [(x+.050*np.sin(5.2*y+2.1*z)+.022*np.sin(13*z+4*x))/l, (y+.050*np.sin(4.7*z+1.3*x)+.022*np.sin(12*x-5*z))/l, (z+.050*np.sin(5.6*x-1.7*y)+.022*np.sin(14*y+3*x))/l]
    for s in SEEDS:
        t = np.float32(q[0]*s[0]+q[1]*s[1]+q[2]*s[2])
        b = np.maximum(b, np.minimum(a, t)); a = np.maximum(a, t)
    return (a-b)*l*.82


def in_plates(which):
    """Below zero inside of these plates."""
    def fn(x, y, z):
        x, y, z = np.broadcast_arrays(np.float32(x), np.float32(y), np.float32(z))
        l = np.sqrt(x*x+y*y+z*z)+1e-6
        q = [(x+.050*np.sin(5.2*y+2.1*z)+.022*np.sin(13*z+4*x))/l, (y+.050*np.sin(4.7*z+1.3*x)+.022*np.sin(12*x-5*z))/l, (z+.050*np.sin(5.6*x-1.7*y)+.022*np.sin(14*y+3*x))/l]
        a, b = np.full(x.shape, -9., np.float32), np.full(x.shape, -9., np.float32)
        for i, s in enumerate(SEEDS):
            t = np.float32(q[0]*s[0]+q[1]*s[1]+q[2]*s[2])
            if i in which: a = np.maximum(a, t)
            else: b = np.maximum(b, t)
        return (b-a)*l*.82
    return fn


LIP = lambda x: -.335+.50*np.abs(x)**1.75


def groove(x, y, z):
    l = np.sqrt(x*x+y*y+z*z)
    # No crack runs along its lips.
    calm = np.where((z > .1) & (np.abs(x) < .80), .30*np.clip((.19-np.abs(y-LIP(x)))/.10, 0, 1), 0)
    return np.maximum(near_edge(x, y, z)+calm-(.012+.016*(.5+.5*np.sin(3.1*x+4.3*y+2.2*z))), R-.085-l)


def glowing(v):
    """The deeper in a crack, the brighter."""
    return np.clip((R-.004-np.linalg.norm(v, axis=1))/.05, 0, 1)


def ember(v):
    return run(np.linalg.norm(v, axis=1)[:, None], [(INNER, '#fff2b0'), (INNER+.08, '#ffc832'), (R-.03, '#ff8a1a'), (R, '#ff5a10')], 0)


UP = [(-.60, .20, .058), (-.455, .27, .074), (-.285, .20, .062), (-.120, .33, .084), (.060, .21, .064), (.225, .30, .078), (.385, .20, .060), (.530, .28, .072), (.650, .15, .048)]
LOW = [(-.535, .22, .060), (-.370, .29, .074), (-.205, .20, .058), (-.030, .28, .074), (.145, .20, .058), (.305, .27, .070), (.460, .21, .058), (.595, .18, .050)]


def on(x, y, r):
    return sqrt(max(.01, r*r-x*x-y*y))


def ball(low, high, step=.0190):
    b = Dough(low, high, step, .010)
    return b.egg((0, 0, 0), R, NIGHT, k=0)


def face(b):
    for s in (-1, 1):
        b.eye((s*.405, .235, 1.090), .245, '#241060', deep=.07, k=.03)
    b.brow([(.045, .255, 1.300), (.215, .405, 1.255), (.450, .610, 1.090), (.700, .720, .830)], [.070, .125, .120, .030], '#070314', k=.04)
    return b


def cracked(b):
    b.field(groove, ember, k=.012, op=CUT, glow=glowing)
    return b


def hollow(b):
    return b.egg((0, 0, 0), INNER, '#ffb42a', k=0, op=CUT, glow=.9)


def shell():
    """The big rest: forehead, eyes, both cheeks and the back of its head."""
    b = hollow(cracked(face(ball((-1.42, -1.42, -1.42), (1.42, 1.42, 1.52)))))
    b.field(in_plates(FIRST+SECOND), ember, k=.010, op=CUT, glow=glowing)
    b.field(lambda x, y, z: np.maximum(y-LIP(x), .10-z), ember, k=.012, op=CUT, glow=.55)
    for x, l, t in UP:
        y = LIP(x)+.05
        # The right end of its mouth goes with the cheek.
        if x < .60:
            b.tooth((x, y, on(x, y, 1.205)), (x*.18, -1, .03), l+.05, t, bend=(0, 0, -.05))
    return b


def jaw():
    o = np.array((0, -.12, .05))
    b = hollow(cracked(ball((-1.42, -1.42, -.30), (1.42, .40, 1.52))))
    b.field(lambda x, y, z: np.maximum(y-LIP(x)+.045, .13-z), ember, k=.012, op=KEEP, glow=.55)
    for x, l, t in LOW:
        y = LIP(x)-.095
        b.tooth((x, y, on(x, y, 1.190)), (x*.12, 1, .02), l+.05, t, bend=(0, 0, -.04))
    return b, o


def piece(which):
    b = hollow(cracked(face(ball((-1.42, -1.42, -1.42), (1.42, 1.42, 1.52)))))
    b.field(lambda x, y, z: in_plates(which)(x, y, z)+.012, ember, k=.010, op=KEEP, glow=glowing)
    b.field(lambda x, y, z: np.maximum(y-LIP(x), .10-z), ember, k=.012, op=CUT, glow=.55)
    if 4 in which:
        x, l, t = UP[-1]
        b.tooth((x, LIP(x)+.05, on(x, LIP(x)+.05, 1.205)), (x*.18, -1, .03), l+.05, t, bend=(0, 0, -.05))
    return b


def core():
    """Who has been in there the whole time."""
    warm = lambda v: run(v[:, 1][:, None], [(-1., '#ff9a1a'), (-.2, '#ffc22a'), (.5, '#ffe05a'), (1., '#fff2a0')], 0)
    b = Dough((-1.18, -1.18, -1.18), (1.18, 1.18, 1.22), .0185, .008)
    b.egg((0, 0, 0), CORE, warm, k=0, glow=.55)
    for s in (-1, 1):
        # Closed eyes that smile, and two lashes on each.
        arc = [(s*(.33+.165*cos(q)), .150+.130*sin(q)) for q in np.linspace(.10, pi-.10, 13)]
        b.rope([(x, y, on(x, y, CORE)+.004) for x, y in arc], [.030]+[.046]*11+[.030], '#7a2a0a', k=.012, n=0)
        for q, l in ((.55, .11), (1.05, .10)):
            x, y = .33+.165*cos(q-.35), .150+.130*sin(q-.35)
            b.rope([(s*x, y, on(x, y, CORE)), (s*(x+l*cos(q-.35)), y+l*.75*sin(q-.1), on(x+l*.7, y+l*.6, CORE)+.01)], [.030, .012], '#7a2a0a', k=.01, n=0)
    smile = lambda x, y, z: np.maximum(np.maximum(np.hypot(x/1.05, y+.150)-.300, y+.150+.02*np.cos(5*x)), .3-z)
    b.field(lambda x, y, z: np.maximum(smile(x, y, z), .975-np.sqrt(x*x+y*y+z*z)), '#8a1a1a', k=.02, op=CUT, glow=.0)
    b.egg((0, -.375, .895), (.185, .105, .085), '#ff6a7a', k=.02, glow=.2)

    def tone(c, v, n):
        return cheeks(c, v, (.610, -.080, .860), .20, '#ff7a5a', .85)
    return b.skin(9000, tone)


def ray():
    """One flame of its crown, black at the root and still hot at the tip. It throws them."""
    up = lambda v: run(v[:, 1][:, None], [(-.05, '#0a0420'), (.22, '#2a0f66'), (.48, '#8a1a7a'), (.70, '#ff5a1a'), (.94, '#ffd84a')], 0)
    b = Dough((-.36, -.16, -.24), (.42, 1.18, .24), .0125, .010)
    b.rope([(0, -.06, 0), (-.045, .22, 0), (.055, .52, .01), (.020, .80, .015), (.120, 1.06, .01)], [.165, .185, .140, .078, .012], up, k=0, glow=lambda v: np.clip((v[:, 1]-.42)/.45, 0, 1))
    b.rope([(.09, .16, .02), (.20, .36, .03), (.215, .56, .03)], [.075, .060, .010], up, k=.05, glow=lambda v: np.clip((v[:, 1]-.30)/.30, 0, 1))
    return b.skin(520)


def beam():
    """And one of the real sun, fat and round."""
    up = lambda v: run(v[:, 1][:, None], [(0, '#ffb01e'), (.35, '#ffd23e'), (.62, '#fff3a8')], 0)
    b = Dough((-.30, -.10, -.22), (.30, .74, .22), .0125, .010)
    b.tear((0, 0, 0), (0, 1, 0), .62, .185, up, .30, k=0, belly=.20, glow=.55)
    return b.skin(260)


def hand():
    """A right hand, open towards you, with claws that have kept a little fire."""
    fire = lambda v: run(v[:, 1][:, None], [(.0, '#0e0628'), (.35, '#241060'), (.62, '#3a1a8a')], 0)
    b = Dough((-.62, -.50, -.34), (.66, 1.02, .44), .0125, .010)
    b.egg((0, 0, 0), (.330, .340, .185), fire).egg((.0, .015, .205), (.190, .190, .075), '#ffc23a', k=.02, op=CUT, glow=1.).egg((.0, .015, .115), (.118, .118, .085), '#070314', k=.008)
    for x, a, l in ((-.250, -.34, .42), (-.085, -.10, .52), (.090, .10, .50), (.245, .32, .40)):
        d = np.array([sin(a), cos(a), 0])
        p = [np.array([x*.9, .16, .02])+d*q+np.array([0, 0, z]) for q, z in ((0, 0), (l*.38, .035), (l*.72, .055), (l, .10))]
        b.rope(p, [.105, .108, .098, .060], fire, k=.05)
        b.tear(p[-1]-d*.03, d+np.array([0, -.05, .42]), .25, .064, lambda v, y=p[-1][1]: run(v[:, 1][:, None], [(y, '#ff7a1a'), (y+.20, '#fff0a0')], 0), .10, (0, -.05, .20), k=.012, glow=.7)
    b.rope([(-.24, -.10, .05), (-.44, .02, .12), (-.50, .20, .20)], [.115, .105, .062], fire, k=.05)
    b.tear((-.50, .19, .20), (-.10, .75, .55), .22, .062, lambda v: run(v[:, 1][:, None], [(.2, '#ff7a1a'), (.38, '#fff0a0')], 0), .10, (.1, 0, .1), k=.012, glow=.7)
    # What is left of its arm.
    b.rope([(0, -.20, 0), (.03, -.36, -.02), (-.02, -.47, -.02)], [.200, .150, .030], lambda v: run(v[:, 1][:, None], [(-.48, '#ffc23a'), (-.36, '#ff5a1a'), (-.22, '#0e0628')], 0), k=.06, glow=lambda v: np.clip((-.28-v[:, 1])/.14, 0, 1))
    return b.skin(3000)


def moon():
    """The only thing that still stands between you and it."""
    b = Dough((-.52, -.52, -.52), (.52, .52, .52), .0125, .010)
    stone = [(-.45, '#8a80d8'), (.0, '#c4bcff'), (.45, '#f2eeff')]
    b.egg((0, 0, 0), .430, stone, k=0)
    r = np.random.default_rng(5)
    for i in range(13):
        q = 2.4*i; h = 1-2*(i+.5)/13; w = sqrt(1-h*h); d = np.array([w*cos(q), h, w*sin(q)]); t = r.uniform(.055, .125)
        b.egg(d*(.430+t*.35), t, '#7a6ed0', k=.022, op=CUT)
    return b.skin(1500)


def twin():
    """Your own shadow, as soon as it has had enough of lying on the floor."""
    dark = lambda v: run(v[:, 1][:, None], [(-1.10, '#2a1470'), (-.60, '#140838'), (.10, '#0a041e'), (.75, '#1a0c44')], 0)
    b = Dough((-.62, -1.16, -.34), (.62, .86, .92), .0135, .010)
    b.egg((0, .44, .02), (.285, .270, .260), dark).rope([(0, .22, -.01), (0, -.10, -.02), (0, -.34, 0)], [.135, .195, .185], dark, k=.07)
    # The tuft on its head is a sun that has gone out.
    for a, l in ((-.95, .15), (-.45, .20), (.05, .24), (.55, .20), (1.05, .15)):
        b.tear((.20*sin(a), .44+.19*cos(a), -.02), (sin(a), cos(a), -.15), l, .066, dark, .12, k=.04)
    for s in (-1, 1):
        # Both arms are stretched out to you.
        b.rope([(s*.15, .12, .0), (s*.30, .06, .20), (s*.25, .10, .50), (s*.20, .12, .66)], [.085, .075, .066, .075], dark, k=.05)
        for q in (-.5, 0, .5):
            b.tear((s*.20+.045*q, .12+.03*abs(q), .70), (.55*q, .10-.25*abs(q), 1), .17, .036, dark, .10, (0, -.12, 0), k=.015)
        b.rope([(s*.09, -.40, 0), (s*.12, -.70, .03), (s*.10, -1.00, .0), (s*.10, -1.06, .06)], [.105, .085, .070, .080], dark, k=.05)
        # Slits of light instead of eyes, and an angry mouth full of it.
        b.rope([(s*.060, .435, .262), (s*.120, .475, .258), (s*.185, .520, .222)], [.020, .034, .012], '#ffd24a', k=.006, n=12, op=CUT, glow=1.)
    b.rope([(-.165, .368, .216), (-.085, .312, .236), (0, .294, .242), (.085, .312, .236), (.165, .368, .216)], [.010, .026, .032, .026, .010], '#ffd24a', k=.005, n=24, op=CUT, glow=1.)
    return b.skin(3200)


def cinder():
    """What comes back when it has caught your sun: the same thing, burnt."""
    coal = lambda v: run(np.linalg.norm(v, axis=1)[:, None], [(.10, '#ff9a2a'), (.17, '#3a1060'), (.24, '#0a0420')], 0)
    b = Dough((-.36, -.36, -.36), (.36, .36, .36), .0105, .008)
    b.egg((0, 0, 0), .185, '#0c0626', k=0)
    r_ = np.random.default_rng(3)
    for i in range(12):
        q = 2.4*i; h = 1-2*(i+.5)/12; w = sqrt(1-h*h); d = np.array([w*cos(q), h, w*sin(q)])
        b.tear(d*.12, d, .20, .062, lambda v: run(np.linalg.norm(v, axis=1)[:, None], [(.18, '#0c0626'), (.24, '#c8301a'), (.32, '#ffd84a')], 0), .10, k=.02, glow=lambda v: np.clip((np.linalg.norm(v, axis=1)-.20)/.08, 0, 1))
    for i in range(3):
        q = tau*i/3
        b.rope([(.19*sin(q+t), .17*sin(3*t+i), .19*cos(q+t)) for t in np.linspace(0, 1.6, 9)], .014, HOT, k=.004, n=18, op=CUT, glow=1.)
    return b.skin(620)


def shard():
    b = Dough((-.30, -.24, -.16), (.30, .28, .16), .0110, .008)
    b.block((0, 0, 0), (.185, .125, .045), NIGHT, edge=.03, turn=turned(0, 0, .35)).block((.05, .05, 0), (.10, .15, .044), NIGHT, edge=.03, k=.01, turn=turned(0, 0, -.5))
    b.egg((0, .02, -.075), (.19, .15, .055), '#ffb42a', k=.01, op=CUT, glow=.9)
    return b.skin(220)


def all_of_it():
    j, o = jaw()
    h, l = j.skin(8000)
    # The jaw turns around its own joint.
    h.v = h.v-o if hasattr(h, 'v') else h
    l.v = l.v-o if hasattr(l, 'v') else l
    build('BlackSun', 'sky/blacksun.glb',
          [('Body', shell().skin(30000, keep=2), (0, 0, 0), None, 1.6), ('Jaw', (h, l), tuple(o), 'Body', 1.2),
           ('PieceA', piece(FIRST).skin(6000), (0, 0, 0), 'Body', 1.), ('PieceB', piece(SECOND).skin(6000), (0, 0, 0), 'Body', 1.),
           ('Core', core(), (0, 0, 0), None, 1.), ('Ray', ray(), (0, 0, 0), None, .8), ('Beam', beam(), (0, 0, 0), None, .5),
           ('HandR', hand(), (1.9, -.2, .8), None, 1.1, [('HandL', (-1.9, -.2, .8), None, True)]), ('Moon', moon(), (0, 0, 0), None, .8), ('Shard', shard(), (0, 0, 0), None, .5),
           ('Twin', twin(), (0, 0, 0), None, 1.1), ('Cinder', cinder(), (0, 0, 0), None, .5)],
          two_eyes((.405, .235, 1.090), 'Body'), size=2048)


if __name__ == '__main__':
    all_of_it()
