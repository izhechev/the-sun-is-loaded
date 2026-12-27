"""What the sounds of things are made with: struck metal, glass and wood, air, fire, water, a warm chord,
a few recordings and a room to put it all in. No packages needed.

Everything musical is in D major, the key of the morning after the boss."""
from array import array
from math import cos, exp, log, pi, sin, tanh, tau
from pathlib import Path
import sys
import wave

from deaths import OUT, RATE, Cue
from umbra import bend

TAPE = Path(__file__).resolve().parent / "kenney"

# How the parts of a thing ring together: (pitch against the lowest, loudness, how long).
BELL = ((1., 1., 1.), (2., .20, .72), (3.01, .12, .46), (4.07, .09, .30), (5.43, .045, .20))
BARS = ((1., 1., 1.), (3.98, .20, .30), (9.9, .05, .10))
PLATE = ((1., 1., 1.), (1.73, .66, .66), (2.33, .52, .50), (3.91, .36, .32), (4.11, .32, .30), (6.30, .20, .19), (6.71, .16, .17))
GLASS = ((1., 1., 1.), (2.30, .46, .62), (4.17, .27, .42), (6.51, .13, .27), (9.30, .06, .19))
IRON = ((1., 1., 1.), (1.51, .74, .92), (2.04, .60, .80), (2.72, .52, .62), (3.61, .40, .50), (4.93, .28, .36), (6.44, .18, .26))
WOOD = ((1., 1., 1.), (1.58, .78, .80), (2.42, .55, .60), (3.43, .34, .45), (5.10, .17, .30))
SHELL = ((1., 1., 1.), (1.37, .80, .85), (2.21, .72, .62), (3.09, .50, .48), (4.38, .34, .36), (6.02, .20, .25))


def note(name):
    """'F#5' to Hz."""
    step = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}[name[0]]
    step += name.count("#")-name.count("b")
    return 440.*2.**(step/12.+int(name[-1])-4)


def hump(length, top):
    """Up and down again without a corner. Air that starts any harder sounds like a slap."""
    points = []
    for i in range(13):
        t = length*i/12.
        side = t/top if t < top else (length-t)/(length-top)
        points.append((t, sin(pi*.5*side)**2))
    return points


class Take(Cue):
    def ring(self, at, hz, level, last, attack=.0005):
        """One part of something struck. It falls to a third every `last` seconds."""
        if hz > RATE*.46:
            return
        start = round(at*RATE)
        count = min(len(self.mix)-start, round(last*7.2*RATE))
        fade = exp(-1./(last*RATE))
        a = 2.*fade*cos(tau*hz/RATE)
        b = -fade*fade
        now, old = 0., -sin(tau*hz/RATE)/fade*level
        rise = max(1, round(attack*RATE))
        mix = self.mix
        for i in range(start, start+min(rise, count)):
            now, old = a*now+b*old, now
            mix[i] += old*(.5-.5*cos(pi*(i-start)/rise))
        for i in range(start+rise, start+count):
            now, old = a*now+b*old, now
            mix[i] += old

    def strike(self, at, hz, level, body, last, hard=.5, attack=.0005, pair=.0012):
        """Hit something. A hard blow wakes the high parts, a soft one leaves them asleep."""
        ceiling = 900.*(16.**hard)
        for ratio, gain, length in body:
            high = ratio*hz
            gain *= level/(1.+(high/ceiling)**2)
            # Two nearly equal pitches per part, as in anything that is not perfectly round.
            off = pair*self.rng.uniform(.6, 1.4)
            self.ring(at, high*(1.-off), gain*.56, last*length, attack)
            self.ring(at, high*(1.+off), gain*.44, last*length*.94, attack)

    def tick(self, at, level, low=1500, high=9000, last=.0016):
        """The very first moment of a contact."""
        self.air(at, last*6., level*3.2, low, high, last*2.)

    def embers(self, start, end, count, level, thin=1.6, grow=.45):
        """Fire spits: very short bursts of noise, many small and few big. A tone never sounds like one.
        `thin` above 1 puts more of them at the beginning, `grow` is how loud the last ones are against the first.
        About 150 a second is a real fire."""
        rng = self.rng
        for _ in range(count):
            when = rng.random()**thin
            at = round((start+(end-start)*when)*RATE)
            size = level*(1.+(grow-1.)*when)*(.12+.88*rng.random()**3)
            length = rng.uniform(.0006, .0035)*RATE
            dull = rng.uniform(.15, .7)
            slow = 0.
            for i in range(min(len(self.mix)-at, int(length*5.))):
                x = rng.uniform(-1., 1.)
                slow += dull*(x-slow)
                self.mix[at+i] += size*(x-slow)*exp(-i/length)

    def sweep(self, at, duration, level, centre, loud, q=.7, flutter=0., pace=24.):
        """Something passes through the air: noise through one opening that moves."""
        start = round(at*RATE)
        low = band = 0.
        for i in range(min(len(self.mix)-start, round(duration*RATE))):
            t = i/RATE
            f = 2.*sin(pi*min(.22, bend(centre, t)/RATE))
            low += f*band
            band += f*(self.rng.uniform(-1., 1.)-low-band/q)
            gain = level*bend(loud, t)
            if flutter:
                gain *= 1.-flutter*(.5+.5*sin(tau*pace*t+3.*sin(tau*5.3*t)))
            self.mix[start+i] += gain*band

    def wash(self, at, duration, level, low, high, loud):
        """Water, wind and rumble: noise with soft edges between `low` and `high` Hz."""
        start = round(at*RATE)
        one = two = base = 0.
        for i in range(min(len(self.mix)-start, round(duration*RATE))):
            t = i/RATE
            a = 1.-exp(-tau*bend(high, t)/RATE)
            one += a*(self.rng.uniform(-1., 1.)-one)
            two += a*(one-two)
            base += (1.-exp(-tau*bend(low, t)/RATE))*(two-base)
            self.mix[start+i] += level*bend(loud, t)*(two-base)

    def sing(self, at, duration, level, pitch, loud, shake=0., pace=5., color=(1., .24, .08)):
        """A tone that follows a pitch curve and a loudness curve. `shake` is its vibrato in semitones."""
        start = round(at*RATE)
        phase = 0.
        for i in range(min(len(self.mix)-start, round(duration*RATE))):
            t = i/RATE
            hz = bend(pitch, t)
            if shake:
                hz *= 2.**(shake*sin(tau*pace*t)/12.)
            phase += tau*hz/RATE
            wavelet = 0.
            for n, gain in enumerate(color):
                wavelet += gain*sin((n+1)*phase)
            self.mix[start+i] += level*bend(loud, t)*wavelet

    def drop(self, at, hz, level, last=.045, rise=.55):
        """A drop falls into water: a bubble closes and its pitch runs up."""
        self.tone(at, last*6., level, hz, hz*(1.+rise), last*1.6, .0016, last)
        self.tick(at, level*.35, 2200, 9000, .0009)

    def pad(self, at, length, names, level, attack, voices=3, tones=7, warm=1.35, let_go=None, lean=.22):
        """A held, warm chord. Its high parts come in later and leave earlier than its low ones.
        `lean` makes each note a little softer than the one before it, or louder below zero."""
        start = round(at*RATE)
        count = min(len(self.mix)-start, round(length*RATE))
        block = 64
        let_go = let_go or length-attack
        shape = []
        for i in range(count//block+2):
            t = i*block/RATE
            up = min(1., t/attack)
            down = max(0., min(1., (length-t)/let_go))
            shape.append(max(1e-5, (up*up*(3.-2.*up))*down**1.7))
        mix = self.mix
        for j, name in enumerate(names):
            hz = note(name) if isinstance(name, str) else name
            for v in range(voices):
                drift = 1.+.0021*(v-(voices-1)/2.)+self.rng.uniform(-.0004, .0004)
                for n in range(1, tones+1):
                    if n*hz > 9000.:
                        break
                    w = tau*n*hz*drift/RATE
                    a = 2.*cos(w)
                    start_at = self.rng.uniform(0., tau)
                    now, old = sin(start_at), sin(start_at-w)
                    gain = level/(voices*n**warm)*(1.+abs(lean)*j)**(-1. if lean > 0. else 1.)
                    curve = [gain*s**(.72+.30*n) for s in shape]
                    i = 0
                    for k in range(count//block+1):
                        g = curve[k]
                        slope = (curve[k+1]-g)/block
                        for i in range(start+k*block, min(start+count, start+(k+1)*block)):
                            now, old = a*now-old, now
                            mix[i] += old*g
                            g += slope

    def play(self, name, at, level, offset=0., length=9., semis=0., top=0., bottom=0., fade=.012):
        """Lay in one of Kenney's recordings, moved by `semis` semitones, without what is above `top` and below `bottom` Hz."""
        with wave.open(str(TAPE/(name+".wav")), "rb") as stream:
            rate, channels, width = stream.getframerate(), stream.getnchannels(), stream.getsampwidth()
            assert width == 2
            raw = array("h", stream.readframes(stream.getnframes()))
        if sys.byteorder != "little":
            raw.byteswap()
        tape = [sum(raw[i:i+channels])/channels/32768. for i in range(0, len(raw), channels)]
        step = 2.**(semis/12.)*rate/RATE
        start = round(at*RATE)
        count = min(len(self.mix)-start, round(length*RATE), int((len(tape)-2-offset*rate)/step))
        a = 1.-exp(-tau*top/RATE) if top else 1.
        b = 1.-exp(-tau*bottom/RATE) if bottom else 0.
        one = two = base = 0.
        ends = max(1, round(fade*RATE))
        for i in range(count):
            x = offset*rate+i*step
            k = int(x)
            value = tape[k]+(tape[k+1]-tape[k])*(x-k)
            base += b*(value-base)
            one += a*(value-base-one)
            two += a*(one-two)
            self.mix[start+i] += level*two*min(1., i/8., (count-i)/ends)

    def hall(self, decay, damp=.45, size=1., bottom=170.):
        """Eight echoes that feed each other, heard by a left and a right ear. Deep notes stay out, they turn to mud."""
        spans = [round(RATE*size*s) for s in (.0297, .0353, .0411, .0437, .0529, .0593, .0671, .0743)]
        lines = [[0.]*n for n in spans]
        hold = [10.**(-3.*n/RATE/decay) for n in spans]
        soft = [0.]*8
        spot = [0]*8
        left, right = [], []
        thin = 1.-exp(-tau*bottom/RATE)
        one = two = 0.
        for x in self.mix:
            one += thin*(x-one)
            x -= one
            two += thin*(x-two)
            x -= two
            total = 0.
            out = []
            for k in range(8):
                value = lines[k][spot[k]]
                soft[k] += damp*(value-soft[k])
                out.append(soft[k])
                total += soft[k]
            total *= .25
            for k in range(8):
                lines[k][spot[k]] = x+hold[k]*(out[k]-total)
                spot[k] = (spot[k]+1) % spans[k]
            left.append(out[0]-out[1]+out[2]-out[3]+out[4]-out[5]+out[6]-out[7])
            right.append(out[0]+out[1]-out[2]-out[3]+out[4]+out[5]-out[6]-out[7])
        return left, right

    def keep(self, name, room=0., wet=.16, damp=.45, size=1., drive=1.34, near=1., loud=1., low_cut=28., end=.04):
        """Write the file. The short echoes are the ones every sound in the game has; steps and clicks go without (`near=0`). `room` adds a hall in stereo:
        good for anything that rings, but it turns air, fire and water into gunshots."""
        dry = self.mix.copy()
        for delay, gain in ((.013, .12), (.029, -.082), (.047, .062), (.073, .034)):
            n = round(delay*RATE)
            for i in range(n, len(dry) if near else 0):
                self.mix[i] += dry[i-n]*gain*near
        ears = [self.mix]
        if room:
            ears = [[m+wet*w for m, w in zip(self.mix, side)] for side in self.hall(room, damp, size)]
        # Nothing below hearing, and nothing that leans to one side.
        a = 1.-exp(-tau*low_cut/RATE)
        done = []
        for ear in ears:
            base = 0.
            out = []
            for x in ear:
                base += a*(x-base)
                out.append(x-base)
            done.append(out)
        top = max(max(map(abs, ear)) for ear in done)
        done = [[tanh(drive*x/top) for x in ear] for ear in done]
        top = max(max(map(abs, ear)) for ear in done)
        # Stop when it can no longer be heard.
        count = len(done[0])
        while count > 1 and all(abs(ear[count-1]) < top*.0012 for ear in done):
            count -= 1
        fade = min(count, round(end*RATE))
        samples = array("h")
        for i in range(count):
            k = min(1., (count-i)/fade)
            for ear in done:
                samples.append(round(24355.*loud/top*ear[i]*k))
        if sys.byteorder != "little":
            samples.byteswap()
        OUT.mkdir(parents=True, exist_ok=True)
        with wave.open(str(OUT/(name+".wav")), "wb") as stream:
            stream.setparams((len(done), 2, RATE, count, "NONE", "not compressed"))
            stream.writeframes(samples.tobytes())


def render(sounds):
    """`python3 finds.py` makes all of a script's sounds, `python3 finds.py coins chest` only those."""
    names = sys.argv[1:]
    for make in sounds:
        if not names or make.__name__ in names:
            make()
