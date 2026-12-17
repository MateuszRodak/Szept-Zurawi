from pathlib import Path
exec((Path(__file__).parent/'galleries.py').read_text().split('\nstart()')[0])
start()
random.seed(403)
def limb(a,end,r,depth):
    u=Vector(end)-Vector(a)
    obj=beam(a,end,r,r*.86,random.choice(['423735','52413b','3f3739']))
    if depth:
        for i in [-1,1]:
            v=u*.68+Vector((i*u.length*.46,random.uniform(-.45,.45)*u.length,.13))
            limb(end,Vector(end)+v,r*.58,depth-1)
for j in range(7):
    limb((0,0,.39),(cos(j*.9)*.92,sin(j*.9)*.92,-.13),.16,0)
limb((0,0,-.21),(.13,0,1.93),.48,0)
limb((.13,0,1.78),(-.21,.06,3.54),.35,3)
limb((.12,0,1.76),(1.24,-.34,2.52),.2,2)
limb((.11,0,1.56),(-1.32,.56,2.15),.17,2)
export('AshSnag')
start()
for i,n in enumerate([8,7,5,4,3,5,7]):
    for j in range(n):
        pos=((i-3)*.65+.12*(j%2),random.uniform(-.04,.04),.41*j-.05)
        obj=box(pos,(.64,.81,.397),random.choice(['555662','696572','77757a','606470']))
        obj.rotation_euler.z=random.uniform(-.06,.06)
        if j==n-1:
            box((pos[0],pos[1],pos[2]+.21),(.62,.8,.059),'41493a')
        if j==2:box((pos[0],0,pos[2]),(.65,.94,.13),'a08c73')
export('BrokenRampart')
