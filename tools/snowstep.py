"""Granular crust fracture over a low, damped footfall."""
import random, math, wave, array
from pathlib import Path
random.seed(628)
data=array.array('h')
low=crack=prev=0
for i in range(17640):
    t=i/44100
    n=random.uniform(-1,1)
    low+=.054*(n-low)
    crack=.965*crack+(random.random()**280)
    v=(.48*math.sin(460*t-230*t*t)*math.exp(-32*t)+low*1.7*math.exp(-12*t)+(n-prev)*crack*.38*math.exp(-8*t))
    prev=n
    data.append(int(max(-1,min(1,v*min(t*250,1)))*30000))
with wave.open(str(Path(__file__).resolve().parents[1]/'game/sound/snowstep.wav'),'wb') as f:
    f.setparams((1,2,44100,0,'NONE','NONE'))
    f.writeframes(data.tobytes())
