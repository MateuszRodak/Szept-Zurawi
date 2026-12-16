"""The drowned shift: shale, copper wire, cracked lamp and a tipped ore wagon."""
from pathlib import Path
exec((Path(__file__).parent/'bestiary.py').read_text().split("fur='445b78'")[0])
stone='394153'; iron='55677b'; copper='c47941'; coal='1a2131'
ore='4da99f'; core='99ffdd'; bone='ddd0aa'; hide='733f32'; oak='895339'
reset()
band(0,1.16,.33,.51,.73,coal,depth=.68)
band(0,1.28,.39,.53,.42,hide,depth=.73)
band(0,.98,.412,.398,.14,oak,depth=.76)
for s in [-1,1]:
    link((.29*s,-.22,1.55),(.19*s,-.27,.99),.057,.05,copper)
    for i in range(3):
        oval((s*(.22+i*.079),.29,1.38),(.21,.21,.23),stone)
        shard((s*.22,.28,1.37),(s*(.33+i*.17),.47,1.92-i*.14),.125,[ore,iron,core][i])
    cut([(s*.02,.98),(s*.34,.97),(s*.39,.51),(s*.09,.36)],hide,-.255,.033)
for z in [1.12,1.22,1.32]:band(0,z,.17,.14,.047,iron,-.316,depth=.37)
ring((0,-.34,1.42),.095,copper)
seal(0,-.34,1.42,core)
joint('Neck',(0,0,1.51))
oval((0,-.13,1.77),(.263,.248,.278),bone)
for s in [-1,1]:
    oval((s*.105,-.349,1.77),(.099,.056,.091),coal)
    oval((s*.105,-.39,1.773),(.042,.023,.042),core)
    link((s*.04,-.388,1.799),(s*.21,-.31,1.856),.034,.05,stone)
for j in range(-3,4): box((j*.038,-.338,1.59),(.031,.062,.105),bone)
shard((0,-.385,1.68),(0,-.39,1.74),.04,coal)
oval((0,-.12,1.933),(.32,.33,.215),iron)
band(0,1.889,.39,.34,.055,copper,-.13)
for y,r,c in [(-.426,.129,coal),(-.47,.111,copper),(-.50,.083,core)]:
    link((0,y,1.99),(0,y-.046,1.99),r,r,c,12)
for side,s in [(-1,'L'),(1,'R')]:
    x=side*.48
    joint('Joint_Arm'+s,(x,0,1.46))
    oval((x,0,1.45),(.211,.244,.21),stone)
    link((x,0,1.44),(x,0,1.11),.154,.108,iron)
    for i in range(3):
        shard((x,0,1.45),(x+side*(.14+i*.073),.09,1.81-i*.11),.091,[ore,core,stone][i])
    joint('Fore'+s,(x,0,1.14),'Joint_Arm'+s)
    band(x,.98,.196,.134,.37,stone)
    for z in [.84,1.1]:band(x,z,.205,.2,.05,copper)
    oval((x,0,.745),(.186,.193,.18),iron)
    for j in range(4):
        y=j*.076-.12
        shard((x,y,.75),(x+side*.07,y,.38+.045*(j%2)),.088,ore if j%2 else core)
    x=side*.21
    joint('Joint_Leg'+s,(x,0,.83))
    link((x,0,.82),(x,0,.44),.155,.125,coal)
    joint('Calf'+s,(x,0,.44),'Joint_Leg'+s)
    band(x,.29,.145,.122,.39,stone)
    band(x,.39,.152,.162,.065,copper)
    oval((x,-.062,.121),(.162,.243,.12),coal)
export('Foreman',2.24)
reset()
for s in [-1,1]:
    for j in range(4):
        box((s*(.33+j*.032),0,.32+j*.145),(.07,1.24,.132),oak if j%2 else hide)
        box((0,s*.60,.32+j*.145),(.66+.055*j,.072,.135),oak)
    for t in [-1,1]:
        link((s*.36,t*.46,.24),(s*.485,t*.46,.85),.045,.045,iron)
        ring((s*.4,t*.44,.205),.193,iron,'x')
        for a in range(3):
            v=Vector((0,cos(a*pi/3),sin(a*pi/3)))*.19
            c=Vector((s*.4,t*.44,.205))
            link(c-v,c+v,.017,.017,iron)
        link((0,t*.44,.205),(s*.452,t*.44,.205),.048,.048,copper)
box((0,0,.25),(.7,1.19,.07),coal)
for i in range(11):
    oval((sin(i*4)*.21,cos(i*3)*.42,.74),(.19,.18,.16),stone if i%3 else ore)
finish()
b.ops.object.select_all(action='SELECT')
b.context.view_layer.objects.active=next(iter(parts))
b.ops.object.join()
b.ops.object.transform_apply(location=True,rotation=True,scale=True)
b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models/OreCart.blend'),compress=True)
b.ops.export_scene.gltf(filepath=str(root/'game/assets/OreCart.glb'),export_format='GLB',export_yup=True)
