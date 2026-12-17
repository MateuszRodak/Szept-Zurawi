from pathlib import Path
exec((Path(__file__).parent/'galleries.py').read_text().split('\nstart()')[0])
def finish(name):
    for o in list(b.context.scene.objects):
        if o.type=='MESH' and len(o.data.vertices)==8:
            b.context.view_layer.objects.active=o
            b.ops.object.select_all(action='DESELECT')
            o.select_set(True)
            b.ops.object.transform_apply(location=False,rotation=False,scale=True)
            m=o.modifiers.new('Worn edges','BEVEL')
            m.width=.035
            b.ops.object.modifier_apply(modifier=m.name)
    export(name)
gold='C99B52'
jade='57DBD1'
start()
for i in range(5):
    for j in range(4):
        x=(j-1.5)*1.24+(.28 if i%2 else 0)
        if i>1 and i+j>5: continue
        box((x,0,.26+i*.53),(1.21,.85+random.random()*.09,.52),random.choice(['736D61','938578','817C70']),random.uniform(-.022,.022))
        if i+j==5 or i==4:
            loft((x,0,.5+i*.53),[(0,.64,.49),(.13,.5,.4)],'667139',11,.21)
finish('Remnant')
start()
for z,r,h in [(0,.87,.3),(.3,.7,.25),(.55,.6,.18),(.73,.52,3.2),(3.93,.62,.18),(4.11,.74,.3)]:
    loft((0,0,z),[(0,r,r),(h*.92,r*.97,r*.97),(h,r*.91,r*.91)],'958875',12,.025)
for i in range(12):
    a=i*pi/6
    loft((.49*cos(a),.49*sin(a),.74),[(0,.055,.055),(3.1,.048,.048)],'B2A289')
for z in [1,3.64]:
    loft((0,0,z),[(0,.57,.57),(.09,.57,.57)],'597368',12)
finish('Pillar')
start()
for i in range(6):
    box((0,i*.43,.055*i),(5,.44,.11*i+.15),'948B76')
finish('Procession')
start()
for i in range(-5,6):
    box((i*.25,0,1.42),(.234,.18,2.85),'264C53')
for h in [.18,.38,2.46,2.66]: box((0,-.12,h),(2.72,.1,.09),gold)
for s in [-1,1]:
    for j in range(4):
        beam((0,-.17,1.1+j*.16),(s*(1.18-.13*j),-.17,2.25-j*.045),.065,.08,jade)
    beam((0,-.17,.48),(s*1.17,-.17,1.35),.07,.08,gold)
loft((0,-.22,1.21),[(-.5,.02,.02),(0,.21,.17),(.5,.01,.01)],jade)
finish('Wings')
start()
box((0,0,.84),(1.8,.85,.13),'82512F')
for s in [-1,1]:
    box((s*.68,0,.4),(.19,.62,.8),'533527')
    box((s*.68,0,.55),(.22,.67,.06),gold)
for j,c in enumerate([jade,'BF546A','95B1E4']):
    x=(j-1)*.52
    loft((x,0,.9),[(0,.19,.19),(.11,.14,.14)],gold)
    loft((x,0,1),[(0,.1,.1),(.28,.155,.155),(.52-.1*abs(j-1),.01,.01)],c,6)
finish('Lapidary')
start()
b.ops.import_scene.gltf(filepath=str(root/'game/assets/Elder.glb'))
print('ELDER',[(o.name,tuple(o.dimensions)) for o in b.context.scene.objects])
loft((0,0,0),[(.15,.39,.33),(.81,.31,.26),(1.27,.34,.26),(1.43,.27,.25)],'215262',16)
for h,r in [(.21,.39),(.86,.32),(1.3,.35)]:
    loft((0,0,h),[(0,r,r*.86),(.045,r,r*.86)],gold,16)
for s in [-1,1]:
    beam((s*.21,.22,1.41),(0,.29,1.08),.035,.035,gold)
loft((0,.29,1.05),[(-.11,.01,.01),(0,.075,.05),(.11,.01,.01)],jade)
loft((0,0,1.81),[(0,.245,.24),(.08,.255,.25),(.22,.17,.17),(.31,.03,.03,.09)],'224456',16)
loft((0,0,1.81),[(0,.25,.25),(.04,.26,.26)],gold,16)
b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models/Runemaster.blend'),compress=True)
b.ops.export_scene.gltf(filepath=str(root/'game/assets/Runemaster.glb'),export_format='GLB')
