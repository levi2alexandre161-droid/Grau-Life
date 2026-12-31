extends RefCounted
const Art = preload("res://scripts/art.gd")
const MODELS = ["Vértice 600","Rua 250","Trilha 450"]
const COLORS = ["Laranja","Oceano","Limão","Violeta","Neve","Cereja","Ouro"]
const PALETTE = ["ff5029","0789ed","adf715","9556ff","eaf5ff","e01846","ffd02b"]
const NOTES = ["Velocidade final","Agilidade nas curvas","Arrancada rápida"]
const TOP = [43.0,32.0,38.0]
const ACCEL = [11.0,10.2,12.6]
const TURN = [1.0,1.23,1.1]
var model = 0
var paint = 0

func load_selection(cfg):
	model=clampi(cfg.get_value("garage","model",0),0,MODELS.size()-1)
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
	if game.career.has(3):
		for side in [-1,1]:
			Art.part(game.frame,Vector3(.24*side,.47,-.09),Vector3(.155,.55,.155),"252438",1).rotation.x=1.28
			Art.part(game.frame,Vector3(.24*side,.55,.18),Vector3(.16,.045,.16),"fc6432",1).rotation.x=1.28
	if game.career.has(4):
		var glow=OmniLight3D.new()
		game.frame.add_child(glow)
		glow.position=Vector3(0,.21,-.68)
		glow.light_color=Color("12ffda")
		glow.omni_range=1.7
		glow.light_energy=2.6
		glow.omni_attenuation=.6

func cycle(game,change_model,selected=-1):
	if change_model: model=(model+1)%MODELS.size()
	elif selected>=0: paint=selected
	else: paint=(paint+1)%available(game)
	equip(game)
	game.settings.set_value("garage","model",model)
	game.settings.set_value("garage","paint",paint)
	game.save_stats()
