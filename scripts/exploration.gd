extends Node3D

const Art = preload("res://scripts/art.gd")
const SPOTS = [Vector2(2.7,55),Vector2(-3,-44),Vector2(-63,95),
	Vector2(-69,-24),Vector2(69,35),Vector2(63,-94),
	Vector2(33,69),Vector2(-34,3),Vector2(-36,-69)]
var tokens = []
var collected = 0
var count = 0
var best_distance = 0
var game
var clock = 0.0

func setup(owner_game):
	game=owner_game
	collected=game.settings.get_value("tour","flags",0)
	best_distance=game.settings.get_value("tour","distance",0)
	for i in SPOTS.size():
		var token=Node3D.new()
		add_child(token)
		token.position=Vector3(SPOTS[i].x,1.45,SPOTS[i].y)
		tokens.append(token)
		if collected & (1<<i):
			count+=1
			token.hide()
			continue
		var coin=Art.part(token,Vector3.ZERO,Vector3(1.26,.14,1.26),"ffad14",1)
		coin.rotation.x=PI/2
		coin.material_override.emission_enabled=true
		coin.material_override.emission=Color("b05d08")
		for s in [-1,1]:
			var logo=Label3D.new()
			token.add_child(logo)
			logo.text="GL"
			logo.font_size=100
			logo.position.z=s*.08
			logo.rotation.y=PI if s<0 else 0
			logo.modulate=Color("16233a")
			logo.outline_size=0

func tick(dt):
	visible=not game.avenue.active
	if not visible: return
	clock+=dt
	for i in tokens.size():
		var token=tokens[i]
		if not token.visible: continue
		token.rotation.y=clock*1.65
		token.position.y=1.45+.14*sin(clock*3+i)
		var offset=game.bike.position-token.position
		if game.riding() and game.pitch>=24 and Vector2(offset.x,offset.z).length()<2.6:
			token.hide()
			collected |= 1<<i
			count+=1
			game.settings.set_value("tour","flags",collected)
			game.save_stats()
			game.stunt_note="GL   %d / 9"%count if count<9 else "Ouro liberado!"
			game.note_time=1.45

func record(meters):
	if meters>best_distance:
		best_distance=meters
		game.settings.set_value("tour","distance",meters)
