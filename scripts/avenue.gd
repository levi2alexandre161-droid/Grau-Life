extends Node3D
const Art = preload("res://scripts/art.gd")
# Centre of each scoring window, in street coordinates.
const COURSE = [Vector2(2.7,72), Vector2(0,42), Vector2(-2.7,10),
	Vector2(0,-23), Vector2(2.7,-56)]
const WIDTH = 2.25
var active = false
var passed = 0
var stars = 0
var record = 0
var previous = Vector3.ZERO
var gates = []

func _ready():
	visible = false
	for i in COURSE.size():
		var gate = Node3D.new()
		add_child(gate)
		gate.position = Vector3(COURSE[i].x,0,COURSE[i].y)
		gates.append(gate)
		for s in [-1,1]:
			Art.part(gate,Vector3(s*WIDTH,1.9,0),Vector3(.13,3.8,.13),"18ffbd")
			for y in [1,2,3]:
				Art.part(gate,Vector3(s*WIDTH,y,0),Vector3(.2,.24,.2),"172340")
		Art.part(gate,Vector3(0,3.8,0),Vector3(WIDTH*2+.14,.36,.16),"172340")
		Art.part(gate,Vector3(0,.025,0),Vector3(WIDTH*2,.02,.24),"18ffbd")
		var number = Label3D.new()
		gate.add_child(number)
		number.position = Vector3(0,3.8,.1)
		number.font_size = 60
		number.text = "G L    /    0%d" % (i+1)
		number.modulate = Color("43f7cb")

func start(pos):
	active = true
	visible = true
	previous = pos
	stars = 0
	passed = 0
	for gate in gates: gate.visible = true

func stop():
	visible = false
	active = false

func tick(game):
	var pos = game.bike.position
	if passed < COURSE.size():
		var c = COURSE[passed]
		if previous.z > c.y and pos.z <= c.y:
			var x = lerpf(previous.x,pos.x,(previous.z-c.y)/(previous.z-pos.z))
			var inside = absf(x-c.x) <= WIDTH and game.pitch >= 24
			var before = stars
			if inside:
				stars += 1
				if game.balanced(): stars += 1
				if game.style != 0: stars += 1
			gates[passed].visible = false
			passed += 1
			game.stunt_note = ("+%d estrelas" % (stars-before) if inside else "Perdeu o arco") + "   %d / 15" % stars
			game.note_time = .75
	previous = pos
	if passed == COURSE.size() and game.pitch == 0:
		complete(game,true)
	elif pos.z < -104:
		complete(game,false)

func complete(game,landed):
	stop()
	if landed:
		record = maxi(stars,record)
		game.settings.set_value("avenue","best",record)
		game.save_stats()
	else:
		stars = 0
	game.hud.open("Resultado" if landed else "Queda")

func hint(pos):
	if passed == COURSE.size(): return "Solte o grau e pouse!"
	var c = COURSE[passed]
	var delta_x = c.x-pos.x
	var direction = "RETO" if absf(delta_x)<WIDTH*.8 else ("ESQ" if delta_x<0 else "DIR")
	return "%d/5   %s   %d m   •   %d/15" % [passed+1,direction,ceili(pos.z-c.y),stars]
