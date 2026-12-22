"""Synthesize short, original action cues for the glasshouse."""
from math import sin,exp,pi,tau
import wave,random,array
from pathlib import Path
out=Path(__file__).resolve().parent.parent/'Game/art/foley'
out.mkdir(parents=True, exist_ok=True)
rate=44100
rng=random.Random(9955)
def render(name,sec,channels):
    data=[]
    low=0.
    high=0.
    for i in range(round(sec*rate)):
        t=i/rate
        noise=rng.uniform(-1,1)
        low+=.032*(noise-low)
        high+=.17*(noise-high)
        v=0
        for start,duration,base,end,volume,kind in channels:
            u=t-start
            x=u/duration
            if not 0<x<1:
                continue
            phase=tau*u*(base+.5*x*(end-base))
            if kind=='air':
                v+=volume*(high-low)*sin(pi*x)**1.88
            elif kind=='chime':
                v+=volume*(sin(phase)+.32*sin(phase*2.013)+.11*sin(phase*3.1))*exp(-5*x)*min(1,x*85)*(1-x*x)
            elif kind=='drop':
                v+=volume*(sin(phase)+.21*sin(phase*1.98))*exp(-5*x)*min(1,63*x)*(1-x*x)
            else:
                v+=volume*(sin(phase)+.13*sin(2*phase))*sin(pi*x)**1.25
        data.append(v)
    peak=max(abs(s) for s in data)
    with wave.open(str(out/(name+'.wav')),'wb') as f:
        f.setparams((1,2,rate,len(data),'NONE','not compressed'))
        f.writeframes(array.array('h',(int(s/peak*24355) for s in data)).tobytes())
render('warning',.53,[(0,.20,338,565,.29,'sing'),(.004,.23,659,676,.32,'chime'),(.156,.26,475,770,.27,'sing'),(.161,.35,988,979,.36,'chime')])
render('bounce',.25,[(0,.16,220,585,.55,'sing'),(.042,.18,407,792,.16,'sing'),(.0,.21,0,0,.32,'air')])
render('jump',.34,[(0,.31,0,0,.94,'air'),(.0,.15,142,88,.23,'drop'),(.044,.21,280,618,.083,'sing')])
render('rush',.38,[(.0,.37,0,0,.96,'air'),(.0,.33,201,87,.12,'sing')])
render('bump',.25,[(0,.23,151,47,.80,'drop'),(.01,.17,0,0,.84,'air'),(.013,.18,313,107,.28,'sing')])
render('land',.18,[(0,.174,135,58,.73,'drop'),(.0,.166,0,0,.95,'air')])
