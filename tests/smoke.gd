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
	g.hud.select("Piloto")
	check(g.rider.visible and g.hud.page=="Piloto","outfit preview")
	g.hud.select("helmet 4")
	g.hud.select("jacket 3")
	var outfit=ConfigFile.new()
	outfit.load("user://life.cfg")
	check(g.rider.helmet==4 and outfit.get_value("pilot","jacket")==3,"saved outfit")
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
	await press("trick",17)
	check(g.style==3 and g.rider.salute>.9,"one hand")
	await press("trick",17)
	check(g.style==4 and g.rider.wings>.9,"wings")
	await press("trick")
	check(g.style==0,"sit")
	check(g.combo.size()==5 and g.combo_bonus()==1000,"five distinct poses")
	await frames(19)
	check(g.combo.size()==5,"no repeat bonus")
	finger(2,"lift",false)
	finger(1,"gas",false)
	var pre_brake=g.speed
	await press("brake",46)
	check(g.best_combo==5 and g.combo.is_empty() and g.best_score>=1000,"combo landing")
	check(g.speed<pre_brake-12 and g.best_score>0 and g.timer==0,"brake + score")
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
	# Isolate the end wall from crossing cars. Traffic impacts are exercised below.
	g.traffic.enabled=false
	g.traffic.refresh()
	await press("gas",620)
	print(g.state," ",g.bike.position)
	check(g.bike.position.z< -112 and not g.riding(),"full central avenue + impact")
	await frames(150)
	await press("reset",65)
	check(g.riding(),"impact recovery")
	g.traffic.enabled=true
	g.traffic.refresh()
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
	check(not g.traffic.cars[0].visible and g.traffic.cars[0].collision_layer==0,"challenge road clear")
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
	g.hud.layout()
	finger(0,"lift",true)
	finger(0,"lift",false)
	await frames(72)
	check(g.speed==0 and g.pitch==0 and g.throttle==0,"instant tap does not launch")
	finger(0,"lift",true)
	await frames(49)
	var peak_speed=g.speed
	var peak_pitch=g.pitch
	finger(0,"lift",false)
	await frames(3)
	check(peak_pitch>0 and g.pitch<peak_pitch and g.speed<peak_speed and g.throttle==0,"release cuts drive and lowers front")
	await frames(90)
	check(g.pitch==0 and g.speed<peak_speed,"short hold lands")
	g.restart(false)
	finger(0,"lift",true)
	await frames(128)
	check(g.pitch>45 and g.speed>12 and not Input.is_action_pressed("gas"),"hold lift only")
	finger(1,"brake",true)
	await frames(74)
	check(g.speed==0 and g.throttle==0 and g.pitch==0,"brake wins")
	finger(1,"brake",false)
	await frames(18)
	check(g.speed==0 and g.lift_locked,"no automatic relaunch after brake")
	finger(0,"lift",false)
	await frames(2)
	g.restart(false) # Testar a partida pelo teclado na mesma posição do toque.
	Input.action_press("lift")
	await frames(80)
	check(g.pitch>30 and g.speed>8,"keyboard lift alone")
	g.hud.open("Pausa")
	Input.action_release("lift")
	g.hud.select("Continuar")
	check(not g.lifting and g.throttle==0,"pause cancels auto throttle")
	g.restart(false)
	g.city.mode=3
	g.city.update_light()
	check(g.city.bulbs.visible and g.city.lamp.visible,"night lights")
	g.city.mode=1
	g.city.update_light()
	check(not g.city.lamp.visible and not g.city.bulbs.visible,"day lights")
	g.city.mode=0
	g.city.clock=.499
	g.city._process(.3)
	check(g.city.lamp.visible,"day night transition")
	for token in g.tour.tokens: token.show()
	g.tour.count=0
	g.tour.collected=0
	for i in g.tour.SPOTS.size():
		var pos=g.tour.SPOTS[i]
		g.bike.position=Vector3(pos.x,.015,pos.y)
		check(g.clear_at(g.bike.position,g.bike_shape),"medal road "+str(i))
		g.pitch=0
		g.tour.tick(.016)
		if g.tour.count!=i: errors+=1
		g.pitch=35
		g.tour.tick(.016)
		g.tour.tick(.016)
	check(g.tour.count==9 and g.tour.collected==511,"unique medal collection")
	g.garage.cycle(g,false,6)
	check(g.garage.paint==6 and g.garage.available(g)==7,"gold unlock")
	saved.load("user://life.cfg")
	check(saved.get_value("tour","flags",0)==511 and saved.get_value("tour","distance",0)>0,"medal and distance saves")
	g.restart(false)
	var car=g.traffic.cars[0]
	var before=car.position
	await frames(12)
	check(car.visible and before.distance_to(car.position)>1,"traffic moves")
	g.hud.select("Trânsito")
	check(car.collision_layer==0 and not car.visible,"traffic disabled")
	g.hud.select("Trânsito")
	check(car.collision_layer==1 and car.visible,"traffic enabled")
	var road_clear=true
	for i in 540:
		var t=g.traffic.route(i)
		g.bike.rotation.y=t.basis.get_euler().y
		if not g.clear_at(t.origin+Vector3.UP*.015,g.bike_shape) and not g.traffic.occupied(t.origin):
			road_clear=false
	check(road_clear,"outer ring clearance")
	g.traffic.travel[0]=20.0
	car.transform=g.traffic.route(20)
	g.bike.rotation.y=0
	g.bike.position=car.position+Vector3(0,.015,-5)
	before=car.position
	await frames(15)
	check(car.position.distance_to(before)<.01,"car yields to stopped bike")
	g.safe=car.position+Vector3.UP*.015
	g.recover()
	check(g.bike.position==g.SPAWN,"occupied recovery fallback")
	g.bike.position=car.position+Vector3(0,.015,-7)
	g.bike.rotation.y=PI
	g.speed=19
	await frames(18)
	check(g.rider.bodies.size()==10,"vehicle collision ragdoll")
	g.restart(false)
	var c=g.career
	var homes=g.homes
	var cash=c.credits
	c.landing(31,3,600)
	var first_pay=c.credits-cash
	c.landing(31,3,600)
	check(c.credits-cash-first_pay==50,"repeat landing no duplicated goals")
	c.credits=250
	check(c.modify(0) and c.credits==0 and c.has(0),"buy injection")
	check(not c.modify(1) and not c.has(1) and c.credits==0,"reject overdraft")
	await press("gas",45)
	var tuned=g.speed
	g.restart(false)
	c.modify(0)
	await press("gas",45)
	check(tuned>g.speed+0.5 and c.credits==0,"upgrade performance and free toggle")
	g.restart(false)
	check(not homes.choose(2) and homes.index==0,"reject unaffordable house")
	c.credits=2400
	for i in range(1,5): c.modify(i)
	check(c.installed==30 and g.frame.get_child(-1) is OmniLight3D,"workshop equipment")
	for i in 3:
		homes.choose(i)
		homes.enter()
		await frames(6)
		check(homes.inside and g.walker.is_on_floor() and homes.room.visible,"enter "+homes.NAMES[i])
		await press("gas",10)
		check(g.walker.position.z<1.8,"walk inside "+homes.NAMES[i])
		await press("mount",2)
		check(not homes.inside and g.riding() and g.bike.position.distance_to(homes.DOORS[i])<.1 and g.clear_at(g.bike.position,g.bike_shape),"exit "+homes.NAMES[i])
	saved.load("user://life.cfg")
	check(saved.get_value("homes","owned",0)==7 and saved.get_value("career","installed",0)==30,"save properties and mods")
	g.traffic.enabled=false
	g.traffic.refresh()
	c.start(0)
	await press("gas",300)
	for i in 400:
		if g.bike.position.z+98 < g.speed*g.speed/44.0+1: break
		await physics_frame
	await press("brake",130)
	check(c.deliveries==1 and homes.markers.visible and c.route<0 and not c.beacon.visible,"ride first route and stop")
	for i in [1,2]:
		c.start(i)
		if homes.markers.visible: errors+=1
		for spot in c.ROUTES[i]:
			g.bike.position=spot+Vector3.UP*.015
			c.tick(.016)
		check(homes.markers.visible and c.route<0 and c.deliveries==i+1,"delivery sequence "+str(i))
	c.start(1)
	c.tick(45)
	check(c.route<0 and c.deliveries==3,"delivery timeout")
	c.start(2)
	g.crash()
	check(c.route<0 and not c.beacon.visible,"delivery loss")
	g.restart(false)
	quit(errors)
