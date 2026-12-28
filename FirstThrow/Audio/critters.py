"""The snail, the moon hare, the kettle and the anglerfish. Run with Python 3, no packages needed."""
from studio import BELL, IRON, PLATE, SHELL, WOOD, Take, hump, note, render
from umbra import growl, rubble


def snail_wind():
    cue = Take(1.4, 801)
    # Everything slides in with a wet pop, and then the wheel begins to turn on the floor.
    cue.sweep(0., .28, 1.0, [(0., 1300.), (.28, 380.)], hump(.28, .08), .9)
    cue.tone(.26, .10, .9, 420., 900., .012, .002, .022, .2)
    at, gap = .40, .125
    while at < 1.18:
        cue.strike(at, 360.+300.*(at-.4), .55, SHELL, .024, .7, .0004, .004)
        cue.tone(at, .06, .45, 150., 88., .014, .002, .018, .2)
        at += gap
        gap = max(.040, gap*.86)
    cue.sweep(.45, .85, .6, [(0., 260.), (.85, 1100.)], [(0., 0.), (.6, 1.), (.85, 0.)], .8, .4, 27.)
    cue.keep("snail_wind")


def snail_roll():
    cue = Take(1.4, 802)
    cue.wash(0., 1.25, 2.0, [(0., 70.)], [(0., 520.), (.5, 980.), (1.25, 420.)], [(0., 0.), (.05, 1.), (.7, .85), (1.25, 0.)])
    for i in range(17):
        at = .01+.070*i
        cue.strike(at, 300.+34.*(i % 4), .40*(1.-.035*i), SHELL, .022, .65, .0004, .004)
        cue.tone(at, .06, .40*(1.-.035*i), 118., 70., .012, .002, .018, .2)
    cue.keep("snail_roll")


def snail_flip():
    cue = Take(1.6, 803)
    # A coin the size of a table falls on its side.
    at, gap, k = 0., .23, 1.
    while gap > .024:
        cue.strike(at, 470., .8*k, SHELL, .030, .8, .0003, .005)
        cue.tone(at, .10, .55*k, 170., 96., .02, .002, .03, .2)
        at += gap
        gap *= .80
        k *= .90
    cue.sing(.12, .50, .18, [(0., 520.), (.2, 760.), (.5, 400.)], hump(.5, .2), .7, 12., (1., .4, .2))
    cue.keep("snail_flip")


def snail_hop():
    cue = Take(.8, 804)
    cue.tone(0., .30, 1.0, 180., 460., .09, .004, .10, .25)
    cue.sweep(0., .45, .7, [(0., 400.), (.2, 1500.), (.45, 600.)], hump(.45, .18), .8)
    cue.keep("snail_hop")


def snail_land():
    cue = Take(.6, 805)
    cue.tone(0., .22, 1.0, 190., 84., .03, .002, .05, .25)
    cue.strike(0., 410., .4, SHELL, .024, .6)
    cue.wash(.01, .22, .7, [(0., 600.)], [(0., 3600.), (.22, 1400.)], hump(.22, .03))
    cue.keep("snail_land")


def hare_hop():
    cue = Take(.6, 811)
    cue.tone(0., .22, .9, 230., 560., .08, .004, .06, .15)
    cue.tone(.33, .14, .7, 170., 92., .03, .002, .035, .2)
    cue.keep("hare_hop")


def hare_wind():
    cue = Take(1.4, 812)
    # Three swings to get going, each longer than the last.
    for at, long, k in ((0., .32, .6), (.34, .36, .8), (.72, .46, 1.)):
        cue.sweep(at, long, 1.5*k, [(0., 260.), (long*.55, 1000.+300.*k), (long, 340.)], hump(long, long*.55), .9)
    growl(cue, .10, .95, .38, [(0., 210.), (.5, 250.), (.95, 300.)], hump(.95, .6), [(0., 900.), (.6, 1900.), (.95, 1300.)], 34.)
    cue.keep("hare_wind")


def hare_fly():
    cue = Take(2.6, 813)
    # It turns and turns: far away, past your ear, and back again.
    for i in range(23):
        at = .02+.100*i
        near = max(0., 1.-abs(at-.52)/.55)+max(0., 1.-abs(at-1.82)/.55)
        cue.sweep(at, .17, .35+1.35*near, [(0., 300.), (.08, 760.+520.*near), (.17, 320.)], hump(.17, .08), 1.0)
    cue.keep("hare_fly", near=.4)


def hare_catch():
    cue = Take(.6, 814)
    for hz, k in ((390., .9), (610., .6), (980., .35)):
        cue.strike(0., hz, k, WOOD, .034, .7, .0004, .005)
    cue.tone(0., .16, .7, 170., 90., .02, .002, .04, .2)
    cue.keep("hare_catch", .3, .05)


def kettle_whistle():
    cue = Take(1.7, 821)
    # The lid claps faster and faster, and over it the whistle climbs.
    at, gap = .02, .14
    while at < 1.15:
        cue.strike(at, 880., .22+.16*at, IRON, .030, .8, .0003, .006)
        at += gap
        gap = max(.042, gap*.90)
    cue.sing(.10, 1.20, .52, [(0., 620.), (.5, 1240.), (1.0, 2050.), (1.20, 2280.)], [(0., 0.), (.35, .35), (1.05, 1.), (1.20, 0.)], .22, 27., (1., .28, .10))
    cue.wash(.05, 1.20, .7, [(0., 1200.), (1.2, 2600.)], [(0., 5200.), (1.2, 9500.)], [(0., 0.), (1.0, 1.), (1.2, 0.)])
    for i in range(20):
        cue.tone(.02+1.1*cue.rng.random(), .06, .22, cue.rng.uniform(160., 330.), cue.rng.uniform(300., 620.), .02, .004, .018, .2)
    cue.keep("kettle_whistle", .5, .05)


def kettle_steam():
    cue = Take(1.9, 822)
    cue.wash(0., 1.65, 2.6, [(0., 620.), (1.6, 900.)], [(0., 9800.), (1.6, 6800.)], [(0., 0.), (.02, 1.), (1.40, .85), (1.65, 0.)])
    cue.sweep(0., 1.6, .8, [(0., 1500.), (.8, 2100.), (1.6, 900.)], [(0., 0.), (.03, 1.), (1.3, .8), (1.6, 0.)], 1.1, .35, 31.)
    cue.tone(0., .22, .7, 190., 80., .03, .002, .06, .2)
    cue.keep("kettle_steam", near=.4)


def kettle_lid():
    cue = Take(1.1, 823)
    for i, at in enumerate((0., .15, .26, .34, .40, .445)):
        cue.strike(at, 760.+20.*i, .8*(.72**i), IRON, .075, .75, .0003, .005)
    cue.wash(.02, .60, .5, [(0., 1500.)], [(0., 7000.), (.6, 3000.)], hump(.6, .08))
    cue.keep("kettle_lid", .6, .07)


def angler_dim():
    cue = Take(1.9, 831)
    # Somebody turns the light down, and something large comes closer.
    cue.sing(0., .95, .40, [(0., 620.), (.95, 84.)], [(0., 0.), (.04, 1.), (.7, .6), (.95, 0.)], .12, 6., (1., .3, .1))
    cue.pad(.20, 1.6, ("D2", "A2", "Eb3"), .30, .5, let_go=.7)
    for at, hz in ((.55, 540.), (.86, 420.), (1.20, 610.)):
        cue.drop(at, hz, .22)
    cue.keep("angler_dim", 1.6, .18)


def angler_blink():
    cue = Take(.8, 832)
    for at, hz in ((0., 1175.), (.22, 1568.)):
        cue.strike(at, hz, .7, BELL, .11, .6, .0008, .002)
        cue.tick(at, .4, 2200, 9000, .0009)
    cue.keep("angler_blink", .7, .10)


def angler_lunge():
    cue = Take(.9, 833)
    cue.sweep(0., .50, 1.8, [(0., 220.), (.22, 1500.), (.50, 420.)], hump(.50, .24), .8)
    cue.wash(0., .50, 1.4, [(0., 160.)], [(0., 900.), (.24, 4200.), (.5, 900.)], hump(.50, .24))
    growl(cue, .02, .46, .55, [(0., 88.), (.3, 150.), (.46, 120.)], hump(.46, .26), [(0., 420.), (.3, 1500.), (.46, 700.)], 29.)
    cue.keep("angler_lunge", .4, .05)


def angler_snap():
    cue = Take(.8, 834)
    # Forty needles close at once.
    for i in range(7):
        cue.strike(.003*i, 1500.+260.*i, .26, PLATE, .010, .9, .0002, .008)
    for hz, k in ((480., .9), (760., .6)):
        cue.strike(0., hz, k, WOOD, .022, .85, .0003, .006)
    cue.tone(0., .20, .8, 180., 70., .025, .001, .05, .3)
    cue.keep("angler_snap", .5, .06)


def angler_ow():
    cue = Take(1.4, 835)
    # The lantern gets a knock, and so does whoever it belongs to.
    cue.strike(0., note("D6"), .8, BELL, .22, .8, .0004, .004)
    cue.tick(0., .8, 1800, 9500, .0012)
    cue.sing(.05, .80, .34, [(0., 640.), (.16, 430.), (.8, 170.)], [(0., 0.), (.03, 1.), (.8, 0.)], 1.1, 13., (1., .5, .3, .2))
    rubble(cue, .1, .4, 5, .05)
    cue.keep("angler_ow", .9, .10)


if __name__ == "__main__":
    render((snail_wind, snail_roll, snail_flip, snail_hop, snail_land, hare_hop, hare_wind, hare_fly, hare_catch, kettle_whistle, kettle_steam, kettle_lid,
            angler_dim, angler_blink, angler_lunge, angler_snap, angler_ow))
