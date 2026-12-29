extends RefCounted

# Each shot has a short action, then settles into a breathing idle until a click.
static func enter(g):
	g.audio.speak_intro(g.selection)
	g.key_ring.visible = g.selection==1
	g.hero.visible = g.selection!=2
	if g.selection==2:
		g.dog.position = Vector3(2.85,0,-.8)
		g.dog.rotation.y = 0.
		g.dog.act("wait",999999.)
		g.dog.destination = Vector3(2.98,0,-4.88)
		g.dog.look = Vector3(2.57,0,-5.9)
	shot(g,0.)

static func shot(g,dt):
	var t = g.timer
	var sway = sin(t*.82)
	var actor = g.hero
	actor.pose(dt)
	match g.selection:
		0:
			# As the diagnosis sinks in, the clerk looks down and Hapsi looks back.
			var turn = smoothstep(.54,2.52,t)
			var push = smoothstep(.26,5.92,t)
			actor.face.rotation += Vector3(-.48*turn,.59*turn,.06*turn)
			actor.arms[0].rotation.z -= .18*turn
			g.dog.look = Vector3(.94-1.6*turn,0,6.1-.73*turn)
			g.stage.shot(Vector3(.74-1.09*push,1.04-.33*push,7.86-1.48*push),
				Vector3(-.11+.39*push,.83-.32*push+.014*sway,4.91),44.-6.*push)
		1:
			var lift = smoothstep(0.,1.24,t)-.26*smoothstep(2.3,4.3,t)
			var swing = exp(-1.04*t)*sin(t*7.)
			actor.arms[1].rotation.x += .94*lift
			actor.face.rotation += Vector3(-.39,-.24,0)
			g.key_ring.rotation = Vector3(-actor.arms[1].rotation.x+.32*swing,.27*sway,.48*swing+.04*sway)
			for i in 2:
				g.key_ring.get_child(i).rotation.z = -.47+.88*i+.35*exp(-.8*t)*sin(t*9.+i)
			g.dog.look = actor.arms[1].global_position
			var focus = g.key_ring.global_position
			g.stage.shot(focus+Vector3(-.56+.21*lift,.09+.025*sway,.74-.18*lift),
				focus-Vector3.UP*.135,38.)
		2:
			# Track along the clear aisle before tilting up to Dad's note.
			if int(t*4.4)!=int((t-dt)*4.4) and t<2.35:
				g.audio.play("step","Dog",1.56+.07*sin(t*14.),-21.)
			var follow = smoothstep(0.,4.7,t)
			var tilt = smoothstep(2.1,5.16,t)
			g.stage.shot(Vector3(2.59+.24*follow,1.07+.33*follow,.78-4.24*follow),
				Vector3(2.84-.26*tilt,.47+1.01*tilt+.015*sway,-1.85-4.*smoothstep(0.,3.4,t)),62.-19.*tilt)

static func reaction(dog,page,t):
	if page==0:
		var lift = smoothstep(1.,2.8,t)
		dog.head.rotation.x += .45*lift-.17
		dog.head.rotation.z += .22*lift
		dog.tail.rotation.y *= .17
		var blink = smoothstep(3.55,3.8,t)-smoothstep(4.12,4.44,t)
		for eye in dog.eyes: eye.scale.y *= 1.-.94*blink
		for i in 2: dog.ears[i].rotation.z += (.22 if i else -.22)*lift
	elif page==1:
		dog.head.rotation.x += .18
	else:
		dog.head.rotation.x += .33*smoothstep(2.45,3.6,t)
