extends Control
const BOLD = preload("res://assets/Anton.ttf")
const TEXT = preload("res://assets/Barlow.ttf")
const WHITE = Color("fff1d7")
const Glyph = preload("res://ui/glyph.gd")
const LINE = Color("394548")
const SOFT = Color("222c2e")
var editor
var press_font = ShaderMaterial.new()
const DIM = Color("b0bcb8")
const FIRE = Color("ff693d")
const MINT = Color("87d9bb")
const DARK = Color("0c1316fa")
const INK = Color("090e10")
const Setting = preload("res://game/settings.gd")
const Controls = preload("res://game/controls.gd")
const Eco = preload("res://game/economy_config.gd")

var game
var cfg
var f = 1.
var sheet_body
var scroll
var message
var status
var prompt
var coin
var health
var shift
var caption
var task
var task_lines = []
var goals = []
var direction
var aim_marks
var slot_button
var progress
var reslabel
var fps
var flags = []

func start(root):
	game = root
	press_font.shader = preload("res://ui/print.gdshader")
	cfg = game.settings.v
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func t(de,eng):
	return game.t(de,eng)

func clear():
	flags.clear()
	editor = null
	f = cfg.text
	for child in get_children():
		remove_child(child)
		child.queue_free()
	fps = null
	scroll = null
	reslabel = null
	message = null
	caption = null

func put(parent,n,at=Vector2.ZERO,dims=Vector2.ZERO):
	parent.add_child(n)
	n.position = at
	if dims!=Vector2.ZERO: n.size = dims
	return n

func glyph(parent,kind,at,dim,col=WHITE):
	var n = Glyph.new().init(kind,col)
	return put(parent,n,at,Vector2.ONE*dim if dim is float or dim is int else dim)

func stock(at,dim,shade=Color("0b1215")):
	var n = ColorRect.new()
	n.mouse_filter = MOUSE_FILTER_IGNORE
	n.material = ShaderMaterial.new()
	n.material.shader = preload("res://ui/paper.gdshader")
	n.material.set_shader_parameter("paper",shade)
	return put(self,n,at,dim)

func line_label(parent,at,dim,content,px=21,col=WHITE,font=TEXT,align=0):
	var l = text(parent,content,px,col,font)
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.position = at
	l.size = dim
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return l

func icon_btn(at,dim,id,fn,kind=2,side=25):
	var b = fixed(at,dim,"",fn,kind)
	glyph(b,id,(dim-Vector2.ONE*side)*.5,side,INK if kind==1 else WHITE)
	return b

func flat(col,r=2,border=Color.TRANSPARENT):
	var style = StyleBoxFlat.new()
	style.bg_color = col
	style.set_corner_radius_all(r)
	style.border_color = border
	if border.a>0: style.set_border_width_all(1)
	return style

func rect(parent,at,dims,col,r=0,border=Color.TRANSPARENT):
	var n = Panel.new()
	n.mouse_filter = MOUSE_FILTER_IGNORE
	n.add_theme_stylebox_override("panel",flat(col,r,border))
	return put(parent,n,at,dims)

func text(parent,content,px=23,col=WHITE,font=TEXT):
	var label = Label.new()
	label.text = content
	label.add_theme_font_override("font",font)
	label.add_theme_font_size_override("font_size",roundi(px*(f if font==TEXT else 1.)))
	label.add_theme_color_override("font_color",col)
	label.add_theme_color_override("font_shadow_color",Color("00000082"))
	label.add_theme_constant_override("shadow_offset_y",2)
	label.mouse_filter = MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label

func label(at,content,px=23,col=WHITE,font=TEXT,width=0,align=0):
	var n = text(self,content,px,col,font)
	n.position = at
	if width:
		n.size.x = width
		n.horizontal_alignment = align
	return n

func para(parent,s,px=22,col=DIM):
	var l = text(parent,"",px,col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.text = s
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	return l

func button(parent,title,fn,kind=0,h=52,px=23):
	var b = Button.new()
	b.text = title
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	b.custom_minimum_size = Vector2(0,h)
	b.add_theme_font_override("font",TEXT)
	b.add_theme_font_size_override("font_size",roundi(px*f))
	var normal = [SOFT,FIRE,Color("172023ec"),Color("432322ef"),Color("08111446")][kind]
	var col = [WHITE,INK,DIM,Color("ff8368"),WHITE][kind]
	b.add_theme_stylebox_override("normal",flat(normal,4,LINE if kind in [0,2] else Color.TRANSPARENT))
	b.add_theme_stylebox_override("disabled",flat(Color("13191b99"),3))
	b.add_theme_stylebox_override("hover",flat(Color("ff865a") if kind==1 else Color("37484a"),4,Color("ff9966") if kind==1 else Color("738180")))
	b.add_theme_stylebox_override("pressed",flat(Color("da5730") if kind==1 else Color("495956"),4))
	b.add_theme_color_override("font_color",col)
	b.add_theme_color_override("font_hover_color",INK if kind==1 else WHITE)
	b.add_theme_color_override("font_pressed_color",WHITE)
	b.add_theme_color_override("font_disabled_color",Color("66706c"))
	b.clip_text = true
	if fn.is_valid():
		b.pressed.connect(func(): game.audio.play("switch","Effects",randf_range(1.03,1.15),-15.))
		b.pressed.connect(fn)
	parent.add_child(b)
	return b

func fixed(at,dims,title,fn,kind=0,px=22):
	var b = button(self,title,fn,kind,dims.y,px)
	b.position = at
	b.size = dims
	return b

func row(p,space=10):
	var n = HBoxContainer.new()
	n.add_theme_constant_override("separation",space)
	p.add_child(n)
	return n

func fill(n,ratio=1.):
	n.size_flags_horizontal = SIZE_EXPAND_FILL
	n.size_flags_stretch_ratio = ratio
	return n

func stack(p,space=10):
	var n = VBoxContainer.new()
	n.add_theme_constant_override("separation",space)
	p.add_child(n)
	return n

func shade(strength=.95,extent=.64):
	var g = Gradient.new()
	g.offsets = PackedFloat32Array([0.,.42,1.])
	g.colors = PackedColorArray([Color(.017,.029,.035,strength),Color(.015,.025,.031,strength*.83),Color(.02,.035,.038,0.)])
	var tex = GradientTexture2D.new()
	tex.gradient = g
	var n = TextureRect.new()
	n.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	n.texture = tex
	n.mouse_filter = MOUSE_FILTER_IGNORE
	put(self,n,Vector2.ZERO,Vector2(size.x*extent,size.y))

func sheet(title,back,width=782,left=false,nav=false):
	var top = (size.y-660)*.5
	var x = 56. if left else (size.x-width)*.5
	if not left: rect(self,Vector2.ZERO,size,Color("020608aa"))
	else: shade(.97,.67)
	rect(self,Vector2(x-1,top-1),Vector2(width+2,662),LINE,4)
	stock(Vector2(x,top),Vector2(width,660))
	rect(self,Vector2(x,top+21),Vector2(5,43),FIRE)
	var head = line_label(self,Vector2(x+30,top+3),Vector2(width-215,76),title,32 if left else 38,WHITE,BOLD)
	head.material = press_font
	if back.is_valid():
		var leave = fixed(Vector2(x+width-165,top+16),Vector2(137,51),"    "+t("Zurück","Back"),back,2,20)
		glyph(leave,"back",Vector2(14,15),21)
	rect(self,Vector2(x+30,top+84),Vector2(width-60,1),LINE)
	var extra = 226 if nav else 0
	scroll = put(self,ScrollContainer.new(),Vector2(x+30+extra,top+104),Vector2(width-56-extra,533))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.get_v_scroll_bar().add_theme_stylebox_override("scroll",flat(INK,4))
	var handle = flat(Color("697a76"),4)
	handle.content_margin_left = 5
	handle.content_margin_right = 5
	for state in ["grabber","grabber_highlight","grabber_pressed"]:
		scroll.get_v_scroll_bar().add_theme_stylebox_override(state,handle)
	var padding = MarginContainer.new()
	padding.add_theme_constant_override("margin_right",11)
	scroll.add_child(padding)
	sheet_body = fill(stack(fill(padding),12))
	return sheet_body

func reveal(node,delay):
	var x = node.position.x
	node.position.x -= 19
	node.modulate.a = .0
	var tween = node.create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(node,"position:x",x,.47).set_delay(delay)
	tween.tween_property(node,"modulate:a",1.,.32).set_delay(delay)

func hover_bar(bar,title):
	bar.mouse_entered.connect(func():
		if bar.disabled: return
		game.audio.play("latch","Effects",1.43,-29.)
		bar.create_tween().tween_property(title,"position:x",79.,.13))
	bar.mouse_exited.connect(func(): bar.create_tween().tween_property(title,"position:x",67.,.14))

func home():
	shade(.995,minf(.98,860./size.x))
	var x = maxf(76.,size.x*.061)
	var y = (size.y-720.)*.5
	rect(self,Vector2(0,0),Vector2(size.x,16),INK)
	rect(self,Vector2(0,size.y-16),Vector2(size.x,16),INK)
	glyph(self,"paw",Vector2(x,y+47),22,FIRE)
	label(Vector2(x+34,y+46),t("PSYCHOLOGISCHER HORROR","PSYCHOLOGICAL HORROR"),17,DIM)
	var a = label(Vector2(x,y+67),"ONE MILLION",91,WHITE,BOLD)
	a.material = press_font
	var b = label(Vector2(x-2,y+161),"LEFT",124,FIRE,BOLD)
	b.material = press_font
	reveal(a,0.)
	reveal(b,.08)
	var neon = b.create_tween().set_loops()
	neon.tween_interval(3.1)
	neon.tween_property(b,"self_modulate",Color(.64,.53,.52),.32 if cfg.flashes else .056)
	neon.tween_property(b,"self_modulate",Color.WHITE,.46 if cfg.flashes else .12)
	glyph(self,"barcode",Vector2(x+226,y+249),Vector2(160,34),Color("c5bdaca4"))
	var recent = game.recent()
	var entries = [
		["key",t("Neues Spiel","New game"),game.new_game],
		["play",t("Spiel fortsetzen","Continue"),game.resume_last],
		["save",t("Speicherstände","Save slots"),game.slots],
		["settings",t("Einstellungen","Settings"),game.preferences],
		["credits",t("Mitwirkende","Credits"),game.credits]]
	if recent:
		var first = entries[0]
		entries[0] = entries[1]
		entries[1] = first
	for i in entries.size():
		var entry = entries[i]
		var at = Vector2(x,y+341+i*62)
		var bar = fixed(at,Vector2(382,56),"",entry[2],1 if i==0 else 4)
		bar.disabled = entry[0]=="play" and not recent
		var tint = INK if i==0 else Color("697371") if bar.disabled else WHITE
		glyph(bar,entry[0],Vector2(20,15),26,tint)
		var title = line_label(bar,Vector2(67,0),Vector2(276,56),entry[1],23,tint)
		reveal(bar,.12+i*.046)
		hover_bar(bar,title)
		title.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
		if i==0:
			glyph(bar,"next",Vector2(337,15),26,INK)
		else:
			rect(bar,Vector2(0,56),Vector2(382,1),Color("70838049"))
	var build = ProjectSettings.get_setting("application/config/version","")
	label(Vector2(x,y+662),"V "+build+"    /    "+t("OFFLINE","OFFLINE"),15,DIM)
	var exit_button = fixed(Vector2(x+196,y+655),Vector2(185,38),t("Spiel beenden","Quit game")+"   ×",game.shutdown,4,16)
	exit_button.add_theme_color_override("font_color",DIM)
	var corner = Vector2(size.x-253,37)
	rect(self,corner,Vector2(208,58),Color("080f12e6"),4,LINE)
	for i in 3:
		var b_flag = fixed(corner+Vector2(6+i*66,5),Vector2(63,47),"",game.language.bind(i),4)
		flags.append(b_flag)
		b_flag.tooltip_text = ["Deutsch","English","Français"][i]
		var flag = preload("res://ui/flag.gd").new()
		flag.country = i
		flag.mouse_filter = MOUSE_FILTER_IGNORE
		put(b_flag,flag,Vector2(12,11),Vector2(39,24))
		if i==game.language_id():
			rect(b_flag,Vector2(8,47),Vector2(47,3),FIRE)
	if recent:
		var s = game.files.read(recent)
		var pos = Vector2(size.x-404,size.y-124)
		rect(self,pos,Vector2(354,82),Color("091012e1"),3,LINE)
		rect(self,pos,Vector2(4,82),FIRE)
		glyph(self,"paw",pos+Vector2(17,26),29,FIRE)
		line_label(self,pos+Vector2(62,8),Vector2(275,34),s.profile.name+"  &  "+game.Run.DOG_NAME,22)
		line_label(self,pos+Vector2(62,42),Vector2(275,29),t("Schicht ","Shift ")+str(s.shift)+"   /   "+game.euro(s.cash),17,DIM)

func counter():
	if cfg.counter:
		fps = label(Vector2(size.x*.5-70,9),"",16,MINT,TEXT,140,1)

func banner(width,h,px,col):
	var at = Vector2((size.x-width)*.5,h)
	var line = line_label(self,at,Vector2(width,0),"",px,col,TEXT,1)
	line.clip_text = false
	line.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	line.add_theme_constant_override("outline_size",2)
	line.add_theme_color_override("font_outline_color",Color("080b0ec0"))
	line.add_theme_constant_override("shadow_offset_x",0)
	line.add_theme_constant_override("shadow_offset_y",1)
	return line

func display(line,copy):
	line.visible = not copy.is_empty()
	if line.text==copy: return
	line.text = copy
	var width = line.get_theme_font("font").get_string_size(copy,HORIZONTAL_ALIGNMENT_LEFT,-1,line.get_theme_font_size("font_size")).x
	var limit = 650. if line==caption else 604.
	line.size = Vector2(minf(width+8.,limit),0.)
	line.position.x = (size.x-line.size.x)*.5

func hud():
	var w = size.x
	var h = size.y
	rect(self,Vector2(39,25),Vector2(300,88),Color("090f13ea"),4,Color("56676999"))
	rect(self,Vector2(39,26),Vector2(4,86),FIRE)
	coin = line_label(self,Vector2(58,29),Vector2(165,45),"",28,WHITE,BOLD)
	health = []
	for i in 3:
		health.append(glyph(self,"heart",Vector2(229+i*31,36),26,Color("ff3936")))
	shift = line_label(self,Vector2(58,71),Vector2(263,25),"",16,DIM)
	rect(self,Vector2(58,101),Vector2(263,4),Color("42514d"))
	progress = rect(self,Vector2(58,101),Vector2(2,4),FIRE)
	rect(self,size*.5-Vector2(5,5),Vector2(10,10),Color("0f1315c2"),5)
	rect(self,size*.5-Vector2(3,3),Vector2(6,6),Color.WHITE,4)
	aim_marks = Control.new()
	aim_marks.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(aim_marks)
	for side in [-1,1]:
		rect(aim_marks,size*.5+Vector2(14*side-1,-7),Vector2(2,14),WHITE)
		for edge in [-1,1]:
			rect(aim_marks,size*.5+Vector2(12*side-3,edge*7-1),Vector2(6,2),WHITE)
	prompt = banner(220,h*.5+48,15,WHITE)
	message = banner(600,120,18,MINT)
	caption = banner(640,h-196,20,WHITE)
	goals = [t("Mach das Licht an","Turn on the lights"),t("Putz den Boden","Clean the floor"),t("Lies Papas Zettel","Read Dad’s note"),t("Bedien den ersten Kunden","Serve the first customer")]
	task_lines.clear()
	var y = 27.
	for i in goals.size():
		var row = banner(490,y,25 if i==0 else 17,WHITE if i==0 else Color("cdc9bf"))
		row.position.x = w-531
		row.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		if i==0: row.add_theme_font_override("font",BOLD)
		task_lines.append(row)
		y += (38 if i==0 else 25)*f
	task = task_lines[0]
	direction = preload("res://ui/trail_pointer.gd").new()
	direction.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(direction)
	# Only slot one holds equipment.
	var start = Vector2(w*.5-192,h-106)
	rect(self,start-Vector2(7,7),Vector2(398,88),Color("0b1115dc"),6,Color("5b605e"))
	for i in 5:
		var at = start+Vector2(78*i,0)
		if i==0:
			slot_button = fixed(at,Vector2(72,74),"",Callable(),0)
			slot_button.mouse_filter = MOUSE_FILTER_IGNORE
			var picture = TextureRect.new()
			picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			picture.texture = preload("res://assets/pistol.svg")
			picture.mouse_filter = MOUSE_FILTER_IGNORE
			put(self,picture,at+Vector2(5,19),Vector2(62,42))
			label(at+Vector2(6,0),game.key("pistol"),15,WHITE)
		else:
			rect(self,at,Vector2(72,74),Color("1b2428c2"),3,Color("39464a"))
			glyph(self,"frame",at+Vector2(10,11),Vector2(52,52),Color("84959022"))
			rect(self,at+Vector2(32,36),Vector2(9,2),Color("637170"))
	set_equipped(game.run.s.equipped)
	counter()

func set_equipped(armed):
	var style = flat(Color("5c3427") if armed else Color("27302f"),3,FIRE if armed else DIM)
	style.set_border_width_all(3 if armed else 1)
	slot_button.add_theme_stylebox_override("normal",style)
	slot_button.add_theme_stylebox_override("hover",style)

func update_hud(s,context,notice,subtitle):
	coin.text = game.euro(s.cash)
	for i in 3: health[i].modulate = Color.WHITE if i<s.lives else Color("3c565b")
	shift.text = t("SCHICHT ","SHIFT ")+str(s.shift)+"    /    "+("%.2f" % (maxi(s.cash,0)*.0001))+" %   ·   1 M"
	progress.size.x = clampf(s.cash*.000263,2,263)
	aim_marks.visible = cfg.symbols and game.contact=="shoot"
	prompt.position.y = size.y*.5+(17 if game.contact=="dog" else 48)
	display(prompt,context)
	display(message,notice)
	display(caption,subtitle)
	var first = 4 if s.tutorial>=3 else mini(3,s.tutorial+2)
	for i in task_lines.size():
		var row = task_lines[i]
		var copy = goals[first+i] if first+i<goals.size() else ""
		if i==0 and s.tutorial==-1 and s.broom:
			copy += "   %d/%d" % [s.swept.size(),game.Run.MUD.size()]
		row.visible = not copy.is_empty()
		if row.text!=copy: row.text = copy
	direction.visible = false
	if s.tutorial<2:
		var point = game.trail.waypoint(s,game.controls.pos)
		direction.track(game.stage.eye,point,size)

func character(profile):
	editor = preload("res://ui/fitting_panel.gd").new()
	editor.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(editor)
	editor.build(self,profile)

func settings_page(page):
	var p = sheet(t("EINSTELLUNGEN","SETTINGS"),game.back_settings,1100,false,true)
	var choices = [t("Audio","Audio"),t("Grafik","Graphics"),t("Steuerung","Controls"),t("Zugang","Accessibility"),t("Sprache","Language")]
	var at = (size-Vector2(1100,660))*.5+Vector2(28,104)
	rect(self,at+Vector2(210,0),Vector2(1,530),LINE)
	for i in choices.size():
		var pos = at+Vector2(0,i*65)
		fixed(pos,Vector2(190,56),choices[i],game.options_page.bind(i),1 if page==i else 4,20)
	glyph(self,"barcode",at+Vector2(20,490),Vector2(140,32),LINE)
	var fields = [
		["Master","Music","Effects","Steps","Scare","Ambient","Voices","Dog","MusicOn","EffectsOn","ScareOn","limiter"],
		["res","dynamic","texture","model","shadow","distance","lighting","aa","fog","vhs","grain","warp","shake","blur","reflection","particles","camres","camfps","brightness","contrast","fps","counter"],
		["mouse","sensitivity","fov","invert","toggle"],
		["sub","text","mild","flashes","shake","blur","symbols","captions"]]
	var labels = [
		["Gesamt|Master","Musik|Music","Effekte|Effects","Kundenschritte|Customer steps","Jumpscares","Umgebung|Ambience","Stimmen|Voices","Hund|Dog","Musik aktiv|Enable music","Effekte aktiv|Enable effects","Schreckton aktiv|Enable scare sounds","Lautstärke begrenzen|Limit volume"],
		["3D-Auflösung|3D resolution","Dynamische Auflösung|Dynamic resolution","Texturen|Textures","Modelle|Models","Schatten|Shadows","Sichtweite|View distance","Licht|Lighting","MSAA","Nebel|Fog","VHS","Filmkorn|Grain","Verzerrung|Distortion","Kamerawackeln|Camera motion","Bewegungsunschärfe|Motion blur","Reflexionen|Reflections","Partikel|Particles","Kamerabreite|CCTV width","Kamera-FPS|CCTV fps","Helligkeit|Brightness","Kontrast|Contrast","FPS-Limit|FPS cap","FPS anzeigen|Show FPS"],
		["Maus|Mouse","Kamera|Camera","Sichtfeld|Field of view","Y invertieren|Invert Y","Sprint umschalten|Toggle sprint"],
		["Untertitel|Subtitles","Textgröße|Text size","Sanfte Jumpscares|Mild scares","Blitze reduzieren|Reduce flashes","Kamerawackeln|Camera motion","Bewegungsunschärfe|Motion blur","Hinweise mit Symbolen|Symbol cues","Geräusche als Text|Sound captions"]]
	if page==4:
		for i in 3:
			button(p,["Deutsch","English","Français"][i],game.language.bind(i),1 if i==game.language_id() else 0)
		return
	if page==1:
		var presets = row(p,6)
		var presets_names = [t("Sehr niedrig","Very low"),t("Niedrig","Low"),t("Mittel","Medium"),t("Hoch","High"),t("Eigen","Custom")]
		for i in 5:
			fill(button(presets,presets_names[i],game.option.bind("preset",i),1 if cfg.preset==i else 2,42,19))
		reslabel = text(p,"",20,MINT)
		resolution()
	for i in fields[page].size():
		var id = fields[page][i]
		var line = row(p)
		var split = labels[page][i].split("|")
		fill(text(line,t(split[0],split[split.size()-1]),22))
		if id in Setting.SLIDERS or id in Setting.Sound.BUS:
			var bounds = Setting.SLIDERS.get(id,[0,100,1])
			var slider = HSlider.new()
			slider.min_value = bounds[0]
			slider.max_value = bounds[1]
			slider.step = bounds[2]
			slider.value = cfg[id]
			slider.custom_minimum_size = Vector2(329,48)
			slider.scrollable = false
			var bar = flat(Color("475653"),4)
			bar.content_margin_top = 5
			bar.content_margin_bottom = 5
			slider.add_theme_stylebox_override("slider",bar)
			slider.add_theme_stylebox_override("grabber_area",flat(FIRE))
			line.add_child(slider)
			var n = text(line,format_val(id,cfg[id]),20,MINT)
			n.custom_minimum_size.x = 78
			slider.value_changed.connect(func(value):
				n.text = format_val(id,value)
				game.change(id,value))
		elif id in Setting.OPTIONS:
			var list = Setting.OPTIONS[id]
			var val = str(cfg[id])
			if list==[0,1,2]: val = [t("Niedrig","Low"),t("Mittel","Medium"),t("Hoch","High")][cfg[id]]
			if id=="shadow" and not cfg[id]: val=t("Aus","Off")
			if id=="fps" and not cfg[id]: val=t("Unbegrenzt","Unlimited")
			button(line,val+"    ›",game.option.bind(id,list[(list.find(cfg[id])+1)%list.size()]),0,45,21).custom_minimum_size.x = 229
		else:
			button(line,t("Ein","On") if cfg[id] else t("Aus","Off"),game.option.bind(id,not cfg[id]),1 if cfg[id] else 0,45,21).custom_minimum_size.x = 184
	if page==0:
		button(p,t("Audio zurücksetzen","Reset audio"),game.option.bind("reset",true))
	if page==2:
		var names = [t("Vorwärts","Forward"),t("Zurück","Back"),t("Links","Left"),t("Rechts","Right"),"Sprint",t("Interagieren","Use"),"Pause",t("Pistole","Pistol"),t("Nachtsicht","Night vision")]
		var i = 0
		for k in Controls.KEYS:
			var line = row(p)
			fill(text(line,names[i],22))
			button(line,"…" if game.binding==k else game.key(k),game.rebind.bind(k),0,44).custom_minimum_size.x = 184
			i += 1

func format_val(id,v):
	if id=="res" or id in Setting.Sound.BUS: return str(int(v))+" %"
	return str(snappedf(v,.01))

func resolution():
	if is_instance_valid(reslabel):
		var dim = game.stage.size
		reslabel.text = t("Intern   ","Internal   ")+str(dim.x)+" × "+str(dim.y)+" px     /     "+str(game.stage.scale_percent)+" %"
