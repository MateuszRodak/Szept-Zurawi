from pathlib import Path
import bpy as b
from mathutils import Vector
root=Path(__file__).resolve().parents[2]
for name in ['Courier','Elder','Trader','Smith','Scout','Healer','Wolf','Goblin','Bones']:
    b.ops.wm.open_mainfile(filepath=str(root/'blender/models'/(name+'.blend')))
    s=b.context.scene
    s.world=b.data.worlds.new('Clouds')
    s.world.color=(.32,.37,.45)
    s.render.engine='CYCLES';s.cycles.samples=10;s.cycles.use_denoising=False
    s.render.film_transparent=True
    for rot,power in [((.67,-.49,-.58),4.4),((-.86,.4,.05),3)]:
        b.ops.object.light_add(type='SUN',rotation=rot);b.context.object.data.energy=power
    y,z,h={'Wolf':(-.83,1.205,1.15),'Goblin':(-.24,1.49,1.37),'Bones':(0,1.78,1.11)}.get(name,(0,1.6,1.025))
    b.ops.object.camera_add(location=(1.74 if name=='Wolf' else 1.04,-4.2,2.18))
    cam=b.context.object;s.camera=cam
    cam.rotation_euler=(Vector((0,y,z))-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.type='ORTHO';cam.data.ortho_scale=h
    s.render.resolution_x=s.render.resolution_y=256
    s.render.use_stamp_filename = False
    s.render.filepath=str(root/'game/assets/faces'/(name+'.png'))
    b.ops.render.render(write_still=True)
