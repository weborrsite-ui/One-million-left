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
	for id in range(-1,Indicator.COUNT):
		var count = 0
		for source in Indicator.KINDS:
			if Indicator.read(id,source)>=0: count += 1
		expect(count==(0 if id==-1 else 1),"indicator "+str(id))
		var found = false
		for cam in 6:
			for night in [false,true]:
				var effect = Indicator.effect(id,true,night,cam)
				if effect>=0: found = true
				if id>=Indicator.SKINWALKER:
					var show = false
					if id in [100,101,102,106]: show = cam in [1,5]
					if id==103: show = cam==3
					if id in [104,105]: show = night and cam in [1,5]
					if id in [107,110]: show = cam==5
					expect(effect==(id if show else -1),"camera isolation %d / %d" % [id,cam])
		expect(found==(Indicator.channel(id)=="camera" or id in [107,110]),"CCTV coverage")
		expect((Indicator.effect(id,false)>=0)==(Indicator.channel(id)=="body"),"direct isolation")
	var seen = {}
	var scares = {}
	var practice = Run.new()
	practice.start({},42)
	practice.s.tutorial = 2
	practice.spawn()
	practice.s.customer.ready = true
	practice.s.equipped = true
	expect(practice.shoot()=="fine" and practice.s.tutorial==2,"wrong decision cannot finish tutorial")
	practice.spawn()
	expect(practice.s.customer.id==-1,"practice remains safe until first sale")
	var initial = r.s.cash
	for i in 30000:
		r.s.visits = 700
		r.s.equipped = true
		r.spawn()
		r.s.customer.ready = true
		seen[r.s.customer.id] = true
		if r.s.customer.id==Indicator.APPLE_NOTE and not r.s.customer.items.has(4): expect(false,"missing apples")
		r.shoot()
	expect(r.s.cash<initial,"indiscriminate use loses money")
	expect(seen.size()==Indicator.COUNT+1,"all indicators and ordinary people")
	for id in range(100,Indicator.COUNT):
		r.start({"name":"A","dog":"Sam"},id)
		r.s.tutorial = 3
		r.spawn()
		r.s.customer.id = id
		r.s.customer.ready = true
		var copy = Run.new()
		copy.load_data(r.save_data().duplicate(true))
		expect(copy.s.customer.id==id and copy.s.tutorial==3,"case survives reload")
		for index in copy.s.customer.items.size(): copy.scan(index)
		expect(copy.s.lives==2 and copy.s.missed==1,"missed new case loses one life")
	r.start({},331)
	for i in 800:
		r.spawn()
		r.s.customer.ready = true
		r.s.customer.id = i%Indicator.COUNT
		var last = r.s.last_scare
		for index in r.s.customer.items.size(): r.scan(index)
		expect(last<0 or (last%4!=r.s.last_scare%4),"repeated motion")
		expect(r.s.last_scare/4==Indicator.scare_family(i%Indicator.COUNT),"matched scare")
		scares[r.s.last_scare] = true
		r.s.lives = 3
	expect(scares.size()==32,"all 32 scares")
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
	input.aim(Vector2(45,34))
	expect(input.yaw<PI and input.pitch<-.09,"mouse look")
	expect(InputMap.has_action("primary") and InputMap.has_action("night_vision"),"Windows input map")

func scenario(id):
	game.run.spawn()
	game.run.s.customer.id = id
	if id==Indicator.APPLE_NOTE: game.run.s.customer.items = [4,0]
	game.run.s.customer.ready = true
	game.spawn_person()

func aim(at):
	var d = at-game.controls.pos
	game.controls.yaw = atan2(-d.x,-d.z)
	game.controls.pitch = atan2(d.y,Vector2(d.x,d.z).length())
	game._process(.05)

func no_prompt():
	return not game.ui.prompt.visible and game.ui.prompt.text.is_empty()

func aim_at_product(i):
	var p = game.belt.packages[i]
	aim(p.target+p.size.y*.5*Vector3.UP)
	expect(game.contact=="scan" and game.target_index==i and no_prompt(),"outline-only scan target "+str(i))
	for k in game.belt.packages:
		expect(game.belt.packages[k].outline.visible==(i==k),"single outline "+str(k))

func press_key(key):
	var event = InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	game._input(event)

func click_primary():
	var event = InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	game._input(event)

func click_button(button):
	var hover = InputEventMouseMotion.new()
	hover.position = button.get_global_rect().get_center()
	Input.parse_input_event(hover)
	await process_frame
	await process_frame
	await click_at(button.get_global_rect().get_center())

func click_at(pos):
	for down in [true,false]:
		var click = InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = down
		click.position = pos
		Input.parse_input_event(click)
		await process_frame
		await process_frame

func latest_audio(name,bus):
	var audio = game.audio
	var player = audio.pool[audio.cursor-1]
	return player.stream==audio.bank[name] and player.bus==bus

func audio_and_scares():
	var sound = game.audio
	for key in Settings.Sound.FX+Settings.Sound.IMPACT:
		expect(sound.bank.has(key) and sound.bank[key].get_length()>.1,"loaded "+key)
	expect(sound.bank.rain.loop and not sound.music.stream.loop,"seamless rain and separate music tracks")
	var steps = AudioServer.get_bus_index("Steps")
	expect(game.cfg.Steps==12 and AudioServer.get_bus_send(steps)=="Effects" and is_equal_approx(db_to_linear(AudioServer.get_bus_volume_db(steps)),.12),"quiet footsteps by default")
	expect(sound.play("step","Effects",1.,-16.).volume_db==-30.,"player steps softened")
	expect(sound.play("step","Dog",1.,-21.).volume_db==-21.,"dog steps unchanged")
	expect(sound.play("chime").volume_db==-24.,"quiet entry bell")
	expect(sound.play("hinge","Ambient",.63,-15.).volume_db==-29.,"quiet hinge")
	sound.customer_step(2.)
	expect(sound.pool[sound.cursor-1].volume_db==-38.,"soft customer steps at two metres")
	expect(latest_audio("step","Steps"),"separate footstep channel")
	sound.entrance(true,1.,true)
	expect(latest_audio("slide","Effects") and is_equal_approx(sound.pool[sound.cursor-1].volume_db,-29.65),"door opens")
	var cursor = sound.cursor
	sound.entrance(true,1.,true)
	expect(cursor==sound.cursor,"no repeated door sound")
	sound.entrance(false,1.,true)
	expect(latest_audio("door","Effects") and is_equal_approx(sound.pool[sound.cursor-1].volume_db,-29.65),"door shuts")
	expect(sound.music.bus=="Music" and absf(sound.music.stream.get_length()-88.)<.1,"ambient score")
	sound.music.stop()
	sound._music_finished()
	expect(sound.gap>=12. and sound.gap<=28.,"music breathes")
	sound.gap = .05
	sound.ambience(.1,true,true,1.,"scare")
	expect(sound.gap>0. and not sound.music.playing,"no restart during scare")
	sound.ambience(.9,true,true,1.,"play")
	expect(sound.music.playing and sound.duck==0.,"resume score")
	expect(sound.loopers.rain.volume_db==-23.,"indoor rain")
	sound.ambience(.1,true,false,1.,"play")
	expect(sound.loopers.rain.volume_db==-17.,"outdoor rain")
	sound.ambience(.1,false,false,1.,"play")
	expect(sound.loopers.rain.volume_db<=-80.,"dry weather")
	var fright = game.fright
	var options = game.cfg.duplicate()
	options.warp = true
	for id in 32:
		var level = 0.
		for mild in [false,true]:
			options.mild = mild
			var previous = game.stage.render_target_update_mode
			fright.enter(id,not mild,options,game.stage,sound)
			expect(game.stage.render_target_update_mode==(previous if mild else SubViewport.UPDATE_DISABLED),"held shop frame only on full scare")
			var visible = 0
			for rig in fright.roots:
				if rig.visible: visible += 1
			expect(visible==1 and fright.roots[id/4].visible,"one visible rig")
			var start = fright.actor.position
			fright.frame(fright.cue_time-.01,game.stage,sound,options)
			expect(not fright.struck and game.stage.film.get_shader_parameter("splash")==0.,"no splash before attack")
			fright.frame(fright.hit_time,game.stage,sound,options)
			var face = fright.faces[fright.family][0]
			expect(face.get_shader_parameter("atlas")==preload("res://assets/nightmares.png"),"human face atlas")
			expect(fright.rigs[fright.family][0].position.y<-.1,"animated lower jaw")
			expect(fright.enamel.get_shader_parameter("stain")==(0. if mild else 1.),"reduced mode clears stains")
			expect((face.get_shader_parameter("surge")>0.)==(not mild and not options.flashes),"impact lighting respects reduced flashes")
			expect(fright.struck and fright.attack.stream==sound.bank.jumpscare and fright.attack.bus=="Scare" and start!=fright.actor.position,"motion and impact")
			expect((fright.accent!=null)==(not mild),"family accent only in full mode")
			if id/4==6:
				fright.frame(fright.hit_time+.33,game.stage,sound,options)
				expect((game.stage.film.get_shader_parameter("splash")>.8)==(not mild),"pixel streaks only at full intensity")
			if fright.accent: expect(fright.accent.bus=="Scare" and fright.accent.stream==sound.bank[Settings.Sound.IMPACT[id/4]] and fright.accent.volume_db< -14.,"quiet family accent")
			expect(game.stage.render_target_update_mode==previous,"viewport resumes at attack")
			var attack = fright.attack
			expect((fright.pressure==null) if mild else (fright.pressure.bus=="Scare" and fright.pressure.stream.stereo),"stereo hit respects mild mode")
			fright.frame(fright.repeat_time,game.stage,sound,options)
			expect((fright.echo==null) if mild else fright.echo.bus=="Scare","second motion accent")
			if mild:
				expect(attack.volume_db<=level-14.9 and game.stage.eye.rotation.is_zero_approx() and not fright.halo.visible and game.stage.film.get_shader_parameter("panic")==0.,"mild impact")
			else: level = attack.volume_db
			expect(fright.frame(fright.length,game.stage,sound,options) and attack.volume_db< -50.,"fade before chime")
			fright.exit_stage(game.stage)
			expect(fright.echo==null and fright.pressure==null and game.stage.film.get_shader_parameter("strike")==0.,"clear impact effects")
			expect(game.stage.film.get_shader_parameter("splash")==0. and not attack.playing and not fright.visible and game.stage.film.get_shader_parameter("black")==0.,"return to shop")

func check_fitting_room():
	var editor = game.ui.editor
	var room = game.fitting
	await process_frame
	expect(room.actor.is_visible_in_tree() and room.litter.is_empty() and not game.dog.visible,"actor only")
	expect(game.files.read(1).is_empty(),"preview does not take a save")
	editor.player_name.text = "Noa"
	editor.player_name.text_changed.emit("Noa")
	await click_button(editor.random_button)
	expect(game.edit.name=="Noa" and game.edit.dog=="Hapsi" and game.edit.jacket!=0,"shuffle keeps names")
	for i in game.Clerk.CUTS.size():
		game.customize("cut",i)
		expect(room.actor.profile.cut==i and editor.cut_label.text==game.Clerk.CUTS[i][1],"preview hairstyle "+str(i))
	await click_button(editor.next)
	expect(game.edit.cut==0,"cycle hairstyles")
	await click_button(editor.prev)
	expect(game.edit.cut==4,"reverse hairstyles")
	for pair in [["skin",3],["hair",4],["jacket",2]]:
		var field = pair[0]
		await click_button(editor.colors[field][pair[1]][0])
		expect(room.actor.profile[field]==pair[1] and editor.colors[field][pair[1]][1].visible,"mouse swatch "+field)
	var initial = room.angles[0]
	await click_button(editor.spin_left)
	expect(room.angles[0]!=initial,"turn actor")
	await click_button(editor.zoom)
	expect(room.zoom,"portrait")
	await click_button(editor.take_button)
	expect(room.tab==1 and room.litter.size()==3 and not room.actor.visible,"separate parking lot")
	expect(game.ui.get_child_count()==0,"no overlays, buttons or name fields on the parking lot")
	game.on_resize()
	expect(game.ui.get_child_count()==0,"resize keeps parking unobstructed")
	for res in [25,100,150]:
		game.change("res",res)
		for i in 3:
			var dog = room.litter[i]
			for point in [dog.torso.global_position,dog.head.global_position]:
				var pos = game.stage.eye.unproject_position(point)*game.size/Vector2(game.stage.size)
				expect(room.pick(pos,game.stage,game.size)==i,"model hit %d at %d percent" % [i,res])
		var empty = room.screen_at(1,game.stage,game.size)+Vector2(96,-5)
		expect(room.pick(empty,game.stage,game.size)==-1,"empty space inside former button area")
		await click_at(empty)
		await click_at(Vector2(640,565))
		expect(game.mode=="create" and game.files.read(1).is_empty(),"click outside dog ignored")
	press_key(KEY_ESCAPE)
	expect(game.ui.editor.player_name.text=="Noa" and room.tab==0,"escape keeps profile")
	await click_button(game.ui.editor.take_button)
	for i in 3:
		if i>0:
			game.home()
			game.character(i+1)
			game.choose_pet()
			room = game.fitting
		var pos = room.screen_at(i,game.stage,game.size)
		var motion = InputEventMouseMotion.new()
		motion.position = pos
		Input.parse_input_event(motion)
		await process_frame
		await process_frame
		var angle = room.turns[i]
		for frame in 7: game._process(.1)
		expect(room.hovered==i and angle!=room.turns[i],"parking hover "+str(i))
		await click_at(room.screen_at(i,game.stage,game.size))
		expect(game.mode=="intro" and not is_instance_valid(room) and game.selection==0,"click starts intro once")
		var saved_dog = game.files.read(i+1).profile
		expect(saved_dog.breed==i and saved_dog.dog=="Hapsi","selected breed and fixed name")
		expect(game.letter(0).contains("Hapsi"),"clinic uses fixed name")
		if i==0:
			expect(game.hero.profile.cut==4 and game.hero.profile.jacket==2 and game.hero.visible and game.dog.mats.has(game.Clerk.COLLARS[0]),"same team in cutscene")
			expect(game.tool_mesh.mats.has(game.Clerk.JACKETS[2]) and game.tool_mesh.mats.has(game.Person.SKIN[3]),"first person sleeve and skin")
	var saved = game.files.read(1)
	expect(saved.profile.dog=="Hapsi" and saved.profile.name=="Noa","save appearance")
	game.home()
	var previous = saved.duplicate(true)
	previous.profile.dog = "Keks"
	previous.profile.breed = 2
	previous.profile.collar = 3
	previous.profile.slot = 3
	game.files.write(3,previous)
	game.load_slot(3)
	expect(game.run.s.profile.dog=="Hapsi" and game.files.read(3).profile.dog=="Hapsi","legacy dog renamed on load")
	expect(game.run.s.profile.breed==2 and game.dog.mats.has(game.Clerk.COLLARS[3]),"preserve old breed and collar")
	game.home()
	for key in ["cut","jacket","collar"]: previous.profile.erase(key)
	previous.profile.slot = 3
	game.files.write(3,previous)
	game.load_slot(3)
	expect(game.hero.visible and game.hero.jacket==game.Clerk.JACKETS[0] and game.dog.mats.has(game.Clerk.COLLARS[0]),"0.4.0 outfit defaults")
	expect(game.hero.skin==game.Person.SKIN[3] and game.hero.hair==game.Person.HAIR[4] and game.run.s.lives==previous.lives,"legacy profile retained")
	game.home()
	game.load_slot(1)
	expect(game.hero.profile==saved.profile and game.run.s.profile.collar==0,"restored appearance")

func test():
	root.size = Vector2i(1280,720)
	root.content_scale_size = Vector2i(1280,720)
	logic()
	game = load("res://main.tscn").instantiate()
	game.files.folder = prefix+"ui_"
	root.add_child(game)
	await process_frame
	game.set_process(false)
	audio_and_scares()
	expect(game.ui.flags.size()==3,"all three flags")
	await click_button(game.ui.flags[1])
	expect(game.language_id()==1 and game.files.read("prefs").en,"English flag")
	await click_button(game.ui.flags[2])
	expect(game.t("Zurück","Back")=="Retour" and game.files.read("prefs").fr,"French flag")
	expect(game.trail.page[0]=="NUIT DE GARDE" and game.belt.language==2,"localized world")
	expect(game.letter(0).begins_with("CLINIQUE") and game.letter(0).contains("Hapsi"),"French letters")
	for item in Indicator.LINES+Indicator.SMALLTALK+Economy.PRODUCTS+game.Clerk.CUTS+game.ui.CHANNELS:
		expect(game.Lang.FR.has(item[1]),"French "+item[1])
	await click_button(game.ui.flags[0])
	expect(game.t("Zurück","Back")=="Zurück","German flag")
	game.credits()
	game.home()
	game.preferences()
	for i in 5: game.options_page(i)
	for bus in Settings.Sound.BUS:
		game.change(bus,0)
		for other in Settings.Sound.BUS:
			expect(AudioServer.is_bus_mute(AudioServer.get_bus_index(other))==(bus==other),"mute "+bus)
		game.change(bus,59)
	expect(game.files.read("prefs").Steps==59,"step setting saved with preferences")
	for bus in ["Music","Effects","Scare"]:
		game.change(bus+"On",false)
		expect(AudioServer.is_bus_mute(AudioServer.get_bus_index(bus)),"off switch "+bus)
		game.change(bus+"On",true)
	game.change("reset",true)
	expect(game.cfg.Steps==12 and game.cfg.Music==50 and game.cfg.Scare==58,"restore audio defaults")
	game.change("res",25)
	expect(game.stage.size==Vector2i(Vector2(root.size)*.25) and game.ui.size==game.size,"independent GUI")
	game.change("res",150)
	expect(game.stage.size==Vector2i(Vector2(root.size)*1.5),"supersample")
	game.option("preset",0)
	expect(not game.shop.pavement.get_shader_parameter("sheen") and game.shop.powered_haze.is_empty(),"lowest preset bypasses tracing and volumes")
	game.option("preset",3)
	expect(game.shop.pavement.get_shader_parameter("sheen") and game.shop.powered_haze.size()==8,"eight powered beams and outdoor reflections")
	expect(game.shop.powered_haze[0].material_override.get_shader_parameter("samples")==32,"high density sampling")
	expect(game.stage.film.get_shader_parameter("full_precision") and game.shop.moon_fog.get_shader_parameter("samples")==60,"high quality moon fog")
	expect(game.shop.tiles.shader==preload("res://world/surface.gdshader") and game.shop.tiles.shader!=game.shop.pavement.shader,"indoor flooring stays matte")
	game.shop.animate(.01,2.,false,1.,false)
	expect(not game.shop.pavement.get_shader_parameter("rain"),"dry asphalt disables reflections")
	expect(is_equal_approx(game.shop.moon_fog.get_shader_parameter("moisture"),.78),"dense banks persist in dry weather")
	game.shop.animate(.01,2.,true,1.,false)
	expect(game.shop.pavement.get_shader_parameter("rain") and game.shop.moon_fog.get_shader_parameter("moisture")==1.,"rain restores outdoor reflections and deep mist")
	game.option("fog",false)
	expect(not game.shop.moon_fog and game.shop.pavement.get_shader_parameter("sheen"),"independent fog toggle")
	game.option("fog",true)
	game.option("reflection",false)
	expect(not game.shop.pavement.get_shader_parameter("sheen") and not game.shop.powered_haze.is_empty(),"independent reflections toggle")
	game.option("preset",2)
	expect(game.shop.powered_haze[0].material_override.get_shader_parameter("samples")==14,"medium density sampling")
	game.option("en",true)
	game.back_settings()
	game.slots()
	game.new_game()
	await check_fitting_room()
	game.run.rng.seed = 419
	expect(game.mode=="intro","new game")
	expect(game.ui.find_children("*","Label",true,false).any(func(l): return l.text.contains("1,000,000")),"intro subtitles retained")
	var old_settings = Settings.new()
	old_settings.initialize({"sub":true,"captions":true})
	expect(not old_settings.v.has("sub") and not old_settings.v.has("captions"),"old caption preferences ignored")
	var narrator = game.audio.narrator
	expect(narrator.bus=="Voices" and narrator.playing and narrator.stream==game.audio.MESSAGES[0],"clinic message starts on Voices")
	for clip in game.audio.MESSAGES:
		expect(not clip.loop and clip.get_length()>4.,"finite murmured message")
	game.audio.suspend(true)
	expect(narrator.stream_paused,"narration pauses with game audio")
	game.audio.suspend(false)
	var opening_eye = game.stage.eye.position
	for i in 12: game._process(.1)
	expect(game.dog.position.distance_to(Vector3(.38,0,4.91))<.1,"dog stays in intro frame")
	for i in 190: game._process(.1)
	expect(game.mode=="intro" and game.selection==0,"intro waits indefinitely")
	expect(game.stage.eye.position.distance_to(opening_eye)>1. and game.hero.face.rotation.x<-.3 and not game.key_ring.visible,"camera pushes in and clerk looks down")
	var click = InputEventMouseButton.new()
	click.position = Vector2(181,299)
	click.pressed = true
	click.button_index = MOUSE_BUTTON_LEFT
	game._input(click)
	expect(game.selection==1 and latest_audio("keys","Effects"),"click for keys")
	expect(narrator.stream==game.audio.MESSAGES[1] and game.key_ring.visible,"mum and keys")
	var hand = game.key_ring.global_position
	for i in 12: game._process(.1)
	expect(game.key_ring.global_position.y>hand.y+.15,"lift keys")
	game.home()
	expect(not narrator.playing,"leaving intro stops narration")
	game.resume_last()
	expect(game.mode=="intro" and game.selection==1,"return to unread intro card")
	game._input(click)
	expect(game.selection==2,"click for shop")
	expect(narrator.stream==game.audio.MESSAGES[2] and narrator.playing,"dad at the store")
	for i in 56: game._process(.1)
	expect(game.dog.position.z< -4.7 and game.stage.eye.position.z< -3.,"track Hapsi to note")
	await click_button(game.ui.skip_button)
	expect(game.mode=="play" and not narrator.playing and game.dog.position==game.dog.rest,"skip stops voice and returns dog to bed")
	game.play()
	for i in 120: game._process(.1)
	expect(game.run.s.customer.is_empty() and game.run.s.tutorial==Run.LIGHT,"no queue before reading")
	# The nearest arrow fades as it passes under the player.
	expect(game.trail.arrows.filter(func(arrow): return arrow.visible).size()>=7,"visible tutorial trail")
	aim(game.trail.NOTE)
	expect(game.contact=="","no remote reading")
	Input.action_press("forward")
	for i in 33: game._process(.05)
	Input.action_release("forward")
	expect(game.controls.pos.z< -4.25,"arrow path is walkable")
	aim(game.trail.NOTE)
	expect(game.contact=="" and game.shop.lamps[0].light_energy==0,"dark shop and note locked")
	expect(game.shop.pavement.get_shader_parameter("circuit")==0. and game.shop.powered_haze.all(func(b): return not b.visible),"no powered glow when switched off")
	expect(game.ui.task.text=="Turn on the lights" and game.ui.task_lines[3].visible,"four tasks")
	expect(game.ui.task.get_theme_font_size("font_size")>game.ui.task_lines[1].get_theme_font_size("font_size"),"current objective is larger")
	aim(game.trail.SWITCH)
	press_key(KEY_E)
	game._process(.05)
	expect(game.shop.lamps[0].light_energy>0 and latest_audio("breaker","Effects"),"switch powers shop")
	expect(game.shop.pavement.get_shader_parameter("circuit")==1. and game.shop.powered_haze.all(func(b): return b.visible),"switch restores bounced light and haze")
	expect(game.ui.task.text=="Clean the floor" and not game.ui.task_lines[3].visible,"remove completed task")
	expect(not game.run.sweep(0),"broom required")
	game.controls.pos = Vector3(4.5,1.58,-4.64)
	aim(game.trail.BROOM)
	click_primary()
	expect(game.run.s.broom,"pick up broom")
	for i in Run.MUD.size():
		var floor_point = Vector2(Run.MUD[i].x,Run.MUD[i].z)
		expect(game.shop.walls.all(func(rect): return not rect.grow(.55).has_point(floor_point)),"mud clear of shop fixtures")
		game.controls.pos = Run.MUD[i]+Vector3(0,1.572,-1.15)
		aim(Run.MUD[i])
		press_key(KEY_E)
		expect(latest_audio("sweep","Effects") and not game.run.sweep(i),"sweep once")
		for frame in 8: game._process(.1)
		expect(not game.trail.stains[i].visible,"mud removed")
		if i==0:
			game.pause()
			game.quit_to_menu()
			game.resume_last()
			game._process(.1)
			expect(game.run.s.broom and game.run.s.swept==[0] and game.ui.task.text.ends_with("1/3"),"resume mid-clean")
	expect(game.run.s.tutorial==0 and not game.run.s.broom and game.run.s.customer.is_empty(),"cleaning complete")
	game.controls.pos = Vector3(2.62,1.58,-4.44)
	aim(game.trail.NOTE)
	expect(game.ui.prompt.text.contains("Read"),"read prompt")
	for line in [game.ui.prompt,game.ui.caption,game.ui.message,game.ui.task]:
		expect(line.get_theme_stylebox("normal") is StyleBoxEmpty and line.mouse_filter==Control.MOUSE_FILTER_IGNORE,"transparent HUD text")
	expect(game.ui.prompt.get_theme_font_size("font_size")==roundi(15*game.ui.f),"small focus label follows text setting")
	press_key(KEY_E)
	expect(game.mode=="paper" and latest_audio("paper","Effects"),"wall note")
	game.back()
	game._process(.1)
	expect(game.run.s.tutorial==1 and game.trail.step==1,"return arrows")
	aim(game.trail.TILL)
	Input.action_press("forward")
	for i in 32: game._process(.05)
	Input.action_release("forward")
	expect(game.controls.pos.distance_to(game.trail.TILL)<.25,"return behind the register")
	game.controls.pos = game.trail.TILL
	aim(game.belt.ORIGIN)
	for i in 300: game._process(.1)
	expect(is_instance_valid(game.npc) and game.npc.at_till,"shopper reaches register")
	expect(game.run.s.tutorial==2 and game.run.s.customer.id==-1 and game.belt.packages.size()==3,"safe practice basket")
	game.speech_delay = 0.
	game._process(.05)
	expect(game.shop.pavement.get_shader_parameter("shopper_head").is_equal_approx(game.npc.face.global_position),"customer reflection tracks head")
	expect(game.shop.pavement.get_shader_parameter("pet_head").is_equal_approx(game.dog.head.global_position),"dog reflection tracks head")
	var greeting = game.ui.caption.text
	expect(game.ui.caption.visible and greeting.contains(Indicator.SMALLTALK[game.npc.profile.mood][1]),"normal shopper subtitle")
	game.run.s.event = 5
	game.run.s.event_left = 1.
	game._process(.1)
	expect(latest_audio("static","Ambient") and game.ui.caption.text==greeting,"radio noise leaves speech unchanged")
	for frame in 46: game._process(.1)
	expect(not game.ui.caption.visible and game.ui.caption.text.is_empty(),"dialogue expires")
	for kind in [-1,Indicator.SKINWALKER]:
		game.npc.profile.id = kind
		game.equip(true)
		aim(game.npc.face.global_position)
		for frame in 4: game._process(.1)
		expect(game.npc.threatened and game.npc.fear==1. and game.npc.at_till,"fear at head aim "+str(kind))
		expect(game.npc.protest>0 and game.ui.caption.visible and game.talk_left>0,"frightened speech "+str(kind))
		expect(game.npc.portrait.face_material.get_shader_parameter("fear")==1.,"sweat "+str(kind))
		aim(game.npc.position+Vector3.UP*1.1)
		for frame in 54: game._process(.1)
		expect(not game.npc.threatened and game.npc.fear==0. and game.npc.protest==0.,"calm at torso "+str(kind))
		game.equip(false)
		aim(game.npc.face.global_position)
		game._process(.1)
		expect(not game.npc.threatened,"unarmed eye contact")
	game.npc.profile.id = -1
	var payment = game.run.s.customer.total
	var balance = game.run.s.cash
	aim_at_product(1)
	click_primary()
	expect(game.run.s.customer.scanned==[1],"mouse scan")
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
	expect(latest_audio("drawer","Effects"),"cash drawer")
	expect(game.run.s.cash==balance+payment and game.ui.task.text.is_empty() and game.ui.task_lines.all(func(row): return not row.visible),"exact price and tutorial complete")
	game.controls.pos = Vector3(4.58,1.58,-.62)
	aim(game.dog.position+Vector3.UP*.38)
	expect(game.contact=="dog" and game.ui.prompt.visible and game.ui.prompt.text=="Hapsi","name only over dog")
	click_primary()
	expect(game.mode=="dog","click on Hapsi opens care")
	game.dog_action("pet")
	game.run.s.food = 0
	game.run.s.water = 0
	game.play()
	game.controls.pos = Vector3(4.66,1.58,-1.84)
	for kind in ["food","water"]:
		aim(game.shop.points[kind])
		expect(game.contact==kind and no_prompt() and not game.shop.bowl_contents[kind].visible,"unlabelled empty bowl "+kind)
		if kind=="food": click_primary()
		else: press_key(KEY_E)
		aim(game.shop.points[kind])
		expect(game.mode=="play" and game.run.s[kind] and game.shop.bowl_contents[kind].visible and no_prompt(),"direct refill "+kind)
		var cash = game.run.s.cash
		click_primary()
		expect(game.mode=="play" and game.run.s.cash==cash,"full bowl stays quiet "+kind)
	# Hapsi can lower his head directly above the rim during a refill.
	game.dog.position = game.dog.destination
	aim(game.shop.points.water)
	expect(game.contact=="water" and no_prompt(),"no name on a bowl while Hapsi drinks")
	game.controls.pos = game.trail.TILL
	game.pause()
	game.quit_to_menu()
	game.resume_last()
	expect(game.run.s.served==1 and game.run.s.care==1,"UI resume")
	scenario(20)
	aim(game.shop.points.monitor)
	expect(game.contact=="monitor" and game.ui.prompt.text.ends_with("CCTV"),"monitor reachable")
	game.action("use")
	for i in 6:
		game.switch_camera(i)
		game._process(.05)
		expect(game.mode=="camera" and game.feed.channel==i and game.feed.feeds.size()==6,"CCTV channel "+str(i))
	await click_button(game.ui.night_button)
	expect(game.feed.night and game.stage.film.get_shader_parameter("feed")==2.,"night mode click")
	game.switch_camera(1)
	expect(game.feed.night and game.feed.channel==1,"night persists across feeds")
	var press = InputEventKey.new()
	press.physical_keycode = KEY_N
	press.pressed = true
	game._input(press)
	expect(not game.feed.night,"keyboard night mode")
	game.toggle_night()
	game.back()
	expect(not game.feed.night and game.stage.film.get_shader_parameter("feed")==0.,"normal view restored")
	aim(Vector3(3.47,1.63,2.59))
	expect(game.contact=="","no remote customer menu")
	press_key(KEY_1)
	expect(game.run.s.equipped,"key draws weapon")
	press_key(KEY_1)
	expect(not game.run.s.equipped,"key holsters once")
	press_key(KEY_1)
	expect(game.run.s.equipped and game.contact=="shoot" and no_prompt() and game.ui.aim_marks.visible==game.cfg.symbols,"pistol keyboard slot")
	press_key(KEY_E)
	expect(game.mode=="shot" and latest_audio("shot","Effects"),"fire")
	for i in 2: game._process(.1)
	expect(game.mode=="scare" and latest_audio("rush","Scare"),"scare after successful shot")
	for i in 6: game._process(.1)
	expect(game.fright.struck and game.fright.attack.bus=="Scare","synchronised attack")
	for i in 8: game._process(.1)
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
		for k in 18: game._process(.1)
	expect(game.mode=="loss" and not game.run.active(),"game over")
	for i in 10: game._process(.1)
	expect(game.dog.position.distance_to(Vector3(1.34,0,1.14))<.1,"dog stays at door")
	for i in 100: game._process(.1)
	expect(game.mode=="loss","loss also waits")
	game._input(click)
	expect(game.mode=="stats","finish loss scene")
	game.home()
	game.character(2)
	game.choose_pet()
	game.pick_pet(0)
	game.run.rng.seed = 419
	game.finish_story()
	game.run.s.tutorial = 3
	# 0.9.1 saves have no timers. Give returning players the same initial delay.
	var legacy = game.run.save_data().duplicate(true)
	for key in ["perch","perch_until","next_perch"]: legacy.erase(key)
	legacy.time = 300.
	game.run.load_data(legacy)
	expect(game.run.s.perch==-1 and game.run.s.next_perch==379.,"restore ambient encounter timer")
	game.run.s.next_event = 500.
	scenario(-1)
	var before = game.run.s.customer.seed
	game.controls.pos = Vector3(-5.3,1.58,4.34)
	for i in 12:
		game._process(.1)
		expect(game.mode=="play" and not game.fright.active,"quiet hound")
	expect(game.encounters.pup.visible,"hound remains scenery")
	game.run.s.next_perch = game.run.s.time
	game._process(.1)
	expect(game.run.s.perch>=0 and game.run.s.perch<6 and game.run.s.next_perch>game.run.s.time,"timed apparition")
	game.run.s.perch = 3
	game.run.s.perch_until = game.run.s.time+25.
	game.switch_camera(3)
	game.toggle_night()
	for i in 5: game._process(.1)
	expect(game.mode=="scare" and game.fright.family==7,"camera gaze")
	for i in 18: game._process(.1)
	expect(game.mode=="camera" and game.feed.night and game.feed.channel==3,"restore same camera and night vision")
	game.leave_cameras()
	game.run.s.perch = 0
	game.controls.pos = Vector3(-2.51,1.58,2.33)
	aim(game.encounters.PERCHES[0])
	game._process(.1)
	aim(Vector3(0,1.32,-1))
	expect(game.encounters.fixed_on==0. and game.mode=="play","glance does not trigger")
	game.controls.pos = Vector3(-6,1.58,2.33)
	aim(game.encounters.PERCHES[0])
	for i in 5: game._process(.1)
	expect(game.mode=="play" and game.encounters.fixed_on==0.,"no gaze through walls")
	game.controls.pos = Vector3(-2.51,1.58,2.33)
	aim(game.encounters.PERCHES[0])
	for i in 5: game._process(.1)
	expect(game.mode=="scare","sustained gaze through glass")
	for i in 18: game._process(.1)
	game.run.s.perch = 1
	game.controls.pos = Vector3(3.47,1.58,.11)
	aim(game.encounters.PERCHES[1])
	for i in 5: game._process(.1)
	expect(game.mode=="scare" and game.run.s.perch==-1,"ceiling gaze")
	for i in 18: game._process(.1)
	expect(game.run.s.lives==3 and game.run.s.customer.seed==before,"no checkout penalty")
	game.controls.pos = Vector3(-15.1,1.58,24.3)
	game._process(.1)
	expect(game.run.s.radio_heard and game.files.read(2).radio_heard,"bus stop secret")
	for x in [-2.95,4.25]:
		game.controls.pos = Vector3(x,1.58,-5.31)
		game.controls.yaw = 0.
		Input.action_press("forward")
		for i in 10: game.controls.walk(.1,game.shop.walls,game.stage.eye)
		Input.action_release("forward")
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
	for id in Indicator.COUNT:
		scenario(id)
		game._process(.05)
		var is_clock = game.clock_text() in Indicator.DISPLAY
		game.speech_delay = 0.
		game._process(.05)
		var dialogue = Indicator.words(game.npc.profile,game.cfg.en,game.run.s.profile.name,game.cfg.fr)
		expect(game.ui.caption.visible and game.ui.caption.text=="„"+dialogue+"“","spoken dialogue "+str(id))
		expect(game.talk_left>0. and latest_audio("voice","Voices"),"audible till conversation "+str(id))
		expect(is_clock==(Indicator.channel(id)=="display"),"clock isolation "+str(id))
		if id>=Indicator.SKINWALKER:
			verify_case(id)
		else:
			game.switch_camera(1)
			game._process(.1)
			game.leave_cameras()
		game.action("pistol")
		if id>=Indicator.SKINWALKER:
			aim(Vector3(3.47,1.63,2.59))
			expect(game.contact=="shoot","physical shot "+str(id))
			game.action("primary")
		else: game.shoot()
		expect(game.mode=="shot" and game.run.s.caught==id+1,"successful shot "+str(id))
		for i in 17: game._process(.1)
		expect(game.mode=="play","next customer")
		await process_frame
	game.run.s.million = false
	game.run.s.visits = 15
	scenario(62)
	game.equip(true)
	game.shoot()
	for i in 17: game._process(.1)
	expect(game.mode=="play" and game.run.s.visits==16,"continuous play after customer 16")
	var previous = game.run.save_data().duplicate(true)
	previous.merge({"shift":5,"shifts":4,"summary":true,"visits":64},true)
	game.run.load_data(previous)
	game.restore()
	expect(game.mode=="play" and game.run.s.visits==64 and game.run.s.cash==previous.cash and not game.run.s.has("summary") and not game.run.s.has("shift") and not game.run.s.has("shifts"),"legacy break resumes directly")
	game.run.s.time = 599.95
	game.run.s.food = 1
	game.run.s.water = 1
	game.run.s.gap = .05
	game.live(.1)
	expect(game.mode=="play" and not game.run.s.customer.is_empty() and not game.run.s.food and not game.run.s.water,"customer arrives during bowl depletion")
	game.run.s.cash = Economy.GOAL-1
	scenario(92)
	game.equip(true)
	game.shoot()
	for i in 17: game._process(.1)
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

func verify_case(id):
	var npc = game.npc
	var fx = npc.manifestation
	var who = game.run.s.profile.name
	if fx:
		expect(fx.visible==(Indicator.channel(id)=="body"),"direct case "+str(id))
	else:
		expect(id in [108,109,112],"no missing model")
	var phrase = Indicator.words(npc.profile,false,who)
	if id==108: expect(phrase.contains(who) and phrase.contains("ERR//"),"fictional login")
	elif id==109: expect(phrase.begins_with("Sschk"),"gibberish")
	else: expect(phrase==Indicator.SMALLTALK[npc.profile.mood][0],"no second speech tell")
	if id==112:
		expect(game.belt.tag.visible and game.belt.tag.get_child(2).text==who,"signed apple")
		game.scan_product(0)
		game._process(.1)
		expect(game.belt.tag.visible,"tag stays on counter until decision")
	else: expect(not is_instance_valid(game.belt.tag),"ordinary product tags")
	game.switch_camera(1)
	game._process(.1)
	if id==112: expect(not game.belt.tag.visible,"no CCTV name overlay")
	if id in [104,105]:
		expect(npc.visible and not fx.visible,"night effect hidden by day")
		game.toggle_night()
		game._process(.1)
		expect(fx.visible and (not npc.visible if id==104 else absf(npc.arms[0].rotation.z)>1.),"night effect")
		game.toggle_night()
		game._process(.1)
		expect(npc.visible and not fx.visible,"day again")
	elif id==103:
		expect(not fx.visible,"no extra twin at till")
		game.switch_camera(3)
		game._process(.1)
		expect(fx.twin.is_visible_in_tree() and fx.twin.global_position.z< -6 and fx.twin.profile.seed==npc.profile.seed,"back room twin")
	elif id in [107,110]:
		expect(not fx.visible,"nothing projected in front")
		game.switch_camera(5)
		game._process(.1)
		expect(fx.is_visible_in_tree(),"physical rear sign")
	elif id in [100,101,102,106]:
		expect(fx.is_visible_in_tree(),"CCTV only case")
		if id==102: expect(fx.twin.profile.seed==npc.profile.seed and fx.twin.position.x>.5,"matching double")
		if id==106:
			expect(game.stage.film.get_shader_parameter("interference")>0. and not latest_audio("tube","Scare"),"silent signal dropout")
			expect(fx.moving.size()==9 and fx.moving[0].get_parent()==fx.head and fx.transform==npc.body.transform,"CCTV clue stays on customer")
			expect(game.run.s.lives==3,"camera clue is harmless")
	elif fx:
		expect(not fx.visible,"no second CCTV effect")
	game.leave_cameras()
	game._process(.1)
	expect(npc.visible and game.stage.film.get_shader_parameter("interference")==0.,"no remaining interference")
	if fx: expect(fx.visible==(Indicator.channel(id)=="body"),"restore direct view")
	if id==104 or id==106:
		for i in 12:
			game.switch_camera(i%6)
			if i==6: game.toggle_night()
			game._process(.1)
			if i%6 not in [1,5]:
				expect(npc.visible and not fx.visible and game.stage.film.get_shader_parameter("interference")==0.,"no leakage between camera feeds")
		game.leave_cameras()
		game._process(.1)
		expect(not game.feed.night and npc.visible and not fx.visible,"no leakage after closing")
	if id==120:
		expect(npc.face.position.y>2.,"long neck reached")
		game.switch_camera(1)
		game._process(.1)
		expect(is_equal_approx(npc.face.position.y,1.65),"neck reset on camera")
		game.leave_cameras()
