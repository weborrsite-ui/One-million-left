extends RefCounted
var channel = 1
var timer = 0.
var feeds = []
var stage
var settings

func setup(view,shop,options):
	stage = view
	settings = options
	feeds = [
		[Vector3(-3.2,3.15,1.52),Vector3(.1,1.4,4.2),56],
		[Vector3(3.47,2.38,.22),Vector3(3.47,1.43,2.6),49],
		[Vector3(-5.71,3.02,3.55),Vector3(.15,1,-1.7),74],
		[Vector3(4.32,2.98,-6.32),Vector3(3,.8,shop.deep+1),73],
		[Vector3(5.98,2.91,5.63),Vector3(0,1.1,10.06),59]]

func tune(index):
	channel = posmod(index,feeds.size())
	var feed = feeds[channel]
	stage.shot(feed[0],feed[1],feed[2])
	stage.resize_view(stage.scale_percent, int(settings.get("camres",640)))
	stage.film.set_shader_parameter("feed",1.)
	timer = 0.
	update(0.)

func update(dt):
	timer -= dt
	if timer<=0:
		stage.render_target_update_mode = SubViewport.UPDATE_ONCE
		timer += 1./int(settings.get("camfps",12))

func stop():
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	stage.film.set_shader_parameter("feed",0.)
	stage.resize_view(stage.scale_percent)
