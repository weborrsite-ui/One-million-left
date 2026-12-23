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

func _process(dt):
	controls.walk(dt,shop.walls,stage.eye)
	shop.animate(dt,Time.get_ticks_msec()*.001,true,1,controls.pos.distance_to(Vector3(0,1.55,4))<2)

func _input(e):
	if e.is_action_pressed("primary"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	controls.pointer(e, Vector2(130,size.y-135),96,size.x)
