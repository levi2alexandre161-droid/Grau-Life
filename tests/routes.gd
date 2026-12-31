extends SceneTree

# Drive all jobs via gameplay actions, including cornering and braking.
const STREETS=[
	[Vector2(2.7,-98)],
	[Vector2(2.7,66),Vector2(65,66),Vector2(65,-34)],
	[Vector2(2.7,0),Vector2(-65,0),Vector2(-65,-66),Vector2(1,-66)],
	[Vector2(68,151),Vector2(68,176),Vector2(98,179)]
]

func _initialize():
	call_deferred("run")

func run():
	var game=load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.traffic.enabled=false
	game.traffic.refresh()
	for i in STREETS.size():
		var corners=STREETS[i].duplicate()
		game.career.start(i)
		while game.career.route>=0:
			await physics_frame
			if game.career.route<0: break
			var p=game.bike.position
			var delta=corners[0]-Vector2(p.x,p.z)
			if corners.size()>1 and delta.length()<5.2:
				corners.pop_front()
				delta=corners[0]-Vector2(p.x,p.z)
			var aim=atan2(-delta.x,-delta.y)
			var error=angle_difference(game.bike.rotation.y,aim)
			var stop=corners.size()==1 and delta.length()<4
			for action in ["left","right","brake","gas"]: Input.action_release(action)
			if stop:
				Input.action_press("brake")
			else:
				if game.speed<8.3: Input.action_press("gas")
				if absf(error)>.02:
					Input.action_press("left" if error>0 else "right",minf(1,absf(error)*2.7))
		for action in ["left","right","brake","gas"]: Input.action_release(action)
		var passed=game.career.deliveries==i+1
		print("PASS" if passed else "FAIL"," route ",i," at ",game.bike.position," ",game.career.notice)
		if not passed:
			quit(1)
			return
	quit(0)
