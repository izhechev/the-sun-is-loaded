"""What the newer treasures sound like when they do something. Run with Python 3, no packages needed."""
from studio import BELL, GLASS, PLATE, WOOD, Take, hump, note, render


def baby_fly():
    cue = Take(.7, 871)
    # A very small battle cry.
    cue.sing(0., .42, .5, [(0., 620.), (.10, 980.), (.42, 760.)], hump(.42, .12), .8, 17., (1., .30, .12))
    cue.sweep(0., .42, .8, [(0., 700.), (.2, 2300.), (.42, 900.)], hump(.42, .2), .9)
    cue.keep("baby_fly")


def baby_hit():
    cue = Take(.8, 872)
    cue.strike(0., note("D6"), .5, BELL, .16, .6, .0006, .002)
    cue.strike(.002, note("A6"), .2, GLASS, .14, .5, .001)
    cue.tone(0., .09, .8, 330., 150., .014, .002, .022, .2)
    cue.tick(0., .7, 1500, 8000, .0012)
    cue.keep("baby_hit", .4, .05)


def phoenix():
    cue = Take(3.4, 873)
    # The shell cracks, a flame goes up, and there you are again.
    for i, at in enumerate((0., .07, .12, .155, .18)):
        cue.strike(at, 1500.+170.*i, .5+.1*i, WOOD, .012, .9, .0003, .008)
        cue.tick(at, .8, 1800, 9000, .0012)
    cue.sweep(.18, 1.3, 2.0, [(0., 260.), (.5, 1700.), (1.3, 700.)], [(0., 0.), (.10, 1.), (.6, .6), (1.3, 0.)], .7, .35, 19.)
    cue.embers(.2, 1.9, 120, .5, 1., 1.2)
    cue.pad(.22, 2.9, ("D3", "A3", "D4", "F#4", "A4"), .16, .30, let_go=2.2)
    for at, name, k in ((.26, "D5", .5), (.37, "F#5", .6), (.48, "A5", .7), (.60, "D6", 1.), (.78, "F#6", .55), (1.02, "A6", .35)):
        cue.strike(at, note(name), .34*k, BELL, .55, .45, .0014)
    cue.keep("phoenix", 1.8, .14)


def umbrella():
    cue = Take(.8, 874)
    # It opens, and something bounces off.
    cue.sweep(0., .12, 1.6, [(0., 500.), (.09, 1500.), (.12, 900.)], hump(.12, .08), .8)
    cue.tone(.085, .20, 1., 190., 118., .02, .002, .05, .5)
    cue.strike(.085, 330., .6, WOOD, .030, .5, .0006, .004)
    cue.wash(.085, .22, .9, [(0., 300.)], [(0., 3400.), (.22, 1200.)], hump(.22, .012))
    cue.keep("umbrella", .5, .06)


def globe():
    cue = Take(2.4, 875)
    # Glass and a small winter, and then it is very quiet.
    cue.strike(0., 1320., .7, GLASS, .34, .8, .0004, .004)
    cue.tick(0., 1.2, 2200, 9500, .0014)
    for i in range(18):
        at = .02+.9*cue.rng.random()**1.6
        cue.strike(at, cue.rng.uniform(2200., 5200.), .12*cue.rng.uniform(.3, 1.), GLASS, .10, .6, .0004)
    cue.sing(.05, 1.6, .26, [(0., 1400.), (.5, 700.), (1.6, 340.)], [(0., 0.), (.06, 1.), (1.6, 0.)], .12, 5., (1., .2, .08))
    cue.wash(.05, 1.8, 1.1, [(0., 1400.)], [(0., 6800.), (1.8, 2600.)], [(0., 0.), (.12, 1.), (1.8, 0.)])
    cue.keep("globe", 1.4, .14)


def honey():
    cue = Take(1.1, 876)
    # A big spoonful of it.
    cue.tone(0., .22, 1., 260., 120., .05, .006, .07, .25)
    cue.sweep(0., .55, 1., [(0., 900.), (.2, 420.), (.55, 700.)], [(0., 0.), (.03, 1.), (.55, 0.)], .9, .5, 11.)
    for at, hz, k in ((.16, 420., .5), (.29, 330., .42), (.46, 390., .3)):
        cue.drop(at, hz, .5*k, .045, .5)
    cue.keep("honey", .4, .05)


def firework():
    cue = Take(2.6, 877)
    cue.tone(0., .42, 1.4, 150., 46., .035, .001, .12, .5)
    cue.tick(0., 2., 900, 8000, .0022)
    cue.sweep(0., .8, 2.2, [(0., 2600.), (.12, 900.), (.8, 300.)], [(0., 0.), (.004, 1.), (.16, .45), (.8, 0.)], .7)
    # Then every star crackles by itself.
    for i in range(70):
        at = .10+1.5*cue.rng.random()**1.5
        cue.tick(at, .55*cue.rng.uniform(.2, 1.)*(1.1-at/1.8), 2200, 9800, .0011)
    for i, name in enumerate(("A5", "D6", "F#6", "A6", "B6")):
        cue.strike(.05+.045*i, note(name), .09, PLATE, .30, .5, .001)
    cue.keep("firework", 1.0, .10, drive=1.5)


if __name__ == "__main__":
    render((baby_fly, baby_hit, phoenix, umbrella, globe, honey, firework))
