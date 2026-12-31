extends RefCounted
const Art = preload("res://scripts/art.gd")
const MODELS = ["Vértice 600","Rua 250","Trilha 450","Brasa 900"]
const COLORS = ["Laranja","Oceano","Limão","Violeta","Neve","Cereja","Ouro"]
const PALETTE = ["ff5029","0789ed","adf715","9556ff","eaf5ff","e01846","ffd02b"]
const NOTES = ["Velocidade final","Agilidade nas curvas","Arrancada rápida","Torque alto • bicilíndrica"]
const TOP = [43.0,32.0,38.0,47.0]
const ACCEL = [11.0,10.2,12.6,13.2]
const TURN = [1.0,1.23,1.1,.93]
const MASS=[265.0,218.0,230.0,289.0]
const PRICE=950
var unlocked=false
var rims=0
var model = 0
var paint = 0

func load_selection(cfg):
	unlocked=cfg.get_value("garage","brasa",false)
	rims=clampi(cfg.get_value("garage","rims",0),0,6)
	model=clampi(cfg.get_value("garage","model",0),0,3 if unlocked else 2)
	paint=clampi(cfg.get_value("garage","paint",0),0,PALETTE.size()-1)

func available(game):
	return 7 if game.tour.count==9 else 6

func equip(game):
	paint=clampi(paint,0,available(game)-1)
	for old in game.pivot.get_children():
		game.pivot.remove_child(old)
		old.queue_free()
	var parts=Art.bike(game.pivot,model,Color(PALETTE[paint]))
	game.frame=parts[0]
	game.wheels=parts[1]
	game.max_speed=TOP[model]
	game.cockpit.build(game.frame,game.wheels,Color(PALETTE[paint]),model)
	for wheel in game.wheels:
		if rims>0: wheel.get_child(1).material_override.albedo_color=Color(PALETTE[rims-1])
	accessories(game.frame,game.career.has(3),game.career.has(4))

func accessories(frame,exhaust,neon):
	if exhaust:
		for side in [-1,1]:
			Art.part(frame,Vector3(.24*side,.47,-.09),Vector3(.155,.55,.155),"252438",1).rotation.x=1.28
			Art.part(frame,Vector3(.24*side,.55,.18),Vector3(.16,.045,.16),"fc6432",1).rotation.x=1.28
	if neon:
		var glow=OmniLight3D.new()
		frame.add_child(glow)
		glow.position=Vector3(0,.21,-.68)
		glow.light_color=Color("12ffda")
		glow.omni_range=1.7
		glow.light_energy=2.6
		glow.omni_attenuation=.6

func cycle(game,change_model,selected=-1):
	if change_model: model=(model+1)%(4 if unlocked else 3)
	elif selected>=0: paint=selected
	else: paint=(paint+1)%available(game)
	equip(game)
	game.settings.set_value("garage","model",model)
	game.settings.set_value("garage","paint",paint)
	game.save_stats()

func buy(game):
	if unlocked or game.career.credits<PRICE: return false
	game.career.credits-=PRICE
	unlocked=true
	model=3
	game.settings.set_value("garage","brasa",true)
	game.settings.set_value("garage","model",model)
	game.career.save()
	equip(game)
	return true
