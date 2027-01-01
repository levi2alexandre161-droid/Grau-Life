extends Node3D
const RoadHelper = preload("res://scripts/road_segment_helper.gd")

@export var posicao_camera_cabine := Vector3(0.42, 2.48, -2.91)
@export_range(0.1, 20.0, 0.1, "or_greater") var aceleracao := 2.1 # m/s²
@export_range(1.0, 150.0, 1.0, "or_greater") var velocidade_maxima := 100.8 # km/h
@export_range(1.0, 50.0, 1.0, "or_greater") var velocidade_re := 18.0 # km/h
@export_range(0.1, 30.0, 0.1, "or_greater") var forca_freio := 9.5 # m/s²
@export_range(0.1, 3.0, 0.1, "or_greater") var sensibilidade_direcao := 1.0

@onready var truck: Node3D = $Caminhao
@onready var carreta: Node3D = $Carreta
@onready var destino: Node3D = $Entrega
@onready var zona_entrega: Area3D = destino.get_node_or_null("ZonaEntrega") as Area3D
@onready var zona_posto: Area3D = get_node_or_null("PostoCombustivel/ZonaAbastecimento") as Area3D
@onready var atmosfera: Node3D = $Atmosfera
@onready var rotas: Node3D = $Rotas
@onready var audio_caminhao: Node3D = truck.get_node_or_null("AudioCaminhao")
@onready var visual_cavalo: Node3D = truck.get_node_or_null("VisualCavalo")
@onready var animacao_visual: Node = truck.get_node_or_null("AnimacaoVisual")
@onready var start_transform: Transform3D = truck.transform

var roads: Array = []
var wheels: Array[Node3D] = []
var rodas_carreta: Array[Node3D] = []
var brake_lights: Array[MeshInstance3D] = []
var headlight_nodes: Array[OmniLight3D] = []
var signal_lamps: Array[MeshInstance3D] = []
var camera := Camera3D.new()
var cab_eye := Marker3D.new()
var hud := Control.new()
var buttons: Dictionary = {}
var fingers: Dictionary = {}
var speed := 0.0
var reverse_wait := 0.0
var steer := 0.0
var body_pitch := 0.0
var body_roll := 0.0
var suspension := Vector2.ZERO
var suspension_velocity := Vector2.ZERO
var rpm := 700.0
var gear := 1
var fuel := 100.0
var cargo_tons := 12.0
var delivered := false
var paused := false
var cockpit_view := false
var look := Vector2.ZERO
var look_id := -2
var look_origin := Vector2.ZERO
var look_start := Vector2.ZERO
var lights_on := false
var blinkers := false
var touch_mode := false
var signal_time := 0.0
var posto_texto := ""
var notification_text := ""
var notification_time := 0.0

func _ready() -> void:
	roads = get_tree().get_nodes_in_group("asfalto")
	for child in visual_cavalo.get_children():
		if child.name.begins_with("Eixo"): wheels.append(child)
	add_child(camera)
	camera.current = true
	camera.fov = 69
	camera.near = .08
	carreta.iniciar(truck)
	for child in carreta.get_children():
		if child is Node3D and child.name.begins_with("Roda"): rodas_carreta.append(child)
	add_cabin()
	# A cabine original é composta por duas caixas sólidas; use uma camada
	# própria para que não tapem a visão de dentro da cabine.
	for node_name in ["@MeshInstance3D@4", "@MeshInstance3D@5"]:
		var shell := visual_cavalo.get_node_or_null(NodePath(node_name)) as VisualInstance3D
		if shell: shell.layers = 2
	add_sky_details()
	build_hud()
	GameManager.notificacao.connect(show_notification)
	if is_instance_valid(zona_posto) and zona_posto.has_signal("estado_alterado"):
		zona_posto.estado_alterado.connect(_atualizar_posto)
	touch_mode = OS.has_feature("android") or OS.has_feature("web_android")
	for button in buttons.values(): button.visible = touch_mode
	get_viewport().size_changed.connect(layout)
	layout()
	reset()

func make_box(parent: Node, position: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .78
	item.material_override = material
	parent.add_child(item)
	item.position = position
	return item

func add_cabin() -> void:
	make_box(visual_cavalo, Vector3(0, 2.1, -1.84), Vector3(1.8, .12, .04), Color("27323a"))
	make_box(visual_cavalo, Vector3(0, 1.48, -1.82), Vector3(1.55, .1, .035), Color("162730"))
	make_box(visual_cavalo, Vector3(-.43, 1.75, -1.78), Vector3(.43, .43, .055), Color("151a1f"))
	make_box(visual_cavalo, Vector3(-.73, 1.8, -1.75), Vector3(.08, .58, .13), Color("192128"))
	make_box(visual_cavalo, Vector3(.72, 1.8, -1.75), Vector3(.08, .58, .13), Color("192128"))
	make_box(visual_cavalo, Vector3(.42, 2.04, -2.9), Vector3(.43, .48, .26), Color("153d50"))
	make_box(visual_cavalo, Vector3(.42, 1.77, -2.74), Vector3(.32, .29, .33), Color("111820"))
	make_box(visual_cavalo, Vector3(.2, 2.05, -3.04), Vector3(.12, .12, .38), Color("ad7657"))
	make_box(visual_cavalo, Vector3(.64, 2.05, -3.04), Vector3(.12, .12, .38), Color("ad7657"))
	var steering_wheel := MeshInstance3D.new()
	var wheel_mesh := TorusMesh.new()
	wheel_mesh.inner_radius = .19
	wheel_mesh.outer_radius = .23
	steering_wheel.mesh = wheel_mesh
	var wheel_mat := StandardMaterial3D.new()
	wheel_mat.albedo_color = Color("141b20")
	steering_wheel.material_override = wheel_mat
	visual_cavalo.add_child(steering_wheel)
	steering_wheel.position = Vector3(.42, 1.94, -3.0)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = .14
	sphere.height = .28
	head.mesh = sphere
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("ad7657")
	head.material_override = skin
	visual_cavalo.add_child(head)
	head.position = Vector3(.42, 2.38, -2.91)
	head.layers = 2
	for side in [-1, 1]:
		var lamp := make_box(visual_cavalo, Vector3(side*.78, 2.28, -4.13), Vector3(.56, .29, .035), Color("ffdda0"))
		lamp.material_override.emission_enabled = true
		lamp.material_override.emission = Color("ffca75") * .42
		var headlight := OmniLight3D.new()
		headlight.position = Vector3(side*.78, 2.25, -4.2)
		headlight.light_color = Color("ffe0a1")
		headlight.light_energy = 0
		headlight.omni_range = 19
		headlight.omni_attenuation = 1.8
		visual_cavalo.add_child(headlight)
		headlight_nodes.append(headlight)
		brake_lights.append(make_box(carreta, Vector3(side*.92, 1.23, 2.96), Vector3(.34, .23, .05), Color("5e1512")))
		var lamp_signal := make_box(carreta, Vector3(side*1.12, 1.23, 2.99), Vector3(.12, .16, .05), Color("542b0b"))
		signal_lamps.append(lamp_signal)
		var front_signal := make_box(visual_cavalo, Vector3(side*1.12, 2.27, -4.18), Vector3(.12, .16, .05), Color("542b0b"))
		signal_lamps.append(front_signal)
		make_box(visual_cavalo, Vector3(side*1.43, 2.86, -2.95), Vector3(.32, .23, .16), Color("152b34"))
	make_box(visual_cavalo, Vector3(0, 1.31, -3.02), Vector3(.72, .045, .04), Color("343d44"))
	make_box(visual_cavalo, Vector3(.22, 1.35, -3.07), Vector3(.12, .26, .12), Color("0b1015"))
	make_box(visual_cavalo, Vector3(-.42, 1.85, -1.73), Vector3(.035, .38, .02), Color("b7c9d5"))
	make_box(visual_cavalo, Vector3(.43, 1.85, -1.73), Vector3(.035, .38, .02), Color("b7c9d5"))
	cab_eye.position = posicao_camera_cabine
	visual_cavalo.add_child(cab_eye)

func add_sky_details() -> void:
	# Nuvens low-poly compostas por poucas esferas, leves para o renderizador mobile.
	var cloud_root := Node3D.new()
	cloud_root.name = "Nuvens"
	add_child(cloud_root)
	var small_mesh := SphereMesh.new()
	small_mesh.radius = 4.0
	small_mesh.height = 5.4
	var large_mesh := SphereMesh.new()
	large_mesh.radius = 5.5
	large_mesh.height = 7.425
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("f3fbff")
	material.roughness = 1
	for i in 9:
		var cloud := Node3D.new()
		cloud.position = Vector3(-105.0 + float(i % 3) * 105.0, 38.0 + float(i % 2) * 8.0, 65.0 - float(i / 3) * 140.0)
		cloud.scale = Vector3(1.7, .48, 1.0)
		cloud_root.add_child(cloud)
		for j in 4:
			var puff := MeshInstance3D.new()
			puff.mesh = large_mesh if j == 1 else small_mesh
			puff.material_override = material
			cloud.add_child(puff)
			puff.position = Vector3(float(j) * 5.2 - 7.5, .4 if j == 1 else 0.0, sin(float(j) * 1.4) * 2.1)

func build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud.set_script(preload("res://scripts/hud_controller.gd"))
	hud.jogo_path = NodePath("../..")
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud)
	hud.draw.connect(draw_hud)
	for key in ["ESQ", "DIR", "FREIO", "GÁS", "PISCA", "LUZ", "CÂMERA", "PAUSA", "REINICIAR", "SOCORRO", "CÉU"]:
		var button := Button.new()
		button.text = key
		button.focus_mode = Control.FOCUS_NONE
		button.add_theme_font_size_override("font_size", 15 if key.length() > 5 else 19)
		button.add_theme_stylebox_override("normal", button_style(key, false))
		button.add_theme_stylebox_override("pressed", button_style(key, true))
		button.pressed.connect(action.bind(key))
		button.button_down.connect(hold_start.bind(key))
		button.button_up.connect(hold_end.bind(key))
		hud.add_child(button)
		buttons[key] = button

func button_style(key: String, pressed: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	var base := Color("16423f") if key == "GÁS" else Color("182536")
	if key == "PAUSA": base = Color("314056")
	style.bg_color = base.lightened(.18) if pressed else base
	style.border_color = Color("66f0ca") if key == "GÁS" else Color("64788a")
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	return style

func layout() -> void:
	if not is_instance_valid(hud): return
	var size := get_viewport().get_visible_rect().size
	var scale := clampf(size.y / 720.0, .68, 1.35)
	var w := 112.0 * scale
	var h := 70.0 * scale
	var gap := 10.0 * scale
	var positions := [Vector2(22, size.y-2*h-gap-22), Vector2(22+w+gap, size.y-2*h-gap-22), Vector2(size.x-2*w-gap-22, size.y-h-gap-22), Vector2(size.x-w-22, size.y-h-gap-22), Vector2(size.x-2*w-gap-22, 24), Vector2(size.x-w-22, 24), Vector2(size.x-3*w-2*gap-22, 24), Vector2(size.x-w-22, 24+h+gap), Vector2(24, 24), Vector2(24, 104), Vector2(24, 184)]
	for i in buttons.size():
		buttons.values()[i].position = positions[i]
		buttons.values()[i].size = Vector2(w, h)
	hud.queue_redraw()

func _atualizar_posto(message: String) -> void:
	posto_texto = message

func show_notification(message: String) -> void:
	notification_text = message
	notification_time = 5.0

func draw_hud() -> void:
	var size := hud.size
	var panel := Color("0b1420e8")
	hud.draw_rect(Rect2(size.x*.5-194, 12, 388, 105), panel,true)
	hud.draw_string(ThemeDB.fallback_font, Vector2(size.x*.5-174, 42), "ESTRADA  /  FRETE DE CAFÉ", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("74edc5"))
	hud.draw_string(ThemeDB.fallback_font, Vector2(size.x*.5-174, 79), hud.formatar_velocidade(speed), HORIZONTAL_ALIGNMENT_LEFT, -1, 29, Color.WHITE)
	hud.draw_string(ThemeDB.fallback_font, Vector2(size.x*.5+74, 76), "%s  /  %04d rpm" % ["RÉ" if speed < -0.05 else "%dª" % gear, roundi(rpm)], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("c5dbec"))
	hud.draw_rect(Rect2(size.x*.5-174, 91, 348, 6), Color("334457"),true)
	hud.draw_rect(Rect2(size.x*.5-174, 91, 348*clampf(rpm/3000.0,0,1), 6), Color("ffbd57") if rpm > 2300 else Color("58e5bd"),true)
	var distance := truck.global_position.distance_to(destino.global_position)
	var tip := "ARMAZÉM  /  %.1f km" % (distance/1000.0)
	var stopping_distance := speed*speed/(2.0*maxf(forca_freio,0.1))+1.5
	if distance < maxf(42,stopping_distance+24): tip = "PÁTIO À FRENTE  /  ESTACIONE NA ÁREA VERDE"
	if speed > 2 and distance < stopping_distance+2: tip = "FREIE PARA ESTACIONAR"
	if delivered: tip = "CARGA ENTREGUE  /  VIAGEM CONCLUÍDA"
	hud.draw_rect(Rect2(16, 16, 280, 78), panel,true)
	hud.draw_string(ThemeDB.fallback_font, Vector2(30, 44), tip, HORIZONTAL_ALIGNMENT_LEFT, 250, 14, Color.WHITE)
	hud.draw_string(ThemeDB.fallback_font, Vector2(30, 76), "%s | COMB. %s | CARGA %s" % [hud.formatar_dinheiro(GameManager.dinheiro), hud.formatar_porcentagem(GameManager.combustivel), hud.formatar_porcentagem(GameManager.integridade_carga)], HORIZONTAL_ALIGNMENT_LEFT, 250, 14, Color("b7d2e5"))
	if not posto_texto.is_empty() and not paused:
		hud.draw_string(ThemeDB.fallback_font, Vector2(size.x*.5-180, 178), posto_texto, HORIZONTAL_ALIGNMENT_CENTER, 360, 16, Color("aaf0d1"))
	if notification_time > 0:
		hud.draw_string(ThemeDB.fallback_font, Vector2(size.x*.5-180, 150), notification_text, HORIZONTAL_ALIGNMENT_CENTER, 360, 18, Color("ffd76a"))
	if paused:
		hud.draw_rect(Rect2(Vector2.ZERO,size),Color("050a10b8"))
		var panel_rect := Rect2(size*.5-Vector2(184,145),Vector2(368,290))
		hud.draw_rect(panel_rect,Color("101c2a"),true)
		hud.draw_string(ThemeDB.fallback_font,panel_rect.position+Vector2(28,46),"PAUSA",HORIZONTAL_ALIGNMENT_LEFT,-1,30,Color.WHITE)
		hud.draw_string(ThemeDB.fallback_font,panel_rect.position+Vector2(28,92),"P / ESC  CONTINUAR",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("77ebc5"))
		hud.draw_string(ThemeDB.fallback_font,panel_rect.position+Vector2(28,132),"C  CÂMERA  /  L  FARÓIS",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("b8c9dc"))
		hud.draw_string(ThemeDB.fallback_font,panel_rect.position+Vector2(28,172),"R  REINICIAR A ENTREGA",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("b8c9dc"))

func action(key: String) -> void:
	match key:
		"PAUSA": set_pause(not paused)
		"CÂMERA": toggle_camera()
		"LUZ": lights_on = not lights_on
		"PISCA": blinkers = not blinkers
		"REINICIAR": reset()
		"SOCORRO": recuperar()
		"CÉU":
			if is_instance_valid(atmosfera):
				var nome: String = atmosfera.alternar_modo()
				buttons["CÉU"].text = "CÉU " + nome
				show_notification("ATMOSFERA: " + nome)
	if key == "LUZ": buttons[key].text = "FAROL ON" if lights_on else "LUZ"
	if key == "PISCA": buttons[key].text = "PISCA ON" if blinkers else "PISCA"

func set_pause(value: bool) -> void:
	paused = value
	GameManager.definir_pausa(value)

func hold_start(key: String) -> void:
	if key in ["ESQ","DIR","FREIO","GÁS"]: fingers[key] = true

func toggle_camera() -> void:
	cockpit_view = not cockpit_view
	camera.cull_mask = 1 if cockpit_view else 3
	buttons["CÂMERA"].text = "1ª PESSOA" if cockpit_view else "3ª PESSOA"
	look = Vector2.ZERO
	if not cockpit_view:
		follow(1.0, true)

func hold_end(key: String) -> void:
	fingers.erase(key)

func held(action_name: String, key: Key) -> bool:
	return fingers.has(action_name) or Input.is_physical_key_pressed(key)

func on_road() -> bool:
	return RoadHelper.ponto_na_pista(truck.global_position, roads)

func reset() -> void:
	truck.transform = start_transform
	truck.position.y = 0
	truck.rotation.x = 0
	truck.rotation.z = 0
	delivered = false
	GameManager.reiniciar_entrega()
	rotas.reiniciar_checkpoints()
	notification_time = 0
	set_pause(false)
	speed = 0
	reverse_wait = 0
	steer = 0
	rpm = 700
	gear = 1
	fuel = 100
	GameManager.definir_combustivel(fuel)
	GameManager.definir_integridade(100.0)
	cargo_tons = 12
	body_pitch = 0
	body_roll = 0
	suspension = Vector2.ZERO
	suspension_velocity = Vector2.ZERO
	look = Vector2.ZERO
	look_id = -2
	fingers.clear()
	if audio_caminhao: audio_caminhao.sincronizar_velocidade(speed)
	if is_instance_valid(carreta): carreta.alinhar()
	if is_instance_valid(animacao_visual): animacao_visual.reiniciar()
	follow(1, true)

func recuperar() -> void:
	if paused: return
	if rotas.recuperar_caminhao():
		show_notification("CAMINHÃO RECUPERADO")
	else:
		show_notification("SEM PONTO SEGURO DISPONÍVEL")

func recuperar_em(destino_transform: Transform3D) -> void:
	truck.global_transform = destino_transform.orthonormalized()
	speed = 0
	reverse_wait = 0
	steer = 0
	body_pitch = 0
	body_roll = 0
	suspension = Vector2.ZERO
	suspension_velocity = Vector2.ZERO
	fingers.clear()
	if audio_caminhao: audio_caminhao.sincronizar_velocidade(speed)
	if is_instance_valid(carreta): carreta.alinhar()
	if is_instance_valid(animacao_visual): animacao_visual.reiniciar()
	follow(1, true)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_ESCAPE,KEY_P]: set_pause(not paused)
		if event.keycode == KEY_R: reset()
		if event.keycode == KEY_T: recuperar()
		if event.keycode == KEY_C: toggle_camera()
		if event.keycode == KEY_L: lights_on = not lights_on
		if event.keycode == KEY_H: action("CÉU")
	if event is InputEventScreenTouch or event is InputEventMouseButton or event is InputEventScreenDrag or event is InputEventMouseMotion:
		if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION: return
		var id: int = -1 if event is InputEventMouseButton or event is InputEventMouseMotion else event.index
		if id == look_id:
			if event is InputEventScreenDrag or event is InputEventMouseMotion:
				look += event.relative * Vector2(.008,.005)
				look.y = clampf(look.y,-.38,.42)
			elif not event.pressed: look_id = -2
			return
		if event is InputEventScreenTouch or event is InputEventMouseButton:
			if not event.pressed:
				return
			for key in buttons:
				if buttons[key].get_global_rect().has_point(event.position): return
			if not paused:
				look_id = id
				look_origin = event.position
				look_start = look

func follow(dt: float, snap := false) -> void:
	var target := truck.global_position + Vector3.UP*2.1 + Vector3.UP*suspension.y
	if cockpit_view:
		camera.global_position = cab_eye.global_position
		camera.global_basis = cab_eye.global_basis * Basis(Vector3.UP,look.x) * Basis(Vector3.RIGHT,look.y)
		camera.fov = 73 + minf(absf(speed)*.7,9)
	else:
		if is_instance_valid(carreta):
			target = target.lerp(carreta.global_position + Vector3.UP*2.1, 0.35)
		var offset := truck.global_basis * (Basis(Vector3.UP, look.x) * Vector3(0,4.1+look.y*3.0,15))
		var weight := 1.0 if snap else 1-exp(-dt*3.5)
		camera.global_position = camera.global_position.lerp(target+offset,weight)
		var desired := camera.global_transform.looking_at(target+Vector3.UP*.48,Vector3.UP).basis
		camera.global_basis = camera.global_basis.orthonormalized().slerp(desired, weight)
		camera.fov = lerpf(camera.fov,69+minf(absf(speed)*.38,12),1-exp(-dt*2.2))

func _process(dt: float) -> void:
	signal_time += dt
	if not paused:
		notification_time = maxf(0.0, notification_time - dt)
		for lamp in headlight_nodes: lamp.light_energy = 2.0 if lights_on or (is_instance_valid(atmosfera) and atmosfera.luminosidade < .2) else 0.0
		var flash := blinkers and fposmod(signal_time, .85) < .42
		for lamp in signal_lamps:
			lamp.material_override.emission_enabled = flash
			lamp.material_override.emission = Color("ff9d28") if flash else Color("301704")
		$Nuvens.position.x = sin(signal_time * .035) * 8.0
	var som_gas := false
	var som_freio := false
	var freando_visual := false
	var velocidade_anterior := speed
	if not paused and GameManager.status_entrega != "falhou":
		var gas := held("GÁS",KEY_W) and fuel > 0
		var brake := held("FREIO",KEY_S)
		var axis := float(held("DIR",KEY_D))-float(held("ESQ",KEY_A))
		som_gas = gas
		som_freio = brake
		var onroute := on_road()
		var ratio := clampf(absf(speed)/maxf(velocidade_maxima/3.6,0.1),0,1)
		var grip := 1.0 if onroute else .52
		steer = move_toward(steer,axis*lerpf(1.0,0.38,ratio),dt*1.8*sensibilidade_direcao)
		var braking := false
		if brake and not gas:
			if speed > 0.05:
				braking = true
				speed = move_toward(speed,0,dt*forca_freio)
				reverse_wait = 0
			else:
				reverse_wait += dt
				if reverse_wait >= 0.35:
					speed = move_toward(speed,-velocidade_re/3.6,dt*aceleracao*0.65*grip)
		elif gas and not brake:
			reverse_wait = 0
			if speed < -0.05:
				braking = true
				speed = move_toward(speed,0,dt*forca_freio)
			else:
				speed = move_toward(speed,velocidade_maxima/3.6,dt*aceleracao*(1.0-0.48*ratio)*grip)
		elif gas and brake:
			reverse_wait = 0
			braking = true
			speed = move_toward(speed,0,dt*forca_freio)
		else:
			reverse_wait = 0
			speed = move_toward(speed,0,dt*(.10+.025*absf(speed)))
		freando_visual = braking
		var yaw_rate := steer*lerpf(.64,.28,ratio)*clampf(speed/4,-1,1)*grip*sensibilidade_direcao
		truck.rotate_y(yaw_rate*dt)
		var wave := sin(truck.position.z*.055)*.035+sin(truck.position.z*.019+1.4)*.023
		var target_susp := Vector2(wave-.018*ratio+float(braking)*.04,wave+.014*ratio)
		suspension_velocity += (target_susp-suspension)*dt*31-suspension_velocity*dt*8
		suspension += suspension_velocity*dt
		body_pitch = lerpf(body_pitch,-steer*ratio*.032+float(braking)*.022,1-exp(-dt*3))
		body_roll = lerpf(body_roll,-yaw_rate*speed*.006,1-exp(-dt*3))
		truck.rotation.x = body_pitch
		truck.rotation.z = body_roll
		var direcao := Vector3(truck.basis.z.x, 0, truck.basis.z.z).normalized()
		truck.position -= direcao*speed*dt
		var superficie := RoadHelper.superficie(truck.global_position, roads)
		if not superficie.is_empty():
			var local_piso := to_local(Vector3(truck.global_position.x, superficie.altura, truck.global_position.z))
			truck.position.y = local_piso.y + suspension.y
		rpm = lerpf(rpm,700+absf(speed)*68+float(gas or (brake and speed < 0))*520,1-exp(-dt*2.2))
		gear = clampi(floori(absf(speed)/5)+1,1,6)
		fuel = maxf(0,fuel-float(gas)*dt*.0018)
		GameManager.definir_combustivel(fuel)
		for lamp in brake_lights:
			lamp.material_override.emission_enabled = braking
			lamp.material_override.emission = Color("ff2920")*.8 if braking else Color("300a08")
		if is_instance_valid(carreta):
			carreta.atualizar(dt, speed)
		rotas.atualizar_checkpoints()
		if is_instance_valid(zona_entrega) and zona_entrega.has_method("verificar_caminhao"):
			if zona_entrega.verificar_caminhao(truck, speed): delivered = true
	if not paused and GameManager.status_entrega != "falhou" and is_instance_valid(animacao_visual):
		var aceleracao_visual := (absf(speed) - absf(velocidade_anterior)) / maxf(dt, 0.0001)
		animacao_visual.atualizar(dt, speed, velocidade_maxima / 3.6, steer, aceleracao_visual, freando_visual, fuel > 0.0)
	if audio_caminhao: audio_caminhao.atualizar(dt, speed, velocidade_maxima / 3.6, som_gas, som_freio)
	follow(dt)
	hud.queue_redraw()
