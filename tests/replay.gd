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
	var r=game.replay
	game.traffic.enabled=false
	game.traffic.refresh()
	await frames(25)
	check(game.rider.support>.98,"foot down")
	Input.action_press("lift")
	await frames(112)
	check(game.rider.support<.02,"foot on peg")
	Input.action_release("lift")
	await frames(108)
	check(r.clip.size()>60 and r.peak>40 and r.clip.back()[2]==0,"clip includes landing")
	check(r.balanced_time>0 and r.balanced_time<=r.duration and r.meters>3,"balance stats")
	var original=game.bike.transform
	var balance=game.career.credits
	h.open("Pausa")
	h.select("Replay")
	for i in 4: await process_frame
	check(h.page=="Replay" and paused and r.camera.current and not game.bike.visible,"independent replay")
	check(r.time>0 and r.rig.position.distance_to(original.origin)>3,"rewind")
	h.select("Rodar")
	var t=r.time
	for i in 3: await process_frame
	check(r.time==t,"freeze")
	h.select("Ângulo")
	h.select("Ritmo")
	check(r.view==1 and r.rate==1,"speed and camera")
	var e=InputEventScreenTouch.new()
	e.pressed=true
	e.position=Vector2(h.size.x*.5,h.size.y-137)
	h._input(e)
	e.pressed=false
	h._input(e)
	r.view=0
	r.update(game,0)
	var contact=r.camera.unproject_position(r.rig.position)
	check(contact.y<h.size.y-197 and contact.y>0,"rear tyre clears controls")
	check(absf(r.time/(r.clip.size()-1)-.5)<.01,"scrub")
	h.select("Ângulo")
	h.select("Rodar")
	for i in r.clip.size(): await process_frame
	check(not r.playing and r.time==r.clip.size()-1,"stops at end")
	h.select("Fechar")
	await process_frame
	check(h.page=="Pausa" and game.bike.visible and game.camera.current and game.bike.transform==original and game.career.credits==balance,"restore game")
	h.quality=1
	h.select("Qualidade")
	check(not game.city.sun.shadow_enabled and is_equal_approx(game.get_viewport().scaling_3d_scale,.66),"light quality")
	h.select("Qualidade")
	check(game.city.sun.shadow_enabled and game.get_viewport().scaling_3d_scale==1,"restore shadows")
	h.select("Continuar")
	h.select("Rever")
	await process_frame
	h.select("Fechar")
	await process_frame
	check(not paused and h.page=="" and game.camera.current,"shortcut resumes")
	game.restart(false)
	var saved=r.clip.size()
	Input.action_press("lift")
	Input.action_press("back")
	await frames(105)
	Input.action_release("lift")
	Input.action_release("back")
	check(r.clip.size()==saved and not game.riding(),"failed run keeps last landing")
	quit(failures)
