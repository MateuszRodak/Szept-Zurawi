"""The abandoned courier of the hoarfrost pass and wind-loaded spruce boughs."""
from pathlib import Path
exec((Path(__file__).parent/'bestiary.py').read_text().split("fur='445b78'")[0])
snow='e4f4ff'; shade='b1cfe0'; bark='472e31'; ice='62cce3'; red='a02c30'; gold='e5ad52'; dark='182536'
def save_mesh(name):
    b.ops.object.select_all(action='SELECT')
    b.context.view_layer.objects.active=list(b.context.scene.objects)[0]
    b.ops.object.join()
    b.ops.object.transform_apply(location=True,rotation=True,scale=True)
    b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models'/(name+'.blend')),compress=True)
    b.ops.export_scene.gltf(filepath=str(root/'game/assets'/(name+'.glb')),export_format='GLB')
for v in range(2):
    reset()
    link((0,0,0),(0,0,5),.19,.02,bark)
    for i in range(7):
        z=1.36+i*.55
        for j in range(8):
            a=.57*i+j*pi/4+.2*v
            l=(1.34-i*.16)*random.uniform(.76,1.14)*(1-.16*v)
            tip=Vector((cos(a)*l,sin(a)*l,-.46*l))
            basepoint=Vector((0,0,z))
            link(basepoint,basepoint+tip,.065,.012,bark)
            for w in [0,.38,.72]:
                p=basepoint+tip*w
                r=l*(.43-.23*w)
                for c,h in [('21434a',0),('35605b',.09),(snow,.18)]:
                    if h>.1 and random.random()<.14:continue
                    o=loft(p+Vector((0,0,h)),[(-.21*r,r,r*.79),(.23*r,.84*r,.68*r),(.72*r,.13*r,.1*r)],c,8,.18)
                    o.rotation_euler=(0,.37,a)
    loft((0,0,4.35),[(0,.52,.52),(.75,.2,.2),(1.2,.03,.03)],snow,9,.16)
    save_mesh('RimeFir'+str(v))
    reset()
    for j in range(4):
        h=[1.6,1.32,.93,.58][j]*random.uniform(.84,1.15)
        p=[(0,0,0),(.52,.3,0),(-.58,.22,0),(.13,-.52,0)][j]
        lean=(.22 if v else -.25)*h
        loft(p,[(-.38,.8,.71),(.19,.75,.67),(h*.77,.55,.49,lean),(h,.41,.38,lean)],['414558','586273','677585','4f5664'][j],8,.13)
        loft(p,[(h-.17,.59,.53,lean),(h+.04,.54,.48,lean),(h+.16,.32,.27,lean)],snow,9,.13)
    save_mesh('RimeCrag'+str(v))
reset()
def crystals(p,s):
    for j in range(5):
        a=j*2.4
        d=Vector((cos(a),sin(a),0))*.16*s
        o=loft(Vector(p)+d,[(0,.09*s,.08*s),(.33*s,.095*s,.09*s),(.5*s,.003,.003)],['4996bd',ice,'9de4ef'][j%3],5)
        o.rotation_euler=(.3*sin(a),-.46*cos(a),a)
crystals((0,0,0),1)
save_mesh('RimeSilver')
reset()
loft((0,0,0),[(-.02,.52,.47),(.19,.66,.59),(.51,.68,.61),(.89,.51,.49),(1.06,.31,.29)],shade,18,.046)
joint('Chest',(0,0,.84))
oval((0,0,1.2),(.63,.51,.56),snow)
for i in range(3):
    oval((0,-.52,1.36-.19*i),(.061,.05,.058),dark)
for i in range(3):
    oval((0,0,1.52+i*.066),(.54,.536,.154),gold if i==1 else red,.1)
for j in range(2):
    link((.21,-.5,1.61),(.43+j*.14,-.48,1.-.21*j),.112,.084,red)
    for i in range(4):shard((.43+j*.14,-.48,1.-.21*j),(.39+j*.14+.04*i,-.49,.87-.21*j),.028,gold)
joint('Neck',(0,0,1.6),'Chest')
oval((0,-.025,1.96),(.48,.46,.441),snow)
for x in [-1,1]:
    oval((.19*x,-.446,1.98),(.114,.042,.087),dark)
    oval((.185*x,-.482,1.98),(.055,.016,.06),ice)
    link((.075*x,-.487,2.035),(.34*x,-.386,2.143),.045,.019,bark)
for j in range(-3,4):
    oval((.077*j,-.435+.008*j*j,1.807+.004*j*j),(.028,.03,.031),dark)
link((0,-.46,1.918),(.038,-.817,1.87),.086,.008,'e47b32',10)
loft((0,0,2.21),[(0,.57,.53),(.07,.55,.51),(.09,.38,.38),(.39,.34,.33,.06),(.47,.22,.21,.08)],dark,16,.035)
link((0,0,2.31),(.02,0,2.39),.387,.38,red,20)
oval((.08,0,2.67),(.34,.32,.082),snow)
seal(0,-.4,2.355,gold)
for sign,side in [(-1,'L'),(1,'R')]:
    joint('Branch'+side,(.43*sign,0,1.41),'Chest')
    p=(.99*sign,-.13,1.22)
    link((sign*.41,0,1.41),p,.124,.092,bark)
    link((sign*.54,0,1.435),(.88*sign,-.11,1.31),.109,.063,snow)
    joint('Wrist'+side,p,'Branch'+side)
    q=(1.23*sign,-.34,1.45)
    link(p,q,.117,.086,bark)
    for i in range(3):
        end=(sign*(1.28+.125*i),-.49-.1*i,1.77-.13*i)
        link(q,end,.061,.027,bark)
        shard(end,Vector(end)+Vector((.056*sign,-.11,.115)),.06,ice)
    crystals(q,.55)
def pose(bone,title,t,side,draw,hit,angles,f):
    k=bone.name; w=sin(2*pi*t)
    a=y=z=0.
    if k=='Spine':
        lift=.025*w
        if title=='Walk':z=.14*w;lift=.105*abs(w)
        if title=='Burst':lift=.62*draw-.11*hit
        if title=='Fall':lift=-.32*t;z=t*1.52
        bone.location=(0,lift,0);bone.keyframe_insert(data_path='location',frame=f)
    if k=='Chest':
        a=.032*w;y=.19*w if title=='Walk' else .04*w
        if title=='Strike':y=-.91*draw+1.12*hit
        if title=='Lance':a=-.46*draw+.62*hit
        if title=='Burst':a=-.26*draw+.41*hit
        if title=='Hurt':a=-.38*sin(pi*t)
        if title=='Fall':a=.44*t
    if k=='Neck':a=.06*w+.35*draw;y=-.23*w
    if 'Branch' in k:
        z=.09*side*w
        if title=='Strike':y=side*(.42*draw-1.21*hit);z=-side*.56*draw
        if title=='Lance':y=-side*(.65*draw+1.19*hit);z=side*(.85*draw-.12*hit)
        if title=='Burst':z=side*(-1.21*draw+.67*hit)
        if title=='Fall':y=-side*t
    if 'Wrist' in k:a=.3*w+hit
    return a,y,z
export('Snowman',2.93,pose)
scene=b.context.scene;cam=scene.camera
scene.render.film_transparent=True
scene.render.resolution_x=scene.render.resolution_y=192
for name,target,scale in [('faces/Snowman',(0,0,2.04),1.61),('items/i84',(0,0,.23),.96)]:
    if name.startswith('items'):
        for o in scene.objects:
            if o.type=='MESH':o.hide_render=True
        crystals((0,0,0),1)
    cam.location=(1.54,-4.,target[2]+1.17)
    cam.rotation_euler=(Vector(target)-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=scale
    scene.render.use_stamp_filename = False
    scene.render.filepath=str(root/'game/assets'/(name+'.png'))
    b.ops.render.render(write_still=True)
