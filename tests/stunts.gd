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
	Input.action_press("clutch")
	await frames(10)
	Input.action_press("gas")
	var limited=false
	for i in 66:
		await physics_frame
		limited=limited or game.ride.cut
	check(game.speed==0 and limited,"clutch and limiter")
	Input.action_release("clutch")
	await frames(10)
	check(game.speed>0 and game.ride.surge>0,"clutch release")
	await frames(90)
	check(game.ride.gear>0,"upshift")
	Input.action_release("gas")
	Input.action_press("brake")
	Input.action_press("bounce")
	await frames(20)
	check(game.ride.rl>12 and game.pivot.position.y>.25,"RL")
	Input.action_release("brake")
	Input.action_release("bounce")
	await frames(55)
	check(game.ride.rl<1,"RL landing")
	game.restart(false)
	Input.action_press("lift")
	await frames(120)
	Input.action_press("bounce")
	for i in [5,6]:
		Input.action_press("trick")
		await frames(3)
		Input.action_release("trick")
		await frames(29)
		check(game.style==i and game.combo.has(i),"pose "+game.POSES[i])
	Input.action_release("bounce")
	Input.action_press("rear")
	var high=game.pitch
	await frames(32)
	check(game.pitch<high-5 and game.ride.rear>.9,"rear brake")
	Input.action_release("rear")
	Input.action_release("lift")
	check(game.city.walkers.size()==12,"sidewalks")
	game.restart(false)
	game.bike.position=Vector3(-14,.015,162)
	var balance=game.career.credits
	game.hud.select("Loja")
	check(game.career.boost==90 and game.career.credits==balance-10,"fuel")
	game.hud.select("Loja")
	check(game.career.credits==balance-10,"no duplicate fuel charge")
	game.hud.select("Partir • Vila Sul")
	Input.action_press("gas")
	await frames(125)
	Input.action_release("gas")
	check(game.bike.position.z>140 and game.riding(),"south corridor")
	quit(failures)
