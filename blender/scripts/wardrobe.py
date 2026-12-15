# Wearable shells share the courier's rest coordinates, skeleton and skin weights.
def finish_layer(num):
    b.ops.object.select_all(action='DESELECT')
    for o in objects:o.select_set(True)
    b.context.view_layer.objects.active=objects[0]
    b.ops.object.join()
    part=b.context.object
    b.ops.object.transform_apply(location=True,rotation=True,scale=True)
    part.name='Wear%02d'%num
    part.parent=rig
    part.modifiers.new(name='Skin',type='ARMATURE').object=rig
    objects.clear()
objects=cape_parts;finish_layer(0)
brass='e0aa53';hide='834533';steel='536781';jade='158b86';dark='352939'
form(trunk,hide,[(z,0,0,w,r) for z,w,r in [(.854,.204,.155),(.952,.185,.143),(1.05,.161,.129),(1.14,.176,.143),(1.24,.202,.151),(1.33,.217,.151),(1.389,.226,.139),(1.422,.183,.118)]])
for x in [-1,1]:
    bead('Arm'+('L' if x>0 else 'R'),(x*.21,0,1.385),(.115,.131,.088),steel)
    line('Chest',(x*.155,-.106,1.394),(x*.023,-.157,1.246),.018,.012,brass)
for z in [1.12,1.19,1.26]:bead(trunk,(0,-.153,z),(.014,.013,.014),brass)
finish_layer(2)
# Curved mantle suspended from the mantle yoke. Below the waist the hem follows the pelvis.
rows=[(.514,.268,.321),(.59,.268,.286),(.76,.25,.246),(.94,.22,.209),(1.07,.201,.19),(1.24,.2,.187),(1.34,.216,.177),(1.407,.205,.135),(1.45,.136,.083)]
def cloth(v,u,front):
    z,w,y=rows[v]
    return (w*u,y-.064*u*u+.014*cos(u*4*pi)+front,z+.047*u*u)
def strip(lo,hi,color,front=0):
    verts=[];faces=[]
    for j in range(len(rows)):
        for i in range(25):
            verts.append(cloth(j,lo+(hi-lo)*i/24,front))
            idx=j*25+i
            if i and j:faces.append((idx-26,idx-1,idx,idx-25))
    data=b.data.meshes.new("Drape");data.from_pydata(verts,[],faces)
    o=b.data.objects.new("Fold",data);s.collection.objects.link(o)
    bind(paint(o,color),trunk)
    solid=o.modifiers.new('Thickness','SOLIDIFY');solid.thickness=.006
    b.context.view_layer.objects.active=o;b.ops.object.modifier_apply(modifier=solid.name)
strip(-1,1,jade)
for d,k in sides:
    strip(d*.91,d,brass,.009)
    line('Chest',(d*.181,-.1,1.4),(d*.183,.112,1.421),.031,.034,jade)
    bead('Chest',(d*.181,-.115,1.393),(.035,.021,.036),brass)
    for j in range(3): line('Chest',(0,.216,1.206-.015*j),(d*.151,.185,1.336-.035*j),.011,.002,linen)
line('Chest',(0,.218,1.156),(0,.217,1.299),.016,.008,brass)
line('Chest',(0,.217,1.299),(.045,.213,1.287),.008,.001,brass)
finish_layer(4)
form('Head',steel,[(1.668,0,.013,.155,.171),(1.739,0,.013,.159,.17),(1.802,0,.019,.136,.145),(1.845,0,.02,.092,.096),(1.862,0,.02,.027,.026)])
form('Head',brass,[(1.668,0,.013,.16,.177),(1.698,0,.013,.161,.177)])
for d,k in sides:bead('Head',(d*.129,-.018,1.635),(.028,.075,.09),steel)
bead('Head',(0,-.167,1.693),(.024,.012,.034),jade)
finish_layer(10)
for d,k in sides:
    bead('Hand'+k,(d*.295,-.05,.804),(.042,.057,.075),hide)
    line('Elbow'+k,(d*.295,-.04,.855),(d*.292,-.019,.946),.059,.073,steel)
    line('Elbow'+k,(d*.292,-.021,.929),(d*.292,-.019,.945),.073,.075,brass)
finish_layer(11)
for d,k in sides:
    x=.107*d
    form(['Foot'+k,(.11,.07,'Shin'+k)],hide,[(z,x,y,w,r) for z,y,w,r in [(.01,-.054,.079,.159),(.084,-.054,.081,.156),(.122,0,.075,.098),(.174,0,.091,.092),(.29,0,.092,.092),(.405,0,.094,.1)]])
    line('Shin'+k,(x,0,.368),(x,0,.407),.105,.103,dark)
    line('Shin'+k,(x,0,.383),(x,0,.397),.106,.106,brass)
    bead('Foot'+k,(x,-.152,.061),(.085,.074,.054),steel)
finish_layer(12)
for d,k in sides:
    x=.107*d
    leg=['Shin'+k,(.51,.19,'Thigh'+k),(.93,.18,'Hips')]
    form(leg,'365979',[(z,x,y,w,r) for z,y,w,r in [(.399,0,.077,.081),(.46,-.016,.072,.08),(.5,-.025,.078,.086),(.54,-.023,.083,.09),(.59,-.009,.086,.091),(.69,0,.1,.11),(.81,0,.103,.119),(.9,0,.09,.098)]],.019)
    bead(leg,(x,-.102,.512),(.073,.035,.086),hide)
finish_layer(13)
form(trunk,dark,[(.971,0,0,.19,.153),(1.011,0,0,.185,.15),(1.062,0,0,.178,.147)])
for z,w,r in [(.97,.192,.155),(1.052,.18,.149)]:form(trunk,brass,[(z,0,0,w,r),(z+.011,0,0,w,r)])
for d,k in sides:
    line('Hips',(d*.047,-.16,.977),(d*.047,-.16,1.051),.009,.009,brass)
    z=1.014+d*.037
    line('Hips',(-.047,-.16,z),(.047,-.16,z),.009,.009,brass)
bead('Hips',(0,-.168,1.014),(.029,.012,.026),jade)
finish_layer(14)
bead('Digit2L',(.292,-.05,.773),(.022,.02,.016),brass)
finish_layer(15)
for d,k in sides:line('Chest',(d*.116,-.113,1.393),(0,-.162,1.252),.006,.006,brass)
bead('Chest',(0,-.167,1.244),(.027,.013,.037),brass)
bead('Chest',(0,-.181,1.244),(.017,.009,.024),'b63943')
finish_layer(16)

form(trunk,steel,[(z,0,0,w,r) for z,w,r in [(.89,.204,.155),(1.04,.164,.129),(1.16,.19,.149),(1.28,.214,.164),(1.37,.223,.142),(1.42,.19,.118)]])
for d,k in sides:
    bead('Arm'+k,(d*.215,0,1.386),(.117,.133,.094),'8297ac')
    for j in range(4):line(trunk,(0,-.166,1.08+j*.062),(d*.164,-.103,1.143+j*.062),.009,.013,brass if j==3 else dark)
bead('Chest',(0,-.18,1.28),(.038,.013,.047),jade)
finish_layer(71)
