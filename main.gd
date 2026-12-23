extends Control
var stage = preload("res://world/stage.gd").new()
var controls = preload("res://game/controls.gd").new()
func _ready():
	stage.start(self)
	controls.setup({})
	stage.shot(Vector3(0,1.7,5),Vector3.ZERO)
	var sample = MeshInstance3D.new()
	sample.mesh = PlaneMesh.new()
	stage.scene.add_child(sample)

func _process(dt):
	controls.walk(dt,[],stage.eye)

func _input(e):
	if e.is_action_pressed("primary"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if e.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	controls.pointer(e, Vector2(130,size.y-135),96,size.x)
