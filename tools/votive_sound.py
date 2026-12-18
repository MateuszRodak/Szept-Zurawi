"""Small mono cues: bronze strike and the vault's ascending glass harmonics."""
from pathlib import Path
import math, wave, array

for bell in (True,False):
    rate=24000
    notes=[(0,193),(0.37,193.5)] if bell else [(0,392),(.67,587.33),(1.54,783.99),(2.3,987.77)]
    partials=[(1,1),(2,.63),(2.71,.42),(4.07,.27),(5.42,.16)] if bell else [(1,1),(2.01,.22),(3.96,.07)]
    samples=array.array('h')
    for i in range(6*rate):
        v=0
        for start,f in notes:
            t=i/rate-start
            if t<0: continue
            env=min(1,(6-i/rate)*2,t*(230 if bell else 5))
            for ratio,g in partials:
                v+=env*g*math.sin(math.tau*f*ratio*t)*math.exp(-t*(.73+.25*ratio))
        samples.append(int(27500*math.tanh(.55*v)))
    with wave.open(str(Path(__file__).resolve().parents[1]/'game/sound'/('return.wav' if bell else 'choir.wav')),'wb') as out:
        out.setparams((1,2,rate,0,'NONE','NONE'))
        out.writeframes(samples.tobytes())
