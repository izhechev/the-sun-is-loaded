"""The boss's voice and blows. Run with Python 3, no packages needed."""
from math import exp, pi, sin, tau

from deaths import Cue, RATE


def bend(points, t):
    """A smooth curve through (time, value) points."""
    for (a, x), (b, y) in zip(points, points[1:]):
        if t < b:
            u = max(0., (t-a)/(b-a))
            return x+(y-x)*u*u*(3.-2.*u)
    return points[-1][1]


def growl(cue, at, duration, level, pitch, loud, mouth, rough=27., split=1.012):
    """A throat: a buzzing low note with two slightly different folds, shaped by a mouth that opens and closes."""
    offset = round(at*RATE)
    phase = [0., 0.]
    low = band = 0.
    for i in range(round(duration*RATE)):
        t = i/RATE
        hz = bend(pitch, t)
        out = 0.
        for k in (0, 1):
            phase[k] += hz*(1. if k == 0 else split)/RATE
            x = phase[k] % 1.
            # A pulse with a soft front, rich in overtones.
            out += (1.-x)*(1.-exp(-x*26.))-.33
        out *= .55+.45*sin(tau*rough*t+2.2*sin(tau*3.1*t))
        out += .30*cue.rng.uniform(-1., 1.)
        # One resonance, a simple state variable filter.
        f = 2.*sin(pi*min(.24, bend(mouth, t)/RATE))
        low += f*band
        high = out-low-.42*band
        band += f*high
        cue.mix[offset+i] += level*bend(loud, t)*(band*.85+low*.55)


def wind(cue, at, duration, level, low, high, loud):
    """Moving air. Both edges of the band can drift."""
    slow = fast = 0.
    offset = round(at*RATE)
    for i in range(round(duration*RATE)):
        t = i/RATE
        noise = cue.rng.uniform(-1., 1.)
        slow += (1.-exp(-tau*bend(low, t)/RATE))*(noise-slow)
        fast += (1.-exp(-tau*bend(high, t)/RATE))*(noise-fast)
        cue.mix[offset+i] += level*bend(loud, t)*(fast-slow)


def rubble(cue, start, end, count, gain):
    for _ in range(count):
        at = cue.rng.uniform(start, end)
        hz = cue.rng.uniform(190., 900.)
        cue.tone(at, .07, gain*cue.rng.uniform(.4, 1.), hz*1.5, hz, .008, .001, .016, .2)
        cue.air(at, .03, gain*3., 500, 5200, .012)


def roar():
    cue = Cue(1.72, 71)
    growl(cue, 0., 1.62, 1.05, [(0., 46.), (.30, 84.), (.85, 76.), (1.6, 41.)], [(0., 0.), (.16, .8), (.55, 1.), (1.05, .72), (1.6, 0.)], [(0., 240.), (.42, 860.), (.95, 700.), (1.6, 250.)])
    growl(cue, .03, 1.5, .55, [(0., 92.), (.32, 171.), (.9, 150.), (1.45, 80.)], [(0., 0.), (.25, .9), (.8, .8), (1.45, 0.)], [(0., 500.), (.42, 1650.), (1.45, 520.)], 33., 1.021)
    wind(cue, .05, 1.5, .62, [(0., 300.), (1.5, 260.)], [(0., 900.), (.4, 4200.), (1.5, 900.)], [(0., 0.), (.35, 1.), (.9, .7), (1.5, 0.)])
    cue.tone(0., 1.5, .42, 62, 44, .5, .12, .8, .2)
    cue.save("umbra_roar")


def slam():
    cue = Cue(1.02, 19)
    cue.tone(0., .80, 1.35, 150, 39, .042, .002, .21, .25)
    cue.tone(.004, .40, .55, 240, 88, .028, .002, .085, .3)
    cue.air(0., .13, 3.2, 90, 2600, .055)
    cue.air(.010, .055, 1.8, 900, 8200, .022)
    rubble(cue, .06, .62, 26, .085)
    wind(cue, .05, .85, .42, [(0., 120.), (.8, 90.)], [(0., 900.), (.8, 260.)], [(0., 0.), (.10, 1.), (.8, 0.)])
    cue.save("umbra_slam")


def breath():
    cue = Cue(1.98, 23)
    wind(cue, 0., 1.94, 1.5, [(0., 160.), (1.9, 900.)], [(0., 620.), (1.0, 2300.), (1.9, 5200.)], [(0., 0.), (.45, .45), (1.5, 1.), (1.86, .9), (1.94, 0.)])
    growl(cue, 0., 1.9, .34, [(0., 38.), (1.9, 70.)], [(0., 0.), (.6, .6), (1.7, 1.), (1.9, 0.)], [(0., 260.), (1.9, 760.)], 21.)
    cue.tone(.1, 1.7, .10, 210, 620, 1.1, .6, 1.4)
    cue.save("umbra_breath")


def choke():
    cue = Cue(1.18, 57)
    # A gulp, then three coughs, each weaker.
    cue.tone(0., .19, .95, 320, 92, .050, .006, .070, .22)
    cue.tone(.07, .16, .55, 130, 300, .050, .010, .060, .2)
    for at, k in ((.24, 1.), (.52, .74), (.80, .46)):
        growl(cue, at, .24, 1.05*k, [(0., 118.), (.24, 64.)], [(0., 0.), (.018, 1.), (.09, .6), (.24, 0.)], [(0., 1500.), (.08, 800.), (.24, 380.)], 39.)
        cue.air(at, .10, 1.8*k, 420, 5200, .040)
    for i in range(12):
        cue.tone(cue.rng.uniform(.3, 1.0), .05, .05, 2100, 3000*cue.rng.uniform(.8, 1.3), .01, .002, .013)
    cue.save("umbra_choke")


def fall():
    cue = Cue(4.05, 88)
    growl(cue, 0., 2.15, 1.0, [(0., 92.), (.5, 104.), (1.4, 61.), (2.1, 26.)], [(0., 0.), (.08, 1.), (1.1, .85), (2.1, 0.)], [(0., 900.), (.6, 1250.), (2.1, 240.)], 24.)
    wind(cue, 0., 2.2, .7, [(0., 240.), (2.2, 700.)], [(0., 2600.), (2.1, 6200.)], [(0., .5), (1.2, .7), (2.05, 1.), (2.2, 0.)])
    for i, at in enumerate((.22, .55, .82, 1.04, 1.24, 1.42, 1.57, 1.70, 1.82)):
        # Stone giving way, faster and faster.
        cue.air(at, .06, 2.2, 700, 9000, .018)
        cue.tone(at, .20, .34, 420-22*i, 150-7*i, .015, .001, .045, .35)
        cue.tone(at, .55, .10, 1180+95*i, 1170+95*i, .02, .002, .16)
    rubble(cue, 1.2, 2.3, 30, .07)
    cue.tone(2.06, 1.2, 1.25, 170, 34, .06, .002, .30, .2)
    cue.air(2.05, .24, 3.0, 80, 3200, .085)
    # The sun comes back: an open, warm chord that swells and fades.
    for hz, gain, late in ((146.83, .30, 0.), (220., .26, .06), (293.66, .22, .12), (369.99, .17, .20), (440., .13, .28), (587.33, .09, .36), (880., .045, .44)):
        offset = round((2.16+late)*RATE)
        span = 4.0-2.16-late
        for i in range(round(span*RATE)):
            t = i/RATE
            shape = min(1., t/.45)**1.5*(1.-t/span)**1.3
            cue.mix[offset+i] += gain*shape*(sin(tau*hz*t)+.30*sin(tau*hz*2.003*t)+.12*sin(tau*hz*3.01*t+.4*sin(tau*4.6*t)))
    for i in range(16):
        at = 2.35+i*.085
        cue.tone(at, .34, .045, 1174.7*[1., 1.125, 1.2599, 1.4983, 1.6818][i % 5]*(1+i//10), 1174.7*[1., 1.125, 1.2599, 1.4983, 1.6818][i % 5]*(1+i//10), .02, .004, .11)
    cue.save("umbra_fall")


if __name__ == "__main__":
    for make in (roar, slam, breath, choke, fall):
        make()
