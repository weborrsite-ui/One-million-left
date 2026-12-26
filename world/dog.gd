extends "res://world/kit.gd"

var frame
var torso
var head
var ears = []
var eyes = []
var tail
var legs = []
var jaw
var tongue
var mode = "sleep"
var clock = 0.
var action_time = 0.
var follow = false
var rest = Vector3(5.96,.21,.05)
var destination = rest
var look = Vector3(0,0,4)
var gait = 0.
var size_factor = 1.
var dog_shadow
var last_pulse = -1

func create(breed,model=1,collar="a52e1b"):
	quality = model
	var coat = ["d2934d","aa693e","f3ede0"][breed]
	var chest = ["ecc287","d09660","f1e4ce"][breed]
	var ear = ["ad642c","3d302a","8d4829"][breed]
	var snout = ["e9bc83","4c3931","f3ede0"][breed]
	var face = ["dba055","a46234","b96731"][breed]
	size_factor = [1.,1.1,.8][breed]
	frame = group(self)
	frame.scale = Vector3.ONE*size_factor
	dog_shadow = oval(self,Vector3(0,.01,0),Vector3(.66,.012,1.21),"170e09af")
	torso = group(frame,Vector3(0,.46,0))
	oval(torso,Vector3(0,0,.066),Vector3(.42,.445,.91),coat)
	oval(torso,Vector3(0,.02,-.204),Vector3(.45,.5,.443),chest)
	if breed:
		oval(torso,Vector3(0,.081,.127),Vector3(.442,.35,.68),"372b26")
	oval(torso,Vector3(0,.166,-.297),Vector3(.306,.434,.31),chest).rotation.x = -.3
	drum(torso,Vector3(0,.219,-.32),Vector3(.346,.08,.346),collar).rotation.x = -.33
	oval(torso,Vector3(0,.139,-.493),Vector3(.078,.097,.022),"f2b747")
	head = group(torso,Vector3(0,.34,-.383))
	oval(head,Vector3.ZERO,Vector3(.392,.366,.36),face)
	oval(head,Vector3(0,-.055,-.126),Vector3(.248,.192,.28),snout)
	if breed==2:
		oval(head,Vector3(0,.045,-.16),Vector3(.052,.198,.064),chest)
	jaw = group(head,Vector3(0,-.124,-.141))
	oval(jaw,Vector3(0,-.01,-.029),Vector3(.19,.084,.173),snout)
	tongue = oval(jaw,Vector3(0,.024,-.085),Vector3(.079,.026,.137),"e08079")
	oval(head,Vector3(0,-.05,-.265),Vector3(.116,.08,.065),"281f20")
	for s in [-1,1]:
		var pinna = group(head,Vector3(s*.159,.09,.019))
		ears.append(pinna)
		if breed==1:
			piece(pinna,3,Vector3(0,.078,0),Vector3(.161,.27,.15),ear)
			piece(pinna,3,Vector3(0,.076,-.032),Vector3(.1,.197,.13),"875340")
		else:
			oval(pinna,Vector3(s*.023,-.106,0),Vector3(.128,.32 if breed==2 else .259,.219),ear)
		# Tufts, whisker spots and a highlight on each paw.
		for j in 3:
			oval(torso,Vector3(s*(.116+j*.027),.115-j*.039,-.344),Vector3(.094,.144,.127),chest if j<2 else coat).rotation.z = s*.34
			oval(head,Vector3(s*(.056+j*.014),-.076+.018*(j%2),-.242+j*.013),Vector3.ONE*.011,"664435")
		var eye = group(head,Vector3(s*.089,.026,-.156))
		eyes.append(eye)
		oval(eye,Vector3.ZERO,Vector3(.051,.06,.044),"271f1a")
		oval(eye,Vector3(.005,.01,-.021),Vector3(.013,.014,.006),"!fff5d5")
		oval(head,Vector3(s*.093,.075,-.132),Vector3(.073,.029,.045),chest)
		for z in [-.238,.305]:
			var leg = group(torso,Vector3(s*.13,-.061,z))
			legs.append(leg)
			oval(leg,Vector3(0,-.074,0),Vector3(.164,.301,.175),coat)
			drum(leg,Vector3(0,-.248,0),Vector3(.096,.227,.098),chest)
			for i in 3:
				oval(leg,Vector3(.036*(i-1),-.366,-.094),Vector3(.046,.044,.061),snout)
			oval(leg,Vector3(0,-.349,-.036),Vector3(.127,.095,.169),chest)
	tail = group(torso,Vector3(0,.067,.41))
	oval(tail,Vector3(0,0,.188),Vector3(.094,.108,.464),coat)
	oval(tail,Vector3(0,.026,.37),Vector3(.094,.1,.207),chest)
	position = rest
	animate(.01,Vector3.ZERO,-1,false)

func act(kind,duration=4.):
	mode = kind
	action_time = duration
	if kind=="eat" or kind=="drink":
		destination = Vector3(5.79 if kind=="eat" else 6.3,0,-.38)
	elif kind=="sleep":
		destination = rest
	elif kind in ["sit","pet","wait","lie","bark"]:
		destination = position

func animate(dt,player,indicator,ill):
	clock += dt
	action_time -= dt
	var pulse = sin(clock*2.7)
	var alert = indicator>=0
	var action = int(indicator/4) if alert else -1
	var repeat = indicator%4+1 if alert else 0
	var beat = fmod(clock,4.)
	var active = alert and beat<repeat*.57 and fmod(beat,.57)<.33
	if action_time<=0:
		mode = "follow" if follow else "rest"
		if follow:
			var dir = position-player
			dir.y = 0
			destination = Vector3(player.x,0,player.z)+dir.normalized()*1.14
		else:
			destination = rest
			if position.distance_to(rest)<.06:
				mode = "sleep" if fmod(clock,32)<13 else "sit"
	var moving = position.distance_to(destination)>.065
	if moving:
		var step = destination-position
		rotation.y = lerp_angle(rotation.y,atan2(-step.x,-step.z),dt*6.)
		position = position.move_toward(destination,dt*1.72)
		gait += dt*11
	elif alert or mode in ["sit","pet","follow","wait","eat","drink"]:
		var to = look if mode=="wait" else player
		if mode in ["eat","drink"]:
			to = position+Vector3.FORWARD
		if alert:
			to = Vector3(3.47,0,2.59)
		var d = to-position
		rotation.y = lerp_angle(rotation.y,atan2(-d.x,-d.z),minf(dt*5,1.))
	var down = mode in ["sleep","lie"] and not alert and not moving
	var sit = mode in ["pet","sit","wait"] and not moving and not alert
	var low = .23 if down else .34 if sit else .46
	var breathing = .007*pulse+(.01*sin(clock*7) if ill else 0.)
	torso.position.y = lerpf(torso.position.y,low+breathing+(.034*absf(sin(gait)) if moving else 0.),minf(dt*8,1))
	torso.rotation.x = .27 if sit else 0.
	for i in legs.size():
		var leg = legs[i]
		var bend = 1.41 if i%2==0 else -1.32
		leg.rotation.x = bend if down else (1.35 if i%2 else .15) if sit else sin(gait)*.56*[-1,1,1,-1][i] if moving else 0.
	head.position.y = .015 if down else .34
	head.rotation = Vector3(-.25 if down else -.13 if ill else .054*pulse,.16*sin(clock),.1*sin(clock*.81))
	if mode in ["eat","drink"] and not moving:
		head.position.y = -.22+.024*sin(clock*10)
		head.rotation.x = -.85
	elif mode=="pet":
		head.rotation.x = .39
		head.rotation.z = .29*sin(clock*4)
	elif mode=="bark":
		head.rotation.x = .34*absf(sin(clock*10))
	tail.rotation = Vector3(.3 if down else -.14,sin(clock*(13 if mode=="pet" else 6))*(.04 if down else .63),0)
	jaw.rotation.x = -.32 if mode in ["pet","drink","bark"] else -.052
	tongue.visible = jaw.rotation.x<-.2
	for i in 2:
		eyes[i].scale.y = .07 if (down and mode=="sleep") or fmod(clock,4.24)<.098 else 1.
		ears[i].rotation.z = (-1 if i else 1)*(.13+.088*pulse)
	if active:
		match action:
			0: jaw.rotation.x = -.58
			1: head.rotation.z = .84
			2: torso.position.y = .24
			3: head.rotation.y = -1.2
			4: head.rotation.x = .75
	var signal_now = int(clock/4)*4+int(beat/.57)
	if active and signal_now!=last_pulse:
		last_pulse = signal_now
		return action
	return -1
