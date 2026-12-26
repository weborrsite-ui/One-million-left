extends RefCounted

const KEYS = {"forward":KEY_W,"back":KEY_S,"left":KEY_A,"right":KEY_D,"run":KEY_SHIFT,"use":KEY_E,"pause":KEY_ESCAPE,"pistol":KEY_1,"night_vision":KEY_N}
var pos = Vector3(3.4,1.58,.12)
var yaw = PI
var pitch = -.09
var stride = 0.0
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
	running = false
	for k in KEYS:
		Input.action_release(k)

func aim(delta):
	var k = .002*opts.get("sensitivity",1.0)*opts.get("mouse",1.0)
	yaw -= delta.x*k
	pitch = clampf(pitch-delta.y*k*(-1 if opts.get("invert",false) else 1),-1.42,1.35)
	turning = minf(1,turning+absf(delta.x*k))

func orient(camera):
	camera.position = pos + Vector3.UP*(.023*sin(stride) if opts.get("shake",true) else 0)
	camera.rotation = Vector3(pitch,yaw,0)
	camera.fov = opts.get("fov",73)

func walk(dt, walls, camera):
	var axis = Input.get_vector("left","right","forward","back")
	var speed = 4.9 if running or (Input.is_action_pressed("run") and not opts.get("toggle",false)) else 2.85
	var step = Vector3(axis.x,0,axis.y).rotated(Vector3.UP,yaw)*dt*speed
	for i in [0,2]:
		var next = pos
		next[i] += step[i]
		var free = absf(next.x)<30. and next.z<31 and next.z>-24
		for rect in walls:
			if rect.has_point(Vector2(next.x,next.z)):
				free = false
				break
		if free:
			pos = next
	stride += step.length()*4
	orient(camera)
	turning = maxf(0,turning-dt*3)
