extends "res://world/kit.gd"
const SERVICE_LIGHTS = [Vector3(3.,3.12,.54),Vector3(-.25,3.12,-4.55)]
const METAL = "303a3e"
const PAINTS = ["ba4e32","dfb866","538487","729059","c6824e","d6d3c5","6986ad"]
var rng = RandomNumberGenerator.new()
var walls = []
var sight_heights = {}
var points = {}
var bowl_contents = {}
var lamps = []
var ceiling_tubes
var door
var dust
var rain
var right = 6.85
var left = -4.18
var tubes = []
var loose
var quarter
var deep = -8.85
var opts = {}
var lights = []
var outside
var street
var moon_fog
static var sky_noise: ImageTexture
var tiles
var powered_haze = []
var last_power = -1.
var pavement
var receipt
var picture

func block(x,z,w,d):
	walls.append(Rect2(x-w/2.-.24,z-d/2.-.24,w+.48,d+.48))

func solid(at,dims,paint):
	block(at.x,at.z,dims.x,dims.z)
	return box(self,at,dims,paint)

func build(settings):
	opts = settings
	quality = int(opts.get("model",1))
	rng.seed = 101
	var width = right-left
	var cx = width/2.+left
	var detail = [14,22,32][int(opts.get("texture",1))]
	var wall = concrete("b5a689",.56,2,detail)
	tiles = concrete("aea48e",.46,1,detail)
	box(self,Vector3(cx,-.052,(4+deep)/2),Vector3(width,.1,4-deep),tiles)
	box(self,Vector3(cx,3.68,(4+deep)/2),Vector3(width,.16,4-deep),concrete("666253",.41,1))
	for x in [left,right]:
		solid(Vector3(x,1.8,(deep+4)/2),Vector3(.19,3.65,4-deep),wall)
		box(self,Vector3(x+(.11 if x<0 else -.11),1,(deep+4)/2),Vector3(.04,.16,4-deep),"a2432d")
	solid(Vector3(cx,1.81,deep),Vector3(width,3.64,.18),wall)
	for pair in [[-4.04,.28],[.676,5.25],[(5.2+right)/2,right-5.2]]:
		solid(Vector3(pair[0],1.8,-6),Vector3(pair[1],3.62,.16),wall)
	for x in [-2.95,4.25]:
		block(x,-6,2.,.16)
		for y in [.42,1.16]:
			box(self,Vector3(x,y,-5.95),Vector3(1.95,.095,.07),"574535")
		for side in [-.84,.84]:
			box(self,Vector3(x+side,.64,-5.95),Vector3(.075,1.28,.085),METAL)
		box(self,Vector3(x,.91,-5.89),Vector3(1.05,.34,.04),"943a26")
		sign_text(self,"FERMÉ" if opts.fr else ("GESPERRT" if not opts.en else "CLOSED"),Vector3(x,.915,-5.86),.19,"ffdda6")
		box(self,Vector3(x,2.95,-6),Vector3(2,1.35,.2),wall)
		sign_text(self,["BÜRO","LAGER","OFFICE","STORAGE","BUREAU","RÉSERVE"][(4 if opts.fr else 2 if opts.en else 0)+int(x>0)],Vector3(x,2.61,-5.88),.29,"ebc98e")
	solid(Vector3(0,1.8,(deep-6)/2),Vector3(.15,3.6,-6-deep),wall)
	sign_text(self,"NACHTMARKT",Vector3(.44,2.21,-5.89),.49,"d79363")
	for i in range(-4,ceili(right),2):
		box(self,Vector3(i,3.56,-1),Vector3(.05,.07,10),METAL)
	ceiling_tubes = group(self)
	for x in range(-3,ceili(right),4):
		for z in [-4,1]:
			box(self,Vector3(x,3.43,z),Vector3(2.1,.14,.49),METAL)
			for k in [-.13,.13]:
				if k>0 and x==1:
					continue
				box(ceiling_tubes,Vector3(x,3.34,z+k),Vector3(1.98,.06,.085),"!bbcec7")
	# Two low service strips over the clear walking lanes.
	for point in SERVICE_LIGHTS:
		box(self,point+Vector3.UP*.075,Vector3(1.71,.12,.32),METAL)
		for side in [-1,1]:
			box(ceiling_tubes,point+Vector3.BACK*.085*side,Vector3(1.54,.065,.067),"!c5e1dd")
			box(self,point+Vector3(.67*side,.276,0),Vector3(.023,.367,.023),METAL)
		lamps.append(lamp(self,point-Vector3.UP*.16,"9cd8dc",.7,3.64))
	for p in [Vector3(3.2,2.8,1.75),Vector3(-3,2.75,-1.8),Vector3(2,2.89,-4.5),Vector3(-2,2.7,-8),Vector3(4,2.7,-8)]:
		var l = lamp(self,p,"fff2da" if p.x>0 else "b2e2f1",1.,6.3)
		lamps.append(l)
	if opts.get("lighting",1)==2:
		var feature = lamp(self,Vector3(3.55,3.04,2.4),"ffdca7",1.,4.7)
		feature.shadow_enabled = opts.get("shadow",1)>0
		lamps.append(feature)
	front()
	furniture()
	grounds()
	add_district_details()
	dust = group(self)
	for i in 45:
		var p = Vector3(rng.randf_range(-4,6),.001,rng.randf_range(-5,3.7))
		oval(dust,p,Vector3(rng.randf_range(.04,.62),.002,rng.randf_range(.02,.34)),"3b2c21aa")
	for i in 36:
		var p = Vector3(rng.randf_range(-1.9,1.9),rng.randf_range(.2,3.3),-5.905)
		box(self,p,Vector3(.014,rng.randf_range(.15,.55),.012),"40382e").rotation.z = rng.randf_range(-.8,.8)
	batch(self)
	batch(ceiling_tubes)
	batch(dust)
	batch(outside)
	update_visuals()

func add_district_details():
	street = preload("res://world/night.glb").instantiate()
	street.name = "NightWorld"
	add_child(street)
	var patina = ShaderMaterial.new()
	patina.shader = preload("res://world/patina.gdshader")
	for part in street.find_children("*","MeshInstance3D",true,false):
		for index in part.mesh.get_surface_count():
			if part.mesh.surface_get_material(index).resource_name=="Patina":
				part.set_surface_override_material(index,patina)
	for rect in preload("res://world/fixtures.gd").RECTS:
		block(rect[0],rect[1],rect[2],rect[3])
		sight_heights[walls.back()] = float(rect[4])
	for point in [Vector3(-18,4.32,-10),Vector3(-13,4.32,10),Vector3(21.7,4.32,-6),Vector3(-2,4.32,-15)]:
		lights.append(lamp(self,point,"ff9d57",2.35,7.6))
		if opts.fog and opts.lighting>0:
			shaft(point+Vector3.UP*.26,Vector3(point.x,.02,point.z),2.15,"90c6eb",.17)
	for x in [15.34,21.88]:
		lights.append(lamp(self,Vector3(x,3.8,5.51),"7be1ef",2.5,7.6))
	for x in [6.4,16.3,21.6]:
		lights.append(lamp(self,Vector3(x,2.52,26.82),"ff8840",1.58,4.9))
	for point in [Vector3(-8.92,2.16,5.54),Vector3(-2.87,1.8,2.93),Vector3(-5.36,1.81,5.23),Vector3(4.19,1.69,-2.16)]:
		lights.append(lamp(self,point,"89d9eb" if point.x< -8 else "ffb560",.92,2.88))
	block(5.01,4.62,1.26,.94)
	block(12,-17,6.1,6.8)
	block(-1.8,-10.06,2.82,1.21)
	block(-2.51,-11.27,1.35,1.17)
	block(5.96,-9.93,1.35,1.17)
	block(7.05,-2.61,.34,11.75)
	block(-4.49,-7.5,.16,.91)
	lights.append(lamp(self,Vector3(2.42,2.56,-9.91),"83eaff",2.3,5.))
	lights.append(lamp(self,Vector3(7.91,2.75,-1.61),"ed9056",1.56,4.9))
	block(-12.47,25.34,1.76,.74)
	block(-18.99,23.54,.12,.12)
	lights.append(lamp(self,Vector3(5,1.52,5.45),"7bdbfc",.64,2.5))
	lights.append(lamp(self,Vector3(12,11,-12),"ff9d59",3.3,7.))
	add_haze()

func front():
	var face = concrete("805b43",.73,2)
	var frame = "362d29"
	for side in [-1,1]:
		var span = (-left if side<0 else right)-1.
		var x = side*(1+span*.5)
		solid(Vector3(x,.39,4),Vector3(span,.78,.28),face)
		box(self,Vector3(x,2.91,4),Vector3(span,1.4,.28),face)
		box(self,Vector3(x,1.5,4.015),Vector3(span,1.55,.022),"a4b6a536")
		for i in range(ceili(span/1.5)+1):
			box(self,Vector3(side*(1+span*i/ceili(span/1.5)),1.5,4),Vector3(.09,1.65,.23),frame)
		for y in [.81,2.22]:
			box(self,Vector3(x,y,4.01),Vector3(span,.075,.36),frame)
		for y in [.2,.31]:
			box(self,Vector3(x,y,4.15),Vector3(span,.06,.04),"b64b2b")
	for x in [-1.,1.]:
		box(self,Vector3(x,1.24,4),Vector3(.14,2.5,.32),METAL)
	box(self,Vector3(0,2.98,4),Vector3(2.08,1.1,.28),face)
	door = group(self,Vector3(0,0,4))
	var trim = "773f2c"
	box(door,Vector3(0,1.2,0),Vector3(1.91,2.39,.05),"8bafbd3b")
	for x in [-.91,.91,0.]:
		box(door,Vector3(x,1.18,0),Vector3(.062,2.35,.1),trim)
	for y in [.1,1.02,2.35]:
		box(door,Vector3(0,y,0),Vector3(1.92,.1,.11),trim)
	for x in [-.12,.12]:
		box(door,Vector3(x,1.07,.095),Vector3(.04,.41,.05),"c4b598")
	var center = (left+right)*.5
	var width = right-left+.52
	box(self,Vector3(center,3.46,4.73),Vector3(width,1.31,1.57),face)
	for i in 62:
		box(self,Vector3(left-.17+i*.183,3.48,5.53),Vector3(.034,1.16,.045),"231f1c")
	for y in [2.91,4.02]:
		box(self,Vector3(center,y,5.58),Vector3(width,.085,.05),"923720")
		for i in 6:
			box(self,Vector3(left+.77+i*1.9,y+.035,5.61),Vector3(1.82,.028,.05),"!ef562a" if i!=2 else "422825")
	var title = "NACHT MARKT"
	var letters = group(self)
	for i in title.length():
		if title[i]==" ": continue
		var point = Vector3(center+(i-5)*.81,3.51,5.62)
		sign_text(letters,title[i],point,.94,"230e0d")
		var n = sign_text(letters,title[i],point+Vector3(.018,-.015,.043),.91,"ffdf99")
		n.rotation.z = rng.randf_range(-.034,.034)
		if i==3 or i==9:
			tubes.append(n)
			n.rotation.z = -.095
		if i==7:
			loose = n
			n.position.y -= .107
			n.modulate = Color("ac6350")
	for x in [-2.4,-.14,4.72]:
		box(self,Vector3(x,2.792,4.77),Vector3(1.5,.06,.17),"!ffebbe")
		lights.append(lamp(self,Vector3(x,2.51,4.86),"ffb576",1.56,4.55))
	for i in 3:
		var x = [-3.35,-1.86,5.94][i]
		box(self,Vector3(x,1.47,4.15),Vector3(.82,.85,.025),["853c29","cda365","654a43"][i]).rotation.z = .047*(i-1)
		sign_text(self,["-30%","2+1","1,99"][i],Vector3(x,1.49,4.18),.25,"fee1ae")
		for j in 4:
			box(self,Vector3(x,1.24+j*.037,4.18),Vector3(.55-.064*j,.016,.012),"edd4a1")
	points.door = Vector3(0,1.28,4)

func furniture():
	solid(Vector3(3.47,.5,1.52),Vector3(3.45,1,.76),"684735")
	for y in [.14,.78]:
		box(self,Vector3(3.47,y,1.91),Vector3(3.46,.06,.02),METAL)
	box(self,Vector3(3.47,1.01,1.52),Vector3(3.62,.08,.91),"a88b67")
	points.till = Vector3(3.47,1.18,1.53)
	points.monitor = Vector3(4.72,1.43,1.26)
	var casing = "b09c74"
	box(self,Vector3(2.4,1.14,1.49),Vector3(.83,.19,.56),casing)
	box(self,Vector3(2.4,1.38,1.64),Vector3(.76,.38,.14),casing)
	box(self,Vector3(2.4,1.39,1.561),Vector3(.68,.27,.03),"142424")
	receipt = sign_text(self,"00.00",Vector3(2.4,1.4,1.536),.13,"91ead0",180,TEXT)
	for j in 3:
		for i in 8:
			box(self,Vector3(2.65-i*.074,1.245,1.26+j*.074),Vector3(.059,.034,.057),METAL if i<6 else "c36341")
	# Ribbed conveyor with chrome sides and a short scanner window.
	box(self,Vector3(3.49,1.064,1.51),Vector3(1.47,.035,.78),"1c2528")
	for i in 19:
		box(self,Vector3(2.84+i*.073,1.083,1.51),Vector3(.009,.004,.68),"364043")
	for z in [1.13,1.89]:
		box(self,Vector3(3.49,1.083,z),Vector3(1.48,.046,.046),"a1a39c")
	box(self,Vector3(3.49,1.086,1.23),Vector3(.73,.01,.11),"141b1d")
	box(self,Vector3(3.49,1.092,1.23),Vector3(.61,.006,.014),"!ff482b")
	box(self,Vector3(4.72,1.43,1.53),Vector3(.88,.71,.55),"60594c")
	box(self,Vector3(4.72,1.45,1.23),Vector3(.77,.54,.04),"!153130")
	sign_text(self,"CAM  02",Vector3(4.72,1.51,1.20),.11,"8fdbca",180,TEXT)
	sign_text(self,"● REC",Vector3(4.72,1.33,1.20),.067,"ff6039",180,TEXT)
	box(self,Vector3(4.72,1.44,1.35),Vector3(.75,.51,.22),METAL)
	for p in [Vector3(0,2.95,3.8),Vector3(3.52,2.72,-.9),Vector3(3.47,2.34,3.8),Vector3(-3.85,2.95,3.75),Vector3(4.26,3.13,-6.27),Vector3(6,2.7,5.49)]:
		box(self,p,Vector3(.3,.24,.43),METAL)
		box(self,p+Vector3(0,-.09,.22),Vector3(.09,.07,.02),"!e73119")
	for x in [-1.7,1.2]:
		shelf(x,-2.)
	for j in range(2):
		var z = -4.85+j*1.41
		var shell = "71685b"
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
	var fabric = "6b5543"
	oval(self,Vector3(5.96,.11,.05),Vector3(1.54,.18,1.42),fabric)
	oval(self,Vector3(5.96,.17,.05),Vector3(1.25,.18,1.1),"997966")
	for i in 2:
		var at = Vector3(5.79+i*.51,.08,-.92)
		drum(self,at,Vector3(.41,.14,.41),METAL)
		var kind = ["food","water"][i]
		points[kind] = at
		drum(self,at+Vector3.UP*.071,Vector3(.37,.008,.37),"9d9990")
		drum(self,at+Vector3.UP*.076,Vector3(.32,.006,.32),"141e22")
		bowl_contents[kind] = drum(self,at+Vector3.UP*.084,Vector3(.32,.012,.32),"b36736" if i==0 else "88c0cd")
	for x in [1,2.1,5.85]:
		for z in range(int(deep)+1,-6):
			for i in 2:
				box(self,Vector3(x,.36+.72*i,z),Vector3(.94,.69,.9),"986b4a")
				box(self,Vector3(x,.36+.72*i,z+.455),Vector3(.13,.68,.01),"ba975f")
		block(x,(deep-6)/2,.94,-deep-6.35)
	solid(Vector3(-2.41,.46,deep+.74),Vector3(3,.91,1),"584333")
	box(self,Vector3(-2.41,.96,deep+.74),Vector3(3.08,.12,1.1),"a78865")
	box(self,Vector3(-3.21,1.21,deep+.62),Vector3(.82,.48,.32),METAL)
	sign_text(self,("BUREAU" if opts.fr else ("OFFICE" if opts.en else "BÜRO"))+"   /   01",Vector3(-3.21,1.24,deep+.8),.11,"8be8c7",0,TEXT)
	box(self,Vector3(-2,1.85,deep+.15),Vector3(2.26,1.45,.1),METAL)
	picture = box(group(self),Vector3(-2,1.85,deep+.21),Vector3(2.1,1.26,.02),"79735c")

func update_bowls(state):
	for kind in bowl_contents:
		bowl_contents[kind].visible = bool(state[kind])

func shelf(x,z):
	var tint = "705740"
	solid(Vector3(x,.87,z),Vector3(.26,1.74,3.55),tint)
	block(x,z,1.08,3.55)
	for end in [-1,1]:
		box(self,Vector3(x,.91,z+end*1.71),Vector3(1.01,1.85,.095),tint)
		var num = str(1+roundi((x+1.7)/2.9))
		if end>0:
			box(self,Vector3(x,1.61,z+1.77),Vector3(.95,.38,.03),"b54f34")
			sign_text(self,"0"+num,Vector3(x,1.61,z+1.8),.31,"ffe3b8")
	var packs = group(self)
	for h in 4:
		var y = h*.43+.16
		var shelf_top = box(self,Vector3(x,y,z),Vector3(1.1,.07,3.55),tint)
		if h==1:
			shelf_top.rotation.x = .024
		for side in [-1,1]:
			for i in 13:
				var roll = rng.randi_range(0,9)
				if roll>5:
					continue
				var at = Vector3(x+side*.315,y+.185,z-1.47+.245*i)
				var paint = PAINTS[(i/4+h+int(x)+7)%7]
				piece(packs,2 if h%2 else 0,at,Vector3(.216,.283,.19),paint)
				if h%2:
					drum(packs,at+Vector3.UP*.14,Vector3(.191,.02,.17),"9e9c85")
				else:
					box(packs,at+Vector3.UP*.148,Vector3(.18,.028,.18),"bfa47b")
				box(packs,at+Vector3(side*.108,-.075,0),Vector3(.013,.016,.125),"483627")
				box(packs,at+Vector3(side*.105,.014,0),Vector3(.014,.081,.13),"e0d8bd")
				box(self,Vector3(x+side*.556,y,z-1.47+.245*i),Vector3(.014,.071,.104),"e8dbb3")
	batch(packs)

func grounds():
	outside = group(self)
	pavement = ShaderMaterial.new()
	pavement.shader = preload("res://world/asphalt.gdshader")
	pavement.set_shader_parameter("tint",Color("303a42"))
	pavement.set_shader_parameter("worn",.7)
	pavement.set_shader_parameter("sheen",opts.get("reflection",true))
	box(outside,Vector3(0,-.16,1),Vector3(75,.2,67),pavement)
	box(outside,Vector3(0,-.04,4.92),Vector3(15,.065,1.83),"72685a")
	for i in range(-4,5):
		box(outside,Vector3(i*2.7,-.053,9.6),Vector3(.09,.01,6.1),"8e8266")
		box(outside,Vector3(i*2.7+1.3,.02,6.38),Vector3(1.65,.17,.26),METAL)
	for x in [-6.6,-2.95,2.93,6.6]:
		block(x,5.33,.17,.17)
		drum(outside,Vector3(x,.53,5.33),Vector3(.17,1.08,.17),"b65830")
		drum(outside,Vector3(x,.86,5.33),Vector3(.18,.13,.18),"e3d3a6")
	for x in [-9.3,9.3]:
		block(x,8.5,.18,.18)
		drum(outside,Vector3(x,3.2,8.5),Vector3(.18,6.4,.18),METAL)
		box(outside,Vector3(x,6.4,8.5),Vector3(1.24,.15,.35),"!ffbd78")
		lights.append(lamp(self,Vector3(x,5.8,8.5),"ffaf65",2.4,8))
	quarter = preload("res://world/district.gd").new()
	add_child(quarter)
	quarter.build(self)
	rain = MultiMeshInstance3D.new()
	var m = MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	m.mesh = BoxMesh.new()
	var near_count = 600*(int(opts.get("particles",1))+1)
	m.instance_count = near_count*4
	for i in m.instance_count:
		var at = Vector3(rng.randf_range(-12,12),rng.randf_range(0,14),rng.randf_range(5.7,16))
		if i>=near_count:
			at.x = rng.randf_range(-30,30)
			at.z = rng.randf_range(-24,31)
			if at.x>left-.2 and at.x<right+.2 and at.z>=deep-.25 and at.z<=5.7: at.z -= 15.
		m.set_instance_transform(i,Transform3D(Basis.from_scale(Vector3(.009,rng.randf_range(.09,.2),.009)),at))
	rain.multimesh = m
	rain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.material_override = material("!98cde754")
	add_child(rain)

func update_visuals():
	for l in lamps:
		l.light_energy = 1.025
		l.visible = opts.get("lighting",1)>0 or l.position.x>0
	for l in lights:
		l.visible = opts.get("lighting",1)>0 or absf(l.position.z)<6

func update_reflections(customer,pet):
	if not opts.reflection or not rain.visible: return
	var hidden = Vector3(0,-50,0)
	var person = is_instance_valid(customer) and customer.is_visible_in_tree()
	pavement.set_shader_parameter("shopper",customer.body.global_position+Vector3.UP*1.08 if person else hidden)
	pavement.set_shader_parameter("shopper_head",customer.face.global_position if person and customer.face.visible and customer.face.scale.y>.01 else hidden)
	var companion = is_instance_valid(pet) and pet.is_visible_in_tree()
	pavement.set_shader_parameter("pet",pet.torso.global_position if companion else hidden)
	pavement.set_shader_parameter("pet_head",pet.head.global_position if companion else hidden)

func animate(dt,t,wet,power,open):
	if power!=last_power:
		last_power = power
		pavement.set_shader_parameter("circuit",power)
		for beam in powered_haze:
			beam.visible = power>0.
			beam.material_override.set_shader_parameter("circuit",power)
	door.position.x = move_toward(door.position.x,1.94 if open else 0.,dt*3.)
	if opts.reflection: pavement.set_shader_parameter("door_x",door.position.x)
	if rain.visible!=wet:
		pavement.set_shader_parameter("rain",wet)
		if moon_fog: moon_fog.set_shader_parameter("moisture",1. if wet else .62)
	rain.visible = wet
	rain.position.y = -fmod(t*7.,7.)
	ceiling_tubes.visible = power>0.
	for l in lamps:
		l.light_energy = (1.025)*power

	quarter.animate(t)
	loose.rotation.z = .157+.026*sin(t*2.7)
	for i in tubes.size():
		var a = fmod(t+i*1.17,4.19)
		var pulse = (.61+.39*sin(a*2.99)) if opts.flashes else (.06 if a<.17 or (a>.29 and a<.34) or (a>3.32 and a<3.51) else 1.)
		tubes[i].modulate = Color("553228").lerp(Color("ffd994"),pulse)
		lights[i].light_energy = .83+.79*pulse

	if opts.reflection and wet:
		pavement.set_shader_parameter("flicker",Vector2(tubes[0].modulate.r,tubes[1].modulate.r))

func add_moon_fog():
	if not sky_noise:
		var noise = FastNoiseLite.new()
		noise.seed = 503
		noise.frequency = .036
		noise.fractal_octaves = 5
		sky_noise = ImageTexture.create_from_image(noise.get_seamless_image(256,256))
	var plane = MeshInstance3D.new()
	plane.mesh = QuadMesh.new()
	plane.mesh.size = Vector2(2,2)
	plane.extra_cull_margin = 160.
	plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	moon_fog = ShaderMaterial.new()
	moon_fog.shader = preload("res://world/moon_fog.gdshader")
	moon_fog.render_priority = -20
	moon_fog.set_shader_parameter("clouds",sky_noise)
	moon_fog.set_shader_parameter("samples",60 if opts.lighting==2 else 28)
	plane.material_override = moon_fog
	add_child(plane)

func shaft(top:Vector3, bottom:Vector3, width:float, color:String, energy:float):
	var cylinder = CylinderMesh.new()
	cylinder.radial_segments = 24
	cylinder.top_radius = .14
	cylinder.bottom_radius = width
	cylinder.height = top.distance_to(bottom)
	cylinder.cap_top = true
	cylinder.cap_bottom = true
	var node = MeshInstance3D.new()
	node.mesh = cylinder
	node.position = (top+bottom)*.5
	node.quaternion = Quaternion(Vector3.UP,(top-bottom).normalized())
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var haze = ShaderMaterial.new()
	haze.shader = preload("res://world/haze.gdshader")
	haze.set_shader_parameter("tint",Color(color))
	haze.set_shader_parameter("strength",energy)
	haze.set_shader_parameter("radius",width)
	haze.set_shader_parameter("length_m",cylinder.height)
	haze.set_shader_parameter("samples",32 if opts.lighting==2 else 14)
	node.material_override = haze
	add_child(node)
	return node

func add_haze():
	if not opts.fog or opts.lighting==0: return
	add_moon_fog()
	for x in [-3.,1.,5.]:
		for z in [-4.,1.]:
			powered_haze.append(shaft(Vector3(x,3.32,z),Vector3(x-.27,.01,z+.15),1.72,"b2d8d0",.105))
	for point in SERVICE_LIGHTS:
		powered_haze.append(shaft(point,point+Vector3(-.47,-3.11,-.66),1.52,"96e1ea",.24))
	shaft(Vector3(4.53,1.76,-2.16),Vector3(3.42,.03,-2.06),1.23,"ffad58",.18)
	shaft(Vector3(2.42,2.78,-9.66),Vector3(2.42,0,-10.54),1.85,"83eaff",.32)
	for x in [15.34,21.88]:
		for z in [2.81,7.91]:
			shaft(Vector3(x,4,z),Vector3(x,.09,z),1.71,"8ae6ff",.21)
	for x in [-9.3,9.3]:
		shaft(Vector3(x,6.34,8.5),Vector3(x,.02,8.5),2.6,"c1d9e8",.125)
	for x in [-25,-9,9,25]:
		shaft(Vector3(x,5.29,16.18),Vector3(x,.02,16.18),2.3,"b4d7f0",.13)
	for x in [-2.4,-.14,4.72]:
		shaft(Vector3(x,2.77,4.8),Vector3(x,.12,5.33),1.35,"ffcf93",.2)
	for x in [-3.35,-1.7,1.95,3.54]:
		shaft(Vector3(x,2.31,3.95),Vector3(x-.85,.02,.57),.88,"86cdff",.26)
	shaft(Vector3(-16,2.66,24.64),Vector3(-16,.04,24.24),1.68,"84efff",.37)
