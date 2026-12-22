"""Run with Python 3 to render only the two nonfatal hit sounds."""
from deaths import Cue


def jelly():
    gel = Cue(.284, 463)
    # A wet slap compresses into a low wobble, then springs back up.
    gel.air(0., .045, 1.65, 540, 8500, .016)
    gel.tone(.001, .117, .67, 750, 136, .011, .002, .037, .29)
    gel.tone(.003, .127, .51, 228, 90, .023, .004, .041, .20)
    gel.tone(.026, .146, .47, 218, 685, .048, .012, .054, .16)
    gel.tone(.067, .071, .17, 570, 1395, .012, .004, .020)
    gel.air(.014, .094, .42, 1050, 6200, .051)
    gel.save("jelly_hit")


def player():
    armor = Cue(.315, 86)
    # A blunt impact and a short rattle from the metal plates.
    armor.tone(0., .222, .94, 250, 81, .016, .003, .069, .33)
    armor.tone(.006, .154, .39, 360, 157, .025, .004, .051, .19)
    armor.air(0., .054, 2.45, 205, 7400, .020)
    armor.air(.004, .145, 1.23, 140, 2170, .068)
    for at, pitch, strength in ((.002, 518, .25), (.019, 814, .15), (.059, 674, .083)):
        armor.air(at, .022, strength*5, 930, 9200, .012)
        for ratio, level in ((1., 1.), (1.73, .58), (2.91, .42), (5.18, .28)):
            hz = pitch*ratio
            armor.tone(at, .179, strength*level, hz*1.04, hz, .008, .001, .059/ratio)
    armor.save("player_hit")


if __name__ == "__main__":
    jelly()
    player()
