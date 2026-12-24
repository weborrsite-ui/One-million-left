extends RefCounted
const Sound = preload("res://game/sound.gd")
const Controls = preload("res://game/controls.gd")
const AUDIO = {"Master":80,"Music":50,"Steps":12,"Effects":74,"Scare":44,"Ambient":62,"Voices":70,"Dog":80,"MusicOn":true,"EffectsOn":true,"ScareOn":true,"limiter":true}
const PRESETS = [
	[50,0,0,0,24,0,0,false,false,false,false,false,0,384,8,30],
	[75,0,1,0,32,1,0,true,true,false,false,true,0,512,10,45],
	[100,1,1,1,44,1,0,true,true,true,true,true,1,640,12,60],
	[100,2,2,2,65,2,2,true,true,true,true,true,2,960,20,90]]
const FIELDS = ["res","texture","model","shadow","distance","lighting","aa","fog","vhs","grain","warp","reflection","particles","camres","camfps","fps"]
const OPTIONS = {
	"texture":[0,1,2],"model":[0,1,2],"shadow":[0,1,2],"lighting":[0,1,2],"particles":[0,1,2],
	"aa":[0,2,4],"distance":[24,32,44,65],"camres":[384,512,640,960,1280],"camfps":[8,10,12,15,20,24,30],"fps":[30,45,60,90,120,144,0]}
const SLIDERS = {
	"res":[25,150,5],"brightness":[.5,1.7,.05],"contrast":[.6,1.5,.05],
	"mouse":[.2,3.,.1],"touch":[.2,4.,.1],"sensitivity":[.5,2.,.1],"fov":[60,110,1],
	"button":[.7,1.35,.05],"alpha":[.25,1.,.05],"stick":[.7,1.5,.05],"text":[.85,1.25,.05]}
var v = {"version":1,"en":false,"preset":2,"shake":true,"blur":false,"brightness":1.12,"contrast":1.04,"counter":false,"dynamic":false,
	"mouse":1.,"touch":1.6,"sensitivity":1.,"fov":72,"invert":false,"toggle":false,"button":1.,"alpha":.86,"stick":1.,"touchUI":false,
	"sub":true,"text":1.,"mild":false,"flashes":true,"symbols":true,"captions":true,"latest":0}
var reduced = 0
var elapsed = 0.
var good = 0
var frames = 0

func initialize(data):
	v.merge(AUDIO)
	v.merge(Controls.KEYS)
	var mobile = OS.has_feature("mobile")
	v.touchUI = mobile or DisplayServer.is_touchscreen_available()
	var tier = 1 if mobile else 2
	if OS.get_processor_count()<=4: tier -= 1
	preset(tier)
	v.merge(data,true)

func preset(index):
	v.preset = index
	if index==4: return
	for i in FIELDS.size():
		v[FIELDS[i]] = PRESETS[index][i]
	reduced = 0

func apply(stage):
	Engine.max_fps = v.fps
	stage.resize_view(v.res-reduced)
	stage.eye.far = v.distance
	stage.env.fog_enabled = v.fog
	stage.sun.shadow_enabled = v.shadow>0
	stage.sun.directional_shadow_max_distance = 13 if v.shadow==1 else 28
	stage.msaa_3d = [0,2,4].find(v.aa)
	for pair in [["light",v.brightness],["contrast",v.contrast],["grain",.054 if v.grain else 0.],["lines",.07 if v.vhs else 0.],["warp",.0012 if v.warp else 0.]]:
		stage.film.set_shader_parameter(pair[0],pair[1])

func adapt(stage,dt):
	if not v.dynamic: return
	elapsed += dt
	frames += 1
	if elapsed<4.: return
	var ratio = frames/elapsed/clampi(v.fps if v.fps else 60,30,60)
	var old = reduced
	if ratio<.82:
		good = 0
		reduced = mini(v.res-25,reduced+5)
	elif ratio>.965:
		good += 1
		if good>=3:
			reduced = maxi(0,reduced-5)
			good = 0
	else: good = 0
	frames = 0
	elapsed = 0.
	if old!=reduced: stage.resize_view(v.res-reduced)
