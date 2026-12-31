extends Node3D

const MODS=["Injeção","Freios","Suspensão","Escape","Neon"]
const COST=[250,180,220,160,120]
const DESC=["+15% de força na arrancada","Frenagem 22% mais forte","Mais controle após lombadas","Ponteira escura e som grave","Luz turquesa sob a moto"]
const TASKS=["Pouse após 30 m de grau","Combine 3 poses e pouse","Faça 500 pontos num grau","Complete uma entrega"]
const PAY=[150,200,250,150]
const ROUTES=[
	[Vector3(2.7,0,46),Vector3(2.7,0,-23),Vector3(2.7,0,-98)],
	[Vector3(2.7,0,81),Vector3(31,0,66),Vector3(66,0,41),Vector3(66,0,-34)],
	[Vector3(2.7,0,18),Vector3(-32,0,0),Vector3(-66,0,-30),Vector3(-29,0,-66),Vector3(1,0,-66)],
	[Vector3(52,0,151),Vector3(68,0,151),Vector3(68,0,175),Vector3(98,0,179)],
	[Vector3(54,0,151),Vector3(85,0,151),Vector3(103,0,151)]
]
const LIMIT=[25,42,60,38,16]
const REWARD=[140,240,360,300,400]
var events=0
var best_run=0.0
var boost=0.0
var credits=250
var owned=0
var installed=0
var tasks=0
var deliveries=0
var route=-1
var checkpoint=0
var remaining=0.0
var notice=""
var duration=0.0
var game
var beacon=Node3D.new()

func setup(g):
	game=g
	for key in ["credits","owned","installed","tasks","deliveries","events"]:
		set(key,maxi(0,g.settings.get_value("career",key,get(key))))
	best_run=game.settings.get_value("career","best_run",0.0)
	installed &= owned
	add_child(beacon)
	beacon.hide()
	var ring=MeshInstance3D.new()
	ring.mesh=TorusMesh.new()
	ring.mesh.inner_radius=5.65
	ring.mesh.outer_radius=6
	ring.mesh.rings=32
	ring.mesh.ring_segments=6
	ring.position.y=.12
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color("39ffcf")
	ring.material_override=mat
	beacon.add_child(ring)
	for s in [-1,1]:
		var bar=preload("res://scripts/art.gd").part(beacon,Vector3(.45*s,3.3,0),Vector3(1.4,.22,.22),"39ffcf")
		bar.material_override=mat
		bar.rotation.z=s*.72

func save():
	for key in ["credits","owned","installed","tasks","deliveries","events"]:
		game.settings.set_value("career",key,get(key))
	game.settings.set_value("career","best_run",best_run)
	game.save_stats()

func has(i):
	return bool(installed & (1<<i))

func modify(i):
	var bit=1<<i
	if not owned & bit:
		if credits<COST[i]: return false
		credits-=COST[i]
		owned |= bit
	installed ^= bit
	game.garage.equip(game)
	save()
	return true

func message(text):
	notice=text
	duration=3

func award(i):
	if tasks & (1<<i): return 0
	tasks |= 1<<i
	return PAY[i]

func landing(meters,poses,score):
	if meters<5: return
	var earned=clampi(int(score/12),2,180)
	if meters>=30: earned+=award(0)
	if poses>=3: earned+=award(1)
	if score>=500: earned+=award(2)
	credits+=earned
	message("Pouso   +%d GL"%earned)
	save()

func cancel():
	if route>=0: game.homes.markers.show()
	route=-1
	beacon.hide()
	duration=0

func start(i):
	game.restart(false)
	route=i
	if i>=3:
		game.safe=Vector3(29,.015,151)
		game.safe_yaw=-PI/2
		game.recover()
	game.homes.markers.hide()
	checkpoint=0
	remaining=LIMIT[i]
	beacon.position=ROUTES[i][0]
	beacon.show()

func tick(dt):
	if game.speed>0 and not game.avenue.active: boost=maxf(0,boost-dt)
	duration-=dt
	if route<0: return
	remaining-=dt
	if remaining<=0:
		cancel()
		message("Tempo esgotado")
		return
	beacon.rotation.y=game.bike.rotation.y
	if not game.riding() or game.bike.position.distance_to(beacon.position)>6: return
	if route==4 and checkpoint<2 and game.pitch<32: return
	if checkpoint+1<ROUTES[route].size():
		checkpoint+=1
		beacon.position=ROUTES[route][checkpoint]
	elif game.speed<1 and game.pitch==0:
		if route==4:
			events+=1
			var time=LIMIT[route]-remaining
			if best_run==0 or time<best_run: best_run=time
			credits+=REWARD[route]
			save()
			cancel()
			message("Prova  %.1f s   +400 GL"%time)
			return
		var earned=REWARD[route]+award(3)
		credits+=earned
		deliveries+=1
		save()
		cancel()
		message("Entrega   +%d GL"%earned)

func hint():
	var delta=game.bike.to_local(beacon.position)
	var dir="Siga"
	if delta.z>3: dir="Volte"
	elif absf(delta.x)>5: dir="Direita" if delta.x>0 else "Esquerda"
	if route==4 and checkpoint<2: dir="Grau 32°"
	elif delta.length()<6: dir="Freie!"
	return "%d/%d    %s   %d m    %d s"%[checkpoint+1,ROUTES[route].size(),dir,ceili(delta.length()),ceili(remaining)]
