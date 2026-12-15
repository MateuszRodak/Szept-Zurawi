from pathlib import Path
exec(Path(__file__).with_name('landmarks.py').read_text().split('def post')[0])
import random
for variant in range(2):
    start()
    random.seed(87+variant)
    bark='b7ad88' if not variant else '604443'
    leaves=['487451','83a255','a7ae55','638744'] if not variant else ['235752','357066','58916a','759e67']
    last=(0,0,0)
    for i in range(8):
        p=(.17*sin(i*.69),.056*i,.82*(i+1))
        link(last,p,.23-i*.023,.204-i*.023,bark,11)
        if i<2:
            for j in range(5):
                link((last[0],last[1],last[2]+j*.147),(last[0]+.018,last[1]+.01,last[2]+j*.147+.036),.235-i*.023-j*.004,.231-i*.023-j*.004,'584439',9)
        if i>=2:
            for j in range(3):
                angle=i*2.39+j*2.09
                end=Vector(p)+Vector((cos(angle),sin(angle),.64))*(1.38-.155*(i-2))
                link(last,end,.09,.028,bark)
                for a in range(5):
                    tip=end+Vector((random.uniform(-.6,.6),random.uniform(-.6,.6),random.random()*.67))
                    link(end,tip,.032,.01,bark)
                    o=oval(tip,(.79,.65,.56),leaves[min(3,(i+a)//3)])
                    for v in o.data.vertices:v.co*=random.uniform(.82,1.19)
        last=p
    for j in range(7):
        link((0,0,.39),(.73*cos(j),.73*sin(j),.028),.154,.035,bark)
    pack(['Birch','Alder'][variant],9)
start()
for i in range(10):
    t=i*2.4
    axis=Vector((cos(t),sin(t),0))
    across=Vector((-sin(t),cos(t),0))
    prev=Vector((0,0,0))
    for j in range(1,8):
        p=axis*j*.065+Vector((0,0,.35*sin(j*.36)+i*.009))
        link(prev,p,.009,.006,'819641',5)
        for k in [-1,1]:
            v=p+across*k*.018*(8-j)+axis*.069
            link(p,v,.026-.002*j,.002,['458052','759946','88ab4f'][i%3],5)
        prev=p
pack("Fern",1.3)
start()
for i in [-1,1]:
    link((.57*i,0,0),(.57*i,0,1.55),.087,.069,beam)
    for j in range(2):
        box((i*.32,0,1.65+j*.09),(.84,.59,.109),['754130','375658'][j],i*.52)
for h in [.35,1.22]:box((0,0,h),(1.3,.19,.1),beam)
box((0,0,.8),(.74,.12,.91),pine)
for d in [-1,1]:
    cut([(0,.79),(d*.32,1.08),(d*.19,.786),(0,.706)],oat,-.08,.04)
link((0,-.106,.56),(0,-.11,1.03),.033,.017,gold)
for j in range(5):
    x=(j-2)*.14
    link((x,-.21,.31),(x,-.21,.45+.05*(j%2)),.039,.039,oat)
    oval((x,-.21,.485+.05*(j%2)),(.022,.022,.054),'ff992b')
pack("Shrine",2.5)
