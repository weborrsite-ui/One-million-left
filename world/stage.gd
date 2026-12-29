extends SubViewport

var eye = Camera3D.new()
var env = Environment.new()
var screen = TextureRect.new()
var film = ShaderMaterial.new()
var scene = Node3D.new()
var sun = DirectionalLight3D.new()
var scale_percent = 100

func start(root):
	own_world_3d = true
	render_target_update_mode = UPDATE_ALWAYS
	root.add_child(self)
	add_child(scene)
	scene.add_child(eye)
	scene.add_child(sun)
	sun.rotation_degrees = Vector3(-19.,165.,0)
	sun.light_energy = 0.26
	sun.light_color = Color("7bc8ff")
	eye.current = true
	eye.near = 0.035
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var night = ShaderMaterial.new()
	night.shader = preload("res://world/midnight.gdshader")
	env.sky.sky_material = night
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.background_color = Color("101d2a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a6c1d6")
	env.ambient_light_energy = .41
	env.fog_enabled = true
	env.fog_light_color = Color("0c2940")
	env.fog_density = .017
	eye.environment = env
	root.add_child(screen)
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	screen.texture = get_texture()
	film.shader = preload("res://ui/film.gdshader")
	screen.material = film
	resize_view(100)

func resize_view(percent, limit=0):
	scale_percent = clampi(percent,25,150)
	var native = Vector2(get_window().size)
	var factor = scale_percent * .01
	if limit > 0:
		factor = minf(factor,float(limit)/native.x)
	size = Vector2i((native*factor).round()).max(Vector2i(16,16))

func shot(at, target, angle=60):
	eye.position = at
	eye.look_at(target)
	eye.fov = angle
