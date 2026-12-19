"""A plank slipway, patched slag floor and treadle bellows for the goblin works."""
from pathlib import Path
exec((Path(__file__).parent/'galleries.py').read_text().split('\nstart()')[0])
start()
for i in range(10):
    y=(i+.5)*.25
    o=box((0,y,.168*y-.052),(1.69+random.uniform(-.05,.05),.25,.1),
          random.choice(['866349','89614a','735146','987355']))
    o.rotation_euler.x=.16645
    for x in (-.68,.68):
        loft((x,y,.168*y),[(0,.023,.023),(.012,.02,.02)],'413837')
for x in (-.68,.68):
    beam((x,0,-.14),(x,2.52,.28),.18,.16,'513832')
export('PierApproach')
start()
# Reclaimed firebrick in staggered courses, eaten away around the edges.
for j in range(-13,14):
    y=j*.59
    for i in range(-9,10):
        x=(i+.5*(j%2))*.93
        if (x/8.5)**2+(y/7.9)**2>random.uniform(.77,1.08): continue
        r=(x*x+(y-2)**2)**.5
        c=random.choice(['53413d','67504a','795949','705144','694639'] if r>3.7 else ['392e2d','453738','50403a'])
        o=box((x,y,-.079+random.uniform(-.009,.009)),(.91,.573,.16),c)
        o.rotation_euler.z=random.uniform(-.017,.017)
for i in range(88):
    a=random.uniform(0,2*pi)
    r=random.uniform(1.7,4.4)
    loft((r*cos(a),1.8+r*sin(a),.008),[(0,.11,.08),(.04,.079,.065),(.058,.024,.021)],
         random.choice(['302933','462e29','262128','a04223']),5,.32)
export('SlagFloor')
start()
# Double leather bellows with straps, foot pedal and a banded copper tuyere.
for x in (-.48,.48):
    for y in (-.7,.7):
        box((x,y,.37),(.17,.18,1.02),'57372a')
        box((x,y,.65),(.2,.21,.15),'38343a')
for i in range(3):
    z=.76+i*.32
    loft((0,0,z),[(0,.75,1.05),(.083,.75,1.05)],'9c693e',10)
    if i<2:
        loft((0,0,z),[(.08,.72,1.01),(.2,.58,.89),(.32,.72,1.01)],'672f1e',10)
for x in (-.39,.39):
    box((x,0,1.5),(.1,1.65,.057),'443638')
    for y in (-.65,.65): loft((x,y,1.53),[(0,.04,.04),(.036,.028,.028)],'d29345')
beam((0,0,1.51),(0,-1.69,.75),.135,.145,'c48b51')
box((0,-1.69,.75),(.77,.15,.13),'49352a')
for j in range(7):
    o=loft((0,.83+j*.17,1.08),[(0,.17,.17),(.19,.16,.16)],'8d5734' if j%2 else '473231')
    o.rotation_euler.x=-pi/2
export('PitBellows')
start()
# Bent iron strapping around a dump of scrap, bent nails and discarded bars.
for j in range(3):
    for side in (-1,1):
        box((0,side*.56,.12+j*.21),(1.68,.095,.189),'855535')
        box((side*.79,0,.12+j*.21),(.09,1.15,.198),'693d28')
for x in (-.63,.63):
    for y in (-.62,.62):
        box((x,y,.28),(.105,.066,.74),'443f42')
        for z in (.12,.5): box((x,y*1.065,z),(.054,.03,.05),'b38561')
for i in range(29):
    x=random.uniform(-.63,.63)
    y=random.uniform(-.4,.4)
    o=box((x,y,.63+random.uniform(-.05,.19)),(.15,.43,.09),random.choice(['736865','b36338','3e3940','63656a']))
    o.rotation_euler=(random.uniform(-.7,.7),random.uniform(-.7,.7),i*.83)
export('ScrapBin')

# Duplicate the original timber portal with amber glazing and hand-painted waymarks.
exec((Path(__file__).parent/'galleries.py').read_text().split("export('DriftFrame')")[0])
bs.inputs['Emission Color'].default_value=(1,.32,.035,1)
bs.inputs['Emission Strength'].default_value=3
for side in [-1,1]:
    x=side*.57
    for xx in [x-.32,x+.32]:
        box((xx,.22,3.28),(.048,.05,.44),'413535')
    for i in range(3):
        box((x,.26,2.77+.184*i),(1.04,.105,.174),['633820','774120','63351d'][i])
    # Arrow and mark cut into the timber. Positive X is the smelter.
    a=x+side*.24
    for dz in [-.12,.12]:
        beam((a,.33,2.95+dz),(a+side*.15,.33,2.95),.05,.043,'f5cb83')
    x-=side*.12
    if side<0:
        beam((x-.14,.33,2.81),(x+.11,.33,3.08),.043,.044,'ffdd9c')
        for d in [-1,1]:
            beam((x-.135*d,.33,3+.146*d-.065),(x+.055,.33,3.046),.055,.046,'ffdd9c')
    else:
        box((x,.331,2.93),(.27,.042,.25),'f4b24c')
        box((x,.331,3.09),(.15,.042,.1),'f4b24c')
        box((x,.36,2.88),(.115,.03,.13),'552318')
export('HaulGate')
