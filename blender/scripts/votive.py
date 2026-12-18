"""The bell of the missing couriers and twinned prisms for the resonant vault."""
from pathlib import Path
exec((Path(__file__).parent/'relics.py').read_text().split('\nstart()')[0])
start()
stone='595762'
lip='979184'
bronze='48847e'
gold='d69a4c'
for z,r,h,c in [(-.34,1.36,.55,stone),(.19,1.28,.14,lip),(.31,1.11,.7,stone),(.99,1.19,.14,lip)]:
    loft((0,0,z),[(0,r,r*.75),(h*.85,r,r*.75),(h,r*.96,r*.72)],c,8)
box((0,-.78,.65),(1.4,.09,.48),bronze)
for n in range(3):
    for j in range(5):
        box((-.49+j*.245,-.837,.54+n*.115),(.17+random.uniform(-.05,.05),.022,.028),gold)
for d in (-1,1):
    x=.85*d
    loft((x,0,1.1),[(0,.27,.3),(.25,.23,.24),(2.55,.18,.2),(2.72,.26,.26)],stone,8)
    for z in [1.32,1.48,3.54,3.76]: box((x,0,z),(.47,.48,.074),gold)
    beam((x,0,3.11),(0,0,3.9),.17,.23,bronze)
    for n in range(7):
        startx=d*(.13+n*.118)
        endx=d*(.57+n*.19)
        beam((startx,0,3.92),(endx,.06,4.52+.17*n),.164,.176,bronze if n%2 else '327673')
        beam((startx,-.103,3.92),(endx,-.048,4.52+.17*n),.029,.026,gold)
box((0,0,3.92),(2.45,.65,.25),lip)
box((0,0,4.07),(2.28,.56,.11),stone)
beam((0,0,3.04),(0,0,3.93),.13,.14,gold)
loft((0,0,2.02),[(0,.66,.66),(.09,.65,.65),(.31,.5,.5),(.96,.4,.4),(1.14,.32,.32),(1.22,.13,.13)],'a65e35',24)
for z,r in [(2.1,.66),(2.28,.55),(2.92,.43),(3.04,.399)]:
    loft((0,0,z),[(0,r,r),(.05,r-.01,r-.01)],gold,24)
for i in range(12):
    a=math.tau*i/12
    box((.468*cos(a),.468*sin(a),2.6),(.07,.12,.12),gold).rotation_euler=(pi/4,0,a)
beam((0,0,1.61),(0,0,2.1),.072,.072,'472f31')
loft((0,0,1.74),[(-.14,.055,.055),(0,.155,.155),(.13,.08,.08)],gold,12)
for i in range(5):
    box((-.56+i*.28,-.45,1.21),(.13,.13,.19), 'f2cb8c')
    loft((-.56+i*.28,-.45,1.3),[(0,.04,.04),(.11,.006,.006)],'ffae44')
finish('ReturnBell')

for variant,palette in enumerate([['135466','188798','42bbcd','94edee','dcfff7'],['32235c','564598','8b74ca','cfaafc','fff1fc']]):
    start()
    for i in range(13):
        a=i*2.4
        r=random.uniform(.38,1.24)
        loft((r*cos(a),r*sin(a),-.21),[(0,.49,.5),(.4,.55,.44),(.64,.22,.33)],random.choice(['30364c','48536a','2c414b']),7,.22)
    for i in range(29):
        a=i*2.4
        d=math.sqrt(i/29)
        h=(1.03-d*.84)*random.uniform(3.2,5.25)
        r=.115+.064*h
        ob=loft((d*cos(a),d*sin(a),.05),[(-.29,r*.92,r*.92),(.21*h,r,r),(.79*h,r,r),(.89*h,.91*r,.91*r),(h,.017,.017,r*.28)],palette[0],6)
        ob.rotation_euler=(0,d*.78,a)
        for c in palette[1:]: paint(ob,c)
        for face in ob.data.polygons:
            if face.index<24: face.material_index=face.index//6+int(face.index%6 in (0,1,4))
    for c in palette:
        m=b.data.materials[c]
        m.roughness=.23
        m.use_nodes=True
        bs=m.node_tree.nodes.get('Principled BSDF')
        bs.inputs['Base Color'].default_value=m.diffuse_color
        bs.inputs['Roughness'].default_value=.21
        bs.inputs['Emission Color'].default_value=m.diffuse_color
        bs.inputs['Emission Strength'].default_value=.38
    export('Choir'+str(variant))
