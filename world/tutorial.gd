extends "res://world/kit.gd"

const NOTE = Vector3(2.58,1.55,-5.835)
const TILL = Vector3(3.47,1.58,.11)
const DE = ["NACHTSCHICHT", "Eine Anomalie verrät sich durch genau ein unmögliches Zeichen.", "Sprich sie nicht an. Scanne nichts.", "Zieh die Pistole aus Fach 1, ziele auf die Anomalie und schieß.", "Erst der helle Ton danach bedeutet, dass es vorbei ist.", "Bei normalen Kunden jeden Artikel einzeln scannen.", "Papa"]
const EN = ["NIGHT SHIFT","An anomaly gives itself away with exactly one impossible sign.","Don't speak to it. Don't scan anything.","Draw the pistol from slot 1, aim at the anomaly and shoot.","Wait for the high chime. That means it's over.","For ordinary customers, scan each item separately.","Dad"]
var arrows = []
var pin
var sheet
var step = -1

var page
func build(en,fr=false):
	page = EN.map(preload("res://game/lang.gd").fr) if fr else (EN if en else DE)
	sheet = group(self,NOTE)
	sheet.rotation.z = -.042
	box(sheet,Vector3(0,0,-.021),Vector3(1.,1.22,.028),"422f20")
	box(sheet,Vector3.ZERO,Vector3(.935,1.15,.016),"ebd397")
	box(sheet,Vector3(0,.396,.011),Vector3(.841,.164,.009),"a42c1a")
	sign_text(sheet,page[0],Vector3(0,.402,.02),.113,"ffeac1")
	var short = ["NICHT ANSPRECHEN","NICHT SCANNEN","PISTOLE   /   FACH 1","ZIELEN & SCHIESSEN"] if not en else ["DO NOT TALK","DO NOT SCAN","PISTOL   /   SLOT 1","AIM & SHOOT"]
	if fr: short = ["NE PAS PARLER","NE RIEN SCANNER","PISTOLET   /   CASE 1","VISER ET TIRER"]
	for i in 4:
		sign_text(sheet,short[i],Vector3(0,.196-i*.147,.021),.066,"3f2315")
		box(sheet,Vector3(0,.131-i*.147,.016),Vector3(.797,.008,.004),"865e37")
	sign_text(sheet,"—  "+page[6],Vector3(.237,-.432,.027),.061,"843c22",0,TEXT)
	for x in [-.294,.294]:
		box(sheet,Vector3(x,.565,.024),Vector3(.236,.089,.009),"c4b58a").rotation.z = x*.7
	pin = group(self)
	for i in 8:
		arrows.append(chevron(self))
	var pointer = chevron(pin)
	pointer.rotation.x = -PI*.5
	pointer.scale = Vector3.ONE*.61

func chevron(parent):
	var g = group(parent)
	for sign_dir in [-1,1]:
		var arm = box(g,Vector3(sign_dir*.129,0,0),Vector3(.383,.014,.101),"!ffca6c")
		arm.rotation.y = -sign_dir*.67
		arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return g

func update(now,t,player):
	step = now
	pin.visible = step<2
	if step>=2:
		for g in arrows: g.visible = false
		return
	var backwards = step==1
	pin.position = (Vector3(3.47,1.73,1.44) if backwards else NOTE+Vector3(0,.823,.066))+Vector3.UP*.065*sin(t*3.)
	pin.rotation.y = PI if backwards else 0.
	for i in arrows.size():
		var f = (i+fmod(t*1.56,1.))/arrows.size()
		var z = lerpf(-4.83,.12,f) if backwards else lerpf(.26,-4.88,f)
		var x = 2.58 + (.87*smoothstep(-1.6,.18,z) if backwards else 0.)
		var g = arrows[i]
		g.position = Vector3(x,.024,z)
		g.rotation.y = (PI+.52 if z> -1.6 else PI) if backwards else 0.
		g.scale = Vector3.ONE*(.83+.18*sin(t*5.-i*.75))
		g.visible = absf(player.z-z)>.36
