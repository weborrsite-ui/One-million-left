extends "res://world/kit.gd"

# Shared by the fitting room, shift break and intro. Player styles never enter
# the customer generator or consume the saved encounter random sequence.
const Person = preload("res://world/customer.gd")
const JACKETS = ["c85931","257568","3c6288","b88a30","894359","454855"]
const COLLARS = ["bd3622","158884","366db5","ea9925","b95185","4a415f"]
const CUTS = [["Seitenscheitel","Side part"],["Kurz","Crop"],["Locken","Curls"],["Bob","Bob"],["Dutt","Bun"]]
const DENIM = "303a4b"
const BOOT = "251f21"
const SEAM = "20262b"
const TRIM = "f2dbaf"
var body
var face
var arms = []
var eyes = []
var phase = 0.
var profile
var skin
var hair
var jacket

# Octagonal rings, each defined by height, half-width, depth and offset.
func shell(root,rows,paint):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var prev = []
	for row in rows:
		var ring = []
		for i in 8:
			var a = (i+.5)*TAU/8.
			ring.append(Vector3(sin(a)*row[1],row[0],row[3]-cos(a)*row[2]))
		if not prev.is_empty():
			for i in 8:
				var j = (i+1)%8
				for point in [prev[i],prev[j],ring[i],ring[i],prev[j],ring[j]]:
					st.add_vertex(point)
		prev = ring
	st.generate_normals()
	var part = MeshInstance3D.new()
	part.mesh = st.commit()
	part.material_override = material(paint)
	root.add_child(part)
	return part

func create(data):
	profile = data.duplicate()
	skin = Person.SKIN[data.skin]
	hair = Person.HAIR[data.hair]
	jacket = JACKETS[data.get("jacket",0)]
	quality = 2
	body = group(self)
	oval(self,Vector3(0,.006,0),Vector3(.85,.009,.54),"0d1017b8")
	for side in [-1,1]:
		leg(side)
	armature()
	face = group(body,Vector3(0,1.657,-.018))
	head()
	haircut(data.get("cut",0))
	batch(face)
	batch(body)
	pose(0.)

func leg(side):
	var leg_root = group(self,Vector3(side*.134,0,side*.039))
	leg_root.rotation.y = side*.136
	shell(leg_root,[[.114,.089,.092,0],[.225,.101,.105,0],[.381,.106,.10,-.01],[.441,.117,.127,-.021],[.484,.109,.114,-.01],[.73,.133,.137,.004],[.873,.14,.123,0],[.88,0,0,0]],DENIM)
	box(leg_root,Vector3(side*.108,.631,.004),Vector3(.043,.16,.154),"343e4c")
	box(leg_root,Vector3(side*.112,.69,.005),Vector3(.052,.053,.172),"454c57")
	drum(leg_root,Vector3(0,.182,0),Vector3(.207,.053,.204),"485261")
	oval(leg_root,Vector3(0,.052,-.057),Vector3(.227,.106,.401),"15191d")
	oval(leg_root,Vector3(0,.075,-.061),Vector3(.211,.13,.385),"6b5140")
	oval(leg_root,Vector3(0,.094,-.046),Vector3(.217,.147,.38),BOOT)
	drum(leg_root,Vector3(0,.13,0),Vector3(.202,.088,.211),BOOT)
	for i in 3:
		box(leg_root,Vector3(0,.153-i*.01,-.106-i*.022),Vector3(.086,.01,.012),"bea483")
	batch(leg_root)

func armature():
	drum(body,Vector3(0,1.46,0),Vector3(.185,.2,.17),skin)
	shell(body,[[.77,0,0,0],[.79,.248,.16,0],[.905,.261,.181,0],[1.045,.244,.157,0],[1.308,.29,.185,0],[1.375,.259,.175,0],[1.432,.139,.118,0],[1.433,.068,.07,0]],jacket)
	shell(body,[[.787,.247,.164,0],[.855,.266,.181,0]],SEAM)
	shell(body,[[1.212,.287,.182,0],[1.253,.293,.188,0]],TRIM)
	# Ribbed collar, back lettering, zipper and a laminated identity badge.
	drum(body,Vector3(0,1.428,0),Vector3(.32,.09,.279),SEAM)
	drum(body,Vector3(0,1.43,0),Vector3(.328,.017,.282),TRIM)
	box(body,Vector3(0,1.109,-.164),Vector3(.031,.611,.024),SEAM)
	box(body,Vector3(0,1.105,-.18),Vector3(.006,.584,.01),"96816b")
	box(body,Vector3(0,1.332,-.191),Vector3(.021,.049,.008),"e0ab57")
	var badge = group(body,Vector3(-.136,1.155,-.189))
	badge.rotation.y = .22
	badge.rotation.z = .045
	box(badge,Vector3.ZERO,Vector3(.135,.091,.01),TRIM)
	box(badge,Vector3(0,.033,-.006),Vector3(.134,.021,.005),SEAM)
	box(badge,Vector3(.039,-.012,-.007),Vector3(.037,.045,.005),"6d817f")
	for i in 3:
		box(badge,Vector3(-.024,-.014*i,-.007),Vector3(.06 if i==0 else .046,.006,.003),"604535")
	sign_text(body,"NACHTMARKT",Vector3(0,1.307,.175),.046,TRIM)
	for s in [-1,1]:
		box(body,Vector3(s*.163,.983,-.135),Vector3(.025,.16,.028),SEAM).rotation.z = -s*.72
		var arm = group(body,Vector3(s*.275,1.327,0))
		arms.append(arm)
		shell(arm,[[-.492,.071,.074,0],[-.439,.088,.091,0],[-.302,.104,.108,0],[-.235,.091,.102,0],[-.141,.106,.105,0],[.004,.11,.108,0],[.066,.066,.073,0],[.081,0,0,0]],jacket)
		drum(arm,Vector3(0,-.093,0),Vector3(.221,.043,.226),TRIM)
		drum(arm,Vector3(0,-.141,0),Vector3(.224,.018,.224),SEAM)
		drum(arm,Vector3(0,-.485,0),Vector3(.155,.066,.155),SEAM)
		drum(arm,Vector3(0,-.471,0),Vector3(.162,.012,.162),TRIM)
		oval(arm,Vector3(0,-.564,0),Vector3(.106,.173,.134),skin)
		oval(arm,Vector3(-s*.033,-.565,-.053),Vector3(.054,.103,.057),skin).rotation.x=.36

func head():
	shell(face,[[-.192,.048,.067,-.073],[-.167,.108,.122,-.04],[-.072,.162,.169,-.018],[.027,.179,.19,.003],[.15,.168,.176,.009],[.199,.091,.099,.009],[.205,0,0,0]],skin)
	for s in [-1,1]:
		oval(face,Vector3(.161*s,-.029,.005),Vector3(.064,.094,.051),skin)
		var eye = group(face,Vector3(s*.066,.002,-.17))
		eyes.append(eye)
		eye.rotation.y = -s*.156
		oval(eye,Vector3.ZERO,Vector3(.064,.035,.017),"ffe4c9")
		oval(eye,Vector3(-s*.003,0,-.008),Vector3(.026,.034,.01),"261c1c")
		oval(eye,Vector3(.003,.005,-.014),Vector3(.007,.007,.004),"!ffffff")
		box(eye,Vector3(0,.015,-.007),Vector3(.066,.007,.01),BOOT)
		box(face,Vector3(.066*s,.047,-.173),Vector3(.079,.016,.014),hair).rotation.z=.085*s
	oval(face,Vector3(0,-.036,-.176),Vector3(.049,.084,.056),skin)
	box(face,Vector3(0,-.104,-.172),Vector3(.083,.012,.012),"633c35").rotation.z=.023

func haircut(cut):
	oval(face,Vector3(0,.137,.009),Vector3(.407,.248,.411),hair)
	oval(face,Vector3(0,.052,.082),Vector3(.367,.356,.281),hair)
	for s in [-1,1]:
		oval(face,Vector3(.153*s,.087,-.034),Vector3(.084,.209,.198),hair)
	match cut:
		0:
			for i in 6:
				var tuft = oval(face,Vector3(-.131+.046*i,.118+i*.013,-.153+.005*i),Vector3(.086,.189,.127),hair)
				tuft.rotation.z = -.57
		1:
			oval(face,Vector3(0,.168,-.087),Vector3(.345,.144,.245),hair)
			for i in 5: box(face,Vector3(-.101+.05*i,.114,-.157),Vector3(.055,.058,.068),hair).rotation.z = -.12
		2:
			for i in 13:
				var a = i*TAU/13.
				oval(face,Vector3(.155*cos(a),.156+.026*sin(4*a),.149*sin(a)),Vector3(.148,.165,.161),hair)
			oval(face,Vector3(0,.209,.002),Vector3(.334,.209,.346),hair)
		3:
			oval(face,Vector3(0,-.007,.085),Vector3(.447,.496,.251),hair)
			for s in [-1,1]:
				oval(face,Vector3(.171*s,-.016,-.035),Vector3(.124,.393,.256),hair).rotation.z=s*.087
				oval(face,Vector3(s*.069,.134,-.156),Vector3(.21,.117,.122),hair).rotation.z = -s*.3
		4:
			oval(face,Vector3(0,.201,.102),Vector3(.19,.132,.204),SEAM)
			oval(face,Vector3(0,.254,.123),Vector3(.243,.167,.224),hair)
			for s in [-1,1]:
				oval(face,Vector3(.148*s,.014,-.106),Vector3(.04,.219,.054),hair).rotation.z=.12*s

func pose(dt):
	phase += dt
	var breath = sin(phase*2.52)
	body.position.y = .004*breath
	face.rotation = Vector3(.018*breath,.086*sin(.94*phase),.018*sin(phase*1.72))
	var blink = absf(fmod(phase,4.35)-2.55)
	for i in 2:
		eyes[i].scale.y = clampf(blink*14.,.055,1.)
		arms[i].rotation = Vector3(.046+.025*breath,0,(2*i-1)*(.102+.01*breath))
