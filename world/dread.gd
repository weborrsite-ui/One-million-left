extends "res://world/kit.gd"

# A self-contained, shader-lit stage below the store. Only one rig is drawn.
const PIT = Vector3(0,-64,0)
const INK = "!030305"
const BONE = "dac796"
const TAR = "161113"
const SHELL = "415059"
const Nightmare = preload("res://world/nightmare.gd")
const FACES = [0,1,3,2,1,0,2,3]
var faces = []
var enamel = ShaderMaterial.new()
const ENTER = [Vector3(-1.25,-.42,.51),Vector3(1.34,.33,-.55),Vector3(.1,1.3,2.77),Vector3(0,-1.15,.06)]
const STRIKE = [.265,.385,.31,.466]
const BURST = [.092,.134,.107,.081]
const I = preload("res://game/indicator.gd")
const SFX_LEAD = [.28,.24,.21,.08,.055,.28,.08,.21]
var plates = []
var channel_label
var source = -1
var blood = false
var rigs = []
var roots = []
var wrists = []
var actor
var attack
var attack_level = 0.
var accent
var accent_level = 0.
var family = 0
var variant = 0
var length = 0.
var caught = false
var mild = false
var hit_time = 0.
var struck = false
var cue_time = 0.
var damage_label
var halo
var active = false
var pressure
var rush
var echo
var previous_update
var reveal = 0.
var repeat_time = 0.
var entrance_rng = RandomNumberGenerator.new()

func material(paint):
	if paint is Material or paint.begins_with("!"): return super.material(paint)
	if not mats.has(paint):
		var m = ShaderMaterial.new()
		m.shader = preload("res://world/dread.gdshader")
		m.set_shader_parameter("tint",Color(paint))
		mats[paint] = m
	return mats[paint]

func rod(parent,a,b,width,color,taper=false):
	var v = b-a
	var part = piece(parent,3 if taper else 2,(a+b)*.5,Vector3(width,v.length()+.004,width),color)
	part.quaternion = Quaternion(Vector3.UP,v.normalized())
	return part

func mouth(parent,span,count,fang):
	var root = group(parent,Vector3(0,-.158,.26))
	var throat = oval(root,Vector3(0,-.055,0),Vector3(span*1.12,.23,.123),INK)
	var jaw = group(root)
	var upper = group(root)
	for pair in [[upper,-1],[jaw,1]]:
		var row = pair[0]
		var direction = pair[1]
		Nightmare.teeth(row,span,count,fang,direction,enamel)
		for i in count:
			var s = (i+.5)*2./count-1.
			var at = Vector3(s*span*.5,s*s*span*.138-direction*.046,.054-s*s*.065)
			oval(row,at,Vector3(span/count*1.32,.066,.071),"501d22")
		batch(row)
	oval(jaw,Vector3(0,-.076,-.049),Vector3(span*1.08,.194,.249),"493436")
	return [jaw,throat,upper]

func fingers(s):
	var palm = group(self)
	oval(palm,Vector3.ZERO,Vector3(.27,.39,.19),TAR)
	for i in 5:
		var root = Vector3(s*(i-2)*.054,.116-.026*abs(i-2),0)
		var knuckle = root+Vector3(s*(i-2)*.04,.232-.031*abs(i-2),.07)
		var tip = knuckle+Vector3(-s*.105,.138-.046*abs(i-2),.054)
		if i==0:
			root.y = -.05
			knuckle = root+Vector3(-s*.118,.05,.077)
			tip = knuckle+Vector3(-s*.069,.134,.023)
		rod(palm,root,knuckle,.061,TAR)
		oval(palm,knuckle,Vector3(.07,.077,.075),SHELL)
		rod(palm,knuckle,tip,.05,SHELL)
		rod(palm,tip,tip+Vector3(-s*.067,-.084,.093),.048,BONE,true)
		rod(palm,root+Vector3(0,0,.059),Vector3(s*.078,-.151,.06),.016,SHELL)
	rod(palm,Vector3(0,-.13,0),Vector3(s*.29,-.95,-.37),.18,TAR)
	batch(palm)
	wrists.append(palm)

func human(form,id):
	var layers = []
	var index = FACES[id]
	oval(form,Vector3(0,.068,-.16),Vector3(1.02,1.19,.55),TAR)
	if id==6:
		for side in [-1,1]:
			var plate = group(form)
			plates.append(plate)
			layers.append(Nightmare.mask(plate,index,side))
	else:
		layers.append(Nightmare.mask(form,index))
	var span = [.61,.53,.63,.58,.52,.65,.63,.59][id]
	if id!=6: layers.append(Nightmare.cheeks(form,index,span))
	faces.append(layers)
	if id==1:
		channel_label = sign_text(form,"",Vector3(-.59,.374,.21),.056,"ff7146")
	for side in [-1,1]:
		var ear = Vector3(.464*side,.128,.071)
		oval(form,ear,Vector3(.155,.312,.138),"573837")
		oval(form,ear+Vector3(0,0,.048),Vector3(.099,.202,.075),"271519")
		for i in 12:
			var a = Vector3(side*(.416+.006*i),.414-i*.018,.047)
			var long = id in [1,4,7]
			rod(form,a,a+Vector3(side*(.045+.04*sin(i)),(-.79 if long else -.24)+.1*cos(i),-.12),.083,TAR,true)
	return mouth(form,span,[13,12,16,11,13,12,15,14][id],[.118,.097,.115,.129,.087,.143,.122,.125][id])

func build():
	visible = false
	position = PIT
	quality = 2
	actor = group(self)
	enamel.shader = preload("res://world/nightmare.gdshader")
	enamel.set_shader_parameter("enamel",true)
	for family_id in 8:
		var form = group(actor)
		roots.append(form)
		form.visible = false
		rigs.append(human(form,family_id))
		batch(form)
	for side in [-1,1]: fingers(side)
	box(self,Vector3(0,0,-6),Vector3(24,16,.1),"!07080c")
	halo = MeshInstance3D.new()
	halo.mesh = QuadMesh.new()
	halo.mesh.size = Vector2(11.,6.)
	halo.position.z = -4.1
	halo.material_override = ShaderMaterial.new()
	halo.material_override.shader = preload("res://world/backlight.gdshader")
	add_child(halo)
	for part in find_children("*","GeometryInstance3D",true,false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func enter(id,success,options,stage,sound,indicator=-1):
	family = int(id/4)
	variant = id%4
	source = indicator
	mild = options.mild
	blood = not mild and (source in [I.SPLIT,I.HALF,I.FLOATING,I.SCRAPES,I.TWO_FACES,I.SKINWALKER] or family in [5,6,7])
	channel_label.text = I.DISPLAY[source-80] if source>=80 and source<100 else ("ERR //" if source==I.HACKER else "REC")
	plates[1].visible = source!=I.HALF
	caught = success
	length = .91 if mild else (1.39 if caught else 1.65)
	previous_update = stage.render_target_update_mode
	hit_time = .36 if mild else STRIKE[variant]+entrance_rng.randf_range(-.034,.035)
	reveal = 0. if mild else hit_time-BURST[variant]-.028
	repeat_time = hit_time+[.51,.345,.455,.605][variant]
	cue_time = maxf(.045,hit_time-SFX_LEAD[family])
	struck = false
	active = true
	visible = true
	for i in roots.size(): roots[i].visible = i==family
	stage.eye.position = PIT
	stage.eye.rotation = Vector3.ZERO
	for key in ["tape","black","dread","panic","splash","strike","shutter"]:
		stage.film.set_shader_parameter(key,0.)
	if not mild:
		# Hold the last rendered view without a GPU readback or a second camera.
		stage.render_target_update_mode = SubViewport.UPDATE_DISABLED
		rush = sound.play("rush","Scare",.32/hit_time,-22.)
	frame(0.,stage,sound,options)

func frame(t,stage,sound,options):
	if not mild and accent==null and t>=cue_time:
		accent = sound.accent(family,variant)
		accent_level = accent.volume_db
	if not struck and t>=hit_time-.025:
		struck = true
		attack = sound.play("jumpscare","Scare",1.,-18. if mild else 0.)
		attack_level = attack.volume_db
	if not mild and pressure==null and t>=hit_time-.012:
		pressure = sound.play("impact"+str((family+variant)%4),"Scare",1.+.037*variant,-13.)
	if not mild and echo==null and t>=repeat_time:
		var tail = ["knock","short_circuit","chatter","splinter","void","growl","knock","chatter"][family]
		echo = sound.play(tail,"Scare",.72+.1*variant,-19.)
	# Leave a clean gap for the confirmation chime, even for long samples.
	var fade = 56.*smoothstep(length-.21,length-.035,t)
	if is_instance_valid(accent) and accent.bus=="Scare":
		accent.volume_db = accent_level-fade
	if is_instance_valid(attack) and attack.bus=="Scare":
		attack.volume_db = attack_level-fade
	if is_instance_valid(echo) and echo.bus=="Scare": echo.volume_db = -19.-fade
	if is_instance_valid(pressure) and pressure.bus=="Scare": pressure.volume_db = -13.-fade
	var ease = smoothstep(hit_time-(.23 if mild else BURST[variant]),hit_time,t)
	var after = maxf(0.,t-hit_time)
	var feint = smoothstep(repeat_time-.236,repeat_time-.087,t)*(1.-smoothstep(repeat_time-.087,repeat_time,t))
	var slam = smoothstep(repeat_time-.088,repeat_time,t)*exp(-maxf(t-repeat_time,0.)*9.)
	var impact = ease*exp(-after*8.5)
	if not mild: impact = maxf(impact,slam*.86)
	var retreat = smoothstep(length-.31,length,t)
	var pull = retreat if caught else 0.
	var fall = ENTER[variant]
	var surge = sin(after*18.)*exp(-after*4.)
	var bob = .054*sin(t*7.+variant)
	var goal = [1.39,1.35,1.39,1.41,1.44,1.39,1.46,1.37][family]
	var z = lerpf(3.43,goal,ease)+.13*surge+2.31*pull
	var twist = .077*sin(t*8.+family)+surge*.225
	var second = 0. if mild else slam
	if not caught: z -= .118*smoothstep(.22,.88,after)
	var x = fall.x*(1.-ease)+.044*sin(13.*t)*ease
	var y = fall.y*(1.-ease)+bob-.045*pull
	if not mild:
		var hand = -1. if variant%2==0 else 1.
		z += feint*[.34,.08,.51,1.24][variant]-.065*impact
		x += hand*(.275*feint-.095*slam)
		y += .07*impact+(.33 if variant==2 else -.086)*feint
		twist += hand*(.115*impact-.29*slam+(.91 if variant==2 else .26)*feint)
		match family:
			0: twist += .34*smoothstep(.094,.128,after)*(1.-slam)
			1: x += .117*feint*signf(sin(after*45.))
			2: y += .069*ease*sin(41.*after)
			3: y -= .186*feint
			4: z -= .145*slam
			5: x += .113*sin(after*24.)*impact
			6: twist += .29*feint
			7: twist -= 1.17*feint
	if mild:
		x = .033*sin(t*4.)
		y = .02
		twist = .05
		z = 2.67-.36*smoothstep(.03,.61,t)
	actor.position = Vector3(x,y,-z)
	actor.rotation = Vector3(.045*sin(11.*t),-.13*x,twist+(0. if mild else fall.z*(1.-ease)))
	var pulse = 0. if mild or options.flashes else impact
	var sweep = 0. if mild else .43*sin(t*5.+variant)
	for mat in faces[family]:
		mat.set_shader_parameter("surge",pulse)
		mat.set_shader_parameter("sweep",sweep)
	enamel.set_shader_parameter("surge",pulse)
	enamel.set_shader_parameter("sweep",sweep)
	enamel.set_shader_parameter("stain",0. if mild else 1.)
	var pieces = rigs[family]
	var open = (.034 if mild else .094)*ease*(1.-.52*retreat)
	open += .027*abs(sin(t*(32. if family==2 else 13.)))
	if not mild:
		open = open*(1.-.77*feint)+.056*impact+.026*sin(after*71.)*slam
	if family!=6: faces[family].back().set_shader_parameter("gape",open)
	pieces[0].position.y = -.109-open
	pieces[0].rotation.x = -.61*open
	pieces[1].position.y = -.054-open*.43
	pieces[1].scale.y = .221+open
	if family==6:
		for i in 2:
			var side = i*2-1
			var gape = 0. if mild else .043*impact+.052*second+.019*absf(sin(after*16.))
			plates[i].position = Vector3(side*(.226+gape),side*.032*sin(after*8.),.028)
			plates[i].rotation.z = -side*(.092+gape)
	for i in 2:
		var s = -1 if i==0 else 1
		var claw = wrists[i]
		claw.visible = not mild and family!=4
		var reach = smoothstep(hit_time-.082+i*.041,hit_time+.099+i*.041,t)+.17*slam-.27*feint
		claw.position = Vector3(s*(1.59-.763*reach+.109*surge+.23*pull),-.39+.191*reach+.062*sin(t*12.+i),-1.6+.719*reach-.91*pull)
		claw.rotation = Vector3(.34*surge,-s*.32,s*(.42+.138*sin(11.*t)))
	halo.material_override.set_shader_parameter("surge",pulse)
	halo.visible = not mild
	var kick = impact if options.shake and not mild else 0.
	stage.eye.rotation = Vector3(.029*kick*sin(52.*t),.043*kick*cos(39.*t),.095*kick*sin(t*34.+variant))
	stage.eye.fov = 62.-kick*5.
	if t<reveal:
		stage.film.set_shader_parameter("light",options.brightness*(1.-.43*smoothstep(0.,reveal,t)))
		return false
	stage.render_target_update_mode = previous_update
	stage.film.set_shader_parameter("tape",1. if (family==1 or I.channel(source)=="camera") and not mild else 0.)
	var amount = 0. if mild else minf(1.,impact+second*.47)
	var light = (.96 if mild else .34+.71*ease)
	if not options.flashes: light += amount*.16
	stage.film.set_shader_parameter("light",options.brightness*light)
	stage.film.set_shader_parameter("dread",.18 if mild else .55+.39*impact)
	stage.film.set_shader_parameter("black",(.43 if mild else .98)*smoothstep(length-.183,length,t))
	stage.film.set_shader_parameter("panic",amount*.09 if options.warp else 0.)
	stage.film.set_shader_parameter("strike",amount if options.warp else 0.)
	stage.film.set_shader_parameter("shutter",0. if mild or options.flashes else (.76 if variant==3 else .22)*feint)
	stage.film.set_shader_parameter("splash",smoothstep(hit_time-.023,hit_time+.41,t) if blood else 0.)
	if is_instance_valid(damage_label):
		damage_label.modulate.a = smoothstep(hit_time,hit_time+.17,t)
	return t>=length

func exit_stage(stage):
	stage.render_target_update_mode = previous_update
	for layer in [rush,pressure,echo]:
		if is_instance_valid(layer) and layer.bus=="Scare": layer.stop()
	rush = null
	pressure = null
	echo = null
	if is_instance_valid(attack) and attack.bus=="Scare": attack.stop()
	attack = null
	if is_instance_valid(accent) and accent.bus=="Scare": accent.stop()
	accent = null
	active = false
	visible = false
	damage_label = null
	for key in ["tape","black","dread","panic","splash","strike","shutter"]:
		stage.film.set_shader_parameter(key,0.)
