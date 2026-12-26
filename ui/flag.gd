extends Control
var country = 0

func _draw():
	if country==0:
		for i in 3:
			draw_rect(Rect2(0,8*i,39,8),Color(["0a0a0b","d4262f","ffc735"][i]))
	elif country==1:
		draw_rect(Rect2(0,0,39,24),Color.WHITE)
		for i in 7: draw_rect(Rect2(0,24.*i*2/13,39,24./13),Color("b22338"))
		draw_rect(Rect2(0,0,17,13),Color("264677"))
		for i in 5:
			for j in 6-i%2: draw_circle(Vector2(1.7+j*2.7+(i%2)*1.3,1.6+i*2.4),.62,Color.WHITE)
	else:
		for i in 3:
			draw_rect(Rect2(i*13,0,13,24),Color(["1c3c82","f6f7f0","ed353b"][i]))
	draw_rect(Rect2(0,0,39,24),Color("ffffff55"),false,1.)
