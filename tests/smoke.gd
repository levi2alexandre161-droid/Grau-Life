extends SceneTree
var g
var errors=0
func _initialize():
	call_deferred("run")

func check(ok,title):
	print("PASS " if ok else "FAIL ",title)
	if not ok: errors+=1

func frames(n):
	for i in n: await physics_frame

func press(a,n=2):
	Input.action_press(a)
	await frames(n)
	Input.action_release(a)
	await frames(2)

func finger(i,a,down):
	var e=InputEventScreenTouch.new()
	e.position=g.hud.buttons[a][0]
	e.index=i
	e.pressed=down
	g.hud._input(e)

func run():
	g=load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	g.hud.select("Garagem")
	check(g.hud.page=="Garagem" and not g.rider.visible and paused,"garage preview")
	g.garage.model=0
	g.hud.select("Trocar moto")
	check(g.garage.model==1 and g.max_speed==32 and g.pivot.get_child_count()==3,"street bike")
	g.hud.select("Cor 3")
	check(g.garage.paint==3 and g.wheels[0].get_child(1).material_override.albedo_color==Color("9556ff"),"paint and rims")
	g.hud.select("Trocar moto")
	check(g.garage.model==2 and g.max_speed==38 and g.wheels.size()==2,"trail bike")
	var saved=ConfigFile.new()
	saved.load("user://life.cfg")
	var garage=preload("res://scripts/garage.gd").new()
	garage.load_selection(saved)
	check(garage.model==2 and garage.paint==3,"garage persistence")
	g.hud.select("Trocar moto")
	g.hud.select("Cor 0")
	g.hud.select("Jogar")
	await frames(4)
	check(g.garage.model==0 and g.rider.visible and not paused and g.max_speed==43,"return to sport")
	check(g.clear_at(g.bike.position,g.bike_shape),"spawn")
	await press("cam")
	check(g.first and not g.rider.limbs[1].visible,"FP")
	await press("cam")
	check(not g.first,"TP")
	await press("bounce",17)
	check(g.compression.y>.05,"molejo")
	await press("mount",65)
	check(g.state==g.State.WALK,"dismount")
	Input.action_press("sprint")
	await press("gas",6)
	Input.action_release("sprint")
	check(g.walker.position.z<95.4,"walk/run")
	await press("jump")
	check(g.state==g.State.JUMP,"jump")
	await frames(50)
	await press("mount",60)
	check(g.riding(),"mount")
	g.hud.layout()
	var roads=g.hud.street_offsets()
	finger(1,"gas",true)
	await frames(62)
	finger(2,"lift",true)
	await frames(100)
	print(g.speed," ",g.pitch," ",g.bike.position)
	check(g.speed>14 and g.pitch>42 and g.timer>1,"touch gas + lift")
	check(g.hud.street_offsets()[2].y>roads[2].y+20,"minimap scroll")
	check(g.wheels[0].rotation.x!=0 and g.wheels[1].global_position.y>1,"rotating wheels + raised front")
	await press("trick",21)
	check(g.style==1 and g.rider.stand>.9,"standing")
	await press("trick",21)
	check(g.style==2 and g.rider.side>.9,"side")
	await press("trick")
	check(g.style==0,"sit")
	finger(2,"lift",false)
	finger(1,"gas",false)
	await press("brake",46)
	check(g.speed<17 and g.best_score>0 and g.timer==0,"brake + score")
	await press("left",10)
	check(g.bike.rotation.y>.04,"turn")
	g.safe=g.SPAWN
	g.safe_yaw=0
	g.recover()
	g.bike.position.z=38
	g.speed=11
	await frames(29)
	check(g.compression.y>.01,"bump")
	g.recover()
	Input.action_press("gas")
	Input.action_press("lift")
	Input.action_press("back")
	await frames(105)
	for a in ["gas","lift","back"]: Input.action_release(a)
	check(g.rider.bodies.size()==10,"overbalance ragdoll")
	await frames(300)
	print("post crash ",g.state)
	check(g.state==g.State.PAIN,"settled")
	await press("reset",70)
	check(g.riding() and g.clear_at(g.bike.position,g.bike_shape),"recovery")
	g.safe=g.SPAWN
	g.safe_yaw=0
	g.recover()
	await press("gas",620)
	print(g.state," ",g.bike.position)
	check(g.bike.position.z< -112 and not g.riding(),"full central avenue + impact")
	await frames(150)
	await press("reset",65)
	check(g.riding(),"impact recovery")
	g.hud.open("Pausa")
	var last=g.bike.position
	await press("gas",5)
	check(g.bike.position==last and paused,"pause")
	g.hud.open("")
	g.hud.select("Desafio da Avenida")
	check(g.hud.page=="Avenida","challenge briefing")
	g.hud.select("Largar")
	g.hud.layout()
	check("24 m" in g.avenue.hint(g.bike.position) and not g.hud.buttons.has("mount"),"positive gate distance and challenge controls")
	check(g.avenue.active and g.avenue.visible and g.motor.stream.data.size()==8820,"gates + engine sample")
	Input.action_press("gas")
	Input.action_press("lift")
	for i in 650:
		await physics_frame
		if i==155: Input.action_press("trick")
		if i==158: Input.action_release("trick")
		Input.action_release("left")
		Input.action_release("right")
		if g.avenue.passed==5: break
		var target=g.avenue.COURSE[g.avenue.passed].x
		var error=target-g.bike.position.x
		if absf(error)>1.2: Input.action_press("right" if error>0 else "left")
	check(g.avenue.passed==5 and g.avenue.stars>=10 and g.multiplier>1,"slalom with trick + balance")
	print("Stars ",g.avenue.stars)
	Input.action_release("lift")
	Input.action_release("gas")
	await press("brake",80)
	check(g.hud.page=="Resultado" and g.avenue.record>=10,"landing and record")
	g.hud.select("Tentar de novo")
	check(g.avenue.stars==0 and g.avenue.active and g.bike.position==g.SPAWN,"quick retry")
	await press("gas",600)
	check(g.hud.page=="Resultado" and g.avenue.stars==0,"no wheelie no stars")
	g.hud.select("Tentar de novo")
	for action in ["gas","lift","back"]: Input.action_press(action)
	await frames(400)
	for action in ["gas","lift","back"]: Input.action_release(action)
	check(g.hud.page=="Queda" and g.avenue.stars==0,"challenge crash")
	g.hud.select("Passeio livre")
	check(not paused and not g.avenue.visible and g.riding(),"exit challenge")
	quit(errors)
