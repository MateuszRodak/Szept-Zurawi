from pathlib import Path
exec(Path(__file__).with_name('couriers.py').read_text().split('def finish_body')[0])
from mathutils import Euler, Matrix
start()
skin='c68261';hair='402438';eye='47a594';coat='157375';trim='eab864';boot='432538';linen='eed3a0'
s=b.context.scene
s.unit_settings.system='METRIC'
b.context.preferences.filepaths.save_version=0
s.frame_start=1;s.frame_end=25
b.ops.object.armature_add(enter_editmode=True)
rig=b.context.object
rig.name='Reed'
ed=rig.data.edit_bones
ed.remove(ed[0])
def bone(k,p,q,parent=None):
    a=ed.new(k);a.head=p;a.tail=q
    if parent:a.parent=ed[parent]
bone('Hips',(0,0,.91),(0,0,1.05))
bone('Spine',(0,0,1.05),(0,0,1.24),'Hips')
bone('Chest',(0,0,1.24),(0,0,1.45),'Spine')
bone('Neck',(0,0,1.45),(0,0,1.54),'Chest')
bone('Head',(0,0,1.54),(0,0,1.79),'Neck')
sides=[(-1,'R'),(1,'L')]
for d,k in sides:
    bone('Thigh'+k,(d*.101,0,.91),(d*.106,-.025,.51),'Hips')
    bone('Shin'+k,(d*.106,-.025,.51),(d*.11,0,.106),'Thigh'+k)
    bone('Foot'+k,(d*.11,0,.106),(d*.11,-.185,.045),'Shin'+k)
    bone('Collar'+k,(0,0,1.39),(.202*d,0,1.4),'Chest')
    bone('Arm'+k,(.202*d,0,1.4),(.28*d,.025,1.115),'Collar'+k)
    bone('Elbow'+k,(.28*d,.025,1.115),(.295*d,-.04,.862),'Arm'+k)
    bone('Hand'+k,(.295*d,-.04,.862),(.295*d,-.06,.74),'Elbow'+k)
    for i in range(5):
        y=-.076+i*.019
        bone('Digit%d'%i+k,(d*.295,y,.802),(d*.27,y-.01,.748),'Hand'+k)
bone('Grip',(-.282,-.065,.798),(-.282,-.065,.918),'HandR')
b.ops.object.mode_set(mode='OBJECT')
rig.show_in_front=True
objects=[]
def bind(o,key):
    objects.append(o)
    for v in o.data.vertices:
        z=(o.matrix_basis@v.co).z
        weights={key:1} if isinstance(key,str) else {key[0]:1}
        if not isinstance(key,str):
            for h,width,name in key[1:]:
                t=max(0,min(1,(z-h)/width+.5));t=t*t*(3-2*t)
                if t:weights={a:w*(1-t) for a,w in weights.items()};weights[name]=t
        for a,w in weights.items():
            if w>0:(o.vertex_groups.get(a) or o.vertex_groups.new(name=a)).add([v.index],w,'REPLACE')
    for f in o.data.polygons:f.use_smooth=True
    return o
def form(key,c,rows,fold=0):
    v=[];f=[];n=32
    for j,(z,x,y,w,r) in enumerate(rows):
        for i in range(n):
            t=i*2*pi/n;u=1+fold*cos(t*8+.4*z)
            v.append((x+w*u*cos(t),y+r*u*sin(t),z))
            m=j*n+i;a=j*n+(i+1)%n
            if j:f.append((m-n,a-n,a,m))
    f.extend([tuple(reversed(range(n))),tuple(range(len(v)-n,len(v)))])
    mesh=b.data.meshes.new(key if isinstance(key,str) else key[0]);mesh.from_pydata(v,[],f)
    o=b.data.objects.new(mesh.name,mesh);s.collection.objects.link(o)
    bind(paint(o,c),key)
def bead(k,p,size,c):return bind(oval(p,size,c),k)
def line(k,p,q,r,t,c):return bind(link(p,q,r,t,c,12),k)
trunk=['Hips',(1.05,.2,'Spine'),(1.24,.2,'Chest')]
form(trunk,coat,[(z,0,0,w,r) for z,w,r in [(.79,.198,.148),(.86,.194,.141),(.95,.173,.129),(1.04,.151,.117),(1.12,.156,.121),(1.22,.184,.131),(1.32,.204,.137),(1.385,.216,.12),(1.42,.19,.107),(1.46,.08,.079)]],.026)
for z,w,r,h,c in [(.79,.202,.152,.025,trim),(1,.176,.141,.079,boot),(1.07,.166,.133,.012,trim),(1.395,.217,.151,.084,'ae4231'),(1.456,.15,.13,.048,'cb5437')]:
    form(trunk,c,[(z,0,0,w,r),(z+h*.5,0,0,w+.006,r+.005),(z+h,0,0,w*.96,r*.98)],.018)
line('Neck',(0,0,1.42),(0,0,1.6),.079,.066,skin)
form('Head',skin,[(z,0,y,w,r) for z,y,w,r in [(1.513,-.067,.035,.041),(1.535,-.046,.075,.075),(1.568,-.024,.098,.097),(1.61,-.012,.119,.112),(1.645,-.009,.122,.109),(1.686,0,.123,.123),(1.734,.006,.119,.113),(1.786,.014,.084,.085),(1.81,.014,.036,.038)]])
form('Head',skin,[(1.587,0,-.119,.014,.01),(1.596,0,-.127,.021,.022),(1.61,0,-.123,.013,.021),(1.664,0,-.109,.011,.01)])
bead('Head',(0,-.122,1.565),(.029,.005,.005),'833d42')
bead('Head',(0,.04,1.708),(.139,.134,.134),hair)
for d,k in sides:
    bead('Head',(d*.118,0,1.61),(.024,.022,.042),skin)
    bead('Head',(d*.127,-.015,1.58),(.009,.009,.017),trim)
    x=d*.052
    for y,w,r,c in [(-.107,.029,.014,'f7e6cc'),(-.118,.013,.014,eye),(-.124,.007,.01,'211629')]:
        bead('Head',(x,y,1.637),(w,.009,r),c)
    bead('Head',(x+.004,-.133,1.642),(.003,.002,.003),'ffffff')
    line('Head',(.024*d,-.121,1.663),(.085*d,-.094,1.673),.008,.005,hair)
    for i in range(6):
        a=i*.49
        line('Head',(.06*d,-.012,1.794),(.127*d*sin(a+.45),-.123*cos(a+.45),1.69-.16*sin(a)),.067,.012,hair)
    x=.107*d
    leg=['Foot'+k,(.11,.07,'Shin'+k),(.51,.19,'Thigh'+k),(.93,.18,'Hips')]
    form(leg,'30354a',[(z,x,y,w,r) for z,y,w,r in [(.22,0,.052,.059),(.4,0,.067,.068),(.46,-.016,.063,.071),(.5,-.025,.069,.077),(.54,-.023,.074,.081),(.59,-.009,.077,.082),(.69,0,.091,.1),(.81,0,.096,.112),(.935,0,.083,.086)]],.025)
    form(leg,boot,[(z,x,y,w,r) for z,y,w,r in [(.021,-.054,.071,.148),(.068,-.054,.071,.145),(.09,-.028,.065,.114),(.115,0,.063,.084),(.145,0,.06,.073),(.24,0,.073,.078),(.34,0,.079,.084),(.39,0,.077,.078)]])
    for z in [.17,.33,.376]:
        line('Shin'+k,(x,0,z),(x,0,z+.018),.085,.085,trim if z>.36 else '944838')
    arm=['Hand'+k,(.862,.06,'Elbow'+k),(1.115,.15,'Arm'+k),(1.414,.15,'Collar'+k)]
    form(arm,linen,[(z,d*a,y,r,r*1.12) for z,a,y,r in [(.84,.295,-.04,.039),(.94,.294,-.026,.052),(1.04,.287,.009,.066),(1.085,.28,.021,.067),(1.115,.28,.025,.059),(1.15,.269,.02,.061),(1.23,.25,0,.077),(1.34,.213,0,.087),(1.395,.203,0,.086),(1.439,.19,0,.057),(1.45,.177,0,.015)]],.038)
    form(arm,boot,[(.86,d*.295,-.04,.05,.055),(.95,d*.29,-.019,.063,.069),(1.047,d*.283,.012,.075,.08)])
    bead('Arm'+k,(d*.209,0,1.389),(.101,.123,.079),coat)
    bead('Hand'+k,(d*.295,-.05,.812),(.036,.049,.067),skin)
    for i in range(5):
        y=-.076+i*.019
        line('Digit%d'%i+k,(d*.295,y,.802),(d*(.257 if i==0 else .278),y-.012,.756+.004*abs(i-2)),.013,.01,skin)
main_body=objects;objects=[]
# Split mantle with gilt crane embroidery
form(trunk,'a23431',[(.72,0,.198,.215,.025),(.88,0,.179,.205,.038),(1.12,0,.15,.181,.031),(1.36,0,.125,.202,.038),(1.43,0,.08,.16,.038)],.07)
for d,k in sides:
    for j in range(3):
        line('Chest',(0,.189,1.208-j*.015),(.15*d,.181,1.321-j*.038),.011,.002,trim)
line('Chest',(0,.192,1.17),(0,.19,1.294),.015,.007,linen)
line('Chest',(0,.19,1.294),(.045,.19,1.282),.008,.001,trim)
cape_parts=objects;objects=main_body
line('Chest',(-.179,-.104,1.396),(.158,-.123,1.065),.026,.029,boot)
bead('Hips',(.16,-.098,.963),(.084,.057,.093),'8b4430')
bead('Hips',(.16,-.151,.979),(.021,.012,.021),trim)
line('Head',(.101,.01,1.697),(.202,.068,1.947),.008,.002,trim)
for i in range(6):
    bead('Head',(.125+i*.014,.024+i*.008,1.759+i*.031),(.029,.012,.052),linen).rotation_euler.y=.53
b.ops.object.select_all(action='DESELECT')
for o in objects:o.select_set(True)
b.context.view_layer.objects.active=objects[0]
b.ops.object.join()
mesh=b.context.object;mesh.name='Kurier'
mesh.parent=rig
mesh.modifiers.new(name='Skin',type='ARMATURE').object=rig
for code,name in [(skin,'Skin'),(hair,'Hair'),(eye,'Iris'),(coat,'Tunic')]:b.data.materials[code].name=name
mesh.shape_key_add(name="Basis")
jaw=mesh.shape_key_add(name="Jaw")
locks=mesh.shape_key_add(name="Locks")
for poly in mesh.data.polygons:
    name=mesh.data.materials[poly.material_index].name
    for i in poly.vertices:
        x,y,z=mesh.data.vertices[i].co
        if name=='Skin' and 1.51<z<1.625:
            jaw.data[i].co=(x*(1+.26*(1.625-z)/.115),y,z-.017*(1.625-z)/.115)
        if name=='Hair':
            strength=max(0,1.738-z)*min(1,max(0,(y+.105)*10))
            locks.data[i].co=(x*1.07,y+strength*.5,z-strength*1.52)
exec(Path(__file__).with_name('wardrobe.py').read_text())
rig.animation_data_create()
def mining_pose(t):
    # Frame, shaft pitch, reach, height, lateral shift, torso load.
    keys=[(0,1.04,.46,1.19,-.06,.22),(6,1.79,.42,1.55,-.12,.02),
          (10,2.38,.29,1.79,-.14,-.24),(12,2.24,.36,1.76,-.12,-.17),
          (14,1.42,.55,1.51,-.08,.38),(15,.49,.59,1.09,-.03,.96),
          (16,.64,.56,1.12,-.03,1.),(18,.57,.54,1.09,-.04,.84),
          (21,.75,.49,1.11,-.05,.51),(24,1.04,.46,1.19,-.06,.22)]
    for a,z in zip(keys,keys[1:]):
        if t*24<=z[0]:
            u=(24*t-a[0])/(z[0]-a[0])
            return [x+(y-x)*u for x,y in zip(a[1:],z[1:])]

for name in 'AxeIdle AxeWalk AxeRun AxeSprint AxeBack AxeLeft AxeRight AxeTurn AxeJump AxeFall AxeLand AxeDodge AxeHurt AxeStrike AxeSmash Idle Bandage Walk Run Sprint Back Left Right Turn Jump Fall Land Dodge Guard Hurt Death Greet Gather Draw Sheathe Slash Reverse Thrust Cleave Great Heavy Mine Chop Pick Skin CastLine TendLine Reel Work'.split():
    axe=name.startswith('Axe')
    action=name[3:] if axe else name
    clip=b.data.actions.new(name);clip.use_fake_user=True
    rig.animation_data.action=clip
    for frame in range(1,26,1 if axe or action=='Mine' else 2):
        t=(frame-1)/24;w=sin(t*2*pi);pulse=sin(t*pi);rise=sin(t*pi/2)**2
        a={'Chest':(.026*w,0,0),'Head':(-.018*w,0,.044*w)}
        dz=.005*w;dx=0
        for d,k in sides:
            u=w*d;lift=max(0,cos(t*2*pi)*d);leg=shin=foot=ab=0
            arm=-.1;el=-.23;wide=-d*.06
            if action in ['Walk','Run','Sprint','Back','Left','Right','Turn']:
                pace={'Walk':.46,'Run':.72,'Sprint':.91,'Back':-.42}.get(action,.26)
                dz=.046*abs(w)-.033;dx=.026*w
                leg=-pace*u-.29*lift;shin=lift*abs(pace)*1.48;foot=-(leg+shin)*.78
                arm=pace*u*.83;el=-.21-abs(pace)*.49
                if action in ['Left','Right']:ab=.39*w*(1 if action=='Right' else -1)
                a['Hips']=(0,.051*w,-.12*w);a['Chest']=(abs(pace)*.23,0,.24*w)
            elif action in ['Jump','Fall','Land','Gather','Dodge','Death']:
                v=rise if action=='Death' else (pulse if action in ['Gather','Dodge','Land'] else .66)
                leg=-v*(.83+.18*d);shin=1.42*v;foot=-.51*v;dz=-.217*v
                arm=-.85*v;el=-.52*v
                a['Spine']=(v*(.97 if action=='Gather' else .42),0,0)
                if action=='Dodge':dx=.12*pulse;a['Chest']=(.2*v,-.65*v,0)
                if action=='Death':a['Hips']=(-1.54*v,0,0);dz=-.759*v;leg=shin=0
            elif action=='Mine':
                angle,reach,height,shift,load=mining_pose(t)
                bend=.14+.25*load
                leg=-bend;shin=2*bend;foot=-bend
                dz=-.83*(1-cos(bend));dx=.043*load-.017
                a['Hips']=(.07*load,0,.12*load-.06)
                a['Spine']=(.24*load,0,.16*load-.1)
                a['Chest']=(.13*load,.05*load,.13*load-.07)
                a['Collar'+k]=(-.12*load,0,-.11*d*load)
                a['Head']=(.14-.34*load,0,.2-.35*load)
            elif action in ['Chop','Work']:
                hit=sin(pi*t)**2
                swing=sin(pi*t*2)
                leg=-.29*hit;shin=.44*hit;foot=-.15*hit;dz=-.07*hit
                arm=-.68-.71*swing-.16*(1-hit);el=-.64-.37*swing
                if action=='Work':arm=-.52-.26*swing;el=-.65-.22*swing
                wide=-d*.19
                a['Spine']=(.04+.56*hit if action!='Work' else .18,0,.16*swing)
                a['Hips']=(.046*hit,.02*swing,.11*swing)
                a['Head']=(.12,0,-.08*swing)
            elif action in ['Pick','Skin']:
                leg=-1.24+.16*d;shin=1.84;foot=-.60;dz=-.39
                a['Spine']=(.88+.09*w,0,.11*w);a['Head']=(.25,0,0)
                arm=-.95+.13*w;el=-.28-.16*pulse;wide=-d*.12
            elif action in ['CastLine','TendLine','Reel']:
                cast=sin(pi*t) if action=='CastLine' else (rise if action=='Reel' else 0)
                arm=-.41-.72*cast;el=-.81-.32*cast-.09*w;wide=-d*.22
                a['Spine']=(.09-.13*cast,0,-.15*cast)
                a['Head']=(.09+.05*w,0,0)
            elif action=='Bandage':
                bend=sin(pi*t)**.38
                arm=-(.55+.11*d)*bend;el=-1.24*bend
                wide=d*(.59+.09*w)*bend
                a['Head']=(.45*bend,0,.08*w)
                a['Chest']=(.16*bend,0,.12*w)
                a['Hand'+k]=(.32*sin(6*pi*t),d*.2*bend,.2*w)
            elif action=='Guard':
                arm=-.88 if d>0 else -.24;el=-.69 if d>0 else -.34
                wide=.13 if d>0 else .19
                leg=-.32;shin=.54;dz=-.045;a['Chest']=(.095,0,-.18)
            elif action=='Hurt':a['Chest']=(-.51*pulse,.12*pulse,.15*pulse)
            elif action in ['Greet','Draw','Sheathe'] and d<0:
                arm=-1.33*pulse;el=-1.13*pulse;wide=.36*w
            elif action in ['Slash','Reverse','Thrust','Cleave','Great','Heavy']:
                # Frame 13 is contact. Lead with the pelvis, then follow through.
                prep=sin(min(1,t*2)*pi);strike=sin(pi*t)**4
                sign=-1 if action=='Reverse' else 1
                arc=sign*(sin(t*2*pi)*pulse)
                across=action in ['Slash','Reverse']
                heavy=action in ['Great','Heavy','Cleave']
                a['Hips']=(.055*strike,.032*arc,-.37*arc)
                a['Spine']=(.09*strike,0,-.21*arc)
                a['Chest']=(.09*strike-.12*prep,.095*arc,-.31*arc)
                a['Head']=(-.13*strike,0,.54*arc)
                leg=-.38*pulse+d*.21*strike;shin=.52*pulse;dz=-.062*pulse;dx=-.048*arc
                if d<0 or action=='Great':
                    arm=-1.06*strike-(2.22 if heavy else .84)*prep-.35*max(0,-w)
                    el=-.25-.64*prep-.16*max(0,-w)
                    wide=.68*arc if across else d*(.42*strike+.36*prep) if action=='Great' else .04
                    if action=='Thrust':arm=-1.28*strike+.32*prep;el=-.13-.91*prep
                    a['Collar'+k]=(-.08*pulse,0,-.14*arc)
                    a['Hand'+k]=(.14*prep-.16*strike,.21*arc,.16*arc)
                else:arm=.41*strike;wide=-.42*pulse
            if axe:
                hit=action in ('Strike','Smash')
                smash=action=='Smash'
                load=sin(pi*min(t*2,1))**2 if hit else 0
                impact=sin(pi*t)**6 if hit else 0
                sweep=sin(2*pi*t)*pulse if hit else 0
                arm=-.42-.048*w-1.42*load-.48*impact
                el=-.86-.24*load+.22*impact
                wide=d*(.37+.18*impact)
                a['Collar'+k]=(-.07*impact,0,-.14*sweep)
                if hit:
                    leg=-.2-.21*impact+d*.17*impact
                    shin=.29+.42*impact
                    foot=-leg-shin
                    dz=-.04-.077*impact
                    dx=-.066*sweep
                    a['Hips']=(.065*impact,0,-.4*sweep)
                    a['Spine']=(.18*impact-.09*load,0,-.2*sweep)
                    a['Chest']=(.13*impact,.12*sweep,-.36*sweep)
                    a['Head']=(-.25*impact,0,.49*sweep)
            a.update({'Thigh'+k:(leg,ab,0),'Shin'+k:(shin,0,0),'Foot'+k:(foot,0,0),'Arm'+k:(arm,wide,0),'Elbow'+k:(el,0,0)})
        for key,angles in a.items():
            p=rig.pose.bones[key];q=p.bone.matrix_local.to_quaternion()
            p.rotation_quaternion=q.inverted()@Euler(angles).to_quaternion()@q
            p.keyframe_insert(data_path='rotation_quaternion',frame=frame)
        p=rig.pose.bones['Hips'];p.location=(dx,dz,0);p.keyframe_insert(data_path='location',frame=frame)
    # Sample the animated prop path in rig space, then bake its moving frame.
    frames=[]
    for f in range(1,26):
        s.frame_set(f)
        t=(f-1)/24
        hand=rig.pose.bones['HandR']
        origin=hand.matrix@hand.bone.matrix_local.inverted()@Vector((-.282,-.065,.798))
        arc=sin(2*pi*t)*sin(pi*t)
        if axe:
            if action in ('Strike','Smash'):
                tilt=.82*(1-sin(pi*t)**4)+1.54*arc
                axis=Vector((.28*(1-sin(pi*t)**4)+(.11 if action=='Smash' else .94)*arc,-cos(tilt),sin(tilt)))
            else:axis=Vector((.28,-cos(.82),sin(.82)))
        elif action=='Mine':
            angle,reach,height,shift,load=mining_pose(t)
            origin=Vector((shift,-reach,height))
            axis=Vector((.04,-cos(angle),sin(angle)))
        elif action in ['Chop','Work']:
            angle=.46*cos(2*pi*t)+.06
            if action=='Work':angle=.32*cos(2*pi*t)
            axis=Vector((.12,-cos(angle),sin(angle)))
        elif action in ['CastLine','TendLine','Reel']:
            lift=1.37*sin(pi*t)**2 if action=='CastLine' else (.92*t if action=='Reel' else .03*sin(2*pi*t))
            axis=Vector((0,-cos(.35+lift),sin(.35+lift)))
        elif action in ['Pick','Skin']:axis=Vector((.2*sin(t*2*pi),-.94,-.43))
        elif action in ['Slash','Reverse']:
            axis=Vector(((-1 if action=='Slash' else 1)*arc*1.63,-1,.19+.42*arc))
        elif action in ['Cleave','Great','Heavy']:
            axis=Vector((-.13,-1,1.9*arc+.15))
        elif action=='Thrust':axis=Vector((.12,-1,.08))
        else:
            axis=hand.matrix.to_3x3()@hand.bone.matrix_local.to_3x3().inverted()@Vector((-.18,-1,.13))
        axis.normalize()
        if axe or action=='Mine':
            # Put both hand targets inside the common reach of the two arms.
            for repeat in range(6):
                for side,offset in [('L',-.196 if axe else -.104),('R',0.)]:
                    shoulder=rig.pose.bones['Arm'+side].head
                    delta=origin+axis*offset-shoulder
                    if delta.length>.585:origin-=delta.normalized()*(delta.length-.585)
        frames.append((origin,axis.copy()))
    last=None
    for j,(origin,axis) in enumerate(frames):
        s.frame_set(j+1)
        def tip(n):
            pos,v=frames[max(0,min(n,24))]
            return pos+v*.78
        edge=Vector((0,-axis.z,axis.y)) if action=='Mine' else Vector((0,0,-1))
        if action in ['Slash','Reverse','Cleave','Heavy','Great','Strike','Smash']:
            tangent=tip(j+1)-tip(j-1)
            weight=max(0,min(1,(6-abs(j-12))*.4))
            fallback=Vector((1 if action=='Slash' else -1,0,0)) if action in ['Slash','Reverse'] else edge
            edge=fallback.lerp(tangent.normalized(),weight)
        normal=edge.cross(axis).normalized()
        basis=Matrix((axis.cross(normal),axis,normal)).transposed()
        if axe or action=='Mine':
            for d,side in sides:
                target=origin-axis*((.196 if axe else .104) if d==1 else 0.)
                upper,lower,palm=[rig.pose.bones[n+side] for n in ('Arm','Elbow','Hand')]
                local=palm.bone.matrix_local.inverted()@Vector((d*.282,-.065,.798))
                shoulder=upper.head.copy()
                unit=(target-shoulder).normalized()
                dist=(target-shoulder).length
                fore=lower.length+local.length
                proj=(dist**2+upper.length**2-fore**2)/(2*dist)
                pole=Vector((d,.22,-.72))
                elbow=shoulder+unit*proj+(pole-unit*pole.dot(unit)).normalized()*max(0,upper.length**2-proj**2)**.5
                for joint,dest in [(upper,elbow),(lower,target),(palm,target)]:
                    end=joint.matrix@local if joint==palm else joint.tail
                    delta=(end-joint.head).rotation_difference(dest-joint.head)
                    joint.matrix=Matrix.Translation(joint.head)@delta.to_matrix().to_4x4()@joint.matrix.to_quaternion().to_matrix().to_4x4()
                    joint.keyframe_insert(data_path='rotation_quaternion',frame=j+1)
                    b.context.view_layer.update()
        grip=rig.pose.bones['Grip']
        parent=grip.parent
        rest=parent.matrix@parent.bone.matrix_local.inverted()@grip.bone.matrix_local
        q=rest.to_quaternion().inverted()@basis.to_quaternion()
        if last and q.dot(last)<0:q.negate()
        last=q.copy()
        grip.rotation_quaternion=q
        grip.keyframe_insert(data_path='rotation_quaternion',frame=j+1)
        if action in ['Great','Chop','CastLine','TendLine','Reel']:
            # Bake the support hand to the moving prop with a two-link arm solve.
            target=origin-axis*(.196 if axe else .104)
            upper,lower,palm=[rig.pose.bones[n+'L'] for n in ('Arm','Elbow','Hand')]
            shoulder=upper.head.copy()
            arm_len=upper.length
            fore_len=lower.length+.064
            unit=(target-shoulder).normalized()
            dist=min(arm_len+fore_len-.001,max(.12,(target-shoulder).length))
            reach=(dist**2+arm_len**2-fore_len**2)/(2*dist)
            pole=Vector((1,.16,-.6))
            elbow=shoulder+unit*reach+(pole-unit*pole.dot(unit)).normalized()*max(0,arm_len**2-reach**2)**.5
            for joint,dest in [(upper,elbow),(lower,target),(palm,target)]:
                delta=(joint.tail-joint.head).rotation_difference(dest-joint.head)
                joint.matrix=Matrix.Translation(joint.head)@delta.to_matrix().to_4x4()@joint.matrix.to_quaternion().to_matrix().to_4x4()
                joint.keyframe_insert(data_path='rotation_quaternion',frame=j+1)
                b.context.view_layer.update()
rig.animation_data.action=b.data.actions['Idle']
s.frame_set(1)
b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models/Reed.blend'),compress=True)
b.ops.export_scene.gltf(filepath=str(root/'game/assets/Reed.glb'),export_format='GLB',export_yup=True)
for piece in s.objects:
    if piece.name.startswith('Wear'):piece.hide_render=True
s.render.engine='CYCLES';s.cycles.samples=6;s.cycles.use_denoising=True
s.world=b.data.worlds.new('Studio');s.world.color=(.22,.3,.38)
for rot,power in [((.68,-.52,-.72),4),((-.98,.3,.2),2)]:
    b.ops.object.light_add(type='SUN',rotation=rot);b.context.object.data.energy=power
b.ops.object.camera_add(location=(1.95,-4.8,2.2))
cam=b.context.object;s.camera=cam
cam.rotation_euler=(Vector((0,0,1))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=2.15
s.render.resolution_x=s.render.resolution_y=640
s.render.use_stamp_filename = False
s.render.filepath=str(root/'blender/previews/Reed.png');b.ops.render.render(write_still=True)
