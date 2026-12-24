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
		r.s.visits = 700
		r.s.equipped = true
		r.spawn()
		r.s.customer.ready = true
		seen[r.s.customer.id] = true
		r.shoot()
	expect(r.s.cash<initial,"indiscriminate use loses money")
	expect(seen.size()==101,"100 indicators and ordinary people")
	r.start({},331)
	for i in 400:
		r.spawn()
		r.s.customer.ready = true
		r.s.customer.id = 0
		var last = r.s.last_scare
		for index in r.s.customer.items.size(): r.scan(index)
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
	var old = r.save_data().duplicate(true)
	old.erase("tutorial")
	old.customer.erase("scanned")
	old.bought = ["floor"]
	old.stock = 6
	old.cash = 7800
	old.lives = 2
	r.load_data(old)
	expect(r.s.tutorial==3 and r.s.customer.scanned==[] and r.s.cash==7800 and r.s.lives==2 and not r.s.has("stock"),"0.1 save")
	expect(r.scan(0)=="" and r.shoot()=="","cannot act before arrival")
	r.s.customer.ready = true
	expect(r.shoot()=="","cannot fire without pistol")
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

func aim(at):
	var d = at-game.controls.pos
	game.controls.yaw = atan2(-d.x,-d.z)
	game.controls.pitch = atan2(d.y,Vector2(d.x,d.z).length())
	game._process(.05)

func aim_at_product(i):
	var p = game.belt.packages[i]
	aim(p.target+p.size.y*.5*Vector3.UP)
	expect(game.contact=="scan" and game.target_index==i and game.ui.use_button.text=="Scan","scan target "+str(i))
	for k in game.belt.packages:
		expect(game.belt.packages[k].outline.visible==(i==k),"single outline "+str(k))

func touch(id,pos,down=true):
	var finger = InputEventScreenTouch.new()
	finger.pressed = down
	finger.position = pos
	finger.index = id
	game._input(finger)

func tap(button):
	var pos = button.get_global_rect().get_center()
	touch(2,pos)
	touch(2,pos,false)

func tap_via_engine(button):
	# A primary touch also creates mouse events when GUI emulation is enabled.
	for down in [true,false]:
		var finger = InputEventScreenTouch.new()
		finger.pressed = down
		finger.position = button.get_global_rect().get_center()
		Input.parse_input_event(finger)
		await process_frame
		await process_frame

func latest_audio(name,bus):
	var audio = game.audio
	var player = audio.pool[audio.cursor-1]
	return player.stream==audio.bank[name] and player.bus==bus

func test():
	root.size = Vector2i(1280,720)
	root.content_scale_size = Vector2i(1280,720)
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
	game.cfg.touchUI = true
	game.play()
	for i in 120: game._process(.1)
	expect(game.run.s.customer.is_empty() and game.trail.arrows[0].visible,"no queue before reading")
	aim(game.trail.NOTE)
	expect(game.contact=="","no remote reading")
	game.controls.stick = Vector2.UP
	for i in 33: game._process(.05)
	game.controls.stick = Vector2.ZERO
	expect(game.controls.pos.z< -4.25,"arrow path is walkable")
	aim(game.trail.NOTE)
	expect(game.ui.use_button.text=="Read","read prompt")
	tap(game.ui.use_button)
	expect(game.mode=="paper","wall note")
	game.back()
	game._process(.1)
	expect(game.run.s.tutorial==1 and game.trail.step==1,"return arrows")
	aim(game.trail.TILL)
	game.controls.stick = Vector2.UP
	for i in 32: game._process(.05)
	game.controls.stick = Vector2.ZERO
	expect(game.controls.pos.distance_to(game.trail.TILL)<.25,"return behind the register")
	game.controls.pos = game.trail.TILL
	aim(game.belt.ORIGIN)
	for i in 300: game._process(.1)
	expect(is_instance_valid(game.npc) and game.npc.at_till,"shopper reaches register")
	expect(game.run.s.tutorial==2 and game.run.s.customer.id==-1 and game.belt.packages.size()==3,"safe practice basket")
	var payment = game.run.s.customer.total
	var balance = game.run.s.cash
	aim_at_product(1)
	touch(0,game.ui.center-Vector2(0,40))
	touch(1,Vector2(game.size.x*.62,310))
	tap(game.ui.use_button)
	expect(game.controls.move_id==0 and game.controls.look_id==1 and game.run.s.customer.scanned==[1],"scan with three fingers")
	touch(0,Vector2.ZERO,false)
	touch(1,Vector2.ZERO,false)
	expect(game.run.scan(1)=="" and game.run.scan(3)=="" and game.run.s.cash==balance,"no duplicate or early payout")
	game.pause()
	game.quit_to_menu()
	game.resume_last()
	expect(game.run.s.customer.scanned==[1] and game.belt.packages.keys()==[0,2],"restore partial sale")
	expect(game.mode=="play" and game.contact=="","no inspection menu")
	for i in [2,0]:
		aim_at_product(i)
		game.action("primary")
		for j in 4: game._process(.1)
	expect(game.mode=="play" and game.run.s.served==1 and game.run.s.tutorial==3 and game.belt.packages.is_empty(),"sale")
	expect(game.run.s.cash==balance+payment and game.ui.task.text.is_empty(),"exact price and tutorial complete")
	game.care()
	game.dog_action("pet")
	game.run.s.food = 0
	game.run.s.water = 0
	game.dog_action("eat")
	game.dog_action("drink")
	expect(game.run.s.food and game.run.s.water,"pet care")
	game.pause()
	game.quit_to_menu()
	game.resume_last()
	expect(game.run.s.served==1 and game.run.s.care==1,"UI resume")
	scenario(20)
	aim(game.shop.points.monitor)
	expect(game.contact=="monitor","monitor reachable")
	game.action("use")
	for i in 5:
		game.switch_camera(i)
		game._process(.05)
		expect(game.mode=="camera" and game.feed.channel==i and game.feed.feeds.size()==5,"CCTV channel "+str(i))
	game.back()
	aim(Vector3(3.47,1.48,2.59))
	expect(game.contact=="","no remote customer menu")
	game.audio.next_note = 5.
	await tap_via_engine(game.ui.slot_button)
	expect(game.run.s.equipped,"touch release must not re-holster")
	await tap_via_engine(game.ui.slot_button)
	expect(not game.run.s.equipped,"second touch holsters once")
	await tap_via_engine(game.ui.slot_button)
	expect(game.run.s.equipped and game.contact=="shoot" and game.ui.use_button.text=="Shoot","pistol touch slot")
	tap(game.ui.use_button)
	expect(game.mode=="shot" and latest_audio("shot","Effects"),"fire")
	for i in 2: game._process(.1)
	expect(game.mode=="scare" and latest_audio("scare","Scare"),"scare after successful shot")
	for i in 10: game._process(.1)
	expect(game.mode=="play" and game.run.s.caught==1 and game.run.s.lives==3 and latest_audio("ding","Effects"),"then confirmation chime")
	scenario(-1)
	balance = game.run.s.cash
	game.action("pistol")
	game.shoot()
	for j in 3: game._process(.1)
	expect(game.mode=="play" and game.run.s.cash==balance-Economy.FINE and game.run.s.mistakes==1,"wrong shot costs money")
	for i in 3:
		scenario(24)
		for index in game.run.s.customer.items.size(): game.scan_product(index)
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
	game.run.s.tutorial = 3
	for x in [-4.25,4.25]:
		game.controls.pos = Vector3(x,1.58,-5.31)
		game.controls.yaw = 0.
		game.controls.stick = Vector2.UP
		for i in 10: game.controls.walk(.1,game.shop.walls,game.stage.eye)
		game.controls.stick = Vector2.ZERO
		expect(game.controls.pos.z> -5.7,"locked rear room")
	game.controls.pos = game.trail.TILL
	for product in 12:
		var basket = {"items":[product],"scanned":[]}
		game.belt.put_down(basket)
		game.controls.orient(game.stage.eye)
		game.stage.eye.look_at(game.belt.ORIGIN+Vector3.UP*.1)
		expect(game.belt.hit(game.stage.eye)==-1,"no scan during handover")
		game.belt.advance(.55)
		expect(game.belt.hit(game.stage.eye)==0,"scannable package "+str(product))
	game.belt.clear()
	for id in 100:
		scenario(id)
		game._process(.05)
		var is_clock = game.clock_text() in Indicator.DISPLAY
		expect(is_clock==(Indicator.channel(id)=="display"),"clock isolation "+str(id))
		game.switch_camera(1)
		game._process(.1)
		game.leave_cameras()
		game.action("pistol")
		game.shoot()
		expect(game.mode=="shot" and game.run.s.caught==id+1,"successful shot "+str(id))
		for i in 13: game._process(.1)
		if game.mode=="summary": game.continue_shift()
		expect(game.mode=="play","next customer")
		await process_frame
	game.run.s.million = false
	game.run.s.shift = 1
	game.run.s.shifts = 0
	game.run.s.visits = 15
	scenario(62)
	game.equip(true)
	game.shoot()
	for i in 12: game._process(.1)
	expect(game.mode=="summary" and game.run.s.shift==2,"shift end")
	game.continue_shift()
	game.run.s.cash = Economy.GOAL-1
	scenario(92)
	game.equip(true)
	game.shoot()
	for i in 12: game._process(.1)
	expect(game.mode=="clinic","million")
	game.ending(true)
	expect(game.run.s.status=="endless","endless")
	game.run.s.status = "clinic"
	game.ending(false)
	expect(game.run.s.status=="left","leave")
	game.audio.silence()
	game.queue_free()
	for i in 12: await process_frame
	print("CHECKS ",checks," FAILED ",failed)
	quit(1 if failed>0 else 0)
