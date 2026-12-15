from pathlib import Path
exec(Path(__file__).with_name("rig.py").read_text())
src=Path(__file__).with_name('forge.py').read_text()
exec(src.split('\nstart()')[0])
hero=src.split('\nstart()')[1].split("save('Courier'")[0]
for name,c,hat in zip(['Elder','Smith','Trader','Scout','Healer','Goblin','Bones'],['543877','84412b','31618b','394765','408560','668e31','cebfa1'],[.46,.06,.22,.33,.15,.02,.08]):
    if name not in ["Goblin","Bones"] and "--foes" in __import__("sys").argv:continue
    start()
    teal=c
    exec(hero.replace('red)','wood)').replace("'ef7137'",'gold').replace('1.96','1.82'))
    loft((0,0,1.72),[(0,.34,.33),(.06,.35,.34),(.08+hat,.09,.08,.08)],c)
    if name in ['Elder','Trader','Smith']:
        loft((0,-.26,1.48),[(-.31,.04,.05),(0,.19,.12)],'e8ddbf' if name=='Elder' else wood)
    if name=='Goblin':
        for k in (-1,1):
            loft((k*.21,0,1.51),[(0,.12,.08),(.24,.01,.01,.34*k)],c)
    if name=='Bones':
        for i in range(4):box((0,-.192,1+i*.07),(.38,.09,.04),'fff1cc')
        for i in range(5):box((.049*(i-2),-.31,1.45),(.034,.05,.083),'fff1cc')
    if name in ["Bones","Goblin"]:rig(name)
    save(name,2.4)
start()
loft((0,0,.8),[(-.32,.22,.48),(0,.34,.73),(.32,.23,.55)],'536478',8,.1)
loft((0,-.64,1.08),[(-.24,.16,.18),(.05,.31,.36),(.26,.21,.23)],'394459')
box((0,-.98,1.03),(.28,.29,.17),'b6bfba')
box((0,-1.14,1.07),(.16,.09,.12),ink)
for side in [-1,1]:
    loft((side*.17,-.66,1.24),[(0,.14,.12),(.32,.01,.01,.05*side)],ink,5)
    box((side*.147,-.93,1.18),(.07,.04,.05),gold)
    for front in [True,False]:
        b.ops.object.empty_add(location=(side*.18,-.43 if front else .43,.73))
        joint=b.context.object
        joint.name=('Arm' if front else 'Leg')+('L' if side<0 else 'R')
        loft((0,0,0),[(-.73,.08,.13),(-.32,.07,.07),(0,.15,.15)],'394459').parent=joint
rig('Wolf')
save('Wolf',2)
if '--foes' in __import__('sys').argv:__import__('sys').exit(0)
start()
loft((0,0,0),[(-.22,.04,.04),(.08,.04,.04)],wood)
loft((0,0,0),[(.08,.105,.04),(.87,.07,.027),(1.15,.003,.003)],'c8edff',4)
box((0,0,.08),(.47,.092,.073),gold)
box((0,0,-.23),(.105,.105,.09),gold)
for frame,angle in [(1,0),(6,-.65),(13,1.5),(24,0)]:
    for obj in b.context.scene.objects:
        obj.rotation_euler.y=angle
        obj.keyframe_insert(data_path='rotation_euler',frame=frame)
b.context.scene.frame_set(1)
save('Dawn',1.6)
start()
for k in [-1,1]:
    for j in range(6):
        loft((k*2,0,j*.66),[(0,.56,.58),(.61,.55,.57)],'74808a',8,.09)
    for j in range(4):
        t=(j+.5)*math.pi/8
        box((k*2*math.cos(t),0,3.98+2*math.sin(t)),(.94,1.15,.88),'868993',k*(math.pi/2-t))
    box((k*2,0,3.9),(1.48,1.47,.38),wood)
    box((k*2,-.69,3),(.77,.08,1.7),'206575')
    box((k*2,-.75,3),(.37,.08,.37),gold,.785)
save('Arch',6.6)
