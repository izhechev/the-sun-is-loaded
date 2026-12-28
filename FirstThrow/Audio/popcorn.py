"""Corn, the rock it opens, and the secret room behind it. Run with Python 3, no packages needed."""
from studio import BELL, GLASS, PLATE, SHELL, WOOD, Take, hump, note, render
from umbra import rubble

# An upright piano that nobody has tuned since the last silent film.
UPRIGHT = ((1., 1., 1.), (2.003, .52, .72), (3.01, .34, .52), (4.03, .20, .40), (5.07, .13, .30), (6.12, .07, .22))


def key(cue, at, name, level, last=.42):
    cue.strike(at, note(name)*cue.rng.uniform(.997, 1.003), level, UPRIGHT, last, .5, .0012, .0032)
    cue.tick(at, level*.35, 700, 3600, .0022)


def kernel():
    cue = Take(.7, 851)
    # You pick one up: hard, small and promising.
    for at, hz, k in ((0., 1450., .8), (.075, 1930., 1.)):
        cue.strike(at, hz, .5*k, WOOD, .018, .8, .0003, .004)
        cue.drop(at, hz*.62, .30*k, .020, .6)
    cue.strike(.075, note("A6"), .10, GLASS, .20, .4, .002)
    cue.keep("kernel", .5, .06)


def kernel_throw():
    cue = Take(.7, 852)
    cue.sweep(0., .42, 1.4, [(0., 500.), (.16, 1700.), (.42, 700.)], hump(.42, .15), .9, .3, 21.)
    cue.keep("kernel_throw")


def kernel_land():
    cue = Take(.8, 853)
    for at, k in ((0., 1.), (.19, .55), (.30, .32), (.37, .18)):
        cue.strike(at, 1240.+300.*at, .8*k, WOOD, .016, .85, .0003, .006)
        cue.tone(at, .04, .3*k, 420., 260., .01, .001, .012, .1)
    cue.keep("kernel_land", .4, .05)


def kernel_heat():
    cue = Take(.9, 854)
    # Half a second of sizzling, and it gets higher and higher (kernel.gd).
    cue.sweep(0., .54, 1.3, [(0., 1800.), (.54, 5200.)], [(0., 0.), (.05, .4), (.50, 1.), (.54, 0.)], .8, .5, 47.)
    cue.sing(0., .53, .30, [(0., 420.), (.53, 1500.)], [(0., 0.), (.45, 1.), (.53, 0.)], .5, 31., (1., .3, .1))
    at, gap = .02, .09
    while at < .50:
        cue.strike(at, 1300.+900.*at, .35+.5*at, WOOD, .010, .85, .0003, .006)
        at += gap
        gap *= .84
        gap = max(gap, .018)
    cue.keep("kernel_heat")


def corn_pop():
    cue = Take(2.2, 855)
    # One enormous pop, and then crumbs come down for a while.
    cue.tick(0., 2.2, 900, 8000, .0024)
    cue.tone(0., .34, 1.4, 210., 52., .030, .001, .10, .5)
    cue.tone(.004, .12, 1.0, 620., 240., .018, .001, .030, .3)
    cue.sweep(0., .50, 2.2, [(0., 3000.), (.08, 1200.), (.50, 400.)], [(0., 0.), (.004, 1.), (.10, .5), (.50, 0.)], .7)
    for i in range(24):
        at = .28+1.35*cue.rng.random()**1.4
        k = cue.rng.uniform(.25, 1.)*(1.-.5*at/1.7)
        cue.tick(at, .30*k, 900, 4200, .0020)
        cue.tone(at, .05, .16*k, cue.rng.uniform(260., 420.), 180., .012, .001, .016, .2)
    cue.keep("corn_pop", .7, .08, drive=1.6)


def rock_solid():
    cue = Take(.7, 861)
    cue.strike(0., 236., 1., SHELL, .020, .8, .0004, .004)
    cue.tone(0., .12, .9, 150., 84., .016, .001, .030, .3)
    cue.tick(0., .8, 1200, 7000, .0014)
    cue.keep("rock_solid", .4, .04)


def rock_hollow():
    cue = Take(1.7, 862)
    # The same knock, but there is a room behind it.
    cue.strike(0., 176., 1., WOOD, .110, .6, .0006, .004)
    cue.tone(0., .50, 1., 104., 88., .05, .003, .16, .2)
    cue.tick(0., .5, 900, 4000, .0016)
    for at, k in ((.13, .45), (.27, .24), (.42, .12)):
        cue.strike(at, 172., k, WOOD, .080, .4, .002, .004)
    # And somebody in there is showing a film.
    for i in range(16):
        cue.tick(.40+.045*i, .055*(1.-i/18.), 1800, 5200, .0012)
    cue.keep("rock_hollow", 1.6, .24, .4, 1.2)


def rock_break():
    cue = Take(2.4, 863)
    cue.tone(0., .50, 1.3, 128., 38., .05, .002, .16, .5)
    cue.strike(0., 190., .7, SHELL, .040, .7, .0005, .006)
    cue.wash(0., 1.1, 2.6, [(0., 90.)], [(0., 3200.), (.25, 1500.), (1.1, 500.)], [(0., 0.), (.006, 1.), (.3, .45), (1.1, 0.)])
    rubble(cue, .03, 1.5, 26, .50)
    cue.keep("rock_break", .9, .08, drive=1.5)


def secret():
    cue = Take(2.6, 864)
    # You were right. Six bells go up, and the last one stays.
    for at, name, k in ((0., "D5", .5), (.085, "F#5", .55), (.17, "G#5", .6), (.255, "B5", .7), (.34, "D6", .8), (.46, "F#6", 1.)):
        cue.strike(at, note(name), .34*k, BELL, .20 if at < .4 else .80, .5, .0010, .002)
    cue.pad(.34, 2.0, ("D4", "F#4", "A4", "D5"), .13, .22, let_go=1.4)
    cue.strike(.60, note("A6"), .07, GLASS, .5, .35, .004)
    cue.keep("secret", 1.6, .14)


def popcorn():
    cue = Take(3.0, 865)
    # The whole bag at once. A few single ones first, then all of them, then rain on velvet.
    for at in [.0, .055, .10, .135, .165, .19]+[.21+.52*cue.rng.random()**1.3 for _ in range(34)]:
        k = cue.rng.uniform(.4, 1.)
        cue.tick(at, .9*k, 1100, 7000, .0020)
        cue.tone(at, .07, .55*k, cue.rng.uniform(420., 900.), cue.rng.uniform(150., 260.), .014, .001, .022, .3)
    cue.pad(.18, 2.4, ("D3", "A3", "D4", "F#4", "A4"), .10, .30, let_go=1.9)
    for at, name, gain, last in ((.42, "F#5", .20, .24), (.50, "A5", .25, .28), (.585, "D6", .42, .62), (.70, "F#6", .20, .50)):
        cue.strike(at, note(name), gain, BELL, last, .42, .0018)
    for i in range(44):
        at = .8+1.7*cue.rng.random()**1.4
        cue.tone(at, .05, .13*cue.rng.uniform(.3, 1.)*(1.2-at/2.6), cue.rng.uniform(240., 420.), 160., .012, .001, .016, .2)
        cue.tick(at, .10, 700, 3000, .0024)
    cue.keep("popcorn", 1.2, .10)


def room_9():
    cue = Take(3.4, 209)
    # A projector that never stops, and a piano under the screen.
    for i in range(64):
        at = .045*i
        k = min(1., at/.3)*min(1., (3.0-at)/.8)
        cue.tick(at, .13*k*(1. if i % 2 else .7), 1500, 5200, .0013)
    for at, name, k in ((.20, "D3", .7), (.42, "A3", .45), (.42, "D4", .4), (.42, "F#4", .4), (.64, "A2", .7), (.86, "A3", .45), (.86, "C#4", .4), (.86, "G4", .4),
                        (1.08, "D3", .7), (1.30, "A3", .4), (1.30, "F#4", .4), (1.52, "D3", .65), (1.96, "D2", .7), (1.96, "D3", .5)):
        key(cue, at, name, .20*k, .20)
    for at, name, k in ((.20, "F#5", .8), (.31, "A5", .8), (.42, "B5", .9), (.53, "A5", .7), (.64, "E5", .8), (.75, "G5", .8), (.86, "A5", .9), (.97, "G5", .7),
                        (1.08, "F#5", .9), (1.19, "E5", .7), (1.30, "D5", .8), (1.41, "B4", .7), (1.52, "D5", 1.), (1.96, "D6", .8), (1.96, "F#5", .5)):
        key(cue, at, name, .26*k, .30)
    cue.keep("room_9", 1.1, .12, low_cut=60.)


if __name__ == "__main__":
    render((kernel, kernel_throw, kernel_land, kernel_heat, corn_pop, rock_solid, rock_hollow, rock_break, secret, popcorn, room_9))
