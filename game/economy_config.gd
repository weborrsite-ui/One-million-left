extends RefCounted

const GOAL = 1000000
const START = 320
const FINE = 3200
const FOOD = 12
const SHIFT = 16
const BASKETS = [[50,150],[150,350],[350,600]]
const BOUNTY = [[1500,3000],[4000,6000]]
const RARE_CHANCE = .085
const RATES = [.22,.238,.255,.27,.273]
const TRAFFIC = [7.,5.8,4.6,3.4,2.4]
const GROWTH = .035
const SALES_FACTOR = 1.25
const VOLUME = [.39,.42,.19]
const THRESHOLDS = [0,32,144,352,640]
const PRODUCTS = [["Milch","Milk"],["Brot","Bread"],["Kaffee","Coffee"],["Reis","Rice"],["Äpfel","Apples"],["Käse","Cheese"],["Tee","Tea"],["Salz","Salt"],["Nudeln","Pasta"],["Seife","Soap"],["Zucker","Sugar"],["Saft","Juice"]]

static func level(visits):
	var n = 0
	for threshold in THRESHOLDS:
		if visits>=threshold: n += 1
	return n

static func wait_time(rng,n,event):
	return TRAFFIC[n-1]*rng.randf_range(.85,1.15)*(.32 if event==7 else 1.)

static func price(rng,n,rare,kind,anomaly):
	var bounds = BOUNTY[int(rare)] if anomaly else BASKETS[kind]
	var multiplier = 1.+(n-1)*GROWTH
	if not anomaly: multiplier *= SALES_FACTOR
	return roundi(rng.randi_range(bounds[0],bounds[1])*multiplier)
