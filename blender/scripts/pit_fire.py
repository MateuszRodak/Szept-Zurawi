"""Portable iron fire baskets, riveted shoring and loading stages for the hot mine."""
from pathlib import Path
exec((Path(__file__).parent/'galleries.py').read_text().split('\nstart()')[0])
iron='403739'
rust='935033'
oak='75422a'
pine='ac7142'

def band(z,r,h,c):
    loft((0,0,z),[(0,r,r),(h,r,r)],c,12)

def coals(r,z):
    for i in range(24):
        a=i*2.4
        d=r*(i/24)**.5
        w=.23*r
        lump=loft((d*cos(a),d*sin(a),z+.21*(r-d)),[(0,w,w),(w*.6,w*.91,w*.88),(w,w*.45,w*.6)],
                  ['ff8831','ff4010','4a2d2b','ffcd55'][i%4],5,.22)
        if i%4!=2:
            m=lump.data.materials[0]
            m.use_nodes=True
            node=m.node_tree.nodes.get('Principled BSDF')
            node.inputs['Emission Color'].default_value=m.diffuse_color
            node.inputs['Emission Strength'].default_value=2.3

start()
for i in range(10):
    a=2*pi*i/10
    beam((.21*cos(a),.21*sin(a),-.08),(.44*cos(a),.44*sin(a),1.08),.054,.057,iron)
for z,r,c in [(.12,.29,iron),(.4,.36,rust),(.97,.465,iron)]:
    band(z,r,.076,c)
loft((0,0,.47),[(0,.31,.31),(.49,.413,.413)],'782c19',10)
coals(.355,1.04)
export('CinderBasket')
start()
loft((0,0,0),[(-.21,.36,.35),(.22,.31,.29),(.34,.16,.17)],'56464a',8,.09)
band(.27,.115,1.47,oak)
for z in [.35,.51,1.39,1.52]: band(z,.14,.08,iron)
loft((0,0,1.61),[(0,.14,.14),(.32,.23,.23)],rust,10)
for z in [1.71,1.85]: band(z,.234,.056,iron)
coals(.2,1.93)
export('PitchStake')
start()
for i in range(11):
    a=i*2*pi/11
    o=box((.65*cos(a),.65*sin(a),.13),(.36,.34,random.uniform(.32,.45)),['554444','655551','483b40'][i%3])
    o.rotation_euler.z=a
band(.04,.59,.19,iron)
coals(.52,.245)
for j in range(3):
    a=j*pi/1.5
    beam((.87*cos(a),.87*sin(a),0),(-.13*cos(a),-.13*sin(a),1.83),.065,.07,iron)
band(1.59,.094,.1,rust)
band(1.14,.021,.5,iron)
loft((0,0,.68),[(0,.22,.22),(.19,.35,.35),(.4,.27,.27),(.46,.29,.29)],iron,12)
band(1.09,.31,.043,rust)
export('ShiftHearth')
start()
for side in [-1,1]:
    x=2.42*side
    box((x,0,1.69),(.36,.36,4.76),oak)
    for h in [.15,.52,3.54,3.85]:
        box((x,0,h),(.396,.4,.12),iron)
        for k in [-1,1]: box((x,k*.205,h),(.086,.048,.065),rust)
    beam((x,0,2.38),(side*1.14,0,4.02),.23,.25,pine)
    for j in range(4):
        box((x,.035,3.98+j*.38),(.56 if j%2 else 1.15,1.15 if j%2 else .56,.39),[oak,pine][j%2])
box((0,0,4),(5.84,.5,.38),oak)
for j in range(7):
    box((0,0,4.3+j*.215),(5.16,.22,.206),[pine,oak,'643721'][j%3])
export('GoblinShoring')
start()
for x in [-1.6,1.6]:
    for y in [-.73,.73]:
        box((x,y,.44),(.21,.21,2.1),oak)
        box((x,y,1.26),(.24,.24,.14),iron)
    box((x,0,.68),(.24,2.06,.22),oak)
    beam((x,-.73,.1),(x,.73,.68),.15,.15,pine)
for j in range(12):
    x=(j-5.5)*.318
    box((x,0,.84),(.308,random.uniform(1.92,2.04),.13),[pine,oak,'875534'][j%3])
for y in [-.71,.71]:
    for side in [-1,1]:
        beam((0,y,.72),(1.6*side,y,-.1),.16,.16,oak)
box((0,.73,1.37),(3.54,.12,.15),oak)
for i in range(8):
    y=.53-.24*(i%4)
    loft((-.65,y,1.02+.22*(i//4)),[(-.78,.11,.11),(.73,.113,.113)],oak,8).rotation_euler.y=pi/2
for x in [-1.19,-.24]:
    box((x,.15,1.36),(.063,1.05,.049),iron)
    for y in [-.36,.66]: box((x,y,1.14),(.063,.06,.47),iron)
export('LogStage')
