"""Small woodland unicorn with a jointed pony silhouette and independent hoof poses."""
from pathlib import Path
exec((Path(__file__).parent / "bestiary.py").read_text().split("fur='445b78'")[0])

reset()
ivory, shade, muzzle, hoof = 'e6d7bf', 'b5a2a3', 'c5a5a2', '4c4557'
mane, highlight, gold = '786a99', 'c1abcc', 'eaca88'
oval((0,.13,.86),(.29,.64,.34),ivory)
oval((0,.47,.86),(.31,.36,.33),ivory)
oval((0,-.31,.84),(.27,.34,.33),shade)
oval((0,-.01,.71),(.23,.44,.20),'f2e5cf')
joint('Neck',(0,-.35,.96))
link((0,-.32,.90),(0,-.59,1.42),.245,.164,ivory,12)
oval((0,-.67,1.40),(.225,.278,.241),ivory)
oval((0,-.874,1.282),(.164,.178,.135),muzzle)
for side,s in [(-1,'L'),(1,'R')]:
    oval((side*.133,-.974,1.315),(.023,.026,.016),hoof)
    oval((side*.195,-.729,1.445),(.03,.065,.052),hoof)
    oval((side*.218,-.74,1.458),(.015,.021,.017),'fff6dc')
    joint('Ear'+s,(side*.135,-.617,1.552),'Neck')
    shard((side*.14,-.61,1.54),(side*.232,-.547,1.78),.081,ivory)
    shard((side*.153,-.665,1.56),(side*.219,-.596,1.735),.039,muzzle)
joint('Crest',(0,-.48,1.17),'Neck')
for index in range(7):
    z=1.62-index*.075
    y=-.59+index*.047
    shard((.025,y,z),(.145,y+.14,z-.075),.11,mane if index%2 else highlight)
oval((.065,-.699,1.576),(.135,.156,.085),mane)
joint('Horn',(0,-.765,1.551),'Neck')
link((0,-.765,1.548),(0,-.883,1.92),.072,.007,gold,9)
for i in range(5):
    lo=i/5
    a=1.45*i
    r=.067*(1-lo)
    p=(r*cos(a),-.77-.105*lo+r*sin(a),1.565+.317*lo)
    q=(.66*r*cos(a+.8),-.80-.105*lo+.66*r*sin(a+.8),1.628+.305*lo)
    link(p,q,.013,.008,'fff1be',5)
joint('Tail',(0,.665,1.015))
link((0,.665,1.02),(.062,.84,.83),.09,.12,mane)
oval((.08,.86,.74),(.109,.13,.245),mane,-.2)
shard((.112,.87,.70),(.17,.95,.45),.09,highlight)
for side,s in [(-1,'L'),(1,'R')]:
    for front in (True,False):
        x=.177*side
        y=-.337 if front else .47
        joint(('Joint_Arm' if front else 'Joint_Leg')+s,(x,y,.80))
        oval((x,y,.67),(.103,.14,.208),ivory)
        knee=y+(.04 if front else -.065)
        link((x,y,.65),(x,knee,.385),.092,.056,shade)
        joint(('Fore' if front else 'Calf')+s,(x,knee,.385),('Joint_Arm' if front else 'Joint_Leg')+s)
        link((x,knee,.386),(x,y,.115),.058,.064,ivory)
        link((x,y-.017,.018),(x,y,.154),.087,.069,hoof)

def pose(bone,title,t,side,draw,hit,angles,frame):
    a,y,z=angles
    key=bone.name
    if title=='Walk':
        a*=.68
        if key=='Spine':
            bone.location=(0,.021*cos(4*pi*t),0)
            bone.keyframe_insert(data_path='location',frame=frame)
    if title in ['Kick','Trample','Stomp','BuckLeft','BuckRight']:
        a=y=z=0.
        rear=title in ['Kick','BuckLeft','BuckRight']
        flank=-1 if title=='BuckLeft' else 1
        if key=='Spine':
            a=(.26*draw-.51*hit) if rear else (-.43*draw+.26*hit)
            z=.18*flank*hit if title.startswith('Buck') else 0
            bone.location=(0,.12*draw+.065*hit,0)
            bone.keyframe_insert(data_path='location',frame=frame)
        if key=='Neck': a=.29*draw-.44*hit
        if key=='Tail': y=.72*flank*hit
        if key.startswith('Joint_Leg') and rear:
            a=-.81*hit+.42*draw
            if title.startswith('Buck'): y=.72*hit*side if side==flank else 0.
        if key.startswith('Calf') and rear: a=1.02*draw-.31*hit
        if key.startswith('Joint_Arm'):
            a=(-.82*draw-.44*hit) if not rear else .19*draw
            if title=='Trample': a+=side*.44*hit
        if key.startswith('Fore') and not rear: a=-.86*draw+.58*hit
    return a,y,z

export('Unicorn',1.80,pose,['Idle','Walk','Hurt','Fall','Kick','Trample','Stomp','BuckLeft','BuckRight'])
scene=b.context.scene
cam=scene.camera
cam.location=(2.18,-4.2,2.1)
cam.rotation_euler=(Vector((0,-.55,1.26))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.ortho_scale=1.56
scene.render.film_transparent=True
scene.render.resolution_x=scene.render.resolution_y=192
scene.render.use_stamp_filename=False
scene.render.filepath=str(root/'game/assets/faces/Unicorn.png')
b.ops.render.render(write_still=True)
