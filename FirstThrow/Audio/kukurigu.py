"""The voice of the second boss, his weathervane and his feathers. Run with Python 3, no packages needed."""
from math import exp, pi, sin, tau

from deaths import RATE
from studio import BELL, IRON, PLATE, SHELL, Take, hump, note, render
from umbra import bend, rubble


BEAK = ((1603., 1., 512.), (3094., .545, 252.), (5598., .243, 313.))


def cry(cue, at, duration, level, pitch, loud, rough=.6, wide=1., breath=0., beak=BEAK):
    """The throat of a cock: overtones of one note, and a beak that lets three groups of them out. The numbers of the beak
    and the 35 Hz rattle were fitted to real crowing. `wide` closes the beak below 1."""
    start = round(at*RATE)
    count = min(len(cue.mix)-start, round(duration*RATE))
    phase = 0.
    loose = 0.
    aim = 0.
    gains = []
    for i in range(count):
        t = i/RATE
        if i % 176 == 0:
            aim = cue.rng.gauss(0., 1.)
        loose += (aim-loose)*.010
        hz = bend(pitch, t)*(1.+.012*loose)
        phase += tau*hz/RATE
        if i % 48 == 0:
            gains = []
            for k in range(1, 26):
                over = hz*k
                if over > 7600.:
                    break
                size = sum(g*exp(-.5*((over-c*wide)/w)**2) for c, g, w in beak)
                if size > .004:
                    gains.append((k, size, .7*k*k))
            body = bend(loud, t)*level*(1.-rough*(.5+.5*sin(tau*35.4*t+1.5*sin(tau*6.*t))))
        out = 0.
        for k, size, late in gains:
            out += size*sin(phase*k+late)
        if breath:
            out += breath*cue.rng.uniform(-1., 1.)
        cue.mix[start+i] += body*out


# The four syllables: how long, their pitch, and how loud over time.
KU = (.242, [(0., 402.), (.061, 541.), (.242, 495.)], [(0., 0.), (.02, 1.), (.17, .85), (.242, 0.)])
KU2 = (.242, [(0., 464.), (.073, 634.), (.242, 587.)], [(0., 0.), (.02, 1.), (.17, .85), (.242, 0.)])
RI = (.291, [(0., 541.), (.085, 696.), (.291, 665.)], [(0., 0.), (.02, 1.), (.204, .85), (.291, 0.)])
GU = (1.212, [(0., 587.), (.121, 839.), (.667, 797.), (.970, 526.), (1.212, 332.)], [(0., 0.), (.02, 1.), (.848, .85), (1.212, 0.)])
CALL = ((0., KU, .8), (.303, KU2, .85), (.630, RI, 1.), (.994, GU, 1.))


def shout(cue, at, syllable, level, rough=.6, chest=.20):
    """One syllable. A deep push of air goes with it, because he is as big as a house."""
    length, pitch, loud = syllable
    cry(cue, at, length, level, pitch, loud, rough)
    cue.sing(at, length, level*chest, [(0., 92.), (length*.3, 74.), (length, 52.)], loud, 0., 5., (1., .12))


CLUCK = ((1176., 1., 341.), (2900., .53, 351.), (6023., .33, 443.))


def cluck(cue, at, level, high=1., wide=1.):
    cry(cue, at, .049, level, [(0., 408.*high), (.018, 621.*high), (.049, 442.*high)], [(0., 0.), (.006, 1.), (.025, .6), (.049, 0.)], .5, wide, 0., CLUCK)


HINGE = ((1304., 1., 560.), (2850., .649, 408.), (5356., 1.331, 938.))


def rust(cue, at, duration, level, high=1.):
    """Rusty iron that turns on rusty iron. One long squeak that trembles, up a little and then down."""
    start = round(at*RATE)
    phase = 0.
    before, after = 0., cue.rng.gauss(0., 1.)
    pitch = [(0., 1228.*high), (duration*.356, 1424.*high), (duration, 856.*high)]
    loud = [(0., 0.), (.03, 1.), (duration*.6, .7), (duration, 0.)]
    gains = []
    for i in range(min(len(cue.mix)-start, round(duration*RATE))):
        t = i/RATE
        if i % 176 == 0:
            before, after = after, cue.rng.gauss(0., 1.)
        hz = bend(pitch, t)*(1.+.039*(before+(after-before)*(i % 176)/176.))
        phase += tau*hz/RATE
        if i % 48 == 0:
            gains = [(k, sum(g*exp(-.5*((hz*k-c)/w)**2) for c, g, w in HINGE)+.371/k, .7*k*k) for k in range(1, 26) if hz*k < 7600.]
        out = sum(size*sin(phase*k+late) for k, size, late in gains)
        out = out*(1.-.282*(.5+.5*sin(tau*37.2*t+1.5*sin(tau*6.*t))))+.045*cue.rng.gauss(0., 1.)
        cue.mix[start+i] += level*bend(loud, t)*out


def beat(cue, at, level, long=.24):
    """One beat of a very big wing."""
    cue.wash(at, long, level*3.4, [(0., 90.)], [(0., 1500.), (long, 420.)], [(0., 0.), (long*.16, 1.), (long*.4, .5), (long, 0.)])
    cue.tone(at, long*.7, level*.7, 96., 46., .03, .010, .05, .2)


def room_18():
    cue = Take(2.7, 501)
    # A church clock strikes once, far below, and a weathervane turns in the wind.
    for hz, k, last in ((146.8, .10, 1.1), (293.7, .30, .95), (349.2, .16, .70), (440.4, .10, .60), (587.3, .10, .50), (880., .04, .30)):
        cue.strike(.05, hz, k, ((1., 1., 1.),), last, .3, .003, .0016)
    cue.sweep(.30, 1.9, .16, [(0., 420.), (.9, 900.), (1.9, 480.)], hump(1.9, .9), .8)
    rust(cue, .95, .39, .050)
    rust(cue, 1.42, .33, .034, .86)
    cue.keep("room_18", near=.5)


def kuku_creak():
    cue = Take(1.5, 502)
    # He turns around with the arrow, like he has done for a hundred years (kukurigu.gd).
    rust(cue, .02, .42, .8, .92)
    rust(cue, .50, .36, .6, .80)
    rust(cue, .92, .30, .45, .87)
    cue.strike(1.20, 210., .30, IRON, .10, .5)
    cue.keep("kuku_creak", .8, .06)


def kuku_wake():
    cue = Take(2.9, 503)
    for at, syllable, k in CALL:
        shout(cue, at, syllable, k)
    cue.keep("kuku_wake", 1.5, .10)


def kuku_cluck():
    cue = Take(.80, 504)
    # He looks at you and thinks about where to put his beak.
    for at, k, high in ((0., .8, 1.), (.183, .75, 1.05), (.348, .85, 1.1), (.531, 1., 1.25)):
        cluck(cue, at, k, high)
    cue.keep("kuku_cluck", near=.4)


def kuku_leap():
    cue = Take(1.0, 505)
    beat(cue, 0., .8)
    cue.sweep(.04, .60, 1.3, [(0., 420.), (.30, 1500.), (.60, 600.)], hump(.60, .30), .7)
    cry(cue, .02, .30, .30, [(0., 420.), (.10, 660.), (.30, 560.)], hump(.30, .10), .7, .9, .1)
    cue.keep("kuku_leap")


def kuku_peck():
    cue = Take(1.5, 506)
    # A beak as hard as a pickaxe goes through the tiles.
    cue.tick(0., 1.4, 1200, 9000, .0016)
    cue.tone(0., .55, 1.2, 150, 44, .035, .001, .13, .35)
    for hz, k in ((640., .5), (910., .4), (1340., .28)):
        cue.strike(0., hz, k, SHELL, .030, .8, .0003, .006)
    rubble(cue, .04, .70, 22, .09)
    for i in range(9):
        cue.strike(.07+.55*cue.rng.random()**1.4, cue.rng.uniform(800., 2300.), .12, SHELL, .014, .75, .0004, .006)
    cue.keep("kuku_peck", .5, .07)


def kuku_stuck():
    cue = Take(1.9, 507)
    # He pulls and pulls, and scolds into the hole.
    at = .10
    while at < 1.55:
        beat(cue, at, .30*cue.rng.uniform(.8, 1.1), .15)
        at += .165*cue.rng.uniform(.92, 1.08)
    for i, at in enumerate((.12, .27, .40, .72, .86, .99, 1.12, 1.42, 1.56)):
        cluck(cue, at, .75*cue.rng.uniform(.8, 1.), (.9, 1., 1.12, .9, .97, 1.06, 1.2, .95, 1.08)[i], .84)
    cue.keep("kuku_stuck")


def kuku_free():
    cue = Take(.80, 508)
    cue.tone(0., .12, .95, 190, 520, .030, .002, .040, .1)
    cue.tick(.05, 1.0, 900, 7000, .0016)
    beat(cue, .12, .6, .22)
    cue.keep("kuku_free")


def kuku_breath():
    cue = Take(2.2, 509)
    # He breathes in for up to two seconds, and his throat stretches like a balloon.
    cue.sweep(0., 2.0, .55, [(0., 380.), (1.0, 1200.), (1.95, 2700.)], [(0., 0.), (.40, .5), (1.6, 1.), (1.92, .9), (2.0, 0.)], .8)
    for at, low, high in ((.35, 260., 330.), (.80, 320., 420.), (1.20, 400., 540.), (1.55, 520., 700.)):
        cry(cue, at, .30, .42, [(0., low), (.20, high), (.30, high*.95)], hump(.30, .16), .5, .7, .12)
    cue.tone(0., 1.9, .20, 70, 118, 1.2, .5, 1.4)
    cue.keep("kuku_breath", near=.4)


def kuku_ku():
    cue = Take(.80, 510)
    shout(cue, 0., KU2, 1.)
    cue.wash(0., .40, 1.2, [(0., 80.)], [(0., 1400.), (.40, 300.)], [(0., 0.), (.02, 1.), (.40, 0.)])
    cue.keep("kuku_ku", .9, .09)


def kuku_ri():
    cue = Take(.90, 511)
    shout(cue, 0., RI, 1.)
    cue.wash(0., .45, 1.2, [(0., 80.)], [(0., 1700.), (.45, 300.)], [(0., 0.), (.02, 1.), (.45, 0.)])
    cue.keep("kuku_ri", .9, .09)


def kuku_gu():
    cue = Take(2.0, 512)
    shout(cue, 0., GU, 1.)
    cue.wash(0., 1.0, 1.2, [(0., 80.)], [(0., 1700.), (1.0, 300.)], [(0., 0.), (.03, 1.), (1.0, 0.)])
    cue.keep("kuku_gu", 1.4, .10)


def kuku_pop():
    cue = Take(1.9, 513)
    # The balloon bursts, and all that is left of the crow comes out at once.
    cue.tick(0., 2.2, 700, 9000, .0022)
    cue.tone(0., .30, 1.0, 240, 70, .025, .001, .07, .3)
    cue.sing(.05, .55, .42, [(0., 420.), (.20, 260.), (.55, 120.)], [(0., 0.), (.02, 1.), (.55, 0.)], 1.2, 24., (1., .8, .6, .45, .3))
    for at, k, high in ((.68, 1., .86), (.86, .8, .92), (1.02, .7, .82), (1.24, .55, .76)):
        cluck(cue, at, .75*k, high, .9)
        cue.air(at, .07, .8*k, 500, 5000, .030)
    cue.keep("kuku_pop", .6, .08)


def kuku_pluck():
    cue = Take(1.0, 514)
    beat(cue, 0., .6)
    for i in range(5):
        cue.sweep(.05+.085*i, .22, .8, [(0., 900.+160.*i), (.22, 2600.+200.*i)], hump(.22, .06), 1.2)
    cue.keep("kuku_pluck")


def kuku_dart():
    cue = Take(.60, 515)
    # A feather as long as an arm, as fast as an arrow.
    cue.sweep(0., .40, 1.6, [(0., 700.), (.10, 2600.), (.22, 1700.), (.40, 700.)], [(0., 0.), (.05, .8), (.12, 1.), (.40, 0.)], 1.1)
    cue.sweep(.02, .30, .5, [(0., 1500.), (.10, 4600.), (.30, 1800.)], [(0., 0.), (.08, 1.), (.30, 0.)], 1.6)
    cue.tone(.21, .10, .20, 420, 170, .02, .002, .025, .2)
    cue.keep("kuku_dart", near=.3)


def kuku_vane():
    cue = Take(1.6, 516)
    # The arrow slides out of itself, piece by piece.
    rust(cue, 0., .34, .42, .84)
    for at, hz in ((.18, 520.), (.42, 610.), (.66, 720.), (.90, 860.)):
        cue.strike(at, hz, .30, IRON, .055, .7, .0004, .003)
        cue.sweep(at, .22, .55, [(0., 900.), (.22, 2300.)], hump(.22, .10), .9)
    cue.strike(1.12, 330., .42, PLATE, .16, .7, .0005, .003)
    cue.keep("kuku_vane", .6, .08)


def kuku_swing():
    cue = Take(1.6, 517)
    cue.sweep(0., 1.4, 1.7, [(0., 190.), (.72, 820.), (1.4, 200.)], hump(1.4, .74), .9)
    cue.sing(.20, 1.0, .12, [(0., 96.), (.54, 118.), (1.0, 88.)], hump(1.0, .54), .3, 7., (1., .5, .2))
    rust(cue, .36, .40, .07, .80)
    cue.keep("kuku_swing", near=.2)


def kuku_roar():
    cue = Take(2.0, 518)
    # Two of his feathers are gone.
    cry(cue, 0., 1.45, .9, [(0., 420.), (.16, 800.), (.70, 740.), (1.45, 300.)], [(0., 0.), (.05, 1.), (.90, .9), (1.45, 0.)], .85, 1., .12)
    cry(cue, .01, 1.45, .6, [(0., 300.), (.16, 560.), (.70, 520.), (1.45, 210.)], [(0., 0.), (.05, 1.), (.90, .9), (1.45, 0.)], .85, .8, .12)
    cry(cue, .02, 1.1, .5, [(0., 520.), (.12, 960.), (.60, 900.), (1.1, 480.)], [(0., 0.), (.05, 1.), (.7, .8), (1.1, 0.)], .5)
    for at in (.16, .46):
        beat(cue, at, .22)
    cue.keep("kuku_roar", 1.4, .14)


def kuku_fall():
    cue = Take(4.9, 519)
    # One last crow. In the middle of it the gold reaches his throat, and what comes out is a bell.
    for at, syllable, k in CALL[:3]:
        shout(cue, at, syllable, k*.9)
    cry(cue, .994, 1.0, .95, [(0., 587.), (.121, 839.), (.60, 780.), (1.0, 587.)], [(0., 0.), (.02, 1.), (.55, .8), (1.0, 0.)], .5)
    for at, name, k in ((1.80, "D4", .34), (1.80, "D5", .30), (1.88, "A4", .22), (1.98, "F#5", .16), (2.13, "A5", .11), (2.33, "D6", .08)):
        cue.strike(at, note(name), k, BELL, 1.05, .55, .003, .0016)
    cue.pad(1.78, 2.9, ("D3", "A3", "D4", "F#4"), .20, .7, let_go=1.8)
    for i in range(12):
        cue.strike(1.93+.11*i, note(("D6", "E6", "F#6", "A6", "B6")[i % 5]), .035, BELL, .30, .5, .003)
    cue.keep("kuku_fall", 2.0, .13)


if __name__ == "__main__":
    render((room_18, kuku_creak, kuku_wake, kuku_cluck, kuku_leap, kuku_peck, kuku_stuck, kuku_free, kuku_breath, kuku_ku, kuku_ri, kuku_gu,
            kuku_pop, kuku_pluck, kuku_dart, kuku_vane, kuku_swing, kuku_roar, kuku_fall))
