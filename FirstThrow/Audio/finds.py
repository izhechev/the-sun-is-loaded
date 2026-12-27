"""What you find and pick up: coins, hearts, items, the chest and the crystal. Run with Python 3, no packages needed."""
from studio import BARS, BELL, GLASS, PLATE, WOOD, Take, hump, note, render


def knock(cue, at, loud, hz=118.):
    """A heart beats behind a wall."""
    cue.strike(at, hz, loud, WOOD, .014, .35, .0006)
    cue.tone(at, .14, .22*loud, hz*.62, hz*.44, .026, .010, .030, .15)


def coins():
    """Five coins, each a little higher, for when you pick up several in a row."""
    tapes = (("switch3", .050), ("switch34", .105), ("switch2", .040), ("switch10", .106), ("switch6", .112))
    for i, name in enumerate(("A5", "B5", "D6", "E6", "F#6")):
        cue = Take(.95, 301+i)
        # Real metal first, then the thin ring of a coin as it settles against the others.
        tape, offset = tapes[i]
        cue.play(tape, 0., 1.45, offset, .30, .9*i, 8500)
        for at, k, pitch in ((.002, 1., 1.), (.045, .72, 1.13), (.101, .34, .95)):
            hz = 4600.*(1.+.06*i)*pitch*cue.rng.uniform(.95, 1.06)
            cue.tick(at, .30*k, 2500, 10000, .0010)
            cue.strike(at, hz, .21*k, PLATE, .063 if at < .01 else .090, .62, .0002, .004)
        # A hint of gold. More than a hint, and five in a row turn into a telephone.
        cue.strike(.044, note(name), .16, BELL, .13, .28, .002)
        cue.keep("coin_%d" % (i+1), loud=(1., .73, .79, 1., 1.)[i])


def heart():
    cue = Take(1.4, 77)
    # Two beats, and something warm that opens above them.
    knock(cue, 0., 1.)
    knock(cue, .175, .74, 128.)
    for i, name in enumerate(("D4", "F#4", "A4", "D5", "F#5")):
        cue.strike(.115+.062*i, note(name), .24-.02*i, BELL, .34, .22, .010)
    cue.pad(.12, 1.1, ("D4", "A4", "D5"), .10, .24)
    cue.keep("heart", .8, .10)


def flare():
    cue = Take(1.5, 99)
    # It catches fire, and rings twice because there are two of them.
    cue.embers(0., 1.2, 240, 1.0, 1.25)
    cue.tone(.01, .24, .30, 170, 84, .030, .020, .070, .3)
    for at, name in ((.110, "A5"), (.225, "D6")):
        cue.strike(at, note(name), .13, BELL, .24, .45, .0018)
        cue.strike(at, note(name)*.5, .055, BELL, .28, .3, .003)
    cue.keep("flare")


def shield():
    cue = Take(1.7, 123)
    # A strap locks, the plate rings, and the light runs around its edge.
    cue.play("switch31", 0., .95, .134, .20, -5, 6000, 100)
    cue.strike(.014, 392., .44, PLATE, .36, .42, .0010, .003)
    cue.strike(.014, 660., .20, PLATE, .30, .50, .0008, .003)
    cue.tone(.012, .24, .40, 150, 96, .020, .003, .070, .3)
    for i, name in enumerate(("D5", "A5", "D6")):
        cue.strike(.085+.055*i, note(name), .20-.03*i, BELL, .40, .4, .004)
    cue.keep("shield", .9, .10)


def pill():
    cue = Take(1.15, 57)
    # Powder shakes in its shell. The chime behind it is a little out of tune with itself.
    at = 0.
    for i in range(8):
        k = (.7, .5, 1., .6, .9, .5, .7, .4)[i]
        cue.air(at, .030, 1.9*k, 3000, 9000, .012)
        cue.air(at, .012, .9*k, 900, 3500, .005)
        at += cue.rng.uniform(.022, .056)
    for name, gain in (("D4", .12), ("G#4", .09), ("C5", .06)):
        cue.strike(.13, note(name), gain, BELL, .36, .30, .012, .010)
    cue.keep("pill")


def appear():
    cue = Take(.95, 34)
    # A puff of air, and a few sparks on it.
    cue.sweep(0., .58, 1., [(0., 380.), (.30, 1500.), (.58, 480.)], hump(.58, .30), .7)
    for at, name, gain in ((.170, "D6", .035), (.215, "A6", .040), (.255, "F#6", .035), (.300, "D7", .035), (.350, "B6", .025), (.400, "E7", .020)):
        cue.strike(at, note(name), gain, GLASS, .080, .5, .0008)
    cue.keep("appear")


def chest():
    cue = Take(3.2, 640)
    # The latch gives way, and the lid swings up and stops. That takes a quarter of a second (vault.gd).
    cue.play("switch16", 0., 1.0, .132, .16, -2)
    cue.play("switch34", .060, .30, .105, .12, 4)
    cue.sweep(.050, .24, .34, [(0., 300.), (.16, 900.), (.24, 500.)], [(0., 0.), (.15, 1.), (.24, 0.)], .8)
    cue.play("switch31", .250, 1.15, .134, .30, -12)
    cue.strike(.262, 190, .62, WOOD, .016, .45, .0005)
    cue.tone(.262, .20, .62, 130, 68, .015, .002, .042, .25)
    # Light comes out of it, and climbs to where everything flies out.
    cue.pad(.150, 2.5, ("D3", "A3", "D4", "F#4", "A4"), .105, .33, let_go=2.05, lean=-.30)
    for at, name, gain, last in ((.300, "F#5", .22, .22), (.385, "A5", .27, .26), (.470, "D6", .46, .62), (.474, "F#5", .24, .60), (.478, "A5", .24, .60), (.560, "F#6", .20, .50), (.72, "A6", .09, .42)):
        cue.strike(at, note(name), gain, BELL, last, .42, .0018)
    # The chest sinks into the floor while the gold is still ringing.
    cue.wash(.29, .62, 1.7, [(0., 45.)], [(0., 260.), (.5, 160.)], [(0., 0.), (.12, 1.), (.40, .8), (.62, 0.)])
    for i in range(16):
        at = .47+.75*cue.rng.random()**1.5
        cue.strike(at, 4600.*cue.rng.uniform(.9, 1.35), .10*cue.rng.uniform(.4, 1.), PLATE, .070, .74, .0002, .004)
    cue.keep("chest", 1.7, .14, .5, 1.15)


def crystal():
    cue = Take(3.1, 666)
    # It breaks out of the thorns ...
    cue.air(0., .05, 2.0, 1500, 11000, .02)
    for i in range(17):
        at = .50*cue.rng.random()**2.4
        k = (1.-at)*cue.rng.uniform(.3, 1.)
        cue.strike(at, cue.rng.uniform(2600., 7600.), .36*k, GLASS, cue.rng.uniform(.012, .060), .85, .0002, .003)
        cue.air(at, .016, 1.5*k, 3500, 12000, .006)
    cue.tone(0., .26, .45, 146, 60, .022, .002, .070, .3)
    # ... and shrinks to nothing, while its voice climbs. In the minor, because this room is cursed.
    for name, gain, late in (("D4", .10, 0.), ("F4", .075, .02), ("A4", .065, .04)):
        hz = note(name)
        cue.sing(.12+late, .72, gain, [(0., hz), (.22, hz*1.25), (.68, hz*4.)], [(0., 0.), (.16, 1.), (.45, .5), (.72, 0.)], .12, 9., (1., .30, .16, .08))
    cue.pad(.20, 2.4, ("D3", "F3", "A3", "C#4", "E4"), .125, .42, let_go=1.8, lean=-.12)
    for at, name, gain in ((.47, "D6", .19), (.476, "A5", .13), (.56, "F6", .12), (.66, "E6", .09), (.80, "C#7", .05), (.98, "A6", .04)):
        cue.strike(at, note(name), gain, GLASS, .46, .36, .0014)
    cue.keep("crystal", 1.9, .10, .42, 1.2)


def reveal():
    cue = Take(2.6, 71)
    # Something comes up out of the chest, and the light gets warmer the higher it is. It is there after 1.3 seconds (drop.gd).
    cue.sweep(0., 1.5, .30, [(0., 420.), (1.2, 2600.), (1.5, 1900.)], hump(1.5, 1.15), .8, .3, 9.)
    for name, gain in (("D4", .085), ("A4", .065), ("F#5", .040)):
        hz = note(name)
        cue.sing(.05, 1.7, gain, [(0., hz*.5), (1.20, hz*.98), (1.34, hz), (1.7, hz)], [(0., 0.), (.7, .5), (1.28, 1.), (1.7, 0.)], .10, 5.6, (1., .26, .10))
    for i in range(14):
        at = .22+1.05*(i/13.)**.85
        name = ("D5", "F#5", "A5", "B5", "D6", "F#6", "A6")[min(6, i//2)]
        cue.strike(at, note(name)*(1. if i % 2 else 1.5), .030+.004*i, GLASS, .11, .5, .0010)
    for name, gain in (("D5", .16), ("A5", .15), ("D6", .13), ("F#6", .09)):
        cue.strike(1.31, note(name), gain, BELL, .52, .34, .004)
    cue.pad(1.18, 1.35, ("D4", "A4", "D5", "F#5"), .10, .20, let_go=1.1, lean=-.15)
    cue.keep("reveal", 1.7, .14, .5, 1.15)


def treasure():
    cue = Take(2.7, 72)
    # Yours. Four quick steps up, and the last one stays.
    for i, (name, low) in enumerate((("A4", "D4"), ("D5", "F#4"), ("F#5", "A4"))):
        at = .105*i
        cue.strike(at, note(name), .34, BELL, .20, .42, .0012)
        cue.strike(at, note(low), .16, BARS, .12, .40, .0010)
        cue.tick(at, .30, 2200, 9000, .0010)
    for name, gain in (("D4", .22), ("A4", .24), ("D5", .26), ("F#5", .24), ("A5", .30), ("D6", .16)):
        cue.strike(.330, note(name), gain, BELL, .74, .40, .0014)
    cue.tone(.330, .30, .42, 147, 73, .030, .003, .10, .25)
    cue.pad(.33, 2.1, ("D3", "A3", "D4", "F#4", "A4"), .115, .10, let_go=1.9, lean=-.20)
    for i in range(9):
        cue.strike(.42+.085*i, note(("A6", "D7", "F#6", "E7", "B6", "D7", "A6", "F#7", "D7")[i]), .042-.003*i, GLASS, .16, .55, .0008)
    cue.keep("treasure", 1.6, .14, .5, 1.1)


def pulse():
    cue = Take(.70, 13)
    # The crystal's heart: two knocks, then a rest (vault.gd).
    knock(cue, 0., 1., 112.)
    knock(cue, .26, .68, 124.)
    cue.keep("pulse")


if __name__ == "__main__":
    render((coins, heart, flare, shield, pill, appear, chest, crystal, reveal, treasure, pulse))
