extends SceneTree
const Route = preload("res://game/route.gd")
const Run = preload("res://game/run.gd")

func _initialize():
	var trials = 80
	for miss_rate in [.003,.01]:
		var duration = 0.
		var sales = 0.
		var wins = 0
		var visits = 0
		for trial in trials:
			var run = Run.new()
			run.start({},trial+83)
			run.switch_on()
			run.take_broom()
			for i in Run.MUD.size(): run.sweep(i)
			run.read_note()
			run.reached_till()
			var r = RandomNumberGenerator.new()
			r.seed = trial+96
			var seconds = 62.
			var examine = r.randf_range(8.,13.)
			while run.active() and run.s.visits<4000:
				var s = run.s
				run.spawn()
				s.customer.ready = true
				var shot = r.randf()>miss_rate if s.customer.id>=0 else r.randf()<.004
				seconds += s.gap+Route.duration(s.customer,r)+examine
				if shot:
					s.equipped = true
					run.shoot()
					seconds += 1.65
				else:
					for i in s.customer.items.size():
						run.scan(i)
						seconds += 1.6
				if s.summary:
					s.summary = false
					seconds += 13.
			if run.s.million:
				duration += seconds
				visits += run.s.visits
				sales += float(run.s.sales)/run.s.earned
				wins += 1
		var hours = duration/maxi(1,wins)/3600.
		print("miss=",miss_rate," wins=",wins,"/",trials," hours=",hours," visits=",visits/maxi(1,wins)," sale share=",sales/maxi(1,wins))
		if wins==0 or hours<8 or hours>10:
			quit(1)
			return
	quit()
