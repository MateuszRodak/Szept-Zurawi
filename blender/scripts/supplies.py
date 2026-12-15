def supplies(i):
    cream='ffedbf';crust='b75525';dark='662936';leaf='519741'
    if i==17:
        # Folded linen case, two rolled dressings and a sprig of yarrow.
        cut([(-.54,.1),(-.58,.65),(-.45,.8),(.46,.8),(.58,.65),(.53,.1)],hide,0,.24)
        cut([(-.56,.72),(.56,.72),(.47,.37),(0,.22),(-.5,.37)],jade,-.25)
        for x in [-.37,.37]:
            band(x,.86,.17,.17,.46,cream,-.01,a=.05)
            for z in [.74,.86,.98]:band(x,z,.176,.176,.022,'d0ad85',-.01)
            loop(x,.55,.084,gold,-.33,.025)
        for x in [-.064,.064]:band(x,.48,.054,.054,.46,white,-.36,a=.65 if x<0 else -.65)
        jewel(0,.27,-.36,red,.066)
        o=band(-.25,.17,.186,.186,.52,cream,-.48);o.rotation_euler.y=math.pi/2
        for x in [-.43,-.31,-.17,-.05]:band(x,.17,.192,.192,.018,'d9bb8d',-.48,a=math.pi/2)
    elif i==18:
        gem(0,.36,.66,.37,'ce712a',d=.42)
        for j in [-1,0,1]:
            gem(j*.285,.544-.038*abs(j),.073,.176,cream,-.255+.03*abs(j),.063,.52)
        for j in range(13):gem(.49*math.sin(j*4),.28+j%3*.045,.025,.014,cream,-.416+.1*abs(math.sin(j*4)))
    elif i in [21,30]:
        band(.36,.63,.089,.092,.61,cream,a=.82)
        for x in [.51,.65]:gem(x,.85,.115,.1,cream)
        gem(-.06,.38,.55,.353,'ae3640' if i==21 else crust,d=.3,a=.54)
        gem(-.24,.317,.308,.249,'fbb69d' if i==21 else 'ec9946',-.223,.11,.5)
        if i==21:gem(-.245,.32,.239,.181,'be3843',-.292,.062,.5)
        else:
            for j in range(3):gem(-.38+.137*j,.32+.045*j,.024,.15,dark,-.326,.025,-.53)
    elif i==28:
        for x in [-.13,.13]:gem(x,.42,.367,.413,'d83928',d=.383,a=x)
        band(.035,.87,.036,.027,.37,hide,a=.24)
        gem(-.18,.92,.238,.092,leaf,a=.45)
        gem(-.245,.59,.049,.097,cream,-.362,.02,.28)
    elif i==29:
        for j in range(4):
            x=(j-1.5)*.177
            band(x,.5,.122,.095,.85+.12*math.sin(j),dark if j%2 else crust,a=x*.45,n=7)
            band(x,.48,.014,.028,.75,'ec9946',-.103,a=x*.45)
        for z in [.34,.41]:band(0,z,.418,.42,.04,cream,depth=.46)
    elif i==31:
        band(0,.34,.31,.619,.49,hide)
        for z,r in [(.15,.359),(.55,.617)]:band(0,z,r,r,.055,gold)
        band(0,.59,.593,.593,.032,'b45120')
        for j in range(14):
            a=j*2.39;r=.12+.34*(j%3)/2
            gem(math.sin(a)*r,.63,.091,.068,[leaf,cream,crust][j%3],math.cos(a)*r)
        band(.45,.831,.036,.067,.78,hide,a=.43)
    elif i==32:
        cut([(-.53,0),(-.67,.45),(-.42,.78),(.42,.78),(.67,.45),(.53,0)],jade,0,.29)
        gem(-.2,.73,.4,.263,'ce712a')
        gem(.31,.77,.226,.237,red)
        for k in [-1,1]:band(0,.39,.038,.038,1.22,cream,-.33,a=k*1.23)
        jewel(0,.38,-.389,gold,.09)
    elif i==33:
        for j in range(3):
            x=j*.289
            cut([(x,.86),(x+.19,.84),(x+.246,.45),(x+.017,.04),(x+.075,.48)],'dfc392')
            gem(x+.092,.856,.123,.085,dark)
    elif i==34:
        band(0,.44,.105,.092,.88,cream,a=.69)
        for d in [-1,1]:
            for k in [-1,1]:gem(.27*d+k*.078,.44+.329*d-k*.044,.119,.133,cream)
    elif i in [35,36]:
        for j in range(3):
            x=j*.228
            cut([(x,.1),(x+.24,.03),(x+.28,.62),(x+.158,.54),(x+.03,.8+.11*math.sin(j))],iron if i==35 else '995136',j*.071)
            gem(x+.12,.25,.043,.043,gold,j*.071-.068)
        if i==36:band(.34,.3,.052,.044,1.,ink,-.17,a=1.43)
    elif i==37:
        for j in range(3):band(-.19,.05+j*.112,.38,.38,.1,gold)
        loop(.26,.41,.321,gold,-.19,.054)
        o=band(.26,.41,.31,.31,.083,'bb793a',-.19);o.rotation_euler.x=math.pi/2
        for k in [-1,1]:gem(.26+.102*k,.43,.06,.182,cream,-.25,.025,.89*k)
    elif i==38:
        for j in range(3):
            x=(j-1)*.15
            band(x,.45,.018,.014,.9,leaf,a=x*2)
            gem(x*1.55,.59,.093,.233,'75b753',-.065,a=x*3)
            for k in range(6):gem(2*x+math.cos(k)*.088,.9+math.sin(k)*.067,.07,.07,cream)
            gem(2*x,.9,.047,.05,gold,-.073)
        band(0,.24,.167,.171,.09,red)
