extends "res://world/kit.gd"

var grip
var recoil = 0.
var raise = 0.

func build(skin,sleeve="3d464a"):
	grip = group(self)
	var frame = "5a554c"
	var black = "22292a"
	var steel = "887d69"
	var amber = "!fd632e"
	# Chunky, fictional sidearm with a lit charge strip.
	box(grip,Vector3(0,-.061,.014),Vector3(.079,.154,.082),black).rotation.x = -.3
	box(grip,Vector3(0,.001,-.046),Vector3(.091,.077,.254),frame)
	box(grip,Vector3(0,.042,-.067),Vector3(.096,.055,.296),steel)
	box(grip,Vector3(0,.016,-.075),Vector3(.1,.012,.305),black)
	box(grip,Vector3(0,.039,.084),Vector3(.069,.031,.009),black)
	for side in [-1,1]:
		box(grip,Vector3(side*.028,.076,.064),Vector3(.021,.017,.024),black)
		box(grip,Vector3(side*.028,.077,.078),Vector3(.008,.007,.003),amber)
		for j in 6:
			box(grip,Vector3(side*.049,.043,.059-j*.013),Vector3(.004,.033,.005),black)
		box(grip,Vector3(side*.05,.044,-.117),Vector3(.005,.012,.111),amber)
	box(grip,Vector3(0,.078,-.196),Vector3(.014,.019,.018),black)
	box(grip,Vector3(0,.078,-.184),Vector3(.006,.01,.004),amber)
	box(grip,Vector3(0,.038,.091),Vector3(.044,.009,.006),amber)
	drum(grip,Vector3(0,.034,-.22),Vector3(.068,.027,.068),black).rotation.x = PI/2
	oval(grip,Vector3(-.011,-.107,.046),Vector3(.139,.177,.169),skin)
	for j in 3:
		oval(grip,Vector3(-.031,-.055-j*.025,-.005),Vector3(.076,.036,.089),skin)
	oval(grip,Vector3(.007,-.191,.125),Vector3(.174,.237,.225),sleeve).rotation.x = -.58
	visible = false

func draw_weapon(value):
	visible = value
	if not value:
		raise = 0.
		recoil = 0.

func animate(dt,phase,fov):
	if not visible: return
	raise = move_toward(raise,1.,dt*5.2)
	recoil = move_toward(recoil,0.,dt*4.8)
	var zoom = tan(deg_to_rad(fov*.5))/.727
	position = Vector3(.187*zoom,-.183*zoom-.22*(1.-raise)+.005*sin(phase),-.38+recoil*.054)
	rotation = Vector3(.066+recoil*.31,.18,.02*sin(phase*.5))
