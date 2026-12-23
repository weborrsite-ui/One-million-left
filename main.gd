extends Control
var stage = preload("res://world/stage.gd").new()
func _ready():
	stage.start(self)
	stage.shot(Vector3(0,1.7,5),Vector3.ZERO)
	var sample = MeshInstance3D.new()
	sample.mesh = PlaneMesh.new()
	stage.scene.add_child(sample)
