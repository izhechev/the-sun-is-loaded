"""What the rooms do to you: the five traps, from the moment they wake up until they lie still again. Run with Python 3, no packages needed.

The lengths follow the phases in trap_blade.gd, trap_fire.gd, trap_eye.gd, trap_creeper.gd and trap_thorns.gd."""
from math import pi, sin

from umbra import rubble
from studio import IRON, PLATE, SHELL, WOOD, Take, hump, render


def beats(cue, start, end, first, last, level, low, high, wide=.62, long=1.25):
    """A blade that turns: one breath of air for every time an end of it comes by. `first` and `last` are how many of them there are in a second,
    `level`, `low` and `high` depend on the time. Above 1, `long` lets one breath run into the next."""
    at = start
    while at < end:
        t = (at-start)/(end-start)
        pace = first+(last-first)*t
        length = long/pace
        loud = level(at)
        if loud > .01:
            cue.sweep(at, length, loud, [(0., low(at)), (length*.45, high(at)), (length, low(at))], hump(length, length*.42), wide)
        at += 1./pace


def creak(cue, start, end, first, last, hz, level, body=WOOD, hold=.010):
    """Something stiff bends: it sticks and slips, faster and faster, and every slip is a small knock."""
    at = start
    while at < end:
        t = (at-start)/(end-start)
        cue.strike(at, hz*(1.+.35*t)*cue.rng.uniform(.96, 1.04), level*(.45+.55*sin(pi*t))*cue.rng.uniform(.6, 1.), body, hold, .55, .0004, .004)
        at += 1./(first+(last-first)*t)*cue.rng.uniform(.75, 1.25)


# --- The blade of Moon Court ---

def blade_wake():
    cue = Take(1.70, 701)
    # Out of the stone, a look at you, and then it begins to turn.
    cue.wash(0., .34, 1.5, [(0., 500.)], [(0., 1400.), (.30, 5200.)], [(0., 0.), (.05, 1.), (.24, .7), (.34, 0.)])
    for i in range(9):
        cue.strike(.02+.026*i*cue.rng.uniform(.8, 1.2), cue.rng.uniform(1500., 2600.), .10, SHELL, .006, .8, .0003, .005)
    cue.strike(.17, 1174.7, .34, PLATE, .30, .62, .070, .0016)
    cue.strike(.20, 1760., .16, PLATE, .24, .62, .090, .0016)
    beats(cue, .74, 1.55, 3.4, 11., lambda t: .25+1.0*((t-.74)/.81)**1.3, lambda t: 300.+200.*(t-.74), lambda t: 620.+800.*(t-.74), .95, 1.65)
    cue.keep("blade_wake", near=.4)


def blade_aim():
    cue = Take(.70, 702)
    # It no longer follows you.
    cue.strike(0., 1480., .50, PLATE, .085, .60, .0004, .0016)
    cue.tick(0., .30, 2500, 9000, .0012)
    cue.keep("blade_aim")


def blade_fly():
    cue = Take(1.75, 703)
    # Past you at about four tenths of a second, and past you again on the way back.
    cue.sweep(0., .80, 1., [(0., 300.), (.40, 1700.), (.80, 330.)], hump(.80, .40), .6, .25, 8.6)
    cue.sweep(.72, .80, .9, [(0., 330.), (.38, 1530.), (.80, 300.)], hump(.80, .38), .6, .25, 8.6)
    # The edge sings a little, higher when it comes and lower when it goes.
    cue.sing(0., 1.5, .008, [(0., 1190.), (.36, 1190.), (.46, 1070.), (.72, 1070.), (.80, 1180.), (1.05, 1180.), (1.16, 1080.), (1.5, 1080.)],
        [(0., 0.), (.10, .35), (.40, 1.), (.62, .25), (.85, .3), (1.10, .9), (1.35, .25), (1.5, 0.)], .12, 8.6, (1., .4, .22))
    cue.keep("blade_fly", near=0.)


def blade_bed():
    cue = Take(1.9, 704)
    # It runs down and falls into its bed.
    beats(cue, 0., .52, 10., 4.5, lambda t: .75*(1.-t/.60), lambda t: 280., lambda t: 760.-500.*t)
    cue.play("switch8", .62, 1.2, 0., .30, -7)
    cue.strike(.62, 587.3, .50, PLATE, .30, .55, .0008, .0016)
    cue.tone(.62, .30, .55, 120, 62, .03, .002, .07, .3)
    cue.wash(.63, .22, .5, [(0., 300.)], [(0., 2600.), (.22, 900.)], [(0., 0.), (.01, 1.), (.22, 0.)])
    cue.keep("blade_bed")


# --- The gutters of the forge ---

def fire_hiss():
    cue = Take(2.05, 711)
    # Gas, and three sparks that look for it.
    cue.wash(0., 2.0, 1.0, [(0., 1800.), (1.7, 2600.)], [(0., 5200.), (1.7, 9500.)], [(0., 0.), (.16, .34), (1.1, .55), (1.72, 1.), (1.92, .3), (2.0, 0.)])
    for at in (.24, .58, .86):
        cue.tick(at, .9, 1800, 9000, .0014)
        cue.strike(at, 1900., .16, IRON, .010, .8, .0003, .004)
    cue.embers(.55, 1.85, 80, .55, .7, 2.0)
    cue.wash(.60, 1.3, .55, [(0., 70.)], [(0., 260.), (1.3, 620.)], [(0., 0.), (1.1, 1.), (1.3, 0.)])
    cue.keep("fire_hiss")


def fire_burst():
    cue = Take(1.9, 712)
    # All burners at once, for a good second. The roar is low and comes a moment after the first flames.
    cue.tone(0., .60, .60, 88, 46, .08, .060, .18, .15)
    cue.wash(0., 1.65, 1.6, [(0., 60.)], [(0., 380.), (.3, 760.), (1.55, 380.)], [(0., 0.), (.18, 1.), (.85, .80), (1.15, .45), (1.65, 0.)])
    cue.embers(.02, 1.80, 420, .80, 1., .8)
    for _ in range(120):
        cue.air(1.75*cue.rng.random(), cue.rng.uniform(.006, .030), 1.4*cue.rng.uniform(.15, 1.)**2, cue.rng.uniform(1400., 3600.), cue.rng.uniform(5200., 11000.), .014)
    cue.keep("fire_burst", near=0.)


# --- The eye of the temple ---

def eye_wake():
    cue = Take(1.7, 721)
    # Old bronze under water. It groans like something that wants to go on sleeping, and bubbles come off it.
    creak(cue, .02, 1.25, 40., 90., 700., .60, WOOD, .008)
    cue.wash(0., 1.35, .9, [(0., 60.)], [(0., 300.), (1.3, 640.)], [(0., 0.), (.4, 1.), (1.35, 0.)])
    for i in range(16):
        at = .05+1.30*cue.rng.random()
        cue.drop(at, cue.rng.uniform(320., 1000.), .12*cue.rng.uniform(.3, 1.), .020, 1.0)
    cue.keep("eye_wake", near=.3)


def eye_stare():
    cue = Take(2.0, 722)
    # It snaps open. Two notes that don't belong together, and a heart that isn't yours.
    cue.play("switch24", 0., .9, .079, .12, -10)
    cue.strike(0., 311.1, .30, IRON, .12, .5, .0008, .002)
    loud = [(0., 0.), (.07, 1.), (.35, .72), (1.55, 1.), (1.75, 0.)]
    for hz, k in ((293.7, .22), (311.1, .19), (587.3, .085), (622.3, .075)):
        cue.sing(0., 1.75, k, [(0., hz*.985), (.12, hz), (1.75, hz*1.012)], loud, .06, 6.3, (1., .42, .30, .16))
    for at in (.10, .27, .72, .89, 1.34, 1.51):
        cue.tone(at, .22, .80 if round(at*100) in (10, 72, 134) else .55, 78, 44, .03, .006, .050, .25)
    cue.keep("eye_stare")


def eye_shut():
    cue = Take(1.7, 723)
    # The lids fall shut, and the water carries it.
    cue.play("switch8", 0., 1.2, 0., .30, -7)
    cue.play("switch24", .006, .8, .079, .12, -11)
    cue.strike(0., 466.2, .50, PLATE, .30, .55, .0008, .0016)
    cue.tone(0., .30, .50, 110, 58, .03, .002, .07, .3)
    for i in range(10):
        at = .16+.85*cue.rng.random()**1.3
        cue.drop(at, cue.rng.uniform(420., 1300.), .04*cue.rng.uniform(.3, 1.), .018, 1.0)
    cue.keep("eye_shut")


# --- The creeper in the pond ---

def creeper_rise():
    cue = Take(1.75, 731)
    # It breaks the water, and then it breathes at you.
    cue.wash(0., 1.15, 2.6, [(0., 70.)], [(0., 2600.), (.4, 2200.), (1.15, 900.)], [(0., 0.), (.05, 1.), (.32, .55), (1.15, 0.)])
    cue.play("drop_004", .02, .5, 0., .25, -10)
    for i in range(22):
        at = .06+1.0*cue.rng.random()**1.5
        cue.drop(at, cue.rng.uniform(500., 1700.), .16*cue.rng.uniform(.3, 1.), .014, 1.0)
    cue.sweep(.62, .70, .35, [(0., 700.), (.30, 1500.), (.70, 620.)], hump(.70, .30), 1.6, .30, 21.)
    cue.sweep(1.08, .44, .42, [(0., 260.), (.36, 900.), (.44, 700.)], hump(.44, .34), .8)
    cue.keep("creeper_rise")


def creeper_slam():
    cue = Take(1.2, 732)
    # All of it at once, on stone.
    cue.tone(0., .40, 1.15, 104, 39, .035, .002, .11, .4)
    cue.play("switch31", 0., 1.3, .134, .25, -12)
    cue.play("switch23", .012, .8, .128, .20, -14)
    cue.strike(0., 175., .50, WOOD, .040, .5, .0006, .003)
    cue.embers(.02, .55, 85, .42, 1.8, .4)
    cue.wash(0., .45, 1.0, [(0., 200.)], [(0., 3400.), (.45, 900.)], [(0., 0.), (.008, 1.), (.12, .4), (.45, 0.)])
    cue.keep("creeper_slam")


def creeper_sweep():
    cue = Take(1.5, 733)
    # Leaves and bark over stone, in gusts, and it comes closer.
    near = lambda t: 1./(1.+((t-.62)/.30)**2)
    gusts = [(0., 0.)]
    t = .03
    while t < 1.38:
        gusts.append((t, (.10+near(t))*(1.-.8*cue.rng.random())))
        t += cue.rng.uniform(.6, 1.4)/16.
    cue.wash(0., 1.42, 1.4, [(0., 2000.)], [(0., 8000.)], gusts+[(1.42, 0.)])
    for i in range(26):
        t = 1.30*cue.rng.random()
        cue.strike(t, cue.rng.uniform(500., 1500.), .045*(.20+near(t))*cue.rng.uniform(.4, 1.), WOOD, .005, .7, .0003, .005)
    cue.wash(0., 1.42, .40, [(0., 90.)], [(0., 300.), (.62, 700.), (1.42, 300.)], [(0., 0.), (.20, .35), (.62, 1.), (.90, .55), (1.42, 0.)])
    cue.keep("creeper_sweep", near=0.)


def creeper_sink():
    cue = Take(1.9, 734)
    # Back up, over the edge and down. The pond swallows.
    creak(cue, 0., .45, 20., 12., 290., .16, WOOD, .012)
    cue.wash(.26, 1.45, 2.4, [(0., 60.)], [(0., 600.), (.40, 2200.), (1.45, 480.)], [(0., 0.), (.36, .9), (.60, 1.), (1.45, 0.)])
    cue.play("drop_004", .55, .9, 0., .30, -11)
    for i in range(26):
        at = .50+1.10*cue.rng.random()**1.2
        cue.drop(at, cue.rng.uniform(260., 900.), .32*cue.rng.uniform(.3, 1.), .024, 1.0)
    cue.keep("creeper_sink", near=0.)


# --- The thorns of the vault ---

def thorns_stir():
    cue = Take(.95, 741)
    # Something pushes against the slabs from below.
    for i in range(26):
        at = .66*cue.rng.random()**.8
        cue.strike(at, cue.rng.uniform(260., 900.), .20*cue.rng.uniform(.3, 1.), SHELL, .007, .6, .0004, .005)
    cue.wash(0., .80, 1.4, [(0., 50.)], [(0., 170.), (.6, 340.)], [(0., 0.), (.45, 1.), (.80, 0.)])
    creak(cue, .10, .62, 20., 42., 330., .20, WOOD, .009)
    cue.keep("thorns_stir", near=0.)


def thorns_up():
    cue = Take(1.0, 742)
    # A dozen of them, not quite at the same moment.
    cue.sweep(0., .30, 1.6, [(0., 700.), (.11, 4200.), (.30, 1500.)], hump(.30, .10), .8)
    for i in range(12):
        at = .055+.060*cue.rng.random()
        cue.strike(at, cue.rng.uniform(420., 1150.), .36*cue.rng.uniform(.5, 1.), WOOD, .014, .75, .0002, .004)
        cue.tick(at, .5*cue.rng.uniform(.4, 1.), 2200, 9000, .0010)
    cue.tone(.05, .22, .75, 142, 70, .025, .002, .055, .3)
    rubble(cue, .10, .45, 12, .10)
    cue.keep("thorns_up")


def thorns_down():
    cue = Take(1.0, 743)
    # They slip back, softer than they came.
    cue.sweep(0., .55, 1.0, [(0., 2400.), (.55, 420.)], hump(.55, .14), .8)
    creak(cue, .02, .42, 36., 15., 520., .13)
    cue.tone(.44, .24, .55, 105, 58, .03, .004, .06, .2)
    rubble(cue, .40, .40, 9, .08)
    cue.keep("thorns_down")


if __name__ == "__main__":
    render((blade_wake, blade_aim, blade_fly, blade_bed, fire_hiss, fire_burst, eye_wake, eye_stare, eye_shut,
        creeper_rise, creeper_slam, creeper_sweep, creeper_sink, thorns_stir, thorns_up, thorns_down))
