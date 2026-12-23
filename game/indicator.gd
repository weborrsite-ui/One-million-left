extends RefCounted

# A single integer is the entire source of truth. No other symptom flags.
const KINDS = ["body","camera","dog","voice","display"]
const COUNT = 100
const NORMAL = -1
const WEIGHTS = [[34,10,14,18,24],[27,18,16,19,20],[23,24,18,18,17],[18,29,21,17,15],[17,32,22,17,12]]
const DISPLAY = ["∞","13:66","99:99","25:61","−00:01","24:87","03:92","?4:00","03:XX","11:∞","88:88","00:72","66:03","29:60","48:48","12:90","39:07","02:??","NULL","––:77"]
const LINES = [
	["Ich habe morgen schon bezahlt.","I paid tomorrow."],
	["Bitte die Quittung für meinen Schatten.","A receipt for my shadow, please."],
	["Der Regen fällt hier nach oben.","The rain falls upwards here."],
	["Ich trage heute das Gesicht von gestern.","I am wearing yesterday’s face."],
	["Meine Zähne erinnern sich an Ihren Namen.","My teeth remember your name."],
	["Die Tür hat mich ausgespuckt.","The door spat me out."],
	["Hören Sie, wie die Wände atmen?","Can you hear the walls breathing?"],
	["Ich wohne zwischen zwei Sekunden.","I live between two seconds."],
	["Die Milch hat von mir geträumt.","The milk dreamed about me."],
	["Bitte schneiden Sie die Nacht in Scheiben.","Please slice the night for me."],
	["Meine Hände kommen erst morgen an.","My hands won’t arrive until tomorrow."],
	["Ich brauche Wechselgeld für eine Stunde Zeit.","I need change for an hour of time."],
	["Ich bin die Pause zwischen Herzschlägen.","I am the pause between heartbeats."],
	["Ihr Spiegelbild ist mein Bruder.","Your reflection is my brother."],
	["Ich kaufe den Geruch Ihrer Erinnerungen.","I’ll buy the scent of your memories."],
	["Kann ich mit meinem letzten Atemzug zahlen?","Can I pay with my last breath?"],
	["Bitte packen Sie den Himmel mit ein.","Please bag the sky as well."],
	["In mir ist noch jemand an der Reihe.","Someone inside me is next in line."],
	["Ich komme aus der Steckdose.","I came out of the power socket."],
	["Der Boden hat meine Füße gegessen.","The floor ate my feet."]]
const SMALLTALK = [
	["Guten Abend. Das ist alles.","Good evening. That’s everything."],
	["Es ist spät. Geht das schneller?","It’s late. Could you hurry?"],
	["Endlich Feierabend. Einen Beleg, bitte.","Finally off work. A receipt, please."],
	["Entschuldigung, ich bin etwas nervös.","Sorry, I’m a little nervous."],
	["Hoffentlich hört der Regen bald auf.","I hope the rain stops soon."],
	["Tüte? Nein danke, ich hab eine.","A bag? No thanks, I have one."]]

static func roll(rng, level):
	var pick = rng.randi_range(0,99)
	for kind in KINDS.size():
		pick -= WEIGHTS[level-1][kind]
		if pick<0:
			var variant = rng.randi_range(0,mini(19,5+level*4))
			return 20*kind+variant
	return NORMAL

static func channel(id):
	return KINDS[int(id)/20] if id>=0 and id<COUNT else ""

static func read(id, source):
	return int(id)%20 if channel(id)==source else -1

static func effect(id, cctv):
	if cctv:
		var variant = read(id,"camera")
		return 20+variant if variant>=0 and variant<4 else variant-4 if variant>=4 else -1
	return read(id,"body")

static func words(client,en):
	var v = read(client.id,"voice")
	return (LINES[v] if v>=0 else SMALLTALK[int(client.mood)])[int(en)]

static func display(id,minute):
	var v = read(id,"display")
	return DISPLAY[v] if v>=0 else "%02d:%02d" % [(22+int(minute)/60)%24,int(minute)%60]
