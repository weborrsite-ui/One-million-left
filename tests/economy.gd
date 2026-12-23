extends SceneTree
const Run = preload("res://game/run.gd")
const E = Run.Economy
func _initialize():
	var trials = 80
	for miss_rate in [.003,.01]:
		var duration = 0.
		var sales = 0.
		var wins = 0
		var visits = 0
		var plan = E.UPGRADE.keys()
		for trial in trials:
			var run = Run.new()
			run.start({},trial+83)
			var r = RandomNumberGenerator.new()
			r.seed = trial+96
			var seconds = 0.
			var examine = r.randf_range(7.,13.)
			while run.active() and run.s.visits<4000:
				var s = run.s
				if s.bought.size()<plan.size() and run.buy(plan[s.bought.size()]):
					seconds += 15.
				if s.dirt>=5:
					s.dirt = 0
					seconds += 5.
				if s.stock==0:
					run.restock()
					seconds += 9.
				run.spawn()
				s.customer.ready = true
				var defend = r.randf()>miss_rate if s.customer.id>=0 else r.randf()<.004
				var route = 16.4 + (2.9 if run.level()>=3 and int(s.customer.seed)%2 else 0.)
				seconds += s.gap+route/(1.24+.055*run.level())+1.97+examine
				run.decide(defend)
				if s.summary:
					s.summary = false
					seconds += 13.
			if run.s.million:
				assert(run.s.bought.size()==21)
				duration += seconds
				visits += run.s.visits
				sales += float(run.s.sales)/run.s.earned
				wins += 1
		print("miss=",miss_rate," wins=",wins,"/",trials," hours=",duration/maxi(1,wins)/3600.," visits=",visits/maxi(1,wins)," sale share=",sales/maxi(1,wins))
	quit()
