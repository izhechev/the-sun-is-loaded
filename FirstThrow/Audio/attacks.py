"""What the monsters do to you, one sound per blow. Run with Python 3, no packages needed."""
from umbra import bend, rubble
from studio import BELL, SHELL, WOOD, Take, hump, note, render


def kindle():
    cue = Take(1.25, 401)
    # The moth's fire grows for a second before it flies (fire_moth.gd).
    cue.embers(0., 1.05, 90, .8, .8, 1.6)
    cue.embers(.35, 1.05, 150, .9, .7, 1.4)
    cue.wash(0., 1.1, .5, [(0., 90.)], [(0., 300.), (1., 1500.), (1.1, 900.)], [(0., 0.), (.95, 1.), (1.1, 0.)])
    cue.keep("kindle")


def fireball():
    cue = Take(1.1, 402)
    cue.tone(0., .25, .35, 150, 60, .03, .010, .07, .3)
    cue.sweep(0., .85, 1., [(0., 260.), (.30, 1500.), (.85, 420.)], hump(.85, .30), .7)
    cue.keep("fireball")


def scorch():
    cue = Take(1.6, 403)
    # It bursts, on you or on the floor behind you.
    cue.tone(0., .45, .95, 122, 40, .045, .002, .14, .4)
    cue.sweep(0., 1.4, 2.2, [(0., 2600.), (.10, 900.), (.56, 320.), (1.4, 160.)], [(0., 0.), (.004, 1.), (.12, .7), (.56, .25), (1.4, 0.)], .6)
    cue.embers(.08, 1.4, 60, .35, 1.5)
    cue.keep("scorch")


def blow():
    cue = Take(1.35, 404)
    # The squid blows a bubble. It gets bigger, so its voice gets lower.
    at = 0.
    while at < 1.:
        cue.drop(at, cue.rng.uniform(260., 1500.)*(1.25-.6*at), .5*cue.rng.uniform(.4, 1.), cue.rng.uniform(.008, .024), 1.1)
        at += cue.rng.uniform(.012, .050)
    cue.keep("blow")


def bubble():
    cue = Take(.70, 405)
    # It lets go, and it floats.
    cue.play("drop_004", 0., .8, 0., .25, -6)
    cue.tone(0., .34, .55, 190, 430, .10, .014, .10, .12)
    cue.keep("bubble")


def pop():
    cue = Take(.80, 406)
    cue.tick(0., 1.6, 1500, 9000, .0014)
    cue.play("drop_002", 0., 1.1, 0., .18, 3)
    cue.air(.004, .10, 1.2, 1500, 7000, .035)
    for i in range(9):
        at = .03+.34*cue.rng.random()**1.4
        cue.drop(at, cue.rng.uniform(700., 1900.), .16*cue.rng.uniform(.3, 1.), .012, 1.0)
    cue.keep("pop")


def claws():
    cue = Take(1.2, 407)
    # Two pincers open, joint by joint, and close.
    for at, hz, k in ((0., 610., .55), (.13, 700., .45), (.24, 560., .60), (.41, 760., .40), (.52, 640., .55), (.70, 820., .45), (.80, 690., .7)):
        cue.play("switch22", at, 1.2*k, .072, .05, -3+cue.rng.uniform(-2., 2.))
        cue.strike(at, hz*1.6, .30*k, SHELL, .004, .8, .0002, .005)
    cue.keep("claws")


def smash():
    cue = Take(1.75, 408)
    # The claws come down, and the wave they make rolls over the floor for most of a second (coral_crab.gd).
    cue.play("switch23", 0., 1.1, .128, .20, -12)
    cue.tone(0., .45, 1.1, 118, 42, .04, .002, .13, .35)
    cue.strike(0., 240., .45, SHELL, .022, .55, .0005, .004)
    cue.wash(.05, 1.6, 2.6, [(0., 70.)], [(0., 700.), (.75, 2200.), (1.6, 800.)], [(0., 0.), (.35, .45), (.80, 1.), (1.15, .5), (1.6, 0.)])
    cue.keep("smash")


def splash():
    cue = Take(1.5, 409)
    # It breaks over your feet.
    cue.wash(0., 1.4, 2.6, [(0., 70.)], [(0., 2600.), (.4, 2200.), (1.4, 900.)], [(0., 0.), (.05, 1.), (.32, .55), (1.4, 0.)])
    cue.play("drop_004", .02, .5, 0., .25, -10)
    for i in range(16):
        at = .06+1.0*cue.rng.random()**1.5
        cue.drop(at, cue.rng.uniform(600., 1700.), .13*cue.rng.uniform(.3, 1.), .014, 1.0)
    cue.keep("splash")


def comet():
    cue = Take(2.0, 410)
    # Umbra's comets are heavier than a moth's fire, and made of stone.
    cue.tone(0., .60, 1.1, 104, 34, .05, .002, .16, .42)
    cue.sweep(0., 1.2, 2.0, [(0., 1900.), (.10, 760.), (1.2, 180.)], [(0., 0.), (.004, 1.), (.12, .65), (.4, .24), (1.2, 0.)], .6)
    rubble(cue, .06, .95, 26, .11)
    cue.embers(.04, 1.5, 150, .55, 1.7)
    cue.keep("comet")


def bite():
    cue = Take(1.1, 411)
    # Teeth on teeth: many small stones closing on each other at once, and the weight of a jaw behind them.
    for i in range(11):
        at = .034*cue.rng.random()
        cue.strike(at, cue.rng.uniform(520., 1500.), .30*cue.rng.uniform(.5, 1.), SHELL, .010, .70, .0002, .005)
    cue.play("switch31", 0., 1.4, .134, .25, -9)
    cue.play("switch24", .012, 1.0, .079, .12, -9)
    cue.tone(0., .34, 1.0, 112, 46, .03, .002, .085, .4)
    cue.air(.03, .12, .8, 200, 1800, .05)
    cue.keep("bite")


def croak(cue, at, duration, level, rate, throat, last=.011):
    """A throat that opens many times a second. Every time it rings for a moment, so many of them make a voice."""
    t = 0.
    while t < duration:
        size = level*bend([(0., .25), (duration*.18, 1.), (duration*.80, .9), (duration, .15)], t)*cue.rng.uniform(.82, 1.)
        for hz, gain in throat:
            cue.ring(at+t, bend(hz, t), size*gain, last, .0012)
        t += 1./bend(rate, t)*cue.rng.uniform(.95, 1.05)


def flap(cue, at, level, low=140., high=1100.):
    """One beat of a wing made of leather."""
    cue.wash(at, .22, level*3.2, [(0., low)], [(0., high), (.22, high*.4)], [(0., 0.), (.035, 1.), (.09, .45), (.22, 0.)])
    cue.tone(at, .14, level*.55, 118., 62., .02, .008, .035, .2)


def toad_fill():
    cue = Take(1.35, 421)
    # Its throat fills for nine tenths of a second (pond_toad.gd), and the fuller it is the deeper it sounds.
    croak(cue, 0., .92, .60, [(0., 58.), (.92, 27.)], (([(0., 430.), (.92, 210.)], 1.), ([(0., 820.), (.92, 470.)], .55), ([(0., 1650.), (.92, 1100.)], .20)))
    cue.sing(0., .95, .30, [(0., 96.), (.95, 58.)], [(0., 0.), (.75, 1.), (.95, 0.)], .3, 6., (1., .5, .25))
    cue.keep("toad_fill")


def toad_leap():
    cue = Take(.95, 422)
    # A spring made of fat: the pitch runs up and wobbles, and the air goes with it.
    cue.sing(0., .55, .80, [(0., 92.), (.10, 150.), (.55, 300.)], [(0., 0.), (.012, 1.), (.20, .55), (.55, 0.)], 1.3, 15., (1., .42, .18, .08))
    cue.wash(0., .16, 1.8, [(0., 160.)], [(0., 2400.), (.16, 700.)], [(0., 0.), (.006, 1.), (.16, 0.)])
    cue.sweep(.03, .75, .75, [(0., 420.), (.75, 2000.)], hump(.75, .20), .8)
    cue.keep("toad_leap")


def toad_fall():
    cue = Take(1.0, 423)
    # Something heavy comes down from very high up. It takes as long as the red curtain stands still.
    cue.sing(0., .64, .34, [(0., 1180.), (.64, 430.)], [(0., 0.), (.08, .55), (.55, 1.), (.64, 0.)], .35, 7., (1., .12, .04))
    cue.sweep(0., .70, 1.0, [(0., 2100.), (.62, 520.)], [(0., 0.), (.15, .3), (.58, 1.), (.70, 0.)], .8)
    cue.keep("toad_fall")


def toad_land():
    cue = Take(1.6, 424)
    # Belly first. A blow, a wet slap, and then the fat settles.
    cue.tone(0., .60, 1.25, 104, 33, .05, .002, .17, .45)
    cue.wash(0., .30, 2.6, [(0., 110.)], [(0., 3200.), (.05, 1500.), (.30, 500.)], [(0., 0.), (.004, 1.), (.07, .45), (.30, 0.)])
    for i, at in enumerate((.17, .31, .44)):
        cue.sing(at, .13, .34/(i+1), [(0., 128.), (.13, 82.)], hump(.13, .03), 0., 5., (1., .5, .2))
    rubble(cue, .05, .60, 12, .06)
    cue.keep("toad_land")


def toad_hop():
    cue = Take(.45, 425)
    # A wet hand on stone, and what it has eaten.
    cue.wash(0., .12, 2.0, [(0., 180.)], [(0., 2300.), (.12, 700.)], [(0., 0.), (.004, 1.), (.12, 0.)])
    cue.tone(0., .22, .75, 122, 58, .03, .003, .06, .3)
    cue.keep("toad_hop")


def bat_scream():
    cue = Take(1.15, 431)
    # High, hoarse and a little too long: it lasts as long as the lane takes to light up (night_bat.gd).
    path = [(0., 1500.), (.12, 2500.), (.55, 2250.), (.86, 1450.)]
    loud = [(0., 0.), (.05, 1.), (.55, .85), (.86, 0.)]
    cue.sing(0., .88, .34, path, loud, .85, 31., (1., .55, .30, .14))
    cue.sing(.01, .86, .20, [(t, hz*1.335) for t, hz in path], loud, .85, 27., (1., .4, .2))
    cue.sweep(0., .88, .75, [(0., 3000.), (.15, 5200.), (.86, 3300.)], loud, 1.2, .55, 33.)
    cue.keep("bat_scream")


def bat_dive():
    cue = Take(1.0, 432)
    # Folded wings through the air, right past your ear.
    cue.sweep(0., .85, 1.6, [(0., 900.), (.38, 2300.), (.50, 1500.), (.85, 420.)], [(0., 0.), (.40, 1.), (.52, .6), (.85, 0.)], .8, .30, 26.)
    cue.wash(.15, .55, 1.1, [(0., 90.)], [(0., 400.), (.27, 900.), (.55, 260.)], hump(.55, .28))
    cue.keep("bat_dive")


def bat_flap():
    cue = Take(1.3, 433)
    # Back home over your head: four heavy beats, each a little further away.
    for i, at in enumerate((0., .27, .55, .84)):
        flap(cue, at, .62*.78**i, 140.+18.*i, 1100.-130.*i)
    cue.keep("bat_flap")


def puffer_fill():
    cue = Take(1.65, 441)
    # Three gulps of air into a rubber skin (puffer.gd), and the skin squeaks higher every time.
    for i in range(3):
        at = .44*i
        cue.sweep(at, .34, 1.1+.2*i, [(0., 500.+160.*i), (.34, 1300.+300.*i)], hump(.34, .16), .9)
        cue.sing(at+.05, .26, .30, [(0., 330.+120.*i), (.16, 470.+170.*i), (.26, 420.+160.*i)], hump(.26, .12), .5, 38., (1., .55, .32, .16))
        cue.tone(at, .20, .55, 86.+14.*i, 132.+22.*i, .08, .02, .08, .1)
    cue.keep("puffer_fill")


def puffer_burst():
    cue = Take(1.0, 442)
    # A balloon goes off, and a row of thorns leaves at once.
    cue.tick(0., 1.8, 900, 8000, .0020)
    cue.tone(0., .30, .85, 210, 74, .03, .001, .07, .3)
    for i in range(6):
        at = .010+.016*i+cue.rng.uniform(0., .006)
        cue.sweep(at, .34, .62, [(0., 3900.+300.*i), (.34, 1100.)], [(0., 0.), (.010, 1.), (.10, .4), (.34, 0.)], 1.6)
        cue.strike(at, cue.rng.uniform(900., 1500.), .16, WOOD, .012, .7, .0004, .004)
    cue.keep("puffer_burst")


def puffer_deflate():
    cue = Take(1.65, 443)
    # And now the rest of the air comes out through the wrong hole, while it whizzes around.
    path = [(0., 210.), (.25, 330.), (.50, 230.), (.80, 380.), (1.10, 250.), (1.40, 140.)]
    loud = [(0., 0.), (.03, 1.), (.90, .8), (1.40, 0.)]
    cue.sing(0., 1.42, .42, path, loud, 1.1, 21., (1., .8, .62, .46, .32, .2, .12))
    cue.sweep(0., 1.42, 1.3, [(t, hz*7.) for t, hz in path], loud, .8, .75, 27.)
    cue.keep("puffer_deflate")


def cinder_wind():
    cue = Take(1.35, 451)
    # Three embers light up over its head, one after another (cinder.gd).
    for i in range(3):
        at = .10+.18*i
        cue.sweep(at, .42, .75, [(0., 380.+90.*i), (.42, 1250.+160.*i)], hump(.42, .14), .7)
        cue.tone(at, .20, .34, 120.+22.*i, 78., .03, .006, .06, .2)
    cue.embers(.08, 1.2, 120, .32, .9, 1.2)
    cue.wash(0., 1.25, .7, [(0., 80.)], [(0., 300.), (1., 1300.), (1.25, 600.)], [(0., 0.), (.90, 1.), (1.25, 0.)])
    cue.keep("cinder_wind")


def cinder_lob():
    cue = Take(.85, 452)
    cue.sweep(0., .60, 1.4, [(0., 420.), (.16, 1700.), (.60, 650.)], hump(.60, .13), .8)
    cue.tone(0., .18, .50, 170, 92, .03, .006, .05, .3)
    cue.embers(.02, .70, 70, .55, 1.4)
    cue.keep("cinder_lob")


def cinder_flare():
    cue = Take(.80, 453)
    # It has seen where you are going: a jet of fire, short and close.
    cue.sweep(0., .55, 1.9, [(0., 700.), (.08, 2600.), (.55, 900.)], [(0., 0.), (.03, 1.), (.18, .7), (.55, 0.)], .7, .35, 41.)
    cue.wash(0., .50, 1.6, [(0., 90.)], [(0., 900.), (.5, 300.)], [(0., 0.), (.03, 1.), (.50, 0.)])
    cue.embers(.0, .55, 60, .6, 1.3)
    cue.keep("cinder_flare")


def cinder_burst():
    cue = Take(1.15, 454)
    cue.tone(0., .34, .95, 150, 52, .035, .002, .10, .4)
    cue.sweep(0., .90, 1.9, [(0., 3000.), (.08, 1200.), (.90, 260.)], [(0., 0.), (.004, 1.), (.10, .6), (.90, 0.)], .6)
    for i in range(7):
        cue.strike(.02+.30*cue.rng.random()**1.4, cue.rng.uniform(700., 1900.), .12, SHELL, .012, .6, .0004, .005)
    cue.embers(.04, 1.0, 80, .5, 1.6)
    cue.keep("cinder_burst")


def parry():
    cue = Take(1.4, 455)
    # Sun against ember: a clear ring, and off it goes, back to where it came from.
    cue.tick(0., 1.1, 2000, 9000, .0014)
    cue.strike(0., note("D5"), .62, BELL, .22, .75)
    cue.strike(.045, note("A5"), .46, BELL, .20, .75)
    cue.sweep(.02, .55, 1.2, [(0., 900.), (.34, 2800.), (.55, 1500.)], hump(.55, .20), .8)
    cue.tone(0., .16, .55, 190, 100, .02, .002, .05, .2)
    cue.keep("parry")


if __name__ == "__main__":
    render((kindle, fireball, scorch, blow, bubble, pop, claws, smash, splash, comet, bite,
            toad_fill, toad_leap, toad_fall, toad_land, toad_hop, bat_scream, bat_dive, bat_flap,
            puffer_fill, puffer_burst, puffer_deflate, cinder_wind, cinder_lob, cinder_flare, cinder_burst, parry))
