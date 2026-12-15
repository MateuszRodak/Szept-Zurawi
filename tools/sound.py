import math,random,wave,array,pathlib
out=pathlib.Path('game/sound')
out.mkdir(exist_ok=True)
random.seed(31)
def compose(name,duration,notes,noise=0):
    rate=22050
    result=[0.]*(int(rate*duration))
    for start,hz,length,gain in notes:
        low=0
        for i in range(int(length*rate)):
            t=i/rate
            low=.88*low+.12*random.uniform(-1,1)
            phase=math.tau*t*hz
            sample=(math.sin(phase)+.28*math.sin(2.003*phase)+.18*math.sin(3*phase))*(1-noise)+low*noise*3
            result[(int(rate*start)+i)%len(result)]+=sample*gain*min(1,t*120)*(1-t/length)**3
    with wave.open(str(out/(name+'.wav')),'wb') as w:
        w.setparams((1,2,rate,0,'NONE','NONE'))
        w.writeframes(array.array('h',[int(max(-1,min(1,x))*30000) for x in result]).tobytes())
for name,base in [('dusk',146.83),('trail',164.81)]:
    score=[]
    for i,n in enumerate([0,7,12,15,19,15,12,7, -5,2,10,14,17,14,10,7, -9,3,7,12,15,19,22,19, -2,5,10,14,17,10,7,5]):
        score.append((i*.6,base*2**(n/12),3,.19))
        if i%8==0:score.append((i*.6,base*.5*2**(n/12),7,.26))
    compose(name,19.2,score)
for name,hz,length,noise in [('bell',880,.34,0),('slash',140,.34,.92),('hit',83,.26,.49),('foot',62,.13,.85),('growl',66,.6,.35),('wind',50,5,1)]:
    compose(name,length,[(0,hz,length,.42)],noise)
compose('reward',1.8,[(i*.11,h,1,.32) for i,h in enumerate([440,660,880,1320])])
compose('fire',4,[(random.random()*4,82,.08,.28) for i in range(90)],.91)
compose('birds',11,[(i,random.choice([1400,1750,2150]),.24,.3) for i in [1,1.13,1.45,3.8,4,8.9,9.1]],.03)
