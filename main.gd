extends Control
const Manifestation = preload("res://world/manifestation.gd")
const Clerk = preload("res://world/clerk.gd")
const Fitting = preload("res://world/fitting.gd")
const Person = preload("res://world/customer.gd")
const Pet = preload("res://world/dog.gd")
const Shop = preload("res://world/shop.gd")
const Run = preload("res://game/run.gd")
const Eco = Run.Economy
const Indicator = Run.Indicator
const UI = preload("res://ui/pages.gd")
const Setting = preload("res://game/settings.gd")
var stage = preload("res://world/stage.gd").new()
var controls = preload("res://game/controls.gd").new()
var feed = preload("res://world/cctv.gd").new()
var files = preload("res://game/archive.gd").new()
var audio = preload("res://game/sound.gd").new()
var settings = Setting.new()
var cfg = settings.v
var run = Run.new()
var ui = UI.new()
var shop
var dog
var npc
var hero
var tool_mesh
var slot = 0
var choosing_slot = false
var confirm_slot = 0
var mode = ""
var edit = {}
var fitting
var rotating = false
var timer = 0.
var elapsed = 0.
var autosave = 0.
var selection = 0
var belt = preload("res://world/belt.gd").new()
var trail
var target_index = -1
var delta_cash = 0
var leaving
var speech_delay = 0.
var settings_origin = ""
var page = 0
var binding = ""
var notice = ""
var notice_until = 0.
var subtitle = ""
var subtitle_until = 0.
var contact = ""
var next_customer_step = .25
var effect_left = 0.
var defeat = ""
var ghost
var first_photo
var old_event = 0
var key_ring
var step_index = 0
var last_clock = ""
var sleeping = false
var exit_pending = false
var must_rebuild = false
var encounters
var return_channel = -1
var return_night = false
var fright = preload("res://world/dread.gd").new()
var scare_effect
var talk_left = 0.

func _ready():
	var smoke = DisplayServer.get_name()=="headless" and OS.get_cmdline_user_args().has("--smoke-test")
	if smoke: files.folder = "user://smoke_"+str(Time.get_ticks_usec())+"_"
	settings.initialize(files.read("prefs"))
	controls.setup(cfg)
	stage.start(self)
	stage.scene.add_child(belt)
	stage.scene.add_child(fright)
	fright.build()
	settings.apply(stage)
	add_child(audio)
	audio.init(cfg)
	add_child(ui)
	ui.start(self)
	get_tree().auto_accept_quit = false
	get_tree().quit_on_go_back = false
	resized.connect(on_resize)
	home()
	capture_photo()
	if smoke: smoke_test.call_deferred()

# Exercise the packaged assets, local archive and normal audio shutdown.
func smoke_test():
	language(2)
	new_game()
	await get_tree().process_frame
	choose_pet()
	await get_tree().process_frame
	var click = InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = fitting.screen_at(1,stage,size)
	preview_input(click)
	if mode!="intro" or selection!=0:
		push_error("Dog selection did not open the intro")
		shutdown()
		return
	await get_tree().process_frame
	advance_story()
	advance_story()
	advance_story()
	for i in 45: await get_tree().process_frame
	if mode=="play" and files.read(slot).profile.breed==1 and run.s.profile.dog==Run.DOG_NAME and trail.page[0]=="NUIT DE GARDE":
		print("EXE_SMOKE_OK")
	else:
		push_error("Exported game did not reach the shop")
	shutdown()

const Lang = preload("res://game/lang.gd")

func language_id():
	return 2 if cfg.fr else int(cfg.en)

func language(i):
	cfg.fr = i==2
	if mode=="home":
		cfg.en = i==1
		save_settings()
		home()
	else:
		option("en",i==1)

func t(de,en):
	return Lang.fr(en) if cfg.fr else (en if cfg.en else de)

func euro(amount):
	var n = str(absi(amount))
	var grouped = ""
	while n.length()>3:
		grouped = (" " if cfg.fr else ("," if cfg.en else "."))+n.right(3)+grouped
		n = n.left(-3)
	return ("−" if amount<0 else "")+n+grouped+" €"

func duration(seconds):
	return "%02d:%02d:%02d" % [int(seconds)/3600,int(seconds/60)%60,int(seconds)%60]

func key(id):
	return OS.get_keycode_string(cfg[id])

func transition(next):
	if is_instance_valid(fitting) and next!="create":
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		fitting.free()
		fitting = null
	if fright.active: fright.exit_stage(stage)
	if mode=="camera":
		feed.stop()
		if next!="camera": feed.night = false
	belt.highlight(-1)
	mode = next
	timer = 0.
	controls.reset()
	rotating = false
	ui.clear()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if next=="play" else Input.MOUSE_MODE_VISIBLE
	if is_instance_valid(tool_mesh): tool_mesh.visible = false
	if is_instance_valid(hero): hero.visible = false
	stage.film.set_shader_parameter("trail",0.)
	stage.film.set_shader_parameter("panic",0.)
	if next!="scare": stage.film.set_shader_parameter("light",cfg.brightness)
	if is_instance_valid(npc):
		npc.pose(0.)

func rebuild():
	if is_instance_valid(shop): shop.free()
	shop = Shop.new()
	stage.scene.add_child(shop)
	shop.build(cfg)
	encounters = preload("res://world/encounters.gd").new()
	shop.add_child(encounters)
	encounters.build(shop)
	trail = preload("res://world/tutorial.gd").new()
	shop.add_child(trail)
	trail.build(cfg.en,cfg.fr)
	belt.language = language_id()
	trail.update(3,0.,controls.pos)
	feed.setup(stage,shop,cfg)
	must_rebuild = false
	last_clock = ""
	show_photo()

func capture_photo():
	if DisplayServer.get_name()=="headless": return
	await RenderingServer.frame_post_draw
	var pic = stage.get_texture().get_image()
	if pic and not pic.is_empty():
		pic.resize(480,270)
		first_photo = ImageTexture.create_from_image(pic)
		show_photo()

func show_photo():
	if not first_photo: return
	var m = StandardMaterial3D.new()
	m.albedo_texture = first_photo
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shop.picture.material_override = m

func make_pet(breed,collar=0):
	if is_instance_valid(dog): dog.free()
	dog = Pet.new()
	stage.scene.add_child(dog)
	dog.create(breed,int(cfg.model),Clerk.COLLARS[collar])
	dog.follow = run.s.follow

func clear_actors():
	belt.clear()
	for thing in [npc,hero,tool_mesh,ghost,leaving,scare_effect]:
		if is_instance_valid(thing): thing.free()
	npc = null
	hero = null
	tool_mesh = null
	ghost = null

func home():
	transition("home")
	slot = 0
	clear_actors()
	run.start({"name":"Alex","skin":1,"hair":2,"breed":0})
	rebuild()
	make_pet(0)
	dog.position = Vector3(1.48,.01,5.02)
	dog.destination = dog.position
	dog.act("lie",999999.)
	dog.rotation.y = 2.19
	dog.torso.position.y = .23
	dog.animate(0.,Vector3.ZERO,-1,false)
	menu_shot()
	ui.home()

func menu_shot():
	stage.shot(Vector3(-5.3,1.32,18.3),Vector3(-2.45,2.38,4.7),maxf(39.,53.*size.y/size.x))

func recent():
	for i in [cfg.latest,1,2,3]:
		if i==0: continue
		var data = files.read(i)
		if data.get("status","") in ["active","endless","clinic"]: return i
	return 0

func resume_last():
	var n = recent()
	if n: load_slot(n)

func new_game():
	for i in range(1,4):
		if files.read(i).is_empty():
			select_slot(i,true)
			return
	slots(true)

func slots(new=false):
	choosing_slot = new
	transition("slots")
	ui.save_slots(new)

func select_slot(id,new):
	if not new:
		load_slot(id)
		return
	if files.read(id).is_empty():
		character(id)
		return
	confirm_slot = id
	transition("confirm")
	var col = ui.sheet(t("PLATZ ERSETZEN?","REPLACE SAVE?"),slots.bind(true))
	ui.para(col,t("Dieser Spielstand wird überschrieben, sobald du einen Hund anklickst.","Clicking a dog will overwrite this save."))
	ui.button(col,t("Weiter","Continue"),character.bind(id),3)

func character(id):
	edit = {"name":"Alex","skin":0,"hair":0,"cut":0,"jacket":0,"dog":Run.DOG_NAME,"breed":0,"collar":0,"slot":id}
	transition("create")
	dog.visible = false
	fitting = Fitting.new()
	stage.scene.add_child(fitting)
	fitting.build(edit)
	fitting.animate(0.,stage,size)
	ui.character(edit)

func choose_pet():
	rotating = false
	ui.clear()
	fitting.parking()
	fitting.animate(0.,stage,size)

func choose_actor():
	fitting.tab = 0
	fitting.hovered = -1
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
	fitting.animate(0.,stage,size)
	ui.clear()
	ui.character(edit)

func pick_pet(i):
	if mode!="create" or fitting.tab!=1 or i<0 or i>=fitting.litter.size(): return
	edit.breed = i
	audio.play("bark","Dog",[1.,.86,1.27][i],-15.)
	slot = edit.slot
	edit.name = edit.name.strip_edges().left(16)
	if edit.name.is_empty(): edit.name = "Alex"
	run.start(edit)
	restore()

func customize(field,value):
	if mode!="create" or fitting.tab or field not in ["skin","hair","cut","jacket"] or edit[field]==value: return
	edit[field] = value
	fitting.update_actor(edit)
	ui.editor.sync()

func random_style():
	if mode!="create" or fitting.tab: return
	for field in ["skin","hair","cut","jacket"]:
		var length = Clerk.CUTS.size() if field=="cut" else 6
		edit[field] = (edit[field]+randi_range(1,length-1))%length
	fitting.update_actor(edit)
	ui.editor.sync()

func spin(amount):
	if mode=="create": fitting.turn(amount)

func preview_input(e):
	if fitting.tab:
		if e is InputEventMouse:
			var i = fitting.pick(e.position,stage,size)
			if i!=fitting.hovered:
				fitting.hovered = i
				Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if i>=0 else Input.CURSOR_ARROW)
			if i>=0 and e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
				pick_pet(i)
				get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
		rotating = e.pressed and ui.editor.draggable(e.position)
	elif e is InputEventMouseMotion and rotating:
		fitting.turn(-e.relative.x*.012,true)

func load_slot(id):
	var saved = files.read(id)
	if saved.is_empty(): return
	slot = id
	run.load_data(saved)
	restore()

func restore():
	clear_actors()
	rebuild()
	make_pet(run.s.profile.breed,run.s.profile.get("collar",0))
	notice_until = 0.
	subtitle_until = 0.
	var p = run.s.pos
	controls.pos = Vector3(p[0],p[1],p[2])
	for wall in shop.walls:
		if wall.has_point(Vector2(p[0],p[2])):
			controls.pos = Vector3(3.47,1.58,.11)
			break
	controls.yaw = p[3]
	controls.pitch = p[4]
	make_hands()
	if not run.s.customer.is_empty(): spawn_person()
	cfg.latest = slot
	save_settings()
	save()
	if run.s.status=="clinic": clinic()
	elif not run.active(): stats()
	elif run.s.intro: story("intro")
	elif run.s.summary: shift_end()
	else: play()

func make_hands():
	tool_mesh = preload("res://world/pistol.gd").new()
	stage.eye.add_child(tool_mesh)
	tool_mesh.build(Person.SKIN[run.s.profile.skin],Clerk.JACKETS[run.s.profile.get("jacket",0)])
	hero = Clerk.new()
	stage.scene.add_child(hero)
	hero.create(run.s.profile)
	hero.position = Vector3(-.69,0,4.92)
	hero.visible = false
	key_ring = shop.group(hero.arms[1],Vector3(0,-.635,0))
	for k in 2:
		var key_part = shop.group(key_ring)
		key_part.rotation.z = -.47+.88*k
		shop.drum(key_part,Vector3.ZERO,Vector3(.095,.018,.095),"e4b761").rotation.x = PI/2
		shop.box(key_part,Vector3(0,-.098,0),Vector3(.031,.158,.019),"c18942")
		shop.box(key_part,Vector3(.024,-.15,0),Vector3(.039,.042,.022),"e4b761")

func save():
	if not slot: return
	run.s.pos = [controls.pos.x,controls.pos.y,controls.pos.z,controls.yaw,controls.pitch]
	if is_instance_valid(npc) and not run.s.customer.is_empty():
		run.s.customer.route = [npc.position,npc.path,npc.pause,npc.rotation.y,npc.bag.visible]
	if not files.write(slot,run.save_data()):
		announce(t("Speichern fehlgeschlagen","Save failed"),10.)
	autosave = 0.

func save_settings():
	files.write("prefs",cfg)

func play():
	if not run.active(): return
	transition("play")
	ui.hud()
	controls.walk(0.,shop.walls,stage.eye)
	tool_mesh.draw_weapon(run.s.equipped)
	hud()

func pause():
	if not slot or not run.active(): return
	save()
	transition("pause")
	ui.pause_screen()

func quit_to_menu():
	save()
	home()

func credits():
	transition("credits")
	var p = ui.sheet("ONE MILLION LEFT",home)
	ui.para(p,t("Ein eigenständiges Horrorspiel. 3D-Modelle und Animation in Godot. Musik und neue Geräusche mit OpenAI Sound, ergänzt durch prozedurale Effekte.","An original horror game. 3D models and animation in Godot. Music and new sounds made with OpenAI Sound alongside procedural effects."))
	ui.para(p,"Godot Engine 4.7.2   /   MIT\nAnton + Barlow   /   SIL Open Font License",22,ui.MINT)
	for file in ["Godot-LICENSE","Anton-OFL","Barlow-OFL"]:
		ui.para(p,FileAccess.get_file_as_string("res://assets/"+file+".txt"),17)

func preferences():
	settings_origin = mode
	options_page(0)

func options_page(i,keep=false):
	var scroll = ui.scroll.scroll_vertical if keep and is_instance_valid(ui.scroll) else 0
	page = i
	transition("settings")
	ui.settings_page(page)
	if scroll: ui.scroll.set_deferred("scroll_vertical",scroll)

func change(id,value):
	if id=="text": ui.f=value
	if id=="res" or id in Setting.Sound.BUS or id=="fov": value = roundi(value)
	if id=="preset":
		settings.preset(value)
		must_rebuild = true
	elif id=="reset": cfg.merge(Setting.AUDIO,true)
	else:
		cfg[id] = value
		if id in Setting.FIELDS: cfg.preset = 4
		if id in ["texture","model","reflection","lighting","particles","en"]: must_rebuild = true
	if id in ["res","dynamic"]: settings.reduced = 0
	settings.apply(stage)
	audio.apply(cfg)
	ui.resolution()
	save_settings()

func option(id,value):
	change(id,value)
	if must_rebuild:
		rebuild()
		if not slot:
			make_pet(0)
			dog.position = Vector3(1.48,.01,5.02)
			dog.act("lie",99999.)
			dog.destination = dog.position
	options_page(page,true)

func rebind(id):
	binding = id
	options_page(page,true)

func back_settings():
	binding = ""
	controls.setup(cfg)
	if settings_origin=="home": home()
	else: pause()

func stats():
	transition("stats")
	ui.stats()

func story(kind):
	transition(kind)
	if kind=="intro":
		dog.position = Vector3(.38,0,4.91)
		dog.act("wait",999999.)
		dog.look = Vector3(1.7,.0,7.)
		dog.rotation.y = PI
		hero.visible = true
		hero.rotation.y = PI
	else:
		dog.position = Vector3(1.34,.0,1.14)
		dog.act("wait",999999.)
		dog.look = Vector3(0,0,4)
	show_story(clampi(run.s.intro_page,0,2) if kind=="intro" else 0)
	audio.play("paper" if kind=="intro" else "hinge","Effects",.81,-12.)

func show_story(i):
	ui.clear()
	selection = i
	var p = run.s.profile
	if mode=="loss":
		ui.story_card(p.dog,t("Die Glocke bleibt still. %s schaut zur Tür und wartet auf %s.","The bell stays silent. %s watches the door and waits for %s.") % [p.dog,p.name])
	elif i==0:
		ui.story_card(t("TIERKLINIK   /   21:43","ANIMAL HOSPITAL   /   21:43"),t("%s, die Erkrankung von %s ist extrem selten. Es gibt eine experimentelle Behandlung. Wir müssen mit 1.000.000 € rechnen.","%s, %s has an extremely rare illness. There is an experimental treatment. The cost is €1,000,000.") % [p.name,p.dog])
	elif i==1:
		ui.story_card(t("MAMA   /   22:01","MUM   /   22:01"),t("Hier sind die Schlüssel, %s. Der Laden gehört jetzt dir. Das Licht spinnt noch. Das Bett hinter der Kasse ist für %s.","Here are the keys, %s. The shop is yours. The lights still flicker. The bed behind the counter is for %s.") % [p.name,p.dog])
	else:
		ui.story_card(t("PAPA   /   22:07","DAD   /   22:07"),t("Nachts kaufen hier auch andere ein. Ich habe dir hinten einen Zettel an die Wand gehängt.","Others come to shop at night. I left a note on the back wall for you."))

func advance_story():
	if mode=="loss" or selection==2:
		finish_story()
		return
	timer = 0.
	run.s.intro_page = selection+1
	save()
	show_story(run.s.intro_page)
	audio.play("keys" if selection==1 else "door","Effects",.92,-9.)
	movie(0.)

func finish_story():
	if mode=="loss":
		stats()
	else:
		run.s.intro = false
		dog.position = dog.rest
		dog.destination = dog.rest
		dog.act("sleep",6.)
		save()
		play()

func care():
	transition("dog")
	dog_shot(true)
	ui.companion()

func dog_action(kind):
	if kind=="follow":
		dog.follow = not dog.follow
		run.s.follow = dog.follow
		dog.act("rest",.01)
	else:
		if kind=="eat":
			run.s.food = 1
			run.spend(Eco.FOOD)
		if kind=="drink": run.s.water = 1
		if kind=="bark": audio.play("bark","Dog")
		if kind=="pet":
			run.s.care += 1
			audio.play("bark","Dog",1.24,-20.)
		dog.act(kind)
	save()
	play()

func dog_shot(offset=false):
	var center = dog.position+Vector3.UP*.38
	var side = Vector3(-1.23,.56,.63)
	if dog.follow: side = Vector3(.9,.9,1.04)
	stage.shot(center+side,center+(Vector3(-.18,0,-.29) if offset else Vector3.ZERO),52)

func spawn_person():
	if is_instance_valid(npc): npc.free()
	npc = Person.new()
	stage.scene.add_child(npc)
	npc.create(run.s.customer,cfg.model)
	var id = npc.profile.id
	if id>=Indicator.SKINWALKER and Indicator.channel(id) in ["camera","body"]:
		npc.manifestation = Manifestation.new()
		npc.add_child(npc.manifestation)
		npc.manifestation.build(npc)
	if "route" in run.s.customer:
		var r = run.s.customer.route
		npc.position = r[0]
		npc.path = r[1]
		npc.pause = r[2]
		npc.rotation.y = r[3]
		npc.bag.visible = r[4]
	speech_delay = .3
	if npc.at_till: belt.put_down(run.s.customer,true,run.s.profile.name)

func clock_text():
	return Indicator.display(run.s.customer.get("id",-1),int(run.s.time/6))

func read_note():
	if mode!="paper": audio.play("paper","Effects",1.,-9.)
	transition("paper")
	ui.paper()

func close_note():
	run.read_note()
	save()
	play()

func inbox():
	transition("mail")
	ui.inbox()

func switch_camera(index):
	if mode=="camera" and index!=feed.channel: audio.play("switch","Effects",1.,-13.)
	transition("camera")
	feed.tune(index)
	audio.play("static","Effects",1.,-22.)
	ui.camera_screen(index,feed.feeds.size())

func toggle_night():
	if mode!="camera": return
	feed.night = not feed.night
	audio.play("latch","Effects",1.14 if feed.night else .86,-10.)
	switch_camera(feed.channel)

func leave_cameras():
	play()

func scan_product(index):
	var before = run.s.cash
	var outcome = run.scan(index)
	if outcome.is_empty(): return
	belt.remove_item(index)
	audio.play("scan","Effects",1.+index*.08)
	if outcome=="scan":
		save()
		hud()
	else:
		finish_customer(outcome,before)

func shoot():
	var before = run.s.cash
	var outcome = run.shoot()
	if outcome.is_empty(): return
	audio.play("shot","Effects",.86,-9.)
	tool_mesh.recoil = 1.
	finish_customer(outcome,before)

func finish_customer(outcome,before):
	save()
	delta_cash = run.s.cash-before
	defeat = outcome
	ghost = npc
	npc = null
	talk_left = 0.
	subtitle_until = 0.
	notice_until = 0.
	belt.highlight(-1)
	shop.receipt.text = clock_text()
	last_clock = shop.receipt.text
	if outcome=="sale":
		audio.play("drawer","Effects",1.,-9.)
		announce("+"+euro(delta_cash),2.3)
		# No checkout screen. The customer leaves while control stays with the player.
		if is_instance_valid(leaving): leaving.free()
		leaving = ghost
		ghost = null
		leaving.at_till = false
		leaving.path = [Vector3(.32,0,2.7),Vector3(0,0,4.35),Vector3(0,0,9.)]
		leaving.pause = 0.
		leaving.bag.visible = true
		leaving.move_speed = 2.25
		hud()
		if run.s.status=="clinic": clinic()
		elif run.s.summary: shift_end()
		return
	if outcome=="scare":
		belt.clear()
		scare()
		return
	transition("shot")
	effect_left = .16
	tool_mesh.visible = true
	if not cfg.flashes:
		scare_effect = shop.lamp(stage.scene,stage.eye.position+(-stage.eye.global_basis.z)*.65,"ffba68",1.3,1.8)

func ambush(family):
	return_channel = feed.channel if mode=="camera" else -1
	return_night = feed.night
	defeat = "ambush"
	save()
	transition("scare")
	fright.enter(family*4+(3 if family==5 else 2),false,cfg,stage,audio)

func scare():
	transition("scare")
	ghost.visible = false
	fright.enter(run.s.last_scare,defeat=="caught",cfg,stage,audio,run.s.scare_source)
	if defeat=="scare":
		fright.damage_label = ui.label(Vector2(0,size.y*.78),t("− 1 LEBEN","− 1 LIFE"),36,ui.FIRE,ui.BOLD,size.x,1)
		fright.damage_label.modulate.a = 0.

func result_frame(dt):
	if mode=="shot":
		effect_left -= dt
		tool_mesh.animate(dt,0.,cfg.fov)
		if effect_left>0.: return
		if is_instance_valid(scare_effect): scare_effect.free()
		belt.clear()
		if defeat=="caught":
			scare()
			return
	elif not fright.frame(timer,stage,audio,cfg):
		return
	# Recover the shop camera before a shift summary, loss or clinic message.
	if fright.active:
		fright.exit_stage(stage)
		controls.orient(stage.eye)
	if defeat=="ambush":
		if return_channel>=0:
			feed.night = return_night
			switch_camera(return_channel)
		else: play()
		return
	ghost.free()
	ghost = null
	stage.film.set_shader_parameter("feed",0.)
	if defeat=="caught":
		audio.play("ding","Effects",1.,-7.)
		announce(t("Anomalie erledigt   +","Anomaly down   +")+euro(delta_cash),3.)
		sound_caption(t("Heller Bestätigungston","High chime"))
	elif defeat=="fine":
		audio.play("knock","Effects",.52)
		announce(t("Fehlentscheidung   ","Wrong target   ")+euro(delta_cash),3.)
	if run.s.status=="lost": story("loss")
	elif run.s.status=="clinic": clinic()
	elif run.s.summary: shift_end()
	else: play()

func shift_end():
	transition("summary")
	var s = run.s
	var p = ui.sheet(t("SCHICHT ","SHIFT ")+str(s.shifts)+t(" GESCHAFFT"," COMPLETE"),continue_shift)
	ui.para(p,letter(s.story),24,ui.WHITE)
	ui.para(p,t("Guthaben","Balance")+"   /   "+euro(s.cash)+"     ·     "+t("Kunden","Customers")+"   "+str(s.visits))
	ui.button(p,t("Nächste Schicht","Next shift"),continue_shift,1)
	ui.button(p,t("Speichern und beenden","Save and leave"),quit_to_menu)

func continue_shift():
	run.s.summary = false
	save()
	play()

func clinic():
	transition("clinic")
	var p = ui.sheet(t("NACHRICHT DER TIERKLINIK","HOSPITAL MESSAGE"),Callable())
	ui.para(p,t("%s, das Geld für die Behandlung von %s ist vollständig. Wir können die nächsten Schritte besprechen.","%s, the funds for %s’s treatment are ready. We can discuss the next steps.") % [run.s.profile.name,run.s.profile.dog],27,ui.WHITE)
	ui.button(p,t("Laden verlassen","Leave the shop"),ending.bind(false),1)
	ui.button(p,t("Weiterspielen   /   Endlosmodus","Stay   /   Endless mode"),ending.bind(true))

func ending(stay):
	Run.Ending.choose(run.s,stay)
	run.s.summary = false
	save()
	if stay: play()
	else: stats()

func letter(index):
	return Run.Mail.message(index,run.s.profile,cfg.en,cfg.fr)

func reminder():
	var line = [t("Kurze Ruhepausen einlegen.","Take short rests."),t("Frisches Wasser bereitstellen.","Keep fresh water nearby."),t("Die Station bleibt erreichbar.","The ward is available."),t("Wir denken an euch.","We’re thinking of you.")][run.s.reminder]
	return t("Klinik   /   ","Hospital   /   ")+line

func announce(line,seconds=3.):
	notice = line
	notice_until = elapsed+seconds

func sound_caption(line):
	if cfg.captions:
		subtitle = "[ "+line+" ]"
		subtitle_until = elapsed+2.6

func aimed(at,dims,reach):
	var eye = stage.eye
	var p = AABB(at-dims*.5,dims).intersects_ray(eye.position,-eye.global_basis.z)
	return p!=null and p.distance_to(eye.position)<=reach

func context():
	target_index = -1
	if not is_instance_valid(shop): return ""
	if aimed(trail.NOTE,Vector3(1.,1.24,.11),2.35): return "note"
	if controls.pos.z<1.23 and aimed(shop.points.monitor,Vector3(.9,.74,.27),2.53):
		return "monitor"
	if is_instance_valid(npc) and npc.at_till:
		target_index = belt.hit(stage.eye)
		if target_index>=0: return "scan"
		if run.s.equipped:
			var body_center = npc.body.global_position+Vector3.UP*(1.34*npc.base_scale.y)
			if aimed(body_center,Vector3(.68,1.03,.47),3.7) or aimed(npc.face.global_position,Vector3(.39,.45,.37)*npc.face.scale,3.7):
				return "shoot"
	if aimed(dog.position+Vector3.UP*.38,Vector3(.96,.93,1.08),2.58): return "dog"
	if aimed(shop.points.food,Vector3(.44,.28,.44),2.42): return "food"
	if aimed(shop.points.water,Vector3(.44,.28,.44),2.42): return "water"
	return ""

func tutorial_hint():
	match run.s.tutorial:
		0:
			if contact=="note": return t("Lies Papas Zettel.","Read Dad’s note.")
			if controls.pos.z>-.7:
				var keys = key("forward")+key("left")+key("back")+key("right")
				return keys+t(" zum Laufen. Folge den Pfeilen."," to move. Follow the arrows.")
			return t("Folge den Pfeilen zum Zettel.","Follow the arrows to the note.")
		1: return t("Geh hinter die Kasse.","Go behind the counter.")
		2:
			if not is_instance_valid(npc) or not npc.at_till:
				return t("Warte, bis die Ware auf dem Band liegt.","Wait for the items to land on the belt.")
			var done = run.s.customer.scanned.size()
			return t("Ziele auf die Ware und scanne jeden Artikel.   %d / 3","Aim at each product and scan it.   %d / 3") % done
	return ""

func hud():
	contact = context()
	belt.highlight(target_index)
	var verb = ""
	var title = ""
	match contact:
		"note": verb = t("Lesen","Read")
		"monitor": verb = t("Kameras","CCTV")
		"dog":
			verb = t("Kümmern","Care")
			title = run.s.profile.dog
		"food": verb = t("Füttern","Feed") if not run.s.food else t("Napf ansehen","Check bowl")
		"water": verb = t("Wasser geben","Give water") if not run.s.water else t("Napf ansehen","Check bowl")
		"scan":
			verb = t("Scannen","Scan")
			var product = run.s.customer.items[target_index]
			title = t(Eco.PRODUCTS[product][0],Eco.PRODUCTS[product][1])
			if product==4 and run.s.customer.id==Indicator.APPLE_NOTE:
				title += "   ·   "+run.s.profile.name
		"shoot": verb = t("Schießen","Shoot")
	if not verb.is_empty():
		title = key("use")+"   "+verb+("   ·   "+title if not title.is_empty() else "")
	ui.update_hud(run.s,title,notice if elapsed<notice_until else "",subtitle if elapsed<subtitle_until else "",tutorial_hint())

func equip(value):
	audio.play("latch","Effects",.68 if value else .96,-13.)
	run.s.equipped = value
	tool_mesh.draw_weapon(value)
	ui.set_equipped(value)
	hud()

func action(id):
	if mode!="play": return
	match id:
		"pause": pause()
		"run":
			if cfg.toggle: controls.running = not controls.running
		"pistol","prev","next":
			equip(not run.s.equipped)
		"use","primary":
			var focus = context()
			match focus:
				"note": read_note()
				"monitor": switch_camera(1)
				"scan":
					if run.s.equipped: equip(false)
					scan_product(target_index)
				"shoot": shoot()
				"dog": care()
				"food","water":
					if run.s[focus]: care()
					else: dog_action("eat" if focus=="food" else "drink")

func back():
	if mode=="create" and get_viewport().gui_get_focus_owner() is LineEdit:
		get_viewport().gui_release_focus()
		return
	match mode:
		"home": shutdown()
		"play": pause()
		"pause","dog": play()
		"paper": close_note()
		"mail": pause()
		"camera": leave_cameras()
		"intro","loss": finish_story()
		"settings": back_settings()
		"summary": continue_shift()
		"create":
			if fitting.tab: choose_actor()
			else: home()
		"credits","slots","confirm","stats": home()

func _input(e):
	if mode.is_empty(): return
	if binding!="" and e is InputEventKey and e.pressed and not e.echo:
		for other in Setting.Controls.KEYS:
			if cfg[other]==e.physical_keycode: cfg[other] = cfg[binding]
		cfg[binding] = e.physical_keycode
		binding = ""
		controls.setup(cfg)
		save_settings()
		options_page(2,true)
		get_viewport().set_input_as_handled()
		return
	if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_ENTER and e.alt_pressed:
		var fullscreen = get_window().mode==Window.MODE_FULLSCREEN
		get_window().mode = Window.MODE_WINDOWED if fullscreen else Window.MODE_FULLSCREEN
		get_viewport().set_input_as_handled()
		return
	if e.is_action_pressed("pause") or (e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE and not e.echo):
		back()
		get_viewport().set_input_as_handled()
		return
	if mode=="camera" and e.is_action_pressed("night_vision"):
		toggle_night()
		get_viewport().set_input_as_handled()
		return
	if mode in ["intro","loss"]:
		var click = e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT
		if click and ui.skip_button.get_global_rect().has_point(e.position): return
		if click and e.double_click and mode=="intro" and selection==0:
			get_viewport().set_input_as_handled()
			return
		if click or (e is InputEventKey and e.pressed and not e.echo and e.keycode in [KEY_SPACE,KEY_ENTER]):
			advance_story()
			get_viewport().set_input_as_handled()
		return
	if mode=="create": preview_input(e)
	if mode=="play":
		if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
			controls.aim(e.relative)
		if e is InputEventKey or e is InputEventMouseButton:
			for id in ["primary","prev","next","pistol","run","use"]:
				if e.is_action_pressed(id):
					action(id)
					get_viewport().set_input_as_handled()
					return

func on_resize():
	if mode.is_empty(): return
	settings.apply(stage)
	if mode=="camera": switch_camera(feed.channel)
	elif mode=="paper": read_note()
	elif mode=="home":
		ui.clear()
		ui.home()
	elif mode=="play": play()
	elif mode=="pause": pause()
	elif mode=="settings": options_page(page,true)
	elif mode=="slots": slots(choosing_slot)
	elif mode=="confirm": select_slot(confirm_slot,true)
	elif mode=="summary": shift_end()
	elif mode=="credits": credits()
	elif mode=="stats": stats()
	elif mode=="clinic": clinic()
	elif mode=="create":
		rotating = false
		ui.clear()
		fitting.animate(0.,stage,size)
		if not fitting.tab: ui.character(edit)
	elif mode=="mail": inbox()
	elif mode in ["intro","loss"]: show_story(selection)
	elif mode=="dog": care()

func shutdown():
	if exit_pending: return
	exit_pending = true
	save()
	set_process(false)
	audio.silence()
	await get_tree().create_timer(.12).timeout
	get_tree().quit()

func _notification(what):
	if mode.is_empty(): return
	if what==NOTIFICATION_WM_CLOSE_REQUEST:
		shutdown()
	elif what==NOTIFICATION_WM_GO_BACK_REQUEST: back()
	elif what in [NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT]:
		sleeping = true
		audio.suspend(true)
		if mode=="play": pause()
		else: save()
		Engine.max_fps = 5
	elif what in [NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN]:
		sleeping = false
		audio.suspend(false)
		Engine.max_fps = cfg.fps

func live(dt):
	var s = run.s
	if s.tutorial==1 and controls.pos.distance_to(trail.TILL)<1.02 and controls.pos.z<1.:
		run.reached_till()
		save()
	if run.tick(dt):
		spawn_person()
		save()
	if s.event!=old_event:
		old_event = s.event
		match s.event:
			1: audio.play("short_circuit","Ambient",.74,-11.)
			3: audio.play("thunder","Ambient",.88,-9.)
			4: audio.play("short_circuit","Ambient",1.,-16.)
			5:
				audio.play("static","Ambient",.26,-18.)
				sound_caption(t("Radio rauscht","Radio static"))
			6: audio.play("hinge","Ambient",.63,-15.)
			7: announce(t("Stoßzeit","Rush hour"))
			8: sound_caption(t("Schritte auf dem Parkplatz","Steps outside"))
			9: announce(reminder(),5.)
	var last_age = belt.age
	belt.advance(dt)
	if not belt.packages.is_empty() and last_age<1.2:
		for i in belt.packages:
			var landing = belt.packages[i].delay+belt.SLIDE
			if last_age<landing and landing<=belt.age:
				var dist = controls.pos.distance_to(belt.ORIGIN)
				audio.play("carton","Effects",.87+i*.14,-9.-minf(28.,dist*1.8))
	if is_instance_valid(leaving):
		if leaving.travel(dt):
			leaving.free()
			leaving = null
		else:
			leaving.pose(dt)
	if is_instance_valid(npc):
		var last_z = npc.position.z
		if npc.travel(dt):
			belt.put_down(s.customer,false,s.profile.name)
			audio.play("bag","Effects",1.,-17.-minf(25.,npc.position.distance_to(controls.pos)))
			speech_delay = .45
			save()
		if npc.at_till:
			speech_delay -= dt
			if speech_delay<=0. and mode=="play" and controls.pos.distance_to(npc.position)<4.4:
				speech_delay = 9.
				audio.play("voice","Voices",.74+.08*(npc.profile.seed%8),-17.)
				talk_left = 1.
				var words = "„"+Indicator.words(npc.profile,cfg.en,s.profile.name,cfg.fr)+"“"
				if cfg.sub:
					subtitle = words
					subtitle_until = elapsed+4.4
				else:
					# Necessary speech is still legible as a line in the world when subtitles are off.
					npc.say(words)
		if last_z<=4. and not npc.at_till and npc.pause<=0:
			next_customer_step -= dt
			if next_customer_step<=0:
				audio.customer_step(npc.position.distance_to(controls.pos))
				next_customer_step = .46
		if last_z>4. and npc.position.z<=4.:
			audio.play("chime")
			sound_caption(t("Ladenglocke","Door chime"))
	var clock = clock_text()
	if last_clock!=clock:
		shop.receipt.text = clock
		last_clock = clock
	autosave += dt
	if autosave>12.: save()
	if mode=="play":
		settings.adapt(stage,dt)
		controls.walk(dt,shop.walls,stage.eye)
		tool_mesh.animate(dt,controls.stride,cfg.fov)
		if int(controls.stride/PI)!=step_index:
			audio.play("step","Effects",randf_range(.85,1.15),-16.)
			step_index = int(controls.stride/PI)
		if cfg.blur: stage.film.set_shader_parameter("trail",controls.turning*.012)
		hud()
	elif mode=="camera": feed.update(dt)

func movie(dt):
	var glide = 1.-exp(-timer*.35)
	var sway = sin(timer*.74)
	if mode=="intro":
		key_ring.rotation.z = .13*sin(timer*4.3)
		hero.pose(dt)
		dog.look = Vector3(-.27+.54*sway,0,6.1)
		match selection:
			0: stage.shot(Vector3(1.21,.95,7.77-glide*.29),Vector3(-.06,.975+.02*sway,4.91),43.)
			1: stage.shot(Vector3(-1.43+.06*glide,.72,5.65),key_ring.global_position-Vector3.UP*.135,38.)
			2: stage.shot(Vector3(-.25,1.5,2.79),Vector3(1.+glide*2.7,1.+.04*sway,-.8),68.)
	else:
		stage.shot(Vector3(2.51,.94,-.44-glide*.71),Vector3(.57,.74+.02*sway,2.28),55.)

func _process(delta):
	if sleeping or mode=="": return
	var dt = minf(.12,delta)
	timer += dt
	elapsed += dt
	talk_left -= dt
	var s = run.s
	var playing = mode in ["play","camera"]
	if playing:
		live(dt)
		var family = encounters.tick(self,dt)
		if family>=0:
			ambush(family)
			return
	if mode in ["scare","shot"]: result_frame(dt)
	trail.update(s.tutorial if mode=="play" else 3,elapsed,controls.pos)
	if mode in ["intro","loss"]: movie(dt)
	if mode=="home":
		menu_shot()
		stage.eye.position.x += .36*sin(elapsed*.19)
		stage.eye.position.y += .098*cos(elapsed*.31)
	if mode=="dog": dog_shot(true)
	var at_door = controls.pos.distance_to(Vector3(0,1.58,4))<1.6
	var cctv = mode=="camera"
	if is_instance_valid(belt.tag): belt.tag.visible = not cctv and belt.age>=belt.tag_lands
	if is_instance_valid(leaving): at_door = at_door or leaving.position.distance_to(Vector3(0,0,4))<2.1
	if is_instance_valid(npc) and mode!="scare":
		at_door = at_door or npc.position.distance_to(Vector3(0,0,4))<2.1
		var effect = Indicator.effect(npc.profile.id,cctv,feed.night,feed.channel)
		npc.pose(dt,effect if effect<Indicator.SKINWALKER else -1,talk_left>0.)
		npc.unload(belt.placing,dt,cctv)
		if npc.manifestation:
			var burst = npc.manifestation.animate(npc,dt,effect,stage.eye,cfg)
			if cctv and effect==Indicator.SCREAMER:
				stage.film.set_shader_parameter("interference",npc.manifestation.signal_strength)
				if burst:
					audio.play("static","Scare",.7,-26. if cfg.mild else -12.)
					audio.hit(1,1,cfg.mild)
	var power = 1.
	if (mode=="home" or s.event==4) and not cfg.flashes:
		power = .68 if fmod(elapsed,4.74)<.13 else 1.
	if s.event==1 and playing: power = .45 if cfg.flashes else .08
	if s.event==3 and playing and not cfg.flashes: power = 1.65 if fmod(elapsed,6.)<.28 else 1.
	var wet = not slot or s.event in [2,3] or s.shift%3==1
	shop.animate(dt,elapsed,wet,power,at_door)
	audio.entrance(at_door,controls.pos.distance_to(shop.points.door),playing)
	var cam_pos = stage.eye.position
	var inside = cam_pos.z<4. and cam_pos.z>shop.deep and cam_pos.x>shop.left and cam_pos.x<shop.right
	audio.ambience(dt,wet,inside,controls.pos.distance_to(shop.points.fridge),mode)
	var v = Indicator.read(s.customer.get("id",-1),"dog") if slot and not s.customer.is_empty() else -1
	if mode=="create": fitting.animate(dt,stage,size)
	elif mode!="pause":
		if mode=="dog" and dog.mode in ["sleep","rest","lie"]:
			dog.act("sit",2.)
		var signal_id = dog.animate(dt,stage.eye.position if mode=="dog" else controls.pos,v,slot and s.shift>3 and v<0)
		if signal_id==0:
			audio.play("growl","Dog")
			sound_caption(run.s.profile.dog+t(" knurrt"," growls"))
	if is_instance_valid(ui.fps):
		ui.fps.text = str(Engine.get_frames_per_second())+" FPS"
