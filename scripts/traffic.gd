extends Node3D
const Art = preload("res://scripts/art.gd")
const COLORS = ["e34632","f5be3c","447ad9","dce4ef","248679","ac5bda"]
const SIDE = 120.0 + PI*4.5
var enabled=true
var cars=[]
var travel=[]
var game
var velocity=[]
var pace=[]
var tails=[]
const INNER=120.0+PI*1.5

func lane(i):
	if i<COLORS.size(): return route(travel[i])
	var meters=INNER*4-travel[i]
	var segment=floori(meters/INNER)%4
	var d=fposmod(meters,INNER)
	var turn=maxf(0,d-120)/3
	var p=Vector3(63,0,60-d)
	if d>120: p=Vector3(60+3*cos(turn),0,-60-3*sin(turn))
	var corner=Basis(Vector3.UP,segment*PI*.5)
	return Transform3D(corner*Basis(Vector3.UP,turn+PI),corner*p)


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
	for i in COLORS.size()*2:
		var lamps=[]
		var paint=COLORS[(i+int(i/6)*3)%COLORS.size()]
		var car=StaticBody3D.new()
		add_child(car)
		car.collision_layer=0
		car.collision_mask=0
		car.hide()
		if i in [3,9]:
			Art.collider(car,Vector3(0,.88,0),Vector3(.77,1.75,2.1))
			var frame=Node3D.new()
			car.add_child(frame)
			frame.position.z=.73
			var parts=Art.bike(frame,1,Color(paint))
			var pilot=preload("res://scripts/rider.gd").new()
			frame.add_child(pilot)
			pilot.pose(1,false,0,false,0,0,0,0,0)
			lamps.append(parts[0].get_node("Stop"))
			car.set_meta("wheels",parts[1])
		else:
			Art.collider(car,Vector3(0,.77,0),Vector3(1.86,1.5,4.04))
			Art.part(car,Vector3(0,.63,0),Vector3(1.87,.65,4.04),paint)
			var length=[1.87,2.64,2.2][i%3]
			Art.part(car,Vector3(0,.55,-2.028),Vector3(1.1,.22,.06),"141d2a")
			if i%3==1:
				Art.part(car,Vector3(0,1.63,.16),Vector3(1.34,.26,1.95),"31394b")
			if i%3==2:
				Art.part(car,Vector3(0,1.04,1.78),Vector3(1.88,.1,.37),"151c2b")
			Art.part(car,Vector3(0,1.18,.18),Vector3(1.68,.59,length),"1a3148")
			Art.part(car,Vector3(0,1.48,.18),Vector3(1.75,.12,length),paint)
			for side in [-1,1]:
				Art.part(car,Vector3(side*.845,1.18,.16),Vector3(.06,.55,.14),"121929")
				for axle in [-1,1]:
					var wheel=Art.part(car,Vector3(.89*side,.34,1.28*axle),Vector3(.68,.22,.68),"101522",1)
					wheel.rotation.z=PI/2
					var light=Art.part(car,Vector3(side*.61,.73,axle*2.03),Vector3(.49,.16,.055),"fff5be" if axle<0 else "ff2434")
					light.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
					if axle>0: lamps.append(light)
		tails.append(lamps)
		cars.append(car)
		var span=SIDE if i<COLORS.size() else INNER
		travel.append(15.0+(i%6)*span*4/6)
		pace.append(8.5)
		velocity.append(Vector3.ZERO)
		car.transform=lane(i)
	refresh()

func near_player(p,radius):
	if p.distance_to(game.bike.position)<radius: return true
	if not game.walker_shape.disabled and p.distance_to(game.walker.position)<radius: return true
	for body in game.rider.bodies:
		if p.distance_to(body.global_position)<radius: return true
	return false

func refresh():
	for car in cars:
		var active=enabled and not game.avenue.active and not game.school.active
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
		var span=SIDE if i<6 else INNER
		var next=cars[(i+1)%6+(0 if i<6 else 6)]
		var gap=car.position.distance_to(next.position)
		var d=fposmod(travel[i],span)
		var corner=d>111 if i<6 else d<span-109
		var limit=(6.5 if i<6 else 4.5) if corner else 9.5+i%3
		var stop_distance=distance_to_red(car.position,forward)
		if stop_distance>=0: limit=minf(limit,sqrt(10*maxf(0,stop_distance)))
		limit=minf(limit,sqrt(8*maxf(gap-6,0)))
		for ahead in [13,9,5]:
			if near_player(car.position+forward*ahead,3.1):
				limit=minf(limit,float(ahead-5))
		if crossing_risk(car.position,forward*pace[i]): limit=0.0
		var stopping=limit<pace[i]-.05 or limit<1
		pace[i]=move_toward(pace[i],limit,dt*(7 if stopping else 2.8))
		if near_player(car.position+forward*2.4,3.35) or gap<5.5: pace[i]=0
		for light in tails[i]:
			light.material_override.albedo_color=Color("ff7662" if stopping else "a31126")
		if car.has_meta("wheels"):
			for wheel in car.get_meta("wheels"): wheel.rotate_x(-pace[i]*dt/.32)
		var before=car.position
		travel[i]=fposmod(travel[i]+dt*pace[i],span*4)
		car.transform=lane(i)
		velocity[i]=(car.position-before)/dt

func impact(hit,bike_velocity):
	var idx=cars.find(hit.get_collider())
	var relative=bike_velocity
	if idx>=0: relative-=velocity[idx]
	return maxf(0,-relative.dot(hit.get_normal()))

func distance_to_red(p,forward):
	var axis=0 if absf(forward.z)>.98 else 1
	if not game.city.red(axis): return -1.0
	var approach=-p.dot(forward)
	if approach<10 or approach>32: return -1.0
	return maxf(0,approach-12.8)

# Estimate closest approach over the next 1.6 seconds.
func crossing_risk(pos,velocity_car):
	if not game.riding() or game.speed<2: return false
	var offset=game.bike.position-pos
	if offset.length_squared()>6400: return false
	var relative=-game.bike.basis.z*game.speed-velocity_car
	var eta=-offset.dot(relative)/maxf(.001,relative.length_squared())
	return eta>0 and eta<1.6 and (offset+relative*eta).length_squared()<17
