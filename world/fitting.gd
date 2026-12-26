extends "res://world/kit.gd"

const Clerk = preload("res://world/clerk.gd")
const Pet = preload("res://world/dog.gd")
const BASE = Vector3(70,0,0)
const WIDTH = 506.
const PLAYER = Vector3.ZERO
const PARK = Vector3(0,-.045,8.35)
var actor
var litter = []
var hovered = -1
var parts = []
var triangles = {}
var beams = []
var turns = [.32,0.,-.32]
var angles = [.19,-.66]
var tab = 0
var zoom = false
var focus = Vector3.ZERO
var yaw = []

func build(profile):
	position = BASE
	quality = 1
	# A separate area in the same viewport, away from the playable shop.
	box(self,Vector3(0,-.061,0),Vector3(14,.12,12),concrete("425156",.17,1,65))
	box(self,Vector3(0,2.,-1.42),Vector3(14,4,.12),concrete("365152",.14,2,36))
	box(self,Vector3(0,.42,-1.34),Vector3(14,.84,.05),concrete("1e373b",.27,2,38))
	box(self,Vector3(0,.89,-1.339),Vector3(14,.042,.054),"ac8257")
	box(self,Vector3(0,.05,-1.3),Vector3(14,.102,.127),"172228")
	for s in [-1,1]:
		for i in 4:
			var locker = group(self,Vector3(s*(1.43+.495*i),0,-1.21))
			box(locker,Vector3(0,1.118,0),Vector3(.485,2.218,.61),"16242a")
			box(locker,Vector3(0,1.135,.302),Vector3(.459,2.11,.042),concrete("394b4f" if i%2 else "36464c",.15,2,47))
			for j in 6:
				for y in [.34,1.806]:
					box(locker,Vector3(0,y-.027*j,.326),Vector3(.259,.013,.013),"111920")
			box(locker,Vector3(.159,1.015,.337),Vector3(.038,.245,.031),"142027")
			box(locker,Vector3(.155,1.027,.357),Vector3(.018,.138,.016),"939386")
			box(locker,Vector3(0,1.968,.332),Vector3(.161,.12,.021),"1b2b30")
			sign_text(locker,"0"+str(i+1+(4 if s>0 else 0)),Vector3(0,1.965,.344),.086,"8b978a")
			batch(locker)
		for i in 15:
			box(self,Vector3(s*.977,.596+.1*i,-1.285),Vector3(.086 if i%5 else .184,.007,.007),"7b9086")
		box(self,Vector3(s*1.162,1.23,-1.231),Vector3(.043,2.465,.064),"172328")
		for i in 2:
			box(self,Vector3(s*1.16,.332+1.655*i,-1.214),Vector3(.078,.052,.098),"424642")
	for i in 11:
		box(self,Vector3((i-5)*.291,.003,.918),Vector3(.188,.004,.046),"bf8653").rotation.y = .32
	for s in [-1,1]:
		box(self,Vector3(s*1.24,.003,.04),Vector3(.031,.004,1.57),"b89061")
	box(self,Vector3(0,2.454,-1.189),Vector3(2.18,.136,.308),"19272b")
	box(self,Vector3(0,2.401,-1.042),Vector3(1.94,.035,.092),"!c5eddf")
	box(self,Vector3(0,2.365,-1.139),Vector3(1.94,.036,.13),"!fff1c8")
	batch(self)
	lamp(self,Vector3(-1.18,2.27,1.31),"ffdebc",2.26,4.2)
	lamp(self,Vector3(.572,1.89,-.795),"8bfff8",2.,3.1)
	lamp(self,Vector3(1.72,.99,.818),"ff9761",1.,2.6)
	yaw = angles.duplicate()
	update_actor(profile)
	focus = center()

func update_actor(profile):
	var time = 0.
	if is_instance_valid(actor):
		time = actor.phase
		actor.free()
	actor = Clerk.new()
	add_child(actor)
	actor.create(profile)
	actor.position = PLAYER
	actor.phase = time
	actor.rotation.y = PI+yaw[0]
	actor.pose(0.)

func parking():
	tab = 1
	zoom = false
	if not litter.is_empty(): return
	for i in 3:
		beams.append(lamp(self,PARK-BASE+Vector3((i-1)*1.76,1.58,1.05),"ffe2b7",1.33,3.54))
		var pet = Pet.new()
		add_child(pet)
		pet.create(i,2,Clerk.COLLARS[0])
		pet.position = PARK-BASE+Vector3((i-1)*1.55,0,0)
		pet.act("sit",999999.)
		pet.clock = i*1.55
		pet.animate(.25,pet.position+Vector3.BACK,-1,false)
		pet.rotation.y = PI+turns[i]
		litter.append(pet)
		# Only the moving body is clickable. The floor shadow is a sibling of frame.
		var meshes = pet.frame.find_children("*","MeshInstance3D",true,false)
		parts.append(meshes)
		for part in meshes:
			if not triangles.has(part.mesh):
				triangles[part.mesh] = part.mesh.generate_triangle_mesh()
	lamp(self,PARK-BASE+Vector3(0,2.1,-.72),"6cbfc8",2.,4.5)

func center():
	return Vector3(0,1.529,1.132) if zoom else Vector3(0,.86,2.71)

func animate(dt,stage,bounds):
	actor.visible = tab==0
	for dog in litter: dog.visible = tab==1
	for light in beams: light.visible = tab==1
	if tab==1:
		var distance = maxf(3.84,7.36*bounds.y/bounds.x)
		stage.shot(Vector3(0,.87,PARK.z+distance),Vector3(0,.48,PARK.z),37.5)
		for i in 3:
			var pet = litter[i]
			if i==hovered: turns[i] = wrapf(turns[i]+dt*.73,-PI,PI)
			else: turns[i] = lerp_angle(turns[i],(1-i)*.32,1.-exp(-5.*dt))
			pet.animate(dt,pet.position+Vector3.BACK,-1,false)
			pet.rotation.y = PI+turns[i]
			beams[i].light_energy = lerpf(beams[i].light_energy,2.3 if hovered==i else 1.14,1.-exp(-6.*dt))
		return
	actor.pose(dt)
	yaw[0] = lerpf(yaw[0],angles[0],1.-exp(-19.*dt))
	actor.rotation.y = PI+yaw[0]
	focus = focus.lerp(center(),1.-exp(-11.*dt))
	var view_height = focus.z*clampf(bounds.y/720.,1.,1.5)
	var at = BASE+Vector3(focus.x-WIDTH*.5*view_height/bounds.y,focus.y,0)
	stage.shot(at+Vector3(0,.29,3.98),at,rad_to_deg(2.*atan(view_height/7.96)))

func turn(amount,immediate=false):
	angles[0] += amount
	if immediate: yaw[0] = angles[0]

func screen_at(i,stage,bounds):
	return stage.eye.unproject_position(litter[i].torso.global_position)*bounds/Vector2(stage.size)

func pick(pos,stage,bounds):
	if tab!=1: return -1
	var pixel = pos*Vector2(stage.size)/bounds
	var origin = stage.eye.project_ray_origin(pixel)
	var direction = stage.eye.project_ray_normal(pixel)
	var closest = INF
	var choice = -1
	for i in parts.size():
		for part in parts[i]:
			if not part.is_visible_in_tree(): continue
			var inv = part.global_transform.affine_inverse()
			var hit = triangles[part.mesh].intersect_ray(inv*origin,(inv.basis*direction).normalized())
			if hit.is_empty(): continue
			var distance = origin.distance_squared_to(part.global_transform*hit.position)
			if distance<closest:
				closest = distance
				choice = i
	return choice
