"""Your powers, your pills and your shield. Run with Python 3, no packages needed."""
from studio import BELL, GLASS, PLATE, WOOD, Take, hump, note, render


def eclipse():
    cue = Take(2.3, 300)
    # The light goes out, and everything freezes over. The ice arrives between .12 and .55 s (miracle.gd).
    cue.tone(0., .95, .95, 210, 41, .11, .006, .26, .35)
    cue.wash(0., .7, 1.6, [(0., 40.)], [(0., 2600.), (.18, 420.), (.7, 130.)], [(0., 0.), (.03, 1.), (.7, 0.)])
    for i in range(46):
        at = .10+.62*cue.rng.random()**1.2
        cue.strike(at, cue.rng.uniform(2800., 8200.), .15*cue.rng.uniform(.2, 1.), GLASS, cue.rng.uniform(.008, .045), .85, .0002, .003)
        cue.air(at, .012, .5*cue.rng.random(), 4000, 12000, .005)
    for name, gain in (("A5", .040), ("E6", .030), ("B6", .018)):
        hz = note(name)
        cue.sing(.30, 1.8, gain, [(0., hz)], hump(1.8, .5), .05, 3.1, (1., .12, .05))
        cue.sing(.30, 1.8, gain*.8, [(0., hz*1.0045)], hump(1.8, .6), .04, 2.3, (1., .12, .05))
    cue.keep("eclipse")


def second():
    cue = Take(.40, 301)
    # One of the three seconds is over: ice ticks.
    cue.strike(0., 3150., .30, GLASS, .020, .8, .0002, .003)
    cue.tick(0., .5, 2500, 9000, .0010)
    cue.strike(.001, 196., .22, WOOD, .012, .4, .0006)
    cue.keep("second")


def thaw():
    cue = Take(1.3, 302)
    # It cracks, and the air moves again.
    for i in range(15):
        at = .34*cue.rng.random()**1.6
        k = (1.-1.8*at)*cue.rng.uniform(.3, 1.)
        cue.strike(at, cue.rng.uniform(2400., 7000.), .34*k, GLASS, cue.rng.uniform(.008, .035), .85, .0002, .003)
        cue.air(at, .014, 1.4*k, 3000, 11000, .006)
    cue.sweep(.05, .75, .55, [(0., 300.), (.42, 1700.), (.75, 700.)], hump(.75, .42), .7)
    for at, name, gain in ((.36, "D5", .022), (.44, "A5", .018), (.52, "D6", .014)):
        cue.strike(at, note(name), gain, BELL, .28, .35, .006)
    cue.keep("thaw")


def nova():
    cue = Take(2.6, 303)
    # A star goes off in your hand. When the blast is through, what is left of it still glows.
    cue.tone(0., .5, 1., 120, 38, .05, .002, .16, .4)
    cue.sweep(0., 1.4, 2.3, [(0., 2600.), (.10, 900.), (.5, 320.), (1.4, 140.)], [(0., 0.), (.004, 1.), (.12, .75), (.5, .25), (1.4, 0.)], .6)
    cue.embers(.1, 1.8, 80, .35)
    for i, name in enumerate(("D4", "A4", "D5", "F#5", "A5", "D6")):
        cue.strike(.30+.020*i, note(name), .030-.003*i, BELL, .55, .35, .050)
    cue.keep("nova")


def prism():
    cue = Take(.80, 311)
    # A hit jumps on to the next one: the light tears loose, flies up in a bow and lands.
    cue.sweep(0., .30, 1.5, [(0., 700.), (.15, 5200.), (.30, 1800.)], [(0., 0.), (.02, 1.), (.15, .55), (.30, 0.)], 1.3, .5, 41.)
    cue.sing(0., .24, .34, [(0., 420.), (.12, 1500.), (.24, 980.)], [(0., 0.), (.015, 1.), (.12, .6), (.24, 0.)], .5, 33., (1., .5, .3, .2))
    cue.strike(.205, 1480., .30, GLASS, .040, .70, .0004, .006)
    cue.strike(.207, 392., .30, WOOD, .020, .45, .0006)
    cue.keep("prism", .5, .07)


def ignite():
    cue = Take(1.2, 312)
    # Something hot catches: a soft breath of fire that settles down.
    cue.sweep(0., .95, 1.6, [(0., 240.), (.24, 1050.), (.55, 520.), (.95, 300.)], hump(.95, .24), .55, .45, 13.)
    cue.wash(0., 1.05, 1.1, [(0., 90.)], [(0., 400.), (.26, 1900.), (1.05, 500.)], hump(1.05, .26))
    cue.embers(.16, 1.0, 60, .16, 1.1)
    cue.keep("ignite", near=0.)


def freeze():
    cue = Take(1.5, 313)
    # Water goes hard from one side to the other, and the last click shuts it.
    for i in range(38):
        at = .015+.40*(i/37.)**.8+cue.rng.uniform(0., .012)
        k = cue.rng.uniform(.35, 1.)
        cue.strike(at, cue.rng.uniform(2600., 6800.)*(1.-.35*at), .17*k, GLASS, cue.rng.uniform(.010, .040), .82, .0002, .003)
        cue.air(at, .012, .8*k, 3800, 11500, .005)
    cue.strike(.430, 740., .42, GLASS, .16, .55, .0006, .004)
    cue.strike(.434, 210., .40, WOOD, .020, .40, .0006)
    for name, gain in (("A5", .050), ("E6", .038), ("B6", .022)):
        cue.sing(.36, 1.0, gain, [(0., note(name)*1.02), (1.0, note(name)*.99)], hump(1.0, .14), .05, 3.4, (1., .14, .06))
    cue.keep("freeze", 1.0, .10)


def deny():
    cue = Take(.45, 304)
    # Not now: two dull knocks, the second lower.
    for at, hz, k in ((0., 246., 1.), (.105, 207., .85)):
        cue.strike(at, hz, .8*k, WOOD, .017, .35, .0008)
        cue.air(at, .020, .7*k, 200, 1600, .008)
    cue.keep("deny")


def swallow():
    """Down it goes. You hear at once whether it was a good one."""
    for good in (True, False):
        cue = Take(2.1, 305+good)
        cue.play("drop_003", 0., .9, 0., .16, -9)
        cue.tone(.0, .11, .55, 330, 120, .030, .004, .036, .25)
        cue.tone(.085, .15, .60, 130, 330, .045, .010, .050, .25)
        cue.play("drop_002", .115, .55, 0., .16, -5)
        for i, name in enumerate(("D4", "F#4", "A4", "D5") if good else ("D4", "D#4", "G#4", "C5")):
            hz = note(name)
            bend = [(0., hz*.84), (.55, hz*1.0), (1.6, hz*1.02)] if good else [(0., hz*1.06), (.5, hz*.98), (1.6, hz*.74)]
            cue.sing(.26+.05*i, 1.6, .15-.022*i, bend, hump(1.6, .42), .22 if good else .42, 5.4 if good else 3.3, (1., .22, .10))
            cue.sing(.26+.05*i, 1.6, .11-.018*i, [(t, f*(1.006 if good else 1.018)) for t, f in bend], hump(1.6, .5), .22, 4.7 if good else 2.9, (1., .22, .10))
        cue.keep("trip_good" if good else "trip_bad", drive=.7)


def sober():
    cue = Take(1.9, 308)
    # Two voices a little apart find each other again.
    for name, gain in (("D4", .20), ("A4", .15), ("D5", .10)):
        hz = note(name)
        for off in (.94, 1.06):
            cue.sing(0., 1.6, gain*.6, [(0., hz*off), (.70, hz), (1.6, hz)], hump(1.6, .62), .25*abs(off-1.)*8., 5., (1., .18, .06))
    cue.strike(.74, note("D6"), .06, BELL, .35, .3, .005)
    cue.keep("sober", drive=.7)


def block():
    cue = Take(1.5, 309)
    # The plate takes it, and breaks.
    cue.play("switch8", 0., 1.6, .108, .28, -5)
    cue.play("switch1", .003, .8, .072, .25, -3)
    cue.strike(0., 870., .12, PLATE, .14, .70, .0004, .006)
    cue.tone(0., .16, .25, 150, 74, .018, .002, .035, .3)
    for i in range(7):
        cue.play("switch10", .12+.42*cue.rng.random()**1.3, .26*cue.rng.uniform(.3, 1.), .106, .08, cue.rng.uniform(-2., 5.))
    cue.keep("block")


def dodge():
    cue = Take(.75, 310)
    # It goes past your ear.
    cue.sweep(0., .52, 1., [(0., 700.), (.24, 1500.), (.52, 380.)], hump(.52, .24), .75)
    cue.keep("dodge")


if __name__ == "__main__":
    render((eclipse, second, thaw, nova, prism, ignite, freeze, deny, swallow, sober, block, dodge))
