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
	var g=game
	var door=g.city.workshop
	g.hud.select("Pátio")
	await frames(6)
	check(g.state==g.State.WALK and door.near_gate(g),"start on foot")
	Input.action_press("gas")
	await frames(75)
	Input.action_release("gas")
	check(g.walker.position.z>184 and g.walker.position.z<185,"closed gate blocks player")
	await tap("gate")
	await frames(115)
	check(door.stage==door.Stage.OPEN,"gate opens")
	await tap("gate")
	check(door.stage==door.Stage.OPEN,"anti crush")
	await tap("helmet_toggle")
	await frames(37)
	check(not g.rider.worn and g.rider.gesture>.9 and not g.rider.kit.helmet_root.visible,"take helmet off")
	await frames(40)
	await tap("helmet_toggle")
	await frames(78)
	check(g.rider.worn and g.rider.gesture==0,"put helmet on")
	Input.action_press("gas")
	await frames(68)
	Input.action_release("gas")
	await frames(3)
	check(g.near_bike(),"approach bike")
	g.hud.touch=true
	g.hud.layout()
	var origin=g.walker.position
	var initial=g.camera.position
	look(8,true)
	await frames(24)
	check(g.camera.position.distance_to(initial)>2 and g.walker.position.distance_to(origin)<.03,"orbit on foot without stick")
	look(8,false)
	await frames(8)
	check(absf(g.orbit.x)>1,"stationary orbit retained")
	await tap("mount")
	look(9,true)
	await frames(19)
	check(g.state==g.State.ON and g.orbit.x< -1,"new camera drag while mounting")
	look(9,false)
	await frames(36)
	check(g.riding() and g.rider.worn,"board from garage")
	await frames(315)
	check(door.stage==door.Stage.CLOSED,"auto close")
	g.restart(false)
	g.traffic.enabled=false
	g.traffic.refresh()
	Input.action_press("lift")
	await frames(142)
	check(g.balanced() and g.wheel_shapes[1].position.y>1.1 and absf(g.wheel_shapes[0].position.y-.32)<.02,"wheel collision height")
	for i in [1,2,3,4,5,6,0]:
		g.hud.select("pose_"+str(i))
		await frames(5)
		check(g.style==i,"pose "+str(i))
	var before=g.pitch
	Input.action_press("rear")
	await frames(26)
	check(g.pitch<before-6,"rear brake lowers front")
	Input.action_release("rear")
	Input.action_release("lift")
	g.speed=13
	var start=g.bike.position
	g.crash()
	await frames(12)
	check(g.bike.position.distance_to(start)>.5 and g.rider.bodies.size()==10,"independent slide")
	await frames(290)
	check(g.state==g.State.PAIN,"impact reaction")
	await tap("mount")
	await frames(64)
	check(g.state==g.State.WALK and g.fallen and g.bike.is_inside_tree(),"rise on foot")
	g.walker.position=g.bike.position+g.bike.basis*Vector3(-.95,.03,-.44)
	await frames(6)
	await tap("mount")
	await frames(56)
	check(g.riding() and not g.fallen and absf(g.pivot.rotation.z)<.01,"right fallen bike and ride")
	g.restart(false)
	g.hud.touch=true
	g.hud.stick=false
	g.hud.layout()
	var contacts=[]
	for key in ["gas","lift","right"]:
		var touch=InputEventScreenTouch.new()
		touch.index=contacts.size()
		touch.pressed=true
		touch.position=g.hud.buttons[key][0]
		contacts.append(touch)
		g.hud._input(touch)
	await frames(39)
	check(g.steer>.6 and g.speed>3 and g.pitch>0,"three fingers accelerate lift turn")
	for touch in contacts:
		touch.pressed=false
		g.hud._input(touch)
	check(g.hud.fingers.is_empty() and not Input.is_action_pressed("gas"),"three touches released")
	print("FINAL ",failures)
	quit(int(failures>0))

func tap(action):
	Input.action_press(action)
	await frames(2)
	Input.action_release(action)
	await frames(2)

func look(id,down):
	var h=game.hud
	var event=InputEventScreenTouch.new()
	event.index=id
	event.position=h.size*.5
	event.pressed=down
	h._input(event)
	if down:
		var drag=InputEventScreenDrag.new()
		drag.index=id
		drag.position=event.position+Vector2(h.size.x*.24,0)
		h._input(drag)
