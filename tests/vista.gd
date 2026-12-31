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
	var c=game.career
	var garage=game.garage
	var hud=game.hud
	hud.select("Garagem")
	hud.select("Brasa")
	check(not garage.unlocked and c.credits==250,"reject debt")
	c.credits=1200
	hud.select("Brasa")
	check(garage.model==3 and c.credits==250 and game.max_speed==47,"brasa delivery")
	hud.select("Brasa")
	check(c.credits==250,"one purchase")
	hud.select("Rodas")
	hud.select("Piloto")
	hud.select("pants 2")
	hud.select("shoes 3")
	var cfg=ConfigFile.new()
	cfg.load("user://life.cfg")
	var copy=load("res://scripts/garage.gd").new()
	copy.load_selection(cfg)
	check(copy.model==3 and copy.unlocked and copy.rims==1,"save ownership and rims")
	check(game.rider.pants==2 and cfg.get_value("pilot","shoes")==3,"rider kit")
	hud.select("Jogar")
	Input.action_press("gas")
	await frames(55)
	Input.action_release("gas")
	check(game.speed>8 and game.motor.stream==game.motor.samples[3],"brasa power and sound")
	garage.cycle(game,true)
	c.start(4)
	game.bike.position=c.beacon.position
	c.tick(.02)
	check(c.checkpoint==0,"cannot pass on two wheels")
	c.tick(20)
	check(c.events==0 and c.route<0,"timeout no reward")
	c.start(4)
	Input.action_press("lift")
	for n in 350:
		await physics_frame
		if game.bike.position.x>79.2 or not game.riding(): break
	Input.action_release("lift")
	check(c.checkpoint==2,"both gates on rear wheel")
	print("braking ",game.bike.position," speed ",game.speed)
	Input.action_press("brake")
	await frames(140)
	Input.action_release("brake")
	print("landed ",game.bike.position," ",c.notice)
	check(c.events==1 and c.best_run>0 and c.route==-1,"stop and claim")
	game.city.phase_time=0
	check(game.traffic.distance_to_red(Vector3(20,0,63),Vector3.LEFT)>0,"red approach")
	game.city.phase_time=16
	check(game.traffic.distance_to_red(Vector3(20,0,63),Vector3.LEFT)<0,"green clearance")
	game.bike.position=Vector3(0,0,15)
	game.bike.rotation.y=0
	game.speed=15
	check(game.traffic.crossing_risk(Vector3(10,0,0),Vector3.LEFT*10),"crossing prediction")
	quit(failures)
