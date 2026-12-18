# Valley workshop. Dimensions in metres, grip at local origin, tool edge +X.
def riches(i):
    bark='713f2c';pine='d69253';ash='edbb78';steel='a4bfd0';coal='303042';leaf='438440'
    ore=['dd7242',coal,'979eb2','adf4f1']
    def timber(p,q,r,c,end=None):
        d=Vector(q)-Vector(p);v=(Vector(q)+Vector(p))*.5
        o=band(v.x,v.z,r,end or r,d.length,c,v.y,n=9)
        o.rotation_euler=d.to_track_quat('Z','Y').to_euler()
        return o
    def stone(x,y,z,w,h,c,seed):
        o=gem(x,z,w,h,c,y,w*.82)
        rng=random.Random(seed)
        for v in o.data.vertices:
            v.co*=rng.uniform(.86,1.14)
            v.co.z=max(-.7,v.co.z)
        return o
    def layer(name):
        parts=[o for o in s.objects if o.name not in ('Bedrock','Remains')]
        b.ops.object.select_all(action='DESELECT')
        for o in parts:o.select_set(True)
        b.context.view_layer.objects.active=parts[0]
        b.ops.object.join()
        b.ops.object.transform_apply(location=True,rotation=True,scale=True)
        b.context.object.name=name
    if 72<=i<=75:
        k=i-72
        rng=random.Random(i)
        colors=[('ba5631','ed9551','40a290'),('181826','333749','50596a'),('9b4737','bd7143','746975'),('9fcdd8','d3fbfa','748eaf')][k]
        # Irregular bedding and a receding crown, with a flatter exposed seam.
        for j in range(6):
            h=j*.71+.19
            tilt=rng.uniform(-.22,.22)
            outline=[(-1.19,h-.56),(-.28,h-.45),(.49,h-.58),(1.19,h-.47),(1.14,h+.56),(.19,h+.50),(-1.18,h+.62)]
            o=cut(outline,rng.choice(['585766','494856','625965','50525c']),1,1)
            for v in o.data.vertices:
                v.co.z+=tilt*v.co.x
                if v.co.y<1:
                    v.co.y+=rng.uniform(-.12,.01) if j in (1,2) else rng.uniform(-.31,.10)+max(0,v.co.z-2.2)*.48
                    if v.co.z>3:v.co.z+=rng.uniform(-.33,.25)
            mod=o.modifiers.new('Weathering','BEVEL');mod.width=.14;mod.segments=1
            b.ops.object.modifier_apply(modifier=mod.name)
        for side in (-1,1):
            for j in range(4):
                o=stone(side*rng.uniform(.85,1.08),.18,j*.93+.27,.42,.71,rng.choice(['514e59','646171','444753']),k*8+j)
                o.rotation_euler.y=side*rng.uniform(-.24,.42)
        paths=[[(-.95,.68),(-.53,1.08),(-.24,1.01),(.12,1.28),(.42,1.23),(.86,1.68)],
               [(-.24,1.01),(-.14,.73),(.32,.54)],[(.12,1.28),(-.14,1.63),(-.11,1.9)]]
        paths=[[(x*(-1 if k%2 else 1),z+.11*math.sin(5*x+k)) for x,z in path] for path in paths]
        for path in paths:
            for (x,z),(u,v) in zip(path,path[1:]):
                timber((x,-.078,z),(u,-.078,v),.115,'242231',.074)
        layer('Bedrock')
        # Stepped fan lobes rooted inside the original bedding plane.
        for cx,cz,width in [(-.54,.87,.39),(.01,1.15,.58),(.56,1.52,.38),(-.19,1.69,.24)]:
            if k%2: cx=-cx
            for tier in range([3,4,3,2][k]):
                w=width*(1-.15*tier)*rng.uniform(.86,1.14)
                z=cz+tier*.105
                depth=w*[.94,.83,.76,1.02][k]
                n=[12,7,9,10][k]
                ring=[]
                for j in range(n):
                    a=math.tau*j/n
                    ring.append((w*math.cos(a)*rng.uniform(.84,1.16),depth*math.sin(a)*rng.uniform(.8,1.14)))
                vs=[];fs=[]
                for h,r in [(-.115,.58),(-.015,1),(.058,.94),(.105,.66)]:
                    for x,y in ring: vs.append((cx+r*x,-.025+r*y,z+h+.19*x+rng.uniform(-.022,.022)))
                for t in range(3):
                    for j in range(n):
                        a=t*n+j;u=t*n+(j+1)%n
                        fs.append((a,u,u+n,a+n))
                fs.extend([tuple(reversed(range(n))),tuple(range(3*n,4*n))])
                mesh=b.data.meshes.new('Cleavage')
                mesh.from_pydata(vs,[],fs)
                o=b.data.objects.new('Shelf',mesh);s.collection.objects.link(o)
                for c in colors:paint(o,c)
                for f in mesh.polygons:
                    f.material_index=rng.choice([0,0,1,2]) if f.index>=n else 2
                for j in range(5):
                    a=math.pi*(.17+.16*j)
                    x=.68*w*math.cos(a)
                    y=-.76*depth*math.sin(a)
                    band(cx+x,z+.082+.19*x,.09,.036,rng.uniform(.15,.43) if k==3 else .135,rng.choice(colors),y,.88,rng.uniform(-.6,.6),5+k)
        layer('Vein')
        return
    if i in (76,77):
        rng=random.Random(i)
        r=.19 if i==76 else .255
        for j in range(19):
            x=rng.uniform(-1,1);y=rng.uniform(-.36,.36)
            timber((x,y,.028),(x+.19,y+.056,.04),.028,rng.choice([pine,bark,'594334']),.009)
        layer('Remains')
        for a,p,q in [(r,(-1.23,0,r),(.07,.08,r+.04)),(r*.88,(0,.08,r+.04),(1.17,.02,r*.74))]:
            timber(p,q,a,bark if i==76 else '47312b',a*.8)
            timber(p,q,a*.83,ash,a*.67).scale.z*=1.025
            for j in range(7):
                t=j*.87
                d=Vector((0,math.cos(t),math.sin(t)))
                timber(Vector(p)+d*a*.96,Vector(q)+d*a*.78,.023,rng.choice(['483329','885338','645537']),.015)
        for j in range(5):
            x=j*.39-.83;y=(-1)**j*.39
            timber((x,0,r),(x+.16,y,r+.32),.072,bark,.025)
            timber((x+.1,y*.7,r+.22),(x+.39,y,r+.33),.026,bark,.006)
            gem(x,2*r,.21,.057,'6b8039',.04,.12)
        layer('Deadfall')
        return
    if i in range(40,44):
        k=i-40
        rng=random.Random(67+k)
        for j in range([9,7,5,11][k]):
            a=j*2.39;r=.25
            x,y=r*math.cos(a),r*math.sin(a)
            z=.26
            if k in [0,3]:
                h=rng.uniform(.25,.55) if k else rng.uniform(.16,.33)
                o=band(x,z,.09 if k else .14,.067 if k else .1,h,ore[k] if j%3 else ['ffad68',coal,steel,'62babc'][k],y,a=x*1.65,n=5)
                band(x+math.sin(x*1.65)*h*.5,z+math.cos(x*1.65)*h*.5,.07,.001,.12,white if k else 'fa9651',y,a=x*1.65,n=5)
            else:
                stone(x,y,z,.17 if k==1 else .23,.21 if k==1 else .14,ore[k] if j%2 else ('191d29' if k==1 else '83594b'),j)
                if k==2:band(x,z+.1,.112,.09,.04,steel,y,a=.2,n=6)
    elif i in [44,45]:
        oak=i==45
        for j in range(3):
            y=(j-1)*.27
            z=.19 if j!=2 else .41
            if j==2:y=-.135
            r=.15
            def pos(t):return (t*.41,y+t*.15,z+.035*t)
            timber(pos(-1),pos(1),r,'523229' if oak else '975237')
            for n in range(9):
                a=n*.698
                delta=Vector((0,r*math.sin(a),r*math.cos(a)))
                timber(Vector(pos(-.98))+delta,Vector(pos(.83+.015*n))+delta,.022,bark if n%2 else ('654637' if oak else 'be7642'))
            for side in (-1,1):
                for l in range(5):timber(pos(side),pos(side*(1.008+.006*l)),r*(.94-l*.19),[ash,pine][l%2])
    elif i in [46,47,48]:
        if i==47:
            for j,x in enumerate([-.21,.19,0]):
                h=[.32,.24,.49][j]
                timber((x,-.12+j*.09,0),(x*1.14,0,h),.085,'ebd5ac',.053)
                gem(x*1.14,h,.2,.107,'834325' if j!=1 else 'aa652e',0,.18)
                band(x*1.14,h-.026,.184,.18,.033,ash)
        for j in range(5 if i!=47 else 0):
            a=2.4*j;x=.23*math.sin(a);y=.2*math.cos(a);h=.48+.13*math.cos(a)
            timber((0,0,0),(x,y,h),.015,leaf,.008)
            for n in range(5):
                d=(-1)**n;z=h*(.36+.14*n);u=x*z/h
                gem(u+d*.076,z,.122,.035,['679a39','418342','92bd56'][n%3],y*z/h,.064,-d*.49)
                timber((u,y*z/h,z),(u+d*.157,y*z/h,z+.073),.005,'b2d878')
            for n in range(5):
                if i==48:gem(x+.05*math.cos(n),h+.04*math.sin(n),.052,.056,'4455a3',y-.046*n,.05)
                else:gem(x,h+.018*n,.034-.004*n,.018,'bda3db',y)
    elif i in [49,50,57]:
        c={49:'819851',50:'5d99af',57:'bf632a'}[i]
        gem(0,.29,.45,.184,c,0,.129)
        gem(.02,.225,.369,.115,ash if i!=50 else 'f3b3a5',-.027,.1)
        cut([(-.34,.3),(-.63,.49),(-.586,.31),(-.65,.115)],pine if i!=50 else jade)
        cut([(-.23,.398),(-.11,.59),(.19,.42)],c)
        for n in range(6):
            gem(-.25+n*.076,.34,.017 if i==50 else .025,.019 if i==50 else .074,coal if i!=57 else bark,-.123,.013,.26)
        for d in [-1,1]:
            gem(.322,.323,.044,.044,gold,.091*d)
            gem(.327,.324,.028,.028,ink,.12*d)
        if i==57:
            band(0,.062,.64,.68,.092,hide,depth=.68)
            for x in [-.27,.1,.3]:gem(x,.142,.118,.023,leaf,-.253,.06,.22)
    elif i==51:
        for j in range(3):
            y=.18*j;z=.14+.095*j
            timber((-.45,y,z),(.45,y,z),.139,[hide,bark,pine][j])
            for n in range(4):timber((.45,y,z),(.46+.006*n,y,z),.13-n*.03,ash if n%2 else hide)
            for x in [-.26,.26]:timber((x,y,z),(x+.06,y,z),.15,ink)
    elif i==52:
        for j in [-1,0,1]:
            x=.17*j
            band(x,.51,.066,.049,1.,ash if j else pine)
            for n in range(5):band(x,.14+.048*n,.071,.071,.033,hide)
            band(x,.843,.059,.059,.09,iron)
    elif i==53:
        for j in range(4):
            cut([(-.58,.04+j*.11),(.59,.04+j*.11),(.59,.14+j*.11),(-.58,.14+j*.11)],ash if j%2 else pine,.026*j,.19)
            for n in range(2):gem((-.19 if n else .21),.09+j*.11,.177,.008,bark,-.19+.026*j,.007)
        for x in [-.38,.38]:band(x,.25,.034,.034,.46,ink,-.21)
    elif i in [54,55,56]:
        for j in range(3):
            z=.114 if j<2 else .34;y=.36*j-.18 if j<2 else 0
            cut([(-.51,z-.11),(.51,z-.11),(.415,z+.1),(-.415,z+.1)],['dc7749','8493a3','d2efef'][i-54],y,.168)
            for d in [-1,1]:band(.045*d,z,.018,.018,.109,ink,y-.172,a=d*.77)
    elif i in [58,59]:
        band(0,.219,.31,.52,.368,hide if i==58 else jade)
        band(0,.403,.53,.53,.036,gold)
        band(0,.429,.484,.485,.023,'cc833a' if i==58 else 'fac673')
        for j in range(22):
            x=.083*math.sqrt(j)*math.sin(j*2.4);y=.082*math.sqrt(j)*math.cos(j*2.4)
            gem(x,.463,.075,.05,([white,leaf,bark] if i==58 else ['4856a1','942c59',leaf])[j%3],y)
        timber((.25,0,.42),(.681,.1,.82),.033,pine)
    elif i==60:
        for j in range(6):
            band((j-2.5)*.136,.39,.09,.057,.69,'bd6a39' if j%2 else hide,.03*(j%2),a=(j-2.5)*.056)
        for z in [.21,.27,.54]:band(0,z,.026,.026,.855,ash,-.094,a=math.pi/2)
    elif 61<=i<=70:
        k=(i-61)%5;master=i>=66
        c='4c727e' if master else iron
        h=[.78,.74,.38,.315,1.69][k]
        band(0,(h-.16)/2,.027,.014 if k==4 else .036,h+.16,pine if not master else bark)
        for n in range(8):band(0,-.139+.026*n,.032,.032,.021,hide if not master else jade)
        for z in [-.16,.093,h-.087]:band(0,z,.036,.036,.031,gold if master else ink)
        if k==0:
            cut([(-.28,h-.159),(-.18,h+.034),(0,h+.075),(.19,h+.034),(.326,h-.165),(.133,h-.053),(-.133,h-.045)],c,0,.031)
            cut([(.326,h-.165),(.133,h-.053),(.178,h-.051)],white,-.033,.004)
        if k==1:
            cut([(-.104,h-.046),(-.09,h+.04),(.09,h+.05),(.231,h+.125),(.253,h+.025),(.22,h-.142),(.106,h-.036)],c,0,.048)
            cut([(.21,h+.111),(.231,h+.125),(.253,h+.025),(.22,h-.142),(.196,h-.109),(.218,h+.015)],white,-.051,.004)
        if k==2:
            cut([(-.029,h),(-.041,h+.07),(.02,h+.145),(.146,h+.122),(.084,h+.102),(.041,h+.046),(.029,h)],c,0,.017)
            cut([(.02,h+.145),(.146,h+.122),(.026,h+.123)],white,-.02,.005)
        if k==3:
            cut([(-.031,h),(-.04,h+.232),(.032,h+.346),(.054,h+.159),(.03,h)],c,0,.012)
            cut([(.032,h+.346),(.054,h+.159),(.03,h),(.026,h+.167)],white,-.014,.004)
        if k==4:
            for z in [.38,.85,1.23,1.66]:loop(.03,z,.026,gold,0,.006)
            loop(.075,.16,.086,c,0,.021)
            timber((.034,0,.074),(.15,0,.171),.014,gold)
            timber((.04,0,.19),(.04,0,1.669),.002,white)
        if master:
            for n in range(3):band(0,.136+.029*n,.031,.031,.015,gold)
            jewel(0,h if k!=4 else .155,-.048,jade,.03)
    elif i==71:
        cut([(-.36,.1),(0,.021),(.36,.1),(.48,.78),(.235,.89),(0,.688),(-.235,.89),(-.48,.78)],steel,0,.165)
        for n in range(4):
            for d in [-1,1]:band(d*.183,.205+.12*n,.031,.031,.428,gold if n==3 else ink,-.17,a=1.27*d)
        jewel(0,.54,-.208,jade,.074)
        for d in [-1,1]:gem(d*.43,.81,.207,.142,iron)
    elif i==79:
        for d in [-1,1]:
            timber((d*1.65,0,0),(d*1.49,0,2.78),.2,bark)
            timber((d*1.5,0,1.76),(d*.71,0,2.65),.115,pine)
            for z in [.38,2.42]:band(d*1.57,z,.229,.23,.166,iron)
        timber((-1.94,0,2.77),(1.94,0,2.77),.219,hide)
        for x in [-.55,.55]:
            timber((x,-1,.064),(x,3,.064),.052,steel)
        for j in range(9):timber((-.77,-1+j*.48,.03),(.77,-1+j*.48,.03),.078,bark)
    elif i==80:
        # Both canvas slopes share the same ridge along the Y axis.
        for y in [-.96,.96]:
            timber((0,y,0),(0,y,1.79),.058,bark)
        timber((0,-1.23,1.79),(0,1.23,1.79),.056,pine)
        cut([(-1.04,.04),(1.04,.04),(0,1.84)],'285258',1.04,.018)
        for d in [-1,1]:
            def roof(t,y):
                sag=math.sin(t*math.pi)
                return (d*(1.09*t-.062*sag),y,1.855-1.81*t-.052*sag*(1-y*y))
            verts=[roof(i/6,y) for y in [-1.12,-.57,0,.57,1.12] for i in range(7)]
            faces=[(i,i+1,i+8,i+7) for i in range(28) if i%7!=6]
            mesh=b.data.meshes.new('Canvas')
            mesh.from_pydata(verts,[],faces)
            obj=b.data.objects.new('Canvas',mesh)
            b.context.collection.objects.link(obj)
            paint(obj,'286063')
            obj.modifiers.new('Canvas thickness','SOLIDIFY').thickness=.021
            for y in [-1.12,1.12]:
                for j in range(6):
                    timber(roof(j/6,y),roof((j+1)/6,y),.027,ash)
                timber((d*1.14,y,0),(d*1.14,y,.23),.034,bark)
                timber(roof(.76,y),(d*1.14,y,.14),.014,ash)
            timber(roof(1,-1.12),roof(1,1.12),.036,hide)
            cut([(0,1.83),(d*1.04,.055),(d*.71,.055),(d*.55,.56)],'347372',-1.06,.018)
            timber((d*.54,-1.09,.56),(d*.83,-1.09,.52),.035,pine)
        timber((0,-1.14,1.86),(0,1.14,1.86),.033,ash)
        for j in range(5):timber((-.62,-.49+j*.168,.12),(.65,-.49+j*.168,.12),.103,ash)
    elif i==81:
        for d in [-1,1]:
            for y in [-.31,.31]:timber((d*.69,y,0),(d*.69,y,.88),.083,hide)
        for j in range(4):timber((-.89,-.39+j*.25,.86),(.89,-.39+j*.25,.86),.128,pine)
        for j in range(3):timber((-.66,-.16+j*.156,1.022),(.31,-.16+j*.156,1.022),.065,ash)
        band(.61,1.033,.163,.161,.163,iron)
        band(.61,1.16,.208,.208,.1,coal)
    elif i==82:
        for x in [-1.,1.]:
            for j in range(6 if x<0 else 4):
                band(x,.27+j*.499,.46,.39,.49,'777985' if j%2 else '606775',n=8)
                for n in range(4):gem(x+.35*math.sin(n),.46+j*.489,.14,.088,leaf,.29*math.cos(n))
            band(x,.16,.59,.56,.31,'5b5960',n=8)
        timber((-1.46,0,3.04),(.43,0,2.84),.248,'686883')
