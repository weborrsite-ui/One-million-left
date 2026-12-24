extends "res://world/kit.gd"

const Clerk = preload("res://world/clerk.gd")
const Pet = preload("res://world/dog.gd")
const BASE = Vector3(70,0,0)
const WIDTH = 506.
const PLAYER = Vector3(-.337,0,0)
const DOG = Vector3(.594,0,.181)
var actor
var pet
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
	update_dog(profile)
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

func update_dog(profile):
	if is_instance_valid(pet): pet.free()
	pet = Pet.new()
	add_child(pet)
	pet.create(profile.breed,2,Clerk.COLLARS[profile.collar])
	pet.position = DOG
	pet.act("sit",999999.)
	pet.animate(.25,DOG,-1,false)
	pet.rotation.y = PI+yaw[1]

func center():
	# x/y are the focus at the centre of the unobstructed image. z is its height.
	if not zoom: return Vector3(.058,.86,2.895)
	if tab==0: return Vector3(PLAYER.x,1.529,1.132)
	return Vector3(DOG.x-.079,.55*pet.size_factor,1.82*pet.size_factor)

func animate(dt,stage,bounds):
	if not is_instance_valid(actor): return
	actor.visible = not (zoom and tab==1)
	actor.pose(dt)
	pet.animate(dt,pet.position+Vector3.BACK,-1,false)
	for i in 2:
		yaw[i] = lerpf(yaw[i],angles[i],1.-exp(-19.*dt))
	actor.rotation.y = PI+yaw[0]
	pet.rotation.y = PI+yaw[1]
	focus = focus.lerp(center(),1.-exp(-11.*dt))
	var view_height = focus.z*clampf(bounds.y/720.,1.,1.5)
	var at = BASE+Vector3(focus.x-WIDTH*.5*view_height/bounds.y,focus.y,0)
	stage.shot(at+Vector3(0,.29,3.98),at,rad_to_deg(2.*atan(view_height/7.96)))

func turn(amount,immediate=false):
	angles[tab] += amount
	if immediate: yaw[tab] = angles[tab]


# Project the standing and sitting silhouettes into UI units, not render pixels.
func pick(pos,stage,bounds):
	var ratio = bounds/Vector2(stage.size)
	for i in 2:
		var at = pet.global_position if i else actor.global_position
		var height = 1.15*pet.size_factor if i else 1.98
		var top = stage.eye.unproject_position(at+Vector3.UP*height)*ratio
		var bottom = stage.eye.unproject_position(at)*ratio
		var half_width = (bottom.y-top.y)*(.4 if i else .215)
		if absf(pos.x-top.x)<=half_width and pos.y>=top.y-12 and pos.y<=bottom.y+18:
			return i
	return -1
