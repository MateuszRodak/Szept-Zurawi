"""Forged mine torch, local origin on the wooden upright, flame seat at +0.55 m."""
from pathlib import Path
exec(Path(__file__).with_name("items.py").read_text().split("exec(Path(")[0])
b.ops.wm.read_factory_settings(use_empty=True)
steel='394156'
brass='c18042'
def rod(a,z,r,c):
    a,z=Vector(a),Vector(z)
    p=(a+z)*.5
    o=band(p.x,p.z,r,r,(z-a).length,c,p.y)
    o.rotation_euler=(z-a).to_track_quat('Z','Y').to_euler()
cut([(0,.13),(.092,.04),(.092,-.30),(0,-.4),(-.092,-.30),(-.092,.04)],steel,0,.026)
for h in (.06,-.32): gem(0,h,.024,.024,brass,-.031,.02)
rod((0,0,-.06),(0,-.47,-.06),.033,steel)
rod((0,0,-.27),(0,-.38,-.06),.02,steel)
rod((0,-.36,-.31),(0,-.55,.27),.045,'75402b')
for h in [-.11,-.04,.132]:
    band(0,h,.065,.065,.05,brass,-.36-(h+.31)*.328).rotation_euler.x=.317
band(0,.224,.069,.132,.169,steel,-.55)
for h,r in [(.155,.083),(.289,.138)]: band(0,h,r,r,.025,brass,-.55)
for j in range(8):
    a=j*math.pi/4
    rod((.076*math.cos(a),-.55+.076*math.sin(a),.16),(.134*math.cos(a),-.55+.134*math.sin(a),.31),.009,'717687')
gem(0,.305,.116,.039,'ed6825',-.55,.116)
b.context.preferences.filepaths.save_version=0
b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models/MineSconce.blend'),compress=True)
b.ops.export_scene.gltf(filepath=str(root/'game/assets/MineSconce.glb'),export_format='GLB',export_apply=True)
