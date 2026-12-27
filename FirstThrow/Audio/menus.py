"""The shop's counter and the pause menu. Run with Python 3, no packages needed."""
from studio import BELL, Take, hump, note, render


def browse():
    """One tick per line of the list. Three of them, so it never sounds like a machine."""
    for i, (tape, offset, step) in enumerate((("click4", 0., -3), ("click5", 0., -4), ("switch12", .001, -5))):
        cue = Take(.25, 80+i)
        cue.play(tape, 0., 1., offset, .07, step, 6000)
        cue.keep("browse_%d" % (i+1), near=0., loud=(1., 1., .70)[i])


def buy():
    cue = Take(1.6, 84)
    # Three coins on the counter, and the bell beside them.
    cue.play("switch34", 0., 1., .105, .16, -1)
    cue.play("switch10", .085, .8, .106, .12, 1)
    cue.play("switch3", .160, .7, .050, .12)
    cue.strike(.300, 2093., .20, ((1., 1., 1.), (2.41, .62, .55), (3.93, .36, .32), (5.86, .2, .2)), .30, .55, .0006, .0016)
    cue.tick(.300, .3, 2500, 9000, .0008)
    cue.keep("buy")


def pause():
    """The world stops, and starts again. The same figure down and up."""
    for name, notes, air in (("pause", ("A4", "D4"), [(0., 1500.), (.40, 420.)]), ("resume", ("D4", "A4"), [(0., 420.), (.40, 1500.)])):
        cue = Take(.95, 90)
        cue.sweep(0., .46, .55, air, hump(.46, .22), .8)
        for i, pitch in enumerate(notes):
            cue.strike(.02+.085*i, note(pitch), .20, BELL, .16+.05*i, .18, .008)
        cue.keep(name, near=0.)


def buttons():
    cue = Take(.20, 95)
    cue.play("tick_001", 0., 1., 0., .04, -6, 5000)
    cue.keep("hover", near=0.)
    cue = Take(.30, 96)
    cue.play("switch7", 0., 1., .019, .10, -4, 6000)
    cue.tone(0., .07, .18, 150, 90, .012, .002, .014, .2)
    cue.keep("press", near=0.)


if __name__ == "__main__":
    render((browse, buy, pause, buttons))
