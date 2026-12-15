"""Crosscut local +X east, Blender Y north. One metre per unit."""
from pathlib import Path
import bpy as b, math, random
from mathutils import Vector
root=Path(__file__).resolve().parents[2]
rng=random.Random(746)
def mesh(name,verts,faces,colors):
    m=b.data.meshes.new(name)
    m.from_pydata(verts,[],faces)
    m.update()
    o=b.data.objects.new(name,m)
    b.context.collection.objects.link(o)
    for c in colors:
        mat=b.data.materials.get(c) or b.data.materials.new(c)
        mat.diffuse_color=tuple((n/255)**2.2 for n in bytes.fromhex(c))+(1,)
        m.materials.append(mat)
    for f in m.polygons:f.material_index=rng.randrange(len(colors))
    return o

def beam(p,q,w,d,c):
    v=Vector(q)-Vector(p)
    verts=[(x*w/2,y*d/2,z*v.length/2) for z in (-1,1) for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    o=mesh("Timber",verts,[(3,2,1,0),(4,5,6,7)]+[(i,(i+1)%4,(i+1)%4+4,i+4) for i in range(4)],[c])
    o.location=Vector(p)+v*.5
    o.rotation_euler=v.to_track_quat('Z','Y').to_euler()
    mod=o.modifiers.new('Worn edges','BEVEL');mod.width=.014;mod.segments=2
    return o

def export(name):
    b.context.preferences.filepaths.save_version=0
    b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models'/(name+'.blend')),compress=True)
    b.ops.export_scene.gltf(filepath=str(root/'game/assets'/(name+'.glb')),export_format='GLB',export_apply=True)

b.ops.wm.read_factory_settings(use_empty=True)
stone=['454856','555467','585965','474e5c','635a61']
# Build a closed shell around an excavated arch with a broader chamber at the end.
path=[(3,-.4),(3.1,1.3),(2.93,2.7),(2.32,3.8),(1.24,4.23),(0,4.56),(-1.3,4.32),(-2.2,3.91),(-3,2.7),(-3.1,1.2),(-3,-.4),(-5,-.4),(-5,3),(-3.5,5.4),(0,6.6),(3.5,5.4),(5,3),(5,-.4)]
vs=[];fs=[];n=len(path)
for i in range(26):
    for j,(y,z) in enumerate(path):
        span=.82 if i<9 else 1
        vs.append((i*.52+rng.uniform(-.12,.12),y*span+rng.uniform(-.19,.19),z+rng.uniform(-.23,.23)))
        if i:
            a=(i-1)*n+j;u=(i-1)*n+(j+1)%n
            fs.extend([(a,u,u+n),(a,u+n,a+n)])
for start in (0,25*n):
    for j in range(8):fs.append(tuple(start+k for k in [j,j+1,n-2-j,n-1-j]))
    fs.append(tuple(start+k for k in [8,9,10,11,12]))
shell=mesh('Folded shale',vs,fs,stone)
for mat in shell.data.materials:mat.use_backface_culling=False
for x in [1.35,4.6,9.4]:
    for side in (-1,1):
        y=side*1.94
        beam((x,y,-.12),(x,y*.95,3.56),.23,.24,'734934')
        beam((x,y,2.48),(x,y*.47,3.49),.17,.16,'94603b')
        for z in (.3,2.31,3.22):beam((x,y*(1-.014*z),z),(x,y*(1-.014*z),z+.12),.26,.27,'384453')
    beam((x,-2.46,3.57),(x,2.46,3.57),.3,.28,'845438')
for i in range(96):
    x=rng.uniform(.25,12.5);y=rng.choice([-1,1])*rng.uniform(1.9,2.62)
    b.ops.mesh.primitive_ico_sphere_add(subdivisions=1,location=(x,y,.04))
    o=b.context.object;o.scale=(rng.uniform(.09,.36),.15,rng.uniform(.06,.27))
    o.data.materials.append(b.data.materials[rng.choice(stone)])
export('Crosscut')
b.ops.wm.read_factory_settings(use_empty=True)
for j in range(6):
    beam((-.65,j*.145-.36,.15),(.65,j*.145-.36,.15),.14,.11,'855332')
for side in [-1,1]:
    for j in range(4):
        z=.27+.134*j
        beam((-.64,side*.4,z),(.64,side*.4,z),.13,.08,['835337','a16b41'][j%2])
        beam((side*.61,-.39,z),(side*.61,.39,z),.13,.08,'704126')
    for y in [-.44,.44]:
        beam((side*.46,y,.08),(side*.46,y,.78),.094,.06,'384456')
        for z in [.26,.66]:
            b.ops.mesh.primitive_ico_sphere_add(subdivisions=2,radius=.035,location=(side*.46,y*1.08,z))
            b.context.object.data.materials.append(b.data.materials['704126'])
    beam((side*.46,-.46,.76),(side*.46,.46,.76),.094,.06,'384456')
for j in range(6):beam((-.65,j*.145-.36,.71),(.65,j*.145-.36,.71),.14,.09,'9a6b45')
beam((0,-.46,.36),(0,-.46,.78),.26,.05,'9b302f')
for a,c in [((-.1,.63),(0,.48)),((0,.48),(.1,.65)),((0,.48),(.02,.59))]:
    beam((a[0],-.49,a[1]),(c[0],-.49,c[1]),.033,.036,'f2d89d')
for j in range(4):
    beam((-.27,-.11+j*.09,.82),(.31,-.11+j*.09,.82),.09,.09,'edd4a1')
beam((0,-.17,.86),(0,.24,.86),.066,.054,'9b302f')
export('MailChest')
b.ops.wm.read_factory_settings(use_empty=True)
for j in range(9):
    a=j*math.tau/9
    x,y=math.cos(a),math.sin(a)
    beam((x*.19,y*.19,.28),(x*rng.uniform(.49,.74),y*.55,-.075),.14,.16,'56352f')
for z,h,r,c in [(.175,.35,.37,'54333a'),(.35,.028,.33,'dab67d'),(.367,.011,.259,'b68350'),(.374,.009,.235,'dbad6c'),(.38,.008,.127,'b37847'),(.385,.006,.107,'d4a266')]:
    b.ops.mesh.primitive_cone_add(vertices=13,radius1=r*1.1,radius2=r,depth=h,location=(0,0,z))
    mat=b.data.materials.new(c)
    mat.diffuse_color=tuple((n/255)**2.2 for n in bytes.fromhex(c))+(1,)
    b.context.object.data.materials.append(mat)
export('Rootstock')
b.ops.wm.read_factory_settings(use_empty=True)
# Chunky, tilted schist over the adit. Lower course kept above the timber lintel.
for j in range(24):
    x=rng.uniform(-6.3,6.3)
    y=rng.uniform(1,10)
    r=rng.uniform(1.7,3.55)
    h=1.75+(.4+y*.16)*(1.55+math.cos(x*.56))
    b.ops.mesh.primitive_ico_sphere_add(subdivisions=2,location=(x,y,3.65))
    o=b.context.object
    for v in o.data.vertices:
        v.co.x*=r*rng.uniform(.85,1.15)
        v.co.y*=r*.9
        v.co.z=max(-.24,v.co.z*h+v.co.x*.36)
    for c in stone+['506b54','607858','76865c']:
        m=b.data.materials.get(c) or b.data.materials.new(c)
        m.diffuse_color=tuple((n/255)**2.2 for n in bytes.fromhex(c))+(1,)
        o.data.materials.append(m)
    o.data.update()
    for f in o.data.polygons:f.material_index=rng.randrange(5,8) if f.normal.z>.68 else rng.randrange(5)
b.ops.object.select_all(action='SELECT')
b.ops.object.join()
b.ops.object.transform_apply(location=True,rotation=True,scale=True)
export('Schist')
