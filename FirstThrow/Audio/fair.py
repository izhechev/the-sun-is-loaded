"""The Night Fair: the ten monsters and the four places they live in. Run with Python 3, no packages needed."""
from math import sin, tau

from studio import BARS, BELL, GLASS, IRON, PLATE, SHELL, WOOD, Take, hump, note, render
from umbra import growl, rubble


def squeak(cue, at, long, level, low, high, rough=60.):
    """Rubber on rubber: a tone that sticks and slips."""
    cue.sing(at, long, level, [(0., low), (long*.55, high), (long, high*.86)], hump(long, long*.4), .5, rough, (1., .55, .38, .20, .12))


def boing(cue, at, hz, level, long=.5, deep=.35):
    """A spring that has been let go."""
    steps = [(0., hz*1.5)]
    t, k = 0., 1.
    while t < long:
        t += .035
        k *= .86
        steps.append((t, hz*(1.+deep*k*(1. if len(steps) % 2 else -1.))))
    cue.sing(at, long, level, steps, [(0., 0.), (.006, 1.), (long*.5, .5), (long, 0.)], 0., 1., (1., .42, .22, .10))


# --- The worm ---

def gummy_coil():
    cue = Take(1.4, 901)
    # Something made of jelly is pulled tight, bit by bit.
    for i, at in enumerate((0., .22, .42, .60, .76, .90)):
        squeak(cue, at, .20, .30+.05*i, 190.+46.*i, 330.+74.*i, 34.)
        cue.tone(at, .09, .5, 120.+14.*i, 210.+20.*i, .03, .004, .03, .2)
    growl(cue, .05, 1.05, .30, [(0., 74.), (1.05, 118.)], hump(1.05, .8), [(0., 340.), (1.05, 1100.)], 21.)
    cue.keep("gummy_coil")


def gummy_bite():
    cue = Take(1., 902)
    cue.sweep(0., .24, 1.8, [(0., 260.), (.16, 1500.), (.24, 700.)], hump(.24, .14), .8)
    boing(cue, .0, 150., .8, .55, .5)
    for hz, k in ((420., .9), (690., .55)):
        cue.strike(.19, hz, k, WOOD, .026, .75, .0003, .006)
    cue.tone(.19, .20, 1., 160., 66., .025, .001, .05, .3)
    cue.keep("gummy_bite")


def gummy_whip():
    cue = Take(1., 903)
    # A rubber band as long as the room.
    cue.sweep(0., .66, 1.6, [(0., 300.), (.30, 1700.), (.66, 420.)], hump(.66, .30), .8, .25, 19.)
    boing(cue, .02, 96., .9, .8, .42)
    cue.tick(0., .8, 900, 6000, .002)
    cue.keep("gummy_whip")


# --- The cotton candy ---

def floss_spin():
    cue = Take(1.2, 911)
    # The machine starts, and the sugar crackles.
    cue.sing(0., 1.1, .40, [(0., 70.), (.8, 230.), (1.1, 246.)], [(0., 0.), (.2, .7), (.95, 1.), (1.1, 0.)], .3, 13., (1., .5, .42, .26, .18))
    cue.wash(0., 1.1, .9, [(0., 500.), (1.1, 1400.)], [(0., 2400.), (1.1, 6400.)], [(0., 0.), (.7, .8), (1.0, 1.), (1.1, 0.)])
    cue.embers(.1, 1.1, 90, .28, .8, 1.3)
    cue.keep("floss_spin")


def floss_throw():
    cue = Take(.7, 912)
    cue.sweep(0., .42, 1.4, [(0., 320.), (.16, 980.), (.42, 420.)], hump(.42, .14), .7)
    cue.tone(0., .16, .5, 210., 330., .04, .004, .05, .15)
    cue.keep("floss_throw", near=.5)


def floss_splat():
    cue = Take(.8, 913)
    # Soft, wet and sticky.
    cue.tone(0., .20, 1., 150., 74., .035, .003, .06, .3)
    cue.wash(0., .34, 1.3, [(0., 260.)], [(0., 3400.), (.34, 700.)], hump(.34, .04))
    for i in range(6):
        at = .03+.045*i+.02*cue.rng.random()
        cue.tone(at, .05, .34, cue.rng.uniform(260., 520.), cue.rng.uniform(420., 900.), .014, .002, .014, .1)
    squeak(cue, .12, .26, .18, 420., 260., 52.)
    cue.keep("floss_splat")


# --- The nutcracker ---

def drum(cue, at, level, hz=196., wires=1.):
    cue.tone(at, .13, .8*level, hz, hz*.80, .02, .0008, .035, .2)
    cue.air(at, .11, 2.3*level*wires, 1400, 7600, .032)


def nut_drum():
    cue = Take(1.5, 921)
    # A roll on the drum in his belly, and one hard blow for the start.
    at, gap = 0., .066
    while at < 1.12:
        drum(cue, at, .22+.42*(at/1.12)**1.6)
        at += gap*cue.rng.uniform(.96, 1.04)
        gap = max(.044, gap*.985)
    drum(cue, 1.20, 1., 180.)
    cue.tone(1.20, .22, .8, 130., 72., .03, .001, .06, .2)
    cue.keep("nut_drum", .4, .05)


def nut_shot():
    cue = Take(.9, 922)
    # The jaw snaps shut and the nut is gone.
    for hz, k in ((330., 1.), (560., .7), (940., .4)):
        cue.strike(0., hz, k, WOOD, .034, .85, .0003, .006)
    cue.tone(0., .22, 1.1, 170., 58., .022, .001, .06, .3)
    cue.air(0., .06, 2.0, 700, 7000, .014)
    cue.sweep(.02, .20, 1.2, [(0., 2600.), (.20, 700.)], hump(.20, .04), .9)
    for i in range(7):
        cue.strike(.13+.05*i*cue.rng.uniform(.8, 1.2), 820.+130.*i, .20, SHELL, .016, .8, .0003, .006)
    cue.keep("nut_shot", .4, .05)


# --- Jack ---

def jack_tune():
    cue = Take(4.2, 931)
    # A music box plays a waltz of the fair. It is longer than he ever needs.
    tune = ["D5", "A5", "F#5", "G5", "B5", "A5", "E5", "G5", "C#6", "B5", "A5", "G5", "F#5", "A5", "D6", "C#6", "B5", "G5", "E5", "F#5"]
    low = {0: "D4", 3: "G4", 6: "A4", 9: "G4", 12: "D4", 15: "G4", 18: "A4"}
    for i, name in enumerate(tune):
        at = .03+.176*i
        cue.strike(at, note(name), .62 if i % 3 == 0 else .46, BARS, .26, .55, .0008, .002)
        cue.tick(at, .10, 2400, 9000, .0007)
        if i in low:
            cue.strike(at, note(low[i]), .40, BARS, .34, .4, .001, .002)
    # And somebody turns the crank.
    at = 0.
    while at < 3.5:
        cue.strike(at, 1900., .055, IRON, .012, .8, .0002, .006)
        at += .088
    cue.keep("jack_tune", .7, .10, end=.2)


def jack_stop():
    cue = Take(.7, 932)
    # One tooth of the comb, and then nothing.
    cue.strike(0., 2300., .35, IRON, .018, .8, .0002, .006)
    cue.tone(0., .12, .8, 128., 92., .025, .001, .035, .2)
    cue.strike(.012, 420., .5, WOOD, .030, .5, .0004, .006)
    cue.keep("jack_stop", .6, .08)


def jack_pop():
    cue = Take(1.2, 933)
    cue.strike(0., 520., .8, WOOD, .030, .85, .0003, .006)
    boing(cue, .01, 210., 1., .95, .55)
    boing(cue, .02, 317., .35, .7, .5)
    cue.sweep(0., .24, 1.6, [(0., 420.), (.12, 1900.), (.24, 700.)], hump(.24, .10), .8)
    cue.tone(.10, .20, 1., 150., 62., .025, .001, .055, .3)
    cue.keep("jack_pop", .4, .05)


# --- The horse ---

def pony_neigh():
    cue = Take(1.5, 941)
    # It is made of wood, but nobody has told it.
    growl(cue, 0., 1.05, .75, [(0., 420.), (.14, 640.), (.45, 560.), (1.05, 260.)], [(0., 0.), (.06, 1.), (.6, .7), (1.05, 0.)], [(0., 1500.), (.2, 2600.), (1.05, 900.)], 17., 1.017)
    cue.sing(.02, .95, .20, [(0., 430.), (.14, 655.), (.45, 570.), (.95, 280.)], hump(.95, .2), 1.4, 17., (1., .6, .4, .3))
    for at in (.62, .84, 1.06):
        cue.strike(at, 390., .5, WOOD, .030, .6, .0004, .006)
        cue.wash(at, .14, .7, [(0., 500.)], [(0., 3200.), (.14, 1200.)], hump(.14, .05))
    cue.keep("pony_neigh", .5, .06)


def pony_gallop():
    cue = Take(2.5, 942)
    # Three hooves and a gap, twice as fast as you can run. It passes you once and once again.
    beat = .235
    for i in range(10):
        for k, off in enumerate((0., .066, .132)):
            at = .01+beat*i+off
            near = max(0., 1.-abs(at-.55)/.6)+max(0., 1.-abs(at-1.55)/.6)
            loud = .30+.80*near
            cue.strike(at, (330., 372., 300.)[k], .85*loud, WOOD, .026, .7, .0003, .005)
            cue.tone(at, .10, .75*loud, 142., 78., .018, .001, .035, .25)
    cue.sweep(.15, .8, .9, [(0., 300.), (.4, 1000.), (.8, 360.)], hump(.8, .4), .7)
    cue.sweep(1.15, .8, .9, [(0., 300.), (.4, 1000.), (.8, 360.)], hump(.8, .4), .7)
    cue.keep("pony_gallop")


# --- The balloon ---

def balloon_fill():
    cue = Take(.9, 951)
    cue.wash(0., .58, 1.2, [(0., 700.), (.58, 1500.)], [(0., 3400.), (.58, 6800.)], hump(.58, .45))
    squeak(cue, .04, .50, .42, 260., 620., 47.)
    squeak(cue, .30, .26, .24, 540., 930., 71.)
    cue.keep("balloon_fill")


def balloon_whiz():
    cue = Take(1.5, 952)
    # The knot is open. Everybody knows this one.
    points = [(0., 150.), (.18, 235.), (.34, 170.), (.55, 262.), (.72, 186.), (.95, 250.), (1.15, 120.)]
    cue.sing(0., 1.18, .60, points, [(0., 0.), (.02, 1.), (.9, .85), (1.18, 0.)], .9, 23., (1., .8, .66, .5, .4, .3, .2))
    cue.wash(0., 1.18, 1.0, [(0., 600.)], [(0., 5200.), (1.18, 2600.)], [(0., 0.), (.02, 1.), (1., .7), (1.18, 0.)])
    cue.sweep(0., 1.18, .9, [(0., 500.), (.3, 1300.), (.55, 520.), (.85, 1500.), (1.18, 500.)], [(0., 0.), (.05, .7), (.9, 1.), (1.18, 0.)], .8, .5, 27.)
    cue.keep("balloon_whiz")


def balloon_squeak():
    cue = Take(.6, 953)
    # Two fingers on a balloon: it has found you.
    squeak(cue, 0., .11, .8, 760., 1180., 83.)
    squeak(cue, .15, .20, .9, 640., 1420., 74.)
    cue.keep("balloon_squeak", .3, .05)


def balloon_zoom():
    cue = Take(.8, 954)
    cue.sweep(0., .38, 2.0, [(0., 300.), (.18, 2100.), (.38, 520.)], hump(.38, .18), .8)
    growl(cue, 0., .36, .55, [(0., 180.), (.2, 330.), (.36, 220.)], hump(.36, .18), [(0., 600.), (.2, 2300.), (.36, 900.)], 31.)
    for hz, k in ((640., .7), (1020., .4)):
        cue.strike(.17, hz, k, WOOD, .018, .8, .0003, .006)
    cue.keep("balloon_zoom")


# --- The bear ---

def plush_growl():
    cue = Take(1.6, 961)
    growl(cue, 0., 1.35, .85, [(0., 62.), (.5, 88.), (1.35, 104.)], [(0., 0.), (.3, .7), (1.1, 1.), (1.35, 0.)], [(0., 300.), (.7, 720.), (1.35, 1250.)], 23.)
    # The seams creak while the arms grow.
    for i in range(9):
        squeak(cue, .15+.12*i, .10, .10+.02*i, 300.+40.*(i % 3), 470.+30.*i, 41.)
    cue.wash(.1, 1.2, .5, [(0., 300.)], [(0., 1500.), (1.2, 2600.)], hump(1.2, .9))
    cue.keep("plush_growl")


def plush_hug():
    cue = Take(.9, 962)
    # Two pillows, and there is something hard in them.
    cue.tone(0., .30, 1.3, 118., 48., .04, .002, .09, .3)
    cue.wash(0., .30, 1.8, [(0., 140.)], [(0., 2400.), (.30, 500.)], hump(.30, .03))
    cue.air(0., .07, 1.2, 300, 3600, .02)
    for i in range(4):
        cue.strike(.012+.012*i, 900.+240.*i, .16, SHELL, .012, .8, .0003, .008)
    cue.keep("plush_hug")


# --- The hat ---

def hat_star():
    cue = Take(1.6, 971)
    for i, name in enumerate(("D6", "F#6", "A6", "C#7", "E7", "A6", "D7")):
        cue.strike(.02+.072*i, note(name), .42-.03*i, BELL, .20, .55, .0008, .002)
    cue.sweep(.45, .55, .5, [(0., 5200.), (.55, 900.)], hump(.55, .1), .9)
    cue.tone(.98, .10, .6, 210., 150., .02, .002, .03, .15)
    cue.keep("hat_star", 1.1, .16)


def hat_swap():
    cue = Take(.6, 972)
    cue.sweep(0., .34, 1.4, [(0., 520.), (.16, 1500.), (.34, 620.)], hump(.34, .15), .8)
    cue.strike(.30, 620., .35, WOOD, .018, .5, .0004, .006)
    cue.keep("hat_swap", near=.5)


def hat_bang():
    cue = Take(1.5, 973)
    # Two puffs of smoke with stars in them.
    for at, k in ((0., 1.), (.045, .8)):
        cue.tone(at, .30, 1.0*k, 170., 52., .03, .001, .08, .3)
        cue.air(at, .12, 2.4*k, 260, 4800, .032)
    cue.wash(.02, .60, .9, [(0., 500.)], [(0., 4600.), (.6, 1300.)], hump(.6, .05))
    for i, name in enumerate(("A6", "E7", "C#7", "F#7", "D7")):
        cue.strike(.06+.05*i, note(name), .20, BELL, .16, .6, .0008, .003)
    cue.keep("hat_bang", .9, .10)


# --- The mirror ---

def mirror_hum():
    cue = Take(2.3, 981)
    # A wet finger on the rim of a glass, and a second glass that is not quite in tune.
    loud = [(0., 0.), (.7, .55), (1.75, 1.), (2.0, .7), (2.15, 0.)]
    cue.sing(0., 2.15, .34, [(0., 587.), (2., 602.)], loud, .10, 5.3, (1., .20, .05))
    cue.sing(0., 2.15, .28, [(0., 622.), (2., 640.)], loud, .12, 4.4, (1., .16, .04))
    cue.sing(.6, 1.5, .16, [(0., 1174.), (1.5, 1245.)], hump(1.5, 1.2), .15, 6.1, (1., .10))
    for i in range(7):
        cue.strike(.9+.14*i, 2400.+310.*(i*3 % 5), .06, GLASS, .05, .8, .0005, .006)
    cue.keep("mirror_hum", 1.2, .16)


def mirror_beam():
    cue = Take(1.2, 982)
    cue.sing(0., .56, .55, [(0., 2349.), (.10, 1174.), (.56, 880.)], [(0., 0.), (.008, 1.), (.4, .7), (.56, 0.)], .7, 31., (1., .42, .24, .12))
    cue.sweep(0., .56, 1.2, [(0., 3600.), (.2, 2300.), (.56, 1200.)], [(0., 0.), (.01, 1.), (.4, .7), (.56, 0.)], 1.1, .4, 43.)
    cue.tone(0., .24, .9, 190., 74., .03, .001, .06, .3)
    for i in range(9):
        cue.strike(.04+.05*i, 1700.+420.*(i*2 % 5), .14, GLASS, .05, .8, .0004, .006)
    cue.keep("mirror_beam", .7, .10)


# --- The mirror ball ---

def disco_rise():
    cue = Take(1.7, 991)
    # The crowd holds its breath: a riser, and the glass tiles come on one by one.
    cue.sweep(0., 1.28, .8, [(0., 240.), (1.28, 2900.)], [(0., 0.), (1.2, 1.), (1.28, 0.)], .9)
    cue.sing(0., 1.28, .22, [(0., 146.8), (1.28, 587.)], [(0., 0.), (1.2, 1.), (1.28, 0.)], .1, 8., (1., .7, .5, .36, .26, .18))
    for i in range(12):
        cue.strike(.04+.103*i, note(("D5", "A5", "F#5", "B5")[i % 4])*(1. if i < 8 else 2.), .22, GLASS, .05, .7, .0006, .003)
    cue.keep("disco_rise", .5, .07)


def disco_beat():
    cue = Take(1.0, 992)
    # Kick, clap and one chord.
    cue.tone(0., .34, 1.5, 165., 46., .032, .001, .10, .25)
    cue.tick(0., .9, 1200, 7000, .0012)
    for at in (0., .011, .024):
        cue.air(at, .10, 1.5, 900, 5200, .022)
    for name, k in (("D4", .30), ("F#4", .26), ("A4", .26), ("C#5", .20), ("E5", .16)):
        hz = note(name)
        cue.sing(0., .30, k, [(0., hz), (.3, hz)], [(0., 0.), (.006, 1.), (.12, .55), (.30, 0.)], 0., 1., (1., .55, .36, .26, .18, .12))
    cue.keep("disco_beat", .4, .06)


# --- The places ---

def organ(cue, at, long, name, level):
    """One pipe of a fairground organ: hollow, with a puff of air at the start and a slow shake."""
    hz = note(name)
    loud = [(0., 0.), (.018, 1.), (long*.8, .85), (long, 0.)]
    cue.sing(at, long, level, [(0., hz*.985), (.03, hz)], loud, .09, 6.3, (1., .10, .42, .05, .20, .03, .09))
    cue.air(at, .03, level*1.6, 1800, 6000, .008)


def room_101():
    cue = Take(2.6, 1101)
    # Sweets that fall into a jar one after another, and a small bell.
    for i, (at, name, k) in enumerate(((0., "D6", 1.), (.11, "F#6", .9), (.22, "A6", .85), (.38, "F#6", .7), (.49, "B6", .8), (.71, "A6", .6), (1.02, "D7", .5))):
        cue.strike(at, note(name), .30*k, BARS, .20, .5, .001, .002)
        cue.strike(at+.004, 1300.+240.*(i*3 % 4), .22*k, GLASS, .018, .8, .0003, .006)
    cue.pad(0., 2.1, ("D4", "A4", "F#5"), .05, .5)
    cue.keep("room_101", 1.2, .12)


def room_102():
    cue = Take(3.0, 1102)
    # Three bars of a waltz from an organ that is a little out of breath.
    for bar, (low, a, b) in enumerate((("D3", "A3", "F#4"), ("A2", "G3", "E4"), ("D3", "A3", "F#4"))):
        at = .72*bar
        organ(cue, at, .24, low, .34)
        for k in (1, 2):
            if bar < 2 or k == 1:
                organ(cue, at+.24*k, .16, a, .17); organ(cue, at+.24*k, .16, b, .15)
    for at, long, name in ((0., .44, "A4"), (.48, .20, "D5"), (.72, .44, "C#5"), (1.20, .20, "B4"), (1.44, .70, "A4"), (1.44, .70, "D5")):
        organ(cue, at, long, name, .24)
    cue.keep("room_102", 1.5, .13)


def room_105():
    cue = Take(2.8, 1105)
    # Somebody knocks three times on the boards, as in every old theatre, and the curtain opens.
    for i, at in enumerate((0., .38, .76)):
        for hz, k in ((128., 1.), (212., .6), (377., .3)):
            cue.strike(at, hz*(1.+.01*i), .62*k, WOOD, .055, .4, .0008, .005)
        cue.tone(at, .16, .8, 118., 66., .025, .002, .05, .25)
    cue.wash(1.02, 1.3, .60, [(0., 240.), (.7, 420.), (1.3, 200.)], [(0., 1500.), (.7, 3400.), (1.3, 1200.)], hump(1.3, .55))
    for i in range(9):
        cue.strike(1.06+.085*i, 2100.+90.*(i % 3), .05, IRON, .016, .8, .0003, .006)
    cue.keep("room_105", 1.4, .10)


def room_107():
    cue = Take(3.0, 1107)
    # One glass tone, and its reflections: further away each time, and every second one the wrong way round.
    for i in range(8):
        at = .02+.19*i
        k = .74**i
        for name, g in (("A5", .34), ("E6", .20)):
            if i % 2 == 0:
                cue.strike(at, note(name), g*k, GLASS, .22, .45, .002, .003)
            else:
                cue.sing(at-.10, .20, g*.55*k, [(0., note(name))], [(0., 0.), (.17, 1.), (.20, 0.)], 0., 1., (1., .3, .12))
    cue.pad(0., 2.3, ("D4", "A4", "E5"), .045, .7)
    cue.keep("room_107", 2.2, .18, .3)


def step_crisp():
    # Waffle underfoot.
    from steps import step
    for i in range(4):
        cue = Take(.45, 1120+i)
        step(cue)
        for _ in range(9):
            at = cue.rng.uniform(.004, .075)
            cue.strike(at, cue.rng.uniform(1500., 3400.), .10*cue.rng.uniform(.3, 1.), SHELL, .005, .8, .0002, .01)
        cue.air(.004, .06, .55, 1600, 7000, .014)
        cue.keep("step_crisp_%d" % (i+1), near=0., drive=.7)


if __name__ == "__main__":
    render((gummy_coil, gummy_bite, gummy_whip, floss_spin, floss_throw, floss_splat, nut_drum, nut_shot, jack_tune, jack_stop, jack_pop,
            pony_neigh, pony_gallop, balloon_fill, balloon_whiz, balloon_squeak, balloon_zoom, plush_growl, plush_hug, hat_star, hat_swap, hat_bang,
            mirror_hum, mirror_beam, disco_rise, disco_beat, room_101, room_102, room_105, room_107, step_crisp))
