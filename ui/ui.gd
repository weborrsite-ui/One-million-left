extends Control
const BOLD = preload("res://assets/Anton.ttf")
const TEXT = preload("res://assets/Barlow.ttf")
const WHITE = Color("f5eddb")
const DIM = Color("b0bcb8")
const FIRE = Color("f36441")
const MINT = Color("87d9bb")
const DARK = Color("101918f5")
const INK = Color("090e10")
const Setting = preload("res://game/settings.gd")
const Controls = preload("res://game/controls.gd")
const Eco = preload("res://game/economy_config.gd")

var game
var cfg
var en = false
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
var icon
var stick
var thumb
var use_button
var progress
var reslabel
var fps
var center = Vector2.ZERO
var radius = 77.
var touches = {}

func start(root):
	game = root
	cfg = game.settings.v
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func t(de,eng):
	return eng if cfg.en else de

func clear():
	touches.clear()
	en = cfg.en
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
	var normal = [Color("22302ff4"),FIRE,Color("141c1fde"),Color("442120ed"),Color("101719bf")][kind]
	var col = [WHITE,INK,DIM,Color("ff8368"),WHITE][kind]
	b.add_theme_stylebox_override("normal",flat(normal,3,Color("45524e") if kind==0 else Color.TRANSPARENT))
	b.add_theme_stylebox_override("disabled",flat(Color("13191b99"),3))
	b.add_theme_stylebox_override("hover",flat(WHITE))
	b.add_theme_stylebox_override("pressed",flat(Color("ce4c2b")))
	b.add_theme_color_override("font_color",col)
	b.add_theme_color_override("font_hover_color",INK)
	b.add_theme_color_override("font_pressed_color",WHITE)
	b.add_theme_color_override("font_disabled_color",Color("66706c"))
	b.clip_text = true
	if fn.is_valid(): b.pressed.connect(fn)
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

func sheet(title,back,width=782,left=false):
	var top = (size.y-660)*.5
	var x = 56. if left else (size.x-width)*.5
	if not left: rect(self,Vector2.ZERO,size,Color("02060894"))
	else: shade(.97,.67)
	rect(self,Vector2(x,top),Vector2(width,660),DARK,5,Color("384542"))
	rect(self,Vector2(x,top),Vector2(5,73),FIRE)
	label(Vector2(x+25,top+12),title,33,WHITE,BOLD)
	if back.is_valid(): fixed(Vector2(x+width-158,top+12),Vector2(138,49),t("Zurück","Back"),back,2)
	rect(self,Vector2(x+24,top+74),Vector2(width-48,1),Color("35433e"))
	scroll = put(self,ScrollContainer.new(),Vector2(x+24,top+86),Vector2(width-48,552))
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	sheet_body = fill(stack(scroll,12))
	return sheet_body

func home():
	shade(.995,.63)
	var x = maxf(76.,size.x*.061)
	var y = (size.y-720.)*.5
	rect(self,Vector2(0,0),Vector2(size.x,22),INK)
	rect(self,Vector2(0,size.y-22),Vector2(size.x,22),INK)
	rect(self,Vector2(x,y+64),Vector2(36,4),FIRE)
	label(Vector2(x+49,y+51),t("PSYCHOLOGISCHER HORROR","PSYCHOLOGICAL HORROR"),16,DIM)
	label(Vector2(x,y+76),"ONE MILLION",85,WHITE,BOLD)
	label(Vector2(x-2,y+165),"LEFT",115,FIRE,BOLD)
	var entries = [[t("Neues Spiel","New game"),game.new_game],[t("Spiel fortsetzen","Continue"),game.resume_last],[t("Speicherstände","Save slots"),game.slots],[t("Einstellungen","Settings"),game.preferences],[t("Credits","Credits"),game.credits]]
	var has_save = game.recent()!=0
	for i in entries.size():
		var selected = (i==1 if has_save else i==0)
		var b = fixed(Vector2(x,y+349+i*59),Vector2(346,51),"    "+entries[i][0],entries[i][1],1 if selected else 4,24)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if i==1 and not has_save: b.disabled = true
		if selected:
			label(Vector2(x+306,y+353+i*59),"›",32,INK)
	label(Vector2(x,y+660),"0.1.0    /    "+t("LOKAL","LOCAL"),15,DIM)
	var ax = size.x-285
	rect(self,Vector2(ax,size.y-91),Vector2(222,47),Color("050b0dc9"))
	rect(self,Vector2(ax+16,size.y-72),Vector2(10,10),FIRE,5)
	label(Vector2(ax+38,size.y-81),"CAM  01     /     02 : 17",19,WHITE)
	if cfg.touchUI and size.x<size.y:
		label(Vector2(size.x-416,41),t("Im Querformat spielen","Play in landscape"),17,DIM,TEXT,350,2)

func counter():
	if cfg.counter:
		fps = label(Vector2(size.x*.5-70,16),"",17,MINT,TEXT,140,1)

func hud():
	var w = size.x
	var h = size.y
	rect(self,Vector2(40,26),Vector2(305,94),Color("0c1416df"),4)
	coin = label(Vector2(57,32),"",31,WHITE,BOLD)
	health = label(Vector2(223,40),"",22,FIRE)
	shift = label(Vector2(58,79),"",16,DIM)
	rect(self,Vector2(57,108),Vector2(267,4),Color("42514d"))
	progress = rect(self,Vector2(57,108),Vector2(2,4),FIRE)
	label(size*.5-Vector2(4,17),"·",29,WHITE)
	prompt = label(Vector2(w*.5-265,h*.5+39),"",21,WHITE,TEXT,530,1)
	message = label(Vector2(w*.5-294,116),"",20,MINT,TEXT,588,1)
	caption = label(Vector2(w*.5-304,h-153),"",20,WHITE,TEXT,608,1)
	icon = label(Vector2(w*.5-290,h-69),"",20,DIM,TEXT,580,1)
	if cfg.touchUI:
		radius = 79.*cfg.stick
		center = Vector2(radius+77.,h-radius-60.)
		stick = rect(self,center-Vector2.ONE*radius,Vector2.ONE*radius*2,Color("18282a80"),160,Color("e2e8deaa"))
		thumb = rect(self,center-Vector2(32,32),Vector2(64,64),Color("efece6aa"),38)
		stick.modulate.a = cfg.alpha
		thumb.modulate.a = cfg.alpha
		var b = cfg.button
		use_button = fixed(Vector2(w-196*b-50,h-134*b),Vector2(196,74)*b,t("Benutzen","Use"),game.action.bind("use"),1,22)
		var run = fixed(Vector2(67,h-2.*radius-142),Vector2(121,59)*b,t("Sprint","Run"),Callable(),0,21)
		touches = {run:"run",use_button:"use"}
		run.button_down.connect(game.sprint.bind(true))
		run.button_up.connect(game.sprint.bind(false))
		var cycle = fixed(Vector2(w-206*b-50,h-222*b),Vector2(206,65)*b,t("Inventar","Inventory"),game.action.bind("cycle"))
		var pause = fixed(Vector2(w-119*b,25),Vector2(74,61)*b,"II",game.pause,0,24)
		var book = fixed(Vector2(w-279*b,25),Vector2(145,61)*b,t("Laden","Shop"),game.management)
		var dog_btn = fixed(Vector2(w-439*b,25),Vector2(145,61)*b,game.run.s.profile.dog,game.care)
		touches.merge({cycle:"cycle",pause:"pause",book:"bag",dog_btn:"call"})
		for n in [use_button,run,cycle,pause,book,dog_btn]:
			n.modulate.a = cfg.alpha
	else:
		label(Vector2(w-557,39),game.key("bag")+"  "+t("Laden","Shop")+"     "+game.key("call")+"  "+game.run.s.profile.dog+"     "+game.key("pause")+"  "+t("Pause","Pause"),19,WHITE,TEXT,507,2)
	counter()

func update_hud(s,context,notice,subtitle,tool):
	coin.text = game.euro(s.cash)
	health.text = "♥ ".repeat(s.lives)+"· ".repeat(3-s.lives)
	shift.text = t("SCHICHT ","SHIFT ")+str(s.shift)+"    /    "+("%.2f" % (maxi(s.cash,0)*.0001))+" %   ·   1 M"
	progress.size.x = clampf(s.cash*.000267,2,267)
	prompt.text = context
	message.text = notice
	caption.text = subtitle
	icon.text = tool
	if cfg.touchUI:
		thumb.position = center+game.controls.stick*radius-Vector2(32,32)

func entry(p,placeholder,value):
	var l = LineEdit.new()
	l.max_length = 16
	l.placeholder_text = placeholder
	l.text = value
	l.custom_minimum_size = Vector2(230,49)
	l.add_theme_font_override("font",TEXT)
	l.add_theme_font_size_override("font_size",23)
	l.add_theme_stylebox_override("normal",flat(Color("243434"),3))
	l.alignment = HORIZONTAL_ALIGNMENT_CENTER
	p.add_child(l)
	return l

func character(profile):
	var p = sheet(t("WER BLEIBT BEI DIR?","WHO STAYS WITH YOU?"),game.home,507,true)
	var names = row(p)
	fill(text(names,t("Dein Name","Your name"),22))
	entry(names,"Alex",profile.name).text_changed.connect(func(v): profile.name=v)
	var dogs = row(p)
	fill(text(dogs,t("Hundename","Dog’s name"),22))
	entry(dogs,"Milo",profile.dog).text_changed.connect(func(v): profile.dog=v)
	for item in [["skin",t("Haut","Skin"),game.Person.SKIN],["hair",t("Haare","Hair"),game.Person.HAIR]]:
		var line = row(p,7)
		fill(text(line,item[1],22))
		for i in item[2].size():
			var b = button(line,"",game.customize.bind(item[0],i),0,44)
			b.custom_minimum_size.x = 43
			var style = flat(Color(item[2][i]),4,WHITE if i==profile[item[0]] else Color.TRANSPARENT)
			style.set_border_width_all(4)
			b.add_theme_stylebox_override("normal",style)
	para(p,t("Rasse wählen","Choose a breed"),18)
	for i in 3:
		button(p,["Golden Retriever",t("Deutscher Schäferhund","German Shepherd"),"Beagle"][i],game.customize.bind("breed",i),1 if profile.breed==i else 0,48)
	button(p,t("Schlüssel annehmen   ›","Take the keys   ›"),game.begin,1,62)
	fixed(Vector2(size.x*.715-146,size.y-98),Vector2(72,52),"‹",game.spin.bind(-.62))
	fixed(Vector2(size.x*.715+74,size.y-98),Vector2(72,52),"›",game.spin.bind(.62))
	label(Vector2(size.x*.715-72,size.y-86),"360°",21,WHITE,TEXT,144,1)

func settings_page(page):
	var p = sheet(t("EINSTELLUNGEN","SETTINGS"),game.back_settings,1020)
	var choices = [t("Audio","Audio"),t("Grafik","Graphics"),t("Steuerung","Controls"),t("Zugang","Accessibility"),t("Sprache","Language")]
	var tabs = row(p)
	for i in choices.size():
		fill(button(tabs,choices[i],game.options_page.bind(i),1 if page==i else 0,48,20))
	var fields = [
		["Master","Music","Effects","Scare","Ambient","Voices","Dog","MusicOn","EffectsOn","ScareOn","limiter"],
		["res","dynamic","texture","model","shadow","distance","lighting","aa","fog","vhs","grain","warp","shake","blur","reflection","particles","camres","camfps","brightness","contrast","fps","counter"],
		["mouse","touch","sensitivity","fov","invert","toggle","touchUI","button","alpha","stick"],
		["sub","text","mild","flashes","shake","blur","symbols","captions"]]
	var labels = [
		["Gesamt|Master","Musik|Music","Effekte|Effects","Jumpscares","Umgebung|Ambience","Stimmen|Voices","Hund|Dog","Musik aktiv|Enable music","Effekte aktiv|Enable effects","Schreckton aktiv|Enable scare sounds","Lautstärke begrenzen|Limit volume"],
		["3D-Auflösung|3D resolution","Dynamische Auflösung|Dynamic resolution","Texturen|Textures","Modelle|Models","Schatten|Shadows","Sichtweite|View distance","Licht|Lighting","MSAA","Nebel|Fog","VHS","Filmkorn|Grain","Verzerrung|Distortion","Kamerawackeln|Camera motion","Bewegungsunschärfe|Motion blur","Reflexionen|Reflections","Partikel|Particles","Kamerabreite|CCTV width","Kamera-FPS|CCTV fps","Helligkeit|Brightness","Kontrast|Contrast","FPS-Limit|FPS cap","FPS anzeigen|Show FPS"],
		["Maus|Mouse","Touch","Kamera|Camera","Sichtfeld|Field of view","Y invertieren|Invert Y","Sprint umschalten|Toggle sprint","Touch-Buttons|Touch buttons","Button-Größe|Button size","Deckkraft|Opacity","Joystick-Größe|Joystick size"],
		["Untertitel|Subtitles","Textgröße|Text size","Sanfte Jumpscares|Mild scares","Blitze reduzieren|Reduce flashes","Kamerawackeln|Camera motion","Bewegungsunschärfe|Motion blur","Hinweise mit Symbolen|Symbol cues","Geräusche als Text|Sound captions"]]
	if page==4:
		for i in 2:
			button(p,["Deutsch","English"][i],game.option.bind("en",bool(i)),1 if i==int(en) else 0)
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
		fill(text(line,split[mini(int(en),split.size()-1)],22))
		if id in Setting.SLIDERS or id in Setting.Sound.BUS:
			var bounds = Setting.SLIDERS.get(id,[0,100,1])
			var slider = HSlider.new()
			slider.min_value = bounds[0]
			slider.max_value = bounds[1]
			slider.step = bounds[2]
			slider.value = cfg[id]
			slider.custom_minimum_size = Vector2(382,44)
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
		var names = [t("Vorwärts","Forward"),t("Zurück","Back"),t("Links","Left"),t("Rechts","Right"),"Sprint",t("Interagieren","Use"),"Pause",t("Laden","Shop"),t("Wechseln","Cycle"),"CCTV",t("Hund","Dog")]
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

func checkout(view):
	var s = game.run.s
	var list = []
	for i in s.customer.items:
		list.append(Eco.PRODUCTS[i][int(en)])
	shade(.89,.36)
	var x = 43
	var y = (size.y-720.)*.5
	label(Vector2(x,y+36),t("KASSE","TILL")+"   %03d" % (s.visits+1),31,WHITE,BOLD)
	label(Vector2(x,y+94),"  ·  ".join(list),18,DIM)
	label(Vector2(x,y+126),game.euro(s.customer.total),28,MINT)
	var modes = [t("Direkt ansehen","Look closely"),"CCTV   /   02",s.profile.dog,t("Ansprechen","Talk"),t("Kassenuhr","Till clock")]
	for i in modes.size():
		var el = fixed(Vector2(x,y+192+i*61),Vector2(278,54),("✓  " if i in game.checks else "    ")+modes[i],game.inspect.bind(i),1 if i==view else 4,21)
		el.alignment = HORIZONTAL_ALIGNMENT_LEFT
	fixed(Vector2(x,y+503),Vector2(278,52),t("Prüfbuch","Field guide"),game.guide,0)
	fixed(Vector2(x,y+606),Vector2(278,58),t("Zurücktreten","Step away"),game.play,2)
	var w = size.x
	var at = w*.5-231
	var checkout_buttons = [t("Kassieren","Serve"),t("Abwehren","Repel")]
	for i in 2:
		fixed(Vector2(at+i*265,y+615),Vector2(249,67),checkout_buttons[i],game.resolve.bind(bool(i)),1 if not i else 3,24)
	var line = game.observe(view)
	if not line.is_empty():
		var box_width = minf(804,w-410)
		var pos = Vector2((w-box_width)*.5+72,y+496)
		var n = rect(self,pos,Vector2(box_width,98),Color("0c1416e8"),4)
		var l = text(n,"",22,WHITE)
		l.clip_text = true
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.position = Vector2(12,2)
		l.size = n.size-Vector2(24,4)
		l.text = line
	if view==1:
		label(Vector2(w-245,y+36),"●  CAM  02   /   REC",20,FIRE)
		fixed(Vector2(w-260,y+88),Vector2(219,50),t("Alle Kameras","All cameras"),game.cameras,0)
	if view==4:
		label(Vector2(w*.5-100,y+109),game.clock_text(),61,MINT,BOLD,320,1)
	counter()
