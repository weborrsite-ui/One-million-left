extends RefCounted
const LIGHT = -2
const CLEAN = -1
const MUD = [Vector3(4.44,.008,-3.61),Vector3(2.84,.008,-2.14),Vector3(3.96,.008,-.53)]
const DOG_NAME = "Hapsi"
const Economy = preload("res://game/economy_config.gd")
const Mail = preload("res://game/mail.gd")
const Indicator = preload("res://game/indicator.gd")
const Ending = preload("res://game/ending_controller.gd")
var rng = RandomNumberGenerator.new()
var s = {}

func start(profile,seed_value=0):
	if seed_value: rng.seed = seed_value
	else: rng.randomize()
	s = {"version":1,"profile":profile.duplicate(),"cash":Economy.START,"lives":3,"time":0.,"shift":1,
		"tutorial":LIGHT,"broom":false,"swept":[],"equipped":false,"earned":0,"sales":0,"spent":0,"served":0,"caught":0,"missed":0,"mistakes":0,
		"best":Economy.START,"shifts":0,"visits":0,"food":1,"water":1,
		"status":"active","million":false,"story":0,"customer":{},"gap":.45,"last_scare":-1,"scare_source":-1,
		"hound_seen":false,"radio_heard":false,"perch":-1,"next_perch":79.,"perch_until":0.,
		"event":0,"event_left":0.,"next_event":45.,"pos":[2.62,1.58,.26,0.,-.31],"rng":str(rng.state),
		"intro":true,"intro_page":0,"reminder":0,"care":0,"follow":false,"summary":false}
	s.profile.dog = DOG_NAME

func load_data(saved):
	start(saved.profile)
	for k in s:
		if k!="profile" and saved.has(k): s[k] = saved[k]
	# Original store saves resume at the till, without replaying the first shift.
	if not saved.has("tutorial"):
		s.tutorial = 3
		s.pos = [3.47,1.58,.13,PI,-.19]
		if not s.customer.is_empty(): s.customer.scanned = []
	if not saved.has("next_perch"):
		s.next_perch = s.time+79.
	rng.state = int(s.rng)
	for key in ["lives","cash","served","missed","mistakes","shifts","shift","visits","caught","story","event","last_scare","earned","spent","sales","best"]:
		s[key] = int(s[key])

func save_data():
	s.rng = str(rng.state)
	return s

func level():
	return Economy.level(s.visits)

func active():
	return s.get("status","") in ["active","endless"]

func switch_on():
	if s.tutorial==LIGHT: s.tutorial = CLEAN

func take_broom():
	if s.tutorial==CLEAN:
		s.broom = true
		s.equipped = false

func sweep(index):
	if s.tutorial!=CLEAN or not s.broom or index<0 or index>=MUD.size() or index in s.swept: return false
	s.swept.append(index)
	if s.swept.size()==MUD.size():
		s.tutorial = 0
		s.broom = false
	return true

func read_note():
	if s.tutorial==0: s.tutorial = 1

func reached_till():
	if s.tutorial==1: s.tutorial = 2

func spawn():
	var n = level()
	var abnormal = rng.randf()<Economy.RATES[n-1]
	var v = rng.randf()
	var kind = 0 if v<Economy.VOLUME[0] else 2 if v>1.-Economy.VOLUME[2] else 1
	var list = []
	while list.size()<=kind:
		var item = rng.randi_range(0,mini(11,3+2*n))
		if not list.has(item):
			list.append(item)
	if s.tutorial==2:
		abnormal = false
		kind = 2
		list = [0,1,2]
	var rare = rng.randf()<Economy.RARE_CHANCE
	s.customer = {"id":Indicator.roll(rng,n) if abnormal else Indicator.NORMAL,
		"seed":rng.randi(),"mood":rng.randi_range(0,5),"level":n,"items":list,"scanned":[],
		"total":Economy.price(rng,n,false,kind,false),
		"reward":Economy.price(rng,n,rare,kind,true),"special":s.event==8 or rng.randf()<.035,"ready":false}

	# A name tag is only possible on a pack of apples. Do not change basket size.
	if s.customer.id==Indicator.APPLE_NOTE and not list.has(4): list[0] = 4

func tick(dt):
	s.time += dt
	if s.tutorial<2: return false
	s.event_left -= dt
	if s.event_left<=0: s.event = 0
	s.next_event -= dt
	if s.next_event<=0:
		s.event = rng.randi_range(1,9)
		s.event_left = [0.,1.35,40.,14.,3.,5.,3.,11.,50.,32.,6.][s.event]
		s.next_event = rng.randf_range(42,112)
		if s.event==9: s.reminder = rng.randi_range(0,3)
	if s.customer.is_empty():
		s.gap -= dt
		if s.gap<=0:
			spawn()
			return true
	return false

func spend(cost):
	s.cash -= cost
	s.spent += cost

func scan(index):
	if not active() or s.customer.is_empty() or not s.customer.ready: return ""
	if index<0 or index>=s.customer.items.size() or index in s.customer.scanned: return ""
	s.customer.scanned.append(index)
	if s.customer.scanned.size()<s.customer.items.size(): return "scan"
	return _finish(false)

func shoot():
	if not active() or not s.equipped or s.customer.is_empty() or not s.customer.ready: return ""
	return _finish(true)

func _finish(shot):
	var abnormal = s.customer.id>=0
	var income = 0
	var outcome = ""
	if abnormal:
		s.scare_source = int(s.customer.id)
		var family = Indicator.scare_family(s.scare_source)
		var motion = (s.last_scare+1+rng.randi_range(0,2))%4 if s.last_scare>=0 else rng.randi_range(0,3)
		s.last_scare = family*4+motion
	if shot and abnormal:
		s.caught += 1
		outcome = "caught"
		income = s.customer.reward
	elif shot:
		s.mistakes += 1
		outcome = "fine"
		spend(Economy.FINE)
	elif abnormal:
		s.lives -= 1
		s.missed += 1
		s.mistakes += 1
		outcome = "scare"
	else:
		s.served += 1
		outcome = "sale"
		income = s.customer.total
		s.sales += income
	s.earned += income
	s.cash += income
	s.visits += 1
	s.customer = {}
	if s.tutorial!=2 or outcome=="sale": s.tutorial = 3
	s.equipped = false
	s.best = maxi(s.best,s.cash)
	s.story = Mail.chapter(s.best)
	if s.visits%Economy.SHIFT==0:
		s.shifts += 1
		s.shift += 1
		s.food = 0
		s.water = 0
		s.summary = true

	s.gap = Economy.wait_time(rng,level(),s.event)
	Ending.evaluate(s)
	return outcome
