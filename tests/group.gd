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
	var peer=load("res://scenes/main.tscn").instantiate()
	root.add_child(peer)
	peer.hud.select("Jogar")
	peer.bike.position.z-=10
	for g in [game,peer]: g.group.join("ws://127.0.0.1:8096","teste")
	await frames(70)
	check(game.group.bikes.size()==1 and peer.group.bikes.size()==1,"two players")
	check(game.group.remaining>0 and game.group.round_scores.size()==2,"shared clock")
	check(game.group.bikes.values()[0].get_child(0).get_child(-1).jacket==peer.rider.jacket,"outfit sync")
	peer.group.best=3.2
	await frames(30)
	check("3.2s" in game.group.info,"best time")
	peer.queue_free()
	await frames(40)
	check(game.group.bikes.is_empty(),"leave")
	quit(failures)
