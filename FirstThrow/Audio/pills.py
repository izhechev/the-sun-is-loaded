"""What a pill sounds like while it works: two bars of a party behind a wall, and lightning in a small room. Run with Python 3, no packages needed."""
from studio import BELL, GLASS, Take, hump, note, render

BEAT = 60./128.


def rave():
    """Two bars that fit onto themselves. Kick on every beat, hats between them, a bass that answers, and one chord."""
    cue = Take(8*BEAT, 701)
    for i in range(8):
        at = i*BEAT
        cue.tone(at, .24, .95, 152, 46, .030, .0014, .075, .35)
        cue.tick(at, .22, 900, 5000, .0010)
        cue.air(at+BEAT/2, .045, .30, 6000, 12000, .012)
        if i % 2:
            for k, late in ((.35, 0.), (.45, .010), (.65, .021)):
                cue.air(at+late, .07 if late > .02 else .010, k, 1000, 6500, .022 if late > .02 else .004)
    for step, name in ((.5, "D2"), (.75, "D2"), (1.5, "D2"), (2.5, "F2"), (2.75, "F2"), (3.5, "A1"), (4.5, "D2"), (4.75, "D3"), (5.5, "D2"), (6.5, "C2"), (6.75, "C2"), (7.5, "A1")):
        hz = note(name)
        cue.sing(step*BEAT, .17, .40, [(0., hz), (.17, hz)], [(0., 0.), (.008, 1.), (.10, .7), (.17, 0.)], 0., 5., (1., .55, .40, .28, .18, .10))
    for step, names, k in ((0.75, ("D4", "F4", "A4"), .10), (2.25, ("D4", "F4", "A4"), .08), (4.75, ("D4", "F4", "C5"), .10), (6.25, ("C4", "E4", "G4"), .09)):
        for name in names:
            hz = note(name)
            cue.sing(step*BEAT, .26, k, [(0., hz*1.006), (.26, hz)], [(0., 0.), (.01, 1.), (.09, .5), (.26, 0.)], .10, 6., (1., .7, .5, .35, .25, .15))
    cue.keep("rave", near=.3, end=.004)


def zap():
    """A crack, and the air closes behind it."""
    cue = Take(1.1, 711)
    cue.tick(0., 1.2, 1800, 12000, .0012)
    for i in range(7):
        cue.air(.004+.021*i*(1.+.5*cue.rng.random()), .020, .95*(1.-.11*i), 1400, 9500, .0045)
    cue.sweep(0., .34, .85, [(0., 5200.), (.10, 1500.), (.34, 420.)], [(0., 1.), (.05, .7), (.34, 0.)], .9, .5, 71.)
    cue.tone(.0, .30, .62, 210, 52, .045, .002, .09, .5)
    cue.strike(.012, 1864., .10, GLASS, .12, .5)
    cue.keep("zap", .5, .10)


if __name__ == "__main__":
    render((rave, zap))
