extends RefCounted

# A single integer is the entire source of truth. No other symptom flags.
const KINDS = ["body","camera","dog","voice","display","product"]
# 0-99 remain stable for ongoing shifts. Append to this enum when adding cases.
enum {
	SKINWALKER = 100, PASSENGER, DOUBLE, BACK_DOUBLE, NIGHT_GHOST, NIGHT_DANCER,
	SCREAMER, TWO_FACES, HACKER, GIBBERISH, HOLES, SCRAPES, APPLE_NOTE,
	SPLIT, HALF, FLOATING, ALIEN, MASK, IMPOSTOR, T_POSE, NECK, WATCHER,
	MIST, SLUG, CUPID, COUNT
}
const REVERSE = 5
const TILL = 1
const STORAGE = 3
const FIRST_CASES = [PASSENGER, DOUBLE, NIGHT_GHOST, TWO_FACES, HACKER, GIBBERISH,
	APPLE_NOTE, SPLIT, ALIEN, IMPOSTOR, T_POSE, NECK, WATCHER, SLUG, CUPID]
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
	# A separate draw keeps the shop's total anomaly frequency unchanged.
	if rng.randf()<.46:
		if level==1 and rng.randf()<.6:
			return FIRST_CASES[rng.randi_range(0,FIRST_CASES.size()-1)]
		return rng.randi_range(SKINWALKER,COUNT-1)
	var pick = rng.randi_range(0,99)
	for kind in WEIGHTS[level-1].size():
		pick -= WEIGHTS[level-1][kind]
		if pick<0:
			return 20*kind+rng.randi_range(0,mini(19,5+level*4))
	return NORMAL

static func channel(id):
	if id<0 or id>=COUNT: return ""
	if id<SKINWALKER: return KINDS[int(id)/20]
	if id<=SCREAMER: return "camera"
	if id==HACKER or id==GIBBERISH: return "voice"
	if id==APPLE_NOTE: return "product"
	return "body"

static func read(id, source):
	if channel(id)!=source: return -1
	return int(id)%20 if id<SKINWALKER else id

# Return the single effect visible from this viewpoint. The rear camera can see
# the very same physical mark as someone who walks behind the customer.
static func effect(id, cctv, night=false, camera=TILL):
	if id>=SKINWALKER:
		if not cctv: return read(id,"body")
		if id==BACK_DOUBLE: return id if camera==STORAGE else -1
		if id==TWO_FACES or id==HOLES: return id if camera==REVERSE else -1
		if camera!=TILL and camera!=REVERSE: return -1
		if (id==NIGHT_GHOST or id==NIGHT_DANCER) and not night: return -1
		return read(id,"camera")
	if cctv:
		var variant = read(id,"camera")
		return 20+variant if variant>=0 and variant<4 else variant-4 if variant>=4 else -1
	return read(id,"body")

static func words(client,en,player="Alex",fr=false):
	var v = read(client.id,"voice")
	if v==HACKER:
		if fr: return "ERR// %s ... je connais ta sauvegarde." % player
		return ("ERR// %s ... I know your save file." if en else "ERR// %s ... ich kenne deinen Spielstand.") % player
	if v==GIBBERISH:
		return "Sschk ... norr vaal iktik, rruh rruh thess."
	var line = LINES[v] if v>=0 else SMALLTALK[int(client.mood)]
	return preload("res://game/lang.gd").fr(line[1]) if fr else line[int(en)]

static func display(id,minute):
	var v = read(id,"display")
	return DISPLAY[v] if v>=0 else "%02d:%02d" % [(22+int(minute)/60)%24,int(minute)%60]

# Link each impossible sign to a rig. The entrance varies independently.
static func scare_family(id):
	if id<20:
		return [0,6,3,4,2][int(id)/4]
	if id<40: return 1
	if id<60: return 5
	if id<80: return 0
	if id<100: return 1
	match id:
		SPLIT,HALF,FLOATING,DOUBLE,BACK_DOUBLE,TWO_FACES: return 6
		PASSENGER,HOLES,SLUG: return 7
		NIGHT_GHOST,WATCHER: return 4
		NIGHT_DANCER,SCREAMER,HACKER,MASK: return 1
		ALIEN,MIST,CUPID: return 2
		IMPOSTOR,NECK,T_POSE: return 3
		_: return 0
