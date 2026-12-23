extends RefCounted
const Economy = preload("res://game/economy_config.gd")

static func evaluate(s):
	if s.lives<=0:
		s.status = "lost"
	elif s.cash>=Economy.GOAL and not s.million:
		s.million = true
		s.status = "clinic"

static func choose(s,stay):
	if s.status=="clinic":
		s.status = "endless" if stay else "left"
