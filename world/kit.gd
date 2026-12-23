extends Node3D
const HEAD = preload("res://assets/Anton.ttf")
const TEXT = preload("res://assets/Barlow.ttf")
var mats = {}
var shapes = {}
var quality = 1

func group(parent, at=Vector3.ZERO):
	var n = Node3D.new()
	parent.add_child(n)
	n.position = at
	return n

func material(paint):
	if paint is Material:
		return paint
	if not mats.has(paint):
		var m = StandardMaterial3D.new()
		var tint = Color(paint.trim_prefix("!"))
		m.albedo_color = tint
		m.roughness = .93
		if paint.begins_with("!"):
			m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		if tint.a < 1:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		mats[paint] = m
	return mats[paint]

func concrete(tint, worn=.25, pattern=0, detail=32):
	var m = ShaderMaterial.new()
	m.shader = preload("res://world/surface.gdshader")
	m.set_shader_parameter("tint",Color(tint))
	m.set_shader_parameter("worn",worn)
	m.set_shader_parameter("pattern",float(pattern))
	m.set_shader_parameter("detail",float(detail))
	return m

# Split the shared vertices so each polygon has one hard lighting normal.
func faceted(primitive):
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var faces = primitive.get_faces()
	for i in range(0,faces.size(),3):
		var a = faces[i]
		var b = faces[i+1]
		var c = faces[i+2]
		if (b-a).cross(c-a).length_squared()<.000000001: continue
		st.add_vertex(a)
		st.add_vertex(b)
		st.add_vertex(c)
	st.generate_normals()
	return st.commit()

func piece(parent, shape, at, dims, paint):
	var n = MeshInstance3D.new()
	if not shapes.has(shape):
		var mesh
		if shape == 0:
			mesh = BoxMesh.new()
		elif shape == 1:
			mesh = SphereMesh.new()
			mesh.radial_segments = 6+quality*2
			mesh.rings = 3+quality
		else:
			mesh = CylinderMesh.new()
			mesh.radial_segments = 6+quality*2
			mesh.height = 1
			if shape == 3:
				mesh.top_radius = .012
		shapes[shape] = faceted(mesh) if shape!=0 else mesh
	n.mesh = shapes[shape]
	n.material_override = material(paint)
	n.position = at
	n.scale = dims
	parent.add_child(n)
	return n

func box(parent,at,dims,paint):
	return piece(parent,0,at,dims,paint)

func oval(parent,at,dims,paint):
	return piece(parent,1,at,dims,paint)

func drum(parent,at,dims,paint):
	return piece(parent,2,at,dims,paint)

func sign_text(parent, caption, at, height, paint, angle=0, font=HEAD):
	var n = Label3D.new()
	n.font = font
	n.font_size = 82
	n.outline_size = 0
	n.text = caption
	n.modulate = Color(paint)
	n.pixel_size = height/81.
	n.position = at
	n.rotation_degrees.y = angle
	n.double_sided = false
	parent.add_child(n)
	return n

func lamp(parent,at,color,energy,radius):
	var light = OmniLight3D.new()
	light.light_color = Color(color)
	light.position = at
	light.light_energy = energy
	light.omni_range = radius
	light.omni_attenuation = 1.5
	parent.add_child(light)
	return light

# Only statically placed primitives sharing a parent are grouped.
func batch(parent):
	var bins = {}
	for n in parent.get_children():
		if n is MeshInstance3D:
			var id = str(n.mesh.get_instance_id(),"_",n.material_override.get_instance_id())
			if not bins.has(id):
				bins[id] = []
			bins[id].append(n)
	for nodes in bins.values():
		if nodes.size()<3:
			continue
		var m = MultiMesh.new()
		m.transform_format = MultiMesh.TRANSFORM_3D
		m.mesh = nodes[0].mesh
		m.instance_count = nodes.size()
		var inst = MultiMeshInstance3D.new()
		inst.multimesh = m
		inst.material_override = nodes[0].material_override
		parent.add_child(inst)
		for index in nodes.size():
			var n = nodes[index]
			m.set_instance_transform(index,n.transform)
			n.free()
