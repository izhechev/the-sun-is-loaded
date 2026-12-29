"""The Lower World: the ten monsters and the four places they live in. Run with Python 3, no packages needed."""
from math import sin, tau

from fair import boing, squeak
from studio import BARS, BELL, GLASS, IRON, PLATE, SHELL, WOOD, Take, hump, note, render
from umbra import growl, rubble


def thud(cue, at, level, hz=120., last=.07):
    """Something heavy and soft meets earth."""
    cue.tone(at, last*4., level, hz, hz*.46, last*.4, .0015, last, .3)
    cue.air(at, last*2., level*1.4, 120, 1900, last*.5)


def soil(cue, start, end, count, level):
    """Crumbs of earth that fall: dull little knocks, no two alike."""
    for _ in range(count):
        at = cue.rng.uniform(start, end)
        size = cue.rng.uniform(.25, 1.)
        cue.air(at, .035, level*2.2*size, 160, cue.rng.uniform(900., 2600.), .009)
        cue.tone(at, .05, level*.7*size, cue.rng.uniform(170., 420.), 130., .010, .001, .012, .3)


# --- The fly agaric ---

def shroom_stamp():
    cue = Take(.6, 2001)
    # A foot, and under the floor something answers.
    thud(cue, 0., 1.1, 128., .06)
    squeak(cue, .02, .12, .22, 330., 210., 47.)
    for i in range(4):
        cue.tone(.10+.045*i, .06, .26, 260.+50.*i, 380.+70.*i, .018, .003, .016, .1)
    cue.keep("shroom_stamp", .3, .05)


def shroom_pop():
    # A mushroom comes out of the floor, like a cork. Four of them, so that a row does not sound like a machine.
    for i, hz in enumerate((310., 352., 392., 278.)):
        cue = Take(.35, 2011+i)
        cue.tone(0., .10, 1., hz*.62, hz*1.55, .022, .002, .028, .12)
        cue.tick(0., .4, 900, 5200, .0012)
        soil(cue, .01, .09, 4, .16)
        cue.keep("shroom_pop_%d" % (i+1), near=.4)


def shroom_burst():
    cue = Take(1., 2021)
    # The cap bursts, and spores come out of it.
    thud(cue, 0., 1.2, 150., .06)
    cue.tone(0., .12, .9, 240., 620., .02, .001, .035, .2)
    cue.wash(.01, .70, 1.7, [(0., 420.), (.7, 1500.)], [(0., 6200.), (.7, 2600.)], [(0., 0.), (.02, 1.), (.2, .5), (.7, 0.)])
    cue.embers(.03, .6, 60, .20, 1.7, .5)
    cue.keep("shroom_burst", .4, .06)


# --- The mole ---

def mole_dig():
    cue = Take(2.1, 2101)
    # Eight strokes with a shovel that grows on his hand, deeper and deeper down.
    at = 0.
    for i in range(9):
        k = 1.-.075*i
        low = 1400.-110.*i
        cue.wash(at, .13, 1.7*k, [(0., 240.)], [(0., low*1.6), (.13, low*.6)], hump(.13, .03))
        cue.tone(at, .09, .6*k, 190.-9.*i, 96., .02, .001, .025, .35)
        soil(cue, at+.03, at+.16, 5, .20*k)
        at += .125+.010*i
    cue.wash(1.0, .9, .8, [(0., 60.)], [(0., 420.), (.9, 230.)], [(0., 0.), (.2, 1.), (.7, .8), (.9, 0.)])
    cue.keep("mole_dig")


def mole_lamp():
    cue = Take(1., 2102)
    # A switch, and a lamp that hums.
    cue.strike(0., 1450., .5, SHELL, .012, .8, .0002, .006)
    cue.strike(.055, 1950., .7, IRON, .016, .85, .0002, .006)
    cue.sing(.06, .72, .22, [(0., 196.), (.72, 233.)], [(0., 0.), (.04, 1.), (.5, .9), (.72, 0.)], .2, 23., (1., .7, .5, .36, .22, .15))
    cue.strike(.06, note("A6"), .22, BELL, .18, .6, .001, .002)
    cue.keep("mole_lamp", .5, .08)


def mole_burst():
    cue = Take(1.4, 2103)
    # The floor opens.
    thud(cue, 0., 1.5, 142., .10)
    cue.air(0., .16, 2.0, 180, 3800, .04)
    growl(cue, .02, .55, .75, [(0., 92.), (.12, 168.), (.55, 84.)], hump(.55, .12), [(0., 700.), (.12, 2100.), (.55, 700.)], 29.)
    cue.sweep(.02, .40, 1.2, [(0., 300.), (.16, 1500.), (.40, 380.)], hump(.40, .14), .8)
    soil(cue, .06, 1.0, 46, .34)
    rubble(cue, .10, .75, 12, .16)
    cue.keep("mole_burst", .5, .06)


# --- The mandrake ---

def mandrake_breath():
    cue = Take(2.0, 2201)
    # Air goes in, and does not stop going in.
    cue.wash(0., 1.70, 1.3, [(0., 300.), (1.7, 1300.)], [(0., 1500.), (1.7, 6800.)], [(0., 0.), (.4, .45), (1.45, 1.), (1.68, .9), (1.7, 0.)])
    cue.sing(.1, 1.58, .16, [(0., 180.), (1.58, 520.)], [(0., 0.), (1.4, 1.), (1.58, 0.)], .5, 11., (1., .5, .4, .25, .2))
    for i in range(7):
        squeak(cue, .25+.20*i, .09, .10+.02*i, 240.+38.*i, 330.+52.*i, 38.)
    cue.keep("mandrake_breath")


def mandrake_scream():
    cue = Take(3.4, 2202)
    # Three cries, a second apart, and each of them runs over the floor as a ring.
    for i in range(3):
        at = .01+1.02*i
        k = 1.-.10*i
        top = 1240.-60.*i
        growl(cue, at, .80, .50*k, [(0., top*.40), (.07, top*.66), (.5, top*.60), (.80, top*.34)], [(0., 0.), (.02, 1.), (.5, .7), (.80, 0.)], [(0., 1500.), (.08, 3600.), (.80, 1400.)], 41., 1.031)
        cue.sing(at, .74, .34*k, [(0., top*.7), (.06, top), (.42, top*.94), (.74, top*.55)], [(0., 0.), (.015, 1.), (.5, .7), (.74, 0.)], 1.1, 27., (1., .62, .40, .26, .16))
        cue.wash(at, .70, .8*k, [(0., 900.)], [(0., 7600.), (.7, 2400.)], [(0., 0.), (.02, 1.), (.4, .5), (.7, 0.)])
        cue.tone(at, .24, .7*k, 170., 70., .03, .002, .06, .3)
    cue.keep("mandrake_scream", .7, .09)


def mandrake_choke():
    cue = Take(1.1, 2203)
    # The sun went down the wrong way.
    for i, (at, hz) in enumerate(((0., 330.), (.17, 300.), (.31, 270.), (.52, 210.), (.68, 180.))):
        growl(cue, at, .12, .85-.10*i, [(0., hz*1.3), (.12, hz*.8)], hump(.12, .02), [(0., 1700.), (.12, 700.)], 52.)
        cue.wash(at, .10, .9-.12*i, [(0., 500.)], [(0., 4200.), (.10, 1500.)], hump(.10, .02))
        cue.strike(at, 340.+30.*i, .25, WOOD, .020, .5, .0004, .006)
    cue.sing(.80, .22, .22, [(0., 420.), (.22, 170.)], hump(.22, .04), .6, 21., (1., .5, .3))
    cue.keep("mandrake_choke", .3, .05)


# --- The karakondzhul ---

def kara_growl():
    cue = Take(.9, 2301)
    growl(cue, 0., .62, .9, [(0., 64.), (.35, 96.), (.62, 120.)], hump(.62, .42), [(0., 380.), (.4, 1150.), (.62, 1700.)], 24.)
    growl(cue, .02, .58, .35, [(0., 129.), (.35, 190.), (.58, 236.)], hump(.58, .40), [(0., 700.), (.58, 2400.)], 31., 1.02)
    cue.keep("kara_growl", .3, .05)


def kara_leap():
    cue = Take(.9, 2302)
    # Off the floor and over your head.
    thud(cue, 0., .9, 150., .045)
    cue.sweep(.02, .60, 1.7, [(0., 380.), (.24, 1500.), (.60, 300.)], hump(.60, .26), .8, .3, 15.)
    growl(cue, .04, .42, .40, [(0., 210.), (.2, 330.), (.42, 190.)], hump(.42, .15), [(0., 900.), (.2, 2200.), (.42, 800.)], 33.)
    cue.keep("kara_leap")


def kara_land():
    cue = Take(1.7, 2303)
    # Claws on stone, right behind you, and his breath.
    thud(cue, 0., 1.4, 96., .09)
    for i in range(5):
        cue.strike(.012+.016*i, 1500.+230.*i, .24, SHELL, .016, .85, .0002, .008)
    for i, at in enumerate((.30, .74, 1.14)):
        long = .30-.02*i
        growl(cue, at, long, .42+.12*i, [(0., 58.+8.*i), (long, 74.+12.*i)], hump(long, long*.6), [(0., 420.), (long, 900.+260.*i)], 21.)
        cue.wash(at, long, .8, [(0., 260.)], [(0., 1700.), (long, 2900.)], hump(long, long*.55))
    cue.keep("kara_land", .4, .06)


def kara_pounce():
    cue = Take(1., 2304)
    growl(cue, 0., .52, 1.1, [(0., 130.), (.12, 236.), (.52, 100.)], [(0., 0.), (.02, 1.), (.3, .8), (.52, 0.)], [(0., 900.), (.12, 2600.), (.52, 700.)], 30.)
    cue.sweep(0., .40, 1.9, [(0., 420.), (.15, 1900.), (.40, 420.)], hump(.40, .15), .8)
    for i in range(4):
        cue.strike(.13+.012*i, 1900.+310.*i, .22, SHELL, .014, .85, .0002, .008)
    cue.keep("kara_pounce", .3, .05)


def kara_yelp():
    cue = Take(1.1, 2305)
    # He did not expect you to turn around. He falls on his back.
    growl(cue, 0., .30, .8, [(0., 420.), (.06, 640.), (.30, 230.)], hump(.30, .05), [(0., 1500.), (.06, 3000.), (.30, 900.)], 26.)
    thud(cue, .30, 1.3, 104., .08)
    cue.strike(.33, 260., .5, WOOD, .05, .5, .0004, .006)
    cue.strike(.40, 340., .35, WOOD, .04, .5, .0004, .006)
    for i in range(3):
        cue.sing(.52+.14*i, .12, .20-.04*i, [(0., 520.-60.*i), (.12, 400.-60.*i)], hump(.12, .03), .5, 14., (1., .4, .2))
    cue.keep("kara_yelp", .4, .06)


# --- The talasam ---

def tal_whisper():
    cue = Take(1.6, 2401)
    # Somebody says your name, backwards.
    for i, (at, long, low, high) in enumerate(((0., .28, 900., 3200.), (.26, .20, 1700., 5600.), (.46, .34, 700., 2600.), (.82, .16, 2200., 7000.), (.98, .40, 800., 3000.))):
        cue.wash(at, long, 1.4, [(0., low)], [(0., high*.6), (long*.6, high), (long, high*.7)], hump(long, long*.75))
        cue.sweep(at, long, .7, [(0., low*1.2), (long, low*1.9)], hump(long, long*.7), 3.)
    cue.sing(.1, 1.3, .14, [(0., 147.), (.7, 156.), (1.3, 139.)], hump(1.3, .8), .5, 4.3, (1., .3, .3, .1))
    cue.strike(1.18, 1300., .20, IRON, .20, .4, .002, .006)
    cue.keep("tal_whisper", 1.4, .18)


def tal_step():
    cue = Take(1.1, 2402)
    # Your own shadow gets up: a sheet is pulled off the wall, and two footsteps with nothing in the shoes.
    cue.wash(0., .46, 1.3, [(0., 260.), (.46, 620.)], [(0., 1100.), (.3, 3300.), (.46, 1500.)], hump(.46, .26))
    cue.sing(0., .60, .24, [(0., 233.), (.6, 116.5)], hump(.6, .12), .35, 6., (1., .5, .25, .1))
    for at, k in ((.30, 1.), (.62, .7)):
        cue.tone(at, .10, .55*k, 118., 72., .02, .003, .03, .2)
        cue.wash(at, .07, .6*k, [(0., 200.)], [(0., 1300.)], hump(.07, .015))
    cue.keep("tal_step", .9, .12)


def tal_touch():
    cue = Take(1., 2403)
    # Cold.
    cue.sing(0., .56, .40, [(0., 880.), (.08, 440.), (.56, 220.)], [(0., 0.), (.01, 1.), (.3, .5), (.56, 0.)], .6, 13., (1., .3, .4, .12))
    cue.wash(0., .50, 1.5, [(0., 700.)], [(0., 6800.), (.5, 1500.)], [(0., 0.), (.01, 1.), (.5, 0.)])
    cue.tone(0., .22, 1.0, 150., 54., .03, .001, .07, .3)
    for i in range(6):
        cue.strike(.02+.04*i, 2100.+390.*(i*2 % 5), .12, GLASS, .06, .7, .0005, .006)
    cue.keep("tal_touch", .8, .12)


# --- The owl ---

def owl_hoot():
    cue = Take(1.3, 2501)
    for at, long, k in ((0., .17, .8), (.24, .13, .6), (.42, .52, 1.)):
        cue.sing(at, long, .50*k, [(0., 322.), (long*.3, 358.), (long, 318.)], hump(long, long*.35), .12, 6., (1., .16, .12, .03))
        cue.wash(at, long, .35*k, [(0., 260.)], [(0., 900.)], hump(long, long*.3))
    cue.keep("owl_hoot", 1.2, .16)


def owl_feather():
    cue = Take(.9, 2502)
    # Wings, and something light that turns as it falls.
    for i in range(3):
        cue.sweep(.0+.09*i, .11, 1.1-.25*i, [(0., 380.), (.05, 900.), (.11, 380.)], hump(.11, .05), .8)
    cue.sweep(.22, .60, .8, [(0., 1500.), (.3, 2300.), (.6, 1300.)], hump(.6, .25), 1.2, .8, 6.)
    cue.keep("owl_feather")


def owl_turn():
    cue = Take(.7, 2503)
    # A neck like a pepper mill, and two eyes that open.
    for i in range(6):
        cue.strike(.012*i, 700.+44.*i, .34, WOOD, .011, .8, .0003, .008)
    cue.tone(.075, .14, .8, 176., 118., .03, .002, .04, .2)
    for name, at in (("D6", .085), ("G#6", .085)):
        cue.strike(at, note(name), .30, BELL, .13, .6, .001, .002)
    cue.keep("owl_turn", .5, .08)


def owl_seen():
    cue = Take(1., 2504)
    growl(cue, 0., .50, .55, [(0., 700.), (.06, 1080.), (.5, 560.)], [(0., 0.), (.01, 1.), (.3, .7), (.5, 0.)], [(0., 2300.), (.08, 4200.), (.5, 1700.)], 47., 1.04)
    cue.wash(0., .44, 1.0, [(0., 1200.)], [(0., 8000.), (.44, 3000.)], [(0., 0.), (.01, 1.), (.44, 0.)])
    cue.tone(0., .18, .8, 190., 70., .03, .001, .05, .3)
    cue.keep("owl_seen", .6, .08)


# --- The hedgehog ---

def hedge_curl():
    cue = Take(1.1, 2601)
    # It rolls up with a pop, and starts to turn.
    cue.tone(.02, .10, .9, 150., 400., .02, .002, .03, .15)
    for i in range(12):
        cue.strike(.03+.018*i, 1300.+120.*(i*5 % 7), .20, SHELL, .012, .8, .0003, .008)
    cue.sweep(.20, .80, 1.1, [(0., 300.), (.8, 1500.)], [(0., 0.), (.7, 1.), (.8, 0.)], .8, .7, 13.)
    cue.keep("hedge_curl")


def hedge_spin():
    cue = Take(4.2, 2602)
    # A saw made of needles. It is louder when a row goes past you.
    pace = [(0., 200.), (.5, 262.), (4.1, 262.)]
    cue.sing(0., 4.1, .17, pace, [(0., 0.), (.15, 1.), (3.9, 1.), (4.1, 0.)], .35, 19., (1., .7, .6, .5, .4, .3, .25))
    cue.sweep(0., 4.1, 1.1, [(0., 900.), (.8, 2300.), (1.6, 1300.), (2.4, 2300.), (3.2, 1200.), (4.1, 1900.)], [(0., 0.), (.1, 1.), (3.9, 1.), (4.1, 0.)], .9, .8, 24.)
    at = .02
    while at < 4.05:
        cue.strike(at, cue.rng.uniform(2400., 4200.), .10*cue.rng.uniform(.4, 1.), SHELL, .009, .85, .0002, .01)
        at += cue.rng.uniform(.018, .042)
    cue.keep("hedge_spin")


def hedge_prick():
    cue = Take(.6, 2603)
    for i in range(7):
        cue.strike(.007*i, 2100.+330.*(i*3 % 7), .34, SHELL, .012, .9, .0002, .01)
    cue.tone(0., .16, 1., 190., 74., .02, .001, .045, .3)
    cue.sweep(0., .14, 1.2, [(0., 3800.), (.14, 1500.)], hump(.14, .02), .9)
    cue.keep("hedge_prick", .3, .05)


# --- Pizho and Penda ---

def mart_jingle():
    cue = Take(1.6, 2701)
    # Small bells on a string, in seven beats, as we count them at home.
    beats = (0., .13, .26, .455, .585, .78, .91)
    for i, at in enumerate(beats):
        k = 1. if i in (0, 3, 5) else .55
        cue.strike(at, note(("D6", "A5", "E6", "F6", "D6", "E6", "A6")[i]), .40*k, BELL, .14, .6, .0008, .003)
        for j in range(3):
            cue.strike(at+.008*j, 3300.+410.*j, .09*k, IRON, .020, .9, .0002, .008)
    for i in range(4):
        squeak(cue, .10+.24*i, .13, .10, 420.+30.*i, 560.+30.*i, 36.)
    cue.keep("mart_jingle", 1., .14)


def mart_throw():
    cue = Take(1.4, 2702)
    # A thread as long as the room is let go, and sings.
    cue.strike(0., 146.8, .8, BARS, .20, .8, .0006, .004)
    cue.sing(.01, 1.15, .30, [(0., 147.), (.5, 175.), (1.15, 233.)], [(0., 0.), (.03, 1.), (.8, .8), (1.15, 0.)], .8, 17., (1., .8, .55, .4, .3, .2))
    cue.sweep(.02, 1.15, 1.2, [(0., 420.), (.9, 1900.), (1.15, 900.)], [(0., 0.), (.85, 1.), (1.15, 0.)], .8)
    cue.keep("mart_throw", .3, .05)


def mart_cut():
    cue = Take(.8, 2703)
    cue.air(0., .05, 2.0, 1500, 8000, .012)
    cue.sing(0., .40, .50, [(0., 440.), (.05, 220.), (.4, 147.)], [(0., 0.), (.004, 1.), (.2, .4), (.4, 0.)], .9, 29., (1., .8, .6, .4, .3))
    cue.tone(0., .20, 1., 170., 62., .02, .001, .055, .3)
    cue.keep("mart_cut", .3, .05)


# --- The smok ---

def smok_hiss():
    cue = Take(1.5, 2801)
    cue.wash(0., 1.15, 1.8, [(0., 1500.), (1.15, 2600.)], [(0., 5200.), (.5, 9000.), (1.15, 6000.)], [(0., 0.), (.12, .8), (.8, 1.), (1.15, 0.)])
    growl(cue, .1, 1.0, .32, [(0., 70.), (.6, 104.), (1.0, 88.)], hump(1.0, .6), [(0., 500.), (.6, 1500.), (1.0, 900.)], 19.)
    # And a rattle of old gold on its head.
    for i in range(9):
        cue.strike(.3+.07*i, 2700.+270.*(i*2 % 5), .11, BELL, .06, .8, .0003, .008)
    cue.keep("smok_hiss", .4, .06)


def smok_slide():
    cue = Take(2.6, 2802)
    # Scales over stone, up and down again: that many arches.
    for i in range(5):
        at = .02+.44*i
        k = .55+.45*sin(3.1416*(i+.8)/5.)
        cue.wash(at, .42, 1.6*k, [(0., 300.), (.2, 900.), (.42, 300.)], [(0., 1700.), (.2, 5200.), (.42, 1500.)], hump(.42, .20), )
        for j in range(9):
            cue.strike(at+.04*j, 760.+70.*(j*3 % 5), .13*k, SHELL, .010, .7, .0003, .01)
        thud(cue, at+.36, .55*k, 92., .05)
    cue.sing(0., 2.4, .20, [(0., 58.), (1.2, 73.), (2.4, 55.)], hump(2.4, 1.2), .3, 5., (1., .6, .4, .2))
    cue.keep("smok_slide")


def smok_crush():
    cue = Take(1., 2803)
    thud(cue, 0., 1.6, 100., .10)
    cue.wash(0., .40, 1.6, [(0., 200.)], [(0., 3000.), (.4, 700.)], hump(.4, .03))
    for i in range(10):
        cue.strike(.01+.02*i, 620.+90.*(i*3 % 7), .24, SHELL, .016, .8, .0003, .01)
    cue.keep("smok_crush", .3, .05)


# --- The geode ---

def geode_grow():
    cue = Take(1.4, 2901)
    # Crystals grow in a second for which they had a million years.
    for i in range(26):
        at = .02+.62*(i/26.)**.8
        cue.strike(at, note(("D5", "A5", "E6", "F#6", "B6", "D7")[i*5 % 6])*(1.+.002*i), .20, GLASS, .06, .7, .0004, .005)
        cue.strike(at+.004, 1500.+90.*i, .12, SHELL, .010, .85, .0002, .01)
    cue.sweep(0., .66, .7, [(0., 900.), (.66, 4200.)], hump(.66, .5), .8)
    thud(cue, 0., .7, 104., .08)
    cue.keep("geode_grow", .9, .12)


def geode_crack():
    cue = Take(1.4, 2902)
    # Two of them break.
    for at in (0., .06):
        cue.air(at, .05, 2.2, 1500, 9000, .012)
        for i, hz in enumerate((910., 1370., 2060., 2740.)):
            cue.strike(at+.004*i, hz, .50/(1.+.4*i), GLASS, .07, .95, .0002, .008)
    for i in range(30):
        at = .05+.75*(i/30.)**1.5
        cue.strike(at, cue.rng.uniform(2200., 6000.), .20*(1.-i/36.), GLASS, .035, .8, .0003, .006)
    cue.keep("geode_crack", .7, .10)


def geode_gather():
    cue = Take(1.8, 2903)
    # Light runs together until there is too much of it.
    loud = [(0., 0.), (.4, .4), (1.45, 1.), (1.58, .9), (1.6, 0.)]
    for name, k in (("D4", .26), ("A4", .22), ("E5", .16), ("G#5", .12)):
        hz = note(name)
        cue.sing(0., 1.62, k, [(0., hz*.5), (1.6, hz)], loud, .12, 7., (1., .5, .34, .22, .14))
    cue.sweep(0., 1.6, .8, [(0., 400.), (1.6, 5200.)], loud, 1.1, .5, 17.)
    cue.keep("geode_gather", .5, .07)


def geode_flash():
    cue = Take(1.8, 2904)
    cue.tone(0., .40, 1.5, 150., 44., .04, .001, .11, .25)
    cue.wash(0., .90, 1.7, [(0., 900.)], [(0., 9000.), (.9, 1500.)], [(0., 0.), (.006, 1.), (.25, .5), (.9, 0.)])
    for i, name in enumerate(("D5", "A5", "E6", "G#6", "D7", "A6")):
        cue.strike(.004*i, note(name), .40-.03*i, GLASS, .30, .7, .0006, .004)
    cue.keep("geode_flash", 1.2, .14)


# --- The places ---

def room_201():
    cue = Take(3.2, 2951)
    # Drops from the roots, each into its own puddle, and an old kaval far below.
    for at, hz in ((0., 620.), (.34, 880.), (.56, 520.), (1.02, 740.), (1.6, 610.)):
        cue.drop(at, hz, .42)
    line = [("D4", .10, .50), ("F4", .62, .20), ("E4", .84, .20), ("D4", 1.06, .30), ("C4", 1.38, .22), ("D4", 1.62, .90)]
    for name, at, long in line:
        hz = note(name)
        cue.sing(at, long, .26, [(0., hz*.97), (.05, hz), (long, hz*.995)], hump(long, long*.3), .16, 5.2, (1., .30, .12, .05))
        cue.wash(at, long, .30, [(0., hz*2.)], [(0., hz*6.)], hump(long, .05))
    cue.keep("room_201", 2.0, .20, .3)


def room_202():
    cue = Take(3.0, 2952)
    # The wheel of the mill: wood on wood, a stone that turns, water that falls.
    for i in range(5):
        at = .02+.46*i
        for hz, k in ((148., 1.), (236., .7), (410., .35)):
            cue.strike(at, hz*(1.03 if i % 2 else 1.), .46*k, WOOD, .06, .5, .0008, .006)
        cue.strike(at+.20, 520., .20, WOOD, .025, .6, .0005, .008)
        squeak(cue, at+.05, .30, .12, 170.+16.*(i % 3), 230.+12.*(i % 2), 22.)
    cue.wash(0., 2.5, .55, [(0., 420.)], [(0., 2600.)], [(0., 0.), (.4, 1.), (1.8, .9), (2.5, 0.)])
    cue.wash(0., 2.5, .8, [(0., 50.)], [(0., 190.)], [(0., 0.), (.3, 1.), (2., .8), (2.5, 0.)])
    cue.keep("room_202", 1.4, .12)


def room_205():
    cue = Take(3.2, 2953)
    # A samodiva sings three notes and is gone. Crickets.
    line = [("A4", .05, .42), ("B4", .45, .16), ("C5", .60, .16), ("B4", .75, .20), ("A4", .95, .30), ("G4", 1.25, .22), ("A4", 1.48, 1.0)]
    for name, at, long in line:
        hz = note(name)
        cue.sing(at, long, .24, [(0., hz*.96), (.06, hz), (long, hz)], hump(long, long*.35), .22, 5.6, (1., .36, .16, .10, .05))
        cue.sing(at, long, .12, [(0., hz*1.5*.97), (.08, hz*1.5), (long, hz*1.5)], hump(long, long*.4), .22, 5.1, (1., .2, .08))
    for i in range(20):
        at = .1+.13*i
        if i % 5 < 3:
            cue.sing(at, .055, .05, [(0., 4400.)], hump(.055, .02), .3, 62., (1., .1))
    cue.keep("room_205", 2.2, .20, .35)


def room_207():
    cue = Take(3.2, 2954)
    # A pick on stone, far away, and the crystals ring after it.
    for i, at in enumerate((0., .52, 1.04)):
        k = 1.-.2*i
        cue.strike(at, 1210., .42*k, IRON, .05, .85, .0003, .006)
        cue.tone(at, .08, .5*k, 210., 130., .015, .001, .02, .3)
        for j, name in enumerate((("D5", "A5", "E6"), ("B4", "F#5", "D6"), ("G4", "D5", "A5"))[i]):
            cue.strike(at+.05+.05*j, note(name), .24*k, GLASS, .30, .4, .002, .003)
    cue.pad(.2, 2.4, ("D3", "A3", "E4"), .05, .8)
    cue.keep("room_207", 2.4, .22, .3)


def step_earth():
    # Soft ground with roots in it.
    for i in range(4):
        cue = Take(.45, 2971+i)
        cue.tone(0., .11, .8, 118.+7.*i, 70., .02, .003, .03, .3)
        cue.wash(0., .13, 1.0, [(0., 160.)], [(0., 1500.+120.*i), (.13, 700.)], hump(.13, .02))
        soil(cue, .02, .13, 5, .10)
        cue.keep("step_earth_%d" % (i+1), near=0., drive=.7)


def step_glass():
    # Crystal underfoot: every step rings a little.
    for i, name in enumerate(("D6", "F#6", "E6", "A5")):
        cue = Take(.6, 2981+i)
        cue.tone(0., .08, .7, 150., 92., .015, .002, .022, .2)
        cue.strike(.002, note(name), .22, GLASS, .07, .5, .0008, .004)
        cue.strike(.004, 1700.+140.*i, .14, SHELL, .010, .7, .0003, .008)
        cue.keep("step_glass_%d" % (i+1), .5, .07, near=0., drive=.7)


SOUNDS = (shroom_stamp, shroom_pop, shroom_burst, mole_dig, mole_lamp, mole_burst, mandrake_breath, mandrake_scream, mandrake_choke,
          kara_growl, kara_leap, kara_land, kara_pounce, kara_yelp, tal_whisper, tal_step, tal_touch, owl_hoot, owl_feather, owl_turn, owl_seen,
          hedge_curl, hedge_spin, hedge_prick, mart_jingle, mart_throw, mart_cut, smok_hiss, smok_slide, smok_crush,
          geode_grow, geode_crack, geode_gather, geode_flash, room_201, room_202, room_205, room_207, step_earth, step_glass)

if __name__ == "__main__":
    render(SOUNDS)
