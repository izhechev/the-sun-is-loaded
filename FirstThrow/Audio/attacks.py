"""What the monsters do to you, one sound per blow. Run with Python 3, no packages needed."""
from umbra import rubble
from studio import SHELL, Take, hump, render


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


if __name__ == "__main__":
    render((kindle, fireball, scorch, blow, bubble, pop, claws, smash, splash, comet, bite))
