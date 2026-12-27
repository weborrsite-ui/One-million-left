extends "res://world/kit.gd"

# Quiet scenery only. Customer decisions own all scare transitions.
const HOUND = Vector3(-5.41,-.047,3.38)
const RADIO = Vector3(-15.1,.74,25.42)
const PALE = "d3d9c9"
const TAR = "24202b"
var pup
var muzzle
var tail

func link(parent,a,b,width,color,taper=false):
	var v = b-a
	var part = piece(parent,3 if taper else 2,(a+b)*.5,Vector3(width,v.length()+.01,width),color)
	part.quaternion = Quaternion(Vector3.UP,v.normalized())
	return part

func build():
	visible = false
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

func tick(game):
	var s = game.run.s
	var cctv = game.mode=="camera"
	var at = game.controls.pos
	visible = true
	pup.visible = not s.hound_seen
	if pup.visible:
		pup.rotation.y = atan2(at.x-HOUND.x,at.z-HOUND.z)
		muzzle.rotation.z = .29*sin(s.time*1.9)
		tail.rotation.y = .76*sin(s.time*6.)
	if not s.radio_heard and not cctv and at.distance_to(RADIO)<1.97:
		s.radio_heard = true
		game.audio.play("static","Ambient",.68,-17.)
		game.audio.play("keys","Ambient",.47,-9.)
		game.announce(game.t("Linie 13   /   Letzte Fahrt vor 31 Jahren","Route 13   /   Last service 31 years ago"),5.)
		game.save()
