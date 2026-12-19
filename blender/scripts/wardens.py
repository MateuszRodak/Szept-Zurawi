"""Both sentries share the valley guardian's ribcage, skull and leg rig."""
from pathlib import Path
source=Path(__file__).with_name('bestiary.py').read_text()
exec(source.split("fur='445b78'")[0])
cream='f2ddb5';night='14142b'
torso=source.split("bone='ebd6ac'")[1].split("for j in range(3):shard")[0]
legs=source.rsplit("    joint('Joint_Leg'",1)[1].split("export('Bones'")[0]
legs="for k,s in [(-1,'L'),(1,'R')]:\n    joint('Joint_Leg'"+legs

def stance(p,title,t,side,draw,hit,angles,f):
    a,y,z=angles
    key=p.name
    if key=='Buckler':a=1.06 if title=='Guard' else .67*draw-.19*hit
    if key=='Sword':a=2.3*hit+1.6*draw
    if title in ['Thrust','Reach','Arc','Riposte','Hack','Strike']:
        sweep=title in ['Arc','Riposte']
        force=1.35 if title in ['Reach','Riposte'] else 1.
        if key=='Spine':
            a=(-.18*draw+.31*hit)*force
            y=(.92 if sweep else .31)*(draw-hit)*force
            p.location=(0,-.09*draw,-.57*hit*force)
            p.keyframe_insert(data_path='location',frame=f)
        if key=='Neck':a=.14*draw-.23*hit;y=-.28*(draw-hit)
        if key.startswith('Joint_Leg'):a=side*(.21*draw+.51*hit)
        if key=='Shaft':
            a=(.35 if title=='Reach' else .12)*draw-.32*force*hit
            y=.53*(draw-hit) if sweep else -(.31*force+.29)*hit
        if key=='Joint_ArmR':a=-1.98*draw-.96*hit;y=.19*draw
        if key=='Joint_ArmL':a=-.67*draw+.19*hit
    if title=='Fall' and key=='Spine':
        y=0;z=1.48*t
        p.location=(0,-.58*t,0)
        p.keyframe_insert(data_path='location',frame=f)
    if title=='Guard':
        if key=='Joint_ArmL':a=-1.06;z=-.35
        if key=='Joint_ArmR':a=-.48
        if key=='Spine':a=.11;y=.24
    return a,y,z

for spear in [False,True]:
    reset()
    bone='dbceae'
    jade='703748' if spear else '264966'
    exec("bone='dbceae'"+torso)
    if spear:
        band(0,2.117,.18,.015,.32,bronze)
        for k in [-1,1]:
            shard((k*.21,0,1.98),(k*.36,.12,2.38),.09,steel)
    else:
        for j in range(7):
            shard((0,j*.06-.15,2.045),(0,j*.096-.16,2.28-.015*j),.085,'457493')
    exec(legs)
    if spear: joint('Shaft',(0,0,1.45))
    for k,s in [(-1,'L'),(1,'R')]:
        if not spear:joint('Joint_Arm'+s,(k*.34,0,1.46))
        oval((k*.34,0,1.45),(.174,.19,.16),steel)
        band(k*.34,1.425,.19,.19,.057,bronze)
        elbow=(k*.44,-.15,1.14)
        palm=(.17,-.55,1.12) if spear and k<0 else (.32,-.12,1.12) if spear else (k*.36,-.31,.99)
        link((k*.34,0,1.42),elbow,.07,.045,bone)
        for dx in [-.034,.034]:
            link(Vector(elbow)+Vector((dx,0,0)),Vector(palm)+Vector((dx,0,0)),.028,.026,cream)
        oval(palm,(.091,.109,.094),steel)
        if spear: continue
        joint('Buckler' if k<0 else 'Sword',palm,'Joint_Arm'+s)
        if k<0:
            # Convex kite shield with a bronze spine, studs and enamel wings.
            outline=[(-.36,.27),(-.32,1.04),(.0,1.18),(.33,1.04),(.36,.27),(0,-.25)]
            for r,c,d in [(1,bronze,.44),(.92,jade,.48)]:
                cut([(-.35+x*r,.6+(z-.3)*r) for x,z in outline],c,-d,.038)
            for sign in [-1,1]:
                for j in range(3):
                    link((-.35,-.53,.81+j*.09),(-.35+sign*(.26-.03*j),-.53,1.11+j*.055),.026,.018,bronze)
                for z in [.72,1.3]:oval((-.35+sign*.27,-.53,z),(.031,.028,.031),cream)
            link((-.35,-.53,.23),(-.35,-.53,1.43),.027,.023,bronze)
            seal(-.35,-.56,.95,light)
        else:
            link((.36,-.31,.75),(.36,-.31,1.22),.04,.04,'592F29')
            link((.17,-.31,1.17),(.55,-.31,1.17),.04,.04,bronze)
            cut([(.29,1.18),(.28,1.88),(.36,2.08),(.44,1.88),(.43,1.18)],'96AABA',-.31,.027)
            link((.36,-.345,1.19),(.36,-.345,1.94),.018,.006,steel)
    if spear:
        def point(t):return (.32+.15*t,-.12+.43*t,1.12)
        link(point(1.7),point(-5.4),.045,.037,'784233')
        for t in [-5.4,-5.1,-.8,.26,1.5]:link(point(t),point(t+.16),.054,.054,bronze)
        link(point(-5.36),point(-5.74),.045,.155,steel,4)
        link(point(-5.74),point(-6.99),.155,.005,'BDD8DE',4)
        for j in range(3):shard(point(-5+j*.13),Vector(point(-5+j*.13))+Vector((.12,.34,-.42)),.059,jade)
    name='Pikeman' if spear else 'Bulwark'
    export(name,2.45,stance,['Idle','Walk','Guard','Hurt','Fall']+(['Thrust','Reach','Arc'] if spear else ['Strike','Hack','Riposte']))
    scene=b.context.scene;cam=scene.camera
    scene.render.film_transparent=True
    scene.render.resolution_x=scene.render.resolution_y=192
    cam.location=(1.1,-4.,2.15)
    cam.rotation_euler=(Vector((0,0,1.69))-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=1.37
    scene.render.use_stamp_filename = False
    scene.render.filepath=str(root/'game/assets/faces'/(name+'.png'))
    b.ops.render.render(write_still=True)
