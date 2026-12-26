extends "res://ui/ui.gd"

const CHANNELS = [["Eingang","Entrance"],["Kasse","Till"],["Verkaufsfläche","Shop floor"],["Lager","Storage"],["Parkplatz","Car park"],["Rückansicht","Rear view"]]

func save_slots(new):
	var p = sheet(t("NEUES SPIEL","NEW GAME") if new else t("SPEICHERSTÄNDE","SAVE SLOTS"),game.home,916)
	for i in range(1,4):
		var s = game.files.read(i)
		var b = button(p,"",game.select_slot.bind(i,new),0,133)
		var empty = s.is_empty()
		b.disabled = empty and not new
		var active = not empty and s.status in ["active","endless","clinic"]
		var col = FIRE if active else DIM
		rect(b,Vector2(0,0),Vector2(4,133),col if not empty else LINE)
		line_label(b,Vector2(4,0),Vector2(96,133),"0"+str(i),42,col if not empty else LINE,BOLD,1)
		rect(b,Vector2(99,20),Vector2(1,92),Color("ffffff19"))
		if empty:
			line_label(b,Vector2(128,0),Vector2(550,133),t("Freier Platz","Empty slot"),23,DIM)
		else:
			var title = s.profile.name+"  &  "+game.Run.DOG_NAME
			glyph(b,"paw",Vector2(127,26),26,col)
			line_label(b,Vector2(166,16),Vector2(415,46),title,25,WHITE)
			var info = t("Schicht ","Shift ")+str(s.shift) if active else t("Abgeschlossen","Finished")
			line_label(b,Vector2(128,66),Vector2(420,45),info+"     /     "+game.duration(s.time),20,DIM)
			line_label(b,Vector2(585,14),Vector2(193,47),game.euro(s.cash),27,WHITE,BOLD,2)
			for k in 3:
				glyph(b,"heart",Vector2(695+k*29,75),23,Color("ff4441") if k<s.lives else LINE)
		if not b.disabled: glyph(b,"right",Vector2(797,53),26,DIM)
	para(p,t("Spielstände werden automatisch auf diesem Gerät gespeichert.","Progress is saved automatically on this device."),19)

func report(p,s):
	var data = [
		[t("Spielzeit","Time played"),game.duration(s.time)],[t("Guthaben","Balance"),game.euro(s.cash)],
		[t("Leben","Lives"),s.lives],[t("Höchststand","Peak balance"),game.euro(s.best)],
		[t("Bediente Kunden","Customers served"),s.served],[t("Verkaufsumsatz","Sales"),game.euro(s.sales)],
		[t("Erkannte Anomalien","Anomalies shot"),s.caught],[t("Alle Einnahmen","Income"),game.euro(s.earned)],
		[t("Übersehen","Missed"),s.missed],[t("Ausgaben","Expenses"),game.euro(s.spent)],
		[t("Fehlentscheidungen","Mistakes"),s.mistakes],[t("Volle Schichten","Shifts completed"),s.shifts]]
	var head = row(p,20)
	var title = fill(text(head,s.profile.name+"  &  "+game.Run.DOG_NAME,23,WHITE))
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	text(head,t("SCHICHT ","SHIFT ")+str(s.shift),21,FIRE,BOLD)
	var columns = row(p,32)
	var sets = [fill(stack(columns,0)),fill(stack(columns,0))]
	for i in data.size():
		var pair = data[i]
		var parent = sets[i%2]
		var sep = ColorRect.new()
		sep.custom_minimum_size.y = 1.
		sep.color = LINE
		parent.add_child(sep)
		var line = row(parent)
		line.custom_minimum_size.y = 49
		var key = fill(text(line,pair[0],19,DIM))
		key.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var value = text(line,str(pair[1]),20,MINT if i==1 else WHITE)
		value.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func pause_screen():
	var p = sheet(t("PAUSE","PAUSED"),game.play,990)
	var line = row(p)
	for action in [["play",t("Weiter","Resume"),game.play],["settings",t("Optionen","Settings"),game.preferences],["mail",t("Post","Mail"),game.inbox]]:
		var resume = action[0]=="play"
		var b = fill(button(line,action[1],action[2],1 if resume else 0,58,22))
		glyph(b,action[0],Vector2(20,16),25,INK if resume else FIRE)
	report(p,game.run.s)
	button(p,t("Speichern und zum Titel","Save and return to title"),game.quit_to_menu,2,52,20)

func stats():
	var s = game.run.s
	var p = sheet(t("DURCHLAUF BEENDET","RUN OVER") if s.lives<=0 else t("LADEN VERLASSEN","LEFT THE SHOP"),game.home,990)
	report(p,s)
	button(p,t("Hauptmenü","Title screen"),game.home,1,60)

func companion():
	var s = game.run.s
	var p = sheet(s.profile.dog.to_upper(),game.play,514,true)
	para(p,t("Ein vertrautes Gesicht in einer langen Nacht.","A familiar face on a long night."),21)
	button(p,t("Streicheln","Pet"),game.dog_action.bind("pet"),1)
	button(p,t("Füttern   ·   12 €","Feed   ·   €12") if not s.food else t("Satt","Fed"),game.dog_action.bind("eat")).disabled = bool(s.food)
	button(p,t("Wasser geben","Give water") if not s.water else t("Frisches Wasser","Water is fresh"),game.dog_action.bind("drink")).disabled = bool(s.water)
	button(p,t("Zum Bett","Go to bed") if s.follow else t("Folge mir","Follow me"),game.dog_action.bind("follow"))
	button(p,t("Sitz","Sit"),game.dog_action.bind("sit"))
	button(p,t("Platz","Lie down"),game.dog_action.bind("lie"))
	button(p,t("Gib Laut","Speak"),game.dog_action.bind("bark"))

var night_button

func camera_screen(index,count):
	var w = size.x
	var h = size.y
	var name_tag = t(CHANNELS[index][0],CHANNELS[index][1])
	glyph(self,"frame",Vector2(27,25),size-Vector2(54,50),Color("e6fde7bb"))
	rect(self,Vector2(50,39),Vector2(438,58),Color("081111dc"),4)
	rect(self,Vector2(69,62),Vector2(12,12),Color("ff513a"),7)
	line_label(self,Vector2(95,39),Vector2(120,58),"CAM  0"+str(index+1),24,WHITE,BOLD)
	line_label(self,Vector2(209,39),Vector2(266,58),name_tag.to_upper(),21,MINT)
	var night = game.feed.night
	var caption = t("Nachtsicht","Night vision")+("  ·  "+t("AN","ON") if night else "  ·  "+t("AUS","OFF"))
	caption = "["+game.key("night_vision")+"]   "+caption
	night_button = fixed(Vector2(w-539,37),Vector2(302,59),"      "+caption,game.toggle_night,1 if night else 2,19)
	glyph(night_button,"eye",Vector2(15,17),25,INK if night else MINT)
	var close = fixed(Vector2(w-222,37),Vector2(171,59),"    "+t("Schließen","Close"),game.leave_cameras,2,19)
	glyph(close,"close",Vector2(13,18),22,WHITE)
	for i in count:
		var span = minf(178,(w-90.)/count)
		var at = Vector2((w-count*span)*.5+i*span,h-102)
		var b = fixed(at,Vector2(span-7,71),"",game.switch_camera.bind(i),1 if i==index else 2)
		line_label(b,Vector2(0,3),Vector2(span-7,25),"0"+str(i+1),15,INK if i==index else MINT, BOLD,1)
		line_label(b,Vector2(0,25),Vector2(span-7,39),t(CHANNELS[i][0],CHANNELS[i][1]),18,INK if i==index else WHITE,TEXT,1)

var skip_button

func story_card(title,body):
	rect(self,Vector2.ZERO,Vector2(size.x,36),INK)
	stock(Vector2(0,size.y-169),Vector2(size.x,169))
	rect(self,Vector2(0,size.y-143),Vector2(6,84),FIRE)
	label(Vector2(64,size.y-154),title,21,FIRE,BOLD)
	var p = para(self,body,22,WHITE)
	p.position = Vector2(64,size.y-115)
	p.size = Vector2(size.x-304,104)
	p.modulate.a = .15
	p.create_tween().tween_property(p,"modulate:a",1.,.26)
	line_label(self,Vector2(size.x-246,size.y-105),Vector2(214,39),t("Klicken zum Weiterlesen","Click to continue"),15,DIM,TEXT,1)
	skip_button = fixed(Vector2(size.x-218,size.y-64),Vector2(158,41),t("Überspringen","Skip"),game.finish_story,2,17)

func inbox():
	var p = sheet(t("POST","MAIL"),game.pause,790)
	for i in range(game.run.s.story,-1,-1):
		var message_head = row(p)
		text(message_head,"# %02d" % (i+1),20,FIRE,BOLD)
		var message_body = game.letter(i).split("    /    ",true,1)
		text(message_head,message_body[0],18,DIM)
		para(p,message_body[1],22,WHITE if i==game.run.s.story else DIM)
		var sep = ColorRect.new()
		sep.color = LINE
		sep.custom_minimum_size.y = 1.
		p.add_child(sep)

func paper():
	var words = game.trail.page
	var pos = size*.5-Vector2(307,309)
	rect(self,Vector2.ZERO,size,Color("0b1014ac"))
	var paper_bg = rect(self,pos,Vector2(614,618),Color("e9d8af"),1)
	var ink = Color("302b22")
	var red = Color("882f20")
	rect(paper_bg,Vector2(37,34),Vector2(540,74),red)
	var title = text(paper_bg,words[0],36,WHITE,BOLD)
	title.position = Vector2(59,42)
	for i in range(1,6):
		var row_y = [0,126,207,262,345,421][i]
		var line = para(paper_bg,words[i],21,red if i in [2,3] else ink)
		line.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
		line.position = Vector2(43,row_y)
		line.size = Vector2(529,76)
	var sig = text(paper_bg,"—  "+words[6],24,ink)
	sig.position = Vector2(46,512)
	sig.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
	fixed(pos+Vector2(312,527),Vector2(257,59),t("Zurück","Back"),game.close_note,0)
