"""The bells, the voice and the snow of the third boss. Run with Python 3, no packages needed."""
from studio import PLATE, Take, hump, note, render
from umbra import growl

# A bell of beaten copper, as kukeri wear them: more clank than song, because its parts lie close together and are gone quickly.
COPPER = ((1., 1., 1.), (1.52, .85, .85), (2.31, .72, .62), (2.97, .55, .50), (4.12, .38, .34), (5.63, .24, .24), (7.4, .13, .15))
# The great one is cast: it has a hum, a third and a fifth like a church bell.
GREAT = ((.5, .50, 1.35), (1., 1., 1.), (1.19, .52, .80), (1.5, .34, .62), (2., .62, .55), (2.67, .30, .36), (3.0, .24, .30), (4.0, .18, .22), (5.3, .10, .15))
SMALL = (311., 352., 392., 466., 523.)


def rattle(cue, start, end, count, level, thin=1.3):
    """All the bells on his belt at once, each when it wants."""
    for i in range(count):
        at = start+(end-start)*(i/count)**thin+cue.rng.uniform(0., .028)
        hz = SMALL[cue.rng.randrange(5)]*cue.rng.uniform(.985, 1.015)
        k = level*cue.rng.uniform(.45, 1.)*(1.-.45*i/count)
        cue.strike(at, hz, k, COPPER, .115, .72, .0004, .004)
        cue.tick(at, k*.5, 1800, 9000, .0010)


def crunch(cue, at, long, level, grains=260):
    """Snow that gives way: hundreds of tiny breaks, and air pressed out of it."""
    cue.wash(at, long, level*1.5, [(0., 420.)], [(0., 5200.), (long, 1700.)], [(0., 0.), (.012, 1.), (long*.4, .45), (long, 0.)])
    cue.embers(at, at+long*.85, grains, level*.62, 1.5, .4)


def thud(cue, at, level, high=128., low=36., last=.20):
    cue.tone(at, last*3.6, level, high, low, .040, .002, last, .25)
    cue.air(at, .10, level*2.0, 80, 1900, .045)


def pipes(cue, at, duration, level, low="D3"):
    """The drone of a bagpipe from the Rhodope mountains, far away."""
    hz = note(low)
    cue.sing(at, duration, level, [(0., hz)], hump(duration, duration*.45), .10, 5.4, (.9, .7, .85, .5, .45, .32, .26, .18, .12))
    cue.sing(at, duration, level*.5, [(0., hz*1.004)], hump(duration, duration*.5), .06, 4.7, (.9, .6, .8, .4, .4, .3, .2))


def room_28():
    cue = Take(3.2, 601)
    # Wind over the snow, bells somewhere behind the houses, and a bagpipe holding one note.
    cue.sweep(0., 3.0, .30, [(0., 380.), (1.1, 980.), (2.1, 620.), (3.0, 420.)], hump(3.0, 1.3), .8)
    pipes(cue, .20, 2.6, .085)
    for at, name in ((.75, "A4"), (1.02, "D5"), (1.18, "A4"), (1.46, "E5"), (1.72, "D5")):
        cue.sing(at, .24, .040, [(0., note(name)*1.03), (.03, note(name))], hump(.24, .06), .25, 6., (1., .8, .7, .4, .3))
    for i in range(5):
        rattle(cue, .30+.42*i, .42+.42*i, 3, .050)
    cue.keep("room_28", 1.8, .16)


def bab_land():
    cue = Take(2.2, 602)
    # Three hundred kilos of goat hair fall out of the sky.
    thud(cue, 0., 1.5, 140., 30., .27)
    cue.wash(0., .9, 1.7, [(0., 90.)], [(0., 3400.), (.9, 300.)], [(0., 0.), (.008, 1.), (.25, .5), (.9, 0.)])
    crunch(cue, .015, .55, .55, 420)
    rattle(cue, .02, .85, 15, .50)
    cue.keep("bab_land", .7, .07)


def bab_wake():
    cue = Take(2.5, 603)
    growl(cue, .05, 1.9, .95, [(0., 62.), (.35, 118.), (1.1, 104.), (1.9, 52.)], [(0., 0.), (.18, .9), (.9, 1.), (1.4, .7), (1.9, 0.)], [(0., 320.), (.45, 1050.), (1.2, 780.), (1.9, 300.)], 24.)
    growl(cue, .10, 1.6, .42, [(0., 124.), (.35, 238.), (1.1, 208.), (1.6, 120.)], [(0., 0.), (.22, .9), (.9, .8), (1.6, 0.)], [(0., 700.), (.45, 2100.), (1.6, 700.)], 31., 1.024)
    # He shakes himself, twice.
    rattle(cue, .22, .80, 12, .34, 1.)
    rattle(cue, .98, 1.60, 12, .30, 1.)
    cue.keep("bab_wake", 1.1, .10)


def bab_hup():
    cue = Take(.9, 604)
    growl(cue, .02, .42, .9, [(0., 88.), (.10, 150.), (.42, 82.)], [(0., 0.), (.03, 1.), (.20, .7), (.42, 0.)], [(0., 480.), (.08, 1300.), (.42, 420.)], 30.)
    rattle(cue, .0, .34, 6, .34)
    cue.keep("bab_hup")


def bab_stomp():
    cue = Take(1.3, 605)
    thud(cue, 0., 1.25, 132., 38., .19)
    crunch(cue, .01, .36, .45)
    rattle(cue, .015, .46, 9, .52)
    cue.keep("bab_stomp", .5, .06)


def bab_toll():
    cue = Take(1.5, 606)
    # The strap creaks when he lifts it.
    for at, high in ((.02, 1.), (.34, 1.18), (.70, 1.06)):
        cue.sing(at, .26, .22, [(0., 210.*high), (.12, 268.*high), (.26, 226.*high)], hump(.26, .10), 1.4, 31., (1., .7, .6, .45, .35, .2))
    cue.sweep(0., 1.3, .7, [(0., 160.), (.8, 460.), (1.3, 240.)], hump(1.3, .7), .8)
    growl(cue, .05, 1.0, .35, [(0., 58.), (.6, 84.), (1.0, 70.)], hump(1.0, .6), [(0., 300.), (.6, 700.), (1.0, 380.)], 22.)
    cue.keep("bab_toll")


def bab_ding():
    cue = Take(2.0, 607)
    cue.strike(0., note("A3"), .75, GREAT, .42, .52, .0008, .0022)
    cue.tick(0., .5, 900, 6000, .0016)
    cue.keep("bab_ding", 1.2, .09)


def bab_dong():
    cue = Take(3.4, 608)
    # The sun hits it like a hammer, and it hits him.
    cue.tick(0., 1.7, 800, 9000, .0022)
    cue.strike(0., note("A3"), 1.0, GREAT, .75, .80, .0004, .0026)
    cue.strike(.006, note("D4"), .45, GREAT, .60, .85, .0004, .0030)
    thud(cue, .10, .8, 190., 62., .11)
    cue.strike(.10, note("A3")*1.02, .55, COPPER, .16, .6, .0006, .005)
    # It goes on wobbling, like his head.
    for i in range(5):
        at = .42+.30*i
        cue.sing(at, .30, .20*(1.-.15*i), [(0., 330.-24.*i), (.13, 410.-26.*i), (.30, 300.-24.*i)], hump(.30, .12), .5, 7., (1., .35, .12))
    cue.keep("bab_dong", 1.8, .12)


def bab_leap():
    cue = Take(1.0, 609)
    growl(cue, 0., .55, .85, [(0., 96.), (.16, 176.), (.55, 128.)], [(0., 0.), (.04, 1.), (.35, .8), (.55, 0.)], [(0., 520.), (.16, 1500.), (.55, 700.)], 33.)
    cue.sweep(.02, .62, 1.2, [(0., 300.), (.30, 1300.), (.62, 500.)], hump(.62, .32), .7)
    rattle(cue, .02, .30, 5, .22)
    cue.keep("bab_leap")


def bab_slam():
    cue = Take(2.4, 610)
    thud(cue, 0., 1.6, 150., 31., .28)
    # Its mouth is on the ground, so it can't sing: a short, dull, huge clank.
    cue.strike(0., 164., 1.0, COPPER, .13, .75, .0004, .005)
    cue.strike(.004, 246., .55, PLATE, .10, .7, .0004, .005)
    cue.wash(0., 1.1, 1.5, [(0., 80.)], [(0., 3000.), (1.1, 240.)], [(0., 0.), (.008, 1.), (.3, .45), (1.1, 0.)])
    crunch(cue, .01, .50, .45, 380)
    rattle(cue, .03, .70, 10, .34)
    cue.keep("bab_slam", .8, .08)


def bab_bounce():
    cue = Take(1.7, 611)
    thud(cue, 0., 1.1, 140., 40., .18)
    cue.strike(0., 174., .8, COPPER, .16, .7, .0004, .005)
    cue.strike(.01, note("A3"), .30, GREAT, .34, .5, .001, .0022)
    crunch(cue, .01, .30, .35)
    cue.keep("bab_bounce", .7, .07)


def bab_scrape():
    cue = Take(1.5, 612)
    # A hoof that can't wait, and hot breath out of a wooden nose.
    for at, k in ((.04, .8), (.44, .9), (.86, 1.)):
        cue.sweep(at, .30, 1.1*k, [(0., 900.), (.10, 2300.), (.30, 1000.)], hump(.30, .09), .9)
        cue.embers(at, at+.26, 170, .42*k, 1.2, .5)
        cue.wash(at+.20, .24, .9*k, [(0., 260.)], [(0., 1500.), (.24, 700.)], hump(.24, .07))
    rattle(cue, .05, 1.1, 6, .16, 1.)
    cue.keep("bab_scrape")


def bab_run():
    cue = Take(1.3, 613)
    # Six heavy steps, and every bell he has.
    for i in range(7):
        at = .01+.150*i
        thud(cue, at, .75-.03*i, 118., 44., .075)
        crunch(cue, at+.004, .11, .22, 60)
    rattle(cue, 0., 1.0, 22, .32, 1.)
    growl(cue, 0., 1.0, .55, [(0., 98.), (.4, 128.), (1.0, 92.)], [(0., 0.), (.08, 1.), (.7, .8), (1.0, 0.)], [(0., 620.), (.4, 1200.), (1.0, 560.)], 29.)
    cue.keep("bab_run", .4, .05)


def bab_brake():
    cue = Take(1.0, 614)
    cue.wash(0., .60, 1.8, [(0., 300.)], [(0., 5600.), (.60, 1200.)], [(0., 0.), (.03, 1.), (.25, .6), (.60, 0.)])
    cue.embers(0., .50, 420, .5, 1.5, .3)
    rattle(cue, .02, .50, 8, .36)
    cue.keep("bab_brake")


def bab_scoop():
    cue = Take(1.1, 615)
    # He presses snow together. It squeaks when it is cold enough.
    for at, k in ((.02, .8), (.34, 1.), (.64, .9)):
        crunch(cue, at, .24, .40*k, 170)
        cue.sing(at+.03, .15, .075*k, [(0., 760.), (.07, 1080.), (.15, 860.)], hump(.15, .06), .8, 43., (1., .5, .3))
    cue.keep("bab_scoop")


def bab_roll():
    cue = Take(1.4, 616)
    cue.wash(0., 1.25, 2.2, [(0., 60.)], [(0., 340.), (.7, 620.), (1.25, 260.)], hump(1.25, .55))
    cue.embers(.02, 1.10, 520, .34, 1.0, .8)
    for i in range(7):
        cue.tone(.04+.155*i, .16, .30, 92, 56, .03, .006, .045, .2)
    cue.keep("bab_roll")


def bab_melt():
    cue = Take(1.1, 617)
    # Hot meets cold: it hisses and drips.
    cue.wash(0., .75, 1.5, [(0., 2200.), (.75, 3600.)], [(0., 9500.), (.75, 7000.)], [(0., 0.), (.015, 1.), (.20, .55), (.75, 0.)])
    cue.tone(0., .22, .7, 240, 110, .03, .002, .06, .2)
    for at, hz in ((.10, 720.), (.19, 980.), (.27, 840.), (.38, 1240.), (.52, 1040.), (.68, 1480.)):
        cue.drop(at, hz, .34)
    cue.keep("bab_melt")


def bab_puff():
    cue = Take(.7, 618)
    cue.tone(0., .22, 1.1, 165, 66, .03, .002, .055, .2)
    crunch(cue, 0., .30, .6, 260)
    cue.keep("bab_puff")


def bab_roar():
    cue = Take(2.4, 619)
    # A horn snaps off. It hurts, and it makes him angry.
    for hz, k in ((520., .6), (830., .5), (1310., .3)):
        cue.strike(0., hz, k, PLATE, .020, .9, .0003, .008)
    cue.tick(0., 1.2, 900, 8000, .0026)
    growl(cue, .05, 1.7, 1.0, [(0., 88.), (.25, 156.), (.9, 138.), (1.7, 64.)], [(0., 0.), (.10, 1.), (.9, .95), (1.7, 0.)], [(0., 640.), (.30, 1500.), (1.0, 1000.), (1.7, 340.)], 28.)
    growl(cue, .08, 1.5, .5, [(0., 180.), (.25, 312.), (.9, 270.), (1.5, 130.)], [(0., 0.), (.12, 1.), (.8, .9), (1.5, 0.)], [(0., 1100.), (.30, 2600.), (1.5, 800.)], 35., 1.026)
    rattle(cue, .15, 1.40, 20, .24, 1.)
    cue.keep("bab_roar", 1.3, .12)


def bab_fall():
    cue = Take(5.2, 620)
    # The air goes out of him, his bells fall off one after another, and then it is spring.
    growl(cue, 0., 1.5, .85, [(0., 150.), (.3, 170.), (1.5, 38.)], [(0., 0.), (.05, 1.), (.6, .8), (1.5, 0.)], [(0., 1400.), (.4, 1100.), (1.5, 260.)], 26.)
    cue.wash(.30, 1.5, 1.0, [(0., 300.), (1.5, 160.)], [(0., 3600.), (1.5, 500.)], [(0., 0.), (.15, 1.), (1.5, 0.)])
    rattle(cue, .0, .9, 14, .32, 1.)
    for i, at in enumerate((1.02, 1.17, 1.30, 1.47, 1.70)):
        cue.strike(at, SMALL[4-i], .42, COPPER, .15, .65, .0004, .004)
        cue.tone(at, .14, .35, 120, 62, .03, .002, .04, .2)
    thud(cue, 1.42, .9, 120., 36., .2)
    crunch(cue, 1.42, .45, .35)
    # A warm chord, a bird that is back, and a flute-like tune of four notes.
    cue.pad(2.0, 3.1, ("D3", "A3", "D4", "F#4", "B4"), .20, .8, let_go=1.9)
    for at, name in ((2.25, "A5"), (2.47, "B5"), (2.69, "D6"), (3.05, "A5")):
        cue.sing(at, .34, .085, [(0., note(name)*.985), (.04, note(name))], hump(.34, .07), .18, 5.6, (1., .16, .05))
    for start in (2.62, 3.42, 4.02):
        for i in range(4):
            cue.sing(start+.085*i, .070, .050, [(0., 3300.+240.*i), (.035, 4300.+180.*i), (.070, 3500.)], hump(.070, .03))
    cue.keep("bab_fall", 1.9, .12)


if __name__ == "__main__":
    render((room_28, bab_land, bab_wake, bab_hup, bab_stomp, bab_toll, bab_ding, bab_dong, bab_leap, bab_slam, bab_bounce, bab_scrape, bab_run,
            bab_brake, bab_scoop, bab_roll, bab_melt, bab_puff, bab_roar, bab_fall))
