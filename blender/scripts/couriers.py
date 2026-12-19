from pathlib import Path
src=Path(__file__).with_name('bestiary.py').read_text()
exec(src.split("def export(name,h")[0])
def group(o_list,label,pivot=None):
    if not o_list:return
    b.ops.object.select_all(action='DESELECT')
    for o in o_list:o.select_set(True)
    active=o_list[0];b.context.view_layer.objects.active=active
    if len(o_list)>1:b.ops.object.join()
    b.ops.object.transform_apply(location=True,rotation=True,scale=True)
    active.name=label
    if pivot:
        b.ops.object.empty_add(type='PLAIN_AXES',location=pivot)
        node=b.context.object;node.name=label[:-5]
        active.parent=node;active.matrix_parent_inverse=node.matrix_world.inverted()
    return active

def finish_body():
    group([o for o in b.context.scene.objects if o.type=='MESH' and o.name not in done],"Coat")
def save(name):
    s=b.context.scene;s.unit_settings.system='METRIC'
    b.context.preferences.filepaths.save_version=0
    b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models'/(name+'.blend')),compress=True)
    b.ops.export_scene.gltf(filepath=str(root/'game/assets'/(name+'.glb')),export_format='GLB',export_yup=True)
    s.render.engine='CYCLES';s.cycles.samples=6;s.cycles.use_denoising=False
    s.world=b.data.worlds.new('Studio');s.world.color=(.27,.33,.41)
    for rot,power in [((.68,-.52,-.72),4),((-.98,.3,.2),2)]:
        b.ops.object.light_add(type='SUN',rotation=rot);b.context.object.data.energy=power
    b.ops.object.camera_add(location=(1.95,-4.8,2.2))
    cam=b.context.object;s.camera=cam
    cam.rotation_euler=(Vector((0,0,1.08))-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.type='ORTHO';cam.data.ortho_scale=2.55
    s.render.resolution_x=s.render.resolution_y=480
    s.render.use_stamp_filename = False
    s.render.filepath=str(root/'blender/previews'/(name+'.png'));b.ops.render.render(write_still=True)
night='131c31';leather='603336';iron='455678';ivory='ffeabe';light='ffe496';wood='874e36'
teal='27998b'
def feather(x,y,z,c,side=1,h=.34):
    link((x,y,z),(x+side*h*.54,y,z+h),.009,.006,gold)
    for i in range(5):
        for k in [-1,1]:
            pos=(x+side*(.04*i+.015*k)*h/.34,y,z+i*.051*h/.34)
            oval(pos,(.025*h/.34,.015,.082*h/.34),c if k==1 else ivory).rotation_euler.y=side*(.42+.4*k)
def badge(x,y,z,r,c):
    for k in [-1,1]:
        cut([(x,y0) for x,y0 in [(x,z),(x+k*r,z+.6*r),(x+k*.6*r,z-.06*r),(x,z-.32*r)]],c,y,.008)
    shard((x,y,z+.04),(x+.16*r,y,z-.68*r),r*.19,c)
    link((x,y,z),(x+.18*r,y,z+.43*r),.015,.009,c)
    shard((x+.18*r,y,z+.43*r),(x+.5*r,y,z+.36*r),.018,c)
def pouch(x,y,z):
    oval((x,y,z),(.089,.057,.118),wood)
    band(x,z+.065,.094,.069,.094,leather,y,.72)
    gem(x,z+.049,.023,.023,gold,y-.063)
def flower(x,y,z,c):
    for j in range(5):gem(x+.041*cos(j*1.257),z+.041*sin(j*1.257),.033,.036,c,y,.021)
    gem(x,z,.026,.027,gold,y-.024)
for name,cloth,trim in [('Courier','126e75','e7512c'),('Trader','254775','c72f53'),('Smith','953b27','e5a84e'),('Scout','303b5f','2ca6a3'),('Elder','513875','ad6a48'),('Healer','287458','e7d4a9')]:
    b.ops.wm.read_factory_settings(use_empty=True)
    done=set()
    smith=name=='Smith'; elder=name=='Elder'; trader=name=='Trader'; healer=name=='Healer'; guard=name=='Scout'
    for k,side in [(-1,'L'),(1,'R')]:
        x=.141*k
        old=set(b.context.scene.objects)
        link((x,0,.758),(x,0,.316),.116,.094,night)
        band(x,.227,.098,.125,.3,leather)
        band(x,.387,.128,.136,.075,wood)
        band(x,.38,.139,.138,.016,gold)
        oval((x,-.062,.116),(.118,.192,.104),leather)
        oval((x,-.079,.047),(.124,.186,.047),night)
        band(x,.166,.113,.11,.053,wood)
        seal(x,-.116,.264,trim)
        group(list(set(b.context.scene.objects)-old),'Leg'+side+'_Skin',(x,0,.754))
        done.add('Leg'+side+'_Skin')
        old=set(b.context.scene.objects)
        x=.312*k
        link((x,0,1.237),(x,0,.859),.125,.081,cloth)
        oval((x,0,1.199),(.157 if smith else .142,.16,.149),iron if guard or smith else cloth)
        band(x,1.139,.165,.143,.092,iron if guard or smith else trim,depth=1.09)
        band(x,1.096,.165,.165,.022,gold,depth=1.09)
        band(x,.926,.096,.112,.187,leather)
        for z in [.856,.996]:band(x,z,.116,.115,.025,gold if guard else wood)
        oval((x,-.01,.793),(.096,.103,.114),leather)
        oval((x-k*.072,-.06,.827),(.047,.056,.064),wood)
        if elder and k<0:
            link((x,-.09,.1),(x,-.09,1.69),.033,.028,wood)
            ring((x,-.09,1.818),.135,gold)
            feather(x,-.1,1.764,teal,h=.16)
            band(x,1.67,.054,.044,.116,gold,-.09)
        if healer and k>0:
            link((x,-.09,.89),(x,-.09,.514),.016,.016,gold)
            gem(x,.463,.097,.117,'3ad7ad',-.093)
            band(x,.57,.082,.046,.09,wood,-.09)
        group(list(set(b.context.scene.objects)-old),'Arm'+side+'_Skin',(x,0,1.245))
        done.add('Arm'+side+'_Skin')
    low=.22 if elder else (.394 if healer else (.531 if trader else .603))
    rad=.44 if elder or healer else .342
    loft((0,0,0),[(low,rad,.265),(.91,.233,.17),(1.205,.344 if smith else .301,.203),(1.38,.154,.135)],cloth,12)
    loft((0,0,0),[(low,rad+.008,.278),(low+.04,rad,.278)],gold if not smith else leather,12)
    if smith:
        cut([(-.196,1.26),(.196,1.26),(.268,.616),(.177,.517),(-.188,.517),(-.268,.616)],leather,-.221,.019)
        for k in [-1,1]:link((k*.185,-.218,1.22),(k*.221,-.08,1.361),.032,.034,wood)
        for j in range(3):link((-.1+j*.088,-.269,.683),(-.12+j*.088,-.26,.847),.017,.021,iron)
    elif healer:
        cut([(-.145,1.27),(.145,1.27),(.18,.464),(0,.342),(-.18,.464)],ivory,-.235,.015)
        flower(0,-.265,.61,trim)
    elif guard:
        loft((0,0,0),[(.924,.267,.195),(1.224,.346,.255),(1.33,.245,.21)],iron)
        badge(0,-.264,1.118,.151,gold)
    else:
        for k in [-1,1]:link((0,-.209,1.024),(k*.223,-.135,1.328),.019,.031,trim)
        for j in range(4):gem(0,1.004+j*.071,.019,.019,gold,-.211)
    if name=='Courier':
        link((.239,-.169,1.296),(-.236,-.223,.856),.056,.058,wood)
        link((.152,-.227,1.217),(-.08,-.243,1.),.019,.014,gold)
        cut([(-.32,1.29),(.32,1.29),(.395,.627),(.212,.679),(0,.454),(-.211,.679),(-.395,.627)],'a02932',.291,.032)
        cut([(-.287,1.271),(.287,1.271),(.346,.709),(.184,.749),(0,.534),(-.193,.749),(-.359,.706)],'d6412f',.33,.015)
        badge(0,.353,.956,.26,ivory)
        # Courier tube and wax seal
        link((-.287,.36,.723),(-.287,.36,1.253),.067,.067,leather)
        for z in [.77,1.192]:band(-.287,z,.076,.076,.044,gold,.36)
        band(-.287,1.292,.055,.05,.106,ivory,.36)
    if trader:
        oval((0,.331,1.07),(.332,.207,.419),wood)
        for k in [-1,1]:link((k*.237,.408,.817),(k*.237,.437,1.36),.038,.033,gold)
        link((-.41,.362,1.412),(.41,.362,1.412),.124,.124,red)
        for i in range(3):loop(0,1.217+i*.051,.096+i*.029,gold,-.221,.012)
    band(0,.897,.292,.272,.116,leather,depth=.81)
    seal(0,-.25,.904,trim)
    for k in [-1,1]:pouch(.215*k,-.149,.827)
    loft((0,0,0),[(1.266,.331,.222),(1.357,.377,.282),(1.438,.264,.228)],trim,11)
    band(0,1.397,.33,.284,.064,trim,depth=.9)
    # Deep hood with an inset face and luminous eyes.
    loft((0,0,0),[(1.39,.225,.21),(1.555,.316,.284),(1.749,.262,.248),(1.838,.161,.163,.043),(1.919,.038,.045,.112)],cloth,11)
    oval((0,-.19,1.587),(.242,.148,.209),night)
    for k in [-1,1]:
        oval((k*.085,-.33,1.575),(.026,.016,.048),light)
        oval((k*.083,-.345,1.595),(.012,.008,.016),ivory)
        link((k*.218,-.244,1.559),(k*.149,-.278,1.743),.024,.027,trim)
        link((k*.15,-.28,1.74),(0,-.284,1.786),.027,.023,trim)
    if name=='Courier':
        feather(.22,-.13,1.68,teal,h=.317)
        seal(.245,-.18,1.697,red)
        cut([(-.27,1.4),(-.176,1.325),(-.345,1.064),(-.379,1.222)],trim,-.22,.024)
        seal(-.25,-.241,1.323,gold)
    if elder:
        loft((0,-.277,0),[(1.026,.035,.06),(1.294,.158,.09),(1.473,.18,.071)],'dad0bd')
        band(0,1.744,.39,.363,.072,gold)
        band(0,1.934,.329,.184,.314,cloth)
        band(0,2.099,.19,.175,.038,gold)
        seal(0,-.322,1.827,teal)
        for k in [-1,1]:ring((.087*k,-.35,1.569),.069,gold)
    if trader:
        band(0,1.772,.468,.464,.036,leather)
        band(0,1.884,.3,.239,.21,cloth)
        band(0,1.834,.299,.289,.067,trim)
        feather(.26,-.091,1.855,trim)
        ring((.262,-.166,1.477),.063,gold)
    if guard:
        band(0,1.786,.341,.284,.168,iron)
        band(0,1.931,.284,.145,.154,iron)
        band(0,1.723,.369,.366,.046,gold)
        for j in range(4):feather(-.084,j*.071,1.964,trim,h=.284)
        seal(0,-.338,1.804,trim)
    if smith:
        band(0,1.735,.325,.302,.111,leather)
        for k in [-1,1]:
            oval((k*.11,-.277,1.772),(.095,.045,.084),iron)
            ring((k*.11,-.319,1.772),.089,gold)
        for k in [-1,1]:
            for j in range(3):oval((k*.254,-.015,1.5-j*.13),(.082,.083,.103),leather)
    if healer:
        band(0,1.721,.314,.286,.063,trim)
        for j in range(9):
            t=(j-4)*.322
            flower(.29*sin(t),-.31*cos(t),1.767+.026*cos(j),ivory if j%2==0 else 'df7068')
        for k in [-1,1]:
            for j in range(3):shard((k*.192,-.124,1.743),(k*(.357+j*.029),-.057,1.937+j*.134),.065,teal)
    finish_body()
    save(name)
