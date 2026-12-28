"""Your feet on marble, wood and wet stone, four steps of each. Run with Python 3, no packages needed."""
from studio import WOOD, Take, render


def step(cue, wood=0.):
    vary = cue.rng.uniform
    cue.play("rollover2", 0., 1., .006, .06, -6+vary(-1.2, 1.2), 9000)
    cue.tone(0., .09, .35, 120*vary(.95, 1.05), 62, .012, .003, .018, .3)
    if wood:
        cue.strike(.002, 212*vary(.95, 1.05), wood, WOOD, .010, .4, .0005)
    # The sole rolls off.
    cue.air(.05*vary(.9, 1.2), .05, .25, 1000, 5000, .020)


def marble():
    for i in range(4):
        cue = Take(.45, 50+i)
        step(cue)
        cue.keep("step_marble_%d" % (i+1), near=0., drive=.7)


def wood():
    for i in range(4):
        cue = Take(.45, 60+i)
        step(cue, .30)
        cue.keep("step_wood_%d" % (i+1), near=0., drive=.7)


def soft():
    for i in range(4):
        cue = Take(.45, 90+i)
        # On a thick carpet only the weight is left.
        cue.play("rollover2", 0., .7, .006, .06, -10+cue.rng.uniform(-1.2, 1.2), 1500)
        cue.tone(0., .10, .42, 104*cue.rng.uniform(.95, 1.05), 56, .016, .005, .022, .2)
        cue.air(.03, .07, .30, 400, 1800, .030)
        cue.keep("step_soft_%d" % (i+1), near=0., drive=.7)


def wet():
    for i in range(4):
        cue = Take(.50, 70+i)
        step(cue)
        cue.wash(.02, .14, .32, [(0., 300.)], [(0., 3000.), (.14, 1500.)], [(0., 0.), (.03, 1.), (.14, 0.)])
        cue.drop(.05+.08*cue.rng.random(), cue.rng.uniform(900., 1500.), .05, .006, 1.2)
        cue.keep("step_wet_%d" % (i+1), near=0., drive=.7)


if __name__ == "__main__":
    render((marble, wood, soft, wet))
