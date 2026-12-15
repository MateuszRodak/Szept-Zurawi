"""Original impact sounds generated from damped resonances and surface noise."""
import wave,math,random,array
rng=random.Random(741)
for name,modes,decay in [('ore',[232,712,1741,2397,3141],6),('timber',[117,191,365,820],21),('splash',[458,685,847],13)]:
    samples=array.array('h');low=0
    for j in range(19845):
        t=j/22050
        noise=rng.uniform(-1,1);low+=.16*(noise-low)
        if name=='splash':
            v=low*math.exp(-t*6)*1.5
            for n in range(9):
                x=t-n*.029
                if x>0:v+=.115*math.sin(6.283*x*(modes[n%3]+820*x))*math.exp(-48*x)
        else:
            v=(noise*.25+low)*math.exp(-t*45)
            for n,hz in enumerate(modes):
                v+=math.sin(6.283*t*hz)*math.exp(-t*(decay+n*2))*.21
        samples.append(int(29500*math.tanh(v)*min(1,t*1200)))
    with wave.open('game/sound/'+name+'.wav','wb') as out:
        out.setparams((1,2,22050,0,'NONE',''));out.writeframes(samples.tobytes())
