extends Control

# A small edge marker keeps the next waypoint findable after walking past it.
var color = Color("ffcd74")

func track(eye,point,screen):
	var offset = eye.to_local(point)
	var half = screen*.5
	var ahead = not eye.is_position_behind(point)
	var viewport_size = eye.get_viewport().get_visible_rect().size
	if ahead and Rect2(viewport_size*.085,viewport_size*.83).has_point(eye.unproject_position(point)):
		visible = false
		return
	visible = true
	var direction = Vector2(offset.x,-offset.y).normalized()
	if not ahead: direction = Vector2(-1 if offset.x<0 else 1,0)
	position = half+direction*minf(half.x*.81/maxf(.001,absf(direction.x)),half.y*.55/maxf(.001,absf(direction.y)))
	rotation = direction.angle()

func _draw():
	var points = PackedVector2Array([Vector2(-12,-16),Vector2(12,0),Vector2(-12,16)])
	draw_polyline(points,Color("141410"),12.)
	draw_polyline(points,color,6.)
