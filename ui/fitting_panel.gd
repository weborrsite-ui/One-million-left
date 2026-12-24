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
var tabs = []
var colors = {}
var breeds = []
var cut_label
var panels = []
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
	ui.stock(Vector2.ZERO,Vector2(W,ui.size.y))
	ui.rect(ui,Vector2(W-1,0),Vector2(1,ui.size.y),Color("94a19270"))
	ui.rect(ui,Vector2(0,y+77),Vector2(5,46),ui.FIRE)
	var back = ui.fixed(Vector2(X-8,y+12),Vector2(122,46),"    "+ui.t("Zurück","Back"),game.home,4,19)
	ui.glyph(back,"back",Vector2(6,13),20)
	ui.glyph(ui,"barcode",Vector2(W-X-72,y+29),Vector2(72,17),Color("7d8886"))
	ui.line_label(ui,Vector2(W-X-208,y+12),Vector2(123,48),ui.t("PLATZ 0","SLOT 0")+str(profile.slot),15,ui.DIM,ui.TEXT,2)
	var title = ui.label(Vector2(X,y+54),ui.t("DEIN TEAM","YOUR TEAM"),54,ui.WHITE,ui.BOLD)
	title.material = ui.press_font
	random_button = ui.fixed(Vector2(W-X-128,y+77),Vector2(128,49),"     "+ui.t("Zufall","Shuffle"),game.random_style,2,18)
	ui.glyph(random_button,"dice",Vector2(12,13),23,ui.FIRE)
	for i in 2:
		var b = ui.fixed(Vector2(X+i*INNER*.5,y+151),Vector2(INNER*.5,58),"    "+[ui.t("Spieler","Player"),ui.t("Hund","Dog")][i],select_tab.bind(i),4,22)
		var icon = ui.glyph(b,["person","paw"][i],Vector2(39,16),25)
		var bar = ui.rect(b,Vector2(0,55),Vector2(INNER*.5,3),ui.FIRE)
		tabs.append([b,icon,bar])
		var panel = ui.put(ui,Control.new(),Vector2(X,y+225),Vector2(INNER,380))
		panel.mouse_filter = MOUSE_FILTER_IGNORE
		panels.append(panel)
		name_field(panel,i)
	swatch(panels[0],79,"skin",ui.t("Hautfarbe","Skin tone"),Person.SKIN)
	cycle(panels[0],151)
	swatch(panels[0],224,"hair",ui.t("Haarfarbe","Hair"),Person.HAIR)
	swatch(panels[0],296,"jacket",ui.t("Jacke","Jacket"),Clerk.JACKETS)
	breed_panel(panels[1])
	ui.rect(ui,Vector2(X,y+597),Vector2(INNER,1),ui.LINE)
	take_button = ui.fixed(Vector2(X,y+619),Vector2(INNER,67),ui.t("Schlüssel annehmen","Take the keys"),game.begin,1,23)
	ui.glyph(take_button,"key",Vector2(21,19),28,ui.INK)
	ui.glyph(take_button,"next",Vector2(INNER-49,21),25,ui.INK)
	preview_controls()
	sync()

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

func breed_panel(panel):
	ui.line_label(panel,Vector2(0,70),Vector2(INNER,42),ui.t("Hunderasse","Breed"),19,ui.DIM)
	for i in 3:
		var title = ["Golden Retriever",ui.t("Deutscher Schäferhund","German Shepherd"),"Beagle"][i]
		var b = ui.button(panel,"",game.customize.bind("breed",i),0,52)
		b.position.y = 113+i*59
		b.size = Vector2(INNER,52)
		var mark = ui.glyph(b,"check",Vector2(INNER-43,14),23,ui.FIRE)
		ui.line_label(b,Vector2(19,0),Vector2(INNER-70,52),title,21)
		breeds.append([b,mark])
	swatch(panel,296,"collar",ui.t("Halsband","Collar"),Clerk.COLLARS)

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

func select_tab(index):
	room.tab=index
	sync()

func update_label():
	var fallback = "Milo" if room.tab else "Alex"
	var value = (profile.dog if room.tab else profile.name).strip_edges()
	subject.text = value if not value.is_empty() else fallback

func sync():
	update_label()
	zoom_in.visible = not room.zoom
	zoom_out.visible = room.zoom
	for i in 2:
		var on = room.tab==i
		panels[i].visible = on
		var b = tabs[i][0]
		b.add_theme_stylebox_override("normal",ui.flat(Color("352624") if on else ui.INK,3))
		b.add_theme_color_override("font_color",ui.WHITE if on else ui.DIM)
		tabs[i][1].modulate = ui.FIRE if on else ui.DIM
		tabs[i][2].visible = on
	for key in colors:
		for i in colors[key].size():
			var selected = profile[key]==i
			var entry = colors[key][i]
			var edge = ui.flat(Color("0b1215"),5,ui.WHITE if selected else Color.TRANSPARENT)
			edge.set_border_width_all(2)
			entry[0].add_theme_stylebox_override("normal",edge)
			entry[0].add_theme_stylebox_override("hover",ui.flat(ui.INK,5,ui.FIRE if not selected else ui.WHITE))
			entry[1].visible = selected
	cut_label.text = Clerk.CUTS[profile.cut][int(ui.en)]
	for i in breeds.size():
		var on = profile.breed==i
		breeds[i][0].add_theme_stylebox_override("normal",ui.flat(Color("362621") if on else ui.INK,4,ui.FIRE if on else ui.LINE))
		breeds[i][1].visible = on
