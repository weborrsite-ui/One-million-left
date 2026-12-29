extends "res://world/kit.gd"

const NOTE = Vector3(2.58,1.55,-5.835)
const TILL = Vector3(3.47,1.58,.11)
const DE = ["NACHTSCHICHT", "Eine Anomalie verrät sich durch genau ein unmögliches Zeichen.", "Sprich sie nicht an. Scanne nichts.", "Zieh die Pistole aus Fach 1, ziele auf die Anomalie und schieß.", "Erst der helle Ton danach bedeutet, dass es vorbei ist.", "Bei normalen Kunden jeden Artikel einzeln scannen.", "Papa"]
const EN = ["NIGHT SHIFT","An anomaly gives itself away with exactly one impossible sign.","Don't speak to it. Don't scan anything.","Draw the pistol from slot 1, aim at the anomaly and shoot.","Wait for the high chime. That means it's over.","For ordinary customers, scan each item separately.","Dad"]
var arrows = []
var pin
var sheet
var step = -1

var page
func build(en,fr=false):
	build_chores()
	page = EN.map(preload("res://game/lang.gd").fr) if fr else (EN if en else DE)
	sheet = group(self,NOTE)
	sheet.rotation.z = -.042
	box(sheet,Vector3(0,0,-.021),Vector3(1.,1.22,.028),"422f20")
	box(sheet,Vector3.ZERO,Vector3(.935,1.15,.016),"ebd397")
	box(sheet,Vector3(0,.396,.011),Vector3(.841,.164,.009),"a42c1a")
	sign_text(sheet,page[0],Vector3(0,.402,.02),.113,"ffeac1")
	var short = ["NICHT ANSPRECHEN","NICHT SCANNEN","PISTOLE   /   FACH 1","ZIELEN & SCHIESSEN"] if not en else ["DO NOT TALK","DO NOT SCAN","PISTOL   /   SLOT 1","AIM & SHOOT"]
	if fr: short = ["NE PAS PARLER","NE RIEN SCANNER","PISTOLET   /   CASE 1","VISER ET TIRER"]
	for i in 4:
		sign_text(sheet,short[i],Vector3(0,.196-i*.147,.021),.066,"3f2315")
		box(sheet,Vector3(0,.131-i*.147,.016),Vector3(.797,.008,.004),"865e37")
	sign_text(sheet,"—  "+page[6],Vector3(.237,-.432,.027),.061,"843c22",0,TEXT)
	for x in [-.294,.294]:
		box(sheet,Vector3(x,.565,.024),Vector3(.236,.089,.009),"c4b58a").rotation.z = x*.7
	pin = group(self)
	for i in 8:
		arrows.append(chevron(self))
	var pointer = chevron(pin)
	pointer.rotation.x = -PI*.5
	pointer.scale = Vector3.ONE*.61

func chevron(parent):
	var g = group(parent)
	for sign_dir in [-1,1]:
		var arm = box(g,Vector3(sign_dir*.129,0,0),Vector3(.383,.014,.101),"!ffca6c")
		arm.rotation.y = -sign_dir*.67
		arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return g

func update(now,t,player,target=NOTE):
	step = now
	pin.visible = step<2
	if step>=2:
		for g in arrows: g.visible = false
		return
	if step<=0:
		pin.position = target+Vector3.UP*((.82 if step==0 else .34 if target.y<.1 else 1.04 if target==BROOM else .46)+.05*sin(t*3.))
		pin.rotation.y = atan2(player.x-target.x,player.z-target.z)
		var path = (target-player)*Vector3(1,0,1)
		for i in arrows.size():
			var arrow = arrows[i]
			var distance = .48+(i+fmod(t*1.56,1.))*.63
			arrow.visible = distance<path.length()-.6
			arrow.position = Vector3(player.x,.024,player.z)+path.normalized()*distance
			arrow.rotation.y = atan2(-path.x,-path.z)
			arrow.scale = Vector3.ONE*.77
		return
	pin.position = Vector3(3.47,1.73,1.44)+Vector3.UP*.065*sin(t*3.)
	pin.rotation.y = PI
	for i in arrows.size():
		var f = (i+fmod(t*1.56,1.))/arrows.size()
		var z = lerpf(-4.83,.12,f)
		var x = 2.58 + .87*smoothstep(-1.6,.18,z)
		var g = arrows[i]
		g.position = Vector3(x,.024,z)
		g.rotation.y = PI+.52 if z> -1.6 else PI
		g.scale = Vector3.ONE*(.83+.18*sin(t*5.-i*.75))
		g.visible = absf(player.z-z)>.36

const Run = preload("res://game/run.gd")
const SWITCH = Vector3(1.76,1.38,-5.83)
const BROOM = Vector3(5.34,.83,-5.55)
var rocker
var brush
var stains = []
var sweep_time = 0.
var sweeping = -1

func build_chores():
	var plate = group(self,SWITCH)
	box(plate,Vector3.ZERO,Vector3(.28,.39,.11),"413e37")
	box(plate,Vector3(0,0,.056),Vector3(.25,.36,.025),"cab990")
	box(plate,Vector3(0,.122,.073),Vector3(.087,.025,.014),"!ff982d")
	rocker = box(plate,Vector3(0,-.024,.081),Vector3(.156,.198,.064),"ede0bf")
	box(plate,Vector3(0,1.21,-.055),Vector3(.04,2.1,.042),"534c41")
	brush = group(self)
	drum(brush,Vector3(0,.91,0),Vector3(.049,1.57,.049),"bc8243")
	drum(brush,Vector3(0,1.6,0),Vector3(.06,.22,.06),"892f23")
	drum(brush,Vector3(0,.22,0),Vector3(.071,.17,.071),"535555")
	box(brush,Vector3(0,.133,0),Vector3(.59,.077,.14),"993a24")
	for j in 17:
		box(brush,Vector3((j-8)*.033,.052,0),Vector3(.033,.098,.12),"d6ae6b" if j%3 else "926239").rotation.z = (8-j)*.021
	batch(brush)
	brush.position = Vector3(BROOM.x,.003,BROOM.z+.1)
	var rng = RandomNumberGenerator.new()
	rng.seed = 713
	for at in Run.MUD:
		var img = Image.create(48,40,false,Image.FORMAT_RGBA8)
		for y in 40:
			for x in 48:
				var p = Vector2((x-24.)/21.,(y-20.)/17.)
				var edge = p.length()+.13*sin(5.*p.angle())+.08*cos(9.*p.angle())+rng.randf_range(-.09,.09)
				if edge>.86 and rng.randf()>.065: continue
				var shade = "422919" if edge>.7 else ("795032" if sin(p.x*11.+p.y*4.)>.48 else "603b21")
				img.set_pixel(x,y,Color(shade)*Color.WHITE.darkened(rng.randf_range(0,.23)))
		var mat = StandardMaterial3D.new()
		mat.albedo_texture = ImageTexture.create_from_image(img)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.roughness = .33
		var stain = MeshInstance3D.new()
		stain.mesh = PlaneMesh.new()
		stain.mesh.size = Vector2(1.46,1.22)
		stain.material_override = mat
		add_child(stain)
		stain.position = at
		stain.rotation.y = rng.randf_range(-.6,.6)
		stains.append(stain)

func waypoint(s,player):
	match s.tutorial:
		Run.LIGHT: return SWITCH
		Run.CLEAN:
			if not s.broom: return BROOM
			var nearest = -1
			for i in Run.MUD.size():
				if i in s.swept: continue
				if nearest<0 or player.distance_to(Run.MUD[i])<player.distance_to(Run.MUD[nearest]): nearest = i
			if nearest>=0: return Run.MUD[nearest]
		1: return Vector3(3.47,1.3,1.53)
	return NOTE

func chores(s,dt,eye,playing):
	rocker.rotation.x = -.3 if s.tutorial==Run.LIGHT else .3
	if playing: sweep_time = maxf(0.,sweep_time-dt)
	for i in stains.size():
		var moving = sweep_time>0 and sweeping==i
		stains[i].visible = moving or (s.tutorial<0 and not i in s.swept)
		stains[i].scale.x = maxf(.001,sweep_time/.62) if moving else 1.
	if sweep_time>0:
		var phase = TAU*sweep_time/.62
		brush.position = Run.MUD[sweeping]+Vector3.RIGHT*.48*cos(phase)
		brush.rotation = Vector3(.21,0,.24*sin(phase))
	elif s.broom:
		brush.visible = playing
		brush.global_transform = eye.global_transform*Transform3D(Basis(Vector3.RIGHT,.76),Vector3(.35,-.73,-.84))
		return
	else:
		brush.position = Vector3(BROOM.x,.003,BROOM.z+.1)
		brush.rotation = Vector3(-.14,0,0)
	brush.visible = true
