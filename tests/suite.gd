extends SceneTree

const Run = preload("res://game/run.gd")
const Indicator = Run.Indicator
const Economy = Run.Economy
const Settings = preload("res://game/settings.gd")
const Controls = preload("res://game/controls.gd")
const Archive = preload("res://game/archive.gd")
var checks = 0
var failed = 0
var game
var prefix = "user://test_"+str(Time.get_ticks_usec())+"_"

func expect(ok,msg):
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ",msg)

func _initialize():
	call_deferred("test")

func logic():
	var r = Run.new()
	r.start({"name":"A","dog":"Sam"},400)
	for id in range(-1,100):
		var count = 0
		for source in Indicator.KINDS:
			if Indicator.read(id,source)>=0: count += 1
		expect(count==(0 if id==-1 else 1),"indicator "+str(id))
		expect((Indicator.effect(id,true)>=0)==(Indicator.channel(id)=="camera"),"CCTV isolation")
		expect((Indicator.effect(id,false)>=0)==(Indicator.channel(id)=="body"),"direct isolation")
	var seen = {}
	var scares = {}
	var initial = r.s.cash
	for i in 2000:
		r.s.bought = Economy.UPGRADE.keys()
		r.spawn()
		r.s.customer.ready = true
		seen[r.s.customer.id] = true
		r.decide(true)
	expect(r.s.cash<initial,"indiscriminate use loses money")
	expect(seen.size()==101,"100 indicators and ordinary people")
	r.start({},331)
	for i in 400:
		r.spawn()
		r.s.customer.ready = true
		r.s.customer.id = 0
		var last = r.s.last_scare
		r.decide(false)
		expect(last!=r.s.last_scare,"scare repeat")
		scares[r.s.last_scare] = true
		r.s.lives = 3
	expect(scares.size()==20,"all 20 scares")
	var a = Archive.new()
	a.folder = prefix
	for i in range(1,4):
		r.start({"name":"Test "+str(i)},i)
		r.s.lives = i
		expect(a.write(i,r.save_data()),"save")
		r.spawn()
		var saved = Run.new()
		saved.load_data(a.read(i))
		saved.spawn()
		expect(saved.s.customer==r.s.customer and saved.s.lives==i,"resume RNG and lives")
	for i in range(1,4): expect(a.read(i).lives==i,"independent slots")
	var input = Controls.new()
	input.setup({})
	for id in 2:
		var e = InputEventScreenTouch.new()
		e.pressed = true
		e.index = id
		e.position = Vector2(100+id*600,75)
		input.pointer(e,Vector2(100,100),70,1280)
	var drag = InputEventScreenDrag.new()
	drag.index = 1
	drag.relative = Vector2(45,34)
	input.pointer(drag,Vector2(100,100),70,1280)
	expect(input.stick.y<0 and input.yaw<PI and input.move_id!=input.look_id,"two touch pointers")

func scenario(id):
	game.run.spawn()
	game.run.s.customer.id = id
	game.run.s.customer.ready = true
	game.spawn_person()

func test():
	logic()
	game = load("res://main.tscn").instantiate()
	game.files.folder = prefix+"ui_"
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.credits()
	game.home()
	game.preferences()
	for i in 5: game.options_page(i)
	for bus in Settings.Sound.BUS:
		game.change(bus,0)
		for other in Settings.Sound.BUS:
			expect(AudioServer.is_bus_mute(AudioServer.get_bus_index(other))==(bus==other),"mute "+bus)
		game.change(bus,59)
	game.change("res",25)
	expect(game.stage.size==Vector2i(Vector2(root.size)*.25) and game.ui.size==game.size,"independent GUI")
	game.change("res",150)
	expect(game.stage.size==Vector2i(Vector2(root.size)*1.5),"supersample")
	game.option("en",true)
	game.back_settings()
	game.slots()
	game.new_game()
	for i in 3: game.customize("breed",i)
	game.begin()
	expect(game.mode=="intro","new game")
	for i in 12: game._process(.1)
	expect(game.dog.position.distance_to(Vector3(.38,0,4.91))<.1,"dog stays in intro frame")
	game.finish_story()
	game.guide()
	game.back_guide()
	game.cfg.touchUI = true
	game.play()
	for i in 360: game._process(.1)
	expect(is_instance_valid(game.npc) and game.npc.at_till,"shopper reaches register")
	expect(game.contact=="till","till is initially reachable")
	game.run.s.customer.id = -1
	var finger = InputEventScreenTouch.new()
	finger.pressed = true
	finger.position = game.ui.center-Vector2(0,40)
	game._input(finger)
	finger.index = 1
	finger.position = Vector2(game.size.x*.62,310)
	game._input(finger)
	finger.index = 2
	finger.position = game.ui.use_button.get_global_rect().get_center()
	game._input(finger)
	expect(game.mode=="inspect","third finger can interact while moving and looking")
	for i in 5:
		game.inspect(i)
		game._process(.05)
		expect(game.mode=="inspect","channel "+str(i))
		var found = false
		for el in game.ui.get_children():
			for line in el.get_children():
				if line is Label and line.text==game.observe(i):
					found = el.get_global_rect().encloses(line.get_global_rect())
		expect(found,"checkout readout stays inside panel "+str(i))
	game.cameras()
	for i in 5:
		game.switch_camera(i)
		game._process(.05)
	game.leave_cameras()
	game.resolve(false)
	expect(game.run.s.served==1,"first sale")
	for i in 13: game._process(.1)
	game.care()
	game.dog_action("pet")
	game.run.s.food = 0
	game.run.s.water = 0
	game.dog_action("eat")
	game.dog_action("drink")
	expect(game.run.s.food and game.run.s.water,"pet care")
	game.run.s.stock = 0
	game.restock()
	game.clean()
	expect(game.run.s.stock==12 and not game.run.s.dirt,"shop care")
	game.pause()
	game.quit_to_menu()
	game.resume_last()
	expect(game.run.s.served==1 and game.run.s.care==1,"UI resume")
	for i in 3:
		scenario(24)
		game.inspect(1)
		game.resolve(false)
		expect(game.files.read(1).lives==2-i,"persist strikes immediately")
		for k in 16: game._process(.1)
	expect(game.mode=="loss" and not game.run.active(),"game over")
	for i in 10: game._process(.1)
	expect(game.dog.position.distance_to(Vector3(1.34,0,1.14))<.1,"dog stays at door")
	game.finish_story()
	game.home()
	game.character(2)
	game.begin()
	game.finish_story()
	game.play()
	game.run.s.cash = 500000
	var last = ""
	for id in Economy.UPGRADE:
		game.management(1)
		game.buy(id)
		expect(id in game.shop.upgrades and not game.run.buy(id),"one-time upgrade "+id)
		var fingerprint = digest(game.shop)
		expect(fingerprint!=last,"visible change "+id)
		last = fingerprint
		await process_frame
	expect(game.run.level()==5 and game.feed.feeds.size()==7,"premium")
	game.play()
	for id in 100:
		scenario(id)
		for j in 5:
			game.inspect(j)
			game._process(.1)
			var clue = game.observe(j)
			expect(not clue.is_empty(),"observation "+str(id)+" "+str(j))
		game.resolve(true)
		for i in 10: game._process(.1)
		if game.mode=="summary": game.continue_shift()
		if game.mode=="clinic": game.ending(true)
		await process_frame
	game.run.s.million = false
	game.run.s.shift = 1
	game.run.s.shifts = 0
	game.run.s.visits = 15
	scenario(62)
	game.resolve(true)
	for i in 12: game._process(.1)
	expect(game.mode=="summary" and game.run.s.shift==2,"shift end")
	game.continue_shift()
	game.run.s.cash = Economy.GOAL-1
	scenario(92)
	game.resolve(true)
	for i in 12: game._process(.1)
	expect(game.mode=="clinic","million")
	game.ending(true)
	expect(game.run.s.status=="endless","endless")
	game.run.s.status = "clinic"
	game.ending(false)
	expect(game.run.s.status=="left","leave")
	game.queue_free()
	for i in 12: await process_frame
	print("CHECKS ",checks," FAILED ",failed)
	quit(1 if failed>0 else 0)

func digest(n):
	var fields = []
	for child in n.get_children():
		if child is MeshInstance3D or child is MultiMeshInstance3D:
			var mat = child.material_override
			var color = mat.albedo_color if mat is StandardMaterial3D else mat.get_shader_parameter("tint") if mat is ShaderMaterial else null
			fields.append([child.transform,color,child.multimesh.instance_count if child is MultiMeshInstance3D else 1])
		elif child is Label3D: fields.append([child.text,child.modulate])
		elif child is Node3D: fields.append(digest(child))
	return str(hash(fields))
