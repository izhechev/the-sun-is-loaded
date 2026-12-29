"""The Last Sky: the ten monsters and the four places they live in. Run with Python 3, no packages needed.
Its sounds lie next to its pictures in art/sky/foley, so that a browser only loads them when you get that far."""
from math import sin, tau

import studio
from studio import BARS, BELL, GLASS, IRON, PLATE, WOOD, Take, hump, note, render

studio.OUT = studio.OUT.parent/"sky"/"foley"

RADIO = (1., .0, .33, .0, .20, .0, .14)          # only every other overtone, like an old transistor


def beep(cue, at, name, level, long=.10, edge=.008, color=RADIO):
    hz = note(name) if isinstance(name, str) else name
    cue.sing(at, long, level, [(0., hz), (long, hz)], [(0., 0.), (edge, 1.), (long-edge*2., .9), (long, 0.)], 0., 1., color)


def whoosh(cue, at, long, level, low, high, top=.45, q=.8):
    """Something goes past: the air opens and closes again."""
    peak = long*top
    cue.sweep(at, long, level, [(0., low), (peak, high), (long, low*.7)], hump(long, peak), q)
    cue.wash(at, long, level*.9, [(0., low*.35)], [(0., low*1.3), (peak, high*1.1), (long, low)], hump(long, peak))


# --- The saucer ---

def saucer_lift():
    cue = Take(1.3, 4001)
    # A saw that somebody plays with a bow, and it means you.
    cue.sing(0., 1.15, .55, [(0., 330.), (.45, 520.), (.8, 470.), (1.15, 740.)], [(0., 0.), (.12, .8), (.9, 1.), (1.15, 0.)], .55, 6.4, (1., .16, .10, .04))
    cue.sing(.02, 1.1, .16, [(0., 165.), (1.1, 370.)], hump(1.1, .7), .3, 12., (1., .6, .4, .2))
    for i in range(7):
        beep(cue, .10+.13*i, 1180.+70.*(i % 3), .07, .04)
    cue.keep("saucer_lift", .9, .12)


def saucer_light():
    cue = Take(4.7, 4002)
    # The light hums, and it is looking for something.
    bends = [(0., 392.)]+[(.25+.34*i, 392.*(1.+.16*sin(i*1.9)+.07*sin(i*4.1))) for i in range(13)]
    cue.sing(0., 4.55, .42, bends, [(0., 0.), (.25, 1.), (4.1, .9), (4.55, 0.)], .45, 5.6, (1., .22, .14, .05))
    cue.sing(0., 4.55, .22, [(t, hz*.5) for t, hz in bends], [(0., 0.), (.3, 1.), (4.1, .9), (4.55, 0.)], .2, 11., (1., .5, .35, .2))
    cue.wash(0., 4.5, .22, [(0., 900.)], [(0., 3200.)], [(0., 0.), (.3, 1.), (4.1, 1.), (4.5, 0.)])
    cue.keep("saucer_light", .7, .08)


def saucer_catch():
    cue = Take(1.0, 4003)
    # Got you.
    cue.sing(0., .48, .8, [(0., 1500.), (.10, 620.), (.30, 980.), (.48, 260.)], [(0., 0.), (.01, 1.), (.3, .7), (.48, 0.)], 1.2, 23., (1., .4, .25, .12))
    cue.sweep(0., .40, .8, [(0., 5200.), (.40, 700.)], hump(.40, .03), 1.4)
    cue.tone(0., .22, .8, 190., 70., .04, .002, .07, .4)
    cue.keep("saucer_catch", .6, .08)


# --- The astronaut ---

def astro_crouch():
    cue = Take(1.25, 4101)
    # Over the radio: a click, a beep, and somebody who breathes in.
    cue.tick(0., .5, 1400, 5200, .0014)
    beep(cue, .05, "D6", .16, .13)
    cue.sweep(.24, .62, .75, [(0., 700.), (.45, 1700.), (.62, 1500.)], hump(.62, .44), 1.1, .25, 31.)
    for i, hz in enumerate((210., 178., 156.)):
        cue.sing(.30+.17*i, .16, .30, [(0., hz), (.09, hz*1.3), (.16, hz)], hump(.16, .06), .4, 41., (1., .7, .5, .3))
    cue.keep("astro_crouch", .3, .04)


def astro_hop():
    cue = Take(1.15, 4102)
    # A little gas out of his backpack, and then nothing pulls at him.
    cue.tone(0., .16, .8, 120., 250., .05, .002, .05, .3)
    cue.wash(.01, .50, 1.5, [(0., 700.)], [(0., 7200.), (.5, 2600.)], [(0., 0.), (.02, 1.), (.18, .6), (.5, 0.)])
    cue.sing(.05, .85, .30, [(0., 294.), (.45, 587.), (.85, 440.)], [(0., 0.), (.1, 1.), (.5, .7), (.85, 0.)], .25, 5., (1., .12, .05))
    cue.keep("astro_hop", .7, .09)


def astro_land():
    cue = Take(1.1, 4103)
    # Big boots in deep dust, and a ring that runs away from them.
    cue.tone(0., .30, 1.5, 128., 48., .035, .002, .09, .35)
    cue.air(0., .12, 1.7, 140, 1800, .035)
    cue.wash(.02, .85, 1.5, [(0., 220.), (.85, 500.)], [(0., 2600.), (.3, 1900.), (.85, 900.)], [(0., 0.), (.05, 1.), (.4, .55), (.85, 0.)])
    cue.embers(.02, .6, 50, .10, 1.5, .4)
    cue.keep("astro_land", .4, .05)


# --- The rocket ---

def rocket_count_3():
    cue = Take(.5, 4201)
    beep(cue, 0., "D5", .5, .16)
    beep(cue, 0., "D6", .12, .16)
    cue.tick(0., .4, 1200, 5000, .0012)
    cue.keep("rocket_count_3", .3, .05)


def rocket_count_2():
    cue = Take(.5, 4202)
    beep(cue, 0., "D5", .5, .16)
    beep(cue, 0., "D6", .12, .16)
    cue.tick(0., .4, 1200, 5000, .0012)
    cue.wash(.05, .35, .35, [(0., 300.)], [(0., 1800.)], hump(.35, .2))
    cue.keep("rocket_count_2", .3, .05)


def rocket_count_1():
    cue = Take(.6, 4203)
    beep(cue, 0., "A5", .5, .30)
    beep(cue, 0., "A6", .14, .30)
    cue.tick(0., .4, 1200, 5000, .0012)
    cue.wash(.02, .55, .9, [(0., 200.)], [(0., 1500.), (.55, 3600.)], hump(.55, .45))
    cue.keep("rocket_count_1", .3, .05)


def rocket_go():
    cue = Take(1.5, 4204)
    # All of its fire at once, past your ear and gone.
    cue.tone(0., .5, 1.3, 92., 40., .10, .002, .16, .5)
    cue.wash(0., 1.30, 2.2, [(0., 90.)], [(0., 5200.), (.35, 3600.), (1.3, 500.)], [(0., 0.), (.015, 1.), (.40, .75), (1.3, 0.)])
    whoosh(cue, .10, .60, 1.1, 500., 3400., .45)
    cue.embers(.0, .9, 130, .16, 1.6, .3)
    cue.sing(.0, .95, .20, [(0., 880.), (.35, 1240.), (.95, 420.)], hump(.95, .25), .1, 9., (1., .5, .2))
    cue.keep("rocket_go", .5, .05)


def rocket_back():
    cue = Take(1.0, 4205)
    # From behind, and quicker than you can turn around.
    cue.sweep(0., .80, 1.6, [(0., 380.), (.36, 3900.), (.80, 600.)], [(0., 0.), (.34, 1.), (.42, .9), (.80, 0.)], .8)
    cue.wash(0., .85, 1.8, [(0., 100.)], [(0., 700.), (.36, 5400.), (.85, 600.)], [(0., 0.), (.33, 1.), (.45, .8), (.85, 0.)])
    cue.sing(.0, .8, .22, [(0., 700.), (.34, 990.), (.44, 660.), (.8, 480.)], hump(.8, .36), .1, 9., (1., .5, .2))
    cue.keep("rocket_back", .3, .04)


# --- The comet ---

def comet_off():
    cue = Take(1.5, 4301)
    # It takes a run and is gone, and what falls off it tinkles.
    whoosh(cue, 0., .90, 1.2, 420., 4300., .75)
    for i in range(16):
        cue.strike(.05+.06*i+.02*cue.rng.random(), cue.rng.uniform(1900., 5200.), .16, GLASS, .10, .55, .0006)
    cue.sing(0., .85, .24, [(0., 440.), (.85, 1320.)], hump(.85, .65), .2, 7., (1., .3, .15))
    cue.keep("comet_off", 1.0, .13)


def comet_pass():
    cue = Take(1.4, 4302)
    # Once across the room, ice and fire at the same time.
    cue.sweep(0., 1.0, 1.5, [(0., 520.), (.46, 4600.), (1.0, 700.)], [(0., 0.), (.40, 1.), (.52, 1.), (1.0, 0.)], .9)
    cue.wash(0., 1.05, 1.6, [(0., 160.)], [(0., 1100.), (.46, 6200.), (1.05, 900.)], [(0., 0.), (.42, 1.), (.55, .8), (1.05, 0.)])
    cue.tone(.36, .30, .8, 150., 62., .06, .02, .10, .3)
    for i in range(18):
        cue.strike(.22+.045*i+.02*cue.rng.random(), cue.rng.uniform(2300., 6000.), .12, GLASS, .08, .6, .0005)
    cue.keep("comet_pass", .8, .10)


# --- Ringo, a planet with a ring ---

def ringo_spin():
    cue = Take(1.35, 4401)
    # A coin that is spun on a table, only bigger.
    at, gap = 0., .17
    while at < 1.10:
        cue.strike(at, 392.*(1.+.4*at), .30, PLATE, .14, .45, .0018, .004)
        cue.sweep(at, gap*1.2, .55, [(0., 900.+900.*at), (gap*1.2, 1500.+1300.*at)], hump(gap*1.2, gap*.5), 1.2)
        at += gap
        gap = max(.055, gap*.90)
    cue.keep("ringo_spin", .7, .10)


def ringo_slide():
    cue = Take(2.5, 4402)
    # Metal that sings while it slides over the floor.
    long = 2.30
    cue.sing(0., long, .34, [(0., 294.), (.4, 370.), (1.6, 392.), (long, 330.)], [(0., 0.), (.2, 1.), (1.7, .9), (long, 0.)], .35, 9.5, (1., .0, .5, .0, .32, .2))
    cue.sing(0., long, .12, [(0., 1176.), (1.6, 1568.), (long, 1300.)], [(0., 0.), (.3, 1.), (1.7, .8), (long, 0.)], .5, 13., (1., .3))
    cue.sweep(0., long, .75, [(0., 700.), (1.0, 1500.), (long, 900.)], [(0., 0.), (.25, 1.), (1.8, .9), (long, 0.)], .9, .4, 19.)
    cue.wash(0., long, .7, [(0., 90.)], [(0., 420.)], [(0., 0.), (.25, 1.), (1.8, .9), (long, 0.)])
    cue.keep("ringo_slide", .5, .06)


# --- Glorp ---

def bubble_up(cue, at, hz, level):
    cue.sing(at, .16, level, [(0., hz), (.10, hz*1.9), (.16, hz*2.4)], [(0., 0.), (.02, 1.), (.09, .8), (.16, 0.)], 0., 1., (1., .3, .12))


def glorp_spit():
    cue = Take(.6, 4501)
    cue.sing(0., .20, .8, [(0., 190.), (.05, 420.), (.20, 260.)], hump(.20, .05), .5, 37., (1., .7, .5, .3, .2))
    cue.sweep(.0, .18, 1.2, [(0., 700.), (.18, 2300.)], hump(.18, .05), .9)
    for i in range(4):
        cue.drop(.05+.05*i, 420.+90.*i, .3, .03, .8)
    cue.keep("glorp_spit", .25, .04)


def glorp_splat():
    cue = Take(.7, 4502)
    # Something wet that stays where it is.
    cue.tone(0., .16, 1.1, 210., 78., .03, .001, .045, .4)
    cue.wash(0., .40, 2.0, [(0., 300.)], [(0., 4600.), (.12, 2400.), (.4, 900.)], [(0., 0.), (.006, 1.), (.10, .55), (.4, 0.)])
    for i in range(6):
        cue.drop(.04+.05*i, cue.rng.uniform(260., 620.), .28, .035, .7)
    cue.keep("glorp_splat", .25, .04)


def glorp_dive():
    cue = Take(1.0, 4503)
    # It pulls itself through the floor.
    cue.sing(0., .50, .8, [(0., 330.), (.2, 180.), (.5, 70.)], [(0., 0.), (.03, 1.), (.3, .8), (.5, 0.)], .8, 27., (1., .7, .5, .3))
    cue.wash(.02, .60, 1.3, [(0., 150.)], [(0., 2100.), (.6, 380.)], hump(.6, .12))
    for i in range(7):
        bubble_up(cue, .32+.075*i, 150.+34.*(i*3 % 5), .34-.03*i)
    cue.keep("glorp_dive", .3, .04)


def glorp_bubble():
    cue = Take(1.25, 4504)
    # The puddle you are standing in, before it opens its mouth.
    for i in range(15):
        at = 1.0*(1.-(1.-i/15.)**1.7)
        bubble_up(cue, at, 130.+22.*i+cue.rng.uniform(-14., 14.), .30+.02*i)
    cue.sing(.05, 1.05, .30, [(0., 82.), (1.05, 175.)], [(0., 0.), (.8, 1.), (1.05, 0.)], .7, 19., (1., .7, .5, .35))
    cue.keep("glorp_bubble", .25, .03)


def glorp_bite():
    cue = Take(1.0, 4505)
    cue.tone(0., .22, 1.3, 95., 230., .05, .002, .07, .4)
    cue.wash(0., .55, 2.1, [(0., 160.)], [(0., 5200.), (.2, 2600.), (.55, 700.)], [(0., 0.), (.02, 1.), (.2, .6), (.55, 0.)])
    for at, hz in ((.10, 1700.), (.115, 1450.)):
        cue.strike(at, hz, .5, WOOD, .02, .9, .0004, .003)
    cue.tick(.10, 1.2, 1200, 7000, .002)
    for i in range(6):
        cue.drop(.22+.07*i, 300.+60.*(i*2 % 5), .30-.03*i, .04, .7)
    cue.keep("glorp_bite", .35, .05)


# --- The falling star ---

def star_lie():
    cue = Take(1.6, 4601)
    # It lets itself drop, and all the wishes fall out.
    for i, name in enumerate(("A6", "F#6", "D6", "B5", "A5", "F#5", "D5")):
        cue.strike(.10*i, note(name), .30, BELL, .20, .55, .001, .002)
    cue.tone(.78, .30, 1.0, 130., 58., .04, .002, .09, .3)
    cue.tick(.78, .5, 900, 4000, .002)
    cue.sweep(.80, .45, .5, [(0., 600.), (.45, 1700.)], hump(.45, .3), 1.)
    cue.keep("star_lie", 1.0, .13)


def star_spin():
    cue = Take(6.7, 4602)
    # Five rays go around. Every time one comes by the hum swells, and after a while it turns the other way.
    beat = tau/5./1.04
    loud = [(0., 0.)]
    t = .15
    while t < 6.2:
        loud += [(t, .55), (t+beat*.5, 1.)]
        t += beat
    loud += [(6.5, 0.)]
    cue.sing(0., 6.5, .34, [(0., 90.), (.5, 147.), (3.5, 147.), (4.1, 98.), (4.7, 147.), (6.5, 140.)], loud, .1, 7., (1., .6, .5, .35, .25, .16))
    cue.sing(0., 6.5, .14, [(0., 370.), (.5, 587.), (3.5, 587.), (4.1, 392.), (4.7, 587.), (6.5, 560.)], loud, .3, 5., (1., .3, .15))
    cue.sweep(0., 6.5, .42, [(0., 700.), (.5, 1500.), (3.5, 1500.), (4.1, 800.), (4.7, 1500.), (6.5, 1200.)], loud, 1.1, .3, 13.)
    cue.keep("star_spin", .5, .05)


def star_burn():
    cue = Take(.7, 4603)
    cue.sweep(0., .40, 1.4, [(0., 3400.), (.4, 1500.)], [(0., 0.), (.01, 1.), (.4, 0.)], 1.1, .4, 41.)
    cue.embers(0., .45, 90, .26, 1.7, .3)
    cue.tone(0., .12, .8, 240., 110., .03, .001, .035, .3)
    cue.keep("star_burn", .25, .03)


# --- Nothing ---

def nothing_inhale():
    cue = Take(6.1, 4701)
    # Everything goes in, and nothing comes out.
    loud = [(0., 0.), (.9, .45), (1.6, 1.), (5.2, 1.), (5.9, 0.)]
    cue.wash(0., 5.9, 1.3, [(0., 160.), (5.9, 220.)], [(0., 700.), (1.6, 1700.), (5.2, 2300.), (5.9, 900.)], loud)
    cue.sweep(0., 5.9, .55, [(0., 360.), (1.6, 720.), (3.2, 640.), (5.2, 980.), (5.9, 400.)], loud, 3.2, .25, 5.)
    cue.sing(0., 5.9, .40, [(0., 73.), (1.6, 65.), (5.2, 49.), (5.9, 41.)], loud, .25, 4., (1., .55, .3, .15))
    cue.keep("nothing_inhale", .6, .06)


def nothing_junk():
    cue = Take(1.2, 4702)
    # Whatever it is, it was somebody's.
    whoosh(cue, 0., .92, 1.3, 380., 2600., .50)
    for i, (at, hz) in enumerate(((.10, 640.), (.30, 820.), (.47, 560.), (.66, 900.))):
        cue.strike(at, hz, .34, PLATE if i % 2 else WOOD, .06, .6, .0008, .003)
    cue.keep("nothing_junk", .4, .05)


def nothing_gulp():
    cue = Take(1.1, 4703)
    cue.sing(0., .30, 1., [(0., 260.), (.12, 120.), (.30, 60.)], [(0., 0.), (.02, 1.), (.2, .8), (.30, 0.)], .4, 21., (1., .6, .3))
    cue.tone(.28, .4, 1.2, 74., 38., .08, .003, .13, .3)
    cue.drop(.34, 190., .6, .06, 1.1)
    cue.keep("nothing_gulp", .7, .08)


# --- The robot ---

def robot_on():
    cue = Take(.8, 4801)
    # Tin, a relay, and a small bulb that goes on.
    cue.strike(0., 740., .4, PLATE, .05, .7, .0006, .003)
    cue.tick(0., .8, 1500, 7000, .0012)
    for i, name in enumerate(("D5", "A5", "D6")):
        beep(cue, .10+.075*i, name, .26, .06)
    cue.sing(.05, .6, .10, [(0., 60.), (.2, 118.), (.6, 118.)], hump(.6, .3), 0., 1., (1., .8, .6, .5, .4, .3))
    cue.keep("robot_on", .3, .05)


def arrow_(name, tone, seed):
    cue = Take(.55, seed)
    beep(cue, 0., tone, .50, .24, .010)
    beep(cue, 0., note(tone)*2., .12, .24, .010)
    cue.tick(0., .3, 1500, 6000, .001)
    cue.keep(name, .35, .06)


def robot_left(): arrow_("robot_left", "D5", 4811)
def robot_middle(): arrow_("robot_middle", "F#5", 4812)
def robot_right(): arrow_("robot_right", "A5", 4813)


def robot_shot():
    cue = Take(.7, 4814)
    # It only does what it was told.
    cue.sing(0., .20, .9, [(0., 2300.), (.05, 1100.), (.20, 240.)], [(0., 0.), (.003, 1.), (.1, .7), (.20, 0.)], 0., 1., (1., .5, .4, .25, .2))
    cue.sweep(0., .24, 1.2, [(0., 6200.), (.24, 900.)], hump(.24, .012), 1.1)
    cue.tone(0., .14, 1.0, 180., 66., .03, .001, .04, .4)
    cue.keep("robot_shot", .35, .05)


# --- Sputnik ---

def sputnik_beep():
    cue = Take(1.1, 4901)
    # What the whole world once listened to.
    for at in (0., .30, .60):
        beep(cue, at, 1480., .34, .17, .006, (1., .14, .06))
        cue.sweep(at, .17, .10, [(0., 2600.)], hump(.17, .05), 1.4)
    cue.keep("sputnik_beep", .9, .14)


def sputnik_lap():
    cue = Take(1.4, 4902)
    # Once around you.
    cue.sweep(0., 1.2, 1.1, [(0., 700.), (.3, 1900.), (.6, 800.), (.9, 2100.), (1.2, 900.)], [(0., 0.), (.1, .8), (.3, 1.), (.6, .6), (.9, 1.), (1.2, 0.)], 1.)
    cue.sing(0., 1.2, .22, [(0., 220.), (.3, 300.), (.6, 230.), (.9, 310.), (1.2, 240.)], hump(1.2, .5), .2, 17., (1., .6, .4, .25))
    cue.keep("sputnik_lap", .3, .04)


def sputnik_mine():
    # Eight of them, and no two alike.
    for i, hz in enumerate((520., 470., 560., 500.)):
        cue = Take(.35, 4911+i)
        cue.tone(0., .08, .9, hz*.5, hz*1.3, .02, .001, .022, .2)
        beep(cue, .05, 1480.*(hz/520.), .20, .05)
        cue.keep("sputnik_mine_%d" % (i+1), .2, .04, near=.5)


def sputnik_tick():
    cue = Take(.4, 4921)
    for at in (0., .085):
        beep(cue, at, 1960., .40, .045, .004, (1., .2, .1))
        cue.tick(at, .5, 2000, 8000, .001)
    cue.keep("sputnik_tick", .3, .05)


def sputnik_boom():
    cue = Take(1.5, 4922)
    # Eight times almost at once.
    for i in range(8):
        at = .016*i
        cue.tone(at, .22, .7-.04*i, 170.-8.*i, 52., .03, .001, .06, .4)
        cue.air(at, .07, 1.7, 300, 5200, .02)
    cue.wash(.01, 1.2, 2.2, [(0., 90.)], [(0., 4800.), (.2, 2200.), (1.2, 380.)], [(0., 0.), (.01, 1.), (.25, .5), (1.2, 0.)])
    cue.embers(.02, .9, 120, .20, 1.7, .3)
    cue.keep("sputnik_boom", .5, .05)


# --- The places ---

def room_301():
    cue = Take(3.4, 4951)
    # Water under planks, a bell on a buoy, and stars that touch each other in the wind.
    cue.wash(0., 3.1, .8, [(0., 220.)], [(0., 1100.), (.8, 1900.), (1.6, 900.), (2.4, 1700.), (3.1, 700.)], [(0., 0.), (.7, 1.), (1.5, .45), (2.3, .8), (3.1, 0.)])
    cue.strike(.35, 587., .32, BELL, .8, .4, .003, .002)
    cue.strike(1.55, 587., .20, BELL, .8, .4, .003, .002)
    for i in range(8):
        cue.strike(.5+.27*i+.05*cue.rng.random(), note(("A6", "D7", "F#6", "E7", "A6", "B6", "D7", "F#7")[i]), .07, GLASS, .22, .4, .001)
    cue.sing(.9, .20, .10, [(0., 190.), (.12, 250.), (.20, 200.)], hump(.20, .08), .5, 39., (1., .7, .5, .3))
    cue.keep("room_301", 1.8, .18, .3)


def room_302():
    cue = Take(3.4, 4952)
    # A mobile over a bed that is much too big: a music box that somebody has wound up a while ago.
    for i, (at, name) in enumerate(((0., "D6"), (.24, "A5"), (.48, "F#6"), (.76, "E6"), (1.08, "B5"), (1.44, "D6"), (1.86, "A5"), (2.36, "D5"))):
        cue.strike(at, note(name), .30-.018*i, BARS, .34, .45, .0012, .002)
        cue.tick(at, .06, 1800, 6000, .0008)
    cue.pad(.2, 2.8, ("D4", "A4", "B4", "F#5"), .035, .9)
    cue.wash(0., 3.0, .20, [(0., 300.)], [(0., 1200.)], hump(3.0, 1.4))
    cue.keep("room_302", 1.9, .18, .3)


def room_305():
    cue = Take(3.2, 4953)
    # Wheels, a hammer, and steam. Somebody has a lot of comets to make.
    for i in range(7):
        at = .36*i
        cue.strike(at, 196., .40, IRON, .10, .5, .001, .004)
        cue.strike(at+.18, 294., .22, PLATE, .07, .6, .0008, .004)
        cue.tick(at, .4, 900, 4200, .0016)
    for at in (.55, 1.63):
        cue.wash(at, .50, 1.2, [(0., 1100.)], [(0., 7800.), (.5, 4200.)], hump(.5, .08))
    cue.sing(0., 2.8, .12, [(0., 98.)], hump(2.8, 1.2), .1, 9., (1., .6, .5, .3))
    cue.strike(2.35, 1175., .26, BELL, .5, .5, .001)
    cue.keep("room_305", 1.0, .11)


def room_307():
    cue = Take(3.6, 4954)
    # Milk that runs without end, very far away. And, once, a cow.
    cue.wash(0., 3.3, .7, [(0., 380.)], [(0., 1500.), (1.6, 2300.), (3.3, 1200.)], [(0., 0.), (.8, 1.), (2.5, .8), (3.3, 0.)])
    for i in range(9):
        cue.drop(.2+.31*i+.06*cue.rng.random(), cue.rng.uniform(420., 900.), .10, .05, .6)
    cue.pad(.1, 3.2, ("D3", "A3", "E4", "F#4", "C#5"), .05, 1.1)
    cue.sing(1.5, .75, .20, [(0., 175.), (.25, 208.), (.75, 150.)], hump(.75, .22), .15, 6., (1., .7, .6, .4, .3, .2))
    cue.keep("room_307", 2.6, .22, .25)


SOUNDS = (saucer_lift, saucer_light, saucer_catch, astro_crouch, astro_hop, astro_land, rocket_count_3, rocket_count_2, rocket_count_1, rocket_go, rocket_back,
          comet_off, comet_pass, ringo_spin, ringo_slide, glorp_spit, glorp_splat, glorp_dive, glorp_bubble, glorp_bite, star_lie, star_spin, star_burn,
          nothing_inhale, nothing_junk, nothing_gulp, robot_on, robot_left, robot_middle, robot_right, robot_shot,
          sputnik_beep, sputnik_lap, sputnik_mine, sputnik_tick, sputnik_boom, room_301, room_302, room_305, room_307)

if __name__ == "__main__":
    render(SOUNDS)
