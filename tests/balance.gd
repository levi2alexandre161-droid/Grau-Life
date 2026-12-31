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
	var b=g.balance
	check(b.selected==1,"Rua default")
	g.hud.select("Jogar")
	g.traffic.enabled=false
	g.traffic.refresh()
	var angles=[]
	for i in 3:
		g.restart(false)
		g.hud.open("Pausa")
		g.hud.select("assist_"+str(i))
		g.hud.select("Continuar")
		await frames(4)
		Input.action_press("lift")
		await frames(156)
		angles.append(g.pitch)
		print("mode ",i," pitch ",g.pitch," chain ",b.chain)
		check(g.pitch>35 and g.riding() and b.active==i,"lift "+str(i))
		if i==0:
			g.hud.open("Pausa")
			g.hud.select("assist_2")
			check(b.active==0 and b.selected==2,"defer assist")
			g.hud.select("Continuar")
		Input.action_release("lift")
		await frames(3)
		check(g.throttle==0 and g.pitch<angles[i],"release "+str(i))
		await frames(105)
		check(g.pitch==0 and b.last.begins_with(b.NAMES[i]),"landing "+str(i))
	check(absf(angles[0]-54)<1 and b.records[0]>1,"guided stability")
	check(absf(angles[1]-angles[2])>1,"pro response")
	var cfg=ConfigFile.new()
	cfg.load("user://life.cfg")
	var saved=preload("res://scripts/balance.gd").new()
	saved.load_profile(cfg)
	check(saved.selected==2 and saved.records==b.records,"profile persists")
	g.school.start(0)
	await frames(4)
	check(b.mode(g)==1,"standard school physics")
	quit(int(failures>0))
