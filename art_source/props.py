"""Street furniture and shop fittings. Executed by night.py in its modelling context."""
R.seed(801)
zone=collection('06  •  Late shift')
bounds=[]
def solid(x,z,w,d,height=4):
    bounds.append([round(i,3) for i in [x,z,w,d,height]])
def slab(x,z,w,d,c):
    box(x,-.034,z,w,.038,d,c)
def wire(points,size,col):
    for a,bp in zip(points,points[1:]):
        pipe(a,bp,size,col,5)
def crate(x,y,z,c):
    for i in [-1,1]:
        for j in [-1,1]:box(x+i*.307,y+.13,z+j*.22,.043,.26,.043,c)
        for k in range(3):
            box(x,y+.039+k*.088,z+i*.235,.65,.062,.025,c)
            box(x+i*.318,y+.039+k*.088,z,.022,.062,.45,c)
    box(x,y+.027,z,.63,.055,.461,c)
def fruit(x,y,z,kind):
    crate(x,y,z,'a77a4a')
    for i in range(5):
        for j in range(4):
            px=x+(i-2)*.116+r(-.008,.008);pz=z+(j-1.5)*.103
            py=y+.203+r(-.022,.028)
            paint=pick([['ce3020','9c3025','ee5634'],['75a52f','a3b746','81b03a'],['e78224','f6b23d','d47424']][kind])
            post(px,pz,py-.059,py+.012,.033,paint,6,.059)
            post(px,pz,py+.012,py+.055,.059,paint,6,.029)
            post(px,pz,py+.051,py+.077,.006,'503e26',4)
    for k in [-1,1]:
        box(x,y+.17,z+k*.26,.194,.108,.022,cream)
        for i in range(5):box(x-.063+i*.03,y+.17,z+k*.274,.017,.05 if i%2 else .029,.009,iron)
def stand(x,z,sign):
    solid(x,z,2.13,1.02,1.28)
    box(x,.35,z,2.1,.71,.99,'654332')
    for i in range(14):box(x-.968+i*.148,.4,z+sign*.502,.134,.62,.034,pick(['986143','754636','8e6146']))
    for i in range(3):
        for j in range(2):
            a=x-.68+i*.68;d=z+sign*(.25-.51*j)
            box(a,.71+j*.114,d,.675,.046+j*.227,.511,'946642')
            fruit(a,.735+j*.228,d,(i+j)%3)
    for i in [-1,1]:post(x+i*1.014,z-sign*.43,.5,1.95,.028,iron)
    for i in range(13):
        a=x-.998+i*.166
        color='ba4129' if i%2 else 'dec696'
        box(a,1.94,z,.165,.053,1.16,color)
        box(a,1.86,z+sign*.566,.165,.158,.036,color)
    box(x,1.902,z,1.34,.033,.072,'!ffc785')
start('Fruit stand • oranges and orchard apples')
stand(-2.87,3.22,-1)
end()
start('Produce • crates under the window')
stand(-5.36,5.02,1)
end()
start('Bakery • wicker bread trays')
solid(4.69,-2.16,.85,2.87,1.86)
box(4.69,.404,-2.16,.78,.81,2.79,'6e4532')
for s in [-1,1]:
    box(4.69,1.07,-2.16+s*1.36,.79,.68,.069,'b8794a')
for i in range(4):
    z=-3.14+i*.656
    for j in range(2):
        x=4.48+.384*j;y=.84+j*.295
        box(x,y-.05,z,.39,.09+j*.57,.645,'a16843')
        for s in [-1,1]:box(x,y+.054,z+s*.302,.4,.14,.026,'dfaa67')
        for k in range(3):
            xx=x+(k-1)*.112
            pipe((xx,y+.075,z-.243),(xx,y+.075,z+.243),.065,pick(['c1803d','e29a53','e5b279']),7)
            for q in range(4):box(xx,y+.14,z-.176+q*.117,.076,.007,.018,'f3d09a',-.43)
    box(4.26,.838,z,.027,.093,.198,cream)
box(5.012,1.42,-2.16,.051,.77,2.74,'553731')
box(4.82,1.84,-2.16,.48,.089,2.87,'824432')
box(4.619,1.778,-2.16,.052,.043,2.59,gold)
end()
start('Counter • impulse shelf and stack of baskets')
for j in range(3):
    x=2.24+j*.989
    for level in range(2):
        y=.263+.326*level
        box(x,y,2.032,.93,.055,.211,'834a30')
        box(x,y+.044,2.147,.937,.079,.024,'c2ab81')
        for i in range(9):
            c=pick(['367580','da7838','9f2e21','768641','502b2b'])
            xx=x-.404+.101*i
            box(xx,y+.158,2.058,.09,.247,.097,c)
            box(xx,y+.172,2.111,.068,.071,.011,cream)
            box(xx,y+.265,2.109,.09,.015,.013,'ce9d55')
for x in [-1.23,-1.85]:
    solid(x,2.48,.53,.44,.85)
    for j in range(8):
        y=.155+.082*j
        box(x,y,2.48,.476,.164,.348,'7a2825')
        box(x,y+.073,2.48,.529,.042,.402,'db5032')
        for i in range(8):box(x-.196+.056*i,y+.008,2.301,.026,.067,.017,dark)
    box(x,.815,2.48,.454,.022,.328,'381d1c')
    for s in [-1,1]:box(x,.838,2.48+s*.125,.48,.024,.037,iron)
end()
start('Ceiling • hanging price boards and cable trays')
for x in [-1.7,1.2]:
    for s in [-1,1]:post(x+s*.43,-1.61,2.77,3.6,.012,iron,5)
    box(x,2.58,-1.61,1.04,.401,.068,'305451')
    for s in [-1,1]:
        for i in range(3):box(x-.16,2.66-i*.078,-1.61+s*.043,.5-.082*i,.034,.018,cream)
        pipe((x+.274,2.58,-1.68),(x+.274,2.58,-1.54),.137,'ecae52',8)
for i in range(3):
    x=-.77+i*.09
    pipe((x,3.28,-5.84),(x,3.28,3.78),.025,'4b4441')
for j in range(15):box(-.68,3.242,3.5-j*.64,.376,.032,.036,iron)
end()
zone=collection('07  •  Forecourt')
def cart(x,z):
    for s in [-1,1]:
        for t in [-1,1]:
            a=x+s*.251;d=z+t*.343
            pipe((a-.035,.067,d),(a+.035,.067,d),.076,dark,8)
            box(a,.144,d,.034,.167,.044,'746c61')
        wire([(x+s*.248,.222,z-.46),(x+s*.248,.222,z+.36),(x+s*.248,.994,z+.493)],.021,'9c9b8e')
        for i in range(9):box(x+s*.245,.675,z-.4+i*.1,.015,.404,.013,'9b9b89')
        for i in range(5):
            box(x+s*.245,.49+.097*i,z,.014,.017,.87,'adb2a5')
            box(x,.49+.097*i,z+s*.426,.512,.017,.014,'adb2a5')
    for i in range(7):
        box(x-.23+i*.077,.69,z-.428,.011,.401,.016,'929b98')
        box(x-.23+i*.077,.479,z,.013,.012,.88,'8f9394')
    box(x,.989,z+.501,.582,.062,.064,'d63e24')
start('Shopping carts • return bay')
for x in [-9.7,-8.92,-8.14]:
    for j in range(3):cart(x,4.27+j*.624)
solid(-8.92,4.96,2.56,2.88)
for x in [-10.2,-7.64]:
    for z in [3.65,6.13]:post(x,z,-.05,2.39,.049,iron)
    for y in [.31,.96,2.2]:box(x,y,4.9,.073,.075,2.59,'9b9691')
box(-8.92,2.38,4.9,2.79,.154,2.88,'365954')
box(-8.92,2.28,6.31,2.77,.165,.073,'b4462c')
box(-8.92,2.28,5.83,1.98,.034,.078,ice)
end()
start('Loose trolley • empty parking space')
cart(4.17,8.52);solid(4.17,8.52,.53,.99,1.)
end()
def car(x,z,color):
    solid(x,z,1.94,4.12,1.54)
    box(x,.592,z,1.88,.644,4.06,color)
    box(x,1.16,z-.15,1.74,.61,2.48,'13202a')
    box(x,1.49,z-.15,1.77,.098,2.52,color)
    for s in [-1,1]:
        for dz in [-1.31,-.13,1.026]:box(x+s*.862,1.183,z+dz,.088,.606,.106,color)
        box(x+s*.959,.774,z,.043,.063,3.93,iron)
        box(x+s*.963,1.012,z+.89,.293,.123,.16,color)
        for t in [-1,1]:
            d=z+t*1.36
            pipe((x+s*.79,.331,d),(x+s*.99,.331,d),.361,'10161a',12)
            pipe((x+s*.99,.331,d),(x+s*1.014,.331,d),.218,'807f74',10)
            box(x,.384,z+s*2.035,1.99,.179,.124,iron)
            box(x+t*.662,.682,z+s*2.043,.487,.208,.073,'d6c499' if s>0 else 'ae271c')
            box(x,.543,z+s*2.094,.521,.137,.018,cream)
    for i in range(6):box(x,.606+i*.041,z+2.039,.742,.018,.024,dark)
    for s in [-1,1]:pipe((x+s*.035,1.04,z+1.108),(x+s*.57,1.137,z+1.108),.012,iron)
start('Night shift • parked cars')
for x,z,col in [(-6.73,9.52,'305a59'),(11.12,9.41,'8b774f'),(24.68,9.12,'824030'),(9.86,25.72,'747065'),(16.87,25.54,'474b59')]:car(x,z,col)
end()
start('Fuel island • canopy and old pumps')
slab(19,5.41,12.35,15.2,'414146')
for x in [15.34,21.88]:
    solid(x,5.5,1.34,6.22)
    box(x,.054,5.5,1.4,.203,6.21,'a09887')
    box(x,2.15,5.5,.51,4.26,.51,'b9ae89')
    for i in range(3):box(x,.4+i*.22,5.5,.534,.105,.534,'bb3f22')
    for z in [3.81,7.19]:
        box(x,.699,z,.876,1.13,.651,'ae3929')
        box(x,1.486,z,.973,.711,.742,'d4cbb2')
        box(x,1.919,z,.983,.16,.755,'a73323')
        for s in [-1,1]:
            box(x,1.54,z+s*.379,.82,.343,.037,dark)
            for i in range(5):box(x-.22+i*.11,1.568,z+s*.4,.057,.105,.012,ice)
            wire([(x+.489*s,1.59,z),(x+.763*s,1.41,z),(x+.83*s,.47,z),(x+.71*s,.32,z),(x+.59*s,.47,z),(x+.571*s,1.14,z)],.034,dark)
            box(x+.562*s,1.207,z,.105,.27,.112,'3a6452')
    for z in [2.83,8.17]:post(x,z,.1,.79,.066,'df9328')
box(18.61,4.31,5.5,10.64,.52,8.73,'b43927')
for y in [4.1,4.46]:box(18.61,y,5.5,10.72,.058,8.81,gold)
for x in [14.3,17.1,20.07,22.86]:
    for z in [2.81,7.91]:box(x,4.026,z,1.76,.062,.57,ice)
for z in [2,4,6,8]:box(18.61,4.618,z,10.5,.086,.055,iron)
end()
zone=collection('08  •  Highway')
start('Roadside rooms • gallery and railings')
solid(13.45,29.52,20.8,2.88)
box(13.45,2.83,29.6,20.72,5.78,2.8,'83513d')
for j in range(2):
    y=j*2.85
    box(13.45,y+.021,27.67,21.21,.154,1.42,'8e8272')
    for i in range(6):
        x=4.94+i*3.4
        box(x-.948,y+1.179,28.156,1.01,2.31,.124,'284846')
        box(x-.656,y+1.139,28.07,.121,.071,.075,'efcb72')
        box(x+.515,y+1.539,28.105,1.52,1.16,.145,iron)
        for k in range(5):box(x-.046+k*.28,y+1.539,28.02,.246,.996,.03,pick(['!996041','!ce874c']) if (i+j)%3==0 else '24343e')
        for s in [-1,1]:box(x+.515,y+1.539+s*.569,27.991,1.63,.042,.163,cream)
        post(x-1.602,27.14,y,y+2.94,.054,'aba482')
        box(x-.945,y+2.41,28.04,.42,.099,.211,gold)
        if j:
            box(x,3.83,27.096,3.4,.046,.054,cream)
            for k in range(11):box(x-1.58+.31*k,3.37,27.096,.025,.92,.026,iron)
box(13.45,5.86,29,21.53,.39,4.52,'384645')
box(13.45,5.886,26.688,21.53,.081,.055,'!fd5e34')
end()
start('Motel • neon letters')
glyphs=['10001 11011 10101 10001 10001','01110 10001 10001 10001 01110','11111 00100 00100 00100 00100','11111 10000 11110 10000 11111','10000 10000 10000 10000 11111']
solid(2.26,24.84,.47,.47)
post(2.26,24.84,-.09,8,.183,iron)
box(2.26,5.7,24.84,1.416,5.44,.333,'18464a')
for s in [-1,1]:
    box(2.26+s*.659,5.7,24.84,.035,5.39,.37,ice)
    for i,g in enumerate(glyphs):
        for j,row in enumerate(g.split()):
            for k,bp in enumerate(row):
                if bp=='1':box(2.26+s*(k-2)*.178,8.118-i*1.03-j*.18,24.84+s*.182,.169,.17,.047,'!ff5b3e' if i!=3 else '8e4734')
end()
start('Freight • intermodal containers')
for x,z,n in [(-20,-14,2),(-17,-14,1),(-23,-7,1),(-20,-6,1),(25,-11,2),(25,-3,1),(-12,-19,1)]:
    solid(x,z,2.57,6.42)
    for i in range(n):
        y=i*2.57;col=pick(['7b3b32','40665e','9e6535','424d5d'])
        box(x,y+1.25,z,2.461,2.51,6.301,col)
        for s in [-1,1]:
            for j in range(24):box(x+s*1.241,y+1.25,z-2.95+j*.254,.105,2.398,.091,col)
            for h in [.066,2.46]:box(x+s*1.29,y+h,z,.077,.126,6.42,iron)
            for k in range(4):box(x-.914+.601*k,y+1.25,z+s*3.176,.062,2.51,.06,'918c76')
            box(x+.607,y+1.8,z+s*3.179,.413,.303,.025,cream)
            for k in range(4):box(x+.607,y+1.71+k*.052,z+s*3.202,.258,.019,.016,iron)
end()
start('Yard • drums and stacked logs')
for x,z in [(-13,-7),(-8,-15),(18.5,-17.5),(28,10),(-23,9),(-10,1)]:
    solid(x,z,2.5,1.73,1.02)
    for i in range(3):
        for j in range(2):
            a=x-.77+.77*i;d=z-.403+.809*j
            post(a,d,-.08,.96,.35,pick(['975035','315254','64423a']),10)
            for h in [.069,.33,.74,.962]:post(a,d,h,h+.033,.365,iron,10)
            post(a+.17,d,.95,1.02,.058,'bcb08e')
for x,z in [(-23,-20),(-15,6),(4,-18),(23,-20)]:
    solid(x,z,5.7,2.47,1.36)
    for j in range(3):
        for i in range(5-j):
            d=z+(i-2+j*.5)*.49;y=.197+j*.431
            w=r(2.35,2.83)
            pipe((x-w,y,d),(x+w,y,d),.254,'504030')
            for s in [-1,1]:pipe((x+w*s,y,d),(x+(w+.01)*s,y,d),.206,'bd915a')
end()
start('Roadwork • barriers and cones')
for x,z in [(-21,13),(-17,11),(27,13),(20,-.5),(-12,-11),(-4,-16),(18,-4)]:
    solid(x,z,2.37,.37,1.36)
    for s in [-1,1]:
        box(x+s*.87,.065,z,.31,.152,.607,iron)
        box(x+s*.87,.64,z,.078,1.17,.085,'b2a794')
        post(x+s*.87,z,1.22,1.364,.086,gold)
        for k in range(9):box(x-1.06+k*.263,.861+s*.186,z,.259,.221,.092,cream if k%2 else rust)
    for k in range(3):
        a=x+1.466+k*.58;d=z+.25*k
        box(a,.009,d,.355,.053,.355,iron)
        post(a,d,.03,.521,.151,'d46420',7,.034)
        post(a,d,.25,.334,.106,cream,7,.084)
end()
zone=collection('09  •  Woodland')
def pine(x,z,h):
    solid(x,z,.37,.37)
    post(x,z,-.11,h*.79,.213,'403027',7,.087)
    for k in range(5):
        y=h*(.25+.131*k);w=h*(.208-.024*k)
        post(x,z,y,y+h*.32,w,pick(['173530','233a36','253f3b']),8,.043)
        for a in range(6):
            t=a*tau/6+k
            face([(x+cos(t-.55)*w,y,z+sin(t-.55)*w),(x+cos(t)*w*1.17,y-.48,z+sin(t)*w*1.17),(x,y+.225*h,z)],'1b312d')
for j,(x,z) in enumerate([(-25,1),(-16,1),(-26,-13),(1,-21),(25,-16),(27,5),(-6,28),(-24,27),(27,27),(-7,-21)]):
    start('Pine grove '+str(j+1))
    for k in range(5):
        a=k*tau/5
        pine(x+cos(a)*r(1.37,2.81),z+sin(a)*r(1.13,2.57),r(4.3,9))
    for k in range(38):
        a=x+r(-3.33,3.33);d=z+r(-3.19,3.19);w=r(.27,.96)
        post(a,d,-.071,r(.09,.47),w,pick(['343f36','424d36','263f31','514c3c']),6,w*.34)
    end()
for sector in range(4):
    start('Leaf litter '+str(sector))
    for j in range(400):
        x,z=r(-29,29),r(-23,31)
        if (x>0)+2*(z>0)!=sector or -9.1<z<4.2 and -4.5<x<7:continue
        if abs(x)<10 and 6<z<13:y=-.047
        elif 14<z<23:y=-.038
        else:y=-.027
        for k in range(6):
            a=x+r(-.63,.63);d=z+r(-.6,.6)
            face([(a,y,d),(a+.031,y+.021,d+.099),(a+.105,y,d+.02)],pick(['a47136','735443','796649','8b7a56']))
    end()
zone=collection('06  •  Daily essentials')
start('Entry • runner and threshold')
box(0,.006,3.319,1.791,.012,1.017,'472a25')
for k in range(15):box(0,.015,2.881+.063*k,1.676,.005,.033,'1b2425')
for a in [-1,1]:box(a*.777,.019,3.323,.029,.006,.914,'b08045')
end()
start('Coffee • thermal jug and paper cups')
post(5.031,1.77,1.053,1.38,.096,'4a3b36')
for y in [1.084,1.361]:post(5.031,1.77,y,y+.03,.099,'aaa18b')
wire([(5.12,1.328,1.77),(5.18,1.328,1.77),(5.18,1.122,1.77),(5.12,1.122,1.77)],.016,iron)
for x in [4.127,4.29]:
    post(x,1.835,1.055,1.223,.049,cream,8,.068)
    post(x,1.835,1.109,1.174,.062,'a83b25',8,.067)
    post(x,1.835,1.219,1.243,.071,iron)
end()
start('Yard • work lights')
for x,z in [(-18,-10),(-13,10),(21.7,-6),(-2,-15)]:
    solid(x,z,.26,.26)
    post(x,z,-.08,4.74,.092,'6e4c40')
    box(x,4.7,z,.98,.15,.61,iron)
    box(x,4.61,z,.78,.045,.51,gold)
    for i in range(3):post(x,z,.43+.23*i,.53+.23*i,.098,cream)
end()
start('Motel • parking stripes')
for k in range(9):box(3.43+2.52*k,-.029,25.24,.082,.017,3.25,'a89160')
for x in [13.52,18.79,23.92]:
    for k in range(8):box(x,-.009,1.62+k*1.14,.083,.01,.77,'bc9e5d')
end()
for i,(x,z,w,d,_) in enumerate(bounds):
    for u,v,dx,dz,_ in bounds[:i]:
        if abs(x-u)<(w+dx)/2 and abs(z-v)<(d+dz)/2:
            raise ValueError(f'Overlapping scenery at {x},{z} and {u},{v}')
Path('world/fixtures.gd').write_text('# Generated by art_source/props.py. Rectangles in world metres.\nextends RefCounted\nconst RECTS = [\n'+''.join('    '+str(q)+',\n' for q in bounds)+']\n')
