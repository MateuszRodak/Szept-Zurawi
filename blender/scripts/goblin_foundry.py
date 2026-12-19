"""Bloomery built around a riveted, firebrick-lined shaft. Front faces -Y."""
from pathlib import Path
from math import sin, cos, pi, tau
import bpy
root = Path(__file__).resolve().parents[2]
bpy.ops.wm.read_factory_settings(use_empty=True)

def mat(name, rgb, metal=0, heat=0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    s = m.node_tree.nodes.get('Principled BSDF').inputs
    s['Base Color'].default_value = (*rgb,1)
    s['Metallic'].default_value = metal
    if heat:
        s['Emission Color'].default_value = (*rgb,1)
        s['Emission Strength'].default_value = heat
    return m

iron = mat('Scale', (.075,.083,.09),.55)
brass = mat('Hammered brass',(.49,.24,.064),.55)
gold = mat('Slag',(1,.17,.015),0,3)
hot = mat('Iron',(1,.52,.06),0,4)
brick = [mat('Firebrick',(.19+i*.045,.082+i*.017,.052+i*.014)) for i in range(4)]

def finish(m, bevel=.02):
    o=bpy.context.object
    o.data.materials.append(m)
    mod=o.modifiers.new('Worn edges','BEVEL')
    mod.width=bevel
    mod.segments=2
    return o

def box(pos,size,m,angle=0):
    bpy.ops.mesh.primitive_cube_add(size=1,location=pos)
    bpy.context.object.dimensions=size
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    finish(m).rotation_euler.z=angle

def tube(pos,r,h,m,t=0):
    bpy.ops.mesh.primitive_cylinder_add(vertices=16,location=pos,radius=r,depth=h)
    finish(m).rotation_euler.x=t

tube((0,0,.18),2.24,1,iron)
for j in range(8):
    r=1.84-.094*j
    z=.89+.43*j
    tube((0,0,z),r-.09,.46,iron)
    for i in range(16):
        a=tau*(i+.5*(j%2))/16
        box((r*cos(a),r*sin(a),z),(.34,r*.39,.41),brick[(i*7+j*j)%4],a)
    if j in (0,3,7):
        tube((0,0,z+.17),r+.23,.155,iron)
        for i in range(16):
            a=tau*i/16
            tube(((r+.22)*cos(a),(r+.22)*sin(a),z+.17),.056,.104,brass)
for x in (-1,1):
    tube((x*1.94,0,1.67),.36,2.95,iron)
    for z in (.8,1.12,2.72,3.04):
        tube((x*1.94,0,z),.42,.12,brass)
    tube((x*1.94,0,3.2),.29,.34,gold)
    for j in range(4):
        box((x*(1.71-.085*j),-.77,1.25+j*.53),(.26,.26,.7),iron)
for r,z,h,m in [(1.13,4.52,1.12,iron),(1.3,4.26,.15,brass),(1.21,4.88,.18,brass),(1.26,5.21,.38,iron)]:
    tube((0,0,z),r,h,m)
for i in range(12):
    a=tau*i/12
    box((1.13*cos(a),1.13*sin(a),4.59),(.042,.18,.36),gold,a)
for r,y,m in [(1.06,-1.62,iron),(.92,-1.76,brass),(.81,-1.88,iron),(.72,-1.96,gold)]:
    tube((0,y,1.46),r,.31,m,pi/2)
for i in range(-3,4):
    box((i*.2,-2.14,1.46),(.076,.11,1.55-.058*i*i),iron)
box((0,-2,.66),(1.33,1.61,.38),iron)
box((0,-2.16,.862),(.83,1.17,.036),hot)
for x in (-.51,.51):
    box((x,-2.16,.92),(.15,1.3,.22),brass)
bpy.ops.object.select_all(action='SELECT')
for o in bpy.context.selected_objects:
    bpy.context.view_layer.objects.active=o
    bpy.ops.object.modifier_apply(modifier='Worn edges')
bpy.ops.object.join()
bpy.context.scene.cursor.location=(0,0,0)
bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
bpy.context.object.name='Copper throat'
bpy.ops.wm.save_as_mainfile(filepath=str(root/'blender/models/Bloomery.blend'))
bpy.ops.export_scene.gltf(filepath=str(root/'game/assets/Bloomery.glb'))
