extends Node3D

@onready var truck: Node3D = $Caminhao
@onready var destino: Node3D = $Entrega
@onready var partida: Transform3D = truck.transform
var roads: Array[Node] = []
var camera=Camera3D.new()
var speed=0.0
var steer=0.0
var delivered=false
var status=Label.new()
var fingers={}
var controls={}
var wheels=[]

func on_road():
	for road in roads:
		if not is_instance_valid(road) or not road.is_visible_in_tree(): continue
		var p=road.to_local(truck.global_position)
		if absf(p.x)<=6.6 and absf(p.z)<=20.01: return true
	return false

func _ready():
	roads=get_tree().get_nodes_in_group("asfalto")
	for child in truck.get_children():
		if child.name.begins_with("Eixo"): wheels.append(child)
	add_child(camera)
	var layer=CanvasLayer.new()
	add_child(layer)
	layer.add_child(status)
	status.add_theme_font_size_override("font_size",26)
	status.add_theme_constant_override("outline_size",9)
	status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	for key in ["ESQ","DIR","FREIO","GÁS","REINICIAR"]:
		var label=Label.new()
		layer.add_child(label)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		label.text=key
		label.add_theme_font_size_override("font_size",21)
		var style=StyleBoxFlat.new()
		style.bg_color=Color("087970ef" if key=="GÁS" else "102537dc")
		style.set_corner_radius_all(22)
		label.add_theme_stylebox_override("normal",style)
		controls[key]=label
	get_viewport().size_changed.connect(layout)
	layout()
	reset()

func layout():
	var size=get_viewport().get_visible_rect().size
	status.position=Vector2(0,30)
	status.size=Vector2(size.x,80)
	var xs=[35,186,size.x-321,size.x-170,size.x-175]
	var i=0
	for key in controls:
		controls[key].position=Vector2(xs[i],24 if i==4 else size.y-148)
		controls[key].size=Vector2(135,62 if i==4 else 116)
		i+=1

func reset():
	truck.transform=partida
	delivered=false
	speed=0
	steer=0
	fingers.clear()
	follow(1)

func _input(event):
	if event.is_action_pressed("ui_cancel"): reset()
	if event is InputEventScreenTouch or event is InputEventMouseButton:
		if event is InputEventMouseButton and event.device==InputEvent.DEVICE_ID_EMULATION: return
		var id=-1 if event is InputEventMouseButton else event.index
		fingers.erase(id)
		if event.pressed:
			for key in controls:
				if controls[key].get_rect().has_point(event.position):
					if key=="REINICIAR": reset()
					else: fingers[id]=key
					return

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT: fingers.clear()

func held(action,key):
	return action in fingers.values() or Input.is_physical_key_pressed(key)

func follow(dt):
	var target=truck.position+Vector3.UP*2
	camera.position=camera.position.lerp(target+truck.basis.z*14+Vector3.UP*5,1-exp(-dt*9))
	camera.look_at(target-truck.basis.z*5)

func _physics_process(dt):
	if Input.is_physical_key_pressed(KEY_R): reset()
	if not delivered:
		var gas=held("GÁS",KEY_W)
		var brake=held("FREIO",KEY_S)
		var axis=float(held("ESQ",KEY_A))-float(held("DIR",KEY_D))
		steer=move_toward(steer,axis,dt*3)
		var limit=22.0 if gas else 0.0
		if not on_road(): limit=minf(limit,6)
		speed=move_toward(speed,0.0 if brake else limit,dt*(7 if brake else (3 if gas else 1.4)))
		truck.rotate_y(steer*minf(speed*.075,.57)*dt)
		truck.position-=truck.basis.z*speed*dt
		for hub in wheels:
			hub.rotate_x(-speed*dt/.53)
		var offset=destino.to_local(truck.global_position)
		delivered=absf(offset.z)<5 and absf(offset.x)<2 and speed<.1
		if delivered: speed=0
	var distance=roundi(truck.global_position.distance_to(destino.global_position))
	var hint="Pare na área verde" if distance<30 else "Frete de café"
	if speed>1 and distance<=speed*speed/14+4: hint="FREIE AGORA"
	status.text="ESTRADA LIFE    /    %03d km/h    •    %s    /    %d m"%[roundi(speed*3.6),hint,distance]
	if delivered: status.text="Café entregue!    •    Reiniciar para repetir"
	for key in controls: controls[key].modulate=Color("89ffbc") if key in fingers.values() else Color.WHITE
	follow(dt)
