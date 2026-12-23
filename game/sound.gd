extends Node
const BUS = ["Master","Music","Effects","Scare","Ambient","Voices","Dog"]
const RATE = 22050
var bank = {}
var pool = []
var loopers = {}
var cursor = 0
var rng = RandomNumberGenerator.new()
var clock = 0.
var next_note = 0.
var limit

func init(options):
	for bus in BUS:
		if AudioServer.get_bus_index(bus)<0:
			AudioServer.add_bus()
			var index = AudioServer.bus_count-1
			AudioServer.set_bus_name(index,bus)
			AudioServer.set_bus_send(index,"Master")
	limit = AudioEffectLimiter.new()
	limit.ceiling_db = -4.
	AudioServer.add_bus_effect(0,limit)
	for i in 14:
		var p = AudioStreamPlayer.new()
		add_child(p)
		pool.append(p)
	apply(options)
	for params in [["hum",50,2.,.09],["wind",81,2.,.67],["rain",770,1.,1.],["fridge",92,1.,.11],["chime",880,.7,0.],["step",101,.17,.58],["growl",84,.55,.31],["bark",330,.21,.23],["cash",1318,.2,.08],["scan",1175,.12,0.],["shot",180,.24,.52],["ding",1046,1.05,0.],["static",200,.43,1.],["voice",153,.53,.12],["piano",220,2.7,.01],["scare",65,.62,.41],["knock",86,.29,.2]]:
		synth(params[0],params[1],params[2],params[3])
	for key in ["hum","wind","rain","fridge"]:
		var p = AudioStreamPlayer.new()
		p.stream = bank[key]
		p.bus = "Ambient"
		p.volume_db = -32.
		add_child(p)
		loopers[key] = p
		p.play()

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
	var looping = key in ["wind","rain","fridge","hum"]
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
			"voice":
				pitch *= .83+.22*sin(t*34)+.17*sin(t*13)
				env = (.7+.26*sin(t*56))*minf(1.,u*44)*minf(1.,(1.-u)*18)
			"bark","shot": pitch *= 1.7-1.3*u
			"scare":
				pitch *= 1.8+sin(t*39)*.65+u*2.
				env = 1.-u
			"growl": pitch *= 1.+.32*sin(t*55)
			"piano": env *= minf(1.,t*7.)
		phase += TAU*pitch/RATE
		var v = .58*sin(phase)+.27*sin(phase*2.)+.15*sin(phase*3.)
		if key=="ding": v = .66*sin(phase)+.22*sin(phase*1.5)+.1*sin(phase*3.01)
		if key=="scare": v = signf(v)*.75+.23*sin(phase*5.31)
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
	p.volume_db = db
	p.play()

func ambience(dt,wet,inside,dist):
	clock += dt
	loopers.rain.volume_db = (-26. if inside else -18.) if wet else -80.
	loopers.wind.volume_db = -33. if inside else -26.
	loopers.fridge.volume_db = -22.-minf(48.,dist*3.)
	loopers.hum.volume_db = -32. if inside else -52.
	next_note -= dt
	if next_note<0:
		next_note = rng.randf_range(3.,7.)
		if fmod(clock,64.)<36.:
			play("piano","Music",[.5,.667,.75,.944,1.][rng.randi()%5],-23.)

func silence():
	for p in pool+loopers.values():
		p.stop()
		p.stream = null
	bank.clear()

func _exit_tree():
	silence()
