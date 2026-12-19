import sys
from pathlib import Path
import bpy as b
from mathutils import Vector,Matrix
root=Path(__file__).resolve().parents[2]
s=b.context.scene;rig=b.data.objects['Reed']
s.render.engine='CYCLES';s.cycles.samples=2
s.world=b.data.worlds.new('Studio');s.world.color=(.28,.34,.39)
for rot,power in [((.68,-.52,-.72),4),((-.98,.3,.2),2)]:
    b.ops.object.light_add(type='SUN',rotation=rot);b.context.object.data.energy=power
b.ops.object.camera_add(location=(3,-4.8,3))
cam=b.context.object;s.camera=cam
cam.rotation_euler=(Vector((0,-.48,1.08))-cam.location).to_track_quat('-Z','Y').to_euler()
cam.data.type='ORTHO';cam.data.ortho_scale=3.2 if '--mine' in sys.argv else 2.65
s.render.resolution_x=s.render.resolution_y=320
for name,item in ([('Mine',61)] if '--mine' in sys.argv else [('AxeIdle',83),('AxeStrike',83),('AxeSmash',83)] if '--axe' in sys.argv else [('Slash',1),('Reverse',1),('Thrust',7),('Cleave',8),('Great',6)]):
    old=set(s.objects)
    b.ops.import_scene.gltf(filepath=str(root/('game/assets/items/i%02d.glb'%item)))
    pieces=set(s.objects)-old
    pivot=b.data.objects.new('Review',None);s.collection.objects.link(pivot)
    for o in pieces:
        if not o.parent:o.parent=pivot
    rig.animation_data.action=b.data.actions[name]
    for f in ([1,11,16,19] if name=='Mine' else [9,13,17]):
        s.frame_set(f)
        pivot.matrix_world=rig.pose.bones['Grip'].matrix@Matrix.Translation((0,0 if name=='Mine' else .06,0))@Matrix.Rotation(1.57079633,4,'X').inverted()
        s.render.use_stamp_filename = False
        s.render.filepath=str(root/('logs/'+name+str(f)+'.png'))
        b.ops.render.render(write_still=True)
    for o in pieces:o.hide_render=True
