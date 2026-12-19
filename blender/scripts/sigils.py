"""Frost seal, garnet heart, shield sapphire and eagle-eye citrine."""
from pathlib import Path
exec((Path(__file__).parent/'bestiary.py').read_text().split("fur='445b78'")[0])
gold='edb659';patina='684032';silver='c1edff'
def hoop(r,w,c,y=0):
    b.ops.mesh.primitive_torus_add(major_radius=r,minor_radius=w,major_segments=40,minor_segments=8,rotation=(pi/2,0,0),location=(0,y,0))
    paint(b.context.object,c)
def cutstone(coords,col,bright):
    size=len(coords)
    vs=[(x,.06,z) for x,z in coords]+[(x*.68,-.102,z*.68) for x,z in coords]+[(0,-.17,.05),(0,.14,0)]
    faces=[]
    for i in range(size):
        j=(i+1)%size
        faces.extend([(i,j,j+size,i+size),(i+size,j+size,2*size),(j,i,2*size+1)])
    mesh=b.data.meshes.new("Rose cut")
    mesh.from_pydata(vs,[],faces)
    o=b.data.objects.new("Crystal",mesh);b.context.collection.objects.link(o);paint(o,col)
    mesh.materials.append(b.data.materials.get(bright) or b.data.materials.new(bright))
    mesh.materials[1].diffuse_color=tuple((v/255)**2.2 for v in bytes.fromhex(bright))+(1,)
    for f in mesh.polygons:f.material_index=int(f.index%6 in (0,4))
    for i,(x,z) in enumerate(coords):
        u,v=coords[i-1]
        link((x,.025,z),(u,.025,v),.018,.018,gold)
        if i%2==0:oval((x,0,z),(.031,.035,.031),gold)
for i,name in enumerate(['FrostSeal','LifeGarnet','WardSapphire','KeenCitrine']):
    reset()
    if not i:
        link((0,.055,0),(0,-.04,0),.32,.32,'153568',32)
        hoop(.32,.038,gold);hoop(.26,.012,silver,-.05)
        for j in range(6):
            a=pi*j/3
            def tip(r,t=0):return (r*sin(a+t),-.089,r*cos(a+t))
            link(tip(.02),tip(.39),.035,.012,silver)
            for d in (-1,1):link(tip(.137),tip(.235,d*.32),.018,.009,'63dcff')
            oval(tip(.36),(.032,.025,.032),gold)
        oval((0,-.128,0),(.098,.063,.098),'61eeff')
    elif i==1:
        cutstone([(0,.17),(-.155,.3),(-.32,.22),(-.33,.047),(0,-.37),(.33,.047),(.32,.22),(.155,.3)],'ad123a','ff5263')
    elif i==2:
        cutstone([(0,.37),(-.31,.21),(-.266,-.12),(0,-.387),(.266,-.12),(.31,.21)],'1a46ac','41caff')
        for d in [-1,1]:link((0,-.17,-.135),(.19*d,-.141,.089),.027,.013,silver)
    else:
        cutstone([(0,.411),(-.19,0),(0,-.411),(.19,0)],'ef641b','ffe164')
        hoop(.261,.017,gold)
        for d in [-1,1]:
            for j in range(3):link((d*.16,.01,-.12+j*.073),(d*(.285+.05*j),.02,.04+j*.085),.036,.005,gold)
    b.ops.object.select_all(action='SELECT')
    b.context.view_layer.objects.active=list(b.context.scene.objects)[0]
    b.ops.object.join();b.ops.object.transform_apply(location=True,rotation=True,scale=True)
    b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models'/(name+'.blend')),compress=True)
    b.ops.export_scene.gltf(filepath=str(root/'game/assets/items'/('i%d.glb'%(85+i))),export_format='GLB')
    s=b.context.scene;s.render.engine='CYCLES';s.cycles.samples=12;s.cycles.use_denoising=False
    s.world=b.data.worlds.new('Frost');s.world.color=(.38,.46,.58)
    for rot,power in [((1.,-.3,-.56),3),((1.66,0,.8),1.6)]:
        b.ops.object.light_add(type='SUN',rotation=rot);b.context.object.data.energy=power
    b.ops.object.camera_add(location=(.43,-2,.42))
    cam=b.context.object;s.camera=cam;cam.rotation_euler=(-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.type='ORTHO';cam.data.ortho_scale=.92
    s.render.resolution_x=s.render.resolution_y=192;s.render.film_transparent=True
    s.render.use_stamp_filename = False
    s.render.filepath=str(root/'game/assets/items'/('i%d.png'%(85+i)))
    b.ops.render.render(write_still=True)
