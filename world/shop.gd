extends "res://world/kit.gd"
const METAL = "303a3e"
const PAINTS = ["ba4e32","dfb866","538487","729059","c6824e","d6d3c5","6986ad"]
var rng = RandomNumberGenerator.new()
var walls = []
var points = {}
var lamps = []
var door
var dust
var rain
var goods = []
var monitor
var upgrades = []
var lvl = 1
var right = 7.
var deep = -10.
var opts = {}
var lights = []
var outside
var stock = 12
var receipt
var picture
var decor

func has(id):
	return upgrades.has(id)

func block(x,z,w,d):
	walls.append(Rect2(x-w/2.-.24,z-d/2.-.24,w+.48,d+.48))

func solid(at,dims,paint):
	block(at.x,at.z,dims.x,dims.z)
	return box(self,at,dims,paint)

func build(bought,level,settings):
	opts = settings
	quality = int(opts.get("model",1))
	upgrades = bought
	lvl = level
	rng.seed = 101
	right = 7. + (3 if has("expand") else 0) + (2 if lvl>=3 else 0) + (2 if lvl>=4 else 0)
	deep = -13. if has("storage") else -10.
	var width = right+7
	var cx = width/2.-7
	var detail = [20,32,48][int(opts.get("texture",1))]
	var wall = concrete("d3c5ab" if has("walls") else "817969",.12 if has("walls") else .56,2,detail)
	var floor_mat = concrete("99abad" if has("floor") else "807c6d",.05 if has("floor") else .46,1,detail)
	box(self,Vector3(cx,-.052,(4+deep)/2),Vector3(width,.1,4-deep),floor_mat)
	box(self,Vector3(cx,3.68,(4+deep)/2),Vector3(width,.16,4-deep),concrete("e5e3d8" if has("roof") else "666253",.05 if has("roof") else .41,1))
	for x in [-7,right]:
		solid(Vector3(x,1.8,(deep+4)/2),Vector3(.19,3.65,4-deep),wall)
		box(self,Vector3(x+(.11 if x<0 else -.11),1,(deep+4)/2),Vector3(.04,.16,4-deep),"a2432d")
	solid(Vector3(cx,1.81,deep),Vector3(width,3.64,.18),wall)
	for pair in [[-6.1,1.8],[0,6.65],[(5.2+right)/2,right-5.2]]:
		solid(Vector3(pair[0],1.8,-6),Vector3(pair[1],3.62,.16),wall)
	for x in [-4.25,4.25]:
		box(self,Vector3(x,2.95,-6),Vector3(2,1.35,.2),wall)
		sign_text(self,"BÜRO" if x<0 else "LAGER",Vector3(x,2.61,-5.88),.29,"ebc98e")
	solid(Vector3(0,1.8,(deep-6)/2),Vector3(.15,3.6,-6-deep),wall)
	sign_text(self,"NACHTMARKT",Vector3(0,2.21,-5.89),.55,"d79363")
	for i in range(-6,ceili(right),2):
		box(self,Vector3(i,3.56,-1),Vector3(.05,.07,10),"b5b39a" if has("roof") else METAL)
	for x in range(-5,ceili(right),4):
		for z in [-4,1]:
			box(self,Vector3(x,3.43,z),Vector3(2.1,.14,.49),METAL)
			for k in [-.13,.13]:
				if k>0 and not has("lights") and x==-1:
					continue
				box(self,Vector3(x,3.34,z+k),Vector3(1.98,.06,.085),"!e8fff9" if has("lights") else "!bbcec7")
	for p in [Vector3(3.2,2.8,1.75),Vector3(-3,2.75,-1.8),Vector3(2,2.89,-4.5),Vector3(-4,2.7,-8),Vector3(4,2.7,-8)]:
		var l = lamp(self,p,"fff2da" if p.x>0 else "b2e2f1",1.,6.3)
		lamps.append(l)
	if opts.get("lighting",1)==2:
		var feature = lamp(self,Vector3(3.55,3.04,2.4),"ffdca7",1.,4.7)
		feature.shadow_enabled = opts.get("shadow",1)>0
		lamps.append(feature)
	if right>7:
		lamps.append(lamp(self,Vector3(right-2,2.7,-2),"fff5e0",1.3,6.))
	front()
	furniture()
	grounds()
	dust = group(self)
	for i in 45:
		var p = Vector3(rng.randf_range(-6,6),.001,rng.randf_range(-5,3.7))
		oval(dust,p,Vector3(rng.randf_range(.04,.62),.002,rng.randf_range(.02,.34)),"3b2c21aa")
	if not has("walls"):
		for i in 36:
			var p = Vector3(rng.randf_range(-3,3),rng.randf_range(.2,3.3),-5.905)
			box(self,p,Vector3(.014,rng.randf_range(.15,.55),.012),"40382e").rotation.z = rng.randf_range(-.8,.8)
	batch(self)
	batch(dust)
	batch(outside)
	update_visuals()

func front():
	var face = "476267" if has("facade") else "504235"
	var frame = "a4b8b8" if has("windows") else "362d29"
	for side in [-1,1]:
		var span = (7 if side<0 else right)-1.
		var x = side*(1+span*.5)
		solid(Vector3(x,.39,4),Vector3(span,.78,.28),face)
		box(self,Vector3(x,2.91,4),Vector3(span,1.4,.28),face)
		box(self,Vector3(x,1.5,4.015),Vector3(span,1.55,.022),"5badbf24" if has("windows") else "a4b6a536")
		for i in range(ceili(span/1.5)+1):
			box(self,Vector3(side*(1+1.5*i),1.5,4),Vector3(.09,1.65,.23),frame)
		for y in [.81,2.22]:
			box(self,Vector3(x,y,4.01),Vector3(span,.075,.36),frame)
		for y in [.2,.31]:
			box(self,Vector3(x,y,4.15),Vector3(span,.06,.04),"b64b2b")
	for x in [-1.,1.]:
		box(self,Vector3(x,1.24,4),Vector3(.14,2.5,.32),METAL)
	box(self,Vector3(0,2.98,4),Vector3(2.08,1.1,.28),face)
	door = group(self,Vector3(0,0,4))
	var trim = "bac8ca" if has("door") else "773f2c"
	box(door,Vector3(0,1.2,0),Vector3(1.91,2.39,.05),"8bafbd3b")
	for x in [-.91,.91,0.]:
		box(door,Vector3(x,1.18,0),Vector3(.062,2.35,.1),trim)
	for y in [.1,1.02,2.35]:
		box(door,Vector3(0,y,0),Vector3(1.92,.1,.11),trim)
	for x in [-.12,.12]:
		box(door,Vector3(x,1.07,.095),Vector3(.04,.41,.05),"c4b598")
	box(self,Vector3(0,3.46,4.73),Vector3(14.55,1.31,1.57),face)
	for i in 80:
		box(self,Vector3(-7.12+i*.18,3.48,5.53),Vector3(.036,1.16,.045),"231f1c" if not has("facade") else "283b42")
	for y in [2.91,4.02]:
		box(self,Vector3(0,y,5.58),Vector3(14.45,.055,.05),"!ef4925" if not has("neon") else "!72fee3")
		box(self,Vector3(0,y+.045,5.58),Vector3(14.45,.018,.05),"!ffbc78")
	sign_text(self,"N A C H T M A R K T",Vector3(0,3.52,5.62),.81,"ffdf99" if not has("neon") else "e5ffff")
	sign_text(self,"24 H",Vector3(5.78,3.52,5.65),.56,"ff724c")
	for x in [-5.4,-.6,4.2]:
		box(self,Vector3(x,2.792,4.77),Vector3(1.5,.06,.17),"!ffebbe")
		lights.append(lamp(self,Vector3(x,2.51,4.86),"ffb576",1.42,4.55))
	box(self,Vector3(1.84,1.74,4.15),Vector3(1.34,.53,.04),"180e0c")
	sign_text(self,"O F F E N",Vector3(1.84,1.77,4.18),.27,"ff502b")
	for i in 3:
		var x = -6.31+i*1.49
		box(self,Vector3(x,1.45,4.15),Vector3(.85,1.03,.025),["ac472d","dbc17d","644539"][i])
		sign_text(self,["-30%","FRISCH","1,99"][i],Vector3(x,1.45,4.18),.24,"f6e2b9")
	points.door = Vector3(0,1.28,4)
	points.glass = Vector3(-3,1.42,4)

func furniture():
	solid(Vector3(3.47,.5,1.52),Vector3(3.45,1,.76),"357071" if has("counter") else "684735")
	for y in [.14,.78]:
		box(self,Vector3(3.47,y,1.91),Vector3(3.46,.06,.02),METAL)
	box(self,Vector3(3.47,1.01,1.52),Vector3(3.62,.08,.91),"d7d1b4" if has("counter") else "a88b67")
	points.till = Vector3(3.47,1.18,1.53)
	points.monitor = Vector3(4.74,1.43,1.5)
	var casing = "20262b" if has("terminal") else "b09c74"
	box(self,Vector3(2.4,1.14,1.49),Vector3(.83,.19,.56),casing)
	box(self,Vector3(2.4,1.38,1.64),Vector3(.76,.38,.14),casing)
	box(self,Vector3(2.4,1.39,1.561),Vector3(.68,.27,.03),"142424")
	receipt = sign_text(self,"00.00",Vector3(2.4,1.4,1.536),.13,"91ead0",180,TEXT)
	for j in 3:
		for i in 8:
			box(self,Vector3(2.65-i*.074,1.245,1.26+j*.074),Vector3(.059,.034,.057),METAL if i<6 else "c36341")
	box(self,Vector3(3.48,1.063,1.5),Vector3(1,.03,.62),METAL)
	for i in 2:
		box(self,Vector3(3.48,1.084,1.33+i*.29),Vector3(.88,.01,.015),"!ff4722")
	var old = not has("monitor")
	box(self,Vector3(4.72,1.43,1.53),Vector3(.88,.71,.55 if old else .17),"60594c" if old else "10181c")
	box(self,Vector3(4.72,1.45,1.23),Vector3(.77,.54,.04),"!153130")
	sign_text(self,"CAM  02",Vector3(4.72,1.51,1.20),.11,"8fdbca",180,TEXT)
	sign_text(self,"● REC",Vector3(4.72,1.33,1.20),.067,"ff6039",180,TEXT)
	box(self,Vector3(4.72,1.44,1.35),Vector3(.75,.51,.22),METAL)
	for p in [Vector3(0,2.95,3.8),Vector3(3.52,2.72,-.9),Vector3(-5.4,2.95,3.75),Vector3(4.26,3.13,-6.27),Vector3(6,2.7,5.49)]:
		box(self,p,Vector3(.3,.24,.43),"dedac9" if has("cameras") else METAL)
		box(self,p+Vector3(0,-.09,.22),Vector3(.09,.07,.02),"!e73119")
	for x in [-4.6,-1.7,1.2]:
		shelf(x,-2.)
	if right>7.:
		for x in range(7,int(right)-1,2):
			shelf(x,-2.5)
	for j in range(2 if lvl<3 else 3):
		var z = -4.85+j*1.41
		var shell = "b9c9c6" if has("fridge") else "71685b"
		solid(Vector3(right-.61,1.13,z),Vector3(.84,2.27,1.37),shell)
		box(self,Vector3(right-1.04,1.1,z),Vector3(.03,1.82,1.23),"37494b")
		box(self,Vector3(right-1.08,2.09,z),Vector3(.06,.058,1.24),"!d3ffff")
		for i in 4:
			box(self,Vector3(right-1.12,.28+i*.45,z),Vector3(.29,.035,1.21),shell)
			for k in 6:
				drum(self,Vector3(right-1.14,.49+i*.45,z-.5+.19*k),Vector3(.13,.33,.13),PAINTS[(i+j)%7])
		box(self,Vector3(right-1.29,1.13,z),Vector3(.025,1.86,1.25),"9be5ff33")
	points.fridge = Vector3(right-1.35,1.25,-3.3)
	points.bed = Vector3(5.96,.28,.05)
	var fabric = "b6553d" if has("bed") else "6b5543"
	oval(self,Vector3(5.96,.11,.05),Vector3(1.54,.18,1.42),fabric)
	oval(self,Vector3(5.96,.17,.05),Vector3(1.25,.18,1.1),"d39d61" if has("bed") else "997966")
	for i in 2:
		var at = Vector3(5.79+i*.51,.08,-.92)
		drum(self,at,Vector3(.41,.14,.41),METAL)
		drum(self,at+Vector3.UP*.08,Vector3(.32,.02,.32),"a5562d" if i==0 else "7ca4ac")
		points[["food","water"][i]] = at
	points.stock = Vector3(5.74,1.,-8.3)
	for x in [1,2.1,5.85]:
		for z in range(int(deep)+1,-6):
			for i in (3 if has("storage") else 2):
				box(self,Vector3(x,.36+.72*i,z),Vector3(.94,.69,.9),"986b4a")
				box(self,Vector3(x,.36+.72*i,z+.455),Vector3(.13,.68,.01),"ba975f")
		block(x,(deep-6)/2,.94,-deep-6.35)
	points.desk = Vector3(-4.3,1.,deep+.84)
	solid(Vector3(-4.3,.46,deep+.74),Vector3(3,.91,1),"486869" if has("office") else "584333")
	box(self,Vector3(-4.3,.96,deep+.74),Vector3(3.08,.12,1.1),"a78865")
	box(self,Vector3(-4.5,1.21,deep+.62),Vector3(.82,.48,.32),METAL)
	sign_text(self,"BÜRO   /   01",Vector3(-4.5,1.24,deep+.8),.11,"8be8c7",0,TEXT)
	if has("office"):
		lamp(self,Vector3(-3,1.5,deep+.83),"ffbf6b",1.3,3.)
	box(self,Vector3(-2,1.85,deep+.15),Vector3(2.26,1.45,.1),METAL)
	picture = box(group(self),Vector3(-2,1.85,deep+.21),Vector3(2.1,1.26,.02),"79735c")
	if has("auto"):
		box(self,Vector3(3,1,-7.11),Vector3(1.1,2,1.1),"357071")
		sign_text(self,"AUTO",Vector3(3,1.6,-6.54),.31,"5bd4b0")
	decor = group(self,Vector3(-5.8,0,2.77))
	if has("decor"):
		drum(decor,Vector3(0,.35,0),Vector3(.69,.7,.69),"b3634e")
		for i in 9:
			oval(decor,Vector3(sin(i)*.27,1.04,cos(i)*.27),Vector3(.31,1.2,.27),"638349").rotation.z = sin(i)*.6
	points.clean = Vector3(1,.12,.43)

func shelf(x,z):
	var tint = "cbdad2" if has("racks") else "705740"
	solid(Vector3(x,.87,z),Vector3(.26,1.74,3.55),tint)
	block(x,z,1.08,3.55)
	points["stock"+str(x)] = Vector3(x,1.1,z)
	for end in [-1,1]:
		box(self,Vector3(x,.91,z+end*1.71),Vector3(1.01,1.85,.095),tint)
		var num = str(1+roundi((x+4.6)/2.9))
		if end>0:
			box(self,Vector3(x,1.61,z+1.77),Vector3(.95,.38,.03),"b54f34")
			sign_text(self,"0"+num,Vector3(x,1.61,z+1.8),.31,"ffe3b8")
	var packs = group(self)
	goods.append(packs)
	for h in 4:
		var y = h*.43+.16
		var shelf_top = box(self,Vector3(x,y,z),Vector3(1.1,.07,3.55),tint)
		if not has("racks") and h==1:
			shelf_top.rotation.x = .024
		for side in [-1,1]:
			for i in 13:
				var roll = rng.randi_range(0,9)
				if roll>4+lvl and not has("racks"):
					continue
				var at = Vector3(x+side*.315,y+.185,z-1.47+.245*i)
				var paint = PAINTS[(i/4+h+int(x)+7)%7]
				piece(packs,2 if h%2 else 0,at,Vector3(.216,.283,.19),paint)
				box(packs,at+Vector3(side*.105,.014,0),Vector3(.014,.081,.13),"e0d8bd")
				box(self,Vector3(x+side*.556,y,z-1.47+.245*i),Vector3(.014,.071,.104),"e8dbb3")
	batch(packs)

func grounds():
	outside = group(self)
	box(outside,Vector3(0,-.16,1),Vector3(75,.2,67),concrete("354250" if has("parking") else "303036",.7))
	box(outside,Vector3(0,-.04,4.92),Vector3(15,.065,1.83),"72685a")
	for i in range(-4,5):
		box(outside,Vector3(i*2.7,-.053,9.6),Vector3(.09,.01,6.1),"e8e1ae" if has("parking") else "8e8266")
		box(outside,Vector3(i*2.7+1.3,.02,6.38),Vector3(1.65,.17,.26),METAL)
	for x in [-6.6,-2.95,2.93,6.6]:
		drum(outside,Vector3(x,.53,5.33),Vector3(.17,1.08,.17),"b65830")
		drum(outside,Vector3(x,.86,5.33),Vector3(.18,.13,.18),"e3d3a6")
	for x in [-9.3,9.3]:
		drum(outside,Vector3(x,3.2,8.5),Vector3(.18,6.4,.18),METAL)
		box(outside,Vector3(x,6.4,8.5),Vector3(1.24,.15,.35),"!ffbd78")
		lights.append(lamp(self,Vector3(x,5.8,8.5),"ffaf65",2.4,8))
	for i in 68:
		var a = TAU*i/68.
		var r = rng.randf_range(18,25)
		var at = Vector3(cos(a)*r,0,sin(a)*r)
		drum(outside,at+Vector3.UP*2,Vector3(.39,4,.39),"191819")
		for j in 3:
			piece(outside,3,at+Vector3.UP*(3.+j*1.62),Vector3(5-j,5.2,5-j),"0c1919" if i%2 else "0e171c")
	if has("parking"):
		for x in [-10,10]:
			for i in 5:
				box(outside,Vector3(x,.26,6+i*2),Vector3(.17,.58,1.89),"c4bfa5")
	if opts.get("reflection",true):
		for i in 200:
			var x = rng.randf_range(-6,6)
			var z = rng.randf_range(5.96,12)
			oval(outside,Vector3(x,-.051,z),Vector3(rng.randf_range(.04,.77),.005,rng.randf_range(.024,.18)),"!fc722134" if absf(x)>2 else "!fdd49041")
	rain = MultiMeshInstance3D.new()
	var m = MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.mesh = BoxMesh.new()
	m.instance_count = 600*(int(opts.get("particles",1))+1)
	for i in m.instance_count:
		m.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(.009,rng.randf_range(.09,.2),.009)),Vector3(rng.randf_range(-12,12),rng.randf_range(0,14),rng.randf_range(5.7,16))))
	rain.multimesh = m
	rain.material_override = material("!aacde377")
	add_child(rain)

func update_visuals():
	for i in goods.size():
		goods[i].visible = stock>i*2
	for l in lamps:
		l.light_energy = (1.66 if has("lights") else .94)+.085*lvl
		l.visible = opts.get("lighting",1)>0 or l.position.x>0
	for l in lights:
		l.visible = opts.get("lighting",1)>0 or l.position.z<6

func animate(dt,t,wet,power,open):
	door.position.x = move_toward(door.position.x,1.94 if open else 0.,dt*(4.8 if has("door") else 3.))
	rain.visible = wet
	rain.position.y = -fmod(t*7.,7.)
	for l in lamps:
		l.light_energy = ((1.66 if has("lights") else .94)+.085*lvl)*power
