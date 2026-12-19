"""Generate individual GLBs and icon renders from the same editable source."""
from pathlib import Path
import bpy as b,math,random,sys
from mathutils import Vector
root=Path(__file__).resolve().parents[2]
dest=root/'game/assets/items'
gold='f2b854';ink='322442';iron='809cba';white='ffefd0';hide='914a33';jade='158b86';red='b03345'
def paint(o,c):
    m=b.data.materials.get(c) or b.data.materials.new(c)
    m.diffuse_color=tuple((v/255)**2.2 for v in bytes.fromhex(c))+(1,)
    m.roughness=.53
    o.data.materials.append(m)
    return o
def gem(x,z,w,h,c,y=0,d=None,a=0):
    b.ops.mesh.primitive_ico_sphere_add(subdivisions=2,location=(x,y,z),rotation=(0,a,0))
    o=paint(b.context.object,c);o.scale=(w,d or w,h);return o
def band(x,z,r,s,h,c,y=0,depth=1,a=0,n=12):
    b.ops.mesh.primitive_cone_add(vertices=n,radius1=r,radius2=s,depth=h,location=(x,y,z),rotation=(0,a,0))
    o=paint(b.context.object,c);o.scale.y=depth;return o
def cut(coords,c,y=0,t=.06):
    n=len(coords)
    vs=[(x,y+dy,z) for dy in [-t,t] for x,z in coords]
    faces=[tuple(range(n)),tuple(reversed(range(n,2*n)))]+[((i+1)%n,i,i+n,(i+1)%n+n) for i in range(n)]
    m=b.data.meshes.new('Silhouette');m.from_pydata(vs,[],faces);m.update()
    o=b.data.objects.new('Inlay',m);b.context.collection.objects.link(o)
    b.context.view_layer.objects.active=o
    b.ops.object.select_all(action='DESELECT');o.select_set(True)
    b.ops.object.mode_set(mode='EDIT');b.ops.mesh.select_all(action='SELECT');b.ops.mesh.normals_make_consistent(inside=False);b.ops.object.mode_set(mode='OBJECT')
    return paint(o,c)
def loop(x,z,r,c,y=0,minor=.055):
    b.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=minor,major_segments=16,minor_segments=6,location=(x,y,z),rotation=(math.pi/2,0,0))
    return paint(b.context.object,c)
def jewel(x,z,y,c,r):
    gem(x,z,r*1.25,r*1.5,gold,y,r*.54)
    gem(x,z,r,r*1.26,c,y-r*.4,r*.5)
exec(Path(__file__).with_name("supplies.py").read_text())
exec(Path(__file__).with_name("riches.py").read_text())
def long_axe():
    # Oak haft with a wrapped lower grip, brass ferrules and riveted cheek plates.
    band(0,.394,.027,.039,1.52,'72412b',depth=.82,n=16)
    band(0,-.074,.033,.031,.535,ink,depth=.88)
    for i in range(17):
        band(0,-.32+.031*i,.034,.033,.021,'90362c' if i%4 else hide,depth=.9,a=.11)
    for z in (-.34,.19,.82,.87,1.13):
        band(0,z,.041,.039,.028,gold,depth=.91)
    band(0,-.375,.021,.043,.053,iron)
    band(0,.654,.039,.043,.3,'41475e')
    for j in range(3):band(0,.53+.048*j,.04,.04,.014,gold)
    outline=[(-.176,1.12),(-.08,1.079),(.105,1.10),(.245,1.16),(.329,1.226),(.369,1.133),(.386,1.036),(.383,.924),(.347,.807),(.289,.716),(.182,.635),(.215,.777),(.194,.862),(.11,.905),(-.06,.916),(-.176,.882)]
    cut(outline,'c5e1e3',t=.016)
    plate=outline[:3]+[(.25,1.126),(.304,1.164),(.332,1.069),(.334,.959),(.309,.856),(.25,.772)]+outline[12:]
    cut(plate,'37415d',t=.028)
    cut([(-.063,.865),(.06,.89),(.065,1.117),(-.062,1.116)],gold,t=.051)
    for d in (-1,1):
        # Crane pinions inlaid along the beard.
        cut([(.068,.98),(.29,1.115),(.219,1.017),(.142,.976),(.286,1.004),(.221,.948),(.275,.928),(.228,.89)],gold,d*.03,.005)
        gem(0,1,.046,.069,ink,d*.052,.012)
        gem(0,1,.029,.045,jade,d*.065,.012)
        for z in (.915,1.085):gem(0,z,.012,.012,white,d*.053,.009)

def make(i):
    if i==83:return long_axe()
    if i>=40:return riches(i)
    if i==39:
        # Crane pin on a double strand of hammered chain.
        for side in (-1,1):
            for j in range(13):
                t=j/12
                loop(side*(.06+.415*t),.484+.55*t*t,.046,gold if j%3 else white,.21*t,.014)
            for j in range(3):
                x=.15+.105*j
                cut([(side*.045,.32-j*.052),(side*x,.48-j*.076),(side*(x+.10),.55-j*.065),(side*(x+.046),.39-j*.079),(side*.075,.24-j*.06)],white if j%2 else gold,-.02*j,.021)
        loop(0,.29,.145,ink,-.04,.04)
        jewel(0,.288,-.093,'914be0',.118)
        gem(-.035,.34,.031,.044,'ffdeff',-.201,.012)
        jewel(0,.072,-.072,jade,.045)
        return
    if i in (17,18,21) or i>=28:return supplies(i)
    if i in (1,3,5,6,7,8,83):
        h,w,col,trim={1:(.83,.061,'bdccda',hide),3:(1.,.092,'ffe39a',red),5:(1.1,.084,'bca0ff',ink),6:(1.37,.117,'8ab6e7',jade),7:(.48,.085,'96ebd4',ink),8:(.87,.14,'96abc3',red)}[i]
        band(0,-.06,.044,.042,.32,trim)
        for j in range(5):band(0,-.2+j*.065,.046,.046,.012,gold)
        gem(0,-.23,.063,.071,gold)
        if i==8:
            band(0,.42,.04,.055,.78,hide)
            cut([(-.18,.8),(.23,.89),(.34,.65),(.27,.39),(.09,.55),(-.14,.55)],iron)
            cut([(.23,.89),(.34,.65),(.27,.39),(.19,.46),(.23,.65)],white,-.066,.015)
            jewel(0,.69,-.082,red,.062)
        else:
            bend={1:.05,3:0,5:-.14,6:0,7:.08}[i]
            cut([(-w,.1),(w,.1),(w,h*.76),(bend,h),(-w,h*.78)],col,0,.026)
            cut([(0,.1),(w,.1),(w,h*.76),(bend,h)],white,-.03,.004)
            if i in (3,5,6):cut([(-.025,.14),(0,h*.78),(.025,.14)],trim,-.04,.008)
            l=.14 if i==7 else (.29 if i==6 else .21)
            for k in (-1,1):
                band(k*l*.5,.11,.031,.048,l,gold,a=k*(1.55 if i==1 else 1.14))
            jewel(0,.115,-.06,trim,.06)
    elif i in (2,4,10,11,12,13,14,15,16):
        if i==2:
            band(0,.45,.32,.5,.75,hide,depth=.68)
            band(0,.07,.35,.34,.11,ink,depth=.7)
            for k in [-1,1]:
                gem(k*.44,.76,.19,.19,ink,d=.26)
                band(k*.19,.6,.04,.045,.58,gold,-.3,a=k*.35)
            jewel(0,.38,-.3,jade,.09)
        if i==4:
            cut([(-.67,0),(-.33,1.04),(0,1.18),(.33,1.04),(.68,.11),(.27,.18),(0,0),(-.36,.1)],jade)
            for k in [-1,1]:band(k*.42,.55,.045,.04,1.03,gold,-.09,a=-k*.38)
            gem(0,1.07,.39,.2,ink);jewel(0,1,-.23,gold,.12)
        if i==10:
            gem(0,.5,.53,.44,iron,d=.49);band(0,.38,.55,.55,.11,gold)
            cut([(-.45,.36),(-.13,.31),(0,.14),(.13,.31),(.45,.36),(.33,.04),(-.33,.04)],ink,-.41)
            gem(.05,.99,.13,.36,red,a=.33);jewel(0,.44,-.56,red,.07)
        if i in (11,12,13):
            for k in [-1,1]:
                x=k*.24
                if i==11:
                    band(x,.26,.17,.19,.39,iron);gem(x,.49,.19,.23,hide)
                    gem(x-k*.13,.43,.09,.16,hide,-.1,a=-k*.38)
                    band(x,.12,.19,.19,.09,gold)
                elif i==12:
                    band(x,.47,.14,.21,.6,hide);band(x,.71,.22,.21,.13,ink)
                    gem(x,.15,.19,.16,hide,-.13,.33);gem(x,.18,.18,.11,gold,-.31,.2)
                    band(x,.06,.2,.2,.07,ink,-.15,1.8)
                else:
                    band(x,.44,.155,.235,.83,'375672',a=k*-.1)
                    band(x,.09,.174,.18,.12,hide)
            if i==13: band(0,.86,.46,.43,.24,hide,depth=.55)
        if i==14:
            band(0,.38,.66,.66,.28,hide,depth=.64)
            for x in [-.4,-.23,.23,.4]:gem(x,.37,.045,.045,gold,-.36)
            loop(0,.38,.17,gold,-.43);jewel(0,.38,-.48,jade,.087)
        if i in (15,16):
            loop(0,.56,.34 if i==15 else .48,gold,minor=.081 if i==15 else .028)
            jewel(0,.86 if i==15 else .12,-.07,'42bbbb' if i==15 else red,.164)
    elif i==9:
        for r,y,c in [(.53,0,gold),(.46,-.04,jade),(.21,-.08,ink)]:
            o=band(0,.54,r,r,.09,c,y);o.rotation_euler.x=math.pi/2
        jewel(0,.54,-.17,gold,.133)
        for j in range(8):gem(.485*math.cos(j*.785),.54+.485*math.sin(j*.785),.032,.032,white,-.06)
    elif i==19:
        cut([(-.55,.97),(-.2,.9),(.25,1),(.54,.87),(.35,.52),(.53,.07),(.16,.18),(-.24,.05),(-.52,.23),(-.35,.56)],hide)
        band(0,.55,.06,.06,1.06,gold,-.083,a=.76)
    elif i==20:
        cut([(-.25,.95),(.18,.93),(.18,.52),(.03,.24),(-.36,.03),(-.15,.42)],white)
        band(-.04,.85,.25,.23,.16,gold,depth=.55)
    elif i in (21,24):
        band(0,.55,.112,.112,.94,white,a=.56)
        for k in [-1,1]:
            for dx in [-.081,.081]:gem(.23*k+dx,.55+k*.385,.127,.135,white)
        if i==21:gem(.085,.67,.34,.413,red,a=.5);gem(.04,.62,.224,.28,'f98372',-.235,a=.5)
    elif i==22:
        for j in range(7):gem((j%3-1)*.19,.36+j*.074,.21,.36,'8597af' if j%2 else 'b2c5d3',j*.033,a=(j%3-1)*.5)
    elif i==23:
        for j in range(3):band((j-1)*.21,.23+j*.17,.26,.18,.34,iron,j*.05,.76,.77-j*.32,5)
    elif i==25:
        for j in range(5):band((j-2)*.14,.42,.18,.006,1-abs(j-2)*.24,'79d8d1' if j%2 else '476bb2',j*.04,.78,(j-2)*.28,5)
    elif i==26:
        cut([(-.53,0),(.53,0),(.53,.7),(-.53,.7)],white)
        cut([(-.53,.7),(0,.24),(.53,.7)],'e5bc7e',-.075,.02)
        jewel(0,.31,-.13,red,.119)
    elif i==27:
        for j in range(6):
            for k in [-1,1]:gem(k*.117,.27+j*.126,.113,.2,'71d1cc' if k<0 else white,a=k*.61)
        band(0,.51,.024,.01,1.1,gold)
    else:
        gem(0,.37,.442,.37,hide);band(0,.74,.19,.34,.26,hide)
        band(0,.646,.27,.25,.13,gold);jewel(0,.4,-.41,gold,.116)
valley_ids=[*range(40,78),79,80,81,82,83]
for i in ([80] if "--camp" in sys.argv else range(72,76) if "--ore" in sys.argv else [83] if "--longaxe" in sys.argv else [47] if "--bolete" in sys.argv else range(72,78) if "--sites" in sys.argv else valley_ids if "--riches" in sys.argv else [39] if "--crane" in sys.argv else [17,18,21,*range(28,39)] if "--supplies" in sys.argv else [*range(40),*valley_ids]):
    b.ops.wm.read_factory_settings(use_empty=True)
    s=b.context.scene;s.unit_settings.system='METRIC'
    make(i)
    if i>=40 and i not in range(72,78):
        b.ops.object.select_all(action="SELECT")
        b.context.view_layer.objects.active=list(s.objects)[0]
        if len(s.objects)>1:b.ops.object.join()
        b.ops.object.transform_apply(location=True,rotation=True,scale=True)
    b.context.view_layer.update()
    name='i%02d'%i
    b.context.preferences.filepaths.save_version=0
    b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models/items'/(name+'.blend')),compress=True)
    b.ops.export_scene.gltf(filepath=str(dest/(name+'.glb')),export_format='GLB',export_apply=True)
    points=[o.matrix_world@Vector(v) for o in s.objects for v in o.bound_box]
    s.render.engine='CYCLES';s.cycles.samples=6;s.cycles.use_denoising=False
    s.world=b.data.worlds.new('Studio');s.world.color=(.5,.57,.72)
    for rot,power in [((.68,-.52,-.72),3.7),((-.98,.3,.2),2)]:
        b.ops.object.light_add(type='SUN',rotation=rot);b.context.object.data.energy=power
    b.ops.object.camera_add();cam=b.context.object;s.camera=cam
    q=Vector((-.5,3,-.89)).to_track_quat('-Z','Y')
    if i in (1,3,5,6,7,8,83):q=q@__import__('mathutils').Quaternion((0,0,1),.69)
    cam.rotation_euler=q.to_euler();cam.data.type='ORTHO'
    bounds=[q.inverted()@v for v in points]
    lo=Vector([min(v[k] for v in bounds) for k in range(3)]);hi=Vector([max(v[k] for v in bounds) for k in range(3)])
    cam.location=q@((lo+hi)*.5+Vector((0,0,4)))
    cam.data.ortho_scale=max((hi-lo).xy)*1.045
    s.render.resolution_x=s.render.resolution_y=320;s.render.film_transparent=True
    s.render.use_stamp_filename = False
    s.render.filepath=str(dest/(name+'.png'));b.ops.render.render(write_still=True)
