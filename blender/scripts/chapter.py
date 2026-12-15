from pathlib import Path
src=Path(__file__).with_name('forge.py').read_text()
exec(src.split('\nstart()')[0])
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
