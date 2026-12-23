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
	stage.scene.add_child(dog)
	dog.create(0)
	feed.setup(stage,shop,{})
	_spawn()

func _process(dt):
	if Input.is_action_just_pressed("cams"):
		viewing = not viewing
		if viewing: feed.tune(1)
		else: feed.stop()
	if viewing: feed.update(dt)
	else: controls.walk(dt,shop.walls,stage.eye)
	npc.travel(dt)
	npc.pose(dt,Indicator.effect(sample_id,viewing))
	dog.animate(dt,controls.pos,Indicator.read(sample_id,"dog"),false)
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
const Indicator = preload("res://game/indicator.gd")
var sample_id = -1
var feed = preload("res://world/cctv.gd").new()
var viewing = false
var dog = preload("res://world/dog.gd").new()
var npc
func _spawn():
	npc = preload("res://world/customer.gd").new()
	stage.scene.add_child(npc)
	sample_id = randi()%100
	npc.create({"seed":randi(),"special":false,"level":1,"mood":1,"ready":false},1)
