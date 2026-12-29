"""Bai Penko on a bad day: his voice, his till and everything that falls off his shelves. Run with Python 3, no packages needed."""
from dens import clink
from fair import boing, squeak
from lower import thud
from studio import BARS, BELL, IRON, PLATE, SHELL, WOOD, Take, hump, note, render
from umbra import growl, rubble


def shout(cue, at, words, low, level, gap=.15):
    """He talks to you, and you can't make out a word, only that he is right: (pitch, mouth, length) for each syllable."""
    t = at
    for hz, mouth, long in words:
        growl(cue, t, long, level, [(0., low*hz*.92), (long*.3, low*hz*1.12), (long, low*hz*.86)], hump(long, long*.28), [(0., mouth*.55), (long*.35, mouth), (long, mouth*.6)], 26.)
        t += long+gap*.35


def paper(cue, at, long, level, low=900., high=7000.):
    cue.wash(at, long, level, [(0., low)], [(0., high*.6), (long*.5, high), (long, high*.6)], hump(long, long*.4))
    cue.embers(at, at+long, int(70*long)+3, level*.16, 1., 1.)


def penko_wake():
    cue = Take(2.7, 1601)
    # The shutter rattles, and then he tells you what he thinks of you.
    for i in range(12):
        cue.strike(.03*i+.02*cue.rng.random(), 340.+cue.rng.uniform(-60., 160.), .34, IRON, .05, .6, .0006, .008)
    thud(cue, .42, 1.3, 96., .10)
    shout(cue, .72, ((1., 900., .16), (1.25, 1500., .20), (.95, 700., .13), (1.4, 1700., .34), (1.05, 1000., .15), (.82, 600., .30)), 104., .95)
    cue.keep("penko_wake", .8, .10)


def penko_roar():
    cue = Take(2.1, 1602)
    growl(cue, 0., 1.45, 1.1, [(0., 92.), (.25, 190.), (1.0, 172.), (1.45, 88.)], [(0., 0.), (.12, 1.), (1.0, .85), (1.45, 0.)], [(0., 600.), (.3, 1900.), (1.0, 1600.), (1.45, 500.)], 31.)
    growl(cue, .02, 1.3, .5, [(0., 184.), (.3, 372.), (1.3, 180.)], hump(1.3, .3), [(0., 900.), (.3, 2600.), (1.3, 900.)], 37., 1.02)
    # The kettle in his head boils over.
    cue.sing(.30, 1.3, .16, [(0., 1500.), (.3, 2350.), (1.3, 2100.)], hump(1.3, .5), .35, 7., (1., .2, .06))
    cue.wash(.30, 1.4, .34, [(0., 2200.)], [(0., 9000.)], hump(1.4, .5))
    cue.keep("penko_roar", .9, .10)


def penko_grunt():
    cue = Take(.7, 1603)
    shout(cue, 0., ((1.2, 1100., .14), (.86, 700., .24)), 100., .9)
    cue.keep("penko_grunt", .35, .06)


def penko_ow():
    cue = Take(.9, 1604)
    cue.strike(0., 330., .8, WOOD, .04, .5, .0005, .005); paper(cue, 0., .10, .9)
    growl(cue, .05, .42, .9, [(0., 150.), (.10, 250.), (.42, 120.)], hump(.42, .09), [(0., 900.), (.10, 2100.), (.42, 700.)], 30.)
    cue.keep("penko_ow", .4, .06)


def penko_choke():
    cue = Take(2.2, 1605)
    # A hiss, as when you put out a cigar in a glass, and then he coughs.
    cue.wash(0., .7, .9, [(0., 1600.), (.7, 2600.)], [(0., 9000.), (.7, 6000.)], [(0., 0.), (.02, 1.), (.7, 0.)])
    cue.drop(.02, 380., .5, .04, .8)
    for i, at in enumerate((.42, .74, 1.02, 1.36, 1.60)):
        k = 1.-.13*i
        growl(cue, at, .19, .95*k, [(0., 170.), (.05, 210.), (.19, 96.)], hump(.19, .035), [(0., 800.), (.05, 1700.), (.19, 600.)], 41.)
        cue.air(at, .10, .9*k, 500, 4200, .03)
    cue.keep("penko_choke", .5, .07)


def penko_tear():
    cue = Take(.75, 1611)
    paper(cue, 0., .34, 1.1, 1200., 8000.)
    for i in range(22):
        cue.tick(.02+.014*i, .30, 2500, 9000, .0007)
    cue.air(.36, .05, .9, 1500, 8000, .012)
    cue.keep("penko_tear", .3, .05)


def penko_roll():
    cue = Take(1.3, 1612)
    thud(cue, .02, .9, 120., .07)
    for i in range(9):
        cue.tone(.10+.105*i, .10, .34*(1.-.07*i), 150., 104., .02, .004, .035, .2)
    paper(cue, .06, 1.1, .55, 500., 4200.)
    cue.keep("penko_roll", .4, .06)


def penko_sale():
    cue = Take(1.8, 1613)
    # Attention, dear customers.
    for i, name in enumerate(("D5", "A5", "F#5")):
        cue.strike(.02+.19*i, note(name), .42, BARS, .30, .4, .002, .002)
        cue.sing(.02+.19*i, .30, .12, [(0., note(name))], [(0., 0.), (.01, 1.), (.30, 0.)], 0., 5., (1., .4, .2))
    for i in range(3):
        cue.strike(.62+.05*i, 2300.+300.*i, .12, IRON, .05, .7, .0004, .006)
    cue.keep("penko_sale", .9, .12)


def penko_swap():
    cue = Take(.8, 1614)
    for at, hz in ((0., 420.), (.085, 540.)):
        cue.strike(at, hz, .8, WOOD, .03, .6, .0004, .005)
        cue.sweep(at, .20, .8, [(0., 700.), (.2, 2600.)], hump(.2, .06), .9)
    cue.sing(.18, .24, .22, [(0., 500.), (.24, 760.)], hump(.24, .06), 0., 5., (1., .6, .4, .2))
    cue.keep("penko_swap", .35, .05)


def penko_crash():
    cue = Take(2.0, 1615)
    thud(cue, 0., 2.0, 88., .14); cue.air(0., .16, 2.0, 90, 3000, .045)
    for i in range(16):
        at = .015+.62*cue.rng.random()**1.7
        body = (WOOD, PLATE, IRON, SHELL)[i % 4]
        cue.strike(at, cue.rng.uniform(260., 1700.), .42*(1.-.7*at), body, cue.rng.uniform(.04, .10), .6, .0005, .006)
    for i in range(5):
        cue.tone(.30+.17*i, .09, .30*(1.-.16*i), 330.-30.*i, 250., .015, .002, .03, .2)
    rubble(cue, .02, .5, 12, .16)
    cue.keep("penko_crash", .8, .09)


def penko_crank():
    cue = Take(1.0, 1616)
    for i in range(9):
        cue.strike(.02+.058*i, 1100.+45.*i, .30, IRON, .014, .75, .0003, .006); cue.tick(.02+.058*i, .30, 1500, 7000, .0009)
    cue.sing(.05, .55, .07, [(0., 190.), (.55, 330.)], hump(.55, .4), 0., 5., (1., .6, .45, .3))
    cue.keep("penko_crank", .3, .05)


def penko_drawer():
    cue = Take(1.7, 1617)
    # Ka-ching.
    cue.strike(0., 190., 1.0, WOOD, .05, .4, .0005, .005); cue.tone(0., .16, 1.1, 150., 62., .03, .0014, .06, .3)
    cue.strike(.055, note("A6"), .50, BELL, .42, .6, .0005, .002); cue.strike(.058, note("E7"), .26, BELL, .30, .6, .0005, .002)
    boing(cue, .02, 150., .5, .5, .30)
    for i in range(12):
        clink(cue, .06+.45*cue.rng.random(), .16, cue.rng.uniform(3300., 5200.))
    cue.strike(.60, 240., .6, WOOD, .04, .4, .0005, .005)
    cue.keep("penko_drawer", .8, .10)


def penko_throw():
    cue = Take(.55, 1618)
    cue.sweep(0., .26, 1.2, [(0., 600.), (.12, 2400.), (.26, 1300.)], hump(.26, .09), .8, .4, 38.)
    for i in range(3):
        cue.strike(.05+.05*i, 3100.+300.*i, .10, PLATE, .03, .6, .0004, .006)
    cue.keep("penko_throw", .25, .05)


def penko_whizz():
    cue = Take(.6, 1619)
    cue.sweep(0., .40, 1.3, [(0., 1400.), (.2, 3400.), (.40, 1100.)], hump(.40, .18), 1.1, .6, 53.)
    cue.keep("penko_whizz", .25, .05)


def penko_inhale():
    cue = Take(2.5, 1621)
    # A very long breath, and the tip of the cigar crackles.
    cue.wash(0., 2.3, .9, [(0., 260.), (2.3, 620.)], [(0., 1100.), (1.8, 4600.), (2.3, 5200.)], [(0., 0.), (.4, .55), (2.0, 1.), (2.3, 0.)])
    cue.sing(.2, 2.0, .06, [(0., 210.), (2.0, 420.)], hump(2.0, 1.7), .3, 6., (1., .5, .3))
    cue.embers(.2, 2.3, 130, .26, .8, 1.6)
    cue.keep("penko_inhale", .4, .05)


def penko_blow():
    cue = Take(1.9, 1622)
    cue.wash(0., 1.6, 1.3, [(0., 160.), (1.6, 90.)], [(0., 3600.), (.2, 5200.), (1.6, 900.)], [(0., 0.), (.05, 1.), (.7, .7), (1.6, 0.)])
    growl(cue, 0., .9, .35, [(0., 120.), (.9, 70.)], hump(.9, .1), [(0., 1200.), (.9, 400.)], 21.)
    cue.keep("penko_blow", .6, .07)


def penko_fan():
    cue = Take(3.0, 1623)
    # A fan that starts, runs and hums.
    cue.sing(0., 2.8, .10, [(0., 60.), (.6, 142.), (2.8, 146.)], [(0., 0.), (.5, 1.), (2.4, .9), (2.8, 0.)], .05, 11., (1., .7, .5, .35, .2))
    t = 0.
    gap = .16
    while t < 2.7:
        cue.wash(t, gap*.9, .55, [(0., 300.)], [(0., 2400.)], hump(gap*.9, gap*.4))
        t += gap
        gap = max(.062, gap*.93)
    cue.keep("penko_fan", .4, .05)


def penko_cough():
    cue = Take(1.0, 1624)
    # This time it is you.
    for i, at in enumerate((0., .24, .43)):
        k = 1.-.2*i
        growl(cue, at, .15, .8*k, [(0., 230.), (.04, 270.), (.15, 150.)], hump(.15, .03), [(0., 1000.), (.04, 2300.), (.15, 900.)], 44.)
        cue.air(at, .08, .8*k, 700, 5200, .025)
    cue.keep("penko_cough", .35, .05)


def penko_fall():
    cue = Take(4.6, 1631)
    # He swells, and the air goes out of him, all over the room, and he sits down.
    squeak(cue, 0., 1.05, .30, 150., 520., 33.)
    cue.wash(0., 1.1, .30, [(0., 200.)], [(0., 900.), (1.1, 2600.)], hump(1.1, .95))
    cue.air(1.10, .06, 1.6, 300, 7000, .016)
    points, loud = [(0., 700.)], [(0., 0.), (.04, 1.)]
    for i in range(1, 9):
        points.append((.24*i, (1250., 640., 1120., 560., 930., 470., 720., 300.)[i-1])); loud.append((.24*i, .95-.09*i))
    loud.append((2.1, 0.))
    cue.sing(1.12, 2.1, .30, points, loud, .9, 23., (1., .7, .5, .35, .25, .15))
    cue.wash(1.12, 2.1, .7, [(0., 900.), (2.1, 500.)], [(0., 8000.), (2.1, 3000.)], loud)
    thud(cue, 3.36, 1.0, 110., .08); cue.strike(3.37, 260., .6, WOOD, .05, .4, .0006, .005)
    shout(cue, 3.66, ((.95, 600., .18), (.74, 420., .34)), 84., .45)
    cue.keep("penko_fall", .9, .10)


def room_16():
    cue = Take(3.0, 1641)
    # A bulb hums, a tin rolls away, and somebody at the back mutters numbers.
    cue.sing(0., 2.7, .05, [(0., 98.)], hump(2.7, .4), 0., 5., (1., .8, .7, .5, .4, .3))
    for i in range(13):
        cue.strike(.10+.095*i*(1.+.035*i), 820.-14.*i, .20*(1.-.055*i), PLATE, .035, .5, .0006, .006)
    shout(cue, 1.05, ((1., 520., .11), (1.1, 620., .10), (.9, 480., .13), (1.15, 640., .10), (.95, 500., .11), (.8, 420., .22)), 82., .40, .10)
    cue.keep("room_16", 1.2, .13)


if __name__ == "__main__":
    render((penko_wake, penko_roar, penko_grunt, penko_ow, penko_choke, penko_tear, penko_roll, penko_sale, penko_swap, penko_crash, penko_crank, penko_drawer,
            penko_throw, penko_whizz, penko_inhale, penko_blow, penko_fan, penko_cough, penko_fall, room_16))
