extends "res://world/kit.gd"

# Built only for the current visitor. Everything here is freed with that visitor.
const I = preload("res://game/indicator.gd")
const INK = "!0c0a10"
const IVORY = "!f8eaca"
const RED = "!fd4c32"
var id
var head
var twin
var moving = []
var focal
var clock = 0.
var signal_time = 0.
var last_burst = -10.
var signal_strength = 0.

func link(parent,a,b,width,color):
	var d = b-a
	var part = drum(parent,(a+b)*.5,Vector3(width,d.length()+.006,width),color)
	part.quaternion = Quaternion(Vector3.UP,d.normalized())
	return part

func tooth(parent,at,length,width,color):
	var spike = piece(parent,3,at,Vector3(width,length,width),color)
	spike.rotation.z = PI
	return spike

func eye(parent,at,span,color=IVORY):
	var orbit = group(parent,at)
	oval(orbit,Vector3.ZERO,Vector3(span,span*.7,span*.5),INK)
	oval(orbit,Vector3(0,0,-.17*span),Vector3(span*.74,span*.48,span*.26),color)
	oval(orbit,Vector3(0,0,-.26*span),Vector3(span*.24,span*.42,span*.13),INK)
	return orbit

func grin(parent,width,depth,z,count):
	oval(parent,Vector3(0,-.09,z),Vector3(width,depth,.054),INK)
	for i in count:
		var s = -1.+(i+.5)*2./count
		var h = depth*(.62-.26*s*s)
		tooth(parent,Vector3(s*width*.43,-.09+h*.19,z-.029),h,width/count*.84,IVORY)

func build(person):
	id = person.profile.id
	quality = person.quality
	visible = false
	head = group(self)
	if id in [I.SPLIT,I.HALF,I.FLOATING,I.SCRAPES]:
		preload("res://world/traces.gd").paint(self,self)
	match id:
		I.SKINWALKER:
			oval(head,Vector3.ZERO,Vector3(.37,.45,.357),"!d7dfcd")
			oval(head,Vector3(0,-.037,-.172),Vector3(.046,.095,.044),"a8a994")
			for s in [-1,1]:
				eye(head,Vector3(.077*s,.018,-.154),.105,"!adb4aa")
				var a = Vector3(s*.105,.028,-.159)
				for b in [Vector3(.088*s,.075,-.157),Vector3(.124*s,.109,-.13),Vector3(.083*s,.174,-.094),Vector3(.093*s,.202,-.055)]:
					link(head,a,b,.015,INK)
					a = b
				link(head,Vector3(.123*s,.105,-.134),Vector3(.154*s,.08,-.095),.013,INK)
				link(head,Vector3(.138*s,-.073,-.123),Vector3(.075*s,-.121,-.15),.015,INK)
				link(head,Vector3(.075*s,-.121,-.15),Vector3(.091*s,-.149,-.109),.015,INK)
			oval(head,Vector3(0,-.1,-.16),Vector3(.122,.023,.02),INK)
		I.PASSENGER:
			oval(self,Vector3(0,1.53,.31),Vector3(.45,.72,.43),"2a2030")
			focal = group(self,Vector3(.24,1.93,.11))
			oval(focal,Vector3.ZERO,Vector3(.38,.41,.38),"443343")
			for s in [-1,1]:
				eye(focal,Vector3(.085*s,.026,-.163),.105)
				var elbow = Vector3(s*.45,1.65,.05)
				link(self,Vector3(0,1.75,.31),elbow,.108,"493447")
				link(self,elbow,Vector3(s*.277,1.39,-.128),.076,"45334a")
				for k in 3:
					var hand = Vector3(s*(.226+k*.041),1.416,-.146)
					link(self,hand,hand+Vector3(-.016*s,-.131,-.036),.023,"!d0c4aa")
			grin(focal,.19,.093,-.159,7)
		I.DOUBLE,I.BACK_DOUBLE:
			# Copy the procedural seed, never a second active shopping state.
			var data = person.profile.duplicate(true)
			data.id = I.NORMAL
			data.ready = true
			twin = person.get_script().new()
			add_child(twin)
			twin.create(data,quality)
			twin.position = Vector3.ZERO
			twin.phase = person.phase
		I.SCREAMER:
			oval(self,Vector3.ZERO,Vector3(.495,.625,.36),"!b4b1a3")
			for side in [-1,1]:
				oval(self,Vector3(side*.1,.085,-.156),Vector3(.164,.175,.064),INK)
				oval(self,Vector3(side*.1,.085,-.195),Vector3(.022,.032,.011),IVORY)
			grin(self,.25,.314,-.149,10)
		I.TWO_FACES:
			var rear = group(head,Vector3(0,-.012,.195))
			rear.rotation.y = PI
			oval(rear,Vector3.ZERO,Vector3(.312,.37,.186),person.complexion)
			for s in [-1,1]: eye(rear,Vector3(.067*s,.023,-.082),.094)
			oval(rear,Vector3(0,-.03,-.103),Vector3(.044,.075,.039),person.complexion)
			grin(rear,.14,.048,-.079,6)
		I.HOLES:
			for i in 12:
				var p = [Vector2(0,1.26),Vector2(.115,1.33),Vector2(-.125,1.312),Vector2(.135,1.15),Vector2(-.129,1.104),Vector2(-.031,1.09),Vector2(.074,1.027),Vector2(-.153,.988),Vector2(-.066,.945),Vector2(.131,.933),Vector2(.012,1.375),Vector2(-.175,1.207)][i]
				var d = [.164,.089,.092,.102,.069,.112,.072,.077,.054,.056,.046,.054][i]
				oval(self,Vector3(p.x,p.y,.16),Vector3(d*1.14,d*1.14,.055),"!b69c81")
				oval(self,Vector3(p.x,p.y,.18),Vector3(d,d,.041),"!010103")
		I.SCRAPES:
			# Flat, painted scratches on the collar. No exposed anatomy.
			for s in [-1,1]:
				for i in 3:
					var a = Vector3((.052+.05*i)*s,1.443-.012*i,-.168)
					var b = a+Vector3(.075*s,-.159,-.031)
					link(self,a,b,.034,"!f1c398")
					link(self,a+Vector3.FORWARD*.019,b+Vector3.FORWARD*.019,.017,"!8c2720")
		I.SPLIT,I.HALF:
			for s in [-1,1]:
				if s==1 and id==I.HALF: continue
				var half = group(head,Vector3(s*.097,0,0))
				moving.append(half)
				oval(half,Vector3.ZERO,Vector3(.18,.405,.345),person.complexion)
				box(half,Vector3(-s*.056,0,0),Vector3(.064,.323,.269),"!25212b")
				oval(half,Vector3(0,.134,.015),Vector3(.188,.164,.338),person.locks)
				for j in 5:
					var v = Vector3(-s*.084,.111-j*.051,-.126)
					link(half,v,v+Vector3(-s*.03,-.038,-.015),.013,"!892326")
				eye(half,Vector3(0,.014,-.163),.08)
				box(half,Vector3(-s*.021,-.088,-.146),Vector3(.074,.023,.022),INK)
		I.FLOATING:
			focal = group(head,Vector3(0,.425,0))
			for s in [-1,1]:
				oval(focal,Vector3(s*.072,0,0),Vector3(.17,.18,.299),"8f577a")
				for i in 4:
					oval(focal,Vector3(s*(.062+.017*(i%2)),.037,-.107+.065*i),Vector3(.179,.172,.074),"!e5a3b8")
			oval(focal,Vector3(0,-.085,.054),Vector3(.094,.071,.104),"cd8cac")
		I.ALIEN:
			oval(head,Vector3(0,.084,0),Vector3(.473,.472,.396),"73ae88")
			oval(head,Vector3(0,-.06,-.041),Vector3(.286,.258,.261),"86b490")
			for s in [-1,1]:
				oval(head,Vector3(.096*s,.03,-.158),Vector3(.122,.199,.073),INK).rotation.z = -.59*s
				oval(head,Vector3(.089*s,.062,-.197),Vector3(.03,.057,.01),IVORY).rotation.z = -.59*s
			box(head,Vector3(0,-.107,-.164),Vector3(.068,.01,.018),INK)
		I.MASK:
			# Original brass-and-verdigris shutter mask.
			oval(head,Vector3.ZERO,Vector3(.409,.511,.4),"102e32")
			for side in [-1,1]:
				box(head,Vector3(side*.101,.065,-.151),Vector3(.19,.272,.065),"267d80").rotation.z = side*.12
				box(head,Vector3(side*.094,.049,-.192),Vector3(.157,.055,.024),INK).rotation.z = side*.25
				box(head,Vector3(side*.094,.046,-.205),Vector3(.033,.035,.008),"!ffaf32")
				drum(head,Vector3(side*.182,.016,-.126),Vector3(.074,.101,.074),"b78241").rotation.z = PI*.5
			for i in 5:
				box(head,Vector3(.041*(i-2),-.105,-.189),Vector3(.022,.161-.016*abs(i-2),.034),"!c5a45c")
			link(head,Vector3(0,.25,-.186),Vector3(0,-.017,-.186),.03,"!d6b251")
		I.IMPOSTOR:
			oval(head,Vector3(0,.16,.01),Vector3(.464,.104,.446),"!e4dbbf")
			piece(head,3,Vector3(.049,.327,0),Vector3(.449,.383,.409),"b02124").rotation.z = -.378
			oval(head,Vector3(.139,.505,0),Vector3(.116,.116,.116),IVORY)
			oval(head,Vector3(0,-.149,-.064),Vector3(.435,.365,.327),"ddd8c9")
			for s in [-1,1]:
				oval(head,Vector3(s*.084,.019,-.161),Vector3(.119,.067,.041),INK)
				oval(head,Vector3(s*.084,.02,-.181),Vector3(.028,.03,.017),RED)
			grin(head,.283,.097,-.21,11)
		I.NECK:
			focal = drum(self,Vector3(0,1.69,0),Vector3(.13,.5,.13),person.complexion)
		I.WATCHER:
			oval(head,Vector3.ZERO,Vector3(.503,.463,.455),"!ded6b5")
			focal = group(head)
			oval(focal,Vector3(0,0,-.197),Vector3(.242,.242,.062),"!a04625")
			oval(focal,Vector3(0,0,-.223),Vector3(.105,.207,.04),INK)
			oval(focal,Vector3(-.046,.043,-.242),Vector3(.042,.041,.018),IVORY)
		I.MIST:
			# Soft local wisps stay with the shopper, independent of global fog.
			var gradient = Gradient.new()
			gradient.colors = PackedColorArray([Color("b1e3d1ba"),Color("779db000")])
			var tex = GradientTexture2D.new()
			tex.width = 48
			tex.height = 48
			tex.gradient = gradient
			tex.fill = GradientTexture2D.FILL_RADIAL
			tex.fill_from = Vector2(.5,.5)
			tex.fill_to = Vector2(.99,.5)
			for i in 14:
				var puff = Sprite3D.new()
				add_child(puff)
				puff.texture = tex
				puff.billboard = BaseMaterial3D.BILLBOARD_ENABLED
				puff.pixel_size = .021
				puff.scale.y = .32+.08*(i%3)
				puff.no_depth_test = false
				moving.append(puff)
		I.SLUG:
			oval(self,Vector3(0,.68,.054),Vector3(.696,1.1,.598),"6b8754")
			for i in 7:
				var ring = oval(self,Vector3(0,.252,.13*i),Vector3(.657-i*.068,.548-i*.054,.415),"71834b")
				moving.append(ring)
			oval(head,Vector3(0,-.1,0),Vector3(.477,.487,.449),"7d994d")
			for s in [-1,1]:
				var top = Vector3(.244*s,.34,-.063)
				link(head,Vector3(.11*s,.01,0),top,.061,"8daa61")
				eye(head,top,.169)
			oval(head,Vector3(0,-.145,-.223),Vector3(.214,.061,.029),INK)
		I.CUPID:
			for s in [-1,1]:
				var wing = group(self,Vector3(s*.185,1.33,.16))
				moving.append(wing)
				for i in 6:
					var feather = oval(wing,Vector3(s*(.379-.014*i),.414-.115*i,.02*i),Vector3(.17,.952-.044*i,.073),"!f0daa5" if i%2==0 else "!c8a479")
					feather.rotation.z = -s*(.68+.187*i)
				oval(self,Vector3(s*.06,1.254,-.188),Vector3(.152,.237,.056),"!dc263b").rotation.z = -s*.63
			link(self,Vector3(-.19,1.083,-.23),Vector3(.19,1.414,-.23),.019,"!ffd365")
			piece(self,3,Vector3(.19,1.414,-.23),Vector3(.081,.123,.082),"!ffe1a3").rotation.z = -.81

# Pose is evaluated after the normal walk/unload pose. Leaving a screen always
# restores the same customer's ordinary pose before the next view is drawn.
func animate(person,dt,effect,viewer,options):
	clock += dt
	signal_strength = 0.
	if effect!=id or (not person.at_till and id in [I.DOUBLE,I.BACK_DOUBLE,I.SCREAMER]):
		signal_time = 0.
		visible = false
		return false
	visible = true
	transform = person.body.transform
	head.transform = person.face.transform
	if id in [I.SKINWALKER,I.SPLIT,I.HALF,I.ALIEN,I.MASK,I.WATCHER,I.SLUG]:
		person.face.visible = false
	match id:
		I.PASSENGER:
			focal.position.x = .197+.15*sin(clock*1.6)
			focal.position.y = 1.96+.057*sin(clock*2.)
			focal.rotation.z = .29*sin(clock*2.7)
		I.DOUBLE,I.BACK_DOUBLE:
			transform = Transform3D.IDENTITY
			if id==I.DOUBLE:
				twin.position = Vector3(.84,0,.03)
				twin.rotation.y = -.12
			else:
				twin.global_position = Vector3(3.68,0,-8.25)
				twin.global_rotation = Vector3(0,PI+.28,0)
			twin.pose(dt)
		I.NIGHT_GHOST:
			person.visible = false
		I.NIGHT_DANCER:
			var beat = sin(clock*6.)
			person.body.position = Vector3(.31*beat,.119*abs(beat),0)
			person.body.rotation = Vector3(.06,.68*cos(clock*6.),.19*beat)
			for k in 2:
				var s = -1 if k==0 else 1
				person.arms[k].rotation.z = s*2.24+.74*beat
				person.feet[k].rotation.x = s*beat*.8
			person.face.rotation.z = -.46*beat
		I.SCREAMER:
			# One short burst, then intermittent interference. Reopening the feed
			# shows the same figure without repeatedly triggering loud audio.
			signal_time += dt
			var burst = fmod(signal_time,5.1)
			visible = burst<1.17
			signal_strength = (.13 if options.flashes or options.mild else .28) if visible else .065
			var gap = 1.46 if options.mild else .805+.49*exp(-burst*13.)
			global_transform = viewer.global_transform.translated_local(Vector3(0,0,-gap)).rotated_local(Vector3.UP,PI)
			if visible and burst<.18 and clock-last_burst>4.5:
				last_burst = clock
				return true
		I.HALF:
			moving[0].rotation.z = .24+.15*sin(clock*1.77)
		I.SPLIT:
			for k in 2:
				var s = 2*k-1
				moving[k].position.x = s*(.135+.052*sin(clock*2.55))
				moving[k].rotation.z = -s*(.24+.105*sin(clock*2.55))
		I.FLOATING:
			focal.position.y = .424+.064*sin(clock*2.74)
			focal.rotation.y = clock*.76
		I.T_POSE:
			person.body.rotation = Vector3(0,PI,0)
			person.arms[0].rotation = Vector3(0,0,-PI*.5)
			person.arms[1].rotation = Vector3(0,0,PI*.5)
		I.NECK:
			var length = .51+.084*sin(clock*1.83)
			person.face.position.y += length
			focal.scale.y = length+.19
			focal.position.y = 1.536+length*.5
		I.WATCHER:
			var toward = head.to_local(viewer.global_position)
			focal.rotation.y = clampf(atan2(-toward.x,-toward.z),-.82,.82)
			focal.rotation.x = clampf(atan2(toward.y,Vector2(toward.x,toward.z).length()),-.66,.66)
			focal.scale.y = .16 if fmod(clock,3.54)<.135 else 1.
		I.MIST:
			for i in moving.size():
				var a = clock*(.57+.15*(i%3))+i*2.4
				moving[i].position = Vector3(.47*sin(a),.94+fmod(clock*.31+i*.286,1.31),.35*cos(a))
		I.SLUG:
			for foot in person.feet: foot.visible = false
			for i in moving.size():
				moving[i].position.x = .023*i*sin(clock*3.-.6*i)
			head.rotation.z += .17*sin(clock*2.27)
		I.CUPID:
			for i in 2:
				moving[i].rotation.y = (i*2-1)*(.32+.38*sin(clock*4.9))
	return false
