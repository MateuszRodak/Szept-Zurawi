import bpy as b, math, random
from mathutils import Vector
from pathlib import Path
root=Path(__file__).resolve().parents[2]
random.seed(72)
b.context.preferences.filepaths.save_version=0
def start():
    b.ops.wm.read_factory_settings(use_empty=True)
def paint(o,c):
    m=b.data.materials.get(c) or b.data.materials.new(c)
    m.diffuse_color=tuple((v/255)**2.2 for v in bytes.fromhex(c))+(1,)
    m.roughness=.86
    o.data.materials.append(m)
    return o
def box(p,d,c,a=0):
    b.ops.mesh.primitive_cube_add(size=1,location=p,rotation=(0,a,0))
    o=b.context.object
    o.scale=d
    return paint(o,c)
def loft(p,rings,c,n=8,jitter=0):
    vs=[]; fs=[]
    for i,(z,x,y,*offset) in enumerate(rings):
        for j in range(n):
            t=math.tau*(j+.5)/n
            k=1+random.uniform(-jitter,jitter)
            vs.append((x*k*math.cos(t)+(offset or [0])[0],y*k*math.sin(t),z))
            if i:
                a=(i-1)*n+j; d=(i-1)*n+(j+1)%n
                fs.append((a,d,d+n,a+n))
    fs.extend([tuple(reversed(range(n))),tuple(range(len(vs)-n,len(vs)))])
    mesh=b.data.meshes.new('Facet')
    mesh.from_pydata(vs,[],fs)
    assert not mesh.validate()
    o=b.data.objects.new('Form',mesh)
    b.context.collection.objects.link(o); o.location=p
    return paint(o,c)
def save(name,h):
    s=b.context.scene
    s.unit_settings.system='METRIC'
    b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models'/f'{name}.blend'),compress=True)
    b.ops.export_scene.gltf(filepath=str(root/'game/assets'/f'{name}.glb'),export_format='GLB',export_yup=True)
    s.render.engine='CYCLES'; s.cycles.samples=3; s.cycles.use_denoising=True
    s.world=b.data.worlds.new('Mist'); s.world.color=(.38,.46,.58)
    b.ops.object.light_add(type='SUN',rotation=(.45,-.55,-.4))
    b.context.object.data.energy=3
    b.ops.object.camera_add(location=(h,-2*h,1.15*h))
    cam=b.context.object; s.camera=cam
    cam.rotation_euler=(Vector((0,0,h*.42))-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.type='ORTHO'; cam.data.ortho_scale=h*1.48
    s.render.resolution_x=s.render.resolution_y=480
    s.render.filepath=str(root/'blender/previews'/f'{name}.png')
    b.ops.render.render(write_still=True)
wood='54333a'; gold='ffc566'; teal='167d80'; ink='24263e'; red='c34839'
start()
loft((0,0,0),[(.61,.34,.26),(.94,.21,.17),(1.27,.31,.2),(1.4,.17,.14)],teal)
loft((0,0,0),[(.86,.26,.21),(.96,.25,.20)],wood)
box((0,-.205,.91),(.12,.04,.1),gold)
loft((0,.19,0),[(.53,.39,.12),(1.32,.27,.11)],red)
loft((0,0,0),[(1.25,.36,.25),(1.38,.33,.28),(1.45,.21,.21)],'ef7137')
loft((0,0,0),[(1.38,.22,.21),(1.56,.31,.29),(1.79,.24,.25),(1.96,.04,.05,.11)],teal)
loft((0,-.19,1.57),[(-.14,.12,.08),(0,.22,.15),(.1,.17,.11)],ink)
for side in [-1,1]:
    box((side*.078,-.328,1.56),(.035,.025,.067),gold)
    for arm in [True,False]:
        b.ops.object.empty_add(location=(side*(.29 if arm else .14),0,1.25 if arm else .75))
        pivot=b.context.object; pivot.name=('Arm' if arm else 'Leg')+('L' if side<0 else 'R')
        length=.54 if arm else .75
        loft((0,0,0),[(-length,.085,.09),(-.12,.115,.12),(0,.12,.12)],ink).parent=pivot
        loft((0,-.04,0),[(-length,.11,.155),(-length+.13,.108,.14),(-length+.24,.09,.11)],wood).parent=pivot
        loft((0,0,0),[(-.2,.133,.138),(-.16,.14,.14)],gold).parent=pivot
        if arm: loft((0,0,0),[(-.16,.15,.16),(.03,.16,.17),(.1,.07,.09)],teal).parent=pivot
save('Courier',2)
start()
loft((0,0,0),[(0,.43,.4),(.6,.25,.26),(4,.095,.1)],wood,7)
for i,c in enumerate(['175858','247568','409674','83b664']):
    r=1.65-i*.28
    loft((0,0,1+i*.86),[(0,r,.92*r),(.35,r*.95,r*.86),(2.05,.03,.03,.14)],c,10,.18)
save('Fir',6)
start()
loft((0,0,0),[(-.2,1,.8),(.42,1.15,.85),(.91,.75,.68,.14),(1.14,.42,.3,.28)],'778599',7,.23)
save('Stone',2)
start()
for i in range(9):
    t=i*2.4
    o=loft((0,0,0),[(0,.04,.02),(.22,.075,.025,.13),(.32+random.random()*.24,.004,.005,.32)],random.choice(['66964a','99ba56','488154']),5)
    o.rotation_euler.z=t
for i in range(3):
    loft((i*.11-.1,0,.32+i*.08),[(0,.025,.025),(.09,.084,.085),(.18,.04,.04)],gold,5)
save('Sunleaf',.8)
start()
box((0,0,1.45),(5,4,2.9),'efcb96')
box((0,0,.26),(5.2,4.2,.52),'696079')
for side in [-1,1]:
    for y in [-2,2]:
        box((side*2.46,y,1.55),(.19,.22,3.1),wood)
        box((side*1.23,y,3.82),(3.24,.26,.24),wood,side*.67)
    for i in range(6):
        x=.26+i*.5
        box((side*x,0,5-.8*x),(.79,4.94,.21),[red,'aa3941','bd4740'][i%3],side*.675)
    box((side*1.55,-2.05,1.62),(1,.16,1.27),wood)
    for x in [-.19,.19]:
        for z in [1.4,1.88]:
            box((side*1.55+x,-2.15,z),(.32,.08,.42),gold)
    box((side*1.55,-2.16,.96),(1.26,.36,.12),wood)
box((0,0,3.45),(2.45,4,1.2),'efcb96')
box((0,0,4.18),(1.2,4,.65),wood)
box((0,0,2.87),(5.4,4.32,.25),wood)
box((0,-2.12,1), (1.22,.25,2.1),wood)
box((.4,-2.27,1),(.12,.1,.12),gold)
box((0,0,5.04),(.32,5.22,.27),wood)
box((1.68,.73,3.96),(.66,.65,2.25),'756276')
box((1.68,.73,5.06),(.82,.84,.23),wood)
save('Lodge',6)
