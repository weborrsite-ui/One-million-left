extends Control

const Clerk = preload("res://world/clerk.gd")
const Person = Clerk.Person
const W = 506
const X = 40
const INNER = W-2*X
var ui
var game
var room
var profile
var y = 0.
var names = []
var back_button
var colors = {}
var breeds = []
var cut_label

var zoom
var zoom_in
var zoom_out
var subject
var random_button
var take_button
var prev
var next
var spin_left
var spin_right

func build(hud,edit):
	ui = hud
	game = ui.game
	room = game.fitting
	profile = edit
	y = (ui.size.y-720.)*.5
	if room.tab:
		parking()
		sync()
		return
	ui.stock(Vector2.ZERO,Vector2(W,ui.size.y))
	ui.rect(ui,Vector2(W-1,0),Vector2(1,ui.size.y),Color("94a19270"))
	ui.rect(ui,Vector2(0,y+77),Vector2(5,46),ui.FIRE)
	var back = ui.fixed(Vector2(X-8,y+12),Vector2(122,46),"    "+ui.t("Zurück","Back"),game.home,4,19)
	ui.glyph(back,"back",Vector2(6,13),20)
	ui.glyph(ui,"barcode",Vector2(W-X-72,y+29),Vector2(72,17),Color("7d8886"))
	ui.line_label(ui,Vector2(W-X-208,y+12),Vector2(123,48),ui.t("PLATZ 0","SLOT 0")+str(profile.slot),15,ui.DIM,ui.TEXT,2)
	ui.glyph(ui,"person",Vector2(X,y+91),27,ui.FIRE)
	ui.line_label(ui,Vector2(X+40,y+76),Vector2(184,54),"01   /   02",19,ui.DIM)
	random_button = ui.fixed(Vector2(W-X-143,y+77),Vector2(143,49),"     "+ui.t("Zufall","Shuffle"),game.random_style,2,18)
	ui.glyph(random_button,"dice",Vector2(12,13),23,ui.FIRE)
	ui.rect(ui,Vector2(X,y+149),Vector2(INNER,2),ui.LINE)
	ui.rect(ui,Vector2(X,y+149),Vector2(INNER*.5,2),ui.FIRE)
	var panel = ui.put(ui,Control.new(),Vector2(X,y+169),Vector2(INNER,410))
	panel.mouse_filter = MOUSE_FILTER_IGNORE
	name_field(panel,0)
	swatch(panel,94,"skin",ui.t("Hautfarbe","Skin tone"),Person.SKIN)
	cycle(panel,177)
	swatch(panel,260,"hair",ui.t("Haarfarbe","Hair"),Person.HAIR)
	swatch(panel,343,"jacket",ui.t("Jacke","Jacket"),Clerk.JACKETS)
	ui.rect(ui,Vector2(X,y+597),Vector2(INNER,1),ui.LINE)
	take_button = ui.fixed(Vector2(X,y+619),Vector2(INNER,67),ui.t("Weiter","Next"),game.choose_pet,1,23)
	ui.glyph(take_button,"next",Vector2(INNER-49,21),25,ui.INK)
	preview_controls()
	sync()

func parking():
	var w = ui.size.x
	var h = ui.size.y
	ui.stock(Vector2.ZERO,Vector2(w,85))
	back_button = ui.fixed(Vector2(30,18),Vector2(135,49),"    "+ui.t("Zurück","Back"),game.choose_actor,4,19)
	ui.glyph(back_button,"back",Vector2(6,14),20)
	ui.line_label(ui,Vector2(w-174,16),Vector2(135,54),"02   /   02",19,ui.DIM,ui.TEXT,2)
	ui.line_label(ui,Vector2(180,10),Vector2(w-360,65),ui.t("Wähle deinen Hund","Choose your dog"),29,ui.WHITE,ui.BOLD,1)
	ui.rect(ui,Vector2(0,84),Vector2(w,2),ui.FIRE)
	var span = minf(343.,h*.485)
	for i in 3:
		var title = ["Golden Retriever",ui.t("Deutscher Schäferhund","German Shepherd"),"Beagle"][i]
		var x = room.screen_at(i,game.stage,ui.size).x
		var b = ui.fixed(Vector2(x-span*.5,h*.748),Vector2(span,54),"",game.pick_pet.bind(i),2)
		ui.line_label(b,Vector2(26,0),Vector2(span-52,54),title,19,ui.WHITE,ui.TEXT,1)
		var mark = ui.glyph(b,"check",Vector2(span-33,16),22,ui.FIRE)
		breeds.append([b,mark])
	ui.stock(Vector2(0,h-106),Vector2(w,106))
	for i in 2:
		var panel = ui.put(ui,Control.new(),Vector2(34+i*449,h-88),Vector2(INNER,76))
		panel.mouse_filter = MOUSE_FILTER_IGNORE
		if i: swatch(panel,8,"collar",ui.t("Halsband","Collar"),Clerk.COLLARS)
		else: name_field(panel,1)
	take_button = ui.fixed(Vector2(w-337,h-85),Vector2(306,63),ui.t("Schlüssel annehmen","Take the keys"),game.begin,1,21)
	ui.glyph(take_button,"key",Vector2(16,19),24,ui.INK)

func name_field(panel,index):
	var label_text = ui.t("Dein Name","Your name") if index==0 else ui.t("Hundename","Dog name")
	field_label(panel,8,label_text)
	var l = LineEdit.new()
	l.max_length = 16
	l.placeholder_text = ["Alex","Milo"][index]
	var key = ["name","dog"][index]
	l.text = profile[key]
	l.select_all_on_focus = true
	l.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_DEFAULT
	l.add_theme_font_override("font",ui.TEXT)
	l.add_theme_font_size_override("font_size",roundi(22*ui.f))
	l.add_theme_color_override("font_color",ui.WHITE)
	l.add_theme_color_override("caret_color",ui.FIRE)
	l.add_theme_color_override("selection_color",Color("a3422e"))
	for state in ["normal","focus"]:
		var panel_style = ui.flat(ui.INK,4,ui.LINE if state=="normal" else ui.FIRE)
		panel_style.content_margin_left = 15
		panel_style.content_margin_right = 43
		l.add_theme_stylebox_override(state,panel_style)
	ui.put(panel,l,Vector2(133,8),Vector2(INNER-133,54))
	ui.glyph(l,"edit",Vector2(INNER-171,16),21,ui.DIM)
	l.text_changed.connect(func(value):
		profile[key] = value
		update_label())
	l.text_submitted.connect(func(_value): l.release_focus())
	names.append(l)

func field_label(panel,h,title):
	ui.line_label(panel,Vector2(0,h),Vector2(131,54),title,19,ui.DIM)

func swatch(panel,h,key,title,palette):
	field_label(panel,h,title)
	var buttons = []
	for i in palette.size():
		var b = ui.button(panel,"",game.customize.bind(key,i),4,52)
		b.position = Vector2(130+i*50,h)
		b.size = Vector2(49,54)
		var col = Color(palette[i])
		var chip = ui.rect(b,Vector2(5,6),Vector2(39,42),col,3,Color("ffffff2b"))
		ui.rect(chip,Vector2(1,36),Vector2(37,5),Color("10111826"))
		var tick = ui.glyph(b,"check",Vector2(13,15),23,ui.INK if col.get_luminance()>.47 else ui.WHITE)
		buttons.append([b,tick])
	colors[key]=buttons

func cycle(panel,h):
	field_label(panel,h,ui.t("Frisur","Hairstyle"))
	var line = ui.rect(panel,Vector2(133,h),Vector2(INNER-133,54),ui.INK,4,ui.LINE)
	prev = arrow(line,0,-1)
	next = arrow(line,INNER-187,1)
	cut_label = ui.line_label(line,Vector2(54,0),Vector2(INNER-241,54),"",19,ui.WHITE,ui.TEXT,1)

func arrow(parent,x,step):
	var b = ui.button(parent,"",func(): game.customize("cut",posmod(profile.cut+step,Clerk.CUTS.size())),2,54)
	b.position.x = x
	b.size=Vector2(54,54)
	ui.glyph(b,"left" if step<0 else "right",Vector2(16,16),22)
	return b

func preview_controls():
	var w = ui.size.x
	var h = ui.size.y
	var mid = (w+W)*.5
	ui.glyph(ui,"frame",Vector2(W+28,28),Vector2(w-W-56,h-56),Color("d4ddd180"))
	zoom = ui.fixed(Vector2(w-113,49),Vector2(62,59),"",toggle_zoom,2)
	zoom_in = ui.glyph(zoom,"zoom",Vector2(17,15),29)
	zoom_out = ui.glyph(zoom,"out",Vector2(17,15),29)
	ui.rect(ui,Vector2(mid-173,h-87),Vector2(346,60),Color("0a1116f3"),5,ui.LINE)
	spin_left = ui.icon_btn(Vector2(mid-172,h-86),Vector2(58,58),"left",game.spin.bind(.59))
	spin_right = ui.icon_btn(Vector2(mid+114,h-86),Vector2(58,58),"right",game.spin.bind(-.59))
	ui.glyph(ui,"rotate",Vector2(mid-99,h-70),26,ui.FIRE)
	subject = ui.line_label(ui,Vector2(mid-71,h-87),Vector2(170,60),"",20,ui.WHITE,ui.TEXT,1)

func draggable(pos):
	return pos.x>W and pos.y<ui.size.y-94 and not zoom.get_global_rect().has_point(pos)

func toggle_zoom():
	room.zoom = not room.zoom
	sync()

func update_label():
	if room.tab: return
	var fallback = "Milo" if room.tab else "Alex"
	var value = (profile.dog if room.tab else profile.name).strip_edges()
	subject.text = value if not value.is_empty() else fallback

func sync():
	update_label()
	if room.tab:
		take_button.disabled = room.chosen<0
	else:
		zoom_in.visible = not room.zoom
		zoom_out.visible = room.zoom
		var cut = Clerk.CUTS[profile.cut]
		cut_label.text = ui.t(cut[0],cut[1])
	for key in colors:
		for i in colors[key].size():
			var selected = profile[key]==i
			var entry = colors[key][i]
			var edge = ui.flat(Color("0b1215"),5,ui.WHITE if selected else Color.TRANSPARENT)
			edge.set_border_width_all(2)
			entry[0].add_theme_stylebox_override("normal",edge)
			entry[0].add_theme_stylebox_override("hover",ui.flat(ui.INK,5,ui.FIRE if not selected else ui.WHITE))
			entry[1].visible = selected
	for i in breeds.size():
		var on = room.chosen==i
		breeds[i][0].add_theme_stylebox_override("normal",ui.flat(Color("362621") if on else ui.INK,4,ui.FIRE if on else ui.LINE))
		breeds[i][1].visible = on
