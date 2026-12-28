"""Three throats, a long tail and all the water of a well: the sounds of the fourth boss. Run with Python 3, no packages needed."""
from studio import IRON, WOOD, Take, hump, note, render
from umbra import growl, rubble

LOW = (1., .62, .38, .22, .12)


def hiss(cue, at, long, level, low=2400., high=8200., top=None):
    """Air between teeth."""
    cue.wash(at, long, level*1.7, [(0., low), (long, low*1.25)], [(0., high), (long, high*.75)], top or [(0., 0.), (long*.12, 1.), (long*.7, .7), (long, 0.)])


def throat(cue, at, long, level, pitch, open_=1., rough=26.):
    """One of her voices: a low rattle that opens and closes. `pitch` is a list of points."""
    growl(cue, at, long, level, pitch, [(0., 0.), (long*.12, 1.), (long*.65, .85), (long, 0.)], [(0., 420.*open_), (long*.3, 1350.*open_), (long, 380.*open_)], rough)


def splash(cue, at, level, drops=14, wide=.9):
    cue.wash(at, .55, level*2.0, [(0., 260.), (.55, 420.)], [(0., 7600.), (.55, 2600.)], [(0., 0.), (.010, 1.), (.16, .5), (.55, 0.)])
    cue.tone(at, .30, level*.8, 210., 74., .04, .002, .07, .2)
    for i in range(drops):
        cue.drop(at+.05+wide*cue.rng.random()**1.4, cue.rng.uniform(520., 1500.), level*.30*cue.rng.uniform(.5, 1.))


def pour(cue, at, long, level):
    """Water that falls into water."""
    cue.wash(at, long, level*1.2, [(0., 380.)], [(0., 3600.), (long*.5, 5200.), (long, 3800.)], [(0., 0.), (long*.18, 1.), (long*.8, .9), (long, 0.)])
    for i in range(int(long*26)):
        cue.drop(at+.1+(long-.3)*cue.rng.random(), cue.rng.uniform(420., 1300.), level*.13*cue.rng.uniform(.4, 1.))


def room_38():
    cue = Take(3.2, 701)
    # Drops that fall a long way down, and something big that breathes in the dark.
    for at, hz, k in ((.15, 880., .30), (.95, 660., .22), (1.42, 1175., .18), (2.10, 784., .16)):
        cue.drop(at, hz, k)
    cue.sweep(.0, 3.0, .22, [(0., 160.), (1.3, 330.), (3.0, 150.)], hump(3.0, 1.3), .8)
    throat(cue, .70, 1.9, .16, [(0., 38.), (.9, 46.), (1.9, 34.)], .6, 17.)
    cue.strike(.50, note("D3"), .10, IRON, .50, .35, .004)
    cue.keep("room_38", 2.8, .30, .30, 1.35)


def lam_rise():
    cue = Take(2.0, 702)
    # Three necks slide out of the pit, scale by scale.
    for i, at in enumerate((.05, .36, .66)):
        cue.sweep(at, .85, 1.0, [(0., 240.), (.5, 820.+90.*i), (.85, 420.)], hump(.85, .45), .8, .4, 19.)
        rubble(cue, at+.05, at+.60, 9, .06)
    hiss(cue, 1.05, .70, .35)
    cue.keep("lam_rise", 1.2, .12)


def lam_wake():
    cue = Take(2.6, 703)
    # One after another, and not one of them in tune with the others.
    throat(cue, .02, 1.5, .85, [(0., 64.), (.4, 112.), (1.5, 70.)], 1., 24.)
    throat(cue, .22, 1.5, .60, [(0., 104.), (.4, 188.), (1.5, 118.)], 1.35, 31.)
    throat(cue, .40, 1.6, .50, [(0., 150.), (.4, 262.), (1.6, 150.)], 1.7, 37.)
    hiss(cue, 1.20, 1.0, .40)
    cue.keep("lam_wake", 1.8, .17)


def lam_hiss():
    cue = Take(.9, 704)
    hiss(cue, 0., .60, .8)
    throat(cue, .02, .50, .34, [(0., 92.), (.2, 120.), (.5, 86.)], 1.2, 33.)
    cue.keep("lam_hiss", .8, .10)


def lam_tick():
    cue = Take(.5, 705)
    # She clicks her tongue at the lane she means.
    cue.tone(0., .10, 1.0, 1250., 560., .010, .001, .020, .2)
    cue.strike(.0, 620., .5, WOOD, .030, .7, .0004)
    cue.tick(0., .7, 1500, 8000, .0010)
    cue.keep("lam_tick", .7, .10)


def lam_snap():
    cue = Take(1.1, 706)
    # A mouth full of teeth shuts on nothing, or on you.
    for hz, k in ((420., .9), (690., .7), (1120., .5), (1740., .3)):
        cue.strike(0., hz, k, WOOD, .026, .85, .0003, .006)
    cue.tick(.0, 1.3, 900, 8500, .0018)
    cue.tone(0., .28, .9, 190., 62., .03, .001, .07, .3)
    hiss(cue, .04, .30, .30)
    cue.keep("lam_snap", .8, .09)


def lam_drink():
    cue = Take(3.0, 707)
    # Air, dust and the last drops go down a very long throat.
    cue.sweep(0., 2.8, .85, [(0., 300.), (1.2, 900.), (2.7, 1900.)], [(0., 0.), (.45, .55), (1.8, 1.), (2.65, .9), (2.8, 0.)], .75, .25, 13.)
    for i in range(9):
        at = .35+.265*i
        cue.tone(at, .22, .42, 150.+9.*i, 290.+16.*i, .06, .010, .055, .3)
    throat(cue, .10, 2.6, .24, [(0., 44.), (2.6, 74.)], .7, 15.)
    cue.keep("lam_drink", .9, .10)


def lam_choke():
    cue = Take(2.3, 708)
    cue.tone(0., .20, 1.0, 330., 96., .05, .004, .07, .25)
    cue.wash(.10, .50, 1.6, [(0., 2000.)], [(0., 9500.), (.5, 6000.)], [(0., 0.), (.02, 1.), (.5, 0.)])
    for at, k in ((.42, 1.), (.84, .8), (1.26, .62), (1.70, .45)):
        growl(cue, at, .28, 1.0*k, [(0., 126.), (.28, 62.)], [(0., 0.), (.018, 1.), (.10, .6), (.28, 0.)], [(0., 1700.), (.09, 850.), (.28, 380.)], 39.)
        cue.drop(at+.12, 640.*k+260., .26*k)
    cue.keep("lam_choke", .9, .10)


def lam_gurgle():
    cue = Take(1.0, 709)
    for i in range(12):
        cue.tone(.02+.060*i, .10, .55, 170.+22.*(i % 4), 300.+38.*(i % 5), .030, .006, .026, .3)
    throat(cue, 0., .75, .40, [(0., 70.), (.75, 118.)], .9, 21.)
    cue.keep("lam_gurgle", .8, .09)


def lam_spit():
    cue = Take(.8, 710)
    cue.tone(0., .14, 1.0, 180., 520., .035, .002, .045, .3)
    cue.sweep(.02, .50, 1.3, [(0., 700.), (.12, 2300.), (.50, 900.)], hump(.50, .10), .9)
    cue.embers(.03, .50, 90, .28, 1.4, .3)
    cue.keep("lam_spit", .6, .07)


def lam_scorch():
    cue = Take(1.0, 711)
    cue.tone(0., .30, 1.1, 170., 58., .035, .002, .08, .25)
    cue.wash(0., .65, 1.8, [(0., 700.), (.65, 1500.)], [(0., 9000.), (.65, 4200.)], [(0., 0.), (.010, 1.), (.18, .5), (.65, 0.)])
    cue.embers(.02, .70, 190, .5, 1.5, .3)
    cue.keep("lam_scorch", .5, .06)


def lam_tail():
    cue = Take(1.5, 712)
    # It comes out over the edge and falls on the floor, link by link.
    cue.sweep(0., 1.0, 1.0, [(0., 200.), (.6, 640.), (1.0, 300.)], hump(1.0, .55), .8, .35, 21.)
    for i in range(11):
        at = .30+.066*i
        cue.tone(at, .10, .50-.02*i, 124., 60., .02, .002, .026, .3)
        cue.strike(at, 300.+24.*i, .12, WOOD, .020, .6)
    cue.keep("lam_tail", .8, .09)


def lam_sweep():
    cue = Take(1.7, 713)
    cue.sweep(0., 1.5, 1.6, [(0., 170.), (.78, 760.), (1.5, 190.)], hump(1.5, .80), .9)
    cue.wash(.10, 1.3, .9, [(0., 500.)], [(0., 1500.), (.7, 4600.), (1.3, 1500.)], hump(1.3, .70))
    cue.keep("lam_sweep", .6, .07)


def lam_pop():
    cue = Take(1.9, 714)
    # A balloon as big as a cow, full of water.
    cue.tick(0., 2.4, 700, 9500, .0026)
    cue.tone(0., .34, 1.2, 260., 62., .025, .001, .08, .3)
    splash(cue, .015, .95, 20, 1.1)
    cue.keep("lam_pop", 1.2, .12)


def lam_roar():
    cue = Take(2.6, 715)
    # Whoever is left screams, and behind them the frog begins to pour.
    throat(cue, .05, 1.7, .90, [(0., 96.), (.3, 172.), (1.7, 78.)], 1.2, 27.)
    throat(cue, .12, 1.6, .62, [(0., 150.), (.3, 268.), (1.6, 120.)], 1.6, 34.)
    pour(cue, .60, 1.8, .42)
    cue.keep("lam_roar", 1.6, .15)


def lam_fall():
    cue = Take(5.4, 716)
    # It swells, it bursts, and then everything she has drunk comes home.
    growl(cue, 0., 1.35, .9, [(0., 80.), (1.2, 250.), (1.35, 270.)], [(0., 0.), (.10, .7), (1.2, 1.), (1.35, 0.)], [(0., 500.), (1.25, 2300.), (1.35, 2400.)], 29.)
    cue.sing(.30, 1.02, .22, [(0., 240.), (1.0, 900.)], [(0., 0.), (.8, 1.), (1.02, 0.)], .4, 11., LOW)
    cue.tick(1.36, 2.4, 700, 9500, .0026)
    cue.tone(1.36, .5, 1.4, 230., 44., .03, .001, .13, .3)
    splash(cue, 1.37, 1.0, 26, 1.6)
    pour(cue, 1.70, 3.2, .52)
    cue.pad(1.95, 3.3, ("D3", "A3", "D4", "E4", "F#4", "A4"), .20, .9, let_go=2.0)
    for at, name in ((2.30, "D5"), (2.48, "F#5"), (2.66, "A5"), (2.84, "D6"), (3.20, "B5"), (3.38, "D6"), (3.56, "F#6")):
        cue.drop(at, note(name), .22, .09, .04)
    cue.keep("lam_fall", 2.4, .15)


if __name__ == "__main__":
    render((room_38, lam_rise, lam_wake, lam_hiss, lam_tick, lam_snap, lam_drink, lam_choke, lam_gurgle, lam_spit, lam_scorch, lam_tail, lam_sweep, lam_pop, lam_roar, lam_fall))
