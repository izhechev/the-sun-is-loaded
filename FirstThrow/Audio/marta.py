"""Baba Marta, the second boss of the Lower World, and her yard. Run with Python 3, no packages needed."""
from math import sin, tau

from fair import squeak
from lower import thud
from studio import BARS, BELL, GLASS, IRON, SHELL, WOOD, Take, hump, note, render
from umbra import growl, rubble


def cackle(cue, at, count, hz, level, gap=.13):
    """She laughs, high and cracked."""
    for i in range(count):
        top = hz*(1.12 if i % 2 else 1.)*.985**i
        growl(cue, at+gap*i, gap*.80, level*(1.-.05*i), [(0., top*1.18), (.03, top*1.30), (gap*.80, top*.86)], hump(gap*.80, .03), [(0., 1300.), (.03, 2700.), (gap*.80, 1100.)], 37., 1.02)


def gust(cue, at, long, level, low, high, top):
    cue.wash(at, long, level, [(0., low*.7), (long*.5, low), (long, low*.7)], [(0., high*.4), (long*.5, high), (long, high*.4)], hump(long, top))
    cue.sweep(at, long, level*.45, [(0., low*1.6), (long*.5, high*.35), (long, low*1.4)], hump(long, top), 1.8)


def marta_wake():
    cue = Take(2.7, 3101)
    # A gust of wind around the corner, a broom, and then she has seen you.
    gust(cue, 0., 1.3, 1.2, 260., 2600., .55)
    for at in (.35, .78):
        cue.wash(at, .22, 1.3, [(0., 900.)], [(0., 5200.), (.22, 2600.)], hump(.22, .08))
    cackle(cue, 1.35, 7, 300., .80, .15)
    cue.keep("marta_wake", .9, .10)


def marta_turn():
    cue = Take(.9, 3102)
    # Her head turns around: a creak, and the air gets cold.
    for i in range(7):
        cue.strike(.016*i, 620.+38.*i, .30, WOOD, .012, .8, .0003, .008)
    cue.sing(.06, .60, .20, [(0., 1174.), (.6, 1318.)], hump(.6, .12), .15, 7., (1., .25, .10))
    gust(cue, .02, .62, .8, 500., 4200., .22)
    cue.keep("marta_turn", .8, .10)


def marta_hum():
    cue = Take(1.1, 3103)
    # In a good mood she hums, and that is not better.
    for name, at, long in (("D4", 0., .20), ("F4", .19, .16), ("E4", .34, .16), ("D4", .49, .46)):
        hz = note(name)
        cue.sing(at, long, .42, [(0., hz*.96), (.04, hz*1.01), (long, hz*.985)], hump(long, long*.35), .28, 6.4, (1., .50, .26, .20, .08))
    cue.keep("marta_hum", .7, .10)


def marta_sweep():
    cue = Take(1.4, 3104)
    # One stroke with the broom, and the snow is on its way.
    cue.wash(0., .30, 1.7, [(0., 1000.), (.3, 1700.)], [(0., 6800.), (.3, 3600.)], hump(.30, .10))
    cue.wash(.12, 1.15, 1.6, [(0., 180.), (.6, 420.), (1.15, 180.)], [(0., 1100.), (.6, 3400.), (1.15, 1000.)], hump(1.15, .62))
    cue.tone(.14, .9, .40, 86., 62., .3, .05, .4, .3)
    cue.keep("marta_sweep", .3, .05)


def marta_loop():
    cue = Take(1.3, 3105)
    # A thread that whistles around you.
    points = [(0., 330.)]
    for i in range(9):
        points.append((.07+.125*i, 392. if i % 2 == 0 else 311.))
    cue.sing(0., 1.15, .28, points, [(0., 0.), (.10, 1.), (.95, .8), (1.15, 0.)], .3, 11., (1., .45, .30, .12))
    cue.sweep(0., 1.15, 1.2, [(t, hz*4.) for t, hz in points], [(0., 0.), (.10, 1.), (.95, .8), (1.15, 0.)], 1.3)
    cue.keep("marta_loop", .4, .06)


def marta_pull():
    cue = Take(.7, 3106)
    cue.sing(0., .30, .5, [(0., 196.), (.2, 440.), (.3, 392.)], [(0., 0.), (.02, 1.), (.2, 1.), (.3, 0.)], .4, 31., (1., .7, .5, .35, .2))
    cue.sweep(0., .26, 1.7, [(0., 700.), (.2, 2700.), (.26, 1300.)], hump(.26, .19), .9)
    cue.strike(.23, 196., .7, BARS, .10, .9, .0004, .005)
    cue.air(.23, .05, 1.8, 900, 7000, .012)
    cue.keep("marta_pull", .4, .05)


def marta_frost():
    cue = Take(1.4, 3107)
    # Winter comes back over the grass: it crackles.
    cue.wash(0., .70, 1.3, [(0., 700.), (.7, 2200.)], [(0., 3800.), (.7, 8200.)], hump(.70, .35))
    cue.embers(.02, 1.15, 150, .24, 1.2, .9)
    for i in range(14):
        cue.strike(.04+.055*i, cue.rng.uniform(2300., 5200.), .13, GLASS, .035, .7, .0004, .008)
    cue.keep("marta_frost", .7, .09)


def marta_ice():
    cue = Take(1.4, 3108)
    # It shoots up everywhere at once.
    thud(cue, 0., 1.2, 150., .06)
    for i, hz in enumerate((830., 1190., 1580., 2140., 2790., 3600.)):
        cue.strike(.006*i, hz, .52-.05*i, GLASS, .09, .95, .0002, .008)
    cue.air(0., .07, 2.0, 1800, 9000, .016)
    for i in range(18):
        cue.strike(.10+.040*i, cue.rng.uniform(2400., 6200.), .16*(1.-i/22.), GLASS, .035, .8, .0003, .006)
    cue.keep("marta_ice", .8, .10)


def marta_spindle():
    cue = Take(.8, 3109)
    cue.sweep(0., .27, 1.4, [(0., 800.), (.2, 2500.), (.27, 1500.)], hump(.27, .20), .9, .6, 38.)
    for hz, k in ((410., 1.), (690., .6), (1130., .3)):
        cue.strike(.26, hz, .60*k, WOOD, .030, .85, .0003, .006)
    cue.sing(.27, .36, .16, [(0., 233.), (.36, 246.)], [(0., 0.), (.01, 1.), (.36, 0.)], .5, 27., (1., .6, .4, .2))
    cue.keep("marta_spindle", .4, .06)


def marta_snap():
    cue = Take(1.1, 3110)
    # All the threads at once.
    for i, name in enumerate(("D3", "A3", "D4", "F4", "A4")):
        hz = note(name)
        cue.strike(.008*i, hz, .46, BARS, .16, .95, .0004, .005)
        cue.sing(.008*i, .30, .15, [(0., hz*1.02), (.3, hz*2.4)], [(0., 0.), (.006, 1.), (.3, 0.)], .4, 33., (1., .7, .5, .3))
    cue.sweep(0., .30, 1.5, [(0., 900.), (.3, 3600.)], hump(.30, .06), .9)
    cue.keep("marta_snap", .5, .06)


def marta_breath():
    cue = Take(2.7, 3111)
    # Ah... ah...
    loud = [(0., 0.), (.30, .5), (2.15, 1.), (2.5, .9), (2.6, 0.)]
    cue.wash(0., 2.6, 1.6, [(0., 400.), (2.6, 1500.)], [(0., 1700.), (2.6, 7200.)], loud)
    for i, at in enumerate((.35, 1.10, 1.80)):
        long = .42+.06*i
        growl(cue, at, long, .42+.12*i, [(0., 210.+30.*i), (long, 330.+60.*i)], hump(long, long*.7), [(0., 900.), (long, 2100.+300.*i)], 31.)
    cue.keep("marta_breath", .4, .05)


def marta_storm():
    cue = Take(4.2, 3112)
    # ...TCHOO, and then it blows.
    growl(cue, 0., .34, 1.1, [(0., 420.), (.05, 560.), (.34, 190.)], [(0., 0.), (.01, 1.), (.2, .7), (.34, 0.)], [(0., 2600.), (.05, 4200.), (.34, 900.)], 41.)
    cue.air(0., .20, 2.4, 500, 8000, .06)
    cue.tone(0., .30, 1.0, 170., 60., .03, .001, .08, .3)
    gust(cue, .12, 4.0, 1.5, 380., 4200., 1.2)
    howl = [(0., 392.), (.5, 494.), (1.0, 415.), (1.6, 554.), (2.2, 440.), (2.8, 523.), (3.4, 392.), (3.9, 330.)]
    cue.sing(.2, 3.9, .11, howl, [(0., 0.), (.4, 1.), (3.2, .8), (3.9, 0.)], .25, 5., (1., .22, .10))
    cue.sweep(.2, 3.9, 1.1, [(t, hz*2.) for t, hz in howl], [(0., 0.), (.4, 1.), (3.2, .8), (3.9, 0.)], 4.)
    cue.keep("marta_storm", .5, .06)


def marta_frozen():
    cue = Take(1., 3113)
    for i, hz in enumerate((1240., 1870., 2510., 3300.)):
        cue.strike(.010*i, hz, .42, GLASS, .06, .9, .0002, .008)
    cue.sing(0., .50, .26, [(0., 1318.), (.5, 659.)], [(0., 0.), (.01, 1.), (.5, 0.)], .5, 17., (1., .3, .2))
    cue.tone(0., .20, .9, 170., 66., .03, .001, .06, .3)
    cue.keep("marta_frozen", .6, .08)


def marta_choke():
    cue = Take(1.9, 3114)
    # Something warm in there, and she does not like it. It drips.
    for i, (at, hz) in enumerate(((0., 330.), (.24, 300.), (.50, 350.), (.80, 280.), (1.12, 240.))):
        growl(cue, at, .15, .9-.09*i, [(0., hz*1.3), (.15, hz*.8)], hump(.15, .025), [(0., 2300.), (.15, 900.)], 49.)
        cue.wash(at, .13, .9-.1*i, [(0., 600.)], [(0., 5200.), (.13, 1700.)], hump(.13, .02))
    cue.wash(.1, 1.5, .55, [(0., 1700.)], [(0., 7200.)], hump(1.5, .35))
    for i in range(8):
        cue.drop(.55+.15*i, 520.+130.*(i*3 % 5), .30-.02*i)
    cue.keep("marta_choke", .5, .07)


def marta_roar():
    cue = Take(2.1, 3115)
    growl(cue, 0., 1.5, 1.0, [(0., 190.), (.18, 390.), (.7, 350.), (1.5, 160.)], [(0., 0.), (.06, 1.), (.5, .9), (1.0, .6), (1.5, 0.)], [(0., 1100.), (.25, 3400.), (.8, 2600.), (1.5, 900.)], 33., 1.02)
    growl(cue, .02, 1.3, .45, [(0., 95.), (.2, 195.), (1.3, 80.)], hump(1.3, .3), [(0., 600.), (.3, 1900.), (1.3, 500.)], 23.)
    gust(cue, .1, 1.7, 1.1, 340., 3800., .5)
    cue.keep("marta_roar", 1.0, .11)


def marta_fall():
    cue = Take(4.0, 3116)
    # Around and around and around, and then it thaws.
    at, gap = 0., .22
    while at < 1.75:
        cue.wash(at, gap*.9, .9, [(0., 500.)], [(0., 3000.+900.*at), (gap*.9, 1400.)], hump(gap*.9, gap*.4))
        cue.strike(at, 620.+130.*at, .20, WOOD, .012, .8, .0003, .008)
        at += gap
        gap = max(.055, gap*.90)
    growl(cue, .1, 2.0, .60, [(0., 330.), (1.2, 470.), (2.0, 150.)], [(0., 0.), (.2, 1.), (1.4, .8), (2.0, 0.)], [(0., 1700.), (1.2, 3000.), (2.0, 500.)], 29.)
    cue.wash(1.6, 1.2, .8, [(0., 500.)], [(0., 2800.), (1.2, 900.)], hump(1.2, .4))
    for i in range(9):
        cue.drop(1.9+.11*i, 480.+110.*(i*3 % 6), .34-.02*i)
    # A snowdrop.
    for i, name in enumerate(("D5", "A5", "F#5", "D6", "F#6")):
        cue.strike(2.75+.13*i, note(name), .32, BELL, .26, .5, .0012, .002)
    cue.pad(2.6, 1.3, ("D4", "F#4", "A4", "D5"), .10, .35)
    cue.keep("marta_fall", 1.6, .15)


def room_78():
    cue = Take(3.3, 3131)
    # Half of it is winter: wind. Half of it is spring: a bird, and bells in seven beats.
    gust(cue, 0., 2.2, .7, 300., 2400., 1.0)
    for i, at in enumerate((0., .16, .32, .56, .72, .96, 1.12)):
        cue.strike(at, note(("D6", "A5", "E6", "F6", "D6", "E6", "A6")[i]), .26 if i in (0, 3, 5) else .14, BELL, .16, .5, .001, .003)
    for at, hz in ((1.55, 2600.), (1.68, 3100.), (1.80, 2700.), (2.20, 2900.), (2.31, 3400.)):
        cue.sing(at, .09, .10, [(0., hz), (.04, hz*1.18), (.09, hz*.94)], hump(.09, .03), 0., 1., (1., .12))
    cue.pad(.3, 2.4, ("D4", "A4", "E5"), .04, .8)
    cue.keep("room_78", 1.8, .18, .3)


SOUNDS = (marta_wake, marta_turn, marta_hum, marta_sweep, marta_loop, marta_pull, marta_frost, marta_ice, marta_spindle, marta_snap, marta_breath, marta_storm,
          marta_frozen, marta_choke, marta_roar, marta_fall, room_78)

if __name__ == "__main__":
    render(SOUNDS)
