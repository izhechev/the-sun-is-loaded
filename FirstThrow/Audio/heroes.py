"""What the other weapons sound like, and the shelf where you choose who you are. Run with Python 3, no packages needed."""
from studio import BARS, BELL, GLASS, IRON, PLATE, WOOD, Take, hump, note, render


def moon():
    """A thin, cold whistle that goes around you once."""
    cue = Take(1.3, 601)
    cue.sweep(0., 1.05, .75, [(0., 700.), (.30, 2300.), (.62, 1500.), (1.05, 500.)], [(0., 0.), (.05, 1.), (.32, .75), (.65, .8), (1.05, 0.)], 2.4, .30, 11.)
    cue.sing(0., .95, .055, [(0., 523.), (.45, 784.), (.95, 587.)], hump(.95, .35), .25, 9.)
    for i, name in enumerate(("D5", "A5", "E6")):
        cue.strike(.02+.05*i, note(name), .10, GLASS, .16, .30, .002)
    cue.keep("moon_out", near=.6)


def bell():
    """A herdsman's bell: it leaves the hand with a grunt, rings where it lands, and the mountain answers."""
    cue = Take(.8, 611)
    cue.sweep(0., .52, .75, [(0., 260.), (.30, 820.), (.52, 340.)], hump(.52, .18), 1.1)
    cue.strike(.02, 311., .16, PLATE, .10, .25, .002, .006)
    cue.tone(0., .16, .26, 150, 96, .03, .006, .05, .3)
    cue.keep("bell_out")
    cue = Take(2.4, 612)
    # Two sheets of iron that don't quite agree, and the clapper on the inside.
    cue.tick(0., .9, 900, 6500, .0016)
    cue.tone(0., .30, .75, 128, 62, .050, .002, .10, .4)
    cue.strike(0., 392., .60, IRON, .46, .42, .0006, .0045)
    cue.strike(.004, 466.2, .34, PLATE, .52, .36, .0008, .006)
    cue.strike(.075, 392., .20, IRON, .22, .35, .0006, .005)
    cue.keep("bell_ring", 1.1, .14)
    cue = Take(2.6, 613)
    # Softer, lower and a little late, from the other side of the valley.
    cue.strike(.02, 392., .26, BELL, .60, .10, .030, .004)
    cue.strike(.03, 294., .22, BELL, .55, .08, .040, .004)
    cue.sweep(0., .55, .42, [(0., 1500.), (.55, 420.)], hump(.55, .10), 1.6)
    cue.tone(0., .28, .34, 96, 58, .06, .02, .10, .3)
    cue.keep("bell_echo", 1.9, .34)


def corn():
    """A handful leaves the box: one hollow thump, and a shower of small pops right behind it."""
    cue = Take(.9, 621)
    cue.tone(0., .22, .95, 190, 62, .034, .0012, .055, .5)
    cue.air(0., .05, 1.1, 500, 5200, .010)
    cue.strike(.002, 236., .42, WOOD, .030, .5, .0006)
    for i in range(9):
        at = .012+.018*i+.010*cue.rng.random()
        hz = 620.*(1.+.55*cue.rng.random())
        cue.tone(at, .05, .30-.02*i, hz, hz*1.9, .010, .001, .016)
        cue.tick(at, .22, 1600, 8000, .0009)
    cue.keep("corn_shot")


def mic():
    """A soft kick, a clap, and a voice made of brass and breath."""
    cue = Take(.5, 631)
    cue.tone(0., .30, 1., 148, 47, .034, .0014, .085, .35)
    cue.tick(0., .30, 900, 5200, .0011)
    cue.keep("mic_beat", near=.3)
    cue = Take(.45, 632)
    for at, k in ((0., .55), (.011, .7), (.024, 1.)):
        cue.air(at, .09 if k == 1. else .012, .85*k, 900, 6200, .026 if k == 1. else .005)
    cue.strike(.024, 1050., .08, WOOD, .012, .5)
    cue.keep("mic_clap", near=.4)
    cue = Take(.5, 633)
    # Off the beat: only a word, half swallowed.
    cue.sing(0., .16, .34, [(0., 311.), (.05, 330.), (.16, 294.)], hump(.16, .03), 0., 5., (1., .55, .34, .18))
    cue.air(0., .05, .22, 1800, 7000, .012)
    cue.keep("mic_note")
    cue = Take(1.1, 634)
    # On the beat: the whole room hears it.
    chord = (("D4", .34), ("A4", .24), ("D5", .20), ("F#5", .12))
    for name, k in chord:
        hz = note(name)
        cue.sing(0., .34, k, [(0., hz*.94), (.035, hz), (.34, hz*.995)], [(0., 0.), (.012, 1.), (.12, .72), (.34, 0.)], .12, 6.5, (1., .62, .42, .26, .16))
    cue.tone(0., .18, .50, 146.8, 73.4, .04, .002, .06, .4)
    cue.air(0., .06, .34, 2200, 9000, .014)
    cue.strike(.004, note("D6"), .10, BELL, .20, .4)
    cue.keep("mic_loud", .7, .12)


def yoyo():
    """String, wood and a little motor that never tires."""
    cue = Take(.55, 641)
    cue.sweep(0., .30, .70, [(0., 480.), (.20, 1700.), (.30, 1100.)], hump(.30, .06), 1.8, .35, 42.)
    cue.play("tick_001", 0., .5, 0., .04, -4, 6000)
    cue.tone(.0, .12, .20, 210, 330, .03, .004, .04, .3)
    cue.keep("yoyo_out")
    cue = Take(.35, 642)
    cue.sweep(0., .24, .85, [(0., 900.), (.12, 1250.), (.24, 900.)], hump(.24, .12), 3.2, .7, 58.)
    cue.sing(0., .24, .10, [(0., 233.), (.12, 247.), (.24, 233.)], hump(.24, .10), 0., 5., (1., .5, .4, .2))
    cue.keep("yoyo_spin", near=.4)
    cue = Take(.6, 643)
    cue.sweep(0., .30, .65, [(0., 1500.), (.30, 420.)], hump(.30, .05), 1.6, .3, 36.)
    cue.play("tick_001", .30, .8, 0., .04, -7, 5000)
    cue.strike(.30, 262., .26, WOOD, .030, .3, .001)
    cue.keep("yoyo_home")


def shelf():
    """Who are you today? A small hop for each, and a little march when you have decided."""
    cue = Take(.6, 651)
    cue.tone(0., .13, .42, 262, 415, .05, .004, .05, .25)
    cue.strike(.012, note("A5"), .09, BARS, .10, .25, .002)
    cue.play("click4", 0., .7, 0., .07, -2, 6000)
    cue.keep("choose", near=.3)
    cue = Take(2.0, 652)
    for i, (name, at) in enumerate((("D4", 0.), ("F#4", .11), ("A4", .22), ("D5", .33), ("F#5", .33), ("A5", .33))):
        cue.strike(at, note(name), .30-.025*i, BARS, .26, .32, .002)
        cue.strike(at, note(name)*.5, .10, BELL, .30, .16, .004)
    for at, k in ((0., .6), (.11, .4), (.22, .5), (.33, 1.)):
        cue.tone(at, .20, .55*k, 130, 58, .034, .002, .06, .4)
    cue.sweep(.30, .60, .40, [(0., 900.), (.6, 3800.)], hump(.6, .12), 1.2)
    cue.keep("begin", .8, .14)


def honour():
    """You have done something. A short one, and a long one for when somebody joins you."""
    cue = Take(2.2, 661)
    for i, (name, at) in enumerate((("A4", 0.), ("D5", .09), ("F#5", .18), ("A5", .30))):
        cue.strike(at, note(name), .26-.02*i, BELL, .42, .30, .002)
        cue.strike(at, note(name)*2., .06, GLASS, .22, .35, .002)
    cue.pad(.28, 1.5, ("D4", "A4", "D5", "F#5"), .10, .10)
    cue.keep("honour", 1.0, .16)
    cue = Take(3.4, 662)
    # A door bolt, and then they come out into the light.
    cue.play("switch31", 0., 1., .134, .20, -7, 5000, 90)
    cue.strike(.02, 196., .34, PLATE, .22, .35, .001, .004)
    for i, (name, at) in enumerate((("D4", .28), ("A4", .38), ("D5", .48), ("F#5", .58), ("A5", .74), ("D6", .74))):
        cue.strike(at, note(name), .26-.02*i, BELL, .50, .32, .002)
        cue.strike(at, note(name)*.5, .10, BARS, .30, .25, .003)
    for at, k in ((.28, .5), (.48, .5), (.74, 1.)):
        cue.tone(at, .24, .50*k, 126, 55, .036, .002, .07, .4)
    cue.pad(.72, 2.3, ("D3", "A3", "D4", "F#4", "A4"), .15, .12)
    cue.sweep(.60, .80, .30, [(0., 700.), (.8, 4200.)], hump(.8, .18), 1.1)
    cue.keep("unlock", 1.2, .18)


if __name__ == "__main__":
    render((moon, bell, corn, mic, yoyo, shelf, honour))
