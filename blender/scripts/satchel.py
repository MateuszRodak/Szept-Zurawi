from pathlib import Path
exec((Path(__file__).parent/'bestiary.py').read_text().split("fur='445b78'")[0])
gold='edb659';patina='684032';silver='c1edff'
reset()
name='CourierSatchel'
loft((0,0,0),[(-.31,.20,.09),(-.28,.32,.14),(-.19,.36,.175),(.14,.34,.15),(.21,.30,.11)],'763819',24)
loft((0,-.035,0),[(-.047,.18,.16),(-.02,.315,.17),(.18,.36,.15),(.24,.31,.12)],'c47539',24)
for d in (-1,1):
    link((.25*d,0,.2),(.14*d,0,.35),.034,.03,'562413')
    for j in range(9):
        x=d*(.04+j*.028)
        def stitch(x): return (x,-.041-.17*(1-(x/.32)**2)**.5,-.015+.05*(x/.3)**2)
        link(stitch(x),stitch(x+d*.016),.005,.005,'ffca79')
link((-.14,0,.35),(.14,0,.35),.03,.03,'562413')
link((0,-.209,-.154),(0,-.187,.19),.052,.044,'54220e')
oval((0,-.247,-.054),(.083,.025,.084),gold)
oval((0,-.266,-.054),(.054,.015,.054),'1d5656')
for d in (-1,1):link((0,-.284,-.068),(.042*d,-.28,-.026),.009,.004,gold)
if True:
    b.ops.object.select_all(action='SELECT')
    b.context.view_layer.objects.active=list(b.context.scene.objects)[0]
    b.ops.object.join();b.ops.object.transform_apply(location=True,rotation=True,scale=True)
    b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models'/(name+'.blend')),compress=True)
    b.ops.export_scene.gltf(filepath=str(root/'game/assets/items'/('i%d.glb'%(89))),export_format='GLB')
    s=b.context.scene;s.render.engine='CYCLES';s.cycles.samples=12;s.cycles.use_denoising=False
    s.world=b.data.worlds.new('Frost');s.world.color=(.38,.46,.58)
    for rot,power in [((1.,-.3,-.56),3),((1.66,0,.8),1.6)]:
        b.ops.object.light_add(type='SUN',rotation=rot);b.context.object.data.energy=power
    b.ops.object.camera_add(location=(.43,-2,.42))
    cam=b.context.object;s.camera=cam;cam.rotation_euler=(-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.type='ORTHO';cam.data.ortho_scale=.92
    s.render.resolution_x=s.render.resolution_y=192;s.render.film_transparent=True
    s.render.use_stamp_filename = False
    s.render.filepath=str(root/'game/assets/items'/('i%d.png'%(89)))
    b.ops.render.render(write_still=True)
