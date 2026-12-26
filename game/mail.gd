extends RefCounted

# Each chapter is tied to a new high balance, so spending money cannot replay it.
const STEPS = [0,5000,20000,50000,100000,150000,200000,300000,400000,500000,600000,700000,800000,900000,950000]
const NOTES = [
	["KLINIK","CLINIC","{n}, achte bitte auf die Atmung von {d}. Kleine Pausen helfen. Wir rufen an, sobald die Laborwerte da sind.","{n}, keep an eye on how {d} breathes. Short rests help. We’ll call when the lab results arrive."],
	["MAMA","MUM","Die alte Glocke klingt noch genau wie früher. Als Welpe hat {d} bei jedem Klingeln deine Schuhe zur Tür getragen.","The bell sounds just the same. As a puppy, {d} used to carry your shoes to the door each time it rang."],
	["KLINIK","CLINIC","Die Ergebnisse für {d} sind da. Das Labor hat den Befund bestätigt. Die experimentelle Therapie bleibt eine Möglichkeit.","The lab confirmed the diagnosis for {d}. Experimental treatment remains an option."],
	["PAPA","DAD","{n}, die Kamera hinter der Kasse war meine Idee. Wenn du deinem Blick nicht traust, schau noch einmal auf Kanal 02.","{n}, the camera behind the till was my idea. When you don’t trust your eyes, take another look at channel 02."],
	["MAMA","MUM","Ein Zehntel! Weißt du noch, wie der Laden früher aussah? Dein Vater hatte gerade erst das Schild angebracht.","One tenth! Remember how the shop used to look? Your father had just put up the sign."],
	["KLINIK","CLINIC","Wir haben für {d} eine ruhige Box am Fenster vorgemerkt. Bring später ruhig eine vertraute Decke mit.","We’ve earmarked a quiet spot near the window for {d}. Feel free to bring a familiar blanket."],
	["PAPA","DAD","Beim Aufräumen ist mir der Ersatzschlüssel in die Hände gefallen. Die kleinen Kerben sind von den Milchzähnen von {d}.","Found the spare key while tidying up. The little notches are from {d}’s puppy teeth."],
	["MAMA","MUM","{n}, gestern bin ich am See vorbeigefahren. Weißt du noch, wie {d} vor dem eigenen Echo erschrocken ist?","{n}, I passed the lake yesterday. Remember when {d} got scared by an echo?"],
	["KLINIK","CLINIC","Die zweite Meinung bestätigt die erste Einschätzung. Wir können den Ausgang der Behandlung leider nicht vorhersagen.","The second opinion agrees with the first. We still cannot predict how treatment would turn out."],
	["PAPA","DAD","Halbzeit, {n}. Heute stand ich selbst eine Weile vor dem Laden. Ich habe das Licht brennen sehen.","Halfway, {n}. I stood outside the shop today. I could see your light was on."],
	["MAMA","MUM","Ich hab den blauen Ball wiedergefunden. Unter deiner alten Kommode. Sag {d}, ich bringe ihn vorbei.","I found the blue ball under your old dresser. Tell {d} I’ll bring it over."],
	["KLINIK","CLINIC","Wir haben den Aufnahmebogen vorbereitet. Unter Vertrauensperson steht dein Name, {n}.","We’ve prepared the admission form. Your name is on it as the trusted person, {n}."],
	["PAPA","DAD","Manchmal muss man sich einfach für fünf Minuten neben das Hundebett setzen. Der Laden kann warten.","Sometimes you just need to sit by the dog bed for five minutes. The shop can wait."],
	["MAMA","MUM","Nur noch ein Zehntel, {n}. Die Tasche steht schon an der Tür. Ich habe auch das alte Halsband eingepackt.","One tenth to go, {n}. The bag is by the door. I packed the old collar, too."],
	["KLINIK","CLINIC","Die Station ist informiert. Sobald die Summe verfügbar ist, können wir gemeinsam den nächsten Schritt für {d} besprechen.","The ward has been notified. When the funds are ready we can discuss the next step for {d} together."]]

static func chapter(balance):
	var i = 0
	while i+1<STEPS.size() and balance>=STEPS[i+1]: i += 1
	return i

static func message(index,profile,en,fr=false):
	var line = NOTES[clampi(index,0,NOTES.size()-1)]
	if fr:
		var lang = preload("res://game/lang.gd")
		return lang.fr(line[1])+"    /    "+lang.fr(line[3]).format({"d":profile.dog,"n":profile.name})
	return line[int(en)]+"    /    "+line[2+int(en)].format({"d":profile.dog,"n":profile.name})
