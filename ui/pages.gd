extends "res://ui/ui.gd"

const CHANNELS = [["Eingang","Entrance"],["Kasse","Till"],["Verkaufsfläche","Shop floor"],["Lager","Storage"],["Parkplatz","Car park"],["Rückansicht","Rear view"]]

func save_slots(new):
	var p = sheet(t("NEUES SPIEL","NEW GAME") if new else t("SPEICHERSTÄNDE","SAVE SLOTS"),game.home,747)
	for i in range(1,4):
		var s = game.files.read(i)
		var title = "0"+str(i)+"     /     "
		if s.is_empty():
			title += t("Frei","Empty")
		else:
			title += s.profile.name+"   +   "+s.profile.dog+"      ·      "+game.euro(s.cash)+"      ·      "+t("Schicht ","Shift ")+str(s.shift)
		var b = button(p,title,game.select_slot.bind(i,new),0,87)
		b.disabled = s.is_empty() and not new
		if not s.is_empty():
			text(p,game.duration(s.time)+"   /   "+("♥ ".repeat(s.lives) if s.lives>0 else t("Durchlauf beendet","Run over")),18,DIM)
	para(p,t("Automatisch gespeichert auf diesem Gerät.","Saved automatically on this device."))

func report(p,s):
	var data = [
		[t("Spielzeit","Time played"),game.duration(s.time)],[t("Leben","Lives"),s.lives],
		[t("Bediente Kunden","Customers served"),s.served],[t("Erkannte Anomalien","Anomalies shot"),s.caught],
		[t("Übersehen","Missed"),s.missed],[t("Fehlentscheidungen","Mistakes"),s.mistakes],
		[t("Verkaufsumsatz","Sales"),game.euro(s.sales)],[t("Alle Einnahmen","Income"),game.euro(s.earned)],
		[t("Ausgaben","Expenses"),game.euro(s.spent)],[t("Höchststand","Peak balance"),game.euro(s.best)],
		[t("Guthaben","Balance"),game.euro(s.cash)],
		[t("Erfolgreiche Schichten","Shifts completed"),s.shifts]]
	for pair in data:
		var line = row(p)
		fill(text(line,pair[0],21,DIM))
		text(line,str(pair[1]),21,WHITE)

func pause_screen():
	var p = sheet(t("PAUSE","PAUSED"),game.play,764)
	var line = row(p)
	fill(button(line,t("Weiter","Resume"),game.play,1))
	fill(button(line,t("Optionen","Settings"),game.preferences))
	fill(button(line,t("Post","Mail"),game.inbox))
	button(p,t("Speichern und zum Titel","Save and return to title"),game.quit_to_menu,2)
	report(p,game.run.s)

func stats():
	var s = game.run.s
	var p = sheet(t("DURCHLAUF BEENDET","RUN OVER") if s.lives<=0 else t("LADEN VERLASSEN","LEFT THE SHOP"),game.home,740)
	button(p,t("Hauptmenü","Title screen"),game.home,1)
	report(p,s)

func companion():
	var s = game.run.s
	var p = sheet(s.profile.dog.to_upper(),game.play,458,true)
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
	var name_tag = CHANNELS[index][int(en)]
	label(Vector2(51,42),"●  REC     /     CAM  0"+str(index+1)+"     "+name_tag.to_upper(),25,WHITE)
	var night = game.feed.night
	var caption = t("Nachtsicht","Night vision")+("  ·  "+t("AN","ON") if night else "  ·  "+t("AUS","OFF"))
	if not cfg.touchUI: caption = "["+game.key("night_vision")+"]   "+caption
	night_button = fixed(Vector2(w-506,37),Vector2(268,59),caption,game.toggle_night,1 if night else 0,20)
	fixed(Vector2(w-222,37),Vector2(171,59),t("Schließen","Close"),game.leave_cameras)
	for i in count:
		var span = minf(165,(w-90.)/count)
		fixed(Vector2((w-count*span)*.5+i*span,h-91),Vector2(span-7,57),CHANNELS[i][int(en)],game.switch_camera.bind(i),1 if i==index else 0,19)

func story_card(title,body):
	rect(self,Vector2.ZERO,Vector2(size.x,58),INK)
	rect(self,Vector2(0,size.y-169),Vector2(size.x,169),Color("080f10f1"))
	label(Vector2(64,size.y-154),title,21,FIRE,BOLD)
	var p = para(self,body,24,WHITE)
	p.position = Vector2(64,size.y-111)
	p.size = Vector2(size.x-371,104)
	fixed(Vector2(size.x-258,size.y-116),Vector2(203,59),t("Überspringen","Skip"),game.finish_story,0,20)

func inbox():
	var p = sheet(t("POST","MAIL"),game.pause,790)
	for i in range(game.run.s.story,-1,-1):
		para(p,game.letter(i),22,WHITE if i==game.run.s.story else DIM)

func paper():
	var words = game.trail.EN if en else game.trail.DE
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
