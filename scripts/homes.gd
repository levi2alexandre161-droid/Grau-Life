extends Node3D

const Art=preload("res://scripts/art.gd")
const NAMES=["Vila Central","Casa Oeste","Loft Norte"]
const COST=[0,480,850]
const DOORS=[Vector3(2.7,.015,96),Vector3(-39,.015,3),Vector3(-2.7,.015,-101)]
const ACCENT=["22d9b4","ff8438","ba83ff"]
const ROOM=Vector3(0,-40,0)
var game
var index=0
var owned=1
var inside=false
var room=StaticBody3D.new()
var accents=[]
var signs=[]
var markers=Node3D.new()

func block(p,s,c,solid=true):
	var mesh=Art.part(room,p,s,c)
	if solid: Art.collider(room,p,s)
	if c=="22d9b4": accents.append(mesh)
	return mesh

func setup(g):
	game=g
	owned=g.settings.get_value("homes","owned",1)|1
	index=clampi(g.settings.get_value("homes","active",0),0,2)
	if not owns(index): index=0
	add_child(markers)
	for i in 3:
		var p=DOORS[i]
		var sign=Label3D.new()
		markers.add_child(sign)
		sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		sign.font_size=65
		sign.pixel_size=.009
		sign.visibility_range_begin=10
		sign.visibility_range_end=56
		sign.position=p+Vector3.UP*3.4
		sign.text=NAMES[i]
		sign.modulate=Color(ACCENT[i])
		signs.append(sign)
		for s in [-1,1]:
			Art.part(markers,p+Vector3(0,.02,s*2),Vector3(3,.02,.12),ACCENT[i])
	add_child(room)
	room.position=ROOM
	block(Vector3(0,-.15,0),Vector3(14,.3,10),"475166")
	for s in [-1,1]:
		block(Vector3(s*7,2,0),Vector3(.2,4,10),"24354c")
		block(Vector3(0,2,5*s),Vector3(14,4,.2),"283952")
		block(Vector3(0,3.4,4.86*s),Vector3(13.8,.1,.1),"22d9b4",false)
	block(Vector3(0,4.1,0),Vector3(14,.2,10),"202938")
	# Lounge, workbench and roller door.
	block(Vector3(-4,.03,.6),Vector3(4,.04,4),"22d9b4",false)
	block(Vector3(-4,.37,2),Vector3(3.8,.7,1.1),"223149")
	block(Vector3(-4,.93,2.42),Vector3(3.8,.65,.28),"22d9b4")
	block(Vector3(-4,.28,0),Vector3(2.3,.52,1),"bd8057")
	block(Vector3(-4,1.75,-4.78),Vector3(4,2.2,.14),"0d1528")
	block(Vector3(.4,.6,-4.2),Vector3(3.4,1.2,1.1),"182339")
	block(Vector3(.4,1.23,-4.2),Vector3(3.6,.1,1.2),"ff9750",false)
	for i in 6:
		block(Vector3(-.9+i*.49,1.51,-4.3),Vector3(.24,.5,.25),"22d9b4" if i%2 else "ee6951",false)
	for i in 10:
		block(Vector3(4.55,.16+i*.31,-4.82),Vector3(4.2,.285,.14),"52657b",false)
	for s in [-1,1]:
		block(Vector3(4+s*1.3,.015,0),Vector3(.1,.02,6),"22d9b4",false)
	var light=OmniLight3D.new()
	room.add_child(light)
	light.position=Vector3(0,3.6,0)
	light.omni_range=13
	light.light_energy=2.5
	light.omni_attenuation=.45
	var title=Label3D.new()
	title.name="Title"
	room.add_child(title)
	title.position=Vector3(-4,1.8,-4.6)
	title.font_size=88
	room.hide()

func owns(i):
	return bool(owned & (1<<i))

func choose(i):
	if not owns(i):
		if game.career.credits<COST[i]: return false
		game.career.credits-=COST[i]
		owned |= 1<<i
	index=i
	game.settings.set_value("homes","owned",owned)
	game.settings.set_value("homes","active",i)
	game.career.save()
	return true

func nearby():
	if inside or game.avenue.active or game.career.route>=0 or game.speed>.4 or game.pitch>0: return -1
	if not (game.riding() or game.state==game.State.WALK): return -1
	for i in DOORS.size():
		if game.focus().distance_to(DOORS[i])<4: return i
	return -1

func enter():
	game.restart(false)
	inside=true
	room.show()
	markers.hide()
	for mesh in accents: mesh.material_override.albedo_color=Color(ACCENT[index])
	room.get_node("Title").text="GRAU LIFE\n"+NAMES[index]+"\n%d GL"%game.career.credits
	game.bike.position=ROOM+Vector3(4,.015,.65)
	game.walker.position=ROOM+Vector3(1,.04,2)
	game.walker.rotation=Vector3.ZERO
	game.walker.velocity=Vector3.ZERO
	game.walker_shape.disabled=false
	game.motor.stop()
	game.change(game.State.WALK)
	game.rider.global_transform=game.walker.global_transform
	game.rider.pose(0,true,0,false,1,0,0,0,0)
	game.update_camera(1)

func leave():
	inside=false
	room.hide()
	markers.show()
	game.safe=DOORS[index]
	game.safe_yaw=[0.0,-PI/2,PI][index]
	game.recover()
