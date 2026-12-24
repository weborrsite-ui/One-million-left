extends RefCounted

const KEYS = {"forward":KEY_W,"back":KEY_S,"left":KEY_A,"right":KEY_D,"run":KEY_SHIFT,"use":KEY_E,"pause":KEY_ESCAPE,"pistol":KEY_1,"night_vision":KEY_N}
var pos = Vector3(3.4,1.58,.12)
var yaw = PI
var pitch = -.09
var stride = 0.0
var stick = Vector2.ZERO
var move_id = -1
var look_id = -1
var running = false
var turning = 0.0
var opts = {}

func setup(settings):
	opts = settings
	for action in KEYS:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		var event = InputEventKey.new()
		event.physical_keycode = int(opts.get(action,KEYS[action]))
		InputMap.action_add_event(action,event)
	for pair in [["primary",MOUSE_BUTTON_LEFT],["prev",MOUSE_BUTTON_WHEEL_UP],["next",MOUSE_BUTTON_WHEEL_DOWN]]:
		if not InputMap.has_action(pair[0]):
			InputMap.add_action(pair[0])
			var ev = InputEventMouseButton.new()
			ev.button_index = pair[1]
			InputMap.action_add_event(pair[0],ev)

func reset():
	stick = Vector2.ZERO
	move_id = -1
	look_id = -1
	running = false
	for k in KEYS:
		Input.action_release(k)

func aim(delta, touch):
	var k = .002*opts.get("sensitivity",1.0)*opts.get("touch" if touch else "mouse",1.0)
	yaw -= delta.x*k
	pitch = clampf(pitch-delta.y*k*(-1 if opts.get("invert",false) else 1),-1.42,1.35)
	turning = minf(1,turning+absf(delta.x*k))

func pointer(e, center, radius, width):
	if e is InputEventScreenTouch:
		if not e.pressed:
			if e.index == move_id:
				move_id = -1
				stick = Vector2.ZERO
			if e.index == look_id:
				look_id = -1
		elif e.position.distance_to(center)<radius*1.65 and move_id == -1:
			move_id = e.index
			stick = ((e.position-center)/radius).limit_length()
		elif e.position.x>width*.36 and look_id == -1:
			look_id = e.index
	elif e is InputEventScreenDrag:
		if e.index == move_id:
			stick = ((e.position-center)/radius).limit_length()
		elif e.index == look_id:
			aim(e.relative,true)
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and e.device != -1:
		aim(e.relative,false)

func orient(camera):
	camera.position = pos + Vector3.UP*(.023*sin(stride) if opts.get("shake",true) else 0)
	camera.rotation = Vector3(pitch,yaw,0)
	camera.fov = opts.get("fov",73)

func walk(dt, walls, camera):
	var axis = (Input.get_vector("left","right","forward","back")+stick).limit_length()
	var speed = 4.9 if running or (Input.is_action_pressed("run") and not opts.get("toggle",false)) else 2.85
	var step = Vector3(axis.x,0,axis.y).rotated(Vector3.UP,yaw)*dt*speed
	for i in [0,2]:
		var next = pos
		next[i] += step[i]
		var free = absf(next.x)<14.5 and next.z<16 and next.z>-9.55
		for rect in walls:
			if rect.has_point(Vector2(next.x,next.z)):
				free = false
				break
		if free:
			pos = next
	stride += step.length()*4
	orient(camera)
	turning = maxf(0,turning-dt*3)
