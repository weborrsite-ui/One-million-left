extends Control
var stage = preload("res://world/stage.gd").new()
var shop = preload("res://world/shop.gd").new()
var controls = preload("res://game/controls.gd").new()
func _ready():
	stage.start(self)
	controls.setup({})
	stage.shot(Vector3(0,1.7,5),Vector3.ZERO)
	stage.scene.add_child(shop)
	shop.build([],1,{})
	_spawn()

func _process(dt):
	controls.walk(dt,shop.walls,stage.eye)
	npc.travel(dt)
	npc.pose(dt)
	if npc.at_till and Input.is_action_just_pressed("use"):
		npc.queue_free()
		_spawn()
	shop.animate(dt,Time.get_ticks_msec()*.001,true,1,controls.pos.distance_to(Vector3(0,1.55,4))<2)

func _input(e):
	if e.is_action_pressed("primary"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	controls.pointer(e, Vector2(130,size.y-135),96,size.x)
var npc
func _spawn():
	npc = preload("res://world/customer.gd").new()
	stage.scene.add_child(npc)
	npc.create({"seed":randi(),"special":false,"level":1,"mood":1,"ready":false},1)
