"""Unrailed pit props and fractured beds for the west gallery."""
from pathlib import Path
from math import sin, cos, pi
exec((Path(__file__).parent/'forge.py').read_text().split('def save(')[0])
def export(name):
    b.ops.object.select_all(action="SELECT")
    b.context.view_layer.objects.active=list(b.context.scene.objects)[0]
    b.ops.object.join()
    b.ops.object.transform_apply(location=True,rotation=True,scale=True)
    b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models'/(name+'.blend')),compress=True)
    b.ops.export_scene.gltf(filepath=str(root/'game/assets'/(name+'.glb')),export_format='GLB')
def beam(a,z,w,d,c):
    u=Vector(z)-Vector(a)
    obj=box((Vector(a)+Vector(z))*.5,(w,d,u.length),c)
    obj.rotation_euler=u.to_track_quat('Z','Y').to_euler()
    return obj
start()
for s in (-1,1):
    beam((2*s,0,-.32),(1.86*s,0,3.55),.35,.35,'613722')
    beam((1.91*s,0,2.1),(.78*s,0,3.4),.21,.26,'ae7444')
    for h in (.28,.46,2.14,3.15):
        x=s*(2-.039*h)
        box((x,0,h),(.396,.4,.131),'48515a')
        for side in (-1,1):
            box((x,.206*side,h),(.061,.035,.063),'a69974')
    for j in range(6):
        x=s*(2+random.uniform(-.135,.135))
        h=random.uniform(.4,2.3)
        beam((x-.04*h*s,-.177,h),(x-.04*(h+.62)*s,-.177,h+.62),.012,.003,'875030')
box((0,0,3.53),(4.63,.43,.365),'8c5734')
for s in (-1,1):
    for x in [1.32,2.08]:box((x*s,0,3.53),(.114,.466,.406),'424353')
for i in range(2):
    b.ops.mesh.primitive_torus_add(major_radius=.066,minor_radius=.012,major_segments=16,minor_segments=6,location=(1.34,0,3.31-.093*i),rotation=(pi/2,0,i*pi/2))
    paint(b.context.object,'503f34')
loft((1.34,0,2.96),[(-.21,.14,.14),(-.16,.19,.19),(.115,.19,.19),(.19,.084,.084)],'38424a',8)
pane=loft((1.34,0,2.96),[(-.139,.192,.192),(.088,.192,.192)],'85dfce',8)
glass=pane.data.materials[0]
glass.use_nodes=True
bs=glass.node_tree.nodes.get('Principled BSDF')
bs.inputs['Emission Color'].default_value=(.24,.82,.72,1)
bs.inputs['Emission Strength'].default_value=1.6
for j in range(8):
    t=(j+.5)*pi/4
    box((1.34+.188*cos(t),.188*sin(t),2.93),(.028,.028,.257),'382d25')
export('DriftFrame')
start()
for j in range(8):
    x=random.uniform(-1.1,1.1)
    y=random.uniform(-.65,.65)
    h=random.uniform(.65,1.73)
    w=random.uniform(.26,.64)
    stone=loft((x,y,-.15),[(0,w,w*.77),(.24*h,w*1.14,w),(.75*h,w*.91,w*.88,.09),(h,w*.56,w*.67,.14)],'475466',6,.15)
    for c in ('343d51','4e6272','556479','596879','6b7786'):paint(stone,c)
    for panel in stone.data.polygons:panel.material_index=5 if panel.index==19 else random.choice([0,0,1,2,3,4])
    stone.rotation_euler.y=random.uniform(-.23,.32)
    stone.rotation_euler.z=random.uniform(-.8,.8)
export('SlateBeds')
