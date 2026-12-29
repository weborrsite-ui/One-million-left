extends "res://world/kit.gd"

const Route = preload("res://game/route.gd")
const SKIN = ["dba882","9e6852","734b39","e9b894","ba7856","f0cfa5"]
const HAIR = ["2e231e","211e21","ac834e","7f4630","bcb8b3","5a4232"]
const COATS = ["4b6957","974734","466179","a98542","664e64","6f5f4c","555154","648080"]
var complexion
var locks
var head_mark
var manifestation
var body
var face
var arms = []
var feet = []
var eyes = []
var portrait = preload("res://world/portrait.gd").new()
var fear = 0.
var threatened = false
var cooldown = 0.
var protest = 0.
var phrase = 0
var bag
var profile
var base_scale
var move_speed
var shadow
var path = []
var phase = 0.
var at_till = false
var pause = 0.

func create(data,model):
	profile = data
	quality = model
	var r = RandomNumberGenerator.new()
	r.seed = int(data.seed)
	var shade = data.get("skin",r.randi()%6)
	var skin = SKIN[shade]
	var hair = HAIR[data.get("hair",r.randi()%6)]
	complexion = skin
	locks = hair
	var coat = COATS[r.randi()%8]
	var cut = r.randi()%6
	var trousers = ["303742","453e3b","424b58","35342f"][r.randi()%4]
	move_speed = Route.speed(r,data.level)
	base_scale = Vector3(r.randf_range(.85,1.12),r.randf_range(.95,1.09),1)
	body = group(self)
	body.scale = base_scale
	if data.id==21:
		head_mark = group(body)
		preload("res://world/traces.gd").paint(self,head_mark)
		head_mark.visible = false
	shadow = oval(self,Vector3(0,.007,0),Vector3(.68,.009,.52),"11151be8")
	oval(body,Vector3(0,1.15,0),Vector3(.53,.73,.32),coat)
	box(body,Vector3(0,1.08,0),Vector3(.442,.51,.264),coat)
	box(body,Vector3(0,1.13,-.154),Vector3(.019,.54,.017),"292623")
	drum(body,Vector3(0,1.48,0),Vector3(.17,.24,.17),skin)
	drum(body,Vector3(0,1.413,0),Vector3(.36,.1,.33),coat)
	if r.randi()%3==0:
		box(body,Vector3(-.122,1.27,-.148),Vector3(.118,.107,.026),"d4b67a")
	var trim = ["423633","222d37","584139","27232a"][int(data.seed)%4]
	for j in 5:
		drum(body,Vector3(.016,.966+j*.091,-.17),Vector3(.021,.017,.021),"b89970").rotation.x = PI*.5
	for s in [-1,1]:
		box(body,Vector3(s*.126,1.029,-.148),Vector3(.129,.031,.023),trim).rotation.z = s*.34
		box(body,Vector3(s*.093,1.363,-.141),Vector3(.086,.177,.058),coat).rotation.z = s*-.46
		if cut in [1,5]: box(body,Vector3(s*.098,1.296,-.181),Vector3(.012,.221,.016),"ded3b0")
	face = group(body,Vector3(0,1.65,-.018))
	var width = r.randf_range(.303,.36)
	face.add_child(portrait)
	portrait.build(width,skin,[0,1,2,0,1,0][shade],int(data.seed/17)%3)
	oval(face,Vector3(0,.15,.022),Vector3(width+.025,.176,.33),hair)
	oval(face,Vector3(0,-.002,.097),Vector3(width,.34 if cut!=1 else .59,.195),hair)
	if cut==2 or data.special:
		drum(face,Vector3(0,.156,0),Vector3(.39,.162,.384),coat)
		oval(face,Vector3(0,.09,-.145),Vector3(.367,.039,.266),coat)
	elif cut==3:
		for i in 7:
			oval(face,Vector3(sin(i)*.138,.144,cos(i)*.114),Vector3(.169,.173,.155),hair)
	elif cut==4:
		oval(face,Vector3(0,.197,.09),Vector3(.304,.203,.23),hair)
	if data.special:
		oval(body,Vector3(0,1.41,-.04),Vector3(.49,.2,.4),"b68641")
	var arch = r.randf_range(-.24,.24)
	for s in [-1,1]:
		oval(face,Vector3(s*.159,-.035,.005),Vector3(.065,.106,.056),skin)
		if cut==1:
			oval(face,Vector3(s*.16,-.059,.024),Vector3(.075,.36,.19),hair)
		var eye = group(face,Vector3(.068*s,.013,-.15))
		eyes.append(eye)
		oval(eye,Vector3.ZERO,Vector3(.067,.034,.022),"dcc7ac")
		oval(eye,Vector3(0,0,-.011),Vector3(.024,.03,.008),"211c18")
		box(eye,Vector3(0,.036,.001),Vector3(.076,.014,.017),hair).rotation.z = arch*s
		var arm = group(body,Vector3(.28*s,1.336,0))
		arms.append(arm)
		oval(arm,Vector3(0,-.206,0),Vector3(.17,.56,.196),coat)
		drum(arm,Vector3(0,-.39,0),Vector3(.137,.25,.145),coat)
		drum(arm,Vector3(0,-.473,0),Vector3(.149,.067,.153),trim)
		drum(arm,Vector3(0,-.418,0),Vector3(.148,.018,.155),"a48e67" if cut%2 else trim)
		oval(arm,Vector3(-s*.051,-.545,-.047),Vector3(.06,.099,.063),skin)
		oval(arm,Vector3(0,-.556,0),Vector3(.105,.181,.126),skin)
		var leg = group(body,Vector3(.124*s,.845,0))
		feet.append(leg)
		drum(leg,Vector3(0,-.382,0),Vector3(.198,.753,.204),trousers)
		box(leg,Vector3(0,-.808,-.042),Vector3(.188,.054,.293),trim)
		for j in 3:
			box(leg,Vector3(0,-.693,-.099-j*.024),Vector3(.096,.012,.014),"746452")
		oval(leg,Vector3(0,-.76,-.044),Vector3(.218,.163,.336),"211f22")
	bag = group(arms[0],Vector3(-.057,-.64,0))
	box(bag,Vector3(0,-.161,0),Vector3(.286,.351,.361),"b58a54")
	for s in [-1,1]:
		box(bag,Vector3(0,.032,s*.091),Vector3(.016,.16,.026),"ccb28d")
	bag.visible = false
	position = Route.START
	path = Route.points(data)
	if data.ready:
		arrive()

func arrive():
	path.clear()
	position = Route.COUNTER
	bag.visible = true
	rotation.y = 0
	at_till = true
	profile.ready = true

func react(dt,targeted):
	cooldown = maxf(0.,cooldown-dt)
	protest = maxf(0.,protest-dt)
	var speak = targeted and not threatened and cooldown<=0.
	threatened = targeted
	fear = move_toward(fear,1. if targeted else 0.,dt*(5. if targeted else .85))
	if speak:
		protest = 2.45
		cooldown = 5.
		phrase = (phrase+1)%3
	return speak

func travel(dt):
	if at_till or threatened:
		return false
	if pause>0:
		pause -= dt
		return false
	var delta = path.front()-position
	rotation.y = lerp_angle(rotation.y,atan2(-delta.x,-delta.z),minf(dt*8.,1))
	position = position.move_toward(path.front(),move_speed*dt)
	if position.distance_to(path.front())<.01:
		path.pop_front()
		if position.z<0 and not bag.visible:
			bag.visible = true
			pause = 1.4+profile.mood*.23
			rotation.y = PI*.5
		if path.is_empty():
			arrive()
			return true
	return false

func pose(dt, effect=-1, speaking=false):
	var walking = not threatened and not at_till and pause<=0.
	phase += dt*(move_speed if walking else 1.)
	var swing = sin(phase*(5.2+.22*profile.mood))*.48 if walking else 0.
	var pulse = sin(phase*3)
	if manifestation:
		manifestation.visible = false
		face.visible = true
		face.position.y = 1.65
		for foot in feet: foot.visible = true
		for arm in arms: arm.visible = true
	body.position.x = 0.
	body.position.y = absf(swing)*.065 if walking else pulse*.006
	body.rotation = Vector3.ZERO
	body.scale = base_scale
	face.rotation = Vector3(.045*sin(phase*1.6)+(.09 if profile.mood==2 else 0.),.13*sin(phase*.96),0)
	face.scale = Vector3.ONE
	var tremor = sin(phase*49.)+.42*sin(phase*73.)
	body.position.x += fear*.008*tremor
	face.rotation.z += fear*.022*tremor
	face.rotation.x -= fear*.08
	portrait.face_material.set_shader_parameter("blink",float(fmod(phase+profile.mood*.69,4.21)<.098))
	portrait.face_material.set_shader_parameter("speech",absf(sin(phase*19)) if speaking else 0.)
	portrait.face_material.set_shader_parameter("fear",fear)
	portrait.face_material.set_shader_parameter("clock",phase)
	for i in 2:
		var s = -1 if i==0 else 1
		feet[i].rotation.x = s*swing
		arms[i].rotation = Vector3(-s*swing*.65,0,s*.077)
		arms[i].scale = Vector3.ONE
		arms[i].rotation.x += fear*(.34+.055*tremor)
		eyes[i].visible = effect>=12 and effect<=15 and effect%2==i
		eyes[i].scale = Vector3.ONE
		if fmod(phase+profile.mood*.69,4.21)<.098: eyes[i].scale.y = .16
		if not walking: arms[i].rotation.x += .048*sin(phase*2.5+i)
	bag.rotation.x = -.52*arms[0].rotation.x+.043*sin(phase*4.)
	visible = true
	if head_mark: head_mark.visible = effect==21
	shadow.visible = true
	if effect<0:
		return
	var variant = effect%4
	var side = -1 if variant%2 else 1
	var amount = [1.,1.,.69,.69][variant]
	var wobble = 1.+.13*sin(phase*(variant+3))
	match effect/4:
		0: face.rotation.z = side*amount*1.82*wobble
		1: face.scale = [Vector3(2.5,1,1),Vector3(1,2.3,1),Vector3(2,.52,1),Vector3(.37,1.55,1)][variant]
		2:
			arms[variant%2].rotation.z = side*(-2.66 if variant<2 else -1.72)*wobble
			arms[variant%2].scale.y = 1.9
		3:
			eyes[variant%2].scale = Vector3(2.5,3.8,1) if variant<2 else Vector3(.8,6.,1.)
		4: body.position.x = side*amount*.46*signf(sin(phase*(2+variant)))
		5:
			if variant==0:
				visible = false
			elif variant==1:
				face.scale = Vector3.ZERO
			elif variant==2:
				body.rotation.y = PI
			else:
				body.scale.x *= 2.45

func unload(amount):
	if at_till and amount>0.:
		arms[1].rotation.x += 1.55*amount
		body.rotation.x = -.105*amount
