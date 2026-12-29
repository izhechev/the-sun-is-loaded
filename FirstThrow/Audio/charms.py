"""What the treasures from the trophy on sound like when they do something. Run with Python 3, no packages needed."""
from studio import BELL, GLASS, PLATE, WOOD, Take, hump, note, render


def helmet():
    cue = Take(1.0, 1201)
    # The visor falls shut.
    cue.sweep(0., .16, .9, [(0., 900.), (.16, 2300.)], hump(.16, .12), .8)
    for at, k in ((.17, 1.), (.215, .45)):
        cue.strike(at, 640., .8*k, PLATE, .16, .8, .0005, .004)
        cue.tick(at, 1.1*k, 1800, 8000, .0013)
        cue.tone(at, .07, .7*k, 260., 150., .010, .002, .02, .3)
    cue.keep("helmet", .6, .07)


def unwrap():
    cue = Take(1.9, 1202)
    # One doll opens, and the next, and the next.
    for i in range(4):
        at, hz = .20*i, 340.*1.26**i
        cue.strike(at, hz, .8-.1*i, WOOD, .045, .7, .0008, .006)
        cue.strike(at+.055, hz*1.34, .5-.06*i, WOOD, .030, .7, .0006, .004)
        cue.sweep(at+.01, .05, .5, [(0., 1400.+300.*i), (.05, 2600.+400.*i)], hump(.05, .02), .7)
    for i, name in enumerate(("G5", "B5", "D6", "G6")):
        cue.strike(.84+.055*i, note(name), .22, BELL, .42, .5, .0012)
    cue.keep("unwrap", 1.1, .12)


def dart():
    cue = Take(.35, 1203)
    cue.strike(0., 520., .8, WOOD, .018, .8, .0004, .003)
    cue.tick(0., .8, 1600, 7000, .0010)
    cue.sing(.004, .14, .20, [(0., 210.), (.14, 170.)], hump(.14, .01), .4, 31., (1., .5, .3))
    cue.keep("dart", .2, .03)


def jackpot():
    cue = Take(1.0, 1204)
    # Three of a kind.
    for i, name in enumerate(("D6", "F#6", "A6", "D7")):
        cue.strike(.05*i, note(name), .34, BELL, .22, .7, .0008)
        cue.tick(.05*i, .35, 3000, 9500, .0009)
    for i in range(9):
        cue.strike(.20+.045*i+.01*cue.rng.random(), cue.rng.uniform(2100., 3600.), .10, GLASS, .06, .6, .0004)
    cue.keep("jackpot", .7, .08)


def coin_cat():
    cue = Take(1.0, 1205)
    # It says thank you, and there is a coin.
    cue.sing(0., .34, .55, [(0., 520.), (.09, 880.), (.34, 610.)], hump(.34, .10), .30, 7., (1., .55, .30, .12))
    cue.strike(.20, note("B6"), .24, BELL, .16, .5, .0008)
    cue.strike(.27, note("E7"), .26, BELL, .34, .5, .0008)
    cue.keep("coin_cat", .6, .07)


def knock_out():
    cue = Take(1.1, 1206)
    # A glove full of horseshoes, and birds afterwards.
    cue.tone(0., .13, 1.5, 210., 74., .018, .001, .035, .5)
    cue.tick(0., 1.1, 700, 4200, .0022)
    cue.strike(.004, 300., .5, WOOD, .03, .7, .0008, .005)
    for i in range(6):
        at = .20+.115*i
        cue.sing(at, .07, .20*(1.-.12*i), [(0., 2100.), (.03, 2900.), (.07, 2300.)], hump(.07, .02), .1, 9., (1., .2))
    cue.keep("knock_out", .5, .06)


def snuff():
    cue = Take(.9, 1207)
    cue.sweep(0., .10, .9, [(0., 2600.), (.10, 700.)], hump(.10, .015), .8)
    cue.wash(.03, .70, 1.0, [(0., 2400.), (.7, 3600.)], [(0., 9000.), (.7, 5600.)], [(0., 0.), (.02, 1.), (.7, 0.)])
    cue.strike(0., 930., .5, PLATE, .09, .6, .0006, .003)
    cue.keep("snuff", .4, .05)


def domino():
    cue = Take(1.0, 1208)
    # One takes the next one with it.
    for i in range(7):
        at = .085*i*(1.-.045*i)
        cue.strike(at, 900.+75.*i, .34+.09*i, WOOD, .014, .9, .0004, .003)
        cue.tick(at, .30+.07*i, 1900, 8000, .0009)
    cue.tone(.47, .10, .8, 230., 120., .014, .002, .03, .3)
    cue.keep("domino", .4, .05)


def pillow():
    cue = Take(.6, 1209)
    cue.tone(0., .15, 1., 150., 82., .03, .004, .05, .2)
    cue.wash(0., .30, 1.2, [(0., 200.)], [(0., 2300.), (.3, 700.)], [(0., 0.), (.012, 1.), (.3, 0.)])
    cue.keep("pillow", .3, .04)


def mirror_back():
    cue = Take(1.4, 1210)
    # Something flies in, and out again the other way.
    cue.sweep(0., .13, 1.1, [(0., 900.), (.13, 3400.)], hump(.13, .11), .8)
    cue.strike(.13, 2090., .42, GLASS, .42, .7, .0006, .003)
    cue.strike(.13, 3130., .20, GLASS, .30, .6, .0006)
    cue.sweep(.14, .30, 1.2, [(0., 3600.), (.30, 700.)], hump(.30, .02), .8)
    cue.keep("mirror_back", .8, .09)


def moon_block():
    cue = Take(1.6, 1211)
    # A very small moon takes a very big blow.
    cue.tone(0., .16, 1.1, 170., 92., .02, .002, .05, .4)
    for name, k in (("D5", .30), ("A5", .24), ("F#6", .15)):
        cue.strike(0., note(name), k, BELL, .62, .4, .0016)
    cue.sing(.05, .5, .22, [(0., 700.), (.5, 420.)], hump(.5, .06), .5, 6., (1., .2))
    cue.keep("moon_block", .9, .12)


def moon_back():
    cue = Take(1.2, 1212)
    for i, name in enumerate(("A4", "D5", "F#5")):
        cue.strike(.10*i, note(name), .22, BELL, .50, .3, .003)
    cue.keep("moon_back", .8, .12)


def hug():
    cue = Take(1.7, 1213)
    # Something soft holds you, and your heart beats again.
    cue.pad(0., 1.5, ("D4", "F#4", "A4", "D5"), .20, .10, let_go=.9)
    for at, k in ((.16, 1.), (.31, .7), (.80, .9), (.95, .6)):
        cue.tone(at, .14, 1.0*k, 84., 52., .03, .006, .05, .2)
    cue.keep("hug", .8, .10)


def gong():
    cue = Take(3.4, 1214)
    cue.tone(0., .5, .9, 118., 92., .1, .003, .3, .4)
    for hz, k, long in ((98., .50, 2.6), (147.3, .42, 2.3), (203.1, .34, 2.0), (281.7, .30, 1.7), (398.4, .24, 1.3), (561.9, .17, 1.0), (802.3, .12, .8), (1190., .08, .6)):
        cue.strike(.0, hz, k, PLATE, long*.42, .5, .004)
    cue.wash(.0, 2.2, .7, [(0., 500.), (.6, 900.)], [(0., 2600.), (.4, 5200.), (2.2, 2200.)], [(0., 0.), (.30, 1.), (2.2, 0.)])
    cue.keep("gong", 1.6, .16)


def snap():
    cue = Take(.8, 1215)
    # You know this one.
    cue.sing(0., .05, .4, [(0., 420.), (.05, 900.)], hump(.05, .04), .2, 9., (1., .5, .3))
    cue.tick(.05, 2.2, 1200, 9500, .0014)
    cue.strike(.05, 780., 1.1, WOOD, .020, .95, .0003, .004)
    cue.strike(.051, 1900., .4, PLATE, .06, .8, .0004, .003)
    cue.sing(.06, .35, .16, [(0., 260.), (.35, 210.)], hump(.35, .01), .8, 27., (1., .6, .4, .2))
    cue.keep("snap", .4, .05)


def skate():
    cue = Take(.9, 1216)
    # Little wheels, very fast.
    cue.sweep(0., .42, 1.4, [(0., 500.), (.14, 1700.), (.42, 700.)], hump(.42, .08), .7, .3, 23.)
    for i in range(12):
        at = .035*i*(1.-.012*i)
        cue.tick(at, .55*(1.-i/14), 700, 4200, .0017)
    cue.tone(0., .07, .7, 210., 130., .012, .002, .02, .3)
    cue.keep("skate", .4, .05)


def drum():
    cue = Take(1.5, 1217)
    # The big one, for the feet.
    for at, k in ((0., 1.), (.13, .45), (.20, .6)):
        cue.tone(at, .34, 1.7*k, 128., 58., .035, .002, .13, .5)
        cue.tick(at, .9*k, 500, 3400, .0026)
        cue.wash(at, .16, .7*k, [(0., 900.)], [(0., 4200.), (.16, 1500.)], [(0., 0.), (.003, 1.), (.16, 0.)])
    cue.keep("drum", .7, .09, drive=1.3)


def dice():
    cue = Take(1.0, 1218)
    # They jump, roll and lie still.
    at, gap = 0., .15
    for i in range(9):
        for k in (0, 1):
            t = at+.022*k*cue.rng.uniform(.5, 1.4)
            cue.strike(t, cue.rng.uniform(1500., 2300.), .5*(1.-.07*i), WOOD, .008, .95, .0003, .002)
            cue.tick(t, .6*(1.-.07*i), 2200, 9000, .0008)
        at += gap; gap *= .74
    cue.strike(.60, note("A5"), .16, BELL, .22, .4, .001)
    cue.keep("dice", .35, .05)


def garlic():
    cue = Take(1.5, 1219)
    # Everybody holds their nose.
    cue.sing(0., .9, .5, [(0., 150.), (.18, 98.), (.5, 128.), (.9, 72.)], hump(.9, .10), 1.4, 11., (1., .7, .5, .3, .2))
    cue.sweep(.05, .9, 1.0, [(0., 420.), (.4, 900.), (.95, 300.)], hump(.9, .15), .7, .5, 9.)
    for i in range(5):
        cue.drop(.10+.14*i, 300.+60.*(i % 3), .28, .05, .4)
    cue.keep("garlic", .5, .06)


def cuckoo():
    cue = Take(1.7, 1220)
    # A little door, and then twice.
    cue.strike(0., 760., .4, WOOD, .012, .8, .0004, .003)
    for at in (.10, .62):
        for start, hz, k in ((0., note("F#5"), .55), (.20, note("D5"), .60)):
            cue.sing(at+start, .20, k, [(0., hz*1.012), (.05, hz), (.20, hz*.992)], [(0., 0.), (.018, 1.), (.14, .8), (.20, 0.)], .12, 5., (1., .10, .16, .03))
            cue.wash(at+start, .18, .18, [(0., hz*.9)], [(0., hz*3.2)], hump(.18, .03))
    cue.keep("cuckoo", .9, .10)


def train():
    cue = Take(2.1, 1221)
    # A whistle, and off it goes.
    for start, long, k in ((0., .16, .8), (.22, .42, 1.)):
        for hz, part in ((note("F#5"), .34), (note("A5"), .28), (note("D6"), .22)):
            cue.sing(start, long, part*k, [(0., hz*.97), (.05, hz), (long, hz*.985)], hump(long, .04), .25, 6., (1., .35, .15))
        cue.wash(start, long, .4*k, [(0., 1800.)], [(0., 7000.)], hump(long, .04))
    at, gap, i = .10, .15, 0
    while at < 1.5:
        cue.tone(at, .06, .55, 150., 96., .012, .002, .02, .4)
        cue.wash(at, .08, .75*(1.-.35*(i % 4 > 0)), [(0., 700.)], [(0., 4600.), (.08, 1800.)], [(0., 0.), (.006, 1.), (.08, 0.)])
        at += gap; gap = max(.068, gap*.93); i += 1
    cue.keep("train", .5, .06)


def solar():
    cue = Take(1.0, 1222)
    # Full.
    cue.sing(0., .30, .26, [(0., 420.), (.30, 1260.)], hump(.30, .24), .1, 5., (1., .3, .12))
    cue.strike(.28, note("E6"), .30, BELL, .36, .5, .001)
    cue.strike(.285, note("B6"), .16, GLASS, .26, .5, .001)
    cue.keep("solar", .6, .08)


if __name__ == "__main__":
    render((helmet, unwrap, dart, jackpot, coin_cat, knock_out, snuff, domino, pillow, mirror_back, moon_block, moon_back, hug, gong, snap,
            skate, drum, dice, garlic, cuckoo, train, solar))
