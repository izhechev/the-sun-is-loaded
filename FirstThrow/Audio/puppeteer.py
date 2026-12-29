"""The Puppeteer, his strings, his wooden king and the big stage. Run with Python 3, no packages needed."""
from math import sin, tau

from bigtop import cloth
from fair import squeak
from studio import BELL, GLASS, IRON, PLATE, SHELL, WOOD, Take, hump, note, render
from umbra import growl, rubble

GUT = ((1., 1., 1.), (2.003, .62, .80), (3.01, .46, .62), (4.02, .30, .48), (5.05, .22, .36), (6.09, .14, .28), (8.2, .07, .18))


def pluck(cue, at, name, level, last=.5, hard=.6):
    """A string as thick as a finger."""
    hz = note(name) if isinstance(name, str) else name
    cue.strike(at, hz, level, GUT, last, hard, .0012, .0016)
    cue.tick(at, level*.5, 900, 5200, .0016)


def ha(cue, at, long, level, hz):
    """One syllable of a laugh, out of a wooden mouth."""
    growl(cue, at, long, level, [(0., hz*1.25), (long*.35, hz), (long, hz*.74)], [(0., 0.), (long*.12, 1.), (long*.6, .7), (long, 0.)], [(0., 900.), (long*.3, 1700.), (long, 600.)], 13., 1.02)
    cue.air(at, long*.4, level*.8, 1200, 5200, .02)
    cue.strike(at+long*.80, 720., level*.30, WOOD, .018, .7, .0004, .006)


def creak(cue, at, long, level, low, high):
    """Wood under strain."""
    cue.sing(at, long, level, [(0., low), (long*.6, high), (long, high*.9)], hump(long, long*.5), .7, 47., (1., .7, .55, .4, .3, .2))


def room_58():
    cue = Take(3.4, 1301)
    # The musicians tune: one note, and everybody looks for it.
    for i, (hz, at, k) in enumerate(((220., 0., .20), (438., .12, .16), (442.5, .30, .13), (330.4, .42, .13), (147.3, .20, .16), (659., .62, .07))):
        cue.sing(at, 2.5-at, k, [(0., hz*(.972 if i % 2 else 1.02)), (.55, hz)], hump(2.5-at, .9), .10, 5.1+.3*i, (1., .62, .48, .34, .26, .18, .12, .08))
    pluck(cue, 1.75, "D3", .20, .6); pluck(cue, 2.0, "A3", .15, .5)
    cue.keep("room_58", 2.0, .16)


def pup_wake():
    cue = Take(2.6, 1311)
    # A trapdoor, ropes that run over wheels, and a very quiet laugh.
    creak(cue, 0., .8, .22, 130., 210.); creak(cue, .5, .7, .18, 170., 260.)
    cloth(cue, .1, 1.3, .9, 2400.)
    for i, (at, hz) in enumerate(((1.10, 190.), (1.34, 176.), (1.56, 160.), (1.80, 142.))):
        ha(cue, at, .20, .75-.08*i, hz)
    cue.pad(.2, 2.2, ("D2", "A2", "Eb3"), .20, .9, let_go=.9)
    cue.keep("pup_wake", 1.3, .13)


def pup_hands():
    cue = Take(1., 1312)
    # Two gloves rub each other.
    for at in (0., .20, .40):
        cue.wash(at, .22, .9, [(0., 700.), (.22, 1200.)], [(0., 3600.), (.12, 6200.), (.22, 3000.)], hump(.22, .10))
    cue.keep("pup_hands", near=.5)


def pup_clap():
    cue = Take(1., 1313)
    cue.air(0., .10, 3.4, 380, 5200, .020)
    cue.air(.007, .08, 2.2, 900, 7000, .012)
    cue.tone(0., .22, 1.2, 190., 74., .022, .001, .05, .3)
    cue.wash(.01, .35, .7, [(0., 300.)], [(0., 3000.), (.35, 700.)], hump(.35, .03))
    cue.keep("pup_clap", .6, .08)


def pup_strum():
    cue = Take(1.4, 1314)
    # He runs a thumb over all of them.
    for i, name in enumerate(("D3", "A3", "C4", "E4", "G#4", "D5")):
        pluck(cue, .045*i, name, .34-.03*i, .55)
    cue.keep("pup_strum", 1.0, .10)


def pup_low():
    cue = Take(1.4, 1315)
    # Red: a deep string, and it says jump.
    pluck(cue, 0., "D2", .9, .50, .8); pluck(cue, .004, "D3", .5, .40, .8)
    cue.sweep(.05, 1.0, .5, [(0., 260.), (.9, 900.), (1.0, 500.)], hump(1.0, .85), .9)
    cue.keep("pup_low", .4, .05)


def pup_high():
    cue = Take(1.4, 1316)
    # Blue: a high one with a tremble in it, and it says stay where you are.
    pluck(cue, 0., "A5", .5, .42, .7); pluck(cue, .010, "E6", .3, .34, .7)
    cue.sing(.02, .9, .16, [(0., 880.), (.9, 872.)], [(0., 0.), (.05, 1.), (.9, 0.)], .35, 11., (1., .3, .1))
    cue.keep("pup_high", .8, .08)


def pup_pull():
    cue = Take(2.4, 1317)
    # Four strings go tight, a wheel turns, and everything creaks.
    for i, name in enumerate(("D3", "F3", "A3", "B3")):
        pluck(cue, .03*i, name, .34, .30, .8)
    at = .20
    while at < 1.95:
        cue.strike(at, 1500., .16, IRON, .016, .8, .0003, .006)
        cue.strike(at+.004, 420., .22, WOOD, .022, .6, .0005, .006)
        at += .098
    creak(cue, .25, .85, .24, 150., 290.); creak(cue, 1.1, .85, .24, 180., 330.)
    cue.keep("pup_pull", .5, .05)


def pup_door():
    cue = Take(1.2, 1318)
    # The trapdoor falls open.
    for hz, k in ((170., .9), (262., .6), (431., .35)):
        cue.strike(0., hz, k, WOOD, .055, .75, .0005, .006); cue.strike(.17, hz*.92, k*.6, WOOD, .050, .6, .0006, .006)
    cue.tone(0., .28, 1.1, 130., 50., .03, .001, .07, .3)
    creak(cue, .03, .22, .20, 320., 190.)
    cue.keep("pup_door", .6, .07)


def pup_snap():
    cue = Take(1.5, 1319)
    # Four strings break, one after another, and the cross falls.
    for i, (at, name) in enumerate(((0., "A4"), (.05, "D5"), (.085, "F4"), (.13, "B4"))):
        hz = note(name)
        cue.tick(at, 1.1, 1200, 9000, .0014)
        cue.sing(at, .36, .30, [(0., hz*1.6), (.05, hz*.9), (.36, hz*.42)], [(0., 0.), (.004, 1.), (.36, 0.)], .4, 25., (1., .6, .4, .25))
    for at, k in ((.55, .8), (.68, .5), (.76, .3)):
        cue.strike(at, 390., k, WOOD, .035, .6, .0005, .006)
    cue.keep("pup_snap", .6, .07)


def pup_march():
    cue = Take(2.9, 1320)
    # Small wooden feet on a wooden floor, and a drum for a king who is as big as a chair. Four steps, and the game plays them over and over.
    beat = 3.14159/5.5
    for i in range(4):
        at = .02+beat*i
        cue.strike(at, 520. if i % 2 else 455., .55, WOOD, .026, .7, .0004, .006)
        cue.tone(at, .10, .55, 165., 92., .015, .001, .03, .2)
        cue.strike(at+beat*.5, 610., .18, WOOD, .020, .6, .0004, .006)
        for k in range(3 if i % 2 else 1):
            cue.air(at+.075*k, .06, .7, 1500, 7000, .018)
    cue.keep("pup_march", .3, .03)


def pup_slash():
    cue = Take(.9, 1321)
    cue.sweep(0., .20, 1.8, [(0., 900.), (.10, 4200.), (.20, 1500.)], hump(.20, .10), 1.1)
    for k in range(5):
        cue.strike(.10, 2200.+710.*k, .16, PLATE, .10, .9, .0004, .008)
    cue.tone(.10, .16, .9, 170., 72., .02, .001, .04, .3)
    cue.keep("pup_slash", .5, .05)


def pup_tok():
    cue = Take(.8, 1322)
    # Right on the crown.
    for hz, k in ((610., .9), (980., .6), (1480., .35)):
        cue.strike(0., hz, k, WOOD, .030, .85, .0003, .006)
    cue.strike(0., 1760., .30, BELL, .16, .7, .0005, .003)
    for i in range(4):
        cue.strike(.09+.07*i, 480.+40.*i, .26*(.75**i), WOOD, .022, .6, .0004, .006)
    cue.keep("pup_tok", .5, .05)


def pup_clatter():
    cue = Take(1.7, 1323)
    # He falls apart: a head, a crown and ten pieces of wood.
    for i in range(16):
        at = .02+.055*i*cue.rng.uniform(.75, 1.25)
        cue.strike(at, cue.rng.uniform(380., 900.), .60*(.90**i), WOOD, .030, .7, .0004, .006)
    for i in range(6):
        cue.strike(.30+.13*i*(.94**i), 1568., .22*(.80**i), BELL, .12, .6, .0005, .004)
    cue.keep("pup_clatter", .6, .07)


def pup_laugh():
    cue = Take(2.6, 1324)
    # His mouth is as wide as a door.
    beat = 3.14159/9.5
    for i in range(7):
        ha(cue, .10+beat*i, beat*.86, .95, 214.-9.*i+(18. if i % 3 == 0 else 0.))
    cue.wash(.1, 2.2, .5, [(0., 260.)], [(0., 1200.), (1.8, 3400.), (2.2, 900.)], hump(2.2, 1.7))
    cue.keep("pup_laugh", 1.0, .10)


def pup_house():
    cue = Take(1., 1325)
    # A rope is let go, and something wide comes down.
    cue.sweep(0., .44, 1.3, [(0., 1500.), (.44, 340.)], [(0., 0.), (.1, .5), (.40, 1.), (.44, 0.)], .8)
    cue.wash(0., .44, 1.0, [(0., 160.)], [(0., 2600.), (.44, 900.)], [(0., 0.), (.36, 1.), (.44, 0.)])
    for i in range(6):
        cue.strike(.02+.06*i, 1700.-90.*i, .12, IRON, .014, .8, .0003, .006)
    cue.keep("pup_house")


def pup_thump():
    cue = Take(1.9, 1326)
    # It stands, and it does not want to.
    cue.tone(0., .34, 1.4, 120., 44., .03, .001, .09, .3)
    for hz, k in ((150., .7), (243., .5), (390., .3)):
        cue.strike(0., hz, k, WOOD, .06, .7, .0006, .006)
    for at, long, a, b in ((.35, .42, 150., 215.), (.85, .38, 190., 280.), (1.28, .40, 230., 370.)):
        creak(cue, at, long, .20, a, b)
    cue.keep("pup_thump", .6, .06)


def pup_fall_house():
    cue = Take(.8, 1327)
    cue.sweep(0., .42, 1.8, [(0., 240.), (.42, 1300.)], [(0., 0.), (.36, 1.), (.42, 0.)], .8)
    creak(cue, 0., .30, .30, 260., 520.)
    cue.keep("pup_fall_house")


def pup_crash():
    cue = Take(1.8, 1328)
    # A whole house front lands flat on a stage.
    cue.tone(0., .55, 1.8, 104., 34., .04, .001, .14, .3)
    cue.air(0., .16, 3.2, 120, 3800, .040)
    for hz, k in ((118., .8), (196., .7), (322., .5), (540., .3)):
        cue.strike(0., hz, k, WOOD, .075, .85, .0006, .007)
    cue.wash(.02, .9, 1.0, [(0., 160.)], [(0., 3000.), (.9, 600.)], hump(.9, .05))
    for i in range(9):
        cue.strike(.12+.07*i*cue.rng.uniform(.8, 1.2), cue.rng.uniform(300., 760.), .28*(.85**i), WOOD, .030, .6, .0005, .006)
    cue.keep("pup_crash", .8, .08)


def pup_choke():
    cue = Take(2.3, 1329)
    # The laugh stops in the middle of a syllable.
    ha(cue, 0., .14, .9, 210.)
    cue.tone(.13, .24, 1.1, 230., 82., .05, .003, .07, .2)
    for at, k in ((.42, 1.), (.90, .75), (1.36, .5)):
        growl(cue, at, .26, .9*k, [(0., 150.), (.06, 205.), (.26, 96.)], hump(.26, .06), [(0., 800.), (.08, 2100.), (.26, 600.)], 37.)
        cue.strike(at+.20, 700., .35*k, WOOD, .02, .7, .0004, .006)
    for i in range(5):
        cue.strike(.16+.12*i, note(("D7", "B6", "G6", "F#6", "D6")[i]), .07, GLASS, .12, .6, .001, .004)
    cue.keep("pup_choke", .7, .07)


def pup_roar():
    cue = Take(2.2, 1330)
    # A piece breaks out of his face, and he is not laughing now.
    for k in range(6):
        cue.strike(.004*k, 1900.+620.*k, .24, GLASS, .09, .9, .0003, .009)
    cue.tick(0., 1.3, 1500, 9500, .002)
    growl(cue, .06, 1.5, 1.1, [(0., 120.), (.22, 236.), (.9, 208.), (1.5, 92.)], [(0., 0.), (.10, .9), (.6, 1.), (1.5, 0.)], [(0., 600.), (.3, 2300.), (1.0, 1700.), (1.5, 500.)], 31., 1.03)
    growl(cue, .06, 1.5, .7, [(0., 60.), (.22, 118.), (.9, 104.), (1.5, 46.)], hump(1.5, .5), [(0., 300.), (.3, 1000.), (1.5, 260.)], 23.)
    cue.keep("pup_roar", 1.1, .10)


def pup_fall():
    cue = Take(5.6, 1331)
    # All strings break. A cloak sinks down, a mask rolls away, and then somebody in the last row begins to clap.
    for i in range(7):
        at = .05*i
        hz = note(("A4", "D5", "F4", "B4", "E5", "G4", "C5")[i])
        cue.tick(at, 1.0, 1200, 9000, .0014)
        cue.sing(at, .5, .26, [(0., hz*1.6), (.06, hz*.9), (.5, hz*.36)], [(0., 0.), (.004, 1.), (.5, 0.)], .4, 23., (1., .6, .4, .25))
    growl(cue, .15, 1.3, .8, [(0., 200.), (1.3, 58.)], hump(1.3, .2), [(0., 1500.), (1.3, 300.)], 17.)
    cloth(cue, .5, 1.5, 1.5, 2300.)
    at, gap, k = 1.55, .24, .8
    while gap > .03:
        cue.strike(at, 690., k*.7, SHELL, .05, .6, .0005, .005)
        at += gap; gap *= .76; k *= .84
    # Applause: hundreds of hands, each a little different.
    for _ in range(420):
        t = 2.4+2.7*cue.rng.random()**.8
        loud = min(1., (t-2.3)/.9)*min(1., (5.3-t)/.8)
        cue.air(t, .016, .30*loud*cue.rng.uniform(.4, 1.), cue.rng.uniform(700, 1300), cue.rng.uniform(3000, 6200), .005)
    for i, (at, name) in enumerate(((2.35, "D4"), (2.50, "A4"), (2.65, "F#4"), (2.85, "D5"), (3.05, "A5"))):
        cue.pad(at, 2.3, (name,), .11-.010*i, .4, let_go=1.5)
    cue.keep("pup_fall", 1.8, .14)


if __name__ == "__main__":
    import sys
    render([globals()[name] for name in sys.argv[1:]] or (room_58, pup_wake, pup_hands, pup_clap, pup_strum, pup_low, pup_high, pup_pull, pup_door, pup_snap, pup_march, pup_slash, pup_tok, pup_clatter,
            pup_laugh, pup_house, pup_thump, pup_fall_house, pup_crash, pup_choke, pup_roar, pup_fall))
