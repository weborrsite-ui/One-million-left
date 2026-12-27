extends SceneTree
# Snapshot the existing playable geometry in metres for Blender.
var records=[]
var shapes={}
var shop
func _initialize():
	call_deferred("run")
func run():
	shop=load("res://world/shop.gd").new()
	root.add_child(shop)
	var settings=load("res://game/settings.gd").new()
	settings.initialize({})
	shop.build(settings.v)
	walk(shop)
	var f=FileAccess.open("user://survey.json",FileAccess.WRITE)
	f.store_string(JSON.stringify([shapes,records]))
	print(f.get_path_absolute(), " objects ",records.size())
	f.close()
	quit()
func xyz(v): return [v.x,v.y,v.z]
func add(mesh,t,m):
	var id=str(mesh.get_instance_id())
	if not shapes.has(id):
		var arr=[]
		for p in mesh.get_faces(): arr.append(xyz(p))
		shapes[id]=arr
	var c=m.albedo_color if m is StandardMaterial3D else m.get_shader_parameter("tint")
	if c==null: c=Color.WHITE
	records.append([id,xyz(t.origin),xyz(t.basis.x),xyz(t.basis.y),xyz(t.basis.z),c.to_html(),m is StandardMaterial3D and m.shading_mode==0])
func walk(n):
	if n is MeshInstance3D and n.mesh is CylinderMesh: return
	if n==shop.rain or n.name=="NightWorld": return
	if n is MultiMeshInstance3D:
		for i in n.multimesh.instance_count:
			add(n.multimesh.mesh,n.global_transform*n.multimesh.get_instance_transform(i),n.material_override)
	elif n is MeshInstance3D and n.material_override:
		add(n.mesh,n.global_transform,n.material_override)
	elif n is Label3D:
		records.append(["label",xyz(n.global_position),xyz(n.global_basis.x),xyz(n.global_basis.y),xyz(n.global_basis.z),n.modulate.to_html(),n.text,n.pixel_size*n.font_size])
	elif n is OmniLight3D:
		records.append(["light",xyz(n.global_position),n.light_color.to_html(),n.light_energy,n.omni_range])
	for k in n.get_children(): walk(k)
