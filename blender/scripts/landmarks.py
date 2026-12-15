from pathlib import Path
src=Path(__file__).with_name('couriers.py').read_text()
exec(src.split('def finish_body')[0])
exec(Path(__file__).with_name('forge.py').read_text().split('\nstart()')[0])
ivory='fff1ca';night='13142c';iron='617282'
slate='37425a';ash='616579';ochre='cc7d37';oat='ffda91';chestnut='703633';beam='462834';pine='13535c';aqua='51ddcb'
def pack(label,h):
    group(list(b.context.scene.objects),label)
    save(label,h)
def post(x,y,h):
    band(x,h*.5,.087,.071,h,beam,y,n=8)
    for z in [.14,h-.13,h]:band(x,z,.103,.101,.076,ochre,y,n=8)
    gem(x,h+.1,.071,.104,gold,y)
def pennant(x,y,z,c):
    cut([(x-.22,z),(x+.22,z),(x+.22,z-.57),(x,z-.81),(x-.22,z-.57)],c,y,.02)
    cut([(x-.17,z-.3),(x,z-.415),(x+.17,z-.3),(x,z-.51)],oat,y-.03,.01)
def pot(x,y,h,c):
    loft((x,y,0),[(0,h*.22,h*.22),(h*.4,h*.36,h*.36),(h*.74,h*.32,h*.32),(h*.9,h*.177,h*.177),(h,h*.19,h*.19)],c,9)
    band(x,h*.96,h*.226,h*.23,.08*h,gold,y)
    band(x,h*.58,h*.361,h*.345,.073*h,oat,y)
def stall(c):
    for k in [-1,1]:
        post(1.48*k,-.46,2.24)
        post(1.48*k,.46,2.67)
        link((1.48*k,.44,2.58),(1.48*k,-.73,2.06),.067,.073,beam)
        link((1.48*k,-.47,1.51),(.98*k,-.47,2.1),.065,.06,beam)
    for j in range(9):
        x=(j-4)*.38
        col=c if j%2==0 else oat
        o=box((x,0,2.374),(.385,1.64,.055),col);o.rotation_euler.x=.412
        cut([(x-.19,2.077),(x+.19,2.077),(x+.19,1.904),(x,1.814),(x-.19,1.904)],col,-.755,.026)
    for s in [-1,1]:
        band(s*1.1,1.609,.042,.042,.83,beam,-.512)
        gem(s*1.1,1.442,.159,.217,'ff8823',-.516)
        for z in [1.29,1.596]:band(s*1.1,z,.15,.142,.08,beam,-.515)
    for j in range(11):box(((j-5)*.24,-.139,.424),(.228,.669,.834),chestnut if j%2 else wood)
    for z in [.097,.753]:box((0,-.489,z),(2.81,.086,.102),beam)
    box((0,-.135,.892),(2.83,.869,.127),wood)
start()
stall('b4394c')
for j in range(3):
    x=(j-1)*.84
    box((x,-.152,1.),(.756,.57,.119),beam)
    for k in [-1,1]:
        box((x+k*.359,-.144,1.081),(.047,.561,.183),ochre)
        box((x,-.149+k*.27,1.081),(.755,.053,.172),ochre)
    for i in range(8):
        xx=x+(i%4-1.5)*.158
        yy=-.257+i//4*.193
        gem(xx,1.19,.107,.116,[red,'8eae49',gold][j],yy)
        shard((xx,yy,1.272),(xx+.034,yy,1.356),.031,'417044')
pot(1.24,-.84,.856,'356476');pot(1.63,-.79,.596,red)
pennant(-1.48,-.59,1.71,red)
pack('FruitExchange',3.3)
start()
stall('27755e')
for j in range(7):
    x=(j-3)*.338;y=-.15
    gem(x,1.13,.144,.186,['28b59c','b64069','6795e0'][j%3],y)
    band(x,1.321,.063,.071,.152,gold,y)
    band(x,1.414,.053,.054,.072,wood,y)
for k in [-1,1]:
    x=k*1.3
    pot(x,-.784,.7,'b4623d')
    for j in range(8):
        a=j*pi/4
        link((x,-.784,.68),(x+.273*cos(a),-.784+.229*sin(a),1.02+.1*cos(j)),.036,.01,'729749')
        gem(x+.273*cos(a),1.02+.1*cos(j),.073,.089,ivory if j%2 else 'b689ce',-.784+.229*sin(a))
pack('Apothecary',3.3)
start()
for k in [-1,1]:
    post(1.49*k,-.56,2.45)
    link((1.49*k,-.56,1.74),(k,-.56,2.37),.066,.068,beam)
box((0,-.56,2.358),(3.36,.157,.165),beam)
for j in range(10):
    o=box((.36*(j-4.5),-.09,2.597),(.362,1.75,.112),slate if j%2 else ash);o.rotation_euler.x=.32
for j in range(5):box((0,.14,.196+j*.37),(1.68-j*.164,1.01,.385),ash if j%2 else slate)
box((0,.14,2.391),(.83,.854,1.794),slate)
for j in range(5):box((0,.14,1.583+j*.388),(.943,.922,.117),ash)
box((0,.14,3.319),(1.18,1.09,.236),beam)
box((0,-.424,.794),(.947,.26,1.009),night)
box((0,-.571,.716),(.664,.111,.708),'d74420')
for k in [-1,1]:
    for j in range(3):box((k*.527,-.524,.347+j*.319),(.189,.266,.304),slate)
    for j in range(3):
        t=(j+.5)*pi/6
        box((k*.526*cos(t),-.524,1.05+.523*sin(t)),(.28,.29,.298),ash,k*(pi/2-t))
    pennant(k*1.46,-.674,2.117,'af4524')
for j in range(6):shard(((j-2.5)*.103,-.684,.361),((j-2.5)*.087,-.673,.7+.251*sin(j*1.51)),.104,'ffba46')
band(-1.03,.298,.352,.311,.596,wood,-.775)
for z in [.105,.499]:band(-1.03,z,.361,.357,.066,beam,-.775)
box((-1.03,-.775,.667),(.544,.378,.15),slate)
box((-1.03,-.775,.821),(.765,.349,.167),iron)
pack('Kiln',3.65)
start()
for k in [-1,1]:
    x=2*k
    for j in range(8):
        r=.706 if j in [0,1,6,7] else .537
        loft((x,0,j*.497),[(0,r,r),(.476,r*.966,r*.968)],slate if j%2 else ash,8,.079)
    for j in range(6):
        angle=(j+.5)*pi/12
        box((k*2*cos(angle),0,3.942+2*sin(angle)),(.706,1.22,.55),ash if j%2 else slate,k*(pi/2-angle))
    for j in range(4):box((k*2,-.567,.7+j*.65),(.119,.06,.119),aqua,.785)
    band(x,4.1,.69,.544,.378,ochre)
    shard((x,0,4.142),(x,0,5.364),.452,slate)
    pennant(x,-.696,3.7,pine)
    for j in range(8):
        a=j*.86
        gem(x+.48*cos(a),3.7-.144*j,.184,.247,'577342',-.62+.23*sin(a))
for r,c in [(1.025,ochre),(.798,slate),(.757,aqua)]:loop(0,5.647,r,c,-.685,.055)
for k in [-1,1]:
    cut([(0,5.609),(.724*k,6.016),(.48*k,5.55),(0,5.33)],gold,-.801,.089)
    for j in range(3):shard((k*(.12+j*.111),-.856,5.47+j*.052),(k*(.33+j*.126),-.858,5.13+j*.12),.061,oat)
link((0,-.82,5.53),(.12,-.82,5.976),.076,.049,gold)
shard((.12,-.82,5.976),(.432,-.82,5.941),.066,gold)
pack('SealGate',6.9)
