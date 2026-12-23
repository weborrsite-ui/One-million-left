extends RefCounted

const START = Vector3(0,0,8.35)
const COUNTER = Vector3(3.47,0,2.59)
const LANES = [-3.15,-.25,2.52]

static func speed(rng,level):
	return rng.randf_range(1.43,1.97)+.074*level

static func points(person):
	var lane = LANES[int(person.seed)%3]
	var result = [Vector3(0,0,2.7),Vector3(0,0,.54),Vector3(lane,0,.54),Vector3(lane,0,-1.7)]
	if person.level>=3 and int(person.seed)%2:
		result.append(Vector3(lane,0,-4.68))
		result.append(Vector3(2.6,0,-4.68))
		lane = 2.6
	result.append_array([Vector3(lane,0,.54),Vector3(1.04,0,.54),Vector3(1.04,0,2.59),COUNTER])
	return result

static func duration(person,rng):
	var total = 0.
	var at = START
	for point in points(person):
		total += point.distance_to(at)
		at = point
	return total/speed(rng,person.level)+1.4+person.mood*.23
