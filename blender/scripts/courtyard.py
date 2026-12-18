"""Castle passage, court and the abandoned winding house."""
from pathlib import Path
src=(Path(__file__).parent/'blackcourt.py').read_text().split("turret(0,8,24,5.1)")[0]
exec(src)
# Reuse the curtain and its flanking towers, leaving an actual passage.
original=(Path(__file__).parent/'blackcourt.py').read_text()
exec(original[original.index('for s in [-1,1]:'):original.index('box((0,.9,5)')])
box((0,2,11),(8,6,4.2),rock)
for i in range(17):
    t=(i+.5)*pi/17
    box((3.13*cos(t),-1,6+3.13*sin(t)),(.78,1.27,.55),trim,-t)
for s in [-1,1]:
    box((s*5.8,8,3),(6,17,12),rock)
    box((s*4,11,8),(2.8,13,1.1),trim)
    box((s*6.4,-3.39,10),(1.61,.12,6),wine)
    for sign in [-1,1]:
        beam((s*6.4,-3.52,9),(s*6.4+sign*.68,-3.52,11),.14,.11,brass)
    for j in range(5):
        y=j*4
        box((s*2.7,y,3),(.55,.78,8),trim)
        box((s*2.7,y,5.8),(.95,1.1,.42),brass)
        beam((s*2.7,y,6),(0,y,8),.54,.6,trim)
        for h in [1.2,3.8]:box((s*2.78,y+2,h),(.25,4,.21),trim)
for j in range(-5,6):
    box((j*.44,-.7,9.3),(.18,.28,2.4),iron)
    box((j*.44,-.88,8.5),(.12,.12,.17),brass)
box((0,8,9.25),(6,17,2.4),rock)
export('HighPassage')
start()
# Repeated covered walk with a pointed arch, tiled canopy and riveted pennants.
for s in [-1,1]:
    x=s*2.6
    loft((x,0,0),[(-1,.74,.74),(.43,.74,.74),(.7,.47,.47),(3.8,.47,.47),(4.1,.72,.72),(4.4,.72,.72)],trim,8)
    for h in [.66,3.7,4.28]: box((x,0,h),(1.1,1.1,.15),brass)
    beam((x,0,4.25),(0,0,6.6),.58,.9,rock)
    box((s*1.52,0,7.55),(3.94,3.2,.43),roof,s*.69)
    for j in range(5):
        box((s*(.33+.63*j),0,8.86-.51*j),(.88,3.3,.14),trim if j==4 else roof,s*.69)
    box((s*2.53,-.68,4.89),(.86,.06,2.65),wine)
    beam((s*2.53,-.74,4.03),(s*2.53,-.74,5.71),.08,.09,brass)
box((0,0,6.34),(6.1,1.45,.54),trim)
box((0,0,8.96),(.22,3.39,.25),brass)
export('BellWalk')
start()
# Bronze postal crane, poised over a dry octagonal fountain.
for z,r,d,c in [(-.4,3.1,.65,rock),(.24,2.85,.21,trim),(.42,1.35,.4,rock),(.8,1.1,.18,brass),(.95,.74,1.2,trim),(2.1,1.,.25,rock)]:
    loft((0,0,z),[(0,r,r),(d,r,r)],c,12)
for i in range(12):
    a=pi*i/6
    box((2.61*cos(a),2.61*sin(a),.61),(.39,1.34,.4),trim).rotation_euler.z=a
jade='448782'
for s in [-1,1]:
    beam((s*.19,0,2.22),(s*.31,.11,3.52),.14,.14,brass)
    for j in range(8):
        x=s*(.25+.24*j)
        beam((x,0,3.59+.19*j),(x+s*(.1+.18*j),.18,5.09+.32*j),.32,.19,jade if j%2 else '326764')
    beam((0,-.18,3.46),(s*2.1,-.18,5.2),.34,.31,brass)
loft((0,0,0),[(3.2,.19,.42),(3.76,.58,1.1),(4.22,.28,.59)],jade,10)
beam((0,-.67,3.8),(0,-1.05,5.1),.31,.35,jade)
beam((0,-1.05,5.1),(0,-.75,5.71),.26,.32,jade)
loft((0,-.8,5.7),[(-.21,.19,.28),(.16,.33,.41),(.31,.17,.23)],jade,9)
beam((0,-1.,5.77),(0,-2.16,5.46),.13,.13,brass)
export('CourierMonument')
start()
wood='603c2b'
for s in [-1,1]:
    x=1.65*s
    box((x,0,2.44),(.35,.47,5.9),wood)
    for a in [-1,1]:beam((x,a*1.36,-.22),(x,0,3.6),.24,.24,wood)
    for z in [.4,2.8,4.6]:box((x,0,z),(.43,.53,.27),iron)
    beam((x,0,4.),(0,0,5.3),.25,.25,wood)
box((0,0,5.5),(4.5,.51,.47),wood)
box((0,0,2.9),(4.1,.35,.35),iron)
for j in range(15):
    x=-1.05+j*.15
    a=loft((x,0,2.9),[(0,.86,.86),(.14,.86,.86)],'ba8756' if j%3 else '886347',16)
    a.rotation_euler.y=pi/2
for i in range(16):
    t=i*pi/8
    for s in [-1,1]:
        x=s*1.28
        box((x,1.32*cos(t),2.9+1.32*sin(t)),(.19,.21,.56),iron).rotation_euler.x=t
        if not i%2:beam((x,0,2.9),(x,1.3*cos(t),2.9+1.3*sin(t)),.15,.15,wood)
beam((0,-.85,2.9),(0,-.85,.2),.12,.12,'b19063')
export('ChainWinch')
start()
for s in [-1,1]:box((s*.63,0,.115),(.094,3.9,.13),trim)
for j in range(5):
    box((0,j*.78-1.56,.04),(1.86,.23,.09),wood,0).rotation_euler.z=random.uniform(-.06,.06)
    for s in [-1,1]:box((s*.78,j*.78-1.56,.1),(.08,.09,.08),iron)
export('PitRails')
start()
for i in range(14):
    x,y=random.uniform(-.91,.91),random.uniform(-.57,.57)
    h=random.uniform(.7,3.4)
    loft((x,y,0),[(-.52,.38,.38),(h*.77,.26,.26,x*.5),(h,.026,.026,x*.66)],['557b91','79b7ae','9fb5c7'][i%3],6,.11)
export('BlueDruse')
start()
box((0,0,.55),(1.08,.81,1.26),rock)
for z in [.22,1.16]:box((0,0,z),(1.3,1.02,.16),trim)
for j in range(6):box((0,-.24+.09*j,1.28),(.93,.085,.12),wood)
for s in [-1,1]:
    box((s*.208,0,1.39),(.41,.59,.09),'e7bc78',-.19*s)
    for j in range(5):box((s*.195,.08*j-.18,1.445),(.28,.023,.012),iron,-s*.19)
    box((s*.46,0,.81),(.065,.89,.73),brass)
box((0,-.431,.79),(.34,.086,.34),brass,pi/4)
export('Ledger')
