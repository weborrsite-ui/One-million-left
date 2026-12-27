extends "res://world/kit.gd"

# A self-contained, unlit stage below the store. Only one rig is drawn.
const PIT = Vector3(0,-64,0)
const INK = "!030305"
const BONE = "dac796"
const SKIN = "b9ac92"
const TAR = "322d39"
const WAX = "!fff2ca"
const RED = "!ff4c29"
const ICE = "!bcfff4"
const LENS = "!ffbf49"
const SHELL = "415059"
const RUST = "903d23"
const TEAL = "307678"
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
var shriek
var shriek_level = 0.
var lids
var focus
var wings = []
var tendrils = []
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
var gaze = []
var eyes = []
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

func eye(parent,at,r,lamp,slit=false):
	var g = group(parent,at)
	oval(g,Vector3.ZERO,Vector3(2.32,2.12,.80)*r,INK)
	oval(g,Vector3(0,0,.29)*r,Vector3(1.61,1.56,.63)*r,"43343a")
	oval(g,Vector3(0,0,.54)*r,Vector3(1.17,1.17,.33)*r,lamp)
	var pupil = oval(g,Vector3(0,0,.72)*r,Vector3(.32 if slit else .66,1.07 if slit else .71,.12)*r,INK)
	eyes.append([pupil,pupil.scale,r])
	oval(g,Vector3(-.20,.245,.82)*r,Vector3(.23,.23,.09)*r,"!ffffff")
	return g

func mouth(parent,pos,span,count,fang,metal=false):
	# A dark expanding throat behind independently hinged upper and lower teeth.
	var g = group(parent,pos)
	var throat = oval(g,Vector3(0,-.055,0),Vector3(span*1.10,.23,.115),INK)
	var jaw = group(g)
	var upper = group(g)
	var paint = ICE if metal else BONE
	for i in count:
		var s = (i+.5)*2./count-1.
		var x = s*span*.5
		var y = s*s*span*.138
		var z = .076-s*s*.065
		var width = span/count
		var l = fang*(.84+.19*sin(i*82.)+.29*pow(absf(s),2))
		var a = Vector3(x,y+.033,z)
		var b = Vector3(x,-.031+y,z)
		rod(upper,a,a+Vector3(-x*.075,-l,.031),width*.91,paint,not metal)
		rod(jaw,b,b+Vector3(-x*.042,l*.81,.022),width*.83,paint,not metal)
		if not metal:
			oval(upper,a,Vector3(width,.042,.044),"462022")
			oval(jaw,b,Vector3(width,.04,.044),"361e24")
	batch(upper)
	batch(jaw)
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

func grin(g):
	oval(g,Vector3(0,.092,-.069),Vector3(1.09,1.27,.68),TAR)
	oval(g,Vector3(0,.105,0),Vector3(.854,.913,.57),SKIN)
	oval(g,Vector3(0,-.106,.084),Vector3(.732,.531,.441),SKIN)
	for s in [-1,1]:
		var cheek = Vector3(.282*s,-.067,.20)
		oval(g,cheek,Vector3(.215,.273,.167),SKIN).rotation.z = -.48*s
		eye(g,Vector3(.184*s,.092,.259),.157,WAX).rotation.z = s*.23
		for i in 4:
			var a = Vector3(s*(.096+.049*i),-.01,.286)
			rod(g,a,a+Vector3(s*.004,-.055-.067*abs(sin(i*11.)),.015),.013,INK,true)
		for j in 9:
			var a = Vector3(.45*s,.37-j*.07,.016)
			var b = a+Vector3((.15+.095*cos(j*4.))*s,-.34,.046)
			rod(g,a,b,.149,TAR,true)
		rod(g,Vector3(.034*s,-.06,.319),Vector3(.056*s,-.095,.322),.033,INK)
		rod(g,Vector3(.031*s,.216,.283),Vector3(.255*s,.278,.219),.021,INK,true)
	var crack = [Vector3(-.026,.513,.122),Vector3(.061,.423,.216),Vector3(-.055,.33,.265),Vector3(.048,.293,.277),Vector3(.018,.155,.312)]
	for i in 4: rod(g,crack[i],crack[i+1],.012,INK)
	return mouth(g,Vector3(0,-.203,.304),.649,17,.133)

func receiver(g):
	channel_label = sign_text(g,"",Vector3(0,.296,.277),.099,"ff7146")
	box(g,Vector3.ZERO,Vector3(1.236,.89,.39),"464642")
	box(g,Vector3(0,0,.193),Vector3(1.169,.815,.072),"202425")
	box(g,Vector3(0,0,.236),Vector3(1.065,.711,.024),"!082323")
	for i in 27:
		box(g,Vector3(0,.335-i*.025,.251),Vector3(1.046,.006,.003),"!1c4641")
	for s in [-1,1]:
		rod(g,Vector3(s*.147,.43,0),Vector3(.529*s,.85,0),.021,SHELL)
		for j in 3:
			oval(g,Vector3(.57*s,.302-.198*j,.238),Vector3(.048,.048,.03),BONE if j!=2 else RED)
		eye(g,Vector3(.227*s,.135,.271),.147,ICE,true)
		for i in 7:
			var x = s*(.33-.04*i)
			box(g,Vector3(x,.028,.28),Vector3(.013,.18*abs(sin(i*7.2)),.016),"!799a8f")
		for i in 3:
			var a = Vector3(s*.54,.047*i,0)
			var b = a+Vector3(s*(.27+.067*i),.32-i*.19,-.091)
			rod(g,a,b,.037,SHELL)
			rod(g,b,b+Vector3(s*.23,-.242,.069),.038,SHELL)
	return mouth(g,Vector3(0,-.086,.301),.779,19,.103,true)

func swarm(g):
	oval(g,Vector3.ZERO,Vector3(.76,.952,.631),SHELL)
	oval(g,Vector3(0,.19,.067),Vector3(.706,.568,.525),TAR)
	for s in [-1,1]:
		eye(g,Vector3(s*.176,.12,.277),.159,LENS,true)
		for i in 3:
			eye(g,Vector3(s*(.113+.089*i),.337-.042*i,.238),.057,RED)
		var feeler = Vector3(s*.216,.372,.122)
		rod(g,feeler,feeler+Vector3(.33*s,.43,0),.037,SHELL,true)
		for i in 6:
			var a = feeler+Vector3(.048*s,.062,0)*i
			rod(g,a,a+Vector3(s*.113,.046,.02),.019,BONE,true)
		var wing = group(g,Vector3(.251*s,.06,-.13))
		wings.append(wing)
		for i in 7:
			var off = .47-i*.141
			oval(wing,Vector3(.42*s,off*.57,-.04*i),Vector3(1.16-abs(off)*.48,.21,.108),RUST if i%2 else BONE).rotation.z = s*off
		for i in 3:
			var a = Vector3(.296*s,-.086-i*.066,.104)
			var b = a+Vector3((.228-i*.042)*s,-.21,.154)
			rod(g,a,b,.088,SHELL)
			rod(g,b,b+Vector3(-s*.203,-.249,.14),.106,BONE,true)
		batch(wing)
	return mouth(g,Vector3(0,-.09,.321),.39,12,.134)

func antlers(g):
	oval(g,Vector3(0,.129,0),Vector3(.846,.741,.561),BONE)
	oval(g,Vector3(0,-.123,.186),Vector3(.446,.529,.479),BONE)
	for s in [-1,1]:
		var root = Vector3(.235*s,.316,0)
		for i in 4:
			var b = root+Vector3(s*(.163-.025*i),.082+i*.032,-.059)
			rod(g,root,b,.116-.016*i,BONE)
			rod(g,b,b+Vector3(-.031*s,.24+i*.034,.054),.073,BONE,true)
			root = b
		eye(g,Vector3(.224*s,.099,.242),.159,RED,true).rotation.z = s*.33
		rod(g,Vector3(.133*s,.20,.303),Vector3(.383*s,.332,.147),.083,SKIN,true)
		oval(g,Vector3(.084*s,-.188,.407),Vector3(.078,.132,.068),INK).rotation.z = .372*s
		for i in 3:
			rod(g,Vector3(.26*s,-.026,.178-i*.084),Vector3(.411*s,-.293,.266-i*.062),.102,BONE,true)
		rod(g,Vector3(.031*s,.183,.309),Vector3(0,.465,.128),.022,INK,true)
	return mouth(g,Vector3(0,-.318,.34),.425,10,.149)

func iris(g):
	oval(g,Vector3.ZERO,Vector3(1.012,.972,.582),TAR)
	oval(g,Vector3(0,0,.097),Vector3(.883,.874,.584),BONE)
	focus = group(g,Vector3(0,0,.369))
	oval(focus,Vector3.ZERO,Vector3(.582,.582,.126),INK)
	oval(focus,Vector3(0,0,.041),Vector3(.521,.521,.098),"!c53619")
	for i in 52:
		var d = Vector3(sin(i*TAU/52),cos(i*TAU/52),0)
		var a = d*(.103+.061*abs(sin(i*39)))+Vector3(0,0,.096)
		rod(focus,a,d*.255+Vector3(0,0,.071),.016,LENS if i%3 else INK,true)
	lids = oval(focus,Vector3(0,0,.123),Vector3(.285,.384,.088),INK)
	oval(focus,Vector3(-.091,.132,.17),Vector3(.071,.064,.021),WAX)
	oval(focus,Vector3(-.134,.064,.165),Vector3(.028,.03,.021),WAX)
	for i in 12:
		var angle = TAU*i/12
		var root = group(g,Vector3(.391*cos(angle),.391*sin(angle),0))
		tendrils.append(root)
		var a = Vector3(.188,.03,.075)
		rod(root,Vector3.ZERO,a,.115,TAR)
		rod(root,a,Vector3(.352,.18,.198),.083,SHELL,true)
		if i%2==0: eye(root,Vector3(.176,.038,.115),.091,RED)
		else: rod(root,a,Vector3(.05,.21,.326),.062,SKIN,true)
	return []

func hound(g):
	oval(g,Vector3(0,.146,-.04),Vector3(1.02,1.023,.702),TAR)
	oval(g,Vector3(0,.014,.219),Vector3(.736,.73,.583),"503942")
	oval(g,Vector3(0,-.013,.418),Vector3(.493,.326,.403),BONE)
	oval(g,Vector3(0,.032,.601),Vector3(.306,.204,.126),INK)
	for side in [-1,1]:
		var s = float(side)
		var base = Vector3(s*.31,.379,-.064)
		var tip = base+Vector3(s*.26,.571,-.11)
		rod(g,base,tip,.412,TAR,true)
		rod(g,base+Vector3.BACK*.104,tip+Vector3.BACK*.055,.263,"94363a",true)
		eye(g,Vector3(.264*s,.182,.34),.141,RED,true).rotation.z = .42*s
		rod(g,Vector3(.147*s,.244,.421),Vector3(.439*s,.413,.18),.08,SKIN,true)
		oval(g,Vector3(.083*s,.045,.66),Vector3(.041,.045,.012),"!442934")
		for i in 8:
			var a = Vector3(s*(.384+.036*sin(i)),.31-i*.073,.11)
			rod(g,a,a+Vector3(s*(.24+.06*sin(i*3)),-.25,.04),.17,TAR,true)
		for j in 3:
			var a = Vector3(s*.195,-.015-.037*j,.564)
			rod(g,a,a+Vector3(.322*s,.036-j*.069,-.041),.008,BONE,true)
		rod(g,Vector3(s*.238,-.106,.544),Vector3(s*.201,-.46,.63),.116,BONE,true)
	return mouth(g,Vector3(0,-.194,.509),.618,15,.126)

func fracture(g):
	oval(g,Vector3(0,.068,-.174),Vector3(.83,.94,.363),INK)
	for s in [-1,1]:
		var plate = group(g)
		plates.append(plate)
		oval(plate,Vector3(.039*s,.098,.024),Vector3(.545,.937,.539),"aaa88e")
		oval(plate,Vector3(.06*s,.352,-.048),Vector3(.593,.526,.569),TAR)
		eye(plate,Vector3(.016*s,.144,.284),.161,WAX,true)
		rod(plate,Vector3(-.096*s,.213,.312),Vector3(.186*s,.302,.227),.047,TAR,true)
		for j in 14:
			var a = Vector3((-.127+.022*cos(j*3.))*s,.47-j*.047,.218)
			var b = a+Vector3(-s*(.121+.03*sin(j*4.)),-.054,.024)
			rod(plate,a,b,.042,BONE if j%3 else "86342b",true)
			var stain = Vector3(.069*s,.017-j*.015,.285)
			box(plate,stain,Vector3(.041,.017,.024),"!831a1f")
		batch(plate)
	eye(g,Vector3(.0,.188,.064),.148,RED,true)
	return mouth(g,Vector3(0,-.145,.31),.827,23,.139)

func crawler(g):
	oval(g,Vector3(0,.118,0),Vector3(1.16,.956,.627),"bdc6b6")
	oval(g,Vector3(0,.056,.11),Vector3(.963,.669,.487),TAR)
	for s in [-1,1]:
		for i in 3:
			var a = Vector3(s*(.125+.141*i),.134+.106*sin(i*1.7),.333-.057*i)
			eye(g,a,.139-i*.021,ICE,true)
		for j in 4:
			var start = Vector3(s*.39,.27-j*.097,0.)
			var elbow = Vector3(s*(1.09+.18*sin(j*2.)),.811-j*.41,.212)
			rod(g,start,elbow,.103,SKIN)
			oval(g,elbow,Vector3.ONE*.15,TAR)
			rod(g,elbow,Vector3(s*(.659+j*.066),.224-j*.307,.586),.114,BONE,true)
		rod(g,Vector3(.304*s,-.043,.283),Vector3(.189*s,-.525,.391),.133,"c0bea4",true)
	return mouth(g,Vector3(0,-.108,.33),.486,14,.123)

func build():
	visible = false
	position = PIT
	quality = 2
	actor = group(self)
	for family_id in 8:
		eyes = []
		var form = group(actor)
		roots.append(form)
		form.visible = false
		match family_id:
			0: rigs.append(grin(form))
			1: rigs.append(receiver(form))
			2: rigs.append(swarm(form))
			3: rigs.append(antlers(form))
			4: rigs.append(iris(form))
			5: rigs.append(hound(form))
			6: rigs.append(fracture(form))
			7: rigs.append(crawler(form))
		batch(form)
		gaze.append(eyes)
	for side in [-1,1]: fingers(side)
	box(self,Vector3(0,0,-6),Vector3(24,16,.1),"!07080c")
	halo = group(self,Vector3(0,0,-4.1))
	for i in 60:
		var a = i*TAU/60
		var dir = Vector3(cos(a),sin(a),0)
		var end = dir*(4.25+.8*sin(i*32))
		rod(halo,end,dir*(.73+.68*abs(sin(i*7))),.11,"!4e1813" if i%3 else "!154149",true)
	batch(halo)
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
	if not struck and t>=cue_time:
		struck = true
		attack = sound.hit(family,variant,mild)
		attack_level = attack.volume_db
	if not mild and pressure==null and t>=hit_time-.012:
		pressure = sound.play("impact"+str((family+variant)%4),"Scare",1.+.037*variant,-6.)
	if not mild and echo==null and t>=repeat_time:
		var tail = ["knock","short_circuit","chatter","splinter","void","growl","knock","chatter"][family]
		echo = sound.play(tail,"Scare",.72+.1*variant,-13.)
	# A second accent lands as the jaw opens. The soft mode omits it.
	if not mild and family in [0,3,5,6,7] and shriek==null and t>=hit_time-.058:
		shriek_level = -2.5 if family in [0,6] else -5.
		var pitch = [1.13,1.,1.,.65,1.,.56,.86,1.32][family]+.035*variant
		shriek = sound.play("shriek","Scare",pitch,shriek_level)
	# Leave a clean gap for the confirmation chime, even for long samples.
	var fade = 56.*smoothstep(length-.21,length-.035,t)
	if is_instance_valid(shriek) and shriek.bus=="Scare":
		shriek.volume_db = shriek_level-fade
	if is_instance_valid(attack) and attack.bus=="Scare":
		attack.volume_db = attack_level-fade
	if is_instance_valid(echo) and echo.bus=="Scare": echo.volume_db = -13.-fade
	if is_instance_valid(pressure) and pressure.bus=="Scare": pressure.volume_db = -6.-fade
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
	var goal = [1.152,1.255,1.261,1.37,1.33,1.48,1.29,1.34][family]
	var z = lerpf(3.43,goal,ease)+.13*surge+2.31*pull
	var twist = .077*sin(t*8.+family)+surge*.225
	var second = 0. if mild else slam
	if not caught: z -= .18*smoothstep(.22,.88,after)
	var x = fall.x*(1.-ease)+.044*sin(13.*t)*ease
	var y = fall.y*(1.-ease)+bob-.045*pull
	if not mild:
		var hand = -1. if variant%2==0 else 1.
		z += feint*[.34,.08,.51,1.24][variant]-.145*impact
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
	for pupil in gaze[family]:
		var radius = pupil[2]
		pupil[0].scale = pupil[1]*(1. if mild else .59+.84*impact+.31*feint)
		pupil[0].position.x = 0. if mild else radius*clampf(-x*.41+.144*feint,-.23,.23)
	if family!=4:
		var pieces = rigs[family]
		var open = (.054 if mild else .198)*ease*(1.-.52*retreat)
		open += [1.,.04,1.,.56,0.,.78,.53,1.][family]*.047*abs(sin(t*(32. if family==2 else 13.)))
		if not mild:
			open = open*(1.-.77*feint)+.087*impact
			open += .026*sin(after*71.)*slam
		pieces[0].position.y = -.116-open
		pieces[0].rotation.x = -.61*open
		pieces[1].position.y = -.054-open*.43
		pieces[1].scale.y = .221+open
	if family==6:
		for i in 2:
			var side = i*2-1
			var gape = .04 if mild else .083*impact+.082*second+.035*sin(after*16.)
			plates[i].position = Vector3(side*(.226+gape),side*.051*sin(after*8.),.028)
			plates[i].rotation.z = -side*(.092+gape)
	if family==2:
		for i in 2:
			wings[i].rotation.y = (1-2*i)*(.51+.42*sin(t*(7. if mild else 24.)))
			wings[i].rotation.z = (1-2*i)*.15*cos(t*16.)
	if family==4:
		focus.position.x = .069*sin(t*8.)*(1.-impact)
		focus.position.y = .043*cos(t*12.)
		lids.scale.x = .068+.23*impact+.028*sin(21.*t)
		for i in tendrils.size():
			tendrils[i].rotation.z = i*TAU/12+t*.28+sin(i+10.*t)*.17
			tendrils[i].rotation.y = -.38*sin(t*8.+i)
	for i in 2:
		var s = -1 if i==0 else 1
		var claw = wrists[i]
		claw.visible = not mild and family!=4
		var reach = smoothstep(hit_time-.082+i*.041,hit_time+.099+i*.041,t)+.17*slam-.27*feint
		claw.position = Vector3(s*(1.59-.913*reach+.109*surge+.23*pull),-.39+.191*reach+.062*sin(t*12.+i),-1.6+.719*reach-.91*pull)
		claw.rotation = Vector3(.34*surge,-s*.32,s*(.42+.138*sin(11.*t)))
	halo.rotation.z = .14*t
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
	stage.film.set_shader_parameter("panic",amount if options.warp else 0.)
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
	if is_instance_valid(shriek) and shriek.bus=="Scare": shriek.stop()
	shriek = null
	active = false
	visible = false
	damage_label = null
	for key in ["tape","black","dread","panic","splash","strike","shutter"]:
		stage.film.set_shader_parameter(key,0.)
