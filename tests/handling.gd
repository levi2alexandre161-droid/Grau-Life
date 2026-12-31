extends SceneTree
var failures=0
var game

func _initialize():
	call_deferred("run")

func check(ok,title):
	if not ok: failures+=1
	print("PASS " if ok else "FAIL ",title)

func frames(n):
	for i in n: await physics_frame

func run():
	game=load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.hud.select("Jogar")
	await frames(3)
	check(game.traffic.cars.size()==12,"both traffic lanes")
	var a=game.traffic
	var distance=a.travel[6]
	a.travel[6]=4*a.INNER-15
	check(a.lane(6).basis.z.dot(a.route(15).basis.z)<-.99,"opposite direction")
	a.travel[6]=distance
	game.hud.touch=true
	game.hud.layout()
	check(not game.hud.buttons.has("trick"),"contextual buttons")
	Input.action_press("gas")
	await frames(4)
	check(game.ride.power>0 and game.ride.power<1,"throttle ramp")
	await frames(67)
	Input.action_release("gas")
	Input.action_press("right")
	await frames(10)
	check(game.ride.roll<0 and game.ride.fork_angle<0 and game.rider.lean<0,"bank into turn")
	var low=absf(game.ride.yaw_rate)
	game.restart(false)
	game.speed=33
	await frames(10)
	check(absf(game.ride.yaw_rate)<low and absf(game.ride.yaw_rate*game.speed)<15,"limited high speed corner")
	Input.action_release("right")
	game.restart(false)
	game.hud.layout()
	var touch=InputEventScreenTouch.new()
	touch.index=1
	touch.position=game.hud.buttons.lift[0]
	touch.pressed=true
	game.hud._input(touch)
	await frames(135)
	game.hud.layout()
	check(game.hud.buttons.has("trick") and game.balanced(),"assisted wheelie")
	check(game.ride.front_speed<game.speed*.5,"unloaded tyre coasts")
	check(game.rider.get_bone_global_pose(1).basis.y.dot(Vector3.UP)<.9,"head compensation")
	var drag=InputEventScreenDrag.new()
	drag.index=1
	drag.position=touch.position+Vector2.DOWN*50
	game.hud._input(drag)
	var high=game.pitch
	await frames(22)
	check(game.hud.trim<0 and game.pitch<high-2,"single finger lowers pitch")
	touch.pressed=false
	game.hud._input(touch)
	check(is_zero_approx(game.hud.trim),"release clears trim")
	var max_impact=0.0
	var dive=0.0
	for i in 90: # Antes de alcançar a lombada da avenida.
		await physics_frame
		max_impact=maxf(max_impact,game.ride.impact)
		dive=maxf(dive,game.compression.x)
	check(max_impact>.1 and dive>.01 and game.pitch==0,"damped touchdown")
	check(absf(game.compression.x)<.01,"settled front spring")
	game.restart(false)
	game.speed=6
	Input.action_press("brake")
	await frames(60)
	check(game.speed==0 and game.ride.reverse==0,"brake holds at stop")
	Input.action_release("brake")
	await frames(9)
	Input.action_press("brake")
	await frames(12)
	check(game.ride.reverse>0,"deliberate reverse")
	Input.action_release("brake")
	quit(failures)
