"""The Big Top, a circus tent that walks, and the ring it stands in. Run with Python 3, no packages needed."""
from fair import boing, drum, organ
from studio import BELL, GLASS, IRON, PLATE, SHELL, WOOD, Take, hump, note, render
from umbra import growl, rubble


def brass(cue, at, long, name, level, bright=1.):
    """A horn from a small band that has played too long."""
    hz = note(name)
    loud = [(0., 0.), (.03, 1.), (long*.7, .85), (long, 0.)]
    cue.sing(at, long, level, [(0., hz*.965), (.05, hz)], loud, .10, 5.6, (1., .82*bright, .66*bright, .5*bright, .36*bright, .24*bright, .16*bright, .1*bright))


def cloth(cue, at, long, level, high=2600.):
    """A lot of canvas that moves."""
    cue.wash(at, long, level, [(0., 120.)], [(0., 700.), (long*.4, high), (long, 600.)], hump(long, long*.4))


def slap(cue, at, level, hz=150.):
    """A big shoe that comes down flat."""
    cue.tone(at, .14, 1.0*level, hz, hz*.5, .022, .001, .04, .25)
    cue.air(at, .07, 2.2*level, 500, 5200, .016)


def room_48():
    cue = Take(3.2, 1201)
    # A roll on the small drum, and the band says that it begins.
    at, gap = 0., .058
    while at < .92:
        drum(cue, at, .10+.26*at, 205.)
        at += gap*cue.rng.uniform(.95, 1.05)
    drum(cue, .98, .55, 170.)
    for name, k in (("D4", .20), ("A4", .17), ("D5", .15), ("F#5", .11)):
        brass(cue, .98, .26, name, k); brass(cue, 1.34, .95, name, k*.95)
    for k in range(5):
        cue.strike(1.34, 3100.+640.*k, .05, PLATE, .30, .9, .002, .008)
    cue.keep("room_48", 1.5, .12)


def top_land():
    cue = Take(1.9, 1210)
    # It has been thrown up, and comes down on four shoes.
    for i, at in enumerate((0., .035, .08, .12)):
        slap(cue, at, 1.0-.12*i, 130.+9.*i)
    cue.tone(0., .7, 1.5, 88., 34., .05, .002, .20, .25)
    cloth(cue, .02, 1.0, 1.3)
    rubble(cue, .1, .7, 12, .06)
    cue.keep("top_land", .5, .05)


def top_wake():
    cue = Take(2.4, 1211)
    # A growl out of a big stomach, and an organ that takes a wrong breath.
    growl(cue, 0., 1.5, 1.0, [(0., 52.), (.45, 78.), (1.5, 46.)], [(0., 0.), (.25, 1.), (1.0, .8), (1.5, 0.)], [(0., 260.), (.5, 900.), (1.5, 300.)], 21.)
    for name, k in (("D3", .30), ("G#3", .24), ("D4", .22), ("G#4", .18), ("B4", .12)):
        organ(cue, .12, 1.25, name, k)
    cloth(cue, .0, 1.2, .8)
    cue.keep("top_wake", 1.0, .10)


def top_step():
    cue = Take(.5, 1212)
    slap(cue, 0., .8, 138.)
    cue.sing(.02, .11, .14, [(0., 620.), (.05, 880.), (.11, 540.)], hump(.11, .04), 0., 1., (1., .4, .2))
    cue.keep("top_step")


def top_roll():
    cue = Take(2.9, 1213)
    # The drum before the jump. Whoever listens knows when it is going to end.
    at = 0.
    while at < 2.62:
        k = at/2.62
        drum(cue, at, .16+.34*k**1.5, 190.+20.*k)
        at += .050*cue.rng.uniform(.95, 1.05)
    cue.wash(0., 2.7, .5, [(0., 900.)], [(0., 4200.), (2.6, 7200.)], [(0., 0.), (.2, .4), (2.5, 1.), (2.7, 0.)])
    cue.keep("top_roll", .4, .04)


def top_crash():
    cue = Take(1.9, 1214)
    # Something heavy, and the cymbal.
    cue.tone(0., .5, 1.6, 120., 38., .03, .001, .13, .3)
    cue.air(0., .10, 2.4, 160, 3000, .028)
    for k in range(9):
        cue.strike(.004, 1900.+510.*k+37.*(k*k % 7), .085, PLATE, .34, .95, .001, .012)
    cue.wash(0., 1.3, .9, [(0., 3000.)], [(0., 12000.), (1.3, 7000.)], [(0., 1.), (.12, .6), (1.3, 0.)])
    rubble(cue, .05, .5, 8, .05)
    cue.keep("top_crash", .8, .08)


def top_whistle():
    cue = Take(1.0, 1215)
    # A pea in a whistle: stand still.
    for at, long in ((0., .16), (.24, .42)):
        cue.sing(at, long, .45, [(0., 2250.), (.03, 2520.), (long, 2480.)], [(0., 0.), (.012, 1.), (long*.85, .9), (long, 0.)], 1.1, 33., (1., .22, .08))
        cue.wash(at, long, .5, [(0., 2200.)], [(0., 7000.)], hump(long, long*.3))
    cue.keep("top_whistle", .7, .06)


def top_toss():
    cue = Take(.9, 1216)
    for i in range(6):
        cue.sweep(.045*i, .30, .55, [(0., 420.+40.*i), (.16, 1300.+90.*i), (.30, 520.)], hump(.30, .14), .9, .5, 31.)
    cue.keep("top_toss")


def top_club():
    cue = Take(1.0, 1217)
    # Eight pieces of wood hit the ground within a moment.
    for i in range(8):
        at = .004+.012*i*cue.rng.uniform(.7, 1.3)
        cue.strike(at, 460.+75.*(i*3 % 5), .55, WOOD, .038, .75, .0004, .006)
        cue.tone(at, .09, .4, 170., 90., .015, .001, .025, .2)
    for i in range(6):
        cue.strike(.17+.06*i*cue.rng.uniform(.8, 1.2), 520.+60.*i, .20*(.8**i), WOOD, .034, .6, .0005, .006)
    cue.keep("top_club", .4, .05)


def top_boom():
    cue = Take(1.4, 1218)
    cue.tone(0., .6, 1.7, 150., 36., .034, .001, .14, .3)
    cue.air(0., .16, 3.0, 120, 3600, .045)
    cue.wash(.03, .7, 1.0, [(0., 120.)], [(0., 2600.), (.7, 500.)], hump(.7, .05))
    cue.sing(.06, .75, .16, [(0., 1250.), (.75, 520.)], [(0., 0.), (.05, 1.), (.75, 0.)], .1, 6., (1., .2))
    cue.keep("top_boom", .5, .05)


def top_bounce():
    cue = Take(1.0, 1219)
    cue.tone(0., .4, 1.6, 132., 42., .03, .001, .11, .3)
    boing(cue, .01, 104., .45, .4, .25)
    cue.air(0., .08, 1.8, 200, 3400, .022)
    rubble(cue, .02, .4, 9, .05)
    cue.keep("top_bounce", .3, .04)


def top_rope():
    cue = Take(1.0, 1220)
    # It whistles overhead, slaps the ground, and is gone again.
    cue.sweep(0., .90, 1.5, [(0., 240.), (.45, 900.), (.62, 1500.), (.90, 300.)], hump(.90, .60), .8)
    cue.wash(.0, .9, .6, [(0., 200.)], [(0., 900.), (.6, 3600.), (.9, 700.)], hump(.9, .6))
    cue.keep("top_rope")


def top_open():
    cue = Take(2.4, 1221)
    # Rings run over a rail, and something in there breathes in.
    for i in range(12):
        cue.strike(.02+.035*i, 1850.+80.*(i*5 % 7), .16, IRON, .022, .8, .0003, .006)
    cloth(cue, 0., .7, 1.0, 3200.)
    growl(cue, .15, 1.95, .75, [(0., 60.), (1.4, 96.), (1.95, 118.)], [(0., 0.), (.5, .6), (1.75, 1.), (1.95, 0.)], [(0., 300.), (1.5, 1100.), (1.95, 1500.)], 27.)
    cue.wash(.2, 1.9, .9, [(0., 200.), (1.9, 500.)], [(0., 700.), (1.7, 3400.), (1.9, 1200.)], [(0., 0.), (1.6, 1.), (1.9, 0.)])
    cue.keep("top_open", .8, .07)


def top_honk():
    cue = Take(1.1, 1222)
    # Two horns that were never in tune.
    for at, long in ((0., .16), (.24, .34)):
        for hz, k in ((311., .5), (392., .42)):
            cue.sing(at, long, k, [(0., hz*.93), (.03, hz), (long, hz*.97)], [(0., 0.), (.012, 1.), (long*.8, .9), (long, 0.)], .3, 21., (1., .9, .8, .6, .5, .3, .2, .12))
    cue.keep("top_honk", .4, .05)


def top_car():
    cue = Take(1.8, 1223)
    # Little motors go past you, in a hurry.
    for hz, off in ((74., 0.), (87., .05)):
        growl(cue, off, 1.5, .55, [(0., hz), (.75, hz*1.6), (.95, hz*1.35), (1.5, hz*1.25)], hump(1.5, .85), [(0., 500.), (.8, 2100.), (1.5, 700.)], 41., 1.03)
    cue.sweep(.3, 1.1, 1.1, [(0., 300.), (.55, 1300.), (1.1, 380.)], hump(1.1, .56), .7)
    cue.keep("top_car")


def top_choke():
    cue = Take(2.2, 1224)
    # A gulp, and then it coughs up sparks and one wrong note.
    cue.tone(0., .30, 1.2, 210., 74., .06, .004, .08, .2)
    for at, k in ((.34, 1.), (.86, .8), (1.34, .55)):
        growl(cue, at, .34, .9*k, [(0., 96.), (.08, 140.), (.34, 72.)], hump(.34, .07), [(0., 700.), (.1, 1700.), (.34, 500.)], 35.)
        cloth(cue, at, .30, .8*k, 3000.)
    organ(cue, .36, .5, "G#4", .16); organ(cue, .88, .4, "D#4", .14)
    for i in range(6):
        cue.strike(.10+.13*i, note(("D7", "A6", "F#7", "E7", "D7", "A6")[i]), .07, GLASS, .12, .6, .001, .004)
    cue.keep("top_choke", .7, .07)


def top_roar():
    cue = Take(2.2, 1225)
    growl(cue, 0., 1.7, 1.1, [(0., 58.), (.25, 112.), (.9, 98.), (1.7, 50.)], [(0., 0.), (.12, .9), (.6, 1.), (1.7, 0.)], [(0., 300.), (.35, 1300.), (1.0, 1000.), (1.7, 300.)], 26.)
    for name, k in (("D3", .26), ("G#3", .24), ("C#4", .20), ("G4", .18), ("C#5", .13)):
        organ(cue, .05, 1.3, name, k)
    cloth(cue, 0., 1.4, 1.1, 3400.)
    # And a rope that tears.
    cue.strike(.02, 900., .5, WOOD, .02, .9, .0003, .01)
    cue.tick(.02, .9, 1500, 8000, .002)
    cue.keep("top_roar", 1.0, .10)


def top_fall():
    cue = Take(5.2, 1226)
    # The air goes out of a tent as big as a house: one long, sinking breath, the organ slides down with it, and four shoes hit the ground.
    for name, k in (("D3", .24), ("A3", .20), ("D4", .18), ("F#4", .15)):
        hz = note(name)
        cue.sing(.1, 2.3, k, [(0., hz), (.5, hz), (2.3, hz*.42)], [(0., 0.), (.05, 1.), (1.6, .8), (2.3, 0.)], .35, 5.4, (1., .12, .42, .06, .2, .03, .08))
    cloth(cue, 0., 2.7, 1.6, 2600.)
    growl(cue, 0., 1.4, .8, [(0., 96.), (1.4, 38.)], hump(1.4, .2), [(0., 1100.), (1.4, 260.)], 19.)
    for i, at in enumerate((1.50, 1.72, 2.02, 2.16)):
        slap(cue, at, .75-.10*i, 140.-6.*i)
    # Then it is morning.
    for i, (at, name) in enumerate(((2.45, "D4"), (2.60, "F#4"), (2.75, "A4"), (2.95, "D5"), (3.20, "F#5"))):
        cue.pad(at, 2.2, (name,), .13-.012*i, .35, let_go=1.5)
        cue.strike(at, note(name)*2., .10, BELL, .5, .4, .002, .002)
    cue.keep("top_fall", 1.6, .14)


if __name__ == "__main__":
    render((room_48, top_land, top_wake, top_step, top_roll, top_crash, top_whistle, top_toss, top_club, top_boom, top_bounce, top_rope, top_open,
            top_honk, top_car, top_choke, top_roar, top_fall))
