"""North curtain, sealed portcullis and Ruta's outdoor smithy."""
from pathlib import Path
exec((Path(__file__).parent/'galleries.py').read_text().split('\nstart()')[0])
random.seed(86)
start()
rock='414453';trim='696a77';roof='222839';iron='262636';brass='ae8551';wine='6b3046'
def turret(x,y,h,r):
    p=(x,y,0)
    loft(p,[(-2,r*1.14,r*1.14),(3,r,r),(h-1,r*.92,r*.92),(h,r*1.14,r*1.14),(h+1,r*1.14,r*1.14)],rock,12)
    for z in [3,h*.52,h-1,h+.9]:
        w=r*(1.17 if z>h else 1.03)
        loft(p,[(z,w,w),(z+.38,w,w)],trim,12)
    for j in range(12):
        t=j*pi/6
        for z in [h*.33,h*.74]:
            a=box((x+r*.94*sin(t),y-r*.94*cos(t),z),(.47,.22,2.1),iron)
            a.rotation_euler.z=t
            if (j+int(h))%3==0:
                a=box((x+r*.97*sin(t),y-r*.97*cos(t),z),(.17,.24,1.56),'cb764b')
                a.rotation_euler.z=t
        box((x+r*sin(t),y-r*cos(t),h+1.65),(.83,.85,1.42),trim).rotation_euler.z=t
    loft(p,[(h+1,r,r),(h+3,r*.61,r*.61),(h+3.1,r*.72,r*.72),(h+r*2.7,.07,.07)],roof,12)
    box((x,y,h+r*2.7),(.13,.13,2.7),brass)
    box((x+.86,y,h+r*2.7+.8),(1.72,.09,.75),wine)
turret(0,8,24,5.1)
for s in [-1,1]:
    turret(s*6.4,0,15,3.35)
    turret(s*19,1,11,3.75)
    turret(s*11,7,18 if s<0 else 21,3.12)
    box((s*14,2,3.5),(10,4,11),rock)
    for j in range(9):
        x=s*(9+j*1.17)
        if j%3!=2: box((x,.45,9.52),(.91,1.25,1.51),trim)
        if j%3==0: box((x,-.26,3.5),(1.1,1.25,10),trim)
    for z in [2,8.35]: box((s*14,-.17,z),(10,.6,.46),trim)
    for z in range(8):
        box((s*3.13,-1,z*.79+.21),(.79,1.26,.75),trim)
box((0,.9,5),(7.2,2,13),rock)
box((0,-.22,3.5),(5.9,.36,9),iron)
for i in range(-6,7):
    x=i*.44
    h=6+math.sqrt(9-x*x)
    box((x,-.56,h/2-.24),(.22,.31,h+.5),roof)
    for z in [1.4,4.6,6.1]:box((x,-.8,z),(.14,.14,.15),brass)
for z in [1.4,4.6,6.1]:box((0,-.72,z),(5.88,.18,.22),iron)
for i in range(17):
    t=(i+.5)*pi/17
    box((3.13*cos(t),-1,6+3.13*sin(t)),(.78,1.27,.55),trim,-t)
for s in [-1,1]:
    beam((0,-.99,2.2),(s*1.48,-.99,4),.15,.12,brass)
    beam((0,-.99,5.8),(s*1.48,-.99,4),.15,.12,brass)
    box((s*6.4,-3.39,10),(1.61,.12,6),wine)
    beam((s*6.4,-3.52,9),(s*6.4+.68,-3.52,11),.14,.11,brass)
export('MourningKeep')
start()
wood='704633'
loft((0,0,0),[(0,.41,.38),(.65,.34,.31)],wood,10,.05)
for h in [.08,.51]:loft((0,0,0),[(h,.407,.39),(h+.068,.404,.386)],iron,10)
for h,w,d in [(.69,.7,.42),(.78,.49,.35),(.89,.34,.26),(1,.68,.37),(1.1,.86,.39)]:
    box((0,0,h),(w,d,.12),trim if h>1 else iron)
for i in range(7):box((.46+.055*i,0,1.07+i*.009),(.066,.31-.042*i,.17-.021*i),trim)
beam((-.34,-.16,1.2),(.18,.09,1.2),.06,.06,wood)
box((.18,.09,1.24),(.16,.33,.15),iron)
export('AnvilBlock')
start()
for s in [-1,1]:
    for k in [-1,1]:box((s*.91,k*.34,.5),(.16,.16,1.03),wood)
    box((s*.91,.38,1.28),(.14,.15,1.28),wood)
for k in range(4):box((0,k*.24-.36,1),(2.24,.23,.13),wood)
for z in [1.24,1.79]:box((0,.36,z),(2.18,.12,.15),wood)
for i in range(5):
    x=-.72+i*.36
    box((x,.22,1.51),(.092,.083,.9),trim)
    box((x,.22,1.89),(.31,.1,.078),brass)
    box((x,.22,2.06),(.081,.081,.29),wood)
    box((x,.22,2.22),(.11,.11,.08),brass)
for j in range(3):box((-.71+.04*j,-.15,1.13+.108*j),(.47,.21,.103),trim)
for k in [-1,1]:beam((.1,-.28+.07*k,1.1),(.72,.04-.08*k,1.1),.044,.04,iron)
export('ArmourersTable')
# Reuse the town roof and chimney. The anvil is now a separate workstation.
town=Path(__file__).with_name('landmarks.py').read_text()
exec(town.split('\nstart()')[0])
exec("start()\n"+town.split("pack('Apothecary',3.3)\nstart()\n")[1].split('band(-1.03')[0])
for x in [-1.04,1.04]:
    band(x,.38,.31,.34,.72,wood,-.62)
    for h in [.14,.58]: band(x,h,.34,.36,.076,iron,-.62)
    for j in range(4):
        link((x-.17+.11*j,-.58,.71),(x-.25+.15*j,-.66,1.18+.13*(j%3)),.038,.036,iron)
for j in range(9):
    gem((j-4)*.078,.46+.044*(j%3),.06,.062,ochre if j%2 else 'ff8033',-.736)
pack('RutaHearth',3.65)
