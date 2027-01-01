"""Dolina Mgieł: three hand-shaped silhouettes, weighted rigid parts and authored poses."""
from pathlib import Path
import bpy as b, math
from mathutils import Vector
base=Path(__file__).parent
exec((base/'items.py').read_text().split('def make(i):')[0])
exec((base/'forge.py').read_text().split('def save(')[0])
from math import sin,cos,pi
def reset():
    global bones,parts,current
    b.ops.wm.read_factory_settings(use_empty=True)
    b.context.preferences.filepaths.save_version=0
    bones={};parts={};current=None
    joint('Spine',(0,0,.74),None)
def finish():
    if current:
        for obj in b.context.scene.objects:
            if obj.type=='MESH' and obj not in parts:parts[obj]=current
def joint(key,pos,parent='Spine'):
    global current
    finish()
    current=key
    bones[key]=(pos,parent)
def oval(p,r,c,angle=0):
    x,y,z=p
    o=gem(x,z,r[0],r[2],c,y,r[1]);o.rotation_euler.x=angle
    return o
def link(a,d,r,t,c,n=8):
    a=Vector(a);d=Vector(d)
    b.ops.mesh.primitive_cone_add(vertices=n,radius1=r,radius2=t,depth=(d-a).length,location=(d+a)/2)
    o=paint(b.context.object,c)
    o.rotation_euler=(d-a).to_track_quat('Z','Y').to_euler()
    return o
def shard(a,d,r,c):link(a,d,r,.004,c,5)
def ring(p,r,c,axis='y'):
    o=loop(p[0],p[2],r,c,p[1],.015)
    if axis=='x':o.rotation_euler=(0,pi/2,0)
def seal(x,y,z,c):
    jewel(x,z,y,c,.052)
def export(name,h,custom=None,actions=None):
    finish()
    scene=b.context.scene
    scene.unit_settings.system='METRIC'
    b.context.view_layer.update()
    # Group weights before merging geometry, to keep just one skinned mesh per creature.
    if name!='Wolf' and '--wolf-only' in __import__('sys').argv: return
    for o,key in parts.items():
        o.vertex_groups.new(name=key).add(list(range(len(o.data.vertices))),1.,'REPLACE')
    b.ops.object.select_all(action='SELECT')
    mesh=next(iter(parts))
    b.context.view_layer.objects.active=mesh
    b.ops.object.join()
    b.ops.object.transform_apply(location=True,rotation=True,scale=True)
    mesh.name=name+'_Skin'
    b.ops.object.armature_add(enter_editmode=True)
    arm=b.context.object;arm.name=name+'_Rig'
    arm.data.edit_bones.remove(arm.data.edit_bones[0])
    for key,(p,parent) in bones.items():
        bone=arm.data.edit_bones.new(key)
        bone.head=p
        bone.tail=Vector(p)+Vector((0,0,.32 if key=='Spine' else -.19))
        if parent:bone.parent=arm.data.edit_bones[parent]
    b.ops.object.mode_set(mode='OBJECT')
    arm.show_in_front=True
    mesh.parent=arm
    mesh.modifiers.new(name='Armature',type='ARMATURE').object=arm
    arm.animation_data_create()
    scene.frame_start=1;scene.frame_end=25
    wolf=name in ('Wolf','RimeWolf','Bear','RimeBear')
    clips=actions or ['Idle','Walk','Strike','Guard','Hurt','Fall',{'Wolf':'Pounce','Goblin':'Lunge','Bones':'Sweep','Foreman':'Bore','Bear':'Rush','Snowman':'Lance'}['Bear' if name=='RimeBear' else name],{'Wolf':'Maul','Goblin':'Cleave','Bones':'Pierce','Foreman':'Quake','Bear':'Crush','Snowman':'Burst'}['Bear' if name=='RimeBear' else name]]
    for title in clips:
        action=b.data.actions.new(title)
        action.use_fake_user=True
        arm.animation_data.action=action
        for frame in [1,5,9,13,16,19,22,25]:
            t=(frame-1)/24
            wave=sin(t*2*pi)
            # Contact is keyed at 75% of Strike, the server wind-up ends here.
            draw=min(1,t/.5)*max(0,min(1,(.75-t)/.25))
            hit=max(0,1-abs(t-.75)*4)
            for pose in arm.pose.bones:
                k=pose.name
                side=-1 if k.endswith('L') else 1
                front='Arm' in k
                a=y=z=0.
                if title=='Idle':
                    if k=='Spine':a=.023*wave
                    if k=='Neck':a=.055*wave;z=.14*wave
                    if k.startswith('Ear'):y=.11*wave*side
                    if k=='Tail':y=.25*wave
                    if k=='Jaw':a=.09+.07*wave
                if title=='Walk':
                    if k=='Spine':a=.047*cos(t*4*pi);z=.07*wave
                    if k.startswith('Joint'):a=wave*side*(.56 if front else -.54)
                    if k.startswith('Calf'):a=.68*max(0,side*wave)
                    if k.startswith('Fore'):a=-.44*max(0,-side*wave)
                    if k=='Tail':y=.34*wave
                    if k=='Neck':a=.08*wave
                if title=='Strike':
                    if k=='Spine':a=-.24*draw+.31*hit;z=(.32*draw-.38*hit) if not wolf else 0
                    if k=='Neck':a=-.26*draw+.34*hit
                    if k=='Jaw':a=.58*draw
                    if k.startswith('Joint_Arm'):
                        if wolf:a=.56*draw-.74*hit
                        elif side>0:
                            a=-(2.56 if name=='Bones' else 1.8)*draw-1.08*hit
                            y=-.75*draw+.5*hit
                        else:a=-.53*hit
                    if k.startswith('Fore'):a=-.34*draw
                    if k=='Tail':a=-.56*draw
                if title=='Pounce':
                    if k=='Spine':a=.31*draw-.23*hit
                    if k=='Neck':a=.16*draw+.23*hit
                    if k=='Jaw':a=.65*draw+.17*hit
                    if k.startswith('Joint'):a=(.44*draw-1.08*hit) if front else (-.72*draw+.94*hit)
                    if k.startswith('Calf'):a=.84*draw
                    if k.startswith('Fore'):a=-.86*draw+.23*hit
                    if k=='Tail':a=-.68*draw+.21*hit
                if title=='Lunge':
                    if k=='Spine':a=-.18*draw+.39*hit;z=.59*draw-.55*hit
                    if k=='Neck':z=-.35*draw+.2*hit
                    if k.startswith('Joint_Arm'):
                        a=(-1.19*draw-1.26*hit) if side>0 else (-.72*draw+.51*hit)
                        y=side*.15*draw
                    if k=='ForeR':a=-1.24*draw-.08*hit
                    if k.startswith('Joint_Leg'):a=.31*side*hit-.22*draw
                    if k.startswith('Calf'):a=.31*draw
                if title=='Sweep':
                    if k=='Spine':z=1.03*draw-1.12*hit;a=.19*draw
                    if k=='Neck':z=-.48*draw+.38*hit
                    if k.startswith('Joint_Arm'):a=-1.04*(draw+hit);y=side*(-1.16*draw+.52*hit)
                    if k=='ForeR':a=-.29*draw
                    if k.startswith('Joint_Leg'):y=side*.19*(draw+hit)
                if title=='Maul':
                    if k=='Spine':z=.46*draw-.51*hit;a=-.2*draw+.26*hit
                    if k=='Neck':z=.73*draw-.77*hit;a=-.46*draw+.26*hit
                    if k=='Jaw':a=.72*draw+.21*hit
                    if k.startswith('Joint'):a=side*(.29*draw-.32*hit)
                    if k=='Tail':y=-.91*draw+.69*hit
                if title=='Cleave':
                    if k=='Spine':a=-.49*draw+.62*hit;z=.16*draw-.18*hit
                    if k=='Neck':a=.37*draw-.16*hit
                    if k.startswith('Joint_Arm'):a=(-2.61*draw-.65*hit) if side>0 else (-1.68*draw+.44*hit)
                    if k.startswith('Fore'):a=-.6*draw
                    if k.startswith('Joint_Leg'):a=.34*side*hit-.42*draw
                    if k.startswith('Calf'):a=.74*draw
                if title=='Pierce':
                    if k=='Spine':z=.68*draw-.65*hit;a=.28*hit
                    if k=='Neck':z=-.52*draw+.37*hit
                    if k.startswith('Joint_Arm'):a=(-.26*draw-1.42*hit) if side>0 else (-1.24*draw+.53*hit)
                    if k=='ForeR':a=-1.52*draw
                    if k.startswith('Joint_Leg'):a=side*(.19*draw+.48*hit)
                    if k.startswith('Calf'):a=.37*draw
                if name=='Foreman' and title in ['Bore','Quake','Strike']:
                    slam=title=='Quake'
                    if k=='Spine':
                        a=(-.44 if slam else -.21)*draw+(.61 if slam else .29)*hit
                        z=(.04 if slam else .64 if title=='Bore' else -.59)*(draw-hit)
                    if k=='Neck':a=.25*draw-.31*hit
                    if k.startswith('Joint_Arm'):
                        if slam:a=-2.71*draw-.53*hit;y=side*.19*draw
                        elif title=='Bore':a=(-.38*draw-1.47*hit) if side>0 else (-1.22*draw+.46*hit)
                        else:a=-1.24*draw-1.14*hit;y=side*(1.16*draw-.56*hit)
                    if k.startswith('Fore'):a=-.86*draw-.13*hit
                    if k.startswith('Joint_Leg'):a=.33*side*hit-.26*draw
                    if k.startswith('Calf'):a=.53*draw
                if title=='Guard':
                    if k.startswith('Joint_Arm'):a=-1.05;y=side*.36
                    if k=='Neck':a=.23+.02*wave
                if title=='Hurt':
                    if k in ['Neck','Spine']:a=-.23*sin(pi*t)
                if title=='Fall' and wolf:
                    # Spine local Y is vertical; roll across the longitudinal axis.
                    roll=min(1.,max(0.,(t-.09)/.68))
                    roll=roll*roll*(3-2*roll)
                    fold=sin(pi*min(1.,t/.85))
                    if k=='Spine':
                        z=1.54*roll+.14*sin(pi*roll)
                        pose.location=(.12*roll,-.365*roll-.16*fold,0)
                        pose.keyframe_insert(data_path='location',frame=frame)
                    if k=='Neck':a=.36*roll+.32*fold;z=.14*roll
                    if k=='Jaw':a=.08*roll
                    if k.startswith('Ear'):a=-.68*roll
                    if k.startswith('Joint'):
                        a=(.49 if front else -.54)*fold+(.31 if front else -.4)*roll+side*.19*roll
                    if k.startswith('Fore'):a=-.83*fold-.34*roll
                    if k.startswith('Calf'):a=.97*fold+.67*roll
                    if k=='Tail':a=.32*roll;z=-.21*roll
                elif title=='Fall':
                    if k=='Spine':y=t*1.39
                    if k.startswith('Joint'):a=side*t*.6
                if custom:
                    a,y,z=custom(pose,title,t,side,draw,hit,(a,y,z),frame)
                pose.rotation_mode='XYZ'
                pose.rotation_euler=(a,y,z)
                pose.keyframe_insert(data_path='rotation_euler',frame=frame)
    if custom: arm.animation_data.action=b.data.actions["Idle"]
    scene.frame_set(1)
    b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models'/(name+'.blend')),compress=True)
    b.ops.export_scene.gltf(filepath=str(root/'game/assets'/(name+'.glb')),export_format='GLB',export_yup=True)
    scene.render.engine='CYCLES';scene.cycles.samples=6;scene.cycles.use_denoising=False
    scene.world=b.data.worlds.new('Studio');scene.world.color=(.23,.33,.41)
    for rot,power in [((.68,-.52,-.72),4),((-.98,.3,.2),2)]:
        b.ops.object.light_add(type='SUN',rotation=rot);b.context.object.data.energy=power
    b.ops.object.camera_add(location=(h*(1.9 if wolf else 1),-2*h,h*1.13))
    cam=b.context.object;scene.camera=cam
    cam.rotation_euler=(Vector((0,0,h*.46))-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.type='ORTHO';cam.data.ortho_scale=h*(1.73 if wolf else 1.23)
    scene.render.resolution_x=scene.render.resolution_y=480
    scene.render.use_stamp_filename = False
    scene.render.filepath=str(root/'blender/previews'/(name+'.png'))
    b.ops.render.render(write_still=True)
    if name=='Foreman':
        scene.render.film_transparent=True
        scene.render.resolution_x=scene.render.resolution_y=192
        cam.location=(.73,-3.,2.08)
        cam.rotation_euler=(Vector((0,0,1.73))-cam.location).to_track_quat('-Z','Y').to_euler()
        cam.data.ortho_scale=1.29
        scene.render.use_stamp_filename = False
        scene.render.filepath=str(root/'game/assets/faces/Foreman.png')
        b.ops.render.render(write_still=True)

fur='445b78';dark='213249';silver='8caaba';cream='f2ddb5';night='14142b';glow='ffb932'
snow_wolf='--snow-wolf' in __import__('sys').argv
if snow_wolf:
    fur,dark,silver,cream,glow='cadcea','586e89','f5fbff','fff6df','77f1ff'
reset()
oval((0,.03,.87),(.316,.804,.37),fur)
oval((0,-.38,.93),(.39,.46,.48),dark)
oval((0,-.535,.93),(.31,.38,.42),silver)
for k in [-1,1]:
    for j in range(5):
        y=-.54+.19*j
        shard((k*.241,y,1.08),(k*.32,y+.38,.82+.045*j),.135,fur if j%2 else dark)
    for j in range(3):
        shard((k*.12,-.68,1.03-j*.12),(k*.18,-.71,.69-j*.07),.13,cream)
for j in range(6):shard((0,-.5+j*.15,1.26-.03*j),(0,-.19+j*.15,1.53-.056*j),.122,dark)
joint('Tail',(0,.59,.94))
link((0,.56,.94),(0,1.05,.72),.107,.203,fur)
link((0,1.04,.72),(0,1.42,.49),.208,.133,dark)
shard((0,1.4,.51),(0,1.73,.65),.15,silver)
joint('Neck',(0,-.53,1.1))
oval((0,-.82,1.22),(.322,.365,.327),fur)
link((0,-.86,1.18),(0,-1.34,1.09),.208,.115,silver)
oval((0,-1.337,1.115),(.126,.096,.083),night)
for k in [-1,1]:
    eye=(k*.168,-1.111,1.278)
    oval(eye,(.087,.056,.055),dark)
    oval((k*.166,-1.152,1.277),(.045,.03,.03),glow)
    link((k*.08,-1.174,1.308),(k*.26,-1.071,1.38),.044,.068,dark)
    for j in range(3):
        shard((k*.235,-.9,1.24-j*.1),(k*(.44-j*.018),-.66,.99-j*.1),.115,silver if j else dark)
    shard((k*.125,-1.21,1.034),(k*.124,-1.224,.948),.026,cream)
joint('Jaw',(0,-.96,1.04),'Neck')
link((0,-.98,1.066),(0,-1.3,1.02),.137,.077,cream)
for k,s in [(-1,'L'),(1,'R')]:
    joint('Ear'+s,(k*.2,-.77,1.41),'Neck')
    shard((k*.197,-.755,1.408),(k*.285,-.666,1.79),.147,dark)
    shard((k*.2,-.835,1.44),(k*.277,-.709,1.729),.078,'b87975')
    for front in [True,False]:
        x=k*.211;y=-.435 if front else .47
        key='Joint_'+('Arm' if front else 'Leg')+s
        joint(key,(x,y,.89))
        knee=y+(.076 if front else -.15)
        oval((x,y,.72),(.155,.19,.28),fur)
        link((x,y,.74),(x,knee,.45),.148,.082,fur)
        joint(('Fore' if front else 'Calf')+s,(x,knee,.45),key)
        link((x,knee,.46),(x,y+.05,.265),.092,.07,dark)
        link((x,y+.05,.27),(x,y,.094),.07,.062,silver)
        oval((x,y-.043,.088),(.112,.165,.086),silver)
        for dx in [-.049,.049]:oval((x+dx,y-.163,.055),(.045,.057,.044),cream)
if snow_wolf:
    def bite(pose,title,t,side,draw,hit,angles,frame):
        if title!='DeepBite': return angles
        # Brace, expose the fangs, then snap the jaws at the server contact frame.
        k=pose.name
        if k=='Jaw': return (.84*draw,0,0)
        if k=='Neck': return (-.46*draw+.54*hit,0,.26*draw-.21*hit)
        if k=='Spine': return (-.16*draw+.22*hit,.1*hit,0)
        if k.startswith('Ear'): return (-.78*draw,0,0)
        if k.startswith('Joint_Arm'): return (.31*draw-.6*hit,0,0)
        if k.startswith('Fore'): return (-.41*draw,0,0)
        if k=='Tail': return (-.6*draw,.24*hit,0)
        return angles
    export('RimeWolf',1.91,bite,['Idle','Walk','Strike','Guard','Hurt','Fall','Pounce','Maul','DeepBite'])
    scene=b.context.scene
    scene.render.film_transparent=True
    scene.render.resolution_x=scene.render.resolution_y=256
    cam=scene.camera
    cam.location=(1.74,-4.2,2.18)
    cam.rotation_euler=(Vector((0,-.83,1.205))-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=1.28
    scene.render.filepath=str(root/'game/assets/faces/RimeWolf.png')
    b.ops.render.render(write_still=True)
    raise SystemExit(0)
porter=next((v.split('=')[1] for v in __import__('sys').argv if v.startswith('--porter=')),None)
if not porter: export('Wolf',1.91)

green='78a449';shade='40532b';nose='a3bf57';leather='69302a';copper='d48137'
reset()
oval((0,.026,.91),(.326,.27,.374),green)
oval((0,.074,1.084),(.389,.26,.255),shade)
band(0,.625,.36,.28,.3,leather,depth=.82)
band(0,.784,.35,.34,.11,night,depth=.84)
seal(0,-.28,.78,jade)
link((-.284,-.15,1.24),(.2,-.243,.8),.085,.06,leather)
oval((0,.332,1.1),(.29,.194,.31),leather)
for k in [-1,1]:
    link((k*.14,.43,.89),(k*.14,.47,1.33),.049,.049,copper)
    for j in range(3):shard((k*(.09+j*.076),-.19,.7),(k*(.145+j*.07),-.242,.43+.025*j),.08,hide)
if porter:
    rope='d9b677'
    box((0,.456,1.225),(.84,.5,.95),'533325')
    for j in range(5):
        box((0,.48,.88+j*.174),(.88,.52,.163),['9b542b','b67239'][j%2])
    for side in (-1,1):
        x=side*.29
        box((x,.48,1.25),(.073,.57,.97),'482a21')
        link((x,.51,1.65),(x,-.15,1.22),.049,.056,hide)
        link((x,-.15,1.22),(x,-.2,.78),.056,.042,hide)
        link((-x,.78,.85),(x,.78,1.66),.018,.018,rope)
        x=side*.5
        oval((x,.42,1.22),(.191,.225,.25),'bda065')
        link((x,.42,1.41),(x,.42,1.55),.046,.102,rope)
        ring((x,.61,1.22),.105,leather)
    if porter=='0':
        box((0,.46,1.94),(.68,.46,.43),'cb8542')
        for side in (-1,1): box((side*.225,.46,1.94),(.06,.49,.45),leather)
    if porter=='1':
        for side in (-1,1):
            x=.24*side
            oval((x,.5,1.93),(.27,.29,.34),'ac8954')
            link((x,.5,2.18),(x,.5,2.33),.047,.139,rope)
    z=[2.31,1.68,1.9][int(porter)]
    for j in range(3 if porter=='2' else 1):
        z0=z+j*.291
        fabric=['338783','a63926','d78928'][(int(porter)+j)%3]
        link((-.62,.47,z0),(.62,.47,z0),.166,.166,fabric,12)
        for side in (-1,1):
            link((.29*side,.47,z0),(.36*side,.47,z0),.18,.18,rope,12)
            ring((.625*side,.47,z0),.09,rope,'x')
joint('Neck',(0,-.099,1.16))
oval((0,-.204,1.456),(.362,.326,.343),green)
oval((0,-.396,1.325),(.261,.185,.176),shade)
oval((0,-.544,1.318),(.206,.054,.047),night)
link((0,-.466,1.536),(0,-.666,1.365),.086,.092,nose,6)
band(0,1.69,.325,.261,.113,red,-.202)
oval((0,-.18,1.745),(.259,.24,.122),leather)
for j in range(4):shard((0,-.32+.09*j,1.82),(.04,.04+.09*j,2.067-j*.048),.088,copper)
for k in [-1,1]:
    oval((k*.148,-.48,1.5),(.103,.061,.084),night)
    oval((k*.148,-.522,1.499),(.077,.044,.058),glow)
    oval((k*.141,-.563,1.5),(.02,.016,.044),night)
    link((k*.062,-.546,1.537),(k*.302,-.43,1.638),.051,.066,shade)
    shard((k*.142,-.553,1.269),(k*.166,-.602,1.397),.044,cream)
for k,s in [(-1,'L'),(1,'R')]:
    joint('Ear'+s,(k*.27,-.223,1.49),'Neck')
    cut([(k*.238,1.415),(k*.421,1.356),(k*.734,1.727),(k*.307,1.603)],green,-.242)
    cut([(k*.326,1.46),(k*.432,1.425),(k*.638,1.661)],'c17755',-.31,.012)
    ring((k*.434,-.297,1.36),.065,gold)
    joint('Joint_Arm'+s,(k*.335,0,1.14))
    oval((k*.38,0,1.14),(.177,.202,.176),leather)
    if k>0:
        band(.383,1.21,.219,.125,.18,iron)
        for j in [-1,0,1]:shard((.39,j*.11,1.268),(.516,j*.14,1.43),.045,cream)
    link((k*.372,0,1.09),(k*.423,0,.837),.121,.089,green)
    joint('Fore'+s,(k*.423,0,.84),'Joint_Arm'+s)
    link((k*.42,0,.858),(k*.361,-.117,.641),.108,.088,leather)
    band(k*.385,.721,.112,.112,.045,copper,-.086)
    oval((k*.36,-.09,.61),(.123,.14,.12),green)
    joint('Joint_Leg'+s,(k*.172,0,.58))
    link((k*.172,0,.57),(k*.226,-.093,.326),.131,.109,shade)
    joint('Calf'+s,(k*.226,-.093,.326),'Joint_Leg'+s)
    link((k*.226,-.093,.36),(k*.211,0,.107),.109,.083,leather)
    band(k*.222,.26,.121,.121,.068,copper,-.06)
    oval((k*.214,-.075,.104),(.14,.223,.105),hide)
if porter:
    def laden(pose,title,t,side,draw,hit,angles,frame):
        a,y,z=angles
        lean=.19*(1-t if title=='Fall' else 1)
        if pose.name=='Spine': a+=lean
        if pose.name=='Neck' or pose.name.startswith('Joint_Leg'): a-=lean
        return a,y,z
    export('Porter'+(porter if porter!='0' else ''),2.72,laden,
           ['Idle','Walk','Strike','Guard','Hurt','Fall','Lunge','Cleave'])
    if porter=='0':
        scene=b.context.scene
        scene.render.film_transparent=True
        scene.render.resolution_x=scene.render.resolution_y=256
        cam=scene.camera
        cam.location=(3.4,-3.3,2.6)
        cam.rotation_euler=(Vector((0,0,1.56))-cam.location).to_track_quat('-Z','Y').to_euler()
        cam.data.ortho_scale=2.35
        scene.render.filepath=str(root/'game/assets/faces/Porter.png')
        b.ops.render.render(write_still=True)
    raise SystemExit(0)
export('Goblin',2.03)

reset()
bone='ebd6ac';steel='37475b';bronze='b48442';light='6af4e1'
link((0,0,.81),(0,0,1.62),.062,.062,bone)
for j in range(5):band(0,1.01+j*.108,.089,.073,.065,cream)
band(0,.859,.316,.25,.274,steel,depth=.74)
band(0,.953,.33,.315,.089,bronze,depth=.77)
seal(0,-.255,.95,light)
for k in [-1,1]:
    for j in range(4):
        z=1.145+j*.091;x=.198+.025*j
        pts=[(0,.04,z),(k*x,.056,z+.015),(k*x,-.085,z-.023),(k*.104,-.158,z-.043),(k*.044,-.165,z-.01)]
        for a,d in zip(pts,pts[1:]):link(a,d,.029,.028,bone,6)
    cut([(k*.032,.897),(k*.195,.903),(k*.17,.49),(k*.048,.382)],jade,-.209,.021)
    cut([(k*.215,.91),(k*.316,.91),(k*.394,.585),(k*.24,.522)],steel,-.122,.05)
link((0,-.17,1.105),(0,-.17,1.49),.052,.035,cream)
band(0,1.508,.208,.28,.14,steel,depth=.77)
joint('Neck',(0,0,1.531))
oval((0,-.033,1.798),(.247,.229,.264),bone)
oval((0,-.127,1.688),(.169,.146,.119),cream)
for k in [-1,1]:
    oval((k*.107,-.237,1.794),(.084,.035,.08),night)
    oval((k*.103,-.264,1.792),(.032,.014,.028),light)
    link((k*.024,-.256,1.826),(k*.186,-.197,1.892),.033,.042,bone)
    oval((k*.179,-.169,1.707),(.056,.076,.061),bone)
shard((0,-.271,1.697),(0,-.258,1.763),.039,night)
for j in range(-3,4):box((j*.034,-.25,1.624),(.027,.056,.069),bone)
band(0,1.966,.29,.198,.208,steel,-.036)
band(0,1.889,.31,.31,.05,bronze,-.036)
seal(0,-.34,1.92,light)
for j in range(3):shard((0,j*.085,2.01),(0,.3+j*.096,2.275-j*.05),.09,jade)
for k,s in [(-1,'L'),(1,'R')]:
    joint('Joint_Arm'+s,(k*.34,0,1.46))
    oval((k*.356,0,1.465),(.191,.204,.156),steel)
    band(k*.36,1.432,.207,.204,.065,bronze)
    if k<0:
        for j in [-1,0,1]:shard((-.39,j*.1,1.54),(-.535,j*.152,1.752),.061,bronze)
    link((k*.352,0,1.407),(k*.387,0,1.135),.059,.05,bone)
    oval((k*.387,0,1.129),(.076,.073,.079),bone)
    joint('Fore'+s,(k*.387,0,1.135),'Joint_Arm'+s)
    for dx in [-.038,.038]:link((k*.387+dx,0,1.13),(k*.351+dx,-.051,.938),.026,.025,cream)
    band(k*.357,1.003,.083,.101,.125,steel,-.029)
    band(k*.354,.951,.089,.089,.036,bronze,-.046)
    oval((k*.35,-.054,.912),(.082,.074,.091),bone)
    joint('Joint_Leg'+s,(k*.17,0,.829))
    link((k*.17,0,.802),(k*.173,0,.48),.072,.048,bone)
    oval((k*.17,0,.471),(.087,.087,.089),bone)
    joint('Calf'+s,(k*.17,0,.47),'Joint_Leg'+s)
    for dx in [-.028,.028]:link((k*.17+dx,0,.47),(k*.17+dx,0,.12),.026,.021,cream)
    band(k*.17,.221,.092,.117,.24,steel)
    band(k*.17,.344,.12,.12,.043,bronze)
    oval((k*.17,-.05,.084),(.112,.192,.086),steel)
export('Bones',2.28)
