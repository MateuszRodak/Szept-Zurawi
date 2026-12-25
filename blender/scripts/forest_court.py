"""Furnishings of the couriers' assembly court and the vaulted archive of Mira."""
from pathlib import Path
exec((Path(__file__).parent / "galleries.py").read_text().split("\nstart()")[0])

slate, lip, patina, ochre, ink = "57596b", "b3a68a", "357977", "cf9849", "343343"
ashlar = [slate, "696879", "797584", "82808a", "716e76"]


def begin():
    start()
    b.context.scene.render.use_stamp_filename = False
    b.context.preferences.filepaths.save_version = 0


def block(p, dimensions, colour, bevel=.025, angle=0):
    obj = box(p, dimensions, colour, angle)
    mod = obj.modifiers.new("Chipped arris", 'BEVEL')
    mod.width = min(.085, bevel / max(dimensions))
    mod.segments = 1
    return obj


def finish(name):
    b.ops.object.select_all(action="SELECT")
    b.ops.object.convert(target="MESH")
    export(name)


def glow(obj, rgb):
    material = obj.data.materials[0]
    material.use_nodes = True
    shader = material.node_tree.nodes.get("Principled BSDF")
    shader.inputs['Emission Color'].default_value = (*rgb, 1)
    shader.inputs['Emission Strength'].default_value = 1.8


begin()
for side in [-1, 1]:
    x = side * .91
    block((x, 0, .1), (.5, .76, .33), slate)
    block((x, 0, .345), (.34, .6, .25), ashlar[3])
    block((x, -.309, .328), (.135, .035, .135), ochre, angle=pi/4)
    block((side*1.17, 0, .69), (.205, .71, .31), slate)
    block((side*1.17, 0, .845), (.24, .74, .065), lip)
block((0, 0, .526), (2.53, .78, .193), lip, .065)
block((0, .315, .79), (2.28, .17, .46), slate)
block((0, .309, 1.04), (2.36, .213, .089), lip)
block((0, .218, .805), (2.107, .026, .256), patina)
for side in [-1, 1]:
    for j in range(3):
        beam((side*(j*.16+.055), .19, .75), (side*(j*.16+.32), .19, .89), .039, .048, ochre)
finish("PilgrimSeat")

begin()
for z, w, h, c in [(-.08,.38,.22,slate),(.14,.28,.48,ashlar[2]),(.62,.36,.1,lip),
                   (.72,.275,.08,patina),(.8,.21,.39,'ffcc74'),(1.19,.325,.075,ochre),
                   (1.265,.28,.08,patina)]:
    obj = loft((0,0,z),[(0,w,w),(h,w,w)],c,8)
    if c=='ffcc74':
        glow(obj,(1.,.452,.092))
for j in range(8):
    a=pi*(j+.5)/4
    box((.21*cos(a),.21*sin(a),.99),(.03,.03,.44),ink)
loft((0,0,1.34),[(0,.31,.31),(.16,.075,.075),(.24,.041,.041)],patina)
finish("CourtLamp")

begin()
# Recessed reliquary, fluted piers and a segmented stone archivolt.
for side in [-1, 1]:
    x=side*1.62
    for z,w,h,c in [(-.17,.64,.41,slate),(.24,.56,.14,lip),(.38,.47,.21,slate),
                    (.59,.39,1.88,'908893'),(2.47,.47,.17,patina),(2.64,.55,.13,ochre),
                    (2.77,.62,.18,lip)]:
        loft((x,0,z),[(0,w,w),(h,w,w)],c,10)
    for j in range(10):
        a=j*pi/5
        loft((x+.374*cos(a),.374*sin(a),.62),[(0,.046,.046),(1.8,.043,.043)],lip,6)
    for j in range(3):
        block((x,.03,.7+.79*j),(.83,.82,.055),ochre)
    # Carved scroll racks stand behind the open folio.
    for j in range(4):
        block((side*.81,.095,.18+j*.46),(.77,.48,.452),ashlar[j])
    block((side*.81,.085,1.814),(.88,.61,.105),lip)
    block((side*.81,-.163,1.2),(.56,.07,.87),ink)
    for j in range(3):
        for k in range(2):
            scroll=loft((side*.81+(k-.5)*.24,-.24,.95+j*.247),[(0,.105,.105),(.22,.105,.105)],'d8b27e',10)
            scroll.rotation_euler.x=-pi/2
            seal=loft((side*.81+(k-.5)*.24,-.26,.95+j*.247),[(0,.047,.047),(.04,.047,.047)],'904335',8)
            seal.rotation_euler.x=-pi/2
    for j in range(6):
        beam((side*(.14+j*.098),-.16,2.4+j*.055),(side*(.55+j*.12),-.155,2.7+j*.184),.133,.141,patina)
        beam((side*(.14+j*.098),-.235,2.4+j*.055),(side*(.55+j*.12),-.235,2.7+j*.184),.028,.028,ochre)
block((0,.14,1.27),(.98,.41,2.59),slate)
block((0,.14,2.54),(.78,.46,1.42),patina)
for j in range(15):
    a=(j+.5)*pi/15
    for r,w,h,c in [(1.62,.345,.55,random.choice(ashlar)),(1.302,.269,.085,ochre),(1.944,.395,.126,lip)]:
        block((r*cos(a),0,2.94+r*sin(a)),(w,.68,h),c,angle=pi/2-a)
for z in [3.38,4.52]:
    box((0,0,z),(.078,.08,.91),ochre)
for size,depth,c in [(.86,.06,slate),(.69,-.035,ochre),(.57,-.109,patina),(.34,-.185,'72ede1')]:
    obj=block((0,depth,3.8),(size,.18,size),c,angle=pi/4)
    if c=='72ede1':
        glow(obj,(.07,.82,.76))
finish("ArchiveArch")
