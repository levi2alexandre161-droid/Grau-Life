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
	var h=game.hud
	var t=game.school
	var balance=game.career.credits
	game.career.boost=90
	game.group.best=1.5
	h.select("Menu inicial")
	h.select("Escola")
	check(paused and h.page=="Escola","school menu")
	for i in 4:
		h.select("Aula "+str(i))
		await frames(3)
		check(t.active and t.lesson==i and game.bike.position.distance_to(t.START)<.1 and not game.traffic.cars[0].visible,"isolated start "+str(i))
		Input.action_press("lift")
		if i==0: await frames(85)
		elif i==1: await frames(255)
		elif i==2:
			await frames(130)
			Input.action_press("trick")
			await frames(3)
			Input.action_release("trick")
			await frames(34)
		else:
			for step in 255:
				if t.progress_m>=45: break
				await physics_frame
		Input.action_release("lift")
		await frames(180)
		print(i," ",t.verdict," ",t.peak," ",t.longest," ",t.poses," ",t.progress_m," ",t.impact)
		check(paused and h.page=="Boletim" and t.success and t.cleared&(1<<i),"pass lesson "+str(i))
		if i==0:
			h.select("Replay")
			await process_frame
			check(h.page=="Replay" and game.replay.camera.current,"lesson replay")
			h.select("Fechar")
			await process_frame
			check(h.page=="Boletim","return to results")
		h.select("Escola")
	var cfg=ConfigFile.new()
	cfg.load("user://life.cfg")
	check(cfg.get_value("school","cleared",0)==15,"badges persist")
	check(game.career.credits==balance and game.career.boost==90 and game.best_time==0 and game.group.best==1.5,"separate records")
	t.start(3)
	Input.action_press("lift")
	await frames(60)
	Input.action_release("lift")
	await frames(180)
	check(h.page=="Boletim" and not t.success and t.verdict=="Pouso cedo","short landing")
	h.select("Repetir aula")
	Input.action_press("lift")
	Input.action_press("back")
	await frames(175)
	Input.action_release("lift")
	Input.action_release("back")
	check(t.verdict=="Queda" and h.page=="Boletim" and not t.success,"overbalance report")
	h.select("Repetir aula")
	await frames(2)
	check(game.riding() and game.rider.bodies.is_empty(),"retry after crash")
	game.bike.position.x+=7.5
	await frames(6)
	check(h.page=="Boletim" and t.verdict=="Fora da pista","lane limit")
	h.select("Menu inicial")
	h.select("Jogar")
	await frames(3)
	check(not t.active and game.traffic.cars[0].visible and game.bike.position.distance_to(game.SPAWN)<1,"back to city")
	h.open("Pausa")
	h.select("Configurações")
	h.select("Diagnóstico")
	cfg.load("user://life.cfg")
	check(h.diagnostics and cfg.get_value("ui","diagnostics",false),"local diagnostics")
	h.select("Voltar")
	h.select("Continuar")
	await frames(8)
	check(h.last_frame>0,"live frame sample")
	quit(failures)
