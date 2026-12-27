"""Portals, the rooms behind them, and waking up. Run with Python 3, no packages needed."""
from studio import BELL, GLASS, PLATE, Take, hump, note, render


def portal():
    cue = Take(1.8, 21)
    # A ring of light opens (portal.gd): .39 s to full size, then it settles. Sparks run around it.
    cue.sweep(0., 1.05, 1., [(0., 240.), (.45, 1300.), (1.05, 480.)], hump(1.05, .42), .7)
    for i in range(14):
        at = .08+.75*(i/14.)**.8
        name = ("D5", "A5", "D6", "E6", "F#6", "A6", "B6")[i//2]
        cue.strike(at, note(name)*cue.rng.uniform(.998, 1.002), .026*cue.rng.uniform(.6, 1.), GLASS, .22, .5, .002)
    cue.keep("portal")


def gate():
    cue = Take(1.3, 44)
    # Through the light, and out of it on the other side.
    cue.sweep(0., .64, 1., [(0., 400.), (.30, 1650.), (.64, 420.)], hump(.64, .28), .7)
    cue.tone(.02, .55, .10, 96, 58, .12, .12, .18, .2)
    for i, name in enumerate(("A6", "F#6", "D6", "A5", "D5")):
        cue.strike(.24+.065*i, note(name), .009, GLASS, .24, .45, .004)
    cue.keep("gate")


def prick():
    cue = Take(.70, 31)
    # A thorn. Short and dry, and it takes a heart with it.
    cue.play("scratch_002", 0., 1.1, .030, .10, -7, 7000)
    cue.air(0., .014, 1.6, 2500, 9000, .005)
    cue.tone(.026, .18, .46, 176, 78, .020, .003, .042, .28)
    cue.keep("prick")


def rooms():
    """One short figure per room, heard with its name. All from the same scale, each from what the room is made of."""
    # 1, the Glasshouse: panes and a few drops.
    cue = Take(2.4, 201)
    for i, (at, name, gain) in enumerate(((0., "A5", .30), (.13, "D6", .26), (.31, "F#6", .22), (.42, "E6", .16), (.66, "A6", .12), (.93, "D6", .10))):
        cue.strike(at, note(name), gain, GLASS, .42, .35, .003)
    cue.pad(0., 2.0, ("D4", "A4"), .07, .5)
    cue.keep("room_1", 1.4, .12)
    # 2, Moon Court: open and cool. Two voices that never quite meet.
    cue = Take(2.6, 202)
    for at, name, gain in ((0., "E4", .20), (.10, "B4", .18), (.36, "E5", .13), (.66, "F#5", .10)):
        hz = note(name)
        cue.sing(at, 1.9-at, gain, [(0., hz*.985), (.25, hz)], hump(1.9-at, .55), .10, 4.6, (1., .10, .08, .02))
    cue.keep("room_2", 1.8, .12, drive=.35)
    # 3, the Sun Vault: brass in the sun.
    cue = Take(2.6, 203)
    cue.pad(0., 2.3, ("D3", "A3", "D4", "F#4", "A4"), .15, .55, let_go=1.5, lean=-.10, warm=1.15)
    cue.strike(.02, 146.8, .16, PLATE, .70, .2, .012, .003)
    cue.strike(.42, note("D6"), .07, BELL, .5, .3, .004)
    cue.keep("room_3", 1.6, .14)
    # 4, the Thorn Vault: the same room gone wrong, half a step too close.
    cue = Take(2.6, 204)
    cue.pad(0., 2.3, ("D3", "D#3", "A3", "C4"), .20, .65, let_go=1.4, voices=2)
    for name, gain in (("A4", .08), ("G#4", .07)):
        hz = note(name)
        cue.sing(.2, 1.9, gain, [(0., hz*1.02), (1.9, hz*.93)], hump(1.9, .8), .20, 5.6, (1., .2, .1))
    cue.keep("room_4", 2.0, .16, .3)
    # 5, the Ember Forge: a hammer far away, and the coals.
    cue = Take(2.4, 205)
    for at, k in ((.05, 1.), (.47, .62), (.60, .40)):
        cue.play("switch8", at, 1.2*k, .110, .25, -5+cue.rng.uniform(-.4, .4))
        cue.strike(at, 1720., .07*k, PLATE, .12, .7, .0004, .005)
    cue.embers(0., 2.2, 230, .07, 1., 1.)
    cue.pad(0., 2.0, ("D3", "A3"), .035, .6)
    cue.keep("room_5", 1.0, .05)
    # 6, the Green Room: the little bell over a shop door.
    cue = Take(2.0, 206)
    at = 0.
    for i in range(7):
        k = (1., .55, .8, .42, .55, .28, .2)[i]
        cue.strike(at, 1975.*cue.rng.uniform(.997, 1.003), .34*k, ((1., 1., 1.), (2.41, .62, .55), (3.93, .36, .32), (5.86, .2, .2)), .22, .55, .0006, .0016)
        cue.tick(at, .18*k, 2500, 9000, .0008)
        at += (.092, .108, .10, .125, .14, .17, .2)[i]
    cue.keep("room_6", .7, .06)
    # 7, the Sunken Temple: drops in a flooded hall.
    cue = Take(2.6, 207)
    for at, step, gain in ((0., 0., 1.), (.42, 5., .70), (.60, -3., .45), (1.12, 8., .35), (1.50, 2., .20)):
        cue.play("drop_002", at, gain, 0., .2, step)
        cue.drop(at, 700.*2.**(step/12.), .5*gain, .020, 1.1)
    cue.pad(0., 2.2, ("D3", "A3", "E4"), .030, .8)
    cue.keep("room_7", 2.0, .09, .30, 1.25)
    # 8, Eclipse Hall: one low breath before the roar.
    cue = Take(2.4, 208)
    cue.pad(0., 2.1, ("D2", "A2", "D3", "D#3"), .34, 1.05, let_go=.8, voices=2, warm=1.0)
    cue.wash(0., 1.7, .8, [(0., 60.)], [(0., 240.), (1.35, 1100.), (1.7, 400.)], hump(1.7, 1.36))
    cue.keep("room_8", 1.8, .10, .3)


def morning():
    cue = Take(4.2, 888)
    # The sun comes back: the same open chord as when the boss falls (umbra.py).
    for at, name, gain in ((0., "D3", .30), (.06, "A3", .26), (.12, "D4", .22), (.20, "F#4", .17), (.28, "A4", .13), (.40, "D5", .09), (.60, "F#5", .045)):
        cue.pad(at, 3.7-at, (name,), gain*.62, .62, let_go=2.7)
    for i, (at, name) in enumerate(((.55, "D6"), (.72, "A5"), (.90, "F#6"), (1.13, "E6"), (1.40, "A6"), (1.78, "D6"))):
        cue.strike(at, note(name), .075-.008*i, GLASS, .5, .32, .005)
    cue.keep("morning", 1.8, .12)


if __name__ == "__main__":
    render((portal, gate, prick, rooms, morning))
