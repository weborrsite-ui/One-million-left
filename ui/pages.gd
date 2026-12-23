extends "res://ui/ui.gd"

const LEVELS = [["Bruchbude","Wreck"],["Kleiner Laden","Corner shop"],["Minimarkt","Minimart"],["Supermarkt","Supermarket"],["Premium-Supermarkt","Premium supermarket"]]
const CHANNELS = [["Eingang","Entrance"],["Kasse","Till"],["Verkaufsfläche","Shop floor"],["Lager","Storage"],["Parkplatz","Car park"],["Anbau","Extension"],["Büro","Office"]]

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
		[t("Bediente Kunden","Customers served"),s.served],[t("Erkannte Anomalien","Anomalies repelled"),s.caught],
		[t("Übersehen","Missed"),s.missed],[t("Fehlentscheidungen","Mistakes"),s.mistakes],
		[t("Verkaufsumsatz","Sales"),game.euro(s.sales)],[t("Alle Einnahmen","Income"),game.euro(s.earned)],
		[t("Ausgaben","Expenses"),game.euro(s.spent)],[t("Höchststand","Peak balance"),game.euro(s.best)],
		[t("Guthaben","Balance"),game.euro(s.cash)],[t("Umbauten","Renovations"),str(s.bought.size())+" / 21"],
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
	fill(button(line,t("Prüfbuch","Field guide"),game.guide))
	button(p,t("Speichern und zum Titel","Save and return to title"),game.quit_to_menu,2)
	report(p,game.run.s)

func stats():
	var s = game.run.s
	var p = sheet(t("DURCHLAUF BEENDET","RUN OVER") if s.lives<=0 else t("LADEN VERLASSEN","LEFT THE SHOP"),game.home,740)
	button(p,t("Hauptmenü","Title screen"),game.home,1)
	report(p,s)

func ledger(tab):
	var s = game.run.s
	var p = sheet(t("NACHTMARKT   /   ","NIGHT MARKET   /   ")+game.euro(s.cash),game.play,880)
	var line = row(p)
	var tabs = [t("Betrieb","Operations"),t("Umbau","Upgrades"),t("Finanzen","Finances"),t("Post","Mail")]
	for i in 4:
		fill(button(line,tabs[i],game.management.bind(i),1 if tab==i else 0))
	var level = game.run.level()
	text(p,t("STUFE ","LEVEL ")+str(level)+"   /   "+LEVELS[level-1][int(en)].to_upper(),24,MINT,BOLD)
	match tab:
		0:
			para(p,t("Vorrat für %d Einkäufe. Pro Verkauf wird eine Einheit verbraucht. Fehlende Ware lässt sich auf Rechnung bestellen.","Stock for %d sales. Each sale uses one unit. You can order on credit.") % s.stock)
			button(p,t("Waren auffüllen","Restock")+"   ·   "+game.euro((Eco.capacity(s.bought)-s.stock)*Eco.UNIT),game.restock).disabled = s.stock==Eco.capacity(s.bought)
			if s.event==6: para(p,t("Verspätete Lieferung. In Kürze wieder verfügbar.","Delivery delayed. Available again soon."),20,FIRE)
			button(p,t("Boden reinigen","Clean floor")+"   ·   "+str(s.dirt)+"/8",game.clean).disabled = s.dirt==0
			para(p,t("Ab 6 Flecken sinkt der Verkaufspreis um 18 %.","At six stains, sale prices drop by 18%."),18)
			if "decor" in s.bought: button(p,t("Pflanze umstellen","Move plant"),game.redecorate)
			button(p,t("Kameras","Cameras"),game.cameras)
			button(p,t("Prüfbuch öffnen","Open field guide"),game.guide)
		1:
			para(p,t("Mehr Ausstattung erhöht Kundenfrequenz und Einnahmen. Jede Anschaffung verändert den Laden.","Renovations increase traffic and income. Each purchase changes the shop."),19)
			for id in Eco.UPGRADE:
				var entry = Eco.UPGRADE[id]
				var owned = id in s.bought
				var r = row(p)
				fill(text(r,entry[int(en)+1],21))
				var b = button(r,t("Eingebaut","Installed") if owned else game.euro(entry[0]),game.buy.bind(id),0 if owned else 1,47,20)
				b.custom_minimum_size.x = 205
				b.disabled = owned or entry[0]>s.cash
		2: report(p,s)
		3:
			text(p,t("Tierklinik   /   ","Animal hospital   /   ")+s.profile.dog,25)
			for i in range(mini(6,s.story+1)):
				para(p,game.letter(s.story-i))
			para(p,t("Mama   /   Denk an die alte Aufnahme im Büro. Ich hatte die Kamera am ersten Tag auf dem Parkplatz liegen lassen.","Mum   /   Look at the old photo in the office. I left the camera in the car park on our first day."),21,WHITE)

func field_guide():
	var p = sheet(t("PRÜFBUCH","FIELD GUIDE"),game.back_guide,890)
	para(p,t("Ein Mensch zeigt kein Zeichen. Eine Anomalie zeigt genau eines. Prüfe alle fünf Wege, bevor du kassierst. Niemand geht wegen der Wartezeit.","Humans show no tell. Anomalies show exactly one. Check all five before serving. Nobody leaves because you take your time."),23,WHITE)
	var advice = [
		t("01   Direkt  /  Achte auf geknickten Kopf, gedehnte Glieder, verformte Augen oder sprunghafte Ortswechsel.","01   Direct  /  Look for a twisted neck, stretched limbs, deformed eyes or sideways jumps."),
		t("02   CAM 02  /  Vergleiche mit der Person an der Kasse. Fehlen Kopf oder Körper? Ist die Gestalt verdreht oder verformt?","02   CAM 02  /  Compare with the person at the till. Is the head or body missing, twisted or distorted?"),
		t("03   Hund  /  Nur die wiederkehrenden Warnmuster zählen. Schlafen, Krankheit oder ein einzelnes normales Bellen zählen nie.","03   Dog  /  Only repeated warning patterns count. Sleep, illness and an ordinary bark never count."),
		t("04   Stimme  /  Nur unmögliche Aussagen zählen. Ungeduld, Müdigkeit und Angst sind menschlich.","04   Voice  /  Listen for impossible statements. Impatience, fatigue and nerves are human."),
		t("05   Kassenuhr  /  00:00 bis 23:59 sind gültig. Alles andere ist ein Zeichen.","05   Till clock  /  00:00 to 23:59 is valid. Anything else is a tell.")]
	for line in advice: para(p,line,21)
	para(p,t("Ohne Zeichen kassieren. Bei einem Zeichen den Impuls auslösen. Eine falsche Abwehr kostet 3.200 €. Eine übersehene Anomalie kostet ein Leben. Bei null endet dein Lauf.","Serve if clear. Repel if one tell appears. A false alarm costs €3,200. Missing an anomaly costs one life. Zero ends the run."),21,FIRE)
	para(p,t("Hintergrundgeräusche, Regen und Stromausfälle sind unabhängig von der Kundschaft. Wiederhole eine Prüfung beliebig oft.","Background noises, rain and power cuts happen independently. Repeat any check as often as needed."),20)
	button(p,t("Verstanden","Got it"),game.back_guide,1)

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

func camera_screen(index,count):
	var w = size.x
	var h = size.y
	var name_tag = CHANNELS[index][int(en)]
	label(Vector2(51,42),"●  REC     /     CAM  0"+str(index+1)+"     "+name_tag.to_upper(),25,WHITE)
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

func manual():
	var p = sheet(t("ERSTE SCHICHT","FIRST SHIFT"),game.play,830)
	para(p,t("Rette %s. Für die Behandlung brauchst du 1.000.000 € verfügbares Guthaben.","Save %s. The treatment requires €1,000,000 in available funds.") % game.run.s.profile.dog,24,WHITE)
	para(p,t("Warte an der Kasse, bis der erste Kunde mit seinem Einkauf vor dir steht. Wähle Prüfen. Kontrolliere Person, Kamera, Hund, Aussage und Uhr.","Wait at the register for the first customer to finish shopping. Choose Inspect. Check their body, camera image, dog, speech and clock."))
	para(p,t("Genau ein unmögliches Zeichen? Abwehren. Kein Zeichen? Kassieren. Du hast drei Leben und unbegrenzt Zeit.","Exactly one impossible tell? Repel. No tell? Serve. You have three lives and unlimited time."),23,MINT)
	para(p,t("Links bewegen, rechts wischen. Laden öffnet Waren, Umbau und Post. Inventar wechselt das Werkzeug.","Move on the left, swipe on the right. Shop opens stock, upgrades and mail. Inventory changes tools.") if cfg.touchUI else t("WASD bewegen  ·  Maus umsehen  ·  E prüfen  ·  Tab Laden  ·  F Hund  ·  C Kameras  ·  Q oder Mausrad Werkzeug  ·  Esc Pause","WASD move  ·  Mouse look  ·  E inspect  ·  Tab shop  ·  F dog  ·  C cameras  ·  Q or wheel tools  ·  Esc pause"))
	button(p,t("Prüfbuch lesen","Read field guide"),game.guide)
	button(p,t("Schicht beginnen","Start shift"),game.play,1)
