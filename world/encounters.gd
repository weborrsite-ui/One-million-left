extends "res://world/kit.gd"

# These visitors have no customer ID. A separate clock and seed protect the
# checkout sequence even when a player spends a long time exploring outside.
const HOUND = Vector3(-5.41,-.047,3.38)
const RADIO = Vector3(-15.1,.74,25.42)
const PERCHES = [
	Vector3(-2.51,1.42,4.36), Vector3(3.92,3.13,-2.16),
	Vector3(-3.73,.46,-5.27), Vector3(3.13,1.31,-7.79),
	Vector3(-1.85,2.77,3.47), Vector3(15.17,.43,-5.98)]
const PALE = "d3d9c9"
const TAR = "24202b"
var pup
var muzzle
var tail
var spider
var feelers = []
var fixed_on = 0.
var previous = -1
var rng = RandomNumberGenerator.new()
var blockers = []

func link(parent,a,b,width,color,taper=false):
	var v = b-a
	var part = piece(parent,3 if taper else 2,(a+b)*.5,Vector3(width,v.length()+.01,width),color)
	part.quaternion = Quaternion(Vector3.UP,v.normalized())
	return part

func build(shop):
	visible = false
	for rect in shop.walls:
		var r = rect.grow(-.226)
		var high = 4.
		if r.position.y>3.7 and r.end.y<4.2: high = .79
		elif r.size.x<1.4 and r.size.y>3 and r.position.y> -4.1: high = 1.86
		elif r.position.y>1. and r.end.y<2.: high = 1.12
		high = shop.sight_heights.get(rect,high)
		blockers.append(AABB(Vector3(r.position.x,0,r.position.y),Vector3(r.size.x,high,r.size.y)))
	pup = group(self,HOUND)
	oval(pup,Vector3(0,.27,0),Vector3(.32,.44,.49),TAR)
	muzzle = group(pup,Vector3(0,.54,.11))
	oval(muzzle,Vector3.ZERO,Vector3(.469,.425,.354),TAR)
	oval(muzzle,Vector3(0,-.045,.154),Vector3(.236,.183,.16),"93826a")
	oval(muzzle,Vector3(0,-.018,.239),Vector3(.092,.068,.068),"161417")
	oval(muzzle,Vector3(0,-.118,.205),Vector3(.167,.082,.043),"120713")
	for i in 7:
		link(muzzle,Vector3(.021*(i-3),-.095,.222),Vector3(.021*(i-3),-.15,.231),.016,PALE,true)
	for s in [-1,1]:
		link(muzzle,Vector3(.139*s,.138,.012),Vector3(.216*s,.39,.042),.189,TAR,true)
		link(muzzle,Vector3(.139*s,.144,.069),Vector3(.211*s,.351,.079),.078,"743031",true)
		oval(muzzle,Vector3(s*.105,.036,.151),Vector3(.083,.084,.032),"!eb331a")
		oval(muzzle,Vector3(s*.105,.036,.17),Vector3(.018,.062,.007),"!180611")
		oval(pup,Vector3(.094*s,.126,.157),Vector3(.091,.28,.112),TAR)
		oval(pup,Vector3(.094*s,.046,.202),Vector3(.108,.105,.154),PALE)
	tail = group(pup,Vector3(0,.145,-.143))
	link(tail,Vector3.ZERO,Vector3(0,.27,-.28),.086,TAR,true)
	oval(pup,Vector3(0,.006,0),Vector3(.72,.008,.84),"120910bc")
	spider = group(self)
	oval(spider,Vector3(0,.012,-.064),Vector3(.524,.467,.484),PALE)
	oval(spider,Vector3(0,0,.097),Vector3(.413,.328,.275),"393740")
	oval(spider,Vector3(0,-.091,.161),Vector3(.209,.187,.178),TAR)
	for s in [-1,1]:
		for i in 3:
			var a = Vector3(s*(.055+.064*i),.048+.036*sin(i*1.72),.232-i*.031)
			oval(spider,a,Vector3(.088,.09,.062),"16121c")
			oval(spider,a+Vector3.BACK*.031,Vector3(.033,.039,.013),"!d8fffa")
		link(spider,Vector3(.096*s,-.071,.205),Vector3(.059*s,-.256,.295),.073,PALE,true)
		for j in 4:
			var leg = group(spider,Vector3(.136*s,.04-j*.038,-.012))
			feelers.append(leg)
			var elbow = Vector3(s*(.297+.063*sin(j)),.243-j*.091,-.127+.097*j)
			link(leg,Vector3.ZERO,elbow,.048,PALE)
			link(leg,elbow,Vector3(s*(.434-j*.071),-.37,.226-j*.119),.046,PALE,true)
			oval(leg,elbow,Vector3.ONE*.064,TAR)
	batch(spider)

func can_see(camera,point):
	var to = point-camera.global_position
	if to.length()>13. or -camera.global_basis.z.dot(to.normalized())<.988: return false
	for volume in blockers:
		if volume.intersects_segment(camera.global_position,point)!=null: return false
	return true

func tick(game,dt):
	var s = game.run.s
	var cam = game.stage.eye
	var cctv = game.mode=="camera"
	var at = game.controls.pos
	visible = true
	pup.visible = not s.hound_seen
	if pup.visible:
		pup.rotation.y = atan2(at.x-HOUND.x,at.z-HOUND.z)
		muzzle.rotation.z = .29*sin(s.time*1.9)
		tail.rotation.y = .76*sin(s.time*6.)
		if not cctv and at.distance_to(HOUND+Vector3.UP*1.58)<1.86 and at.x< -4.18:
			s.hound_seen = true
			pup.visible = false
			return 5
	if not s.radio_heard and not cctv and at.distance_to(RADIO)<1.97:
		s.radio_heard = true
		game.audio.play("static","Ambient",.68,-17.)
		game.audio.play("keys","Ambient",.47,-9.)
		game.announce(game.t("Linie 13   /   Letzte Fahrt vor 31 Jahren","Route 13   /   Last service 31 years ago"),5.)
		game.save()
	if s.perch>=0 and s.time>=s.perch_until:
		s.perch = -1
	if s.tutorial==3 and s.time>=s.next_perch:
		rng.seed = int(s.time*31.)+int(s.profile.name.hash())+91*s.shift
		s.perch = rng.randi_range(0,PERCHES.size()-1)
		s.perch_until = s.time+42.
		s.next_perch = s.time+rng.randf_range(111.,213.)
	if previous!=s.perch:
		previous = s.perch
		fixed_on = 0.
	spider.visible = s.perch>=0 and (s.perch!=3 or (cctv and game.feed.channel==3))
	if not spider.visible:
		fixed_on = 0.
		return -1
	var point = PERCHES[s.perch]
	spider.position = point
	spider.look_at(cam.global_position,Vector3.UP,true)
	spider.rotate_object_local(Vector3.BACK,(PI if s.perch in [1,4] else 0.)+.075*sin(s.time*3.))
	for i in feelers.size(): feelers[i].rotation.x = .169*sin(s.time*4.+i*1.9)
	fixed_on = fixed_on+dt if can_see(cam,point) else 0.
	if fixed_on<.37: return -1
	s.perch = -1
	spider.visible = false
	fixed_on = 0.
	return 7
