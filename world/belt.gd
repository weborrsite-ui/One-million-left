extends "res://world/kit.gd"

# A basket is indexed by position on the belt, never by product type.
const Indicator = preload("res://game/indicator.gd")
var tag
var tag_lands = 0.
var language = 0
const NAMES = ["MILCH","BROT","KAFFEE","REIS","APFEL","KÄSE","TEE","SALZ","PASTA","SEIFE","ZUCKER","SAFT"]
const COLORS = ["487da0","b66a31","a03124","d0b570","729045","e8ba44","386747","578db1","ad3e2a","66aaa3","984661","de692f"]
const PAPER = "f1dcb3"
const ORIGIN = Vector3(3.49,1.087,1.54)
const SPACING = .435
const SLIDE = .48
const DELAY = .32
var packages = {}
var selected = -1
var age = 0.
var placing = 0.
var white = StandardMaterial3D.new()

func _init():
	white.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	white.cull_mode = BaseMaterial3D.CULL_FRONT
	white.albedo_color = Color.WHITE

func clear():
	for child in get_children(): child.free()
	packages.clear()
	tag = null
	selected = -1
	age = 0.
	placing = 0.

func put_down(customer, restored=false, player="Alex"):
	clear()
	var count = customer.items.size()
	for i in count:
		var center = ORIGIN+Vector3((i-(count-1)*.5)*SPACING,0,0)
		var type = customer.items[i]
		if type==4 and customer.get("id",-1)==Indicator.APPLE_NOTE:
			# The receipt stays on the belt if this item is scanned before the others.
			tag_lands = SLIDE+i*DELAY
			tag = group(self,center+Vector3(0,.29,-.06))
			tag.rotation.z = .055
			box(tag,Vector3.ZERO,Vector3(.375,.119,.007),"!ebd8a1")
			box(tag,Vector3(0,-.076,0),Vector3(.018,.064,.012),"b4a375")
			var ink = sign_text(tag,player,Vector3(0,.004,-.006),.074,"82161c",180,TEXT)
			var width = TEXT.get_string_size(player,HORIZONTAL_ALIGNMENT_LEFT,-1,82).x*ink.pixel_size
			ink.scale.x = minf(1.,.338/maxf(.01,width))
		if i in customer.scanned: continue
		var base = group(self)
		var geometry = group(base)
		var dims = product(geometry,type)
		var border = group(base)
		for part in geometry.get_children():
			if part is MeshInstance3D and minf(part.scale.x,minf(part.scale.y,part.scale.z))>.015:
				var outline = MeshInstance3D.new()
				border.add_child(outline)
				outline.mesh = part.mesh
				outline.transform = part.transform
				outline.scale += Vector3.ONE*.030
				outline.material_override = white
				outline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		border.visible = false
		oval(base,Vector3(0,.001,0),Vector3(dims.x*1.17,.003,dims.z*1.11),"080e10aa")
		packages[i] = {"node":base,"outline":border,"target":center,"size":dims,"delay":i*DELAY,"off":-1.}
	age = 2. if restored else 0.
	advance(0.)

func product(root,id):
	var wrap = COLORS[id]
	var dims = Vector3(.26,.34,.21)
	var label_y = .207
	match id:
		0,11:
			dims = Vector3(.224,.417,.212)
			box(root,Vector3(0,.158,0),Vector3(.224,.316,.212),PAPER)
			box(root,Vector3(0,.148,0),Vector3(.229,.206,.216),wrap)
			for side in [-1,1]:
				box(root,Vector3(0,.352,side*.052),Vector3(.223,.028,.139),wrap).rotation.x = .66*side
			box(root,Vector3(0,.401,0),Vector3(.222,.036,.026),PAPER)
			label_y = .173
		1:
			dims = Vector3(.341,.201,.238)
			oval(root,Vector3(0,.104,0),Vector3(.337,.211,.238),"c07735")
			for x in [-.075,0,.075]:
				oval(root,Vector3(x,.166,.0),Vector3(.033,.077,.156),"ebbd78").rotation.y = .32
			box(root,Vector3(0,.086,0),Vector3(.143,.148,.225),"863f28")
			label_y = .094
		2,7:
			dims = Vector3(.246,.309,.246)
			drum(root,Vector3(0,.15,0),Vector3(.235,.29,.235),wrap)
			for y in [.017,.294]:
				drum(root,Vector3(0,y,0),Vector3(.246,.03,.246),"aaac98")
			drum(root,Vector3(0,.142,0),Vector3(.242,.101,.242),"543127" if id==2 else "36577a")
			label_y = .152
		4:
			dims = Vector3(.308,.235,.228)
			box(root,Vector3(0,.051,0),Vector3(.302,.1,.221),"63763b")
			for x in [-.076,.076]:
				oval(root,Vector3(x,.134,0),Vector3(.151,.169,.17),"b73023")
				drum(root,Vector3(x,.217,0),Vector3(.016,.052,.016),"685134")
			label_y = .061
		_:
			if id in [5,9]:
				dims = Vector3(.307,.166,.212)
				label_y = .104
			box(root,Vector3.UP*dims.y*.5,dims,wrap)
			box(root,Vector3(0,dims.y*.19,0),Vector3(dims.x*1.007,.032,dims.z*1.008),PAPER)
			box(root,Vector3(0,dims.y*.91,0),Vector3(dims.x*1.007,.019,dims.z*1.008),"674530")
	var z = -dims.z*.5-.007
	var pair = preload("res://game/economy_config.gd").PRODUCTS[id]
	var word = preload("res://game/lang.gd").fr(pair[1]) if language==2 else pair[1]
	sign_text(root,NAMES[id] if language==0 else word.to_upper(),Vector3(0,label_y,z),.052,"fff1c8",180)
	if dims.y>.23:
		for i in 9:
			box(root,Vector3((i-4)*.009,.055,z),Vector3(.003+(i%3)*.001,.041,.002),"252827")
		box(root,Vector3(0,label_y+.057,z),Vector3(.128,.009,.002),PAPER)
	return dims

func advance(dt):
	age += dt
	if is_instance_valid(tag): tag.visible = age>=tag_lands
	placing = 0.
	for i in packages.keys():
		var p = packages[i]
		if p.off>=0.:
			p.off += dt
			var a = minf(1.,p.off/.21)
			p.node.position = p.target + Vector3(0,.06*sin(a*PI),-.36*a)
			p.node.scale = Vector3.ONE*maxf(.01,1.-a*a)
			if a>=1.:
				p.node.free()
				packages.erase(i)
			continue
		var a = clampf((age-p.delay)/SLIDE,0.,1.)
		p.node.visible = a>0.
		p.node.position = Vector3(3.44,1.34,2.24).lerp(p.target,smoothstep(0.,1.,a))+Vector3.UP*.105*sin(a*PI)
		p.node.rotation.x = (1.-a)*.31
		placing = maxf(placing,sin(a*PI))

func remove_item(i):
	if packages.has(i): packages[i].off = 0.
	highlight(-1)

func hit(eye):
	var from = eye.global_position
	if from.z>1.13 or from.distance_to(ORIGIN)>2.7: return -1
	var ray = -eye.global_basis.z
	var closest = 2.8
	var best = -1
	for i in packages:
		var p = packages[i]
		if p.off>=0. or age<p.delay+SLIDE: continue
		var box_at = p.target - Vector3(p.size.x,0,p.size.z)*.5
		var point = AABB(box_at,p.size).grow(.013).intersects_ray(from,ray)
		if point!=null and from.distance_to(point)<closest:
			best = i
			closest = from.distance_to(point)
	return best

func highlight(i):
	if i==selected: return
	if packages.has(selected): packages[selected].outline.visible = false
	selected = i
	if packages.has(i): packages[i].outline.visible = true
