extends "res://world/kit.gd"

const IRON = "343536"
const RUST = "784631"
const LINE = "c9ae76"
const POLES = [-25,-9,9,25]
var rng = RandomNumberGenerator.new()
var chimes = []
var alarm_lamp

func cable(a,b,slack):
	var last = a
	for i in range(1,13):
		var next = a.lerp(b,i/12.)-Vector3.UP*sin(i*PI/12.)*slack
		var beam = box(self,(last+next)/2,Vector3(.026,.026,last.distance_to(next)+.016),"171b1b")
		beam.look_at(next)
		last = next

func build(shop):
	rng.seed = 1987
	# Verge, patchwork access road, service tracks and the far tree line.
	var verge = concrete("314038",.89)
	for side in [-1,1]:
		box(self,Vector3(side*25,-.08,-5),Vector3(26,.07,40),verge)
	box(self,Vector3(0,-.08,-19),Vector3(26,.07,12),verge)
	box(self,Vector3(0,-.08,28),Vector3(76,.07,10),verge)
	for z in [15.,23.]:
		box(self,Vector3(0,-.048,z),Vector3(74,.015,.11),LINE)
	for x in range(-35,36,4):
		box(self,Vector3(x,-.047,19),Vector3(2,.015,.155),LINE)
		for z in [15.37,22.63]:
			box(self,Vector3(x,.002,z),Vector3(.137,.11,.08),"!d3aa69")
	for i in 156:
		var s = -1 if i%2 else 1
		var at = Vector3(s*rng.randf_range(31,39),0,rng.randf_range(-32,36)) if i%4<2 else Vector3(rng.randf_range(-33,33),0,s*rng.randf_range(25 if s<0 else 32,38))
		var h = rng.randf_range(.66,1.56)
		drum(self,at+Vector3.UP*2*h,Vector3(.38,4*h,.38),"241f1c")
		for j in 4:
			piece(self,3,at+Vector3.UP*(2.9+j*1.35)*h,Vector3(4.5-j*.73,4.45,4.5-j*.73)*h,"102424" if i%2 else "101a20")
	for i in 420:
		var p = Vector3(rng.randf_range(-29,29),0,rng.randf_range(-23,30))
		if (absf(p.x)<12 and p.z>-13 and p.z<23) or absf(p.z-19)<4: continue
		if p.x>12 and p.x<26 and p.z> -2 and p.z<13: continue
		if p.x>1 and p.x<24 and p.z>23: continue
		for j in 3:
			var grass = piece(self,3,p+Vector3(j*.11,.09,0),Vector3(.19,.29+.3*rng.randf(),.13),"43462a" if j else "28352a")
			grass.rotation.z = rng.randf_range(-.56,.68)
	for side in [-1,1]:
		for i in 2:
			var fence = group(self,Vector3(side*30.42,0,3.54) if i else Vector3(0,0,-24.39 if side<0 else 31.4))
			if i: fence.rotation.y = PI*.5
			for x in range(-30,31,3):
				box(fence,Vector3(x,.72,0),Vector3(.13,1.52,.13),RUST)
				for y in [.42,1.19]:
					box(fence,Vector3(x,y,0),Vector3(3.05,.14,.084),IRON)
			batch(fence)
	for x in POLES:
		shop.block(x,14.,.31,.31)
		drum(self,Vector3(x,3.89,14),Vector3(.27,7.88,.27),"3b2c24")
		for y in [6.8,7.4]:
			box(self,Vector3(x,y,14),Vector3(.12,.13,2.52),IRON)
			for s in [-1,1]:
				drum(self,Vector3(x,y+.16,14+s),Vector3(.115,.26,.115),"605646")
				var index = POLES.find(x)
				if index:
					cable(Vector3(POLES[index-1],y+.23,14+s),Vector3(x,y+.23,14+s),.48+y*.036)
		box(self,Vector3(x,5.5,15),Vector3(.12,.16,2.26),IRON)
		box(self,Vector3(x,5.37,16.18),Vector3(.59,.15,1.02),"!ffd9a1")
		lamp(self,Vector3(x,5.1,16.18),"f5a456",2.,8.)
	vehicle(shop,Vector3(8.15,0,10.15),.13,"81412b",false)
	vehicle(shop,Vector3(-8.1,0,-4),-.32,"88928e",true)
	shelter(shop)
	generator(shop)
	weathering(shop)
	batch(self)

func vehicle(shop,at,yaw,color,van):
	shop.block(at.x,at.z,2.33,4.31)
	var body = group(self,at)
	body.rotation.y = yaw
	box(body,Vector3(0,.63,0),Vector3(1.9,.61,4.14),color)
	box(body,Vector3(0,1.13,.14),Vector3(1.78,.65,2.55),"17222a")
	box(body,Vector3(0,1.51,.14),Vector3(1.89,.12,2.62),color)
	if van:
		box(body,Vector3(0,1.39,1.),Vector3(1.93,1.55,2.1),"a09880")
		for j in 8:
			box(body,Vector3(0,.91+j*.13,1.),Vector3(1.95,.016,2.12),"59574f")
	for side in [-1,1]:
		for i in [-1,0,1]:
			box(body,Vector3(side*.88,1.16,.14+i*1.2),Vector3(.09,.74,.116),color)
		for z in [-1.29,1.29]:
			drum(body,Vector3(side*.91,.32,z),Vector3(.75,.28,.75),"131414").rotation.z = PI/2
			drum(body,Vector3(side*1.057,.32,z),Vector3(.414,.03,.414),"5d554c").rotation.z = PI/2
		box(body,Vector3(side*1.02,1.07,-.92),Vector3(.28,.136,.12),IRON)
		box(body,Vector3(side*.68,.74,-2.09),Vector3(.42,.2,.06),"d8c49b")
		box(body,Vector3(side*.68,.74,2.09),Vector3(.43,.156,.06),"a22519")
		box(body,Vector3(0,.423,side*2.08),Vector3(1.91,.158,.15),IRON)
	for i in 6:
		box(body,Vector3(0,.56+i*.05,-2.085),Vector3(.83,.03,.05),"282524")
	sign_text(body,"NM  03 13",Vector3(0,.43,-2.164),.099,"ddce98",180)
	batch(body)

func shelter(shop):
	var at = Vector3(-16,0,25.1)
	var hut = group(self,at)
	shop.block(-16,26.1,5.42,.12)
	shop.block(-16,25.35,4.,.66)
	for x in [-2.64,2.64]:
		shop.block(-16+x,25.1,.14,2.)
		for z in [-1,1]:
			box(hut,Vector3(x,1.41,z),Vector3(.119,2.91,.119),RUST)
		box(hut,Vector3(x,1.34,0),Vector3(.074,2.41,2),"7588887d")
	box(hut,Vector3(0,1.34,1),Vector3(5.3,2.55,.1),"203939")
	for y in [.58,1.55,2.33]:
		box(hut,Vector3(0,y,.93),Vector3(5.32,.08,.08),RUST)
	for j in 5:
		box(hut,Vector3(0,.49,.11+.13*j),Vector3(4,.063,.104),"815b3a")
	for x in [-1.72,1.72]:
		box(hut,Vector3(x,.234,.34),Vector3(.17,.48,.53),IRON)
	box(hut,Vector3(0,2.82,0),Vector3(5.69,.2,2.75),IRON)
	box(hut,Vector3(0,2.68,-.46),Vector3(2.07,.06,.18),"!bcffff")
	lamp(hut,Vector3(0,2.25,-.34),"85edfa",1.94,5.3)
	sign_text(hut,"N   1 3     /     0 3 : 1 3",Vector3(0,1.93,.84),.284,"e0c89a",180)
	# An abandoned shortwave radio.
	box(hut,Vector3(.9,.734,.32),Vector3(.73,.41,.26),"4e3426")
	box(hut,Vector3(.9,.81,.18),Vector3(.62,.087,.025),"!fc9241")
	for i in 12:
		box(hut,Vector3(.69+i*.038,.669,.18),Vector3(.026,.115,.04),IRON)
	box(hut,Vector3(1.09,1.17,.32),Vector3(.012,.65,.012),"9c9587").rotation.z = -.37
	batch(hut)

func generator(shop):
	shop.block(18,-10,8,7)
	var factory = group(self,Vector3(18,0,-10))
	box(factory,Vector3(0,2.36,0),Vector3(8,4.85,7),concrete("7a766a",.8,2))
	box(factory,Vector3(0,4.8,0),Vector3(8.52,.22,7.51),IRON)
	for i in 23:
		box(factory,Vector3(-.84,.086+i*.155,3.52),Vector3(4.95,.15,.14),"3c464a" if i!=8 else RUST)
	for x in [-3.61,3.61]:
		drum(factory,Vector3(x,2.3,3.61),Vector3(.21,4.6,.21),RUST)
	for j in 9:
		box(factory,Vector3(-3.4+j*.79,4.,3.55),Vector3(.7,.47,.12),"!995835" if j in [2,3,5] else "171d23")
	box(factory,Vector3(2.4,1.16,3.58),Vector3(1.21,2.34,.12),IRON)
	sign_text(factory,"03",Vector3(2.4,1.76,3.68),.44,"b7ae78")
	alarm_lamp = lamp(factory,Vector3(2.42,2.84,4.03),"ff4220",1.3,4.)
	box(factory,Vector3(2.4,2.65,3.67),Vector3(.42,.18,.27),"!ff351e")
	batch(factory)

func weathering(shop):
	# A patched awning, conduits, vents and litter. All static pieces are batched.
	for x in [-3.92,6.6]:
		drum(self,Vector3(x,1.45,4.24),Vector3(.116,2.93,.116),RUST)
		for y in [.29,1.38,2.36]:
			drum(self,Vector3(x,y,4.24),Vector3(.153,.087,.153),IRON)
		for j in 4:
			box(self,Vector3(x,3.88+j*.21,-3.85),Vector3(1.13,.16,1.06),IRON)
	for i in 4:
		cable(Vector3(-3.98,3.37,3.-i*.074),Vector3(2.48,3.46,2.92-i*.09),.54+i*.082)
	cable(Vector3(6.31,4.14,3.),Vector3(9,6.8,13),1.86)
	for i in 8:
		box(self,Vector3(6.37,2.93+i*.064,-2.33),Vector3(.22,.045,2.33),IRON)
	for j in 3:
		box(self,Vector3(-3.94,3.15,-.83+j*.16),Vector3(.22,.23,.09),RUST)
		box(self,Vector3(1.23,3.22,-.83+j*.16),Vector3(10.85,.068,.07),RUST)
	for j in 32:
		var p = Vector3(rng.randf_range(-3.62,5.36),.006,rng.randf_range(-5.55,3.9))
		var paper = box(self,p,Vector3(.14,.009,.202),"8c7953" if j%3 else "51483c")
		paper.rotation.y = rng.randf_range(-PI,PI)
	for j in 25:
		var p = Vector3(rng.randf_range(-3.62,5.92),2.71,3.84)
		box(self,p,Vector3(.08,.27+rng.randf()*.46,.031),"42312a")
	for x in [-3.75,6.46]:
		for i in 13:
			var p = Vector3(x+rng.randf_range(-.41,.4),.065,4.73+rng.randf()*.49)
			drum(self,p,Vector3(.112,.26,.112),RUST if i%2 else "847651").rotation.z = rng.randf_range(-1.57,1.57)
	for j in 4:
		var t = group(self,Vector3(-.6+j*.119,2.42,4.21))
		drum(t,Vector3.DOWN*.118,Vector3(.011,.24,.011),IRON)
		drum(t,Vector3.DOWN*.27,Vector3(.062,.16,.062),LINE)
		chimes.append(t)
	for i in 2:
		var z = -.48-2.27*i
		shop.block(-5.08,z,1.3,2.04)
		box(self,Vector3(-5.08,.61,z),Vector3(1.27,1.28,1.98),"33483f")
		box(self,Vector3(-5.08,1.32,z),Vector3(1.35,.17,2.04),IRON).rotation.z = -.084
		for j in 8:
			box(self,Vector3(-5.726,.57,z-.84+.23*j),Vector3(.052,.93,.048),"283732")
	for i in 9:
		oval(self,Vector3(-4.83-rng.randf()*1.08,.27,1.04+rng.randf()*1.6),Vector3(.75,.76,.62),"15191c")
	shop.block(-5.34,1.88,1.42,1.96)

func animate(t):
	for i in chimes.size():
		chimes[i].rotation.z = .081*sin(t*3.+i*1.53)+.024*sin(t*7.)
	alarm_lamp.light_energy = 1.15+.81*sin(t*3.)
