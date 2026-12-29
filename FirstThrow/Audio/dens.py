"""The six secret rooms without popcorn: how each of them greets you, a machine with teeth, a dragon that sleeps lightly, water, stars and mirrors.
Run with Python 3, no packages needed."""
from math import sin, tau

from studio import BARS, BELL, GLASS, IRON, PLATE, SHELL, WOOD, Take, hump, note, render
from umbra import growl, rubble

BEAT = 60./128.


def clink(cue, at, level, hz=4400.):
    """One coin against another."""
    cue.tick(at, level*.8, 2500, 10000, .0010)
    cue.strike(at, hz*cue.rng.uniform(.93, 1.08), level, PLATE, cue.rng.uniform(.05, .09), .62, .0002, .004)


def room_19():
    cue = Take(2.7, 1901)
    # A door opens, and the music behind it gets loud.
    for i in range(5):
        at = .10+BEAT*i
        open_ = min(1., .25+.24*i)
        cue.tone(at, .26, .9*open_, 150, 45, .032, .002, .08, .35)
        cue.air(at+BEAT/2, .05, .34*open_*open_, 5000, 12000, .014)
        if i in (2, 4):
            cue.air(at, .09, .40*open_, 1200, 6500, .024)
    for i, name in enumerate(("D3", "D3", "F3", "D3", "A2", "D3")):
        hz = note(name)
        cue.sing(.10+BEAT*(.5+.75*i), .18, .16+.05*i, [(0., hz)], [(0., 0.), (.01, 1.), (.11, .6), (.18, 0.)], 0., 5., (1., .6, .45, .3, .2, .1))
    cue.pad(.9, 1.6, ("D4", "F4", "A4", "C5"), .07, .6)
    cue.keep("room_19", 1.1, .10)


def room_29():
    cue = Take(2.6, 1902)
    # A machine that is waiting for you plays its little tune.
    for i, name in enumerate(("D5", "F#5", "A5", "D6", "A5", "F#5", "A5", "D6", "F#6")):
        at = .03+.105*i
        cue.strike(at, note(name), .30, BARS, .13, .5, .001, .003)
        cue.sing(at, .10, .10, [(0., note(name))], [(0., 0.), (.008, 1.), (.08, .5), (.10, 0.)], 0., 5., (1., 0., .45, 0., .28, 0., .18))
    for i in range(7):
        clink(cue, 1.06+.07*i+.02*cue.rng.random(), .16*(1.-.08*i), 3900.+160.*i)
    cue.keep("room_29", 1.0, .12)


def room_39():
    cue = Take(3.4, 1903)
    # Stars come out one by one, over something very big and calm.
    cue.pad(0., 3.1, ("D3", "A3", "E4", "F#4"), .12, .9)
    for i, name in enumerate(("A6", "D7", "E6", "F#7", "B6", "A7", "D6")):
        cue.strike(.10+.27*i+.05*cue.rng.random(), note(name), .17*(1.-.06*i), GLASS, .30, .35, .003, .002)
    cue.keep("room_39", 2.6, .22, .25)


def room_49():
    cue = Take(3.2, 1904)
    # Coins slide somewhere, and something large breathes out.
    for i in range(16):
        clink(cue, .02+.9*(i/16.)**.7+.03*cue.rng.random(), .20*(1.-.035*i), 3600.+110.*(i*5 % 9))
    growl(cue, .95, 1.9, .55, [(0., 38.), (.7, 44.), (1.9, 32.)], [(0., 0.), (.5, 1.), (1.1, .7), (1.9, 0.)], [(0., 200.), (.7, 420.), (1.9, 180.)], 19.)
    cue.wash(.95, 1.9, .30, [(0., 160.), (1.9, 120.)], [(0., 700.), (.7, 1500.), (1.9, 500.)], hump(1.9, .7))
    cue.keep("room_49", 1.7, .13)


def room_59():
    cue = Take(3.0, 1905)
    # Water falls, and drops fall next to it.
    cue.wash(0., 2.7, .42, [(0., 500.)], [(0., 3200.), (1.2, 4200.), (2.7, 2600.)], hump(2.7, .9))
    for i in range(11):
        cue.drop(.12+.21*i+.06*cue.rng.random(), cue.rng.uniform(620., 1500.), .16, .030, .7)
    cue.pad(.2, 2.4, ("D4", "A4", "B4", "F#5"), .055, .8)
    cue.keep("room_59", 2.0, .18)


def room_69():
    cue = Take(3.0, 1906)
    # A music box, and the same tune from the other side of the glass.
    names = ("A5", "D6", "F#6", "E6", "D6")
    for i, name in enumerate(names):
        cue.strike(.03+.17*i, note(name), .28, BARS, .22, .45, .001, .003)
    for i, name in enumerate(reversed(names)):
        cue.sing(1.02+.17*i, .24, .12, [(0., note(name))], [(0., 0.), (.20, 1.), (.24, 0.)], 0., 1., (1., .25, .10))
    cue.strike(2.0, note("A6"), .16, GLASS, .35, .3, .003, .003)
    cue.keep("room_69", 2.1, .19, .28)


def slot_pull():
    cue = Take(.9, 1911)
    # The lever goes down against a spring and comes back.
    for i in range(7):
        cue.strike(.012+.020*i, 900.+70.*i, .20+.03*i, IRON, .012, .7, .0003, .006)
    cue.sing(.02, .20, .10, [(0., 180.), (.18, 420.)], [(0., 0.), (.04, 1.), (.20, 0.)], 0., 5., (1., .5, .35, .2))
    cue.strike(.20, 210., .75, WOOD, .05, .45, .0006, .005)
    cue.strike(.20, 1250., .30, IRON, .05, .6, .0004, .005)
    cue.strike(.50, 320., .35, WOOD, .03, .5, .0006, .005)
    cue.keep("slot_pull", .5, .07)


def slot_tick():
    cue = Take(.12, 1912)
    cue.tick(0., .45, 1800, 7000, .0010)
    cue.strike(0., 1500., .24, WOOD, .008, .7, .0002, .006)
    cue.keep("slot_tick", near=0.)


def slot_stop():
    cue = Take(.4, 1913)
    cue.tick(0., .5, 1200, 8000, .0012)
    cue.strike(0., 260., .80, WOOD, .035, .5, .0005, .005)
    cue.strike(.003, 1180., .34, IRON, .06, .6, .0003, .004)
    cue.keep("slot_stop", .35, .06)


def slot_miss():
    cue = Take(1.1, 1914)
    # Two notes down, and it can't help giggling.
    for at, name in ((0., "F4"), (.17, "D4")):
        cue.sing(at, .24, .30, [(0., note(name)), (.24, note(name)*.94)], [(0., 0.), (.012, 1.), (.14, .7), (.24, 0.)], .12, 7., (1., .1, .45, .1, .25, .05, .12))
    for i in range(4):
        cue.sing(.50+.085*i, .062, .16, [(0., 520.-26.*i), (.062, 430.-26.*i)], [(0., 0.), (.012, 1.), (.062, 0.)], 0., 5., (1., .55, .35, .18))
    cue.keep("slot_miss", .5, .08)


def slot_win():
    cue = Take(1.7, 1915)
    # Every bell it has, and a heap of coins.
    for i, name in enumerate(("D6", "F#6", "A6", "D7", "A6", "D7")):
        cue.strike(.02+.075*i, note(name), .30, BELL, .16, .55, .0006, .002)
    for i in range(24):
        clink(cue, .16+.034*i+.02*cue.rng.random(), .20*(1.-.025*i), 3500.+140.*(i*7 % 11))
    cue.wash(.18, .9, .30, [(0., 1800.)], [(0., 8000.), (.9, 5200.)], hump(.9, .25))
    cue.keep("slot_win", .9, .11)


def slot_bite():
    cue = Take(.8, 1916)
    # Teeth.
    growl(cue, 0., .22, .6, [(0., 95.), (.22, 150.)], [(0., 0.), (.10, 1.), (.22, 0.)], [(0., 500.), (.22, 1500.)], 31.)
    for at, k in ((.19, 1.), (.206, .5)):
        cue.strike(at, 1500., .50*k, SHELL, .022, .8, .0002, .006)
        cue.strike(at, 190., .85*k, WOOD, .045, .4, .0005, .004)
    cue.tick(.19, .8, 900, 6000, .0016)
    cue.strike(.20, 2350., .16, IRON, .12, .6, .0004, .004)
    cue.keep("slot_bite", .4, .06)


def slot_broke():
    cue = Take(1.7, 1917)
    # A spring too many, and it runs down.
    cue.sing(0., .55, .30, [(0., 260.), (.10, 880.), (.55, 300.)], [(0., 0.), (.02, 1.), (.30, .5), (.55, 0.)], 1.6, 21., (1., .5, .35, .25, .15))
    for i in range(9):
        cue.strike(.10+.055*i*(1.+.09*i), 1700.-110.*i, .26*(1.-.07*i), IRON, .03, .7, .0003, .006)
    cue.sing(.60, .85, .20, [(0., 210.), (.85, 52.)], [(0., 0.), (.05, 1.), (.6, .6), (.85, 0.)], .3, 11., (1., .6, .5, .35, .25, .15))
    cue.wash(.55, 1.0, .22, [(0., 1600.)], [(0., 7000.), (1.0, 3000.)], hump(1.0, .2))
    cue.keep("slot_broke", .7, .09)


def stars_go():
    cue = Take(1.9, 1921)
    # Two stars fly home, straight up.
    for late in (0., .13):
        cue.sweep(late, .75, .55, [(0., 900.), (.75, 5200.)], [(0., 0.), (.12, 1.), (.75, 0.)], 1.6)
        for i in range(9):
            cue.strike(late+.03+.062*i, note("D6")*2.**([0, 2, 4, 7, 9, 12, 14, 16, 19][i]/12.), .13*(1.-.05*i), GLASS, .13, .45, .001, .003)
    cue.keep("stars_go", 1.7, .16, .2)


def mirror_take():
    cue = Take(1.7, 1922)
    # A hand comes out of the glass, and the glass closes like water.
    cue.sing(0., .30, .22, [(0., note("A5"))], [(0., 0.), (.25, 1.), (.30, 0.)], 0., 1., (1., .4, .2))
    cue.strike(.28, note("A5"), .34, GLASS, .28, .5, .0008, .003)
    cue.strike(.30, note("D6"), .26, GLASS, .30, .45, .0008, .003)
    cue.sweep(.24, .6, .30, [(0., 4200.), (.6, 900.)], [(0., 0.), (.03, 1.), (.6, 0.)], 2.2, .4, 19.)
    cue.keep("mirror_take", 1.6, .16, .2)


def spring_drink():
    cue = Take(2.0, 1923)
    # Three swallows, and everything gets warm.
    for i in range(3):
        cue.drop(.02+.17*i, 420.+60.*i, .50, .034, .9)
        cue.wash(.03+.17*i, .10, .30, [(0., 300.)], [(0., 2200.), (.10, 900.)], hump(.10, .03))
    cue.pad(.42, 1.5, ("D4", "F#4", "A4", "D5", "F#5"), .15, .30, lean=-.10)
    for i, name in enumerate(("D6", "A6", "D7")):
        cue.strike(.55+.12*i, note(name), .16, BELL, .30, .35, .002, .002)
    cue.keep("spring_drink", 1.2, .13)


def dragon_wake():
    cue = Take(1.4, 1931)
    # A question, very deep, and coins that slide off a neck.
    growl(cue, 0., 1.15, .95, [(0., 44.), (.35, 66.), (1.15, 92.)], [(0., 0.), (.20, .8), (.8, 1.), (1.15, 0.)], [(0., 260.), (.6, 620.), (1.15, 980.)], 23.)
    for i in range(9):
        clink(cue, .16+.075*i+.03*cue.rng.random(), .13, 3300.+170.*(i*4 % 7))
    cue.keep("dragon_wake", .8, .09)


def dragon_snore():
    cue = Take(2.1, 1932)
    growl(cue, 0., .95, .55, [(0., 58.), (.95, 74.)], [(0., 0.), (.5, 1.), (.95, 0.)], [(0., 300.), (.5, 540.), (.95, 360.)], 17.)
    cue.wash(1.0, 1.0, .42, [(0., 300.)], [(0., 1800.), (.3, 2600.), (1.0, 700.)], hump(1.0, .25))
    cue.sing(1.02, .8, .05, [(0., 640.), (.8, 470.)], hump(.8, .3), .5, 6., (1., .3))
    cue.keep("dragon_snore", .9, .09)


def dragon_fire():
    cue = Take(1.9, 1933)
    growl(cue, 0., .8, .9, [(0., 90.), (.2, 150.), (.8, 80.)], [(0., 0.), (.08, 1.), (.8, 0.)], [(0., 700.), (.2, 1700.), (.8, 500.)], 33.)
    cue.wash(.04, 1.4, 1.0, [(0., 90.), (1.4, 140.)], [(0., 2400.), (.25, 5200.), (1.4, 700.)], [(0., 0.), (.10, 1.), (.5, .7), (1.4, 0.)])
    cue.embers(.10, 1.5, 150, .42)
    cue.tone(0., .7, .7, 105, 44, .12, .01, .25, .4)
    cue.keep("dragon_fire", .7, .08)


def step_coins():
    from steps import step
    for i in range(4):
        cue = Take(.55, 1941+i)
        step(cue)
        for k in range(6):
            clink(cue, .006+.09*cue.rng.random()**1.4, .11*cue.rng.uniform(.4, 1.), cue.rng.uniform(3000., 5200.))
        cue.wash(.0, .12, .14, [(0., 1500.)], [(0., 6500.)], hump(.12, .03))
        cue.keep("step_coins_%d" % (i+1), near=0., drive=.7)


if __name__ == "__main__":
    render((room_19, room_29, room_39, room_49, room_59, room_69, slot_pull, slot_tick, slot_stop, slot_miss, slot_win, slot_bite, slot_broke,
            stars_go, mirror_take, spring_drink, dragon_wake, dragon_snore, dragon_fire, step_coins))
