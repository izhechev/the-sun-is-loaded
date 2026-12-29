"""Torbalan, the first boss of the Lower World, and the place under the bed. Run with Python 3, no packages needed."""
from math import sin, tau

from fair import boing, squeak
from lower import soil, thud
from studio import BARS, BELL, GLASS, IRON, SHELL, WOOD, Take, hump, note, render
from umbra import growl, rubble


def chuckle(cue, at, count, low, level, gap=.17, fall=.95):
    """He laughs with his mouth closed."""
    for i in range(count):
        hz = low*fall**i
        growl(cue, at+gap*i, gap*.82, level*(1.-.06*i), [(0., hz*1.30), (.04, hz*1.42), (gap*.82, hz*.90)], hump(gap*.82, .035), [(0., 620.), (.04, 1250.), (gap*.82, 520.)], 29.)


def burlap(cue, at, long, level, low=300., high=3200.):
    """A big sack moves: rough cloth."""
    cue.wash(at, long, level, [(0., low)], [(0., high*.5), (long*.4, high), (long, high*.45)], hump(long, long*.4))
    cue.embers(at, at+long, int(46*long), level*.10, 1., 1.)


def spring(cue, at, hz, level, long=.7):
    """The spring of an old mattress."""
    boing(cue, at, hz, level, long, .30)
    for i, k in enumerate((1., .5)):
        cue.strike(at+.01*i, hz*(5.3+2.1*i), level*.25*k, IRON, .09, .6, .0006, .012)


def torb_wake():
    cue = Take(2.6, 3001)
    # Three steps on tiptoe, a board that creaks, and then he is glad to see you.
    for i, at in enumerate((0., .34, .68)):
        cue.tone(at, .10, .55, 120., 74., .02, .003, .03, .3)
        cue.wash(at, .08, .6, [(0., 200.)], [(0., 1500.)], hump(.08, .02))
    squeak(cue, .70, .42, .34, 210., 330., 29.)
    chuckle(cue, 1.20, 6, 88., .95, .19)
    cue.keep("torb_wake", .9, .10)


def torb_swing():
    cue = Take(1.4, 3002)
    burlap(cue, 0., .5, 1.1)
    growl(cue, .05, .55, .5, [(0., 72.), (.55, 118.)], hump(.55, .40), [(0., 400.), (.55, 1300.)], 24.)
    cue.sweep(.45, .70, 1.5, [(0., 200.), (.42, 760.), (.70, 420.)], hump(.70, .45), .8)
    cue.keep("torb_swing", .3, .05)


def torb_slam():
    cue = Take(1.5, 3003)
    thud(cue, 0., 1.9, 104., .12)
    cue.air(0., .14, 2.2, 90, 2600, .040)
    burlap(cue, .01, .34, 1.3)
    # Everything in there falls over.
    for i, at in enumerate((.04, .09, .15, .19, .27, .33, .44)):
        cue.strike(at, (420., 910., 330., 1500., 620., 1180., 370.)[i], .34-.03*i, (WOOD, SHELL, WOOD, BELL, WOOD, SHELL, WOOD)[i], .04, .7, .0004, .008)
    squeak(cue, .12, .16, .22, 780., 520., 61.)
    cue.keep("torb_slam", .7, .08)


def torb_drag():
    cue = Take(1.1, 3004)
    cue.wash(0., .78, 2.0, [(0., 160.), (.78, 260.)], [(0., 1700.), (.3, 3400.), (.78, 1800.)], hump(.78, .30))
    growl(cue, 0., .60, .45, [(0., 92.), (.6, 124.)], hump(.6, .3), [(0., 600.), (.6, 1200.)], 27.)
    for i in range(8):
        cue.strike(.05+.085*i, 300.+60.*(i*3 % 5), .16, WOOD, .03, .5, .0005, .008)
    cue.keep("torb_drag", .3, .05)


def torb_rattle():
    cue = Take(1.1, 3005)
    # Glass in a sack.
    for i in range(34):
        at = .02+.80*(i/34.)
        cue.strike(at, cue.rng.uniform(1300., 3300.), .24*cue.rng.uniform(.4, 1.), GLASS, .024, .85, .0002, .01)
        cue.strike(at, cue.rng.uniform(500., 900.), .16*cue.rng.uniform(.4, 1.), SHELL, .014, .8, .0003, .01)
    burlap(cue, 0., .9, .7)
    cue.keep("torb_rattle", .3, .05)


def torb_marble():
    cue = Take(2.3, 3006)
    # Three of them drop, and roll, and roll.
    for i, at in enumerate((0., .055, .10)):
        cue.strike(at, (610., 560., 660.)[i], .55, GLASS, .07, .7, .0004, .006)
        cue.tone(at, .10, .8, 180., 92., .02, .001, .03, .25)
    cue.wash(.12, 2.0, 1.5, [(0., 90.), (1.5, 160.), (2.0, 90.)], [(0., 520.), (1.5, 1100.), (2.0, 420.)], [(0., 0.), (.1, .5), (1.45, 1.), (2.0, 0.)])
    at = .14
    while at < 1.95:
        cue.strike(at, cue.rng.uniform(420., 700.), .10+.10*at/2., WOOD, .018, .6, .0004, .01)
        at += .086
    cue.keep("torb_marble", .5, .06)


def torb_jump():
    cue = Take(1.2, 3007)
    chuckle(cue, 0., 2, 104., .6, .13)
    thud(cue, .26, .8, 130., .05)
    cue.sweep(.28, .50, 1.6, [(0., 260.), (.5, 1500.)], hump(.5, .16), .8)
    spring(cue, .74, 92., .7, .42)
    cue.keep("torb_jump", .4, .05)


def torb_spring():
    # He stands up there and gets ready: slats and springs.
    cue = Take(.8, 3008)
    squeak(cue, 0., .30, .40, 160., 300., 31.)
    for i in range(3):
        cue.strike(.05+.09*i, 780.+110.*i, .12, IRON, .05, .6, .0006, .012)
    cue.keep("torb_spring", .5, .07)


def torb_boing():
    cue = Take(1.4, 3009)
    thud(cue, 0., 1.5, 112., .09)
    spring(cue, .0, 74., 1.0, .95)
    spring(cue, .02, 111., .5, .6)
    cue.wash(0., .22, 1.4, [(0., 120.)], [(0., 2200.), (.22, 600.)], hump(.22, .02))
    cue.keep("torb_boing", .6, .07)


def torb_land():
    cue = Take(1.3, 3010)
    thud(cue, 0., 1.7, 92., .11)
    cue.air(0., .10, 1.4, 100, 2200, .03)
    for i, hz in enumerate((210., 330., 270., 450.)):
        cue.strike(.02+.06*i, hz, .34-.05*i, WOOD, .06, .5, .0006, .008)
    chuckle(cue, .42, 3, 92., .5, .15)
    cue.keep("torb_land", .6, .07)


def torb_dark():
    cue = Take(3.6, 3011)
    # He blows out the light. Then something breathes, and it is not you.
    cue.wash(0., .34, 1.9, [(0., 500.), (.34, 260.)], [(0., 5200.), (.34, 1200.)], hump(.34, .06))
    cue.strike(.30, 330., .3, WOOD, .03, .4, .0006, .008)
    for i, at in enumerate((.72, 1.62, 2.52)):
        cue.wash(at, .40, .9, [(0., 220.)], [(0., 900.), (.4, 1900.)], hump(.40, .30))
        cue.wash(at+.42, .42, .75, [(0., 180.)], [(0., 1500.), (.42, 600.)], hump(.42, .08))
        growl(cue, at+.42, .40, .22, [(0., 58.), (.4, 49.)], hump(.4, .08), [(0., 500.), (.4, 260.)], 19.)
    cue.sing(.5, 2.8, .07, [(0., 98.), (2.8, 92.5)], hump(2.8, 1.8), .2, 3.1, (1., .5, .3))
    cue.keep("torb_dark", 1.4, .14)


def torb_reach():
    cue = Take(.9, 3012)
    cue.sweep(0., .60, 1.1, [(0., 240.), (.6, 900.)], [(0., 0.), (.55, 1.), (.6, 0.)], .8)
    squeak(cue, .06, .44, .22, 230., 420., 35.)
    cue.keep("torb_reach", .4, .06)


def torb_grab():
    cue = Take(1., 3013)
    thud(cue, 0., 1.4, 140., .07)
    cue.sweep(0., .20, 1.6, [(0., 1600.), (.2, 420.)], hump(.2, .03), .8)
    for i in range(4):
        cue.strike(.006+.012*i, 1500.+260.*i, .28, SHELL, .016, .85, .0002, .008)
    cue.keep("torb_grab", .4, .05)


def torb_ow():
    cue = Take(1.4, 3014)
    growl(cue, 0., .50, 1.0, [(0., 190.), (.08, 330.), (.5, 120.)], [(0., 0.), (.02, 1.), (.3, .8), (.5, 0.)], [(0., 900.), (.08, 2400.), (.5, 700.)], 23.)
    # And the lamp goes on again.
    cue.strike(.52, 1450., .4, SHELL, .012, .8, .0002, .006)
    cue.strike(.56, note("D6"), .26, BELL, .20, .6, .001, .002)
    for i in range(3):
        cue.tone(.60+.13*i, .10, .5, 120., 76., .02, .003, .03, .3)
    cue.keep("torb_ow", .6, .08)


def torb_blink():
    cue = Take(.5, 3015)
    cue.tone(0., .07, .6, 420., 250., .012, .002, .018, .1)
    cue.tone(.09, .07, .5, 330., 190., .012, .002, .018, .1)
    cue.wash(0., .16, .5, [(0., 600.)], [(0., 2600.)], hump(.16, .02))
    cue.keep("torb_blink", .4, .06)


def torb_suck():
    cue = Take(2.8, 3016)
    # The sack breathes in, and does not stop.
    loud = [(0., 0.), (.35, .7), (2.2, 1.), (2.5, .6), (2.7, 0.)]
    cue.wash(0., 2.7, 1.7, [(0., 200.), (2.7, 480.)], [(0., 1400.), (1.2, 3600.), (2.7, 4600.)], loud)
    cue.sweep(0., 2.7, 1.0, [(0., 260.), (.7, 620.), (1.3, 420.), (2.0, 800.), (2.7, 560.)], loud, 1.6, .35, 9.)
    growl(cue, .1, 2.5, .30, [(0., 52.), (1.2, 66.), (2.5, 78.)], loud, [(0., 300.), (2.5, 900.)], 17.)
    # Things knock against each other on their way in.
    for i in range(11):
        cue.strike(.4+.19*i, cue.rng.uniform(320., 1400.), .16, (WOOD, SHELL)[i % 2], .03, .6, .0004, .008)
    squeak(cue, 1.2, .12, .16, 700., 480., 60.)
    cue.keep("torb_suck", .4, .05)


def torb_snap():
    cue = Take(1., 3017)
    for i in range(7):
        cue.strike(.004*i, 700.+260.*i, .44, SHELL, .024, .9, .0002, .008)
    thud(cue, 0., 1.4, 120., .08)
    burlap(cue, .02, .4, 1.1)
    cue.keep("torb_snap", .3, .05)


def torb_spit():
    cue = Take(.8, 3018)
    cue.tone(0., .16, 1.2, 150., 420., .03, .002, .05, .2)
    cue.sweep(0., .30, 1.7, [(0., 500.), (.1, 1700.), (.3, 600.)], hump(.3, .07), .8)
    squeak(cue, .03, .14, .30, 620., 900., 66.)
    burlap(cue, 0., .22, .8)
    cue.keep("torb_spit", .3, .05)


def torb_choke():
    cue = Take(1.9, 3019)
    # The sun jumps around in the sack like a hen.
    for i, at in enumerate((0., .30, .58, .84, 1.10, 1.34)):
        thud(cue, at, .9-.08*i, 130., .05)
        burlap(cue, at, .22, 1.0-.10*i)
        growl(cue, at+.02, .20, .55-.05*i, [(0., 150.+12.*i), (.2, 100.)], hump(.2, .04), [(0., 1300.), (.2, 600.)], 33.)
    cue.wash(.1, 1.5, .5, [(0., 1400.)], [(0., 6400.)], hump(1.5, .4))
    cue.keep("torb_choke", .4, .06)


def torb_roar():
    cue = Take(2.1, 3020)
    growl(cue, 0., 1.55, 1.05, [(0., 62.), (.25, 118.), (.8, 104.), (1.55, 52.)], [(0., 0.), (.10, .9), (.5, 1.), (1.0, .7), (1.55, 0.)], [(0., 400.), (.35, 1500.), (.9, 1200.), (1.55, 380.)], 25.)
    growl(cue, .02, 1.4, .50, [(0., 126.), (.25, 240.), (.8, 210.), (1.4, 110.)], [(0., 0.), (.2, 1.), (.8, .7), (1.4, 0.)], [(0., 900.), (.35, 2700.), (1.4, 800.)], 34., 1.02)
    burlap(cue, .1, 1.2, .8)
    cue.keep("torb_roar", 1.1, .11)


def torb_fall():
    cue = Take(3.9, 3021)
    # The sack takes him. One long breath, a snap, two hops, and all the toys are free.
    loud = [(0., 0.), (.4, .8), (1.7, 1.), (1.95, 0.)]
    cue.wash(0., 1.95, 1.7, [(0., 220.), (1.95, 620.)], [(0., 1600.), (1.95, 5400.)], loud)
    growl(cue, .1, 1.7, .8, [(0., 190.), (.5, 240.), (1.7, 420.)], [(0., 0.), (.2, 1.), (1.4, .7), (1.7, 0.)], [(0., 1200.), (1.7, 3000.)], 27.)
    for i in range(6):
        cue.strike(1.93+.004*i, 760.+270.*i, .42, SHELL, .024, .9, .0002, .008)
    thud(cue, 1.95, 1.3, 120., .08)
    for i, at in enumerate((2.34, 2.72)):
        thud(cue, at, 1.0, 118., .06)
        burlap(cue, at, .24, 1.0)
    cue.air(3.02, .14, 2.0, 300, 6000, .04)
    cue.tone(3.02, .30, 1.2, 160., 56., .03, .001, .08, .3)
    for i, name in enumerate(("D5", "F#5", "A5", "D6", "F#6", "A6")):
        cue.strike(3.05+.055*i, note(name), .30, BARS, .24, .6, .0008, .002)
    squeak(cue, 3.24, .12, .24, 720., 980., 63.)
    cue.keep("torb_fall", 1.4, .13)


def room_68():
    cue = Take(3.3, 3031)
    # A music box in the room out there, and close by a board.
    for i, (at, name) in enumerate(((0., "A5"), (.34, "F5"), (.68, "D5"), (1.02, "E5"), (1.36, "F5"), (1.70, "D5"))):
        cue.strike(at, note(name), .24, BARS, .30, .4, .002, .003)
        cue.tick(at, .05, 2400, 8000, .0007)
    squeak(cue, 1.9, .55, .20, 170., 260., 23.)
    chuckle(cue, 2.45, 2, 80., .34, .19)
    cue.pad(0., 2.6, ("D3", "A3", "F4"), .045, .8)
    cue.keep("room_68", 2.0, .20, .3)


SOUNDS = (torb_wake, torb_swing, torb_slam, torb_drag, torb_rattle, torb_marble, torb_jump, torb_spring, torb_boing, torb_land, torb_dark, torb_reach,
          torb_grab, torb_ow, torb_blink, torb_suck, torb_snap, torb_spit, torb_choke, torb_roar, torb_fall, room_68)

if __name__ == "__main__":
    render(SOUNDS)
