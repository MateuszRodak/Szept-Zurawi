import bpy as b
from mathutils import Vector

def rig(name):
    scene=b.context.scene
    pivots=[o for o in scene.objects if o.type=='EMPTY']
    pieces=[o for o in scene.objects if o.type=='MESH']
    b.context.view_layer.update()
    b.ops.object.armature_add(enter_editmode=True)
    obj=b.context.object
    obj.name=name+'Rig'
    bones=obj.data.edit_bones
    base=bones[0]
    base.name='Spine'
    base.head=(0,0,.65)
    base.tail=(0,0,1.2)
    for p in pivots:
        bone=bones.new('Joint_'+p.name)
        bone.head=p.location
        bone.tail=p.location+Vector((0,0,-.52))
        bone.parent=base
    b.ops.object.mode_set(mode='OBJECT')
    for mesh in pieces:
        group='Joint_'+mesh.parent.name if mesh.parent else 'Spine'
        world=mesh.matrix_world.copy()
        mesh.parent=obj
        mesh.matrix_world=world
        mesh.vertex_groups.new(name=group).add(list(range(len(mesh.data.vertices))),1.,'REPLACE')
        mesh.modifiers.new(name='Deform',type='ARMATURE').object=obj
    for p in pivots:b.data.objects.remove(p,do_unlink=True)
    scene.frame_start=1
    scene.frame_end=25
    obj.animation_data_create()
    for title in ['Idle','Walk','Strike']:
        action=b.data.actions.new(title)
        action.use_fake_user=True
        obj.animation_data.action=action
        for frame,strength in [(1,0),(7,1),(13,0),(19,-1),(25,0)]:
            for pose in obj.pose.bones:
                pose.rotation_mode='XYZ'
                spine=pose.name=='Spine'
                if title=='Idle':angle=.026*strength if spine else 0
                elif title=='Walk':angle=0 if spine else strength*(.6 if pose.name in ['Joint_ArmR','Joint_LegL'] else -.6)
                else:angle=(.44 if spine else (-1.24 if 'Arm' in pose.name else 0))*strength
                pose.rotation_euler.x=angle
                pose.keyframe_insert(data_path='rotation_euler',frame=frame)
    scene.frame_set(1)
