"""Witosz's frost garden; keep each building separate for terrain fitting."""
from pathlib import Path
src=Path(__file__).with_name('relics.py').read_text()
exec(src.split('\nstart()')[0])
timber='663F32';plank='976443';end='D59A61';ice='DAF1FF';blue='24415A';iron='404452'
def post(x,y,h):
    box((x,y,h/2-.16),(.15,.16,h+.32),timber)
    for z in [.21,h-.14]:box((x,y,z),(.181,.19,.09),iron)
def roof(h,w,d):
    for side in [-1,1]:
        for off,c in [(0,blue),(.13,ice)]:
            box((side*w*.25,0,h+.31+off),(.5*w+.24,d,.15),c,.32*side)
        for y in [-d*.5,d*.5]:
            beam((0,y,h+.65),(side*(w*.5+.09),y,h-.04),.13,.14,plank)
for shed in [True,False]:
    start()
    for x in [-1.4,1.4]:
        for y in [-.8,.8]:post(x,y,2.1)
    for j in range(10):
        box((0,.79,j*.22+.08),(2.81,.14,.208),[timber,plank][j%2])
        for x in [-1.4,1.4]:box((x,0,j*.22+.08),(.12,1.6,.208),plank)
    if shed:
        for j in range(6):
            for i in range(10-j):
                x=(i-4.5+.5*j)*.266
                y=-.75+random.uniform(-.13,.1)
                z=.16+j*.242
                for a,c,r in [(1.26,timber,.137),(.016,end,.107),(.022,plank,.05)]:
                    log=loft((x,y-a*.09,z),[(0,r,r),(a,r,r)],c,9)
                    log.rotation_euler.x=-1.5708
    else:
        for i in range(14):box(((i-6.5)*.212,-.79,1.18),(.2,.15,1.74),plank if i%2 else timber)
        for h in [.36,1.84]:box((0,-.911,h),(2.99,.16,.13),timber)
        for side in [-1,1]:beam((0,-.96,.43),(side*1.35,-.96,1.82),.12,.1,timber)
        box((0,-1.,1.16),(.25,.16,.36),gold)
        box((0,-1.,.15),(1.54,.56,.31),timber)
    roof(2.04,3.38,2.32)
    export('WoodBay' if shed else 'WinterStore')
start()
for i in range(19):
    x=(i-9)*.39;h=2.1+.08*math.sin(i)
    box((x,0,.78),(.38,.16,h+.67),timber if i%3 else plank)
    box((x,0,.78+h*.5+.39),(.41,.28,.13),ice)
for h in [.44,1.57]:box((0,-.12,h),(7.52,.14,.14),plank)
for x in [-3.6,0,3.6]:post(x,-.2,2.26)
export('Windbreak')
start()
for x,y in [(-.55,0),(.09,.27)]:
    loft((x,y,0),[(0,.3,.3),(.45,.37,.37),(.91,.31,.31)],plank,12)
    for z,r in [(.09,.33),(.47,.38),(.78,.34)]:loft((x,y,z),[(0,r,r),(.07,r,r)],iron,12)
    loft((x,y,.9),[(0,.32,.32),(.08,.27,.25)],ice,12,.08)
for x,y in [(.67,-.29),(-.07,-.44)]:
    box((x,y,.29),(.68,.57,.6),plank)
    for h in [.07,.54]:box((x,y,h),(.712,.614,.084),timber)
    beam((x-.3,y-.3,.07),(x+.3,y-.3,.54),.07,.08,timber)
export('SnowSupplies')
start()
box((0,0,.91),(2.5,.9,.13),plank)
for x in [-1,1]:post(x,0,.9)
for i,x in enumerate([-.81,0,.81]):
    def disk(z,r,h,c):
        loft((x,0,z),[(0,r,r),(h,r,r)],c,24)
    disk(.98,.37,.066,gold)
    disk(1.05,.34,.04,blue)
    for z,r in [(1.27,.196),(1.54,.141)]:
        b.ops.mesh.primitive_uv_sphere_add(segments=16,ring_count=10,radius=r,location=(x,0,z))
        paint(b.context.object,ice)
    for s in [-1,1]:
        beam((x+s*.14,0,1.33),(x+s*.27,0,1.4+.081*s*(i-1)),.021,.021,timber)
        box((x+s*.056,-.129,1.55),(.035,.035,.038),iron)
    beam((x,-.12,1.515),(x+.03,-.249,1.5),.041,.039,'FF802A')
    disk(1.39,.16,.065,['A62F43',jade,gold][i])
    disk(1.64,.18,.029,blue);disk(1.66,.111,.111,blue)
    loft((x,0,1.09),[(0,.35,.35),(.55,.35,.35),(.7,.29,.29),(.8,.16,.16),(.84,.018,.018)],'8DE9FF',24)
    disk(1.92,.055,.07,gold)
mat=b.data.materials['8DE9FF']
mat.diffuse_color=(.25,.84,1.,.15)
mat.use_nodes=True
bs=mat.node_tree.nodes.get('Principled BSDF')
bs.inputs['Alpha'].default_value=.15
bs.inputs['Base Color'].default_value=(.24,.7,.95,1)
mat.surface_render_method='BLENDED'
export('FrostNursery')
exec('start()\n'+src.split("finish('Lapidary')\nstart()\n")[1].split('b.ops.wm.save_as_mainfile')[0])
loft((0,0,1.86),[(-.04,.49,.43),(.02,.54,.48),(.08,.28,.28),(.29,.2,.2,.06),(.47,.117,.11,.14),(.55,.06,.06,.31),(.49,.013,.013,.45)],'392954',20)
loft((0,0,1.95),[(0,.279,.27),(.065,.252,.252)],gold,20)
for s in [-1,1]:
    loft((.1*s,0,1.41),[(0,.219,.307),(.13,.185,.266)],'8E4260',14)
for j in range(5):box((-.08,.31,1.36-.144*j),(.157,.09,.16),gold if j==4 else '8E4260')
beam((.48,.24,.05),(.58,.26,1.95),.051,.051,timber)
for s in [-1,1]:beam((.57,.26,1.74),(.58+.149*s,.26,2.14),.036,.036,gold)
loft((.58,.26,1.89),[(0,.01,.01),(.17,.089,.089),(.36,.008,.008)],jade,6)
b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models/SnowKeeper.blend'),compress=True)
b.ops.export_scene.gltf(filepath=str(root/'game/assets/SnowKeeper.glb'),export_format='GLB')
