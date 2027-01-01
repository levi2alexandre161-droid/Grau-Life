extends Node3D

const DESTINO=Vector3(3,0,-180)
var truck=Node3D.new()
var camera=Camera3D.new()
var speed=0.0
var steer=0.0
var delivered=false
var status=Label.new()
var fingers={}
var controls={}
var wheels=[]
var paints={}

func box(parent,p,dims,tone):
	var item=MeshInstance3D.new()
	var mesh=BoxMesh.new()
	mesh.size=dims
	item.mesh=mesh
	if not paints.has(tone):
		var paint=StandardMaterial3D.new()
		paint.albedo_color=Color(tone)
		paints[tone]=paint
	item.material_override=paints[tone]
	parent.add_child(item)
	item.position=p
	return item

func vehicle():
	add_child(truck)
	box(truck,Vector3(0,.84,0),Vector3(2.15,.42,8.2),"212b35")
	box(truck,Vector3(0,2,-3),Vector3(2.52,2.35,2.22),"db4c21")
	box(truck,Vector3(0,2.56,-3.07),Vector3(2.54,.88,2.15),"183449")
	box(truck,Vector3(0,3.38,-2.8),Vector3(2.45,.44,1.98),"ff772e")
	box(truck,Vector3(0,2.42,1.19),Vector3(2.5,2.72,5.86),"e9e4d7")
	box(truck,Vector3(0,2.3,1.2),Vector3(2.53,.46,5.88),"187571")
	for side in [-1,1]:
		box(truck,Vector3(side*1.45,2.54,-3.8),Vector3(.24,.46,.18),"26323b")
		box(truck,Vector3(side*.31,2.46,4.16),Vector3(.056,2.56,.06),"586673")
		box(truck,Vector3(side*.91,.84,4.14),Vector3(.44,.19,.1),"fe3323")
		for axle in [-3.05,1.68,3.0]:
			var hub=Node3D.new()
			truck.add_child(hub)
			hub.position=Vector3(side*1.08,.53,axle)
			wheels.append(hub)
			for tire in [true,false]:
				var part=MeshInstance3D.new()
				var cylinder=CylinderMesh.new()
				cylinder.top_radius=.53 if tire else .27
				cylinder.bottom_radius=cylinder.top_radius
				cylinder.height=.42 if tire else .45
				part.mesh=cylinder
				part.material_override=paints["212b35" if tire else "e9e4d7"]
				hub.add_child(part)
				part.rotation.z=PI/2

func _ready():
	var sky=Environment.new()
	sky.background_mode=Environment.BG_COLOR
	sky.background_color=Color("8acded")
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("dfedff")
	sky.ambient_light_energy=.56
	camera.environment=sky
	add_child(camera)
	var sun=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-52,-32,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=60
	box(self,Vector3(0,-.25,-90),Vector3(800,.4,800),"809950")
	box(self,Vector3(0,-.05,-90),Vector3(14,.1,400),"424957")
	for i in range(-5,32):
		box(self,Vector3(0,.01,-8*i),Vector3(.16,.02,4),"ffc33c")
	for side in [-1,1]:
		box(self,Vector3(6.6*side,.01,-90),Vector3(.16,.02,400),"faf5df")
		for i in 17:
			var p=Vector3(side*(14+i%3*4),0,20-15*i)
			box(self,p+Vector3.UP*2,Vector3(.6,4,.6),"714631")
			box(self,p+Vector3.UP*5,Vector3(4,4+i%3,4),"276349")
			box(self,Vector3(side*75,0,-45*i),Vector3(54,15+i%5*6,60),"527856")
	box(self,Vector3(25,4,-180),Vector3(21,8,32),"d8c7a6")
	box(self,Vector3(25,8,-180),Vector3(22,.6,33),"9e4334")
	box(self,DESTINO+Vector3.UP*.03,Vector3(5,.025,13),"16ad91")
	vehicle()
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
	truck.position=Vector3(3,0,0)
	truck.rotation=Vector3.ZERO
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
		if absf(truck.position.x)>6.6: limit=minf(limit,6)
		speed=move_toward(speed,0.0 if brake else limit,dt*(7 if brake else (3 if gas else 1.4)))
		truck.rotation.y=clampf(truck.rotation.y+steer*minf(speed*.075,.57)*dt,-.82,.82)
		truck.position-=truck.basis.z*speed*dt
		truck.position.x=clampf(truck.position.x,-8,8)
		for hub in wheels:
			hub.rotate_x(-speed*dt/.53)
		if truck.position.z<DESTINO.z-8: reset()
		var offset=truck.position-DESTINO
		delivered=absf(offset.z)<5 and absf(offset.x)<2 and speed<.1
		if delivered: speed=0
	var distance=roundi(truck.position.distance_to(DESTINO))
	var hint="Pare na área verde" if distance<30 else "Frete de café"
	if speed>1 and distance<=speed*speed/14+4: hint="FREIE AGORA"
	status.text="ESTRADA LIFE    /    %03d km/h    •    %s    /    %d m"%[roundi(speed*3.6),hint,distance]
	if delivered: status.text="Café entregue!    •    Reiniciar para repetir"
	for key in controls: controls[key].modulate=Color("89ffbc") if key in fingers.values() else Color.WHITE
	follow(dt)
