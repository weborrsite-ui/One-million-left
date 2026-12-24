extends Control

# Icons are drawn at UI resolution, independent of the internal 3D resolution.
var kind = ""
var ink = Color.WHITE

func init(id,col):
	kind = id
	ink = col
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	return self

func path(points,width=1.86):
	var line = PackedVector2Array()
	for i in range(0,points.size(),2):
		line.append(Vector2(points[i],points[i+1]))
	draw_polyline(line,ink,width,true)
	for v in line: draw_circle(v,width*.485,ink,true,-1,true)

func circle(x,y,r,filled=false):
	draw_circle(Vector2(x,y),r,ink,filled,-1. if filled else 1.9,true)

func _draw():
	if kind=="barcode":
		var x = 0.
		var i = 0
		while x<size.x-3:
			var width = [1.,2.,1.,1.,3.,1.,4.,1.,2.,2.,1.][i%11]
			draw_rect(Rect2(x,0,width,size.y),ink)
			x += width + (1. if i%3 else 3.)
			i += 1
		return
	if kind=="frame":
		for x in [1,-1]:
			for y in [1,-1]:
				var o = Vector2(0 if x>0 else size.x,0 if y>0 else size.y)
				draw_line(o,o+Vector2(x*19,0),ink,2.)
				draw_line(o,o+Vector2(0,y*19),ink,2.)
		return
	draw_set_transform(Vector2.ZERO,0.,size/24.)
	match kind:
		"back":
			path([10,5,3,12,10,19])
			path([3,12,21,12])
		"next":
			path([14,5,21,12,14,19])
			path([3,12,21,12])
		"left": path([15,5,8,12,15,19],2.35)
		"right": path([9,5,16,12,9,19],2.35)
		"person":
			circle(12,7,4.55)
			path([3,21,3,18,5,15,9,14,15,14,19,15,21,18,21,21,3,21])
		"paw":
			for v in [Vector2(3.9,10),Vector2(9,5.5),Vector2(15,5.5),Vector2(20.1,10)]:
				circle(v.x,v.y,2.38,true)
			circle(12,15,4.8,true)
			circle(8.15,17.85,3.55,true)
			circle(15.85,17.85,3.55,true)
			draw_rect(Rect2(8,15,8,5),ink)
		"check": path([4,12,10,18,20,6],2.7)
		"dice":
			path([5,2.5,19,2.5,21.5,5,21.5,19,19,21.5,5,21.5,2.5,19,2.5,5,5,2.5])
			for i in [7.6,16.4]:
				for j in [7.6,16.4]: circle(i,j,1.45,true)
			circle(12,12,1.45,true)
		"edit":
			path([3,21,4,16,17,3,21,7,8,20,3,21])
			path([14,6,18,10])
		"key":
			circle(7.5,7.5,5.55)
			circle(6.7,6.7,1.5,true)
			path([11.6,11.6,21,21,21,18],2.3)
			path([16,16,18.3,13.7],2.2)
		"zoom","out":
			circle(10.3,10.3,7.55)
			path([16,16,21.8,21.8],2.55)
			path([7,10.3,13.6,10.3])
			if kind=="zoom": path([10.3,7,10.3,13.6])
		"rotate":
			draw_arc(Vector2(12,12),8.35,-1.62*PI,.04*PI,34,ink,2.,true)
			path([14,15,9,20,15,22])
		"play":
			draw_colored_polygon(PackedVector2Array([Vector2(5,2),Vector2(21,12),Vector2(5,22)]),ink)
		"save":
			path([3,3,17,3,21,7,21,21,3,21,3,3])
			path([7,3,7,9,16,9,16,3])
			path([7,21,7,14,17,14,17,21])
		"settings":
			for i in 3:
				var y = 5+7*i
				var x = [9,16,7][i]
				path([2,y,x-3,y])
				path([x+3,y,22,y])
				circle(x,y,2.72)
		"credits":
			circle(12,12,9.3)
			path([12,11,12,17],2.3)
			circle(12,7.3,1.2,true)
		"pause":
			for i in [5,14]: draw_rect(Rect2(i,4,5,16),ink)
		"run":
			circle(16.1,3.9,2.12,true)
			path([4,11,7,7,13,7,17,12,21,11])
			path([13,7,9,14,15,16,16,22],2.65)
			path([9,14,6,19,2,18],2.2)
		"mail":
			path([2,4,22,4,22,20,2,20,2,4])
			path([3,5,12,13,21,5])
		"clock":
			circle(12,12,9.45)
			path([12,6,12,12,16,14])
		"close":
			path([5,5,19,19])
			path([5,19,19,5])
		"eye":
			path([1,12,6,6,12,4,18,6,23,12,18,18,12,20,6,18,1,12])
			circle(12,12,4.)
		"bag":
			path([4,7,20,7,22,21,2,21,4,7])
			path([8,10,8,5,10,2,14,2,16,5,16,10])
		"heart":
			draw_colored_polygon(PackedVector2Array([Vector2(2,5),Vector2(8,5),Vector2(12,9),Vector2(16,5),Vector2(22,5),Vector2(22,12),Vector2(12,22),Vector2(2,12)]),ink)
