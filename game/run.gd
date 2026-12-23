extends RefCounted
const Economy = preload("res://game/economy_config.gd")
const Mail = preload("res://game/mail.gd")
const Indicator = preload("res://game/indicator.gd")
const Ending = preload("res://game/ending_controller.gd")
var rng = RandomNumberGenerator.new()
var s = {}

func start(profile,seed_value=0):
	if seed_value: rng.seed = seed_value
	else: rng.randomize()
	s = {"version":1,"profile":profile,"cash":Economy.START,"lives":3,"time":0.,"shift":1,
		"bought":[],"earned":0,"sales":0,"spent":0,"served":0,"caught":0,"missed":0,"mistakes":0,
		"best":Economy.START,"shifts":0,"visits":0,"stock":Economy.STOCK,"dirt":2,"food":1,"water":1,
		"status":"active","million":false,"story":0,"customer":{},"gap":1.5,"last_scare":-1,
		"event":0,"event_left":0.,"next_event":45.,"pos":[3.47,1.58,.13,PI,-.1],"rng":str(rng.state),
		"intro":true,"reminder":0,"care":0,"follow":false,"decor":false,"summary":false}

func load_data(saved):
	start(saved.profile)
	s.merge(saved,true)
	rng.state = int(s.rng)
	for key in ["lives","cash","served","missed","mistakes","shifts","shift","visits","stock","dirt","caught","story","event","last_scare","earned","spent","sales","best"]:
		s[key] = int(s[key])

func save_data():
	s.rng = str(rng.state)
	return s

func level():
	return Economy.level(s.bought)

func active():
	return s.get("status","") in ["active","endless"]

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
	var rare = rng.randf()<Economy.RARE_CHANCE
	s.customer = {"id":Indicator.roll(rng,n) if abnormal else Indicator.NORMAL,
		"seed":rng.randi(),"mood":rng.randi_range(0,5),"level":n,"items":list,
		"total":Economy.price(rng,n,s.bought,false,kind,false),
		"reward":Economy.price(rng,n,s.bought,rare,kind,true),"special":s.event==8 or rng.randf()<.035,"ready":false}

func tick(dt):
	s.time += dt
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

func buy(id):
	if not Economy.UPGRADE.has(id) or id in s.bought or not active(): return false
	var cost = Economy.UPGRADE[id][0]
	if s.cash<cost: return false
	spend(cost)
	s.bought.append(id)
	if id=="auto": restock()
	return true

func restock():
	if s.event==6: return false
	var count = Economy.capacity(s.bought)-s.stock
	if count<=0: return false
	spend(count*Economy.UNIT)
	s.stock += count
	return true

func decide(repel):
	if not active() or s.customer.is_empty() or not s.customer.ready: return ""
	var abnormal = s.customer.id>=0
	var income = 0
	var outcome = ""
	if repel and abnormal:
		s.caught += 1
		outcome = "caught"
		income = s.customer.reward
	elif repel:
		s.mistakes += 1
		outcome = "fine"
		spend(Economy.FINE)
	elif abnormal:
		s.lives -= 1
		s.missed += 1
		s.mistakes += 1
		s.last_scare = (s.last_scare+rng.randi_range(1,19))%20
		outcome = "scare"
	else:
		if s.stock==0:
			return "empty"
		s.stock -= 1
		s.served += 1
		outcome = "sale"
		income = int(s.customer.total*(.82 if s.dirt>=6 else 1.))
		s.sales += income
	s.earned += income
	s.cash += income
	s.visits += 1
	s.customer = {}
	if s.visits%5==0: s.dirt = mini(8,s.dirt+1)
	if s.stock<2 and "auto" in s.bought: restock()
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
