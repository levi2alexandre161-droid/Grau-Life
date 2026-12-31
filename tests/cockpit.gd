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
	var c=game.cockpit
	var r=game.rider
	game.first=true
	await frames(4)
	check(r.kit!=null and not r.limbs[1].visible,"first person head hidden")
	for i in [3,7]:
		var point=r.tips[i].global_position
		check(r.limbs[i].visible and not game.camera.is_position_behind(point) and root.get_visible_rect().has_point(game.camera.unproject_position(point)),"glove visible "+str(i))
		check(point.distance_to(c.bars.global_position)<.46,"hand near grip "+str(i))
	game.speed=10
	c.tick(game)
	check(c.number.text=="036","dashboard km/h")
	game.load_shift=-1
	r.reset_body()
	for i in 15: r.follow(game,.016)
	check(r.inertia.z<-.03,"braking inertia")
	game.ride.impact=1
	r.follow(game,.016)
	check(r.body_velocity.y<0,"landing")
	h.open("Pausa")
	h.select("Ajustar visão")
	h.select("preset1")
	h.select("inc0")
	check(c.width==88 and game.settings.get_value("cockpit","width")==88,"saved field of view")
	for i in 20: h.select("dec1")
	check(c.distance==.6,"near limit")
	h.select("Fechar visão")
	check(h.page=="Pausa","pause restored")
	h.select("Continuar")
	h.touch=false
	var click=InputEventMouseButton.new()
	click.pressed=true
	click.position=Vector2(600,360)
	h._input(click)
	var motion=InputEventMouseMotion.new()
	motion.position=Vector2(780,360)
	h._input(motion)
	check(c.aim.x<0,"drag look")
	click.pressed=false
	h._input(click)
	check(c.aim==Vector2.ZERO,"look released")
	game.first=false
	await frames(3)
	check(r.limbs[1].visible and r.limbs[2].visible,"third person restored")
	h.open("Piloto")
	h.select("Viseira")
	h.select("Pele")
	check(r.closed and r.complexion==1,"custom rider")
	quit(int(failures>0))
