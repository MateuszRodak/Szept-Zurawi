"""Belt relics. Rendered only as inventory icons."""
from pathlib import Path
exec((Path(__file__).parent/'galleries.py').read_text().split('\nstart()')[0])
for i,(shell,trim,inlay) in enumerate([('293753','e7bf74','9cfff5'),('7e2b28','f2ad52','fff4c9'),('1678a1','bcdeff','f5feff'),
    ('395238','c89741','d5ff64'),('51354c','b69e89','ffa878'),('242337','bf6c38','ffdb71'),
    ('dcecef','35568c','25468c'),('224756','c4b172','99faff'),('532040','d59d72','ffdfe4'),
    ('f3e5c4','ab7948',None)]):
    if "--empty" in __import__("sys").argv and inlay: continue
    if i<3 and "--new" in __import__("sys").argv: continue
    start()
    name='Echo'+str(79+i) if inlay else 'EmptyEgg'
    def radius(t): return .79*sin(t)*(1-.18*cos(t))
    rings=[(cos(t),radius(t),radius(t)) for t in (pi*j/30 for j in range(29,0,-1))]
    loft((0,0,0),rings,shell,36)
    for z in (-.68,-.54,.59):
        r=radius(math.acos(z))
        loft((0,0,z),[(-.052,r,r),(-.012,r+.055,r+.055),(.03,r+.039,r+.039)],trim,36)
    for n in range(10):
        a=n*pi/5
        for sign in (-1,1):
            beam((.57*cos(a),.57*sin(a),.67),(.36*cos(a+sign*.26),.36*sin(a+sign*.26),.91),.046,.046,trim)
    # Fang chevrons, three claw marks and rime star.
    def stroke(x,z,u,v):
        beam((x,-.82,z),(u,-.82,v),.087,.069,inlay)
    if not inlay:
        pass  # Mira's practice egg has no creature or style emblem.
    elif i==0:
        for h in (.06,.37):
            for d in (-1,1): stroke(.36*d,h,0,h-.36)
    elif i==1:
        for d in (-.25,0,.25): stroke(d+.12,.34-abs(d)*.5,d-.12,-.36+abs(d)*.4)
    elif i>=3:
        # Thorn, blade, crossed picks, ice crown, shield and lance.
        paths=[
            [[(-3,3),(1,1),(-1,-1),(3,-3)],[(1,1),(3,2)]],
            [[(0,-4),(0,4)], [(-3,-1),(3,-1)], [(-1,0),(0,4),(1,0)]],
            [[(-3,-3),(2,2)],[(3,-3),(-2,2)],[(-4,1),(-2,3),(0,3),(2,3),(4,1)]],
            [[(-4,2),(-2,0),(0,4),(2,0),(4,2),(3,-2),(-3,-2),(-4,2)]],
            [[(-3,2),(0,3),(3,2),(3,-1),(0,-4),(-3,-1),(-3,2)],[(0,3),(0,-4)]],
            [[(0,-4),(0,4),(-2,0),(2,0),(0,4)]]]
        for path in paths[i-3]:
            for (x,z),(u,v) in zip(path,path[1:]): stroke(x*.105,z*.105,u*.105,v*.105)
    else:
        for j in range(6):
            a=j*pi/3
            stroke(0,0,.42*sin(a),.42*cos(a))
            for d in (-1,1): stroke(.26*sin(a),.26*cos(a),.39*sin(a+d*.31),.39*cos(a+d*.31))
    export(name)
    s=b.context.scene
    s.render.engine='CYCLES';s.cycles.samples=10;s.render.film_transparent=True
    s.world=b.data.worlds.new('Frost');s.world.color=(.5,.57,.72)
    b.ops.object.light_add(type='SUN',rotation=(.72,-.51,0))
    b.context.object.data.energy=4
    b.ops.object.camera_add(location=(0,-6,.62))
    cam=b.context.object;s.camera=cam
    cam.rotation_euler=(-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.type='ORTHO';cam.data.ortho_scale=2.24
    s.render.resolution_x=s.render.resolution_y=160
    s.render.use_stamp_filename = False
    s.render.filepath=str(root/'game/assets/items'/(name+'.png'))
    b.ops.render.render(write_still=True)
