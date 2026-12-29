"""The Black Sun, the last boss of all, and the place it waits in. Run with Python 3, no packages needed."""
from math import sin, tau

import studio
from studio import BARS, BELL, GLASS, IRON, PLATE, Take, hump, note, render
from umbra import growl

studio.OUT = studio.OUT.parent/"sky"/"foley"


def drum(cue, at, level, hz=74., last=.16):
    """A drum as big as a house."""
    cue.tone(at, last*4., level, hz*2.3, hz*.62, last*.22, .002, last, .25)
    cue.air(at, .05, level*1.6, 160, 2600, .012)


def fire(cue, at, long, level, top=5200., up=.10):
    """Fire that is thrown."""
    cue.wash(at, long, level, [(0., 180.)], [(0., top*.5), (long*up, top), (long, top*.16)], [(0., 0.), (long*up, 1.), (long*.5, .5), (long, 0.)])
    cue.embers(at, at+long*.9, int(110*long), level*.09, 1.5, .4)


def bsun_wake():
    cue = Take(3.0, 5001)
    # First a gong, and then somebody who has waited a very long time.
    cue.strike(0., 73.4, .9, IRON, 1.1, .42, .004, .004)
    cue.strike(.02, 110., .5, IRON, .9, .45, .004, .005)
    growl(cue, .35, 1.9, .85, [(0., 48.), (.6, 73.), (1.2, 65.), (1.9, 39.)], [(0., 0.), (.5, .9), (1.1, 1.), (1.9, 0.)], [(0., 260.), (.6, 900.), (1.2, 620.), (1.9, 240.)])
    fire(cue, .45, 1.5, .8, 4200., .3)
    # Its laugh: four short breaths.
    for i, hz in enumerate((156., 139., 131., 117.)):
        growl(cue, 1.45+.19*i, .15, .75-.1*i, [(0., hz), (.15, hz*.86)], hump(.15, .05), [(0., 900.), (.06, 1700.), (.15, 700.)], 41.)
    cue.keep("bsun_wake", 2.0, .17)


def bsun_rays():
    cue = Take(1.5, 5002)
    # The flames of its crown take off, one after another.
    for i in range(6):
        at = .10*i
        cue.sweep(at, .46, .75, [(0., 500.+60.*i), (.46, 3600.+300.*i)], hump(.46, .18), 1.)
        cue.sing(at, .40, .14, [(0., 294.+30.*i), (.40, 1100.+90.*i)], hump(.40, .15), 0., 1., (1., .4, .2))
    fire(cue, 0., 1.1, .8)
    cue.keep("bsun_rays", .8, .09)


def bsun_whistle():
    # They come back down. Three different ones, or a volley would sound like a machine.
    for i, hz in enumerate((2100., 1850., 2350.)):
        cue = Take(1.15, 5011+i)
        cue.sing(0., 1.0, .34, [(0., hz), (1.0, hz*.36)], [(0., 0.), (.2, .35), (.9, 1.), (1.0, 0.)], .12, 11., (1., .12))
        cue.sweep(.35, .65, .8, [(0., 900.), (.6, 2600.), (.65, 700.)], [(0., 0.), (.6, 1.), (.65, 0.)], .8)
        cue.keep("bsun_whistle_%d" % (i+1), .5, .06)


def bsun_stick():
    for i, hz in enumerate((210., 190., 236.)):
        cue = Take(.7, 5021+i)
        # Stuck, and still burning.
        cue.tone(0., .16, 1.2, hz, hz*.36, .025, .001, .05, .4)
        cue.strike(0., hz*3.4, .40, PLATE, .05, .7, .0006, .003)
        cue.tick(0., 1.0, 1100, 6500, .002)
        fire(cue, .01, .45, .7, 4600., .05)
        cue.keep("bsun_stick_%d" % (i+1), .3, .04)


def bsun_burst():
    cue = Take(1.7, 5031)
    for i in range(5):
        drum(cue, .022*i, 1.1-.12*i, 70.+7.*i, .13)
    cue.wash(0., 1.4, 2.6, [(0., 80.)], [(0., 6200.), (.18, 3000.), (1.4, 420.)], [(0., 0.), (.008, 1.), (.22, .55), (1.4, 0.)])
    cue.embers(.02, 1.1, 170, .24, 1.6, .3)
    cue.keep("bsun_burst", .7, .06)


def bsun_pulse():
    cue = Take(.95, 5041)
    # It puts its hands in front of its face.
    for at in (0., .07):
        cue.tone(at, .14, .8, 170., 90., .03, .002, .04, .3)
        cue.air(at, .05, 1.0, 300, 3000, .014)
    cue.sing(.10, .55, .25, [(0., 65.), (.55, 98.)], hump(.55, .4), .2, 23., (1., .7, .5, .3))
    cue.keep("bsun_pulse", .4, .05)


def bsun_beat():
    # The rings. It is a drum, and you have to dance.
    for i, hz in enumerate((62., 66., 60.)):
        cue = Take(1.1, 5051+i)
        drum(cue, 0., 1.5, hz, .17)
        fire(cue, .01, .85, 1.0, 3600., .06)
        cue.strike(0., hz*2.4, .30, IRON, .16, .4, .001, .004)
        cue.keep("bsun_beat_%d" % (i+1), .5, .05)


def bsun_catch():
    cue = Take(.9, 5061)
    # Caught. It hisses in its hands.
    cue.tone(0., .12, 1.1, 230., 110., .02, .001, .035, .4)
    cue.tick(0., 1.2, 800, 6000, .0024)
    cue.sweep(.02, .55, .9, [(0., 5200.), (.55, 1700.)], hump(.55, .03), 1.2, .4, 37.)
    for i, name in enumerate(("D6", "C#6", "A5")):
        cue.strike(.02+.05*i, note(name), .20, BELL, .10, .6, .0008)
    cue.keep("bsun_catch", .4, .05)


def bsun_back():
    cue = Take(1.0, 5062)
    drum(cue, 0., 1.1, 84., .09)
    fire(cue, 0., .7, 1.5, 5600., .03)
    cue.keep("bsun_back", .4, .05)


def bsun_heat():
    cue = Take(1.9, 5071)
    # Everything begins to sing, as metal does in a fire.
    long = 1.7
    cue.wash(0., long, 1.0, [(0., 300.)], [(0., 900.), (1.5, 6400.), (long, 3000.)], [(0., 0.), (1.45, 1.), (long, 0.)])
    for hz, k in ((294., .30), (311., .24), (587., .16), (623., .12)):
        cue.sing(0., long, k, [(0., hz*.94), (1.5, hz*1.12), (long, hz*1.10)], [(0., 0.), (1.4, 1.), (long, 0.)], .15, 6., (1., .35, .2, .1))
    cue.embers(.2, 1.6, 150, .14, .7, 1.6)
    cue.keep("bsun_heat", .9, .09)


def bsun_glare():
    cue = Take(1.0, 5072)
    # Light so strong that you can hear it.
    cue.wash(0., .75, 2.2, [(0., 260.)], [(0., 8200.), (.55, 5200.), (.75, 1500.)], [(0., 0.), (.015, 1.), (.55, .85), (.75, 0.)])
    for hz, k in ((330., .30), (349., .26), (659., .18), (698., .15)):
        cue.sing(0., .72, k, [(0., hz)], [(0., 0.), (.02, 1.), (.55, .9), (.72, 0.)], .3, 13., (1., .5, .35, .2))
    cue.tone(0., .30, .8, 110., 58., .05, .002, .10, .4)
    cue.keep("bsun_glare", .6, .06)


def bsun_moon():
    cue = Take(1.1, 5073)
    # The little moon goes on to its next place.
    cue.sing(0., .75, .40, [(0., 440.), (.35, 554.), (.75, 494.)], hump(.75, .3), .25, 5., (1., .10, .04))
    cue.strike(0., note("E6"), .16, GLASS, .35, .4, .002)
    cue.strike(.12, note("B6"), .10, GLASS, .30, .4, .002)
    cue.sweep(0., .7, .35, [(0., 700.), (.35, 1500.), (.7, 800.)], hump(.7, .3), 1.)
    cue.keep("bsun_moon", 1.0, .15)


def bsun_twin():
    cue = Take(1.6, 5081)
    # Something lets go of your feet. It whispers.
    for i in range(9):
        at = .05+.115*i
        cue.sweep(at, .10, .55+.04*i, [(0., 1900.+260.*(i*5 % 4)), (.10, 3300.+200.*(i*3 % 5))], hump(.10, .035), 2.4)
    cue.sing(0., 1.25, .40, [(0., 220.), (.4, 139.), (1.25, 156.)], [(0., 0.), (.3, .7), (1.15, 1.), (1.25, 0.)], .35, 5., (1., .3, .12))
    cue.sing(0., 1.25, .24, [(0., 233.), (.4, 147.), (1.25, 165.)], [(0., 0.), (.3, .7), (1.15, 1.), (1.25, 0.)], .35, 4.3, (1., .3, .12))
    cue.keep("bsun_twin", 1.1, .14)


def bsun_up():
    cue = Take(1.0, 5082)
    drum(cue, 0., .9, 66., .14)
    cue.sweep(.0, .60, .9, [(0., 2600.), (.2, 900.), (.6, 1600.)], hump(.6, .05), 1.6, .5, 29.)
    growl(cue, .02, .6, .5, [(0., 98.), (.6, 69.)], hump(.6, .12), [(0., 1500.), (.6, 500.)], 33.)
    cue.keep("bsun_up", .8, .09)


def bsun_breath():
    cue = Take(2.7, 5091)
    # All the light there is, on its way in. Everything gets lower, because there is less and less of it.
    long = 2.5
    cue.wash(0., long, 1.6, [(0., 200.)], [(0., 1200.), (1.6, 5200.), (long, 7200.)], [(0., 0.), (.5, .5), (2.2, 1.), (long, 0.)])
    cue.sweep(0., long, .7, [(0., 420.), (long, 2700.)], [(0., 0.), (.6, .5), (2.2, 1.), (long, 0.)], 2.2, .3, 9.)
    for name, k in (("D5", .22), ("F#5", .18), ("A5", .16), ("D6", .10)):
        hz = note(name)
        cue.sing(0., long, k, [(0., hz), (.4, hz), (long, hz*.38)], [(0., 0.), (.25, 1.), (1.8, .8), (long, 0.)], .2, 7., (1., .2, .08))
    cue.keep("bsun_breath", .8, .08)


def bsun_spots():
    cue = Take(1.4, 5092)
    # Three lights are left.
    for i, name in enumerate(("D5", "F#5", "A5")):
        cue.strike(.13*i, note(name), .42, BELL, .55, .45, .002, .002)
        cue.sweep(.13*i, .25, .25, [(0., 1400.), (.25, 3000.)], hump(.25, .08), 1.)
    cue.sing(0., 1.0, .14, [(0., 55.)], hump(1.0, .4), .1, 7., (1., .6, .4))
    cue.keep("bsun_spots", 1.2, .16)


def bsun_out():
    cue = Take(.8, 5093)
    # One of them goes out.
    cue.tick(0., 1.0, 1300, 6000, .0018)
    cue.sing(0., .38, .55, [(0., 587.), (.38, 147.)], [(0., 0.), (.01, 1.), (.38, 0.)], 0., 1., (1., .3, .12))
    cue.sweep(0., .30, .8, [(0., 3800.), (.3, 500.)], hump(.3, .02), .9)
    cue.keep("bsun_out", .6, .09)


def bsun_nova():
    cue = Take(2.3, 5094)
    # And then everything burns.
    for i in range(4):
        drum(cue, .03*i, 1.3-.2*i, 58.+6.*i, .22)
    cue.wash(0., 1.9, 3.0, [(0., 70.)], [(0., 8200.), (.3, 5200.), (1.9, 380.)], [(0., 0.), (.01, 1.), (.45, .65), (1.9, 0.)])
    cue.embers(.02, 1.5, 230, .26, 1.5, .3)
    cue.strike(0., 55., .7, IRON, .7, .5, .002, .005)
    cue.keep("bsun_nova", .9, .07)


def bsun_choke():
    cue = Take(1.9, 5095)
    # It has swallowed the one thing it can't stand.
    growl(cue, 0., .55, 1.0, [(0., 130.), (.15, 210.), (.55, 82.)], hump(.55, .12), [(0., 700.), (.15, 2100.), (.55, 500.)], 37.)
    for i in range(6):
        at = .42+.15*i
        growl(cue, at, .11, .55-.05*i, [(0., 170.-9.*i), (.11, 120.)], hump(.11, .03), [(0., 1700.), (.11, 700.)], 47.)
    for i, name in enumerate(("D5", "F#5", "A5", "D6", "F#6", "A6")):
        cue.strike(.10+.14*i, note(name), .26, BELL, .22, .55, .001, .002)
    fire(cue, .05, 1.2, .8, 5200., .1)
    cue.keep("bsun_choke", .8, .09)


def bsun_roar():
    cue = Take(2.0, 5096)
    # Part of the shell breaks off, and it feels that.
    for i in range(9):
        at = .018*i+.01*cue.rng.random()
        cue.strike(at, cue.rng.uniform(700., 2600.), .34, GLASS if i % 2 else PLATE, .06, .8, .0004, .004)
    drum(cue, 0., 1.0, 78., .12)
    growl(cue, .10, 1.55, 1.05, [(0., 55.), (.30, 104.), (.9, 87.), (1.55, 46.)], [(0., 0.), (.18, .9), (.7, 1.), (1.55, 0.)], [(0., 300.), (.35, 1200.), (.9, 820.), (1.55, 280.)])
    growl(cue, .14, 1.4, .5, [(0., 110.), (.30, 208.), (.9, 174.), (1.4, 92.)], [(0., 0.), (.2, .9), (.7, .8), (1.4, 0.)], [(0., 600.), (.35, 2100.), (1.4, 560.)], 34., 1.02)
    fire(cue, .2, 1.4, .9, 4600., .25)
    cue.keep("bsun_roar", 1.1, .10)


def bsun_fall():
    cue = Take(5.2, 5097)
    # It trembles, and the cracks go on and on.
    growl(cue, 0., .95, .8, [(0., 62.), (.95, 131.)], [(0., 0.), (.2, .8), (.9, 1.), (.95, 0.)], [(0., 400.), (.95, 1900.)], 31.)
    for i in range(16):
        cue.strike(.90*(1.-(1.-i/16.)**1.6), cue.rng.uniform(800., 3000.), .22+.01*i, GLASS if i % 2 else PLATE, .05, .8, .0004, .004)
    # The shell bursts.
    for i in range(4):
        drum(cue, .94+.025*i, 1.2-.2*i, 66.+8.*i, .20)
    cue.wash(.94, 1.3, 2.4, [(0., 90.)], [(0., 7800.), (.25, 3800.), (1.3, 500.)], [(0., 0.), (.008, 1.), (.3, .5), (1.3, 0.)])
    for i in range(18):
        cue.strike(1.0+.055*i+.03*cue.rng.random(), cue.rng.uniform(900., 4200.), .16-.006*i, GLASS, .09, .7, .0004, .004)
    # And one golden ray after another comes out.
    for i, name in enumerate(("D4", "F#4", "A4", "B4", "D5", "E5", "F#5", "A5", "B5", "D6", "F#6")):
        cue.strike(1.46+.079*i, note(name), .40, BELL, .45, .55, .0012, .0015)
        cue.strike(1.46+.079*i, note(name)*2., .10, BARS, .20, .6, .001)
    cue.pad(1.75, 3.3, ("D3", "A3", "D4", "F#4", "A4", "D5", "F#5"), .14, .8)
    cue.strike(2.50, note("D5"), .34, BELL, 1.0, .5, .002)
    cue.strike(2.50, note("A5"), .26, BELL, .9, .5, .002)
    cue.strike(2.52, note("D6"), .20, BELL, .8, .5, .002)
    cue.keep("bsun_fall", 2.2, .20, .3)


def room_88():
    cue = Take(4.2, 5098)
    # Very high up, where there is nothing any more but wind, eight fires that are out and a machine that turns the wrong way.
    cue.wash(0., 3.9, .9, [(0., 160.)], [(0., 600.), (1.2, 1500.), (2.4, 800.), (3.3, 1300.), (3.9, 500.)], [(0., 0.), (1.0, 1.), (2.2, .6), (3.1, .9), (3.9, 0.)])
    for i in range(8):
        cue.strike(.35+.38*i, 294.*(1.06 if i % 2 else 1.), .13, IRON, .12, .4, .002, .004)
    cue.pad(.0, 4.0, ("D2", "A2", "D3", "F3", "C#4"), .16, 1.3)
    cue.sing(.4, 3.2, .10, [(0., 1175.), (1.6, 1109.), (3.2, 1175.)], hump(3.2, 1.6), .2, 3., (1., .08))
    cue.keep("room_88", 3.0, .24, .25)


def sunrise():
    cue = Take(27.5, 5099)
    # What the first morning sounds like. Somebody has found a glockenspiel in one of the boxes at the harbor.
    beat = 60./84.
    chords = (("D3", "A3", "D4", "F#4"), ("C#3", "A3", "C#4", "E4"), ("B2", "F#3", "B3", "D4"), ("F#2", "F#3", "A3", "C#4"),
              ("G2", "G3", "B3", "D4"), ("F#2", "A3", "D4", "F#4"), ("G2", "G3", "B3", "E4"), ("D2", "A3", "D4", "F#4"))
    for i, names in enumerate(chords):
        at = i*4*beat
        long = 4*beat+(.5 if i < 7 else 2.8)
        cue.pad(at, long, names, .20, .35 if i else .8, let_go=.9 if i < 7 else 3.2)
        cue.tone(at, 1.6, .26, note(names[0])*1.004, note(names[0]), .05, .02, .75, .12)
        for k in range(8):
            if i == 7 and k > 3:
                break
            name = names[1:][(0, 1, 2, 1, 0, 2, 1, 2)[k]]
            cue.strike(at+k*beat*.5+cue.rng.uniform(-.006, .006), note(name)*2., .085 if k else .11, BELL, .30, .42, .0015, .002)
    tune = ((0, "F#5", 1), (1, "A5", 1), (2, "D6", 2), (4, "C#6", 1), (5, "A5", 1), (6, "E5", 2), (8, "D6", 1), (9, "B5", 1), (10, "F#5", 1.5), (11.5, "G5", .5),
            (12, "A5", 3), (15, "F#5", 1), (16, "B5", 1), (17, "D6", 1), (18, "G6", 2), (20, "F#6", 1), (21, "D6", 1), (22, "A5", 2), (24, "B5", 1), (25, "C#6", 1),
            (26, "D6", 1), (27, "E6", 1), (28, "D6", 4), (28.5, "F#6", 1), (29, "A6", 1), (30, "D7", 2))
    for at, name, long in tune:
        when = at*beat+cue.rng.uniform(-.008, .008)
        cue.strike(when, note(name), .34, BARS, .30+.16*long, .5, .0012, .0014)
        cue.strike(when, note(name)*.5, .12, BELL, .30+.12*long, .4, .002, .0014)
        cue.tick(when, .05, 1800, 6500, .0009)
    # And in between, something that glitters.
    for i in range(14):
        cue.strike(.9+1.55*i+cue.rng.uniform(0., .4), note(("D7", "F#7", "A7", "E7")[i % 4]), .030, GLASS, .45, .4, .002)
    cue.keep("sunrise", 2.4, .20, .3)


SOUNDS = (bsun_wake, bsun_rays, bsun_whistle, bsun_stick, bsun_burst, bsun_pulse, bsun_beat, bsun_catch, bsun_back, bsun_heat, bsun_glare, bsun_moon, bsun_twin, bsun_up,
          bsun_breath, bsun_spots, bsun_out, bsun_nova, bsun_choke, bsun_roar, bsun_fall, room_88, sunrise)

if __name__ == "__main__":
    render(SOUNDS)
