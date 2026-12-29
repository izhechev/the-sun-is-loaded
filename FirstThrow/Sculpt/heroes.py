# Everybody you can play, as toys. They stand on the origin, about 1.5 high, and look at you. Each has a head that nods and an arm that holds the weapon.
# X right, Y up, Z toward you. Name some to look at only those: python3.13 heroes.py Luna Yana
import sys
from toy import *
from items import star, cone, small_sun
from hands import crescent, bell, bucket, mic, yoyo, puffed

GOLD, CREAM, INK = '#ffc23c', '#fff4dc', '#1a1030'
NECK, SHOULDER = .74, (-.235, .60, .04)       # the arm with the weapon is on your left


def eye(x, y, z, r, iris='#ffb02e', look=(0., 0.), lid=None, droop=.35, slit=False, tilt=0.):
    with coarse(1.2/LEVEL[-1]):       # nobody looks at anything else
        o = ball('Gloss', r, r*1.14, r*.62, '#fffaf0', 24, 16)
        a, b = look[0]*r*.34, look[1]*r*.34
        o += ball('Gloss', r*.62, r*.72, r*.34, iris, 20, 12).move(a, b, r*.36)
        o += ball('Gloss', r*(.17 if slit else .37), r*(.60 if slit else .45), r*.24, INK, 16, 10).move(a, b, r*.53)
        o += ball('Glow', r*.16, r*.17, r*.09, '#ffffff', 10, 7).move(a-r*.24, b+r*.32, r*.70)
        if lid:
            o += ball('Skin', r*1.09, r*1.22, r*.74, lid, 24, 10, low=1-2*droop)
            o += sausage('Skin', [(-r*1.02, r*1.2*(1-2*droop), r*.20), (0, r*1.2*(1-2*droop)-.004, r*.70), (r*1.02, r*1.2*(1-2*droop), r*.20)], r*.10, lid, 8, 10)
        return o.turn(z=tilt).move(x, y, z)


def smile(w, y, z, colour='#7a1a3a', open_=0., bend=.35, deep=.05):
    if open_ <= 0:
        return sausage('Skin', [(w*cos(a), y-w*bend*sin(a), z-deep*abs(cos(a))**2) for a in np.linspace(.15, pi-.15, 12)], w*.085, colour, 8)
    o = ball('Gloss', w, w*open_, .05, colour, 26, 10, high=.05).move(0, y, z-.035)
    o += ball('Gloss', w*.55, w*open_*.42, .036, '#ff7a90', 18, 8).move(0, y-w*open_*.66, z-.012)
    return o+sausage('Skin', [(-w*1.02, y, z-.05), (0, y+.006, z), (w*1.02, y, z-.05)], w*.07, colour, 8, 10)


def cheek(x, y, z, r, colour):
    return ball('Skin', r, r*.70, r*.34, colour, 16, 9).turn(y=.5*(1 if x > 0 else -1)).move(x, y, z)


def shoe(x, colour, sole=CREAM, long=.17, r=.105):
    o = ball('Gloss', r, r*.80, long, colour, 22, 12, low=-.55).move(0, .075, .05)
    return (o+ball('Gloss', r*1.06, .034, long*1.05, sole, 22, 8).move(0, .030, .05)).turn(y=.18 if x > 0 else -.18).move(x, 0, 0)


def legs(colour, w=.105, h=.30, r=.072):
    return pill('Cloth', r, h, colour).move(-w, .06, 0)+pill('Cloth', r, h, colour).move(w, .06, 0)


def arm(points, r, colour, glove, size=.082, finish='Cloth', cuff=None):
    """From the shoulder to the hand. The hand is a ball with a thumb."""
    o = sausage(finish, points, r, colour, 14, 16)
    p, q = np.array(points[-1], float), np.array(points[-2], float)
    d = (p-q)/np.linalg.norm(p-q)
    o += ball('Gloss', size, size*.92, size*.92, glove, 20, 13).move(*(p+d*size*.62))
    o += ball('Gloss', size*.40, size*.52, size*.40, glove, 12, 8).move(*(p+d*size*.9+np.array([size*.55, size*.50, size*.35])))
    if cuff:
        o += ring('Cloth' if cuff != GOLD else 'Gilt', r*1.08, r*.40, cuff, 24, 9).map(lambda v: aimed(v, d)).move(*(p-d*r*.1))
    return o


def aimed(v, d):
    y = np.array(d, float); x = np.cross(y, (0, .3, 1.)); x /= np.linalg.norm(x)
    return v@np.stack([x, y, np.cross(x, y)], 1).T


def rest_arm(colour, glove, r=.062, cuff=None, finish='Cloth', out=.0):
    """The other arm leans on the hip."""
    return arm([(.20, .60, .02), (.37+out, .47, .06), (.27+out, .34, .16)], r, colour, glove, .076, finish, cuff)


HAND = np.array([-.235, -.02, .30])+np.array([-.20, .12, 0])       # where the weapon is, seen from the shoulder


def raised(colour, glove, r=.062, cuff=None, finish='Cloth'):
    return arm([(0, 0, 0), (-.16, -.13, .10), HAND-np.array([.0, .06, .03])], r, colour, glove, .080, finish, cuff)


def person(r, name, body, head, weapon, neck=NECK, shoulder=SHOULDER):
    r.node(name)
    r.node(name+'Head', (0, neck, 0), name)
    r.node(name+'Arm', shoulder, name)
    r.put(body, name); r.put(head, name+'Head'); r.put(weapon, name+'Arm')


def sunny(r):
    suit = two('#4a2ab0', '#8a5cf0', .25, .75)
    body = turned_('Cloth', [(.0, .26), (.17, .27), (.245, .38), (.225, .56), (.150, .70), (.0, .74)], suit, 34, 30)
    body += legs('#4a2ab0')+shoe(-.115, '#12a8b0', '#c4fff0')+shoe(.115, '#12a8b0', '#c4fff0')
    body += ring('Cloth', .150, .058, CREAM, 34, 12).move(0, .690, 0)
    for i in range(9):
        a = tau*i/9
        body += ball('Gloss', .022, .022, .022, '#ff7a4a', 12, 8).move(.205*sin(a), .690, .205*cos(a))
    body += ring('Gilt', .236, .026, GOLD, 36, 9).move(0, .405, 0)+star('Gilt', .062, '#ffe08a', 5, .4).move(0, .405, .262)
    body += rest_arm('#6a48dc', '#1cc4c0', cuff=CREAM)
    head = ball('Gloss', .335, .325, .315, lambda v: mix('#ff9a2c', '#ffe05a', ease(-.30, .24, v[:, 1]+.4*v[:, 2])), 40, 26)
    for i in range(12):
        long = .185 if i % 2 == 0 else .130
        head += cone('Gloss', .060, long, lambda v: mix('#ffb42e', '#ff6a2a', ease(.02, .16, v[:, 1])), .4, 12).move(0, .300, 0).turn(z=tau*i/12)
    head += eye(-.125, .055, .262, .098, '#36b8c4', (.25, 0), '#ffb83a', .30, tilt=-.10)+eye(.125, .055, .262, .098, '#36b8c4', (-.25, 0), '#ffb83a', .30, tilt=.10)
    head += smile(.115, -.085, .300, '#8a2a1a', .72)+cheek(-.225, -.060, .222, .055, '#ff7a5a')+cheek(.225, -.060, .222, .055, '#ff7a5a')
    held = raised('#6a48dc', '#1cc4c0', cuff=CREAM)+(small_sun(.115, '#ff9a2a', '#fff0a0', 'Glow', 10)+ring('Gilt', .122, .020, GOLD, 32, 9).turn(x=pi/2)).move(*(HAND+np.array([0, .13, .05])))
    person(r, 'Sunny', body, head.move(0, .33, 0), held)


def luna(r):
    gown = two('#1c1f86', '#5a6cf0', .10, .75)
    body = turned_('Cloth', [(.0, .10), (.30, .11), (.325, .14), (.27, .30), (.185, .52), (.145, .68), (.0, .73)], gown, 38, 30)
    body += shoe(-.115, '#cfe0ff', '#ffffff', .15, .09)+shoe(.115, '#cfe0ff', '#ffffff', .15, .09)
    for i in range(18):
        a = tau*i/18
        body += ball('Cloth', .046, .042, .046, '#ffffff' if i % 2 else '#e2eaff', 12, 8).move(.300*cos(a), .135, .300*sin(a))
    dice = np.random.default_rng(4)
    for i in range(9):
        a = -1.25+2.5*i/8; y = .24+.36*dice.random()
        k = np.interp(y, [.14, .30, .52, .68], [.325, .27, .185, .145])
        body += star('Glow', .020+.012*(i % 2), '#fff0a8', 5, .4).turn(x=-.25).move(0, 0, k+.006).turn(y=a).move(0, y, 0)
    for i in range(12):
        a = tau*i/12
        body += ball('Cloth', .046, .044, .046, '#ffffff' if i % 2 else '#e2eaff', 12, 8).move(.135*cos(a), .690, .135*sin(a))
    body += rest_arm('#4450d4', '#8fa6ff', cuff='#ffffff')
    head = ball('Skin', .300, .300, .285, lambda v: mix('#a9bcff', '#f2f6ff', ease(-.28, .20, v[:, 1]+.5*v[:, 2])), 38, 24)
    # The moon she wears: it runs around the back of her head and ends in two points, and a star hangs from the upper one.
    q = np.linspace(-2.05, 2.25, 40)
    moon = sausage('Glow', [(-.055+.335*cos(a), .035+.355*sin(a), -.05-.03*cos(a)) for a in q], [.010+.120*max(0, cos((a-.10)/2.15*pi/2))**.8 for a in q], lambda v: mix('#fff6c4', '#ffd36a', ease(-.1, .4, v[:, 0])), 18)
    head += moon.size(1, 1, 1.15)
    tip = np.array([-.055+.335*cos(2.25), .035+.355*sin(2.25), -.03])
    head += sausage('Cloth', [tuple(tip), tuple(tip+np.array([-.045, -.10, .02]))], .007, '#ffffff', 6)+star('Glow', .050, '#fff0a0', 5, .5).move(*(tip+np.array([-.050, -.150, .025])))
    head += eye(-.115, .030, .238, .086, '#5a78ff', (.2, -.2), '#8fa4f4', .56)+eye(.115, .030, .238, .086, '#5a78ff', (-.2, -.2), '#8fa4f4', .56)
    head += smile(.085, -.110, .280, '#4a3a9a', bend=.42)+cheek(-.180, -.112, .208, .044, '#ff9ad0')+cheek(.180, -.112, .208, .044, '#ff9ad0')
    held = raised('#4450d4', '#8fa6ff', cuff='#ffffff')+crescent().size(.86).turn(z=.35).move(*(HAND+np.array([-.02, .15, .05])))
    person(r, 'Luna', body, head.move(0, .305, 0), held)


def shaggy(rows, at, n, long, low, high, seed=0, size=.045):
    """A coat of tufts. `at` gives the radius for each height, from the top down."""
    dice = np.random.default_rng(seed); o = Shape()
    for j, (y, k) in enumerate(at):
        for i in range(n):
            a = tau*(i+.5*(j % 2))/n+.06*dice.normal()
            l = long*(.85+.3*dice.random())
            t = turned_('Cloth', [(0, 0), (size, l*.10), (size*1.05, l*.42), (size*.62, l*.80), (size*.20, l), (0, l*1.01)], two(low, high, l*.15, l), 9, 12).size(1, 1, .62).turn(x=pi-.40+.08*dice.normal()).move(0, 0, k)
            o += t.turn(y=a).move(0, y, 0)
    return o


def zvanko(r):
    body = turned_('Cloth', [(.0, .10), (.24, .12), (.29, .25), (.25, .48), (.16, .68), (.0, .72)], '#8a5228', 26, 20)
    body += shaggy(6, [(.70, .120), (.61, .185), (.51, .230), (.41, .262), (.31, .282), (.20, .285)], 13, .215, '#7a4420', '#e2a45c', 2, .066)
    body += shoe(-.125, '#d8324a', '#fff0d4', .17, .10)+shoe(.125, '#d8324a', '#fff0d4', .17, .10)
    belt = ring('Cloth', .300, .034, '#d8324a', 40, 10).move(0, .345, 0)
    for i in range(7):
        a = -1.35+2.7*i/6
        b = turned_('Gilt', [(.0, .035), (.034, .025), (.046, -.02), (.056, -.055), (.050, -.060), (.0, -.058)], two('#e08a24', '#ffd45c', -.05, .03), 18, 14)
        belt += (b+ball('Gloss', .014, .014, .014, '#7a3a24', 10, 7).move(0, -.066, 0)).turn(z=.12*(-1)**i).move(0, .300, .335).turn(y=a)
    body += belt+rest_arm('#a8622c', '#c47a3c', .070, '#fff0d0', out=.05)
    head = ball('Skin', .285, .300, .265, lambda v: mix('#a81e34', '#f0485a', ease(-.25, .20, v[:, 1]+.4*v[:, 2])), 36, 22)
    # The painted mask: white around the eyes, a zigzag grin, dots on the forehead.
    for s in (-1, 1):
        head += ball('Skin', .118, .132, .055, '#fff4e0', 24, 12).turn(y=.30*s).move(.120*s, .050, .222)
        head += eye(.118*s, .045, .252, .082, '#ffb02e', (-.2*s, 0), '#c42a40', .34, tilt=.22*s)
        head += sausage('Skin', [(.030*s, .150, .285), (.115*s, .205, .262), (.215*s, .180, .195)], [.020, .030, .012], '#fff4e0', 10, 12)
        horn = [(.150*s, .235, -.02), (.285*s, .330, -.05), (.370*s, .470, -.02), (.350*s, .610, .06), (.255*s, .680, .13)]
        head += sausage('Bone', horn, [.078, .070, .055, .036, .008], lambda v: np.where((np.floor((v[:, 1]+.25*abs(v[:, 0]))*17) % 2 == 0)[:, None], rgb('#fff0d0'), rgb('#e8b878')), 14, 26)
    head += ball('Skin', .150, .070, .040, '#fff4e0', 26, 10).move(0, -.115, .246)
    head += sausage('Skin', [(-.115+.0384*i, -.118+(.022 if i % 2 else -.022), .286-.9*(-.115+.0384*i)**2) for i in range(7)], .0105, '#2a1020', 7)
    for i, (x, y) in enumerate(((0, .165), (-.045, .125), (.045, .125), (0, .235))):
        head += ball('Gloss', .018, .018, .010, '#ffd23e', 10, 7).move(x, y, sqrt(max(0, 1-(x/.285)**2-(y/.300)**2))*.265+.002)
    dice = np.random.default_rng(8)
    for i in range(16):
        a = -1.05+2.1*(i % 8)/7; k = i//8
        l = .20+.10*cos(a)+.03*dice.random()
        lock = turned_('Cloth', [(0, 0), (.050, l*.12), (.052, l*.5), (.030, l*.85), (.0, l)], two('#fff8ea', '#f6d8a4', 0, l), 9, 10)
        head += lock.turn(x=pi-.16-.16*k, z=.10*dice.normal()).move(0, -.170-.03*k, .232-.035*k).turn(y=a)
    head += shaggy(3, [(.285, .05), (.235, .16), (.15, .235)], 11, .17, '#7a4420', '#e2a45c', 5, .058).turn(x=-.42)
    held = raised('#a8622c', '#c47a3c', .070, '#fff0d0')+bell().size(.95).turn(z=-.10).move(*(HAND+np.array([-.03, -.10, .07])))
    person(r, 'Zvanko', body, head.move(0, .305, 0), held)


def poppy(r):
    coat = two('#a81238', '#ff4a5e', .25, .72)
    body = turned_('Cloth', [(.0, .25), (.215, .26), (.245, .33), (.215, .54), (.150, .69), (.0, .73)], coat, 34, 28)
    body += legs('#2c2260', h=.27)+shoe(-.115, '#1c1650', '#ffffff', .16, .095)+shoe(.115, '#1c1650', '#ffffff', .16, .095)
    body += ring('Gilt', .232, .016, GOLD, 36, 8).move(0, .285, 0)+ring('Cloth', .142, .036, '#ffffff', 30, 10).move(0, .690, 0)
    for s in (-1, 1):
        for i in range(3):
            y = .37+.095*i; k = np.interp(y, [.33, .54, .69], [.247, .217, .152])
            body += ball('Gilt', .023, .023, .014, '#ffe08a', 14, 8).move(.070*s, y, sqrt(max(0, k*k-.0049))+.004)
        body += ball('Gilt', .075, .024, .062, GOLD, 20, 8).move(.190*s, .640, 0)
    body += rest_arm('#e02a4c', '#ffffff', cuff=GOLD)
    head = ball('Skin', .285, .290, .270, lambda v: mix('#ffb890', '#ffe6cc', ease(-.26, .18, v[:, 1]+.5*v[:, 2])), 36, 22)
    # Her hair has popped.
    for i in range(34):
        y = .235-.013*i; a = i*2.39996
        k = sqrt(max(0, 1-(y/.30)**2))
        x, z = k*.285*cos(a), k*.270*sin(a)
        if z > .045 and y < .165 and abs(x) < .235:
            continue
        s = 1.55+.35*(i % 3)*.5
        head += puffed(i % 5).size(s).turn(x=i, y=i*1.7).move(x*1.06, y+.02, z*1.06-.01)
    hat = turned_('Cloth', [(.0, .0), (.165, .002), (.176, .03), (.166, .135), (.150, .150), (.0, .152)], two('#c01840', '#ff5068', 0, .14), 34, 18)
    hat += ring('Gilt', .176, .016, GOLD, 36, 8).move(0, .028, 0)+ring('Gilt', .168, .010, GOLD, 36, 7).move(0, .128, 0)+star('Gilt', .042, '#ffe08a', 5, .4).move(0, .080, .176)
    head += hat.turn(z=-.24, x=.05).move(.075, .275, .02)
    head += eye(-.108, .020, .226, .083, '#a8622c', (.2, .1), '#ffc49c', .22)+eye(.108, .020, .226, .083, '#a8622c', (-.2, .1), '#ffc49c', .22)
    head += smile(.080, -.098, .262, '#8a1a34', .85)+cheek(-.186, -.066, .196, .046, '#ff8a80')+cheek(.186, -.066, .196, .046, '#ff8a80')
    for x, y in ((-.150, -.030), (-.118, -.052), (.150, -.030), (.118, -.052)):
        head += ball('Skin', .0085, .0085, .005, '#d8845a', 8, 6).move(x, y-.012, .262-.35*abs(x))
    held = raised('#e02a4c', '#ffffff', cuff=GOLD)+bucket().size(.88).turn(z=.08).move(*(HAND+np.array([-.02, .16, .06])))
    person(r, 'Poppy', body, head.move(0, .300, 0), held)


def echo(r):
    hood = two('#3a1f8a', '#8a5cf0', .22, .72)
    body = turned_('Cloth', [(.0, .23), (.235, .24), (.285, .30), (.275, .46), (.215, .64), (.130, .71), (.0, .72)], hood, 34, 28)
    body += legs('#1c1438', .125, .26, .088)+shoe(-.135, '#ffffff', '#ff5aa0', .20, .120)+shoe(.135, '#ffffff', '#ff5aa0', .20, .120)
    body += bun('Cloth', .27, .13, .06, '#5a36c4', .8).move(0, .345, .262)+ring('Cloth', .150, .052, '#5a36c4', 32, 11).size(1, 1, 1).turn(x=.20).move(0, .690, -.01)
    # A gold chain, and what hangs on it.
    q = np.linspace(-1.15, 1.15, 17)
    for i, a in enumerate(q):
        body += ring('Gilt', .023, .0088, GOLD, 14, 7).turn(x=pi/2 if i % 2 else .3, z=a).move(.150*sin(a), .665-.155*cos(a)**1.4, .195+.075*cos(a))
    body += star('Gilt', .066, '#ffe08a', 5, .4).move(0, .455, .295)
    body += rest_arm('#6a42dc', '#33264e', .078, out=.05)
    head = bun('Gloss', .78, .47, .30, two('#33237a', '#6a4ee0', -.24, .24), .42, 9)
    head += bun('Gloss', .70, .39, .06, '#241a5c', .7, 7).move(0, 0, .135)
    for s in (-1, 1):
        # His eyes are loudspeakers.
        cup = ring('Gilt', .142, .020, GOLD, 40, 9).turn(x=pi/2)
        cup += ball('Gloss', .134, .134, .036, '#150e34', 32, 10)
        for k in (.104, .074):
            cup += ring('Gloss', k, .009, '#4a3aa0', 32, 7).turn(x=pi/2).move(0, 0, .030)
        head += cup.move(.222*s, .020, .165)
        head += eye(.222*s, .020, .185, .062, '#ff5aa0', (-.15*s, .05), '#5a40c8', .32, tilt=.16*s)
    # And a cassette is his mouth.
    head += bun('Gloss', .215, .155, .05, '#fff0d4', .5, 7).move(0, -.030, .165)+bun('Gloss', .150, .062, .05, '#241a5c', .7, 6).move(0, -.012, .176)
    for s in (-1, 1):
        head += ring('Gilt', .021, .008, '#ffffff', 16, 7).turn(x=pi/2).move(.042*s, -.012, .204)
    for i in range(7):
        h = (.030, .052, .040, .066, .046, .058, .034)[i]
        head += bun('Glow', .022, h, .02, '#5affd0' if i % 2 else '#ffd23e', .8, 4).move(-.078+.026*i, -.158+h/2, .172)
    head += sausage('Gilt', [(-.27, .215, 0), (-.27, .330, 0), (.27, .330, 0), (.27, .215, 0)], .026, GOLD, 11, 26)
    head += sausage('Gilt', [(.335, .20, -.05), (.455, .52, -.07)], .009, '#ffe9b0', 7)+ball('Glow', .026, .026, .026, '#ff4a7a', 12, 8).move(.458, .530, -.07)
    for i in range(4):
        head += ball('Gloss', .022, .016, .022, ('#ff5aa0', '#ffd23e', '#5ae0ff', '#5affa0')[i], 12, 8).move(-.10+.066*i, .238, .06)
    held = raised('#6a42dc', '#33264e', .078)+mic().size(.92).turn(x=-.10, z=-.42).move(*(HAND+np.array([.05, .13, .06])))
    person(r, 'Echo', body, head.move(0, .275, 0), held)


def knit(low, high, tall, at=0.):
    return lambda v: np.where((np.floor((v[:, 1]-at)/tall) % 2 == 0)[:, None], rgb(low), rgb(high))


def yana(r):
    body = turned_('Cloth', [(.0, .24), (.21, .25), (.245, .33), (.220, .52), (.150, .68), (.0, .72)], knit('#ff6aa4', '#ffd27a', .078, .24), 34, 60)
    body += legs('#e8762a', h=.27)+shoe(-.110, '#ff8a3a', '#fff0d4', .15, .092)+shoe(.110, '#ff8a3a', '#fff0d4', .15, .092)
    body += ring('Cloth', .150, .060, '#36c8c0', 34, 11).move(0, .690, 0)+sausage('Cloth', [(.10, .68, .17), (.155, .56, .25), (.150, .43, .275)], [.05, .052, .056], knit('#36c8c0', '#c4fff0', .05), 12, 20).size(1, 1, .8).move(0, 0, .04)
    tail = [(.05, .32, -.20), (.18, .24, -.38), (.40, .34, -.44), (.46, .58, -.38), (.36, .74, -.32)]
    body += sausage('Cloth', tail, [.055, .062, .068, .066, .030], lambda v: np.where((np.floor((v[:, 1]*1.3+v[:, 0])*8) % 2 == 0)[:, None], rgb('#ff9a3c'), rgb('#e8661c')), 14, 40)
    body += rest_arm('#ff6aa4', '#ff9ac4', .064, '#fff6e0')
    head = ball('Cloth', .315, .275, .270, lambda v: mix('#e8661c', '#ffb45a', ease(-.24, .16, v[:, 1]+.5*v[:, 2])), 38, 22)
    head += ball('Cloth', .125, .080, .070, '#fff0dc', 24, 12).move(0, -.105, .222)
    head += ball('Gloss', .030, .021, .020, '#ff5a8a', 14, 8).move(0, -.062, .284)
    head += sausage('Skin', [(-.066, -.118, .276), (-.030, -.136, .290), (0, -.092, .292), (.030, -.136, .290), (.066, -.118, .276)], .0085, '#7a2a1a', 7, 20)
    for s in (-1, 1):
        head += eye(.122*s, .022, .226, .088, '#5ad84a', (-.2*s, 0), '#f08a34', .30, True, .16*s)
        for k in range(3):
            head += sausage('Skin', [(.105*s, -.088-.020*k, .262), (.235*s, -.070-.040*k, .250), (.345*s, -.062-.062*k, .190)], [.0075, .006, .003], '#fff8ec', 6, 10)
        for k in range(2):
            head += sausage('Cloth', [(.215*s, -.010-.055*k, .196), (.300*s, .010-.060*k, .080)], [.010, .016], '#c84a10', 7, 6)
        # Her ears stick out of the hat.
        ear = cone('Cloth', .092, .205, '#ff9a3c', .25, 14).size(1, 1, .62)+cone('Cloth', .056, .140, '#ff9ac4', .25, 12).size(1, 1, .5).move(0, .010, .034)
        head += ear.turn(z=-.42*s).move(.205*s, .215, .02)
    cap = ball('Cloth', .318, .285, .278, knit('#ff5a9a', '#ffe9f4', .060, .02), 40, 30, low=.36).move(0, .018, -.012)
    for i in range(26):
        a = tau*i/26
        cap += pill('Cloth', .030, .088, '#ffffff' if i % 2 else '#ffd0e6', 10, 4).move(.302*cos(a), .075, .262*sin(a)-.012)
    cap += ball('Cloth', .078, .074, .078, '#ffffff', 20, 13).move(0, .345, -.02)
    for i in range(20):
        y = 1-2*(i+.5)/20; a = i*2.39996; k = sqrt(1-y*y)
        cap += ball('Cloth', .027, .027, .027, '#ffffff' if i % 2 else '#ffd0e6', 9, 6).move(.070*k*cos(a), .345+.068*y, -.02+.070*k*sin(a))
    head += cap
    held = raised('#ff6aa4', '#ff9ac4', .064, '#fff6e0')
    top = HAND+np.array([-.01, .03, .06])
    held += sausage('Cloth', [tuple(top), tuple(top+np.array([-.02, -.20, .02]))], .0075, '#fffbe8', 6)+yoyo().size(.80).turn(y=.35).move(*(top+np.array([-.02, -.30, .03])))
    person(r, 'Yana', body, head.move(0, .290, 0), held)


HEROES = {'Sunny': sunny, 'Luna': luna, 'Zvanko': zvanko, 'Poppy': poppy, 'Echo': echo, 'Yana': yana}

if __name__ == '__main__':
    some = sys.argv[1:]
    room = Room('figures')
    with coarse(.62):
        for name in some or HEROES:
            HEROES[name](room)
    room.write('heroes/figures.glb' if not some else '/tmp/figures.glb', samples=24)
