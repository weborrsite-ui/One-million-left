extends RefCounted

const GOAL = 1000000
const START = 320
const STOCK = 12
const UNIT = 28
const FINE = 3200
const FOOD = 12
const SHIFT = 16
const BASKETS = [[50,150],[150,350],[350,600]]
const BOUNTY = [[1500,3000],[4000,6000]]
const RARE_CHANCE = .085
const RATES = [.22,.238,.255,.27,.273]
const TRAFFIC = [7.,5.8,4.6,3.4,2.4]
const GROWTH = .035
const BONUS = .052
const VOLUME = [.39,.42,.19]
const LEVELS = [0,4,9,15,21]
const UPGRADE = {
	"bed":[500,"Hundebett","Dog bed"],"walls":[2500,"Wände","Walls"],"floor":[3500,"Fliesen","Floor tiles"],
	"roof":[3000,"Decke","Ceiling"],"lights":[4000,"Beleuchtung","Lighting"],"racks":[5000,"Regale","Shelves"],
	"fridge":[6000,"Kühlvitrinen","Refrigerators"],"door":[3500,"Schiebetür","Sliding door"],
	"windows":[3000,"Schaufenster","Windows"],"counter":[3800,"Verkaufstheke","Counter"],
	"terminal":[5800,"Kasse","Register"],"monitor":[3900,"Flachbildschirm","Monitor"],"cameras":[8000,"HD-Kameras","HD cameras"],
	"storage":[12000,"Größeres Lager","Larger stockroom"],"office":[6800,"Büro","Office"],
	"facade":[7200,"Fassade","Façade"],"parking":[8800,"Parkplatz","Car park"],
	"neon":[7500,"Leuchtreklame","Neon sign"],"decor":[2400,"Pflanzen","Plants"],
	"expand":[35000,"Ladenerweiterung","Expansion"],"auto":[50000,"Automatische Auffüllung","Automatic restock"]}
const PRODUCTS = [["Milch","Milk"],["Brot","Bread"],["Kaffee","Coffee"],["Reis","Rice"],["Äpfel","Apples"],["Käse","Cheese"],["Tee","Tea"],["Salz","Salt"],["Nudeln","Pasta"],["Seife","Soap"],["Zucker","Sugar"],["Saft","Juice"]]

static func level(bought):
	var n = 0
	for threshold in LEVELS:
		if bought.size()>=threshold:
			n += 1
	return n

static func capacity(bought):
	return STOCK*(2 if "storage" in bought else 1)

static func wait_time(rng,n,event):
	return TRAFFIC[n-1]*rng.randf_range(.85,1.15)*(.32 if event==7 else 1.)

static func price(rng,n,bought,rare,kind,anomaly):
	var bounds = BOUNTY[int(rare)] if anomaly else BASKETS[kind]
	var multiplier = 1.+(n-1)*GROWTH
	if not anomaly:
		for id in ["fridge","terminal","racks","counter","decor","neon"]:
			if id in bought:
				multiplier += BONUS
	return roundi(rng.randi_range(bounds[0],bounds[1])*multiplier)
