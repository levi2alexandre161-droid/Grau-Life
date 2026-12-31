extends Node3D
const Art = preload("res://scripts/art.gd")
const COLORS = ["e34632","f5be3c","447ad9","dce4ef","248679","ac5bda"]
const SIDE = 120.0 + PI*4.5
var enabled=true
var cars=[]
var travel=[]
var game
var velocity=[]

# Straight links and quarter circles with tangent joins, parameterized in metres.
func route(meters):
	var segment=floori(meters/SIDE)%4
	var d=fposmod(meters,SIDE)
	var turn=maxf(0,d-120)/9
	var p=Vector3(69,0,60-d)
	if d>120: p=Vector3(60+9*cos(turn),0,-60-9*sin(turn))
	var corner=Basis(Vector3.UP,segment*PI*.5)
	return Transform3D(corner*Basis(Vector3.UP,turn),corner*p)

func setup(owner_game):
	game=owner_game
	enabled=game.settings.get_value("city","traffic",true)
	for i in COLORS.size():
		var car=StaticBody3D.new()
		add_child(car)
		car.collision_layer=0
		car.collision_mask=0
		car.hide()
		Art.collider(car,Vector3(0,.77,0),Vector3(1.86,1.5,4.04))
		Art.part(car,Vector3(0,.63,0),Vector3(1.87,.65,4.04),COLORS[i])
		var length=2.0 if i%2==0 else 2.7
		Art.part(car,Vector3(0,1.18,.18),Vector3(1.68,.59,length),"1a3148")
		Art.part(car,Vector3(0,1.48,.18),Vector3(1.75,.12,length),COLORS[i])
		for side in [-1,1]:
			Art.part(car,Vector3(side*.845,1.18,.16),Vector3(.06,.55,.14),"121929")
			for axle in [-1,1]:
				var wheel=Art.part(car,Vector3(.89*side,.34,1.28*axle),Vector3(.68,.22,.68),"101522",1)
				wheel.rotation.z=PI/2
				var light=Art.part(car,Vector3(side*.61,.73,axle*2.03),Vector3(.49,.16,.055),"fff5be" if axle<0 else "ff2434")
				light.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		cars.append(car)
		travel.append(15.0+i*SIDE*4/COLORS.size())
		velocity.append(Vector3.ZERO)
		car.transform=route(travel[i])
	refresh()

func near_player(p,radius):
	if p.distance_to(game.bike.position)<radius: return true
	if not game.walker_shape.disabled and p.distance_to(game.walker.position)<radius: return true
	for body in game.rider.bodies:
		if p.distance_to(body.global_position)<radius: return true
	return false

func refresh():
	for car in cars:
		var active=enabled and not game.avenue.active
		if active and not car.visible and near_player(car.position,5): active=false
		car.visible=active
		car.collision_layer=1 if active else 0

func occupied(pos):
	for car in cars:
		if car.visible and pos.distance_to(car.position)<4.5: return true
	return false

func tick(dt):
	if not enabled or game.avenue.active: return
	for i in cars.size():
		var car=cars[i]
		if not car.visible:
			if near_player(car.position,5): continue
			car.show()
			car.collision_layer=1
		var forward=-car.basis.z
		var next=cars[(i+1)%cars.size()]
		var stop=near_player(car.position+forward*2.4,3.35) or car.position.distance_to(next.position)<6
		velocity[i]=Vector3.ZERO
		if not stop:
			travel[i]=fposmod(travel[i]+dt*8.5,SIDE*4)
			var before=car.position
			car.transform=route(travel[i])
			velocity[i]=(car.position-before)/dt

func impact(hit,bike_velocity):
	var idx=cars.find(hit.get_collider())
	var relative=bike_velocity
	if idx>=0: relative-=velocity[idx]
	return maxf(0,-relative.dot(hit.get_normal()))
