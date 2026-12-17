"""The astronomers' lantern above the rime basin."""
from pathlib import Path
exec((Path(__file__).parent/'galleries.py').read_text().split('\nstart()')[0])
start()
slate='263957';snow='DEEAF2';brass='C99759';oak='513748';glass='FFD683'
def course(x,y,z,r,h,c,r2=None,n=12):
    return loft((x,y,z),[(0,r,r),(h,r2 if r2!=None else r,r2 if r2!=None else r)],c,n)
def radial(x,y,a,r,z,d,c):
    o=box((x+cos(a)*r,y+sin(a)*r,z),d,c)
    o.rotation_euler.z=a
    return o
def spire(x,y,z,r,h):
    for i in range(4):
        w=r*(1-i*.238)
        v=max(.07,w-r*.305)
        course(x,y,z+i*h*.25,w,.18,brass)
        course(x,y,z+i*h*.25+.16,w,h*.25,slate,v)
        course(x,y,z+i*h*.25+.23,w*.98,h*.25,snow,v)
    course(x,y,z+h,.115,1.8,brass,.025)
    course(x,y,z+h+.6,.08,.42,'69BCC8',.36,6)
    course(x,y,z+h+1.02,.36,.48,'69BCC8',.01,6)
course(0,0,-2,4,3.2,'596070',3.65)
course(0,0,1,3.55,11,'828999',2.52)
for z,r in [(1,3.9),(5,3.38),(10.9,2.95),(12.2,3.88),(16,3.75)]:
    course(0,0,z,r,.23,oak)
    course(0,0,z+.23,r,.14,snow,r-.12)
for i in range(12):
    a=i*pi/6
    for z,r in [(3.3,3.3),(8.2,2.86)]:
        radial(0,0,a,r-.09,z,(.38,.88,2.12),slate)
        radial(0,0,a,r+.11,z,(.1,.52,1.71),glass)
        radial(0,0,a,r+.17,z,(.08,.56,.11),oak)
        radial(0,0,a,r+.17,z,(.08,.072,1.76),oak)
        radial(0,0,a,r+.14,z-1,(.53,1.04,.16),snow)
    beam((2.44*cos(a),2.44*sin(a),9.35),(3.75*cos(a),3.75*sin(a),12.32),.34,.35,oak)
    radial(0,0,a,3.35,14.23,(.32,.32,3.65),oak)
    radial(0,0,a,3.37,13,(.46,.46,.23),brass)
    for j in range(3):
        q=a+.13*j
        course(3.66*cos(q),3.66*sin(q),11.98,.016,.42+random.random()*.35,'B2DAEC',.106,5)
course(0,0,12.41,2.76,3.6,'42547B')
for i in range(12):
    radial(0,0,i*pi/6,2.69,14.31,(.16,1.07,2.72),glass)
spire(0,0,16,4.52,8.9)
for x,y,h in [(-2.87,.6,10.8),(2.65,-1.62,7.2)]:
    course(x,y,-1,1.55,h+1,'687489',1.33,8)
    for z in [1.32,h-.48]: course(x,y,z,1.59,.23,snow,1.54,8)
    for i in range(8): radial(x,y,i*pi/4,1.32,h-1.6,(.14,.36,1.48),glass)
    spire(x,y,h,1.99,4.12)
export('Watchspire')
