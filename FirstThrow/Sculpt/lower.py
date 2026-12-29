# The ten monsters of the Lower World, where Bulgarian fairy tales go when they fall down a well. `python3 lower.py mole owl` makes those two,
# without a name it makes them all. evil_face.gd adds eyes and lids. X right, Y up, Z toward the player.
import sys
from math import asin
from dough import *

FINE = .0105
WHITE, GOLD, AMBER, RED, ROSE, CREAM = '#ffffff', '#ffc83e', '#ff9a1e', '#f0243e', '#ff5a94', '#fff2d8'


def ring(r, y, z=0., n=49, wave=0., times=0, oval=1.):
    return [(r*sin(q), y+wave*cos(times*q), z+oval*r*cos(q)) for q in np.linspace(0, tau, n)]


def shroom():
    """A fly agaric. Whoever steps into its ring at night belongs to it."""
    stem = [(-.60, '#e2b884'), (-.20, '#ffe9c4'), (.35, WHITE)]
    b = Dough((-.62, -.80, -.58), (.62, .62, .68), .012)
    b.rope([(0, -.24, 0), (0, -.06, 0), (0, .34, 0)], [.400, .375, .300], stem, n=0).egg((0, -.05, .12), (.340, .350, .285), stem, k=.08)
    b.rope(ring(.350, .300, n=61, wave=.035, times=7), .070, '#fff4dc', k=.03, n=0)
    for s in (-1, 1):
        b.eye((s*.170, .110, .300), .130, '#ffe2b4')
    b.brow([(.028, .165, .425), (.115, .255, .405), (.240, .315, .300), (.330, .340, .160)], [.036, .058, .056, .022])
    j = Dough((-.42, -.34, -.24), (.42, .22, .58), FINE)
    muzzle(b, j, (0, -.135, .160), (.325, .250, .315), lambda x: -.150+.50*np.abs(x)**1.8, (0, -.13, -.02),
           [(-.235, .11, .038), (-.125, .19, .050), (-.010, .12, .038), (.105, .20, .052), (.225, .12, .040)], [(-.175, .14, .042), (-.050, .10, .034), (.070, .15, .044), (.190, .11, .036)], [(-.25, '#e8c08a'), (.0, '#fff0d0')])
    # What the mouth has cut away below it, and his feet.
    b.egg((0, -.440, .010), (.385, .200, .375), stem, k=.03)
    for s in (-1, 1):
        b.egg((s*.215, -.620, .085), (.165, .115, .240), [(-.72, '#8a4a2a'), (-.55, '#c8803a')], k=.015)
    c = Dough((-1.02, -.22, -1.00), (1.02, .74, 1.00), .0135)
    red = [(-.05, '#c40a2e'), (.20, RED), (.60, '#ff5a4a')]
    c.egg((0, .02, 0), (.860, .560, .820), red).rope(ring(.800, .020, oval=.95), .085, '#ff3a4a', k=.05, n=0)
    c.field(lambda x, y, z: y+.045-.03*np.hypot(x, z), None, k=.05, op=CUT)
    c.egg((0, -.02, 0), (.690, .085, .655), '#ffdcae', k=.04, op=CUT)
    q = random.Random(5)
    for i in range(17):
        a, h = i*2.399, (.10+.86*i/17)
        x, y, z = .86*sin(a)*cos(asin(h)), .02+.56*h, .82*cos(a)*cos(asin(h))
        r = q.uniform(.075, .150)*(1.15-.4*h)
        c.egg((x*.985, y*.99, z*.985), (r, r, .050), WHITE, k=.016, turn=facing((x/.74, (y-.02)/.31, z/.67)))
    cap = c.skin(5200, lambda k, v, n: np.where((n[:, 1] < -.35)[:, None], stripes(k, (np.arctan2(v[:, 0], v[:, 2])/tau) % 1, 30, '#e8a878', .6), k))
    p = Dough((-.30, -.06, -.30), (.30, .62, .30), .011)
    p.egg((0, .36, 0), (.265, .230, .265), red, k=0).field(lambda x, y, z: y-.330, None, k=.03, op=CUT)
    p.rope([(0, .0, 0), (.02, .20, 0), (0, .40, 0)], [.115, .080, .080], CREAM, k=.015)
    for i in range(7):
        a, h = i*2.399, .20+.75*i/7
        p.egg((.258*sin(a)*cos(asin(h)), .36+.224*h, .258*cos(a)*cos(asin(h))), .038, WHITE, k=.008)
    build('Shroom', 'lower/shroom.glb', [('Body', b.skin(6200), (0, 0, 0), None, 1.3), ('Jaw', j.skin(1500), (0, -.13, -.02), 'Body', 1.2), ('Cap', cap, (0, .42, -.02), 'Body', 1.1), ('Sprout', p.skin(700), (0, 0, 0), None, .8)],
          two_eyes((.170, .110, .300), 'Body'))


def mole():
    """A star-nosed mole who has worked in the mine for too long. Its nose has fingers."""
    fur, pink = [(-.55, '#2c1c6a'), (.05, '#4a34a8'), (.55, '#7a62e0')], [(-.2, '#e83a7a'), (.3, '#ff7ab0')]
    b = Dough((-.66, -.66, -.60), (.66, .52, .62), .0125)
    b.egg((0, -.06, 0), (.500, .490, .430), fur).egg((0, -.14, .140), (.350, .350, .320), [(-.5, '#7a62d8'), (.2, '#b4a2ff')], k=.03)
    for s in (-1, 1):
        b.egg((s*.215, -.525, .130), (.150, .090, .215), pink, k=.03)
        for w in (-.5, 0., .5):
            b.tear((s*.215+.10*sin(w), -.54, .27+.04*cos(w)), (sin(w)*.5, -.2, 1), .13, .040, IVORY, .15, k=.01)
        # Braces over its shoulders, with a brass button each.
        b.rope([(s*.27, .33, .14), (s*.235, .10, .395), (s*.205, -.16, .440)], .048, RED, k=.01).egg((s*.205, -.17, .470), (.052, .052, .030), GOLD, k=.006)
    h = Dough((-.60, -.44, -.52), (.60, .74, .92), .0125)
    h.egg((0, .04, 0), (.420, .370, .385), fur).rope([(0, -.03, .20), (0, -.045, .44)], [.225, .130], fur, k=.10)
    for s in (-1, 1):
        h.eye((s*.205, .155, .285), .130, '#6a52cc')
    h.brow([(.045, .195, .425), (.130, .275, .395), (.255, .325, .290), (.345, .335, .155)], [.034, .056, .054, .020])
    # A nose with eleven fingers.
    h.egg((0, -.050, .565), (.062, .058, .055), '#ff9ac8', k=.02)
    for i in range(11):
        a = tau*i/11
        h.tear((.040*sin(a), -.050+.040*cos(a), .565), (sin(a), cos(a), .60), .130 if i % 2 else .105, .034, [(-.2, '#e83a7a'), (.1, '#ff7ab0')], .55, (0, 0, -.45), .010)
    # The helmet and its lamp.
    shell = [(.20, '#e08a0a'), (.45, '#ffc22e'), (.60, '#ffe07a')]
    h.egg((0, .330, -.060), (.420, .270, .400), shell, k=.012).rope(ring(.410, .330, -.060, oval=.97), .058, '#ffb01e', k=.02, n=0)
    h.rope([(0, .36, .35), (0, .53, .22), (0, .60, -.05), (0, .52, -.30)], .050, '#ff9a0a', k=.02)
    h.egg((0, .455, .315), (.140, .140, .095), '#8a90b8', k=.015).egg((0, .455, .382), (.104, .104, .058), '#fff6b0', k=.008, glow=.75)
    j = Dough((-.36, -.32, -.16), (.36, .18, .60), FINE)
    muzzle(h, j, (0, -.190, .190), (.310, .205, .320), lambda x: -.185+.50*np.abs(x)**1.8, (0, -.18, -.02),
           [(-.200, .10, .034), (-.095, .18, .048), (.015, .10, .034), (.110, .19, .050), (.205, .11, .036)], [(-.150, .13, .038), (-.040, .09, .030), (.065, .14, .040), (.165, .10, .034)], [(-.2, '#4a34a8'), (.0, '#8a74e8')])
    p = Dough((-.42, -.34, -.26), (.42, .40, .60), FINE)
    p.egg((0, 0, .0), (.215, .185, .125), pink)
    for w in (-.95, -.32, .32, .95):
        p.egg((.185*sin(w), .150*cos(w), .055), (.070, .070, .062), pink, k=.03).tear((.190*sin(w), .160*cos(w), .07), (sin(w)*.55, .55*cos(w), 1), .42, .062, IVORY, .08, (0, -.55, 0), .012)
    m = Dough((-.80, -.14, -.80), (.80, .52, .80), .0135)
    q = random.Random(3)
    m.egg((0, -.04, 0), (.600, .340, .600), [(.0, '#5a2a1a'), (.35, '#a85a2e')])
    for i in range(22):
        a, d = i*2.399, .62*sqrt((i+.5)/22)
        r = q.uniform(.09, .17)
        m.egg((d*sin(a), .30*sqrt(max(0, 1-(d/.62)**2))-.02, d*cos(a)), (r, r*.9, r), [(.0, '#6a3420'), (.40, '#c87840')], k=.02)
    m.field(lambda x, y, z: y+.05, None, k=.01, op=CUT)
    build('Mole', 'lower/mole.glb', [('Body', b.skin(3600), (0, 0, 0), None, 1.), ('Head', h.skin(7600), (0, .40, .06), None, 1.4), ('Jaw', j.skin(1300), (0, -.18, -.02), 'Head', 1.1),
          ('ClawR', p.skin(1500), (.52, .02, .22), None, .9, [('ClawL', (-.52, .02, .22), None, True)]), ('Mound', m.skin(1200), (0, 0, 0), None, .8)], two_eyes((.205, .155, .285), 'Head'))


def mandrake():
    """A root that looks like somebody. When it is pulled out of the ground, it screams."""
    root = [(-.75, '#b06a34'), (-.15, '#e0a05a'), (.45, '#ffd294')]
    b = Dough((-.62, -.86, -.56), (.62, .72, .62), .0125)
    b.rope([(0, .36, 0), (0, .06, 0), (.01, -.36, 0)], [.330, .430, .265], root, k=.06).egg((0, -.02, .10), (.370, .360, .340), root, k=.08)
    # Wrinkles run around it, as on every root, and never all the way.
    q = random.Random(8)
    for i in range(9):
        y = -.50+.115*i
        r = float(np.interp(y, [-.52, -.34, .06, .36, .5], [.240, .300, .432, .335, .28]))
        a = q.uniform(1.6, 4.6)
        b.rope([(r*1.005*sin(t), y+.02*sin(3*t), r*1.005*cos(t)) for t in np.linspace(a-.62, a+.62, 13)], .014, '#a8622e', k=.012, n=0)
    for i in range(8):
        a, y = i*2.399+2., -.40+.10*i
        b.tear((.36*sin(a), y, .36*cos(a)), (sin(a), -.35, cos(a)), q.uniform(.12, .20), .030, '#c8843e', .2, (0, -.4, 0), .015) if cos(a) < .35 else None
    for s in (-1, 1):
        b.eye((s*.175, .200, .315), .130, '#ffc684')
    b.brow([(.030, .250, .445), (.120, .340, .420), (.250, .395, .310), (.340, .410, .170)], [.036, .060, .056, .022], '#5a2a10')
    j = Dough((-.44, -.44, -.26), (.44, .24, .60), FINE)
    muzzle(b, j, (0, -.105, .150), (.345, .330, .330), lambda x: -.075+.42*np.abs(x)**1.8, (0, -.09, -.02),
           [(-.250, .11, .038), (-.140, .19, .050), (-.020, .12, .040), (.095, .20, .052), (.230, .13, .042)], [(-.190, .14, .042), (-.060, .10, .034), (.065, .16, .046), (.195, .11, .036)], [(-.32, '#c8843e'), (.0, '#ffd294')])
    b.egg((0, -.440, .010), (.290, .200, .275), root, k=.05)
    leaf = [(.0, '#0a7a4a'), (.45, '#2ac86a'), (.90, '#a8f05a')]
    l = Dough((-.96, -.12, -.90), (.96, 1.05, .90), .0135)
    l.egg((0, .02, 0), (.200, .110, .200), '#1a8a50')
    for i in range(7):
        a = tau*i/7+.2
        up = .72 if i % 2 else .52
        l.tear((.08*sin(a), .04, .08*cos(a)), (sin(a)*.62, up*1.9, cos(a)*.62), .78 if i % 2 else .66, .135, leaf, .16, (sin(a)*.55, -.42, cos(a)*.55), .03, belly=.50)
    for i in range(5):
        a = tau*i/5
        l.egg((.13*sin(a), .16+.05*(i % 2), .13*cos(a)), .078, [(.1, '#8a2ae0'), (.25, '#d88aff')], k=.012)
    a = Dough((-.24, -.62, -.26), (.46, .20, .44), FINE)
    a.rope([(0, 0, 0), (.13, -.12, .03), (.14, -.32, .12)], [.120, .092, .078], root, k=.03)
    for w in (-.75, -.1, .55):
        a.tear((.14+.03*sin(w), -.33, .13), (sin(w), -.9, .55), .22, .046, '#c8843e', .22, (0, 0, .5), .02)
    g = Dough((-.26, -.58, -.28), (.30, .20, .40), FINE)
    g.rope([(0, 0, 0), (.04, -.18, .02), (.02, -.34, .06)], [.155, .115, .090], root, k=.03)
    for w in (-.9, .0, .9):
        g.tear((.02+.04*sin(w), -.36, .08), (sin(w)*.9, -.45, .9), .22, .055, '#c8843e', .25, (0, .1, 0), .02)
    build('Mandrake', 'lower/mandrake.glb', [('Body', b.skin(7000), (0, 0, 0), None, 1.3), ('Jaw', j.skin(1900), (0, -.09, -.02), 'Body', 1.2), ('Leaves', l.skin(3600), (0, .56, -.02), 'Body', 1.1),
          ('ArmR', a.skin(1000), (.36, .02, .06), None, .8, [('ArmL', (-.36, .02, .06), None, True)]), ('LegR', g.skin(1000), (.150, -.46, .02), None, .8, [('LegL', (-.150, -.46, .02), None, True)])], two_eyes((.175, .200, .315), 'Body'))


def karakondzhul():
    """He comes in the twelve nights after Christmas, jumps on your back and rides you until the rooster crows."""
    fur, tip = [(-.60, '#1a0a4a'), (.0, '#3a1a8a'), (.55, '#6a3ad8')], '#a87aff'
    b = Dough((-1.0, -.74, -.72), (1.0, .98, .78), .0135)
    b.egg((0, 0, 0), (.520, .520, .440), fur)
    q = random.Random(4)
    # Rows of shaggy hair, all around but not over his face.
    for k, (y, r) in enumerate(((-.34, .40), (-.16, .50), (.04, .53), (.24, .47), (.42, .32))):
        n = (13, 15, 15, 13, 9)[k]
        for i in range(n):
            a = tau*(i+.5*(k % 2))/n
            if cos(a) > .30 and -.30 < y < .40:
                continue
            b.tear((r*.86*sin(a), y+.03, r*.74*cos(a)), (sin(a)*.75, -.62, cos(a)*.75), q.uniform(.24, .34), .100, [(y-.20, tip), (y+.02, fur[1][1])], .22, (0, -.35, 0), .03)
    for w in (-.5, .0, .5):
        b.tear((.16*sin(w), .44, .10), (sin(w)*.8, .75, .35), .30, .095, [(.45, fur[2][1]), (.75, tip)], .2, (0, -.6, .5), .03)
    # He has only one eye, and it never closes for long.
    b.eye((0, .160, .335), .205, '#8a4af0')
    for s in (-1, 1):
        # Horns that have grown around once.
        t = np.linspace(0, 1, 30)
        horn = [(s*(.545+(.285-.175*u)*cos(pi*1.02-7.4*u)), .455+(.285-.175*u)*sin(pi*1.02-7.4*u), -.02+.20*u) for u in t]
        b.rope(horn, .128*(1-t*.80)**.75, [(.15, '#d89a4a'), (.70, '#fff0c8')], k=.02, n=0)
        for u in (.10, .22, .34, .46, .58, .70):
            x, y, z = horn[int(u*29)]
            b.egg((x, y, z), .128*(1-u*.80)**.75*1.13, '#b8783a', k=.025)
    b.rope([(-.330, .395, .250), (-.200, .385, .420), (0, .300, .530), (.200, .385, .420), (.330, .395, .250)], [.030, .066, .062, .066, .030], INK, k=.028, n=30)
    j = Dough((-.46, -.40, -.24), (.46, .22, .62), FINE)
    muzzle(b, j, (0, -.150, .180), (.365, .265, .345), lambda x: -.150+.42*np.abs(x)**1.8, (0, -.14, -.02),
           [(-.280, .12, .040), (-.165, .22, .056), (-.040, .13, .040), (.085, .24, .060), (.225, .14, .044), (.315, .09, .034)], [(-.225, .15, .046), (-.095, .11, .036), (.030, .18, .050), (.160, .12, .040), (.265, .15, .042)], [(-.30, '#2a1070'), (.0, '#5a2ec8')])
    a = Dough((-.26, -.70, -.30), (.46, .20, .52), .0115)
    a.rope([(0, 0, 0), (.15, -.16, .0), (.13, -.34, .14)], [.105, .082, .076], fur, k=.04)
    for i, u in enumerate((.3, .7)):
        a.tear((.13, -.04-.26*u, -.03), (.7, -.7, -.5), .19, .060, tip, .2, k=.03)
    a.egg((.13, -.380, .18), (.100, .090, .100), tip, k=.03)
    for w in (-.85, 0., .85):
        a.tear((.13+.075*sin(w), -.42, .22+.03*cos(w)), (sin(w)*.6, -.65, .75), .22, .044, IVORY, .10, (0, .1, .15), .012)
    l = Dough((-.24, -.56, -.26), (.24, .16, .36), FINE)
    l.rope([(0, 0, 0), (0, -.20, .03)], [.160, .120], fur, k=.03, n=0)
    for w in range(8):
        a_ = tau*w/8
        l.tear((.09*sin(a_), -.12, .02+.09*cos(a_)), (sin(a_)*.5, -1, cos(a_)*.5), .20, .060, tip, .25, k=.02)
    # A hoof, split in the middle.
    l.drum((0, -.42, .045), .150, .110, .085, [(-.50, '#120828'), (-.35, '#4a3a5a')], edge=.03, k=.012).block((0, -.44, .17), (.014, .09, .09), INK, edge=.008, op=CUT, k=.01)
    t = Dough((-.18, -.36, -.86), (.18, .52, .12), .0115)
    t.rope([(0, 0, 0), (0, -.10, -.26), (0, .10, -.50), (0, .28, -.56)], [.060, .046, .042, .050], fur, k=.02)
    for w in range(6):
        a_ = tau*w/6
        t.tear((0, .28, -.56), (sin(a_)*.5, 1, cos(a_)*.5-.2), .22, .062, tip, .2, k=.02)
    build('Karakondzhul', 'lower/karakondzhul.glb', [('Body', b.skin(9000), (0, 0, 0), None, 1.4), ('Jaw', j.skin(1900), (0, -.14, -.02), 'Body', 1.2), ('ArmR', a.skin(1200), (.48, .02, .04), None, .9, [('ArmL', (-.48, .02, .04), None, True)]),
          ('LegR', l.skin(1100), (.210, -.46, .02), None, .8, [('LegL', (-.210, -.46, .02), None, True)]), ('Tail', t.skin(700), (0, -.28, -.36), 'Body', .7)], [('Eye', (0, .160, .335), 'Body')])


def talasam():
    """A builder once walled up somebody's shadow, so that his bridge would stand. The shadow is still angry."""
    dark = [(-1.1, '#120638'), (-.2, '#2e1480'), (.65, '#5a2ed0')]
    b = Dough((-.66, -1.26, -.62), (.66, .98, .60), .0135)
    b.egg((0, .26, 0), (.430, .420, .390), dark).rope([(0, .16, 0), (0, -.30, -.02), (.05, -.72, -.10), (.22, -1.04, -.14), (.42, -1.10, -.06)], [.390, .340, .220, .100, .012], dark, k=.08)
    # A hood that falls backward.
    b.tear((0, .50, -.04), (0, 1, -.35), .50, .260, dark, .12, (.25, -.40, -.75), .08)
    b.rope([(.305*sin(q), .265+.325*cos(q), .240+.05*cos(q)) for q in np.linspace(0, tau, 49)], .062, '#7a4af0', k=.03, n=0)
    b.egg((0, .255, .315), (.275, .290, .215), '#08031e', k=.02, op=CUT)
    for x, l, t in ((-.170, .10, .034), (-.085, .17, .044), (.005, .11, .034), (.090, .18, .046), (.175, .11, .034)):
        b.tooth((x, .175, .250), (x*.2, -1, .10), l, t)
    for x, l, t in ((-.130, .13, .038), (-.040, .09, .030), (.050, .14, .040), (.135, .10, .032)):
        b.tooth((x, .010, .250), (x*.2, 1, .10), l, t)
    # What is left of the wall hangs around its neck.
    q = random.Random(2)
    for i in range(9):
        a = tau*i/9
        b.block((.435*sin(a), -.085+.03*(i % 2), .400*cos(a)), (.128, .072, .070), [(-.16, ('#c8502a', '#e0703a', '#b84424')[i % 3]), (.0, ('#ff8a4a', '#ffa45a', '#f0703a')[i % 3])], edge=.030, k=.008, turn=turned(q.uniform(-.2, .2), a, q.uniform(-.14, .14)).T)
    a = Dough((-.24, -.90, -.28), (.50, .20, .56), .0115)
    a.rope([(0, 0, 0), (.20, -.22, .0), (.20, -.52, .16)], [.140, .100, .080], [(-.6, '#6a3ae8'), (.0, '#3a1a98')], k=.03)
    for w in (-.95, -.32, .32, .95):
        a.tear((.20+.05*sin(w), -.54, .18), (sin(w)*.75, -.80, .55), .27, .044, '#8a5aff', .12, (0, .15, .25), .02)
    n = Dough((-.24, -.62, -.24), (.24, .12, .24), FINE)
    n.rope([(.10*sin(t), .0+.10*cos(t), 0) for t in np.linspace(0, tau, 25)], .022, '#4a4668', k=0, n=0).drum((0, -.135, 0), .165, .080, .040, '#6a6690', edge=.02).drum((0, -.480, 0), .165, .165, .035, '#6a6690', edge=.02)
    n.egg((0, -.31, 0), (.120, .160, .120), '#ffd23a', k=.01, glow=.85)
    for i in range(4):
        w = tau*(i+.5)/4
        n.rope([(.135*sin(w), -.16, .135*cos(w)), (.135*sin(w), -.46, .135*cos(w))], .020, '#4a4668', k=.006, n=0)
    # Your own shadow, as it walks behind you.
    e = Dough((-.52, -.06, -.40), (.52, 1.80, .44), .0135)
    e.egg((0, 1.42, 0), (.235, .260, .235), dark).rope([(0, 1.20, 0), (0, .86, 0), (0, .60, 0)], [.170, .235, .190], dark, k=.05)
    for s in (-1, 1):
        e.rope([(s*.22, 1.08, 0), (s*.36, .84, .05), (s*.34, .62, .14)], [.085, .070, .072], dark, k=.03).rope([(s*.11, .60, 0), (s*.13, .30, .02), (s*.13, .08, .06)], [.115, .095, .100], dark, k=.03)
        e.rope([(s*.045, 1.420, .228), (s*.150, 1.475, .180)], [.034, .020], WHITE, k=.004, n=0, glow=.9)
    build('Talasam', 'lower/talasam.glb', [('Body', b.skin(9000), (0, 0, 0), None, 1.4), ('ArmR', a.skin(1300), (.36, .02, .06), None, .9, [('ArmL', (-.36, .02, .06), None, True)]), ('Lantern', n.skin(1100), (.6, -.6, .3), None, .8),
          ('Echo', e.skin(1500), (0, 0, 0), None, .8)], two_eyes((.115, .345, .250), 'Body'))



def owl():
    """An owl from the mill. It turns its head all the way around, and it sees everything that moves."""
    brown, cream = [(-.70, '#7a3a1e'), (.0, '#b8682e'), (.60, '#e8a04a')], '#ffe2b0'
    b = Dough((-.70, -.76, -.62), (.70, .56, .64), .0125)
    b.egg((0, -.10, 0), (.530, .540, .450), brown).egg((0, -.14, .150), (.400, .440, .330), cream, k=.03)
    for s in (-1, 1):
        b.egg((s*.200, -.615, .120), (.125, .080, .150), GOLD, k=.03)
        for w in (-.75, 0., .75):
            b.tear((s*.200+.075*sin(w), -.625, .21+.03*cos(w)), (sin(w), -.18, 1), .17, .048, [(-.66, '#d88a0a'), (-.55, GOLD)], .16, (0, -.35, 0), .012)
    b.tear((0, -.30, -.36), (0, -.55, -1), .36, .200, brown, .35, k=.06)
    body_ = b.skin(3800, lambda c, v, n: np.where(((v[:, 2] > .16) & (np.abs(v[:, 0]) < .36) & (v[:, 1] < .26))[:, None], dab(c, '#d88a3e', .85*soft(.030, .012, np.abs(((v[:, 1]+.095*np.abs(np.sin(v[:, 0]*19)))/.125) % 1-.5)*.125)), c))
    h = Dough((-.84, -.50, -.60), (.84, .92, .78), .0125)
    h.egg((0, .04, 0), (.590, .450, .470), brown)
    for s in (-1, 1):
        # Tufts like horns, and a white dish around each eye.
        h.tear((s*.36, .32, -.02), (s*.70, 1, -.10), .50, .155, [(.30, '#b8682e'), (.75, '#4a1e10')], .10, (s*.10, -.25, 0), .05)
        h.egg((s*.245, .080, .275), (.285, .280, .175), cream, k=.03)
        h.eye((s*.240, .090, .365), .178, None)
    h.brow([(.050, .125, .580), (.165, .260, .545), (.340, .355, .430), (.500, .400, .240)], [.036, .062, .066, .026], '#3a140c')
    # A hooked beak over the mouth.
    h.tear((0, .035, .490), (0, -.62, 1), .30, .098, [(-.20, '#e87a0a'), (.05, '#ffc23a')], .10, (0, -1.05, -.35), .02)
    j = Dough((-.42, -.34, -.24), (.42, .20, .62), FINE)
    muzzle(h, j, (0, -.205, .185), (.330, .180, .345), lambda x: -.200+.40*np.abs(x)**1.8, (0, -.19, -.02),
           [(-.245, .10, .034), (-.140, .17, .046), (.140, .18, .046), (.245, .10, .034)], [(-.185, .13, .038), (-.060, .10, .032), (.070, .13, .038), (.190, .10, .032)], [(-.35, '#8a4a22'), (-.1, '#c87a3a')])
    w = Dough((-.30, -.92, -.34), (.44, .24, .36), .0115)
    w.egg((.06, -.22, .0), (.115, .330, .250), brown, turn=turned(0, 0, .18).T)
    for i, (y, z) in enumerate(((-.34, .17), (-.42, .06), (-.46, -.06), (-.40, -.17))):
        w.tear((.08, y+.10, z), (.22, -1, z*1.2), .40, .088, [(-.85, '#4a1e10'), (-.35, '#b8682e')], .30, k=.03)
    f = Dough((-.14, -.36, -.06), (.14, .10, .06), .0095)
    f.egg((0, -.13, 0), (.082, .165, .020), [(-.3, '#fff0d0'), (.0, '#e8a04a')], k=0).rope([(0, .06, .0), (0, -.27, .0)], .012, '#7a3a1e', k=.006, n=0)
    build('Owl', 'lower/owl.glb', [('Body', body_, (0, 0, 0), None, 1.), ('Head', h.skin(7600), (0, .48, .02), None, 1.4), ('Jaw', j.skin(1300), (0, -.19, -.02), 'Head', 1.1),
          ('WingR', w.skin(1700), (.48, .16, .0), None, .9, [('WingL', (-.48, .16, .0), None, True)]), ('Feather', f.skin(260), (0, 0, 0), None, .5)], two_eyes((.240, .090, .365), 'Head'))


def hedgehog():
    """A hedgehog with an apple on its back. Nobody has ever got the apple back."""
    face, spike = [(-.55, '#ffc48a'), (.2, '#ffe8c8')], [(-.2, '#5a1f8a'), (.35, '#b84ad8'), (.80, '#ff9ae8')]
    b = Dough((-.94, -.70, -.92), (.94, 1.02, .74), .0135)
    b.egg((0, -.05, 0), (.470, .440, .430), face)
    b.egg((0, .02, -.12), (.500, .470, .440), '#4a1a78', k=.03)
    # Spikes everywhere but in the face.
    n = 74
    for i in range(n):
        y = 1-2*(i+.5)/n
        a = i*2.39996
        d = np.array([sin(a)*sqrt(1-y*y), y, cos(a)*sqrt(1-y*y)])
        if d[2] > .42 and d[1] < .74 or d[1] < -.62:
            continue
        p = np.array([0, .02, -.12])+d*np.array([.47, .44, .41])
        b.tear(p, d+np.array([0, .12, -.18]), .36 if i % 3 else .28, .088, lambda v, p=p: run(np.linalg.norm(v-p, axis=1)[:, None], [(.02, '#5a1f8a'), (.18, '#b84ad8'), (.34, '#ffc0f0')], 0), .08, k=.02)
    b.egg((0, -.045, .205), (.340, .310, .280), face, k=.04).rope([(0, -.03, .36), (0, -.02, .56)], [.150, .085], face, k=.07).egg((0, -.005, .635), (.080, .068, .062), INK, k=.012)
    for s in (-1, 1):
        b.eye((s*.170, .125, .345), .120, '#ffd8a8')
        b.egg((s*.350, .240, .160), (.105, .115, .060), face, k=.02).egg((s*.350, .238, .200), (.066, .074, .036), ROSE, k=.01)
        b.egg((s*.215, -.505, .175), (.130, .080, .180), '#ffb07a', k=.03)
    b.brow([(.030, .175, .470), (.110, .255, .455), (.225, .305, .365), (.315, .320, .250)], [.034, .054, .052, .020])
    j = Dough((-.36, -.32, -.18), (.36, .18, .56), FINE)
    muzzle(b, j, (0, -.165, .200), (.285, .205, .320), lambda x: -.160+.50*np.abs(x)**1.8, (0, -.15, -.02),
           [(-.200, .11, .034), (-.100, .18, .046), (.010, .11, .034), (.110, .19, .048), (.205, .11, .034)], [(-.150, .13, .038), (-.040, .09, .030), (.065, .14, .040), (.165, .10, .032)], [(-.3, '#ffb87a'), (.0, '#ffe0b8')])
    for s in (-1, 1):
        b.egg((s*.345, -.165, .085), (.150, .215, .240), face, k=.05).egg((s*.215, -.505, .175), (.130, .080, .180), '#ff9a5a', k=.02)
    b.egg((0, -.365, .060), (.330, .150, .300), face, k=.05)
    a = Dough((-.30, -.28, -.30), (.34, .44, .30), .0115)
    a.egg((0, 0, 0), (.225, .205, .225), [(-.2, '#b80a2a'), (.1, '#ff3a4a')]).egg((0, .195, 0), (.060, .040, .060), '#7a1020', k=.03, op=CUT)
    a.rope([(0, .14, 0), (.02, .28, 0)], [.024, .030], '#6a3a1a', k=.01).egg((.13, .275, 0), (.115, .030, .062), '#4ad85a', k=.01, turn=turned(0, 0, .35).T)
    o = Dough((-.72, -.72, -.72), (.72, .72, .72), .0135)
    o.egg((0, 0, 0), (.430, .430, .430), '#4a1a78')
    n = 84
    for i in range(n):
        y = 1-2*(i+.5)/n
        t = i*2.39996
        d = np.array([sin(t)*sqrt(1-y*y), y, cos(t)*sqrt(1-y*y)])
        o.tear(d*.39, d+.25*np.cross(d, [1., 0, 0]), .29, .078, lambda v: run(np.linalg.norm(v, axis=1)[:, None], [(.42, '#5a1f8a'), (.54, '#b84ad8'), (.68, '#ffc0f0')], 0), .08, k=.02)
    build('Hedgehog', 'lower/hedgehog.glb', [('Body', b.skin(10500), (0, 0, 0), None, 1.4), ('Jaw', j.skin(1300), (0, -.15, -.02), 'Body', 1.1), ('Apple', a.skin(900), (.02, .74, -.20), 'Body', .8), ('Ball', o.skin(5200), (0, 0, 0), None, 1.)],
          two_eyes((.170, .125, .345), 'Body'))


def martenitsa():
    """Pizho and Penda, two dolls of white and red wool. People give them away on the first of March. These two were never given to anybody."""
    red, white = [(-.8, '#b80a2a'), (.3, '#ff3048')], [(-.8, '#e0d4e8'), (.3, WHITE)]
    wool = lambda k: lambda c, v, n: c*(1-.13*(.5+.5*np.sin(np.arctan2(v[:, 0], v[:, 2])*k+v[:, 1]*9))[:, None])
    out = []
    for name, mine, other, he in (('Pizho', white, red, True), ('Penda', red, white, False)):
        b = Dough((-.60, -.98, -.44), (.60, .74, .50), .0115)
        b.egg((0, .20, 0), (.330, .310, .290), mine).rope([(0, -.10, 0), (0, -.30, 0)], [.190, .235], mine, k=.04, n=0)
        b.rope(ring(.205, -.055), .050, other, k=.012, n=0).rope(ring(.225, -.300), .056, other, k=.012, n=0)
        if he:
            for s in (-1, 1):
                b.rope([(s*.10, -.34, 0), (s*.15, -.62, .02)], [.130, .112], mine, k=.03, n=0).rope(ring(.118, -.640, .02)[:] if False else [(s*.15+.118*sin(q), -.640, .02+.118*cos(q)) for q in np.linspace(0, tau, 25)], .040, other, k=.01, n=0)
                b.tear((s*.15, -.66, .02), (s*.2, -1, .1), .20, .115, mine, .55, k=.02)
            # A fur hat, as a shepherd wears it.
            b.drum((0, .485, -.02), .280, .235, .130, other, edge=.06, k=.02)
        else:
            b.drum((0, -.52, 0), .400, .225, .230, mine, edge=.07, k=.03).rope(ring(.395, -.700), .056, other, k=.015, n=0).rope(ring(.345, -.560), .034, other, k=.012, n=0)
            # A scarf with a knot under her chin.
            b.egg((0, .265, -.060), (.375, .330, .310), mine, k=.012).rope([(.335*sin(q), .265+.300*cos(q), .085) for q in np.linspace(0, tau, 41)], .036, other, k=.01, n=0)
        for s in (-1, 1):
            b.rope([(s*.19, -.10, .02), (s*.36, -.02, .06), (s*.47, .10, .12)], [.078, .070, .062], mine, k=.03).egg((s*.485, .125, .13), (.082, .082, .082), other, k=.015)
        if not he:
            b.egg((0, .150, .160), (.265, .240, .200), white, k=.02)
        for s in (-1, 1):
            b.eye((s*.120, .225, .245), .098, None)
        ink = '#8a0a2a' if he else INK
        b.brow([(.020, .270, .345), (.080, .325, .330), (.165, .360, .255), (.225, .370, .170)], [.026, .040, .040, .016], ink)
        j = Dough((-.30, -.26, -.14), (.30, .14, .42), .0095)
        muzzle(b, j, (0, .040, .135), (.225, .150, .225), lambda x: .040+.60*np.abs(x)**1.8, (0, .03, -.02),
               [(-.155, .08, .027), (-.070, .13, .034), (.015, .08, .026), (.090, .14, .036), (.165, .08, .027)], [(-.110, .10, .029), (-.025, .07, .024), (.060, .10, .030), (.130, .07, .025)], mine if he else white)
        x = -.52 if he else .52
        out += [(name, b.skin(5200, wool(17)), (x, 0, 0), None, 1.2), (name+'Jaw', j.skin(900, wool(17)), (0, .03, -.02), name, 1.)]
    t = Dough((-.12, -.12, -.16), (.12, .12, .16), .0085)
    for k, c in ((0, RED), (pi, WHITE)):
        t.rope([(.042*cos(q+k), .042*sin(q+k), -.12+.24*q/tau) for q in np.linspace(0, tau, 19)], .046, c, k=.004, n=0)
    p = Dough((-.22, -.22, -.22), (.22, .22, .22), .0095)
    p.egg((0, 0, 0), .165, RED).egg((0, 0, 0), (.172, .172, .060), WHITE, k=.004).egg((0, 0, 0), (.060, .172, .172), WHITE, k=.004)
    build('Martenitsa', 'lower/martenitsa.glb', out+[('Twist', t.skin(420), (0, 0, 0), None, .5), ('Pompom', p.skin(420, wool(9)), (0, 0, 0), None, .5)],
          [('EyeL', (-.120, .225, .245), 'Pizho'), ('EyeR', (.120, .225, .245), 'Pizho'), ('EyeL2', (-.120, .225, .245), 'Penda'), ('EyeR2', (.120, .225, .245), 'Penda')])


def smok():
    """A smok is a snake that has grown old enough for a crown. It guards what lies under the hill."""
    green = [(-.28, '#ffe07a'), (-.08, '#5ae08a'), (.28, '#0a9a72')]
    h = Dough((-.72, -.44, -.66), (.72, .96, .82), .0125)
    h.egg((0, .02, .02), (.460, .320, .480), green).egg((0, -.02, .34), (.390, .230, .270), green, k=.10).egg((0, .02, -.32), (.360, .310, .220), green, k=.06)
    for s in (-1, 1):
        # Fins like ears.
        for k, (l, y) in enumerate(((.36, .30), (.40, .02), (.30, -.26))):
            h.tear((s*.36, .06+.10*y, -.12), (s*1, .45+y, -.35), l, .085, [(-.1, '#ff9a2a'), (.4, '#ffe05a')], .18, k=.03)
        h.eye((s*.225, .195, .300), .132, '#2ab87a')
        h.egg((s*.085, .060, .600), (.026, .034, .024), INK, k=.01, op=CUT)
    h.brow([(.040, .235, .455), (.145, .325, .425), (.285, .385, .290), (.385, .400, .140)], [.036, .060, .058, .022], '#06382e')
    # The crown.
    h.rope(ring(.235, .345, -.060, oval=.92), .058, GOLD, k=.012, n=0)
    for i in range(7):
        a = tau*i/7
        h.tear((.235*sin(a), .350, -.060+.216*cos(a)), (sin(a)*.22, 1, cos(a)*.22), .30 if i % 2 == 0 else .22, .070, [(.35, '#ffb01e'), (.65, '#ffe88a')], .16, k=.012).egg((.285*sin(a), .350, -.060+.264*cos(a)), .042, (RED, '#3ad8ff')[i % 2], k=.006)
        h.egg((.235*sin(a)*1.24, .665 if i % 2 == 0 else .585, -.060+.216*cos(a)*1.24), .038, '#fff6c8', k=.008)
    j = Dough((-.52, -.36, -.26), (.52, .20, 1.10), FINE)
    muzzle(h, j, (0, -.090, .210), (.405, .220, .420), lambda x: -.085+.36*np.abs(x)**1.8, (0, -.08, -.04),
           [(-.300, .10, .034), (-.175, .25, .050), (-.050, .10, .032), (.060, .10, .032), (.180, .25, .050), (.300, .10, .034)], [(-.230, .15, .040), (-.090, .10, .032), (.095, .10, .032), (.235, .15, .040)], [(-.25, '#ffe07a'), (.0, '#7ae89a')], tongue=None)
    # A tongue with two ends.
    j.rope([(0, -.05, .30), (0, -.055, .58), (0, -.10, .74)], [.050, .036, .030], RED, k=.02)
    for s in (-1, 1):
        j.rope([(0, -.10, .73), (s*.06, -.13, .85), (s*.12, -.10, .96)], [.030, .024, .010], RED, k=.012)
    beads = []
    for c, d in (('#0fa878', '#ffe07a'), ('#16b884', '#ffd86a'), ('#ffb42a', '#fff0a0')):
        b = Dough((-.42, -.42, -.30), (.42, .42, .30))
        b.egg((0, 0, 0), (.330, .315, .215), [(-.24, d), (-.05, c)])
        beads.append(b.skin(520))
    t = Dough((-.24, -.24, -.70), (.24, .24, .22), .0115)
    t.rope([(0, 0, .08), (0, .02, -.20), (0, .10, -.50)], [.200, .130, .050], green, k=.03)
    for i in range(3):
        t.egg((0, .10+.02*i, -.50-.06*i), .075-.012*i, GOLD, k=.012)
    build('Smok', 'lower/smok.glb', [('Head', h.skin(7600), (0, 0, 0), None, 1.4), ('Jaw', j.skin(1900), (0, -.08, -.04), 'Head', 1.2)]+[('Bead%d' % i, b, (0, 0, 0), None, .6) for i, b in enumerate(beads)]+[('Tail', t.skin(700), (0, 0, 0), None, .7)],
          two_eyes((.225, .195, .300), 'Head'))


def geode():
    """A stone that has broken open. What grows inside of it is sharp, and it is hungry."""
    stone = [(-.55, '#4a3a8a'), (.0, '#7a66c8'), (.60, '#b0a0f0')]

    def spar(d, at, way, l, r, colour):
        """A crystal: six flat sides and a point."""
        at, way = np.array(at, float), np.array(way, float)
        way /= np.linalg.norm(way)
        side = np.cross(way, [0, 0, 1.]) if abs(way[2]) < .9 else np.cross(way, [0, 1., 0])
        side /= np.linalg.norm(side); up = np.cross(way, side)

        def fn(x, y, z):
            x, y, z = x-at[0], y-at[1], z-at[2]
            h = x*way[0]+y*way[1]+z*way[2]
            a, b = x*side[0]+y*side[1]+z*side[2], x*up[0]+y*up[1]+z*up[2]
            m = np.maximum.reduce([a*cos(q)+b*sin(q) for q in np.linspace(0, tau, 7)[:-1]])
            return np.maximum(np.maximum(m-r, m-r+(h-l*.62)*.62*r/(l*.20)*.55), -h-.02)*.8
        p = at+way*l/2
        w = l/2*np.abs(way)+r*1.6
        return d.field(fn, colour, k=.010, op=ADD, low=p-w-.02, high=p+w+.02, glow=.30)
    pink, violet = [(-.4, '#ff5ad8'), (.3, '#ffa8f4')], [(-.4, '#a04aff'), (.3, '#d8a0ff')]
    q = random.Random(9)
    lip = lambda x: -.080+.05*np.cos(x*9)
    u = Dough((-.76, -.42, -.70), (.76, 1.10, .76), .013)
    u.egg((0, .02, 0), (.620, .580, .560), stone)
    for i in range(20):
        y = 1-1.15*(i+.5)/20
        a = i*2.39996+.4
        d = np.array([sin(a)*sqrt(max(0, 1-y*y)), y, cos(a)*sqrt(max(0, 1-y*y))])
        if d[2] > .45 and d[1] < .55:
            continue
        u.block(d*np.array([.54, .50, .48])+[0, .02, 0], np.array([1, .8, 1])*q.uniform(.10, .17), ('#6a56b8', '#8a76d8', '#5a48a4')[i % 3], edge=.045, k=.05, turn=turned(q.uniform(0, 3), q.uniform(0, 3), q.uniform(0, 3)).T)
    for i, (x, z, l) in enumerate(((-.30, -.05, .30), (-.12, .02, .44), (.08, -.08, .50), (.26, .0, .34), (.0, -.28, .30), (-.24, -.26, .24))):
        spar(u, (x*.9, .50-.25*abs(x), z), (x*.9, 1, z*.8), l, (.075, .090)[i % 2], (pink, violet)[i % 2])
    for s in (-1, 1):
        u.eye((s*.215, .225, .420), .142, '#8a78dc')
    u.brow([(.038, .270, .570), (.140, .365, .545), (.285, .430, .420), (.390, .455, .270)], [.038, .064, .062, .024], '#1c0c50')
    u.field(lambda x, y, z: lip(x)-y, None, k=.02, op=KEEP)
    u.egg((0, -.10, .03), (.520, .170, .470), '#3a0a5a', k=.02, op=CUT)
    for i, x in enumerate(np.linspace(-.42, .42, 8)):
        z = .50*sqrt(max(0, 1-(x/.60)**2))-.02
        spar(u, (x, lip(x)+.07, z), (x*.25+q.uniform(-.12, .12), -1, .12), (.17, .30)[i % 2]+.06, (.040, .056)[i % 2], (pink, violet)[i % 2])
    for i in range(6):
        spar(u, (-.30+.12*i, -.02, q.uniform(-.12, .20)), (q.uniform(-.2, .2), -1, q.uniform(-.2, .2)), q.uniform(.12, .20), .040, (violet, pink)[i % 2])
    d = Dough((-.76, -.72, -.70), (.76, .30, .76), .013)
    d.egg((0, .0, 0), (.600, .540, .545), stone, k=0)
    for i in range(12):
        y = -.95+.80*(i+.5)/12
        a = i*2.39996
        e = np.array([sin(a)*sqrt(max(0, 1-y*y)), y, cos(a)*sqrt(max(0, 1-y*y))])
        d.block(e*np.array([.52, .47, .47]), np.array([1, .8, 1])*q.uniform(.10, .16), ('#5a48a4', '#6a56b8', '#4a3a8a')[i % 3], edge=.045, k=.05, turn=turned(q.uniform(0, 3), q.uniform(0, 3), q.uniform(0, 3)).T)
    d.field(lambda x, y, z: lip(x)-.03-y, None, k=.02, op=CUT)
    d.egg((0, -.12, .03), (.500, .220, .455), '#3a0a5a', k=.02, op=CUT).egg((0, -.300, .12), (.260, .080, .260), TONGUE, k=.02)
    for i, x in enumerate(np.linspace(-.36, .36, 7)):
        z = .48*sqrt(max(0, 1-(x/.58)**2))-.02
        spar(d, (x, lip(x)-.12, z), (x*.2+q.uniform(-.12, .12), 1, .10), (.26, .16)[i % 2]+.05, (.052, .040)[i % 2], (violet, pink)[i % 2])
    for s, z in ((-1, .16), (1, .16), (0, -.26)):
        d.egg((s*.28, -.520, z), (.150, .110, .150), '#4a3a8a', k=.04)
    c = Dough((-.20, -.30, -.20), (.20, .42, .20), FINE)
    spar(c, (0, -.18, 0), (0, 1, 0), .54, .100, [(-.2, '#ff4ad0'), (.3, '#ffc0f8')])
    build('Geode', 'lower/geode.glb', [('Upper', u.skin(8600), (0, 0, 0), None, 1.3), ('Lower', d.skin(4200), (0, 0, 0), None, 1.), ('Shard', c.skin(200), (0, 0, 0), None, .5)], two_eyes((.215, .225, .420), 'Upper'))


if __name__ == '__main__':
    for name in sys.argv[1:] or ['shroom', 'mole', 'mandrake', 'karakondzhul', 'talasam', 'owl', 'hedgehog', 'martenitsa', 'smok', 'geode']:
        globals()[name]()
