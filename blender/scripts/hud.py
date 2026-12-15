"""Small courier kit, shared studio with inventory."""
from pathlib import Path
src=Path(__file__).with_name('items.py').read_text()
exec(src.split('def make(i):')[0])
dest=root/'game/assets/hud'
dest.mkdir(exist_ok=True)
def slab(x,z,w,h,d,c,y=0,a=0):
    b.ops.mesh.primitive_cube_add(size=1,location=(x,y,z))
    o=paint(b.context.object,c);o.dimensions=(w,d,h)
    b.ops.object.transform_apply(location=False,rotation=False,scale=True)
    edge=o.modifiers.new('Round','BEVEL');edge.width=min(w,h,d)*.23;edge.segments=3
    o.rotation_euler.y=a
for name in ['bag','hero','quests','map','skills','forge','settings','dodge','heavy']:
    b.ops.wm.read_factory_settings(use_empty=True)
    s=b.context.scene
    if name=='bag':
        loop(0,.37,.16,gold)
        slab(0,0,.81,.88,.44,hide)
        slab(0,.24,.87,.39,.2,'cd7841',-.24)
        slab(0,-.22,.62,.35,.21,'ad6233',-.27)
        for k in [-1,1]:
            slab(.28*k,.1,.102,.69,.07,ink,-.4)
            slab(.28*k,.02,.155,.13,.06,gold,-.45)
        jewel(0,.16,-.37,jade,.093)
    if name=='hero':
        cut([(-.49,-.41),(-.46,-.19),(-.18,-.045),(.18,-.045),(.46,-.19),(.49,-.41)],jade)
        gem(0,.15,.25,.32,ink)
        gem(0,.11,.197,.228,'ce8657',-.12,.15)
        for k in [-1,1]:
            gem(k*.09,.13,.027,.039,ink,-.257)
            slab(k*.13,-.17,.35,.086,.07,gold,-.19,-k*.48)
        gem(.18,.36,.065,.285,white,-.14,.047,.53)
        jewel(0,-.253,-.21,red,.072)
    if name=='quests':
        for k in [-1,1]:
            slab(k*.26,0,.55,.72,.14,hide,0,k*.105)
            slab(k*.24,.04,.47,.66,.085,white,-.12,k*.105)
            for j in range(4):slab(k*.245,.217-j*.11,.306,.025,.02,hide,-.17,k*.105)
        slab(.096,-.26,.1,.39,.025,red,-.196)
    if name=='skills':
        slab(0,0,.73,.92,.19,'284984')
        slab(-.31,0,.12,.92,.23,ink,-.04)
        for k in [-1,1]:slab(0,k*.37,.74,.08,.04,gold,-.12)
        loop(.033,0,.211,gold,-.125,.025)
        jewel(.033,0,-.17,'5feadc',.12)
    if name=='map':
        loop(0,.46,.105,gold)
        gem(0,0,.464,.464,ink,0,.12)
        loop(0,0,.441,gold,-.06)
        for k,c in [(1,red),(-1,white)]:
            cut([(-.13*k,.073*k),(.22*k,.368*k),(.13*k,-.073*k)],c,-.16,.03)
        jewel(0,0,-.21,gold,.06)
    if name=='settings':
        loop(0,0,.312,iron,0,.118)
        loop(0,0,.193,gold,-.058,.048)
        for i in range(9):
            a=i*math.tau/9
            slab(.427*math.sin(a),.427*math.cos(a),.144,.2,.17,iron,0,a)
    if name=='forge':
        cut([(-.54,-.05),(.48,-.05),(.34,-.23),(.22,-.23),(.32,-.44),(-.29,-.44),(-.16,-.22),(-.39,-.18)],iron)
        slab(.16,.18,.1,.84,.13,hide,-.12,-.87)
        slab(-.106,.394,.43,.215,.23,gold,-.13,.702)
    if name=='dodge':
        for i in range(3):
            x=.23*i-.26
            cut([(x-.22,.34),(x+.19,0),(x-.22,-.34),(x-.07,0)],['257784','43bca7',white][i],-.13*i)
    if name=='heavy':
        for k in [-1,1]:
            cut([(0,.5),(.18*k,.1),(0,-.45)],white if k<0 else iron)
            cut([(.16*k,-.16),(.5*k,.15),(.39*k,-.21),(.13*k,-.42)],gold)
    b.context.preferences.filepaths.save_version=0
    b.ops.wm.save_as_mainfile(filepath=str(root/'blender/models'/('ui_'+name+'.blend')),compress=True)
    i=-1
    exec('if True:\n'+src[src.index('    points=[o.matrix_world'):].replace('320','160'))
