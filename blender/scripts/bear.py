"""Silver-mantled brown bear. Cross sections run from muzzle to rump."""
from pathlib import Path
exec((Path(__file__).parent/'bestiary.py').read_text().split("fur='445b78'")[0])
reset()
snow='--snow' in sys.argv
species='RimeBear' if snow else 'Bear'

dark='35242b';fur='704031';chest='4c302b';honey='ad7250';silver='c1aa91';black='211d25'
if snow:
    dark,fur,chest,honey,silver='455574','d4e4eb','9bafc6','f3e8d2','f6fcff'
def coat(name,loops,col):
    verts=[];faces=[]
    for y,z,w,h in loops:
        for i in range(16):
            a=i*pi/8
            verts.append((w*sin(a),y,z+h*cos(a)))
    for n in range(len(loops)-1):
        for j in range(16):
            v=n*16+j;u=n*16+(j+1)%16
            faces.append((v,u,u+16,v+16))
    faces.extend([tuple(reversed(range(16))),tuple(range(len(verts)-16,len(verts)))])
    mesh=b.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    o=b.data.objects.new(name,mesh);b.context.collection.objects.link(o);paint(o,col)
coat('Mantle',[(-.92,1.14,.28,.31),(-.74,1.12,.51,.56),(-.48,1.09,.61,.72),(-.18,1.03,.59,.65),(.25,.97,.56,.58),(.68,.94,.58,.61),(.99,.88,.42,.49),(1.12,.89,.16,.22)],fur)
oval((0,1.08,1.06),(.17,.18,.16),chest)
for side in [-1,1]:
    for j in range(7):
        if j==0 and side<0: continue
        a=j*.34
        p=Vector((side*.55*sin(a),-.66,1.12+.6*cos(a)))
        shard(p,p+Vector((side*.14*sin(a),.28,-.26)),.17,silver if j<4 else honey)
    for j in range(6):
        y=-.35+j*.21
        shard((side*.48,y,.92),(side*.46,y+.19,.46),.125,chest)
if snow:
    # Wind-combed double ruff from shoulder to spine.
    for side in (-1,1):
        for j in range(10):
            t=.14+j*.245
            p=Vector((side*.52*sin(t),-.54,1.12+.62*cos(t)))
            shard(p,p+Vector((side*.21*sin(t),.46,.27*cos(t)-.12)),.17,silver if j%3 else fur)
        for j in range(7):
            p=Vector((side*.13,-.41+j*.15,1.72-.038*j))
            shard(p,p+Vector((side*.07,.23,.26-.023*j)),.112,'86becf' if j%2 else 'b2dfef')
joint('Neck' ,(0,-.72,1.22))
coat('Skull',[(-1.59,1.1,.14,.12),(-1.36,1.13,.25,.23),(-1.22,1.22,.39,.35),(-1.,1.26,.45,.43),(-.74,1.26,.36,.33)],chest)
oval((0,-1.45,1.11),(.23,.26,.16),honey)
oval((0,-1.678,1.155),(.159,.086,.091),black)
for side in [-1,1]:
    s=side
    oval((s*.075,-1.743,1.153),(.038,.024,.021),'100f16')
    oval((s*.22,-1.337,1.294),(.092,.055,.067),dark)
    oval((s*.215,-1.38,1.295),(.049,.029,.039),'e9aa4c')
    oval((s*.208,-1.403,1.295),(.023,.011,.029),black)
    oval((s*.198,-1.413,1.313),(.009,.008,.009),'fff4c9')
    link((s*.13,-1.382,1.33),(s*.342,-1.252,1.416),.047,.062,fur)
    for j in range(3):
        shard((s*.32,-1.13,1.27-j*.09),(s*(.47-.029*j),-1.08,.96-j*.1),.124,fur)
    shard((s*.146,-1.53,1.04),(s*.143,-1.545,.916),.034,'f1ddb0')
    joint('Ear'+str(s),(s*.29,-.99,1.52),'Neck')
    oval((s*.33,-.99,1.574),(.144,.091,.157),chest)
    oval((s*.33,-1.059,1.574),(.094,.042,.105),dark)
    joint('Cheek'+str(s),(0,-1.1,1.2),'Neck')
joint('Jaw',(0,-1.16,1.06),'Neck')
oval((0,-1.413,.968),(.19,.235,.092),chest)
oval((0,-1.43,1.016),(.18,.217,.05),'351e26')
for side,s in [(-1,'L'),(1,'R')]:
    for front in [True,False]:
        x=.348*side;y=-.57 if front else .65
        label=('Joint_Arm' if front else 'Joint_Leg')+s
        joint(label,(x,y,1.18))
        oval((x,y,.923),(.266,.341,.534),fur if front else chest)
        knee=y+(.09 if front else -.095)
        link((x,y,.94),(x,knee,.49),.256,.18,chest,12)
        joint(('Fore' if front else 'Calf')+s,(x,knee,.56),label)
        link((x,knee,.61),(x,y,.164),.19,.133,dark,12)
        oval((x,y-.068,.138),(.188,.24,.135),chest)
        for j in range(-2,3):
            a=x+j*.066;d=y-.246+.012*j*j
            oval((a,d,.092),(.054,.096,.073),dark)
            shard((a,d-.062,.113),(a,d-.151,.036),.033,'d6b98b')
def pose(bone,title,t,side,draw,hit,angles,f):
    k=bone.name
    a,y,z=angles
    if title=='Fall' and k=='Spine':
        w=min(1.,max(0.,(t-.09)/.68));w=w*w*(3-2*w)
        bone.location=(.1*w,-.127*w-.085*sin(pi*w),0)
        bone.keyframe_insert(data_path='location',frame=f)
    if title=='Walk': a*=.68
    if title in ['Strike','Rush','Crush']:
        a=y=z=0.
        rear=title=='Crush'
        rush=title=='Rush'
        if k=='Spine':
            a=(-.82 if rear else .18 if rush else -.085)*draw+(.08 if rush else .12)*hit
            z=0 if rear or rush else -.22*draw+.28*hit
            bone.location=(0,(.345 if rear else -.08 if rush else .03)*draw-.06*hit,0)
            bone.keyframe_insert(data_path='location',frame=f)
        if k=='Neck':a=(.35 if rear else -.14)*draw+.19*hit
        if k=='Jaw':a=.68*draw+.21*hit
        if 'Arm' in k and (side<0 or rear or rush):
            a=(-.67 if rear else .32 if rush else -1.32)*draw-(.88 if rear else 1.18)*hit
            y=side*((.15 if rush else .62)*draw-.23*hit)
        if k.startswith('Fore') and (rear or side<0):a=-.36*draw+.28*hit
        if rush and 'Arm' in k:a=.25*draw-(.48+.38*side)*hit
        if rear and 'Arm' in k:y=side*(.66*draw+.19*hit)
        if 'Leg' in k:a=(.83 if rear else -.08)*draw+(.40 if rush else .12)*hit
    if snow and k=='Neck' and title=='Rush': a+=.21*draw-.15*hit
    return a,y,z
export(species,1.96,pose)
scene=b.context.scene;cam=scene.camera
scene.render.film_transparent=True
scene.render.resolution_x=scene.render.resolution_y=192
cam.location=(1.16,-4.,1.81)
cam.rotation_euler=(Vector((0,-1.15,1.27))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.ortho_scale=1.39
scene.render.use_stamp_filename = False
scene.render.filepath=str(root/'game/assets/faces'/(species+'.png'))
b.ops.render.render(write_still=True)
if '--review' in sys.argv and not snow:
    scene.render.film_transparent=False
    cam.location=(4,-3.3,2.)
    cam.rotation_euler=(Vector((0,-.2,1.1))-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=3.65
    scene.render.resolution_x=scene.render.resolution_y=320
    for name in ['Strike','Rush','Crush','Fall']:
        b.data.objects['Bear_Rig'].animation_data.action=b.data.actions[name]
        for frame in [13,19,25]:
            scene.frame_set(frame)
            scene.render.use_stamp_filename = False
            scene.render.filepath=str(root/'logs'/('Bear'+name+str(frame)+'.png'))
            b.ops.render.render(write_still=True)
