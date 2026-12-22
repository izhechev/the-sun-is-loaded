"""Rebuild just the two death sounds. Run with Python 3, no packages needed."""
from array import array
from math import exp, pi, sin, tanh, tau
from pathlib import Path
from random import Random
import sys
import wave

RATE = 44100
OUT = Path(__file__).resolve().parents[1] / "Game/art/foley"


class Cue:
    def __init__(self, length, seed):
        self.mix = [0.] * round(length * RATE)
        self.rng = Random(seed)

    def tone(self, at, duration, level, start, end, glide, attack, decay, color=0.):
        # Integrate an exponential pitch bend so the waveform stays continuous.
        offset = round(at * RATE)
        for i in range(round(duration * RATE)):
            t = i / RATE
            phase = tau * (end*t + (start-end)*glide*(1.-exp(-t/glide)))
            shape = min(t / attack, 1.) * exp(-t / decay) * (1.-(t / duration)**3)
            wavelet = sin(phase) + color*(sin(2.*phase) + .36*sin(3.*phase))
            self.mix[offset+i] += level * shape * wavelet

    def air(self, at, duration, level, low, high, decay):
        # Two low-pass filters leave a soft band of noise between their cutoffs.
        slow = fast = 0.
        a = 1. - exp(-tau * low / RATE)
        b = 1. - exp(-tau * high / RATE)
        offset = round(at * RATE)
        for i in range(round(duration * RATE)):
            t = i / RATE
            noise = self.rng.uniform(-1., 1.)
            slow += a * (noise - slow)
            fast += b * (noise - fast)
            self.mix[offset+i] += level * (fast - slow) * sin(pi*t/duration) * exp(-t/decay)

    def save(self, name):
        # A few short reflections tie the layers together. Leave the end silent.
        dry = self.mix.copy()
        for delay, gain in ((.013, .12), (.029, -.082), (.047, .062), (.073, .034)):
            n = round(delay * RATE)
            for i in range(n, len(dry)):
                self.mix[i] += dry[i-n] * gain
        shaped = [tanh(1.34*x) for x in self.mix]
        scale = 24355 / max(map(abs, shaped))
        samples = array("h", (round(scale*x) for x in shaped))
        if sys.byteorder != "little":
            samples.byteswap()
        with wave.open(str(OUT / (name + ".wav")), "wb") as stream:
            stream.setparams((1, 2, RATE, len(samples), "NONE", "not compressed"))
            stream.writeframes(samples.tobytes())


def jelly():
    cue = Cue(1.035, 231)
    # Squeak above the last hit, fold, then swell back up.
    cue.tone(.055, .20, .23, 445, 874, .035, .064, .14, .23)
    cue.tone(.143, .34, .29, 845, 173, .115, .072, .22, .18)
    cue.tone(.302, .19, .23, 274, 114, .064, .026, .094, .21)
    cue.tone(.434, .157, .18, 118, 760, .14, .058, .29, .30)
    cue.air(.428, .153, .25, 980, 3560, .46)
    # The first drops appear at 45 percent of the 1.25 second animation.
    cue.air(.565, .049, 1.23, 660, 7600, .031)
    cue.tone(.574, .19, .62, 176, 502, .030, .004, .056, .28)
    cue.tone(.577, .18, .56, 233, 76, .016, .003, .064, .21)
    cue.tone(.579, .074, .30, 1510, 560, .012, .002, .025)
    cue.air(.582, .19, .64, 1810, 6800, .074)
    # Small beads of different sizes.
    for at, pitch, gain in ((.622, 701, .22), (.659, 1514, .13), (.691, 982, .20),
                            (.762, 582, .162), (.833, 1286, .11), (.856, 1742, .055)):
        cue.tone(at, .103, gain, .51*pitch, pitch, .014, .004, .027, .11)
        cue.air(at, .033, gain, 1000, 5800, .025)
    for _ in range(17):
        at = cue.rng.uniform(.583, .825)
        pitch = cue.rng.uniform(1250., 3320.)
        cue.tone(at, .038, .054, pitch*.60, pitch, .006, .002, .009)
    cue.save("jelly_death")


def player():
    cue = Cue(1.126, 547)
    # The sun fades as the hand opens.
    cue.tone(.018, .58, .32, 349, 294, .055, .022, .18, .13)
    cue.tone(.024, .42, .118, 887, 880, .056, .018, .14)
    cue.tone(.131, .75, .38, 288, 135, .160, .041, .32, .18)
    cue.tone(.145, .68, .135, 431, 202, .151, .061, .30)
    cue.air(.066, .61, .44, 166, 1570, .435)
    # Short contacts and inharmonic plate resonances, followed by a low thud.
    for at, pitch, gain in ((.146, 1174, .148), (.179, 883, .08),
                            (.506, 442, .242), (.525, 692, .125), (.617, 784, .081)):
        cue.air(at, .032, gain*4.4, 615, 8500, .016)
        for ratio, level, ring in ((1., 1., .135), (1.71, .52, .087),
                                   (2.84, .43, .071), (4.51, .38, .048), (6.11, .22, .028)):
            freq = ratio*pitch
            cue.tone(at, .46, gain*level, freq*1.013, freq, .011, .0018, ring)
    cue.tone(.498, .53, .81, 175, 68, .021, .004, .12, .29)
    cue.tone(.507, .42, .27, 216, 112, .039, .006, .095, .14)
    cue.air(.481, .12, 1.76, 182, 2530, .047)
    cue.tone(.512, .53, .114, 1253, 1172, .015, .0014, .19)
    cue.tone(.531, .48, .182, 155, 146, .03, .04, .20)
    cue.save("player_death")


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    jelly()
    player()
