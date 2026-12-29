extends Node
const BUS = ["Master","Music","Effects","Scare","Ambient","Voices","Dog","Steps"]
const FOOTSTEP_TRIM_DB = -14.
const DOOR_TRIM_DB = -14.
const RATE = 22050
var bank = {}
var pool = []
var loopers = {}
var cursor = 0
var rng = RandomNumberGenerator.new()
const IMPACT = ["howl","tube","chatter","splinter","void","howl","splinter","chatter"]
const FX = ["shot","shriek","ding","rain","paper","carton","bag","keys","drawer","switch","latch","door","slide","rush","thunder","short_circuit","hinge"]
const MESSAGES = [preload("res://assets/audio/intro_clinic.ogg"),preload("res://assets/audio/intro_mum.ogg"),preload("res://assets/audio/intro_dad.ogg")]
var narrator = AudioStreamPlayer.new()
var music = AudioStreamPlayer.new()
var gap = 0.
var door_open = false
var duck = 0.
var limit

func init(options):
	for bus in BUS:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			var index = AudioServer.bus_count-1
			AudioServer.set_bus_name(index,bus)
			AudioServer.set_bus_send(index,"Effects" if bus=="Steps" else "Master")
	limit = AudioEffectLimiter.new()
	limit.ceiling_db = -4.
	AudioServer.add_bus_effect(0,limit)
	for i in 14:
		var p = AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	for key in FX+IMPACT:
		if bank.has(key): continue
		bank[key] = load("res://assets/audio/"+key+".ogg")
	add_child(narrator)
	narrator.bus = "Voices"
	narrator.volume_db = -7.
	add_child(music)
	music.bus = "Music"
	music.volume_db = -6.
	music.stream = preload("res://assets/audio/night_shift.ogg")
	music.finished.connect(_music_finished)
	for kind in 4: make_impact(kind)
	apply(options)
	music.play()
	for params in [["breaker",240,.2,.44],["sweep",88,.62,.97],["hum",50,2.,.09],["wind",81,2.,.67],["fridge",92,1.,.11],["chime",880,.7,0.],["step",101,.17,.58],["growl",84,.55,.31],["bark",330,.21,.23],["scan",1175,.12,0.],["static",200,.43,1.],["voice",153,.53,.12],["knock",86,.29,.2]]:
		synth(params[0],params[1],params[2],params[3])
	for key in ["hum","wind","rain","fridge"]:
		var p = AudioStreamPlayer.new()
		p.stream = bank[key]
		p.bus = "Ambient"
		p.volume_db = -32.
		add_child(p)
		loopers[key] = p
		p.play()

func speak_intro(page):
	narrator.stop()
	narrator.stream = MESSAGES[page]
	narrator.play()

func apply(opts):
	for bus in BUS:
		var i = AudioServer.get_bus_index(bus)
		var value = opts[bus]*.01 if opts.get(bus+"On",true) else 0.
		AudioServer.set_bus_mute(i,value<=0.)
		AudioServer.set_bus_volume_db(i,linear_to_db(maxf(.0001,value)))
	AudioServer.set_bus_effect_enabled(0,0,opts.limiter)

func synth(key,freq,duration,noise):
	var count = int(RATE*duration)
	var bytes = PackedByteArray()
	bytes.resize(count*2)
	var looping = key in ["wind","fridge","hum"]
	var phase = 0.
	var smooth = 0.
	for i in count:
		var t = float(i)/RATE
		var u = t/duration
		var env = 1. if looping else minf(1.,t*75.)*pow(1.-u,2.)
		var pitch = float(freq)
		var hiss = rng.randf_range(-1.,1.)
		smooth = lerpf(smooth,hiss,.052)
		if key in ["wind","growl","knock"]: hiss = 3.*smooth
		match key:
			"breaker":
				env = exp(-48.*fmod(t,.09))*(1.-u)
				pitch *= 1.6-u
			"sweep":
				env = pow(absf(sin(TAU*u)),1.4)*(.95-.38*u)
				hiss = .32*hiss+2.6*smooth
			"voice":
				pitch *= .83+.22*sin(t*34)+.17*sin(t*13)
				env = (.7+.26*sin(t*56))*minf(1.,u*44)*minf(1.,(1.-u)*18)
			"bark": pitch *= 1.7-1.3*u
			"growl": pitch *= 1.+.32*sin(t*55)
		phase += TAU*pitch/RATE
		var v = .58*sin(phase)+.27*sin(phase*2.)+.15*sin(phase*3.)
		if key=="voice": v = .57*v+.22*sin(phase*4.)+.18*sin(phase*8.)
		bytes.encode_s16(i*2,clampi(int(26000*env*lerpf(v,hiss,noise)),-32767,32767))
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	if looping:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = count
	bank[key] = stream

func play(key,bus="Effects",pitch=1.,db=-10.):
	if not bank.has(key): return
	var p = pool[cursor]
	cursor = (cursor+1)%pool.size()
	p.stop()
	p.stream = bank[key]
	p.bus = bus
	p.pitch_scale = pitch
	# Apply before the mixer so existing volume preferences still work.
	if key=="step" and bus in ["Effects","Steps"]:
		db += FOOTSTEP_TRIM_DB
	elif key in ["slide","door","hinge","chime"]:
		db += DOOR_TRIM_DB
	p.volume_db = db
	p.play()
	return p

func _music_finished():
	gap = rng.randf_range(12.,28.)

func suspend(value):
	for player in pool+loopers.values()+[music,narrator]:
		player.stream_paused = value

func customer_step(distance):
	play("step","Steps",rng.randf_range(.68,.81),-20.-minf(24.,distance*2.))

func entrance(open,dist,active):
	if door_open==open: return
	door_open = open
	if active:
		play("slide" if open else "door","Effects",.91,-14.-minf(23.,dist*1.65))

# A short stereo transient with a delayed rattle. Precompute at startup.
func make_impact(kind):
	var noise = RandomNumberGenerator.new()
	noise.seed = 713+kind
	var samples = int(RATE*.48)
	var data = PackedByteArray()
	data.resize(samples*4)
	var phase = 0.
	var low = 0.
	var metal = [571.,1381.,249.,867.][kind]
	for i in samples:
		var t = float(i)/RATE
		var raw = noise.randf_range(-1.,1.)
		low = lerpf(low,raw,.19)
		phase += TAU*(47.+kind*6.+114.*exp(-t*48.))/RATE
		var thud = sin(phase+.34*sin(phase*2.))*exp(-t*13.)
		var crack = (raw-low)*exp(-t*69.)+.36*low*exp(-t*16.)
		var ring = sin(TAU*metal*t+2.*sin(t*113.))*exp(-t*25.)
		var rebound = maxf(0.,t-.093)
		var snap = smoothstep(0.,.004,rebound)*exp(-rebound*24.)
		var env = smoothstep(0.,.0015,t)*(1.-smoothstep(.38,.47,t))
		for ear in 2:
			var side = 1. if ear==kind%2 else -1.
			var wave = .51*thud+(.31+.12*side)*crack+.12*ring
			wave += snap*(.22-.09*side)*(.64*low+.36*sin(phase*1.72))
			data.encode_s16(i*4+ear*2,clampi(int(wave*env*29000.),-32767,32767))
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.stereo = true
	stream.mix_rate = RATE
	stream.data = data
	bank["impact"+str(kind)] = stream

func hit(family,variation,mild):
	# The attack on every layer passes through Scare, including CCTV.
	var pitch = [1.04,1.14,1.,1.09][variation]*[1.,1.,1.,1.,1.,.68,.78,1.25][family]
	var gain = [-2.,1.,2.,2.,-1.,.6,2.,1.][family]-1.5
	return play(IMPACT[family],"Scare",pitch,gain-(18. if mild else 0.))

func ambience(dt,wet,inside,dist,mode):
	# The music never signals an individual visitor. Only lower it after a decision.
	var shock = mode=="scare" or mode=="shot"
	duck = move_toward(duck,1. if shock else 0.,dt*(12. if shock else 1.25))
	var speaking = mode=="intro" and narrator.playing
	var bed = -10. if mode in ["pause","settings","camera"] else -6.
	music.volume_db = bed-36.*duck-(5. if speaking else 0.)
	if gap>0.:
		gap -= dt
		if gap<=0. and not shock: music.play()
		elif gap<=0.: gap = .5
	loopers.rain.volume_db = ((-15. if inside else -9.) if wet else -80.)-28.*duck-(6. if speaking else 0.)
	loopers.wind.volume_db = (-33. if inside else -26.)-28.*duck
	loopers.fridge.volume_db = -22.-minf(48.,dist*3.)-28.*duck
	loopers.hum.volume_db = (-32. if inside else -52.)-28.*duck

func silence():
	for p in pool+loopers.values()+[music,narrator]:
		p.stop()
		p.stream = null
	bank.clear()

func _exit_tree():
	silence()
