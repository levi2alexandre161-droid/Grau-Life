extends Node3D

# Coordenadas em relação ao nó VisualCavalo, que acompanha o balanço da cabine.
@export var offset_posicao := Vector3.ZERO
@export var escala_interior := Vector3.ONE
@export_range(0.0, 360.0, 5.0) var angulo_max_volante_graus := 270.0
@export_range(0.1, 20.0, 0.1) var suavizacao_volante := 6.0

var pivo_volante: Node3D
var angulo_atual := 0.0

func _ready() -> void:
	position = offset_posicao
	scale = escala_interior
	visible = false
	_construir()

func _material(cor: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	material.roughness = 0.95
	return material

func _caixa(pai: Node3D, nome: String, pos: Vector3, tamanho: Vector3, material: Material) -> MeshInstance3D:
	var objeto := MeshInstance3D.new()
	objeto.name = nome
	var mesh := BoxMesh.new()
	mesh.size = tamanho
	objeto.mesh = mesh
	objeto.material_override = material
	objeto.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pai.add_child(objeto)
	objeto.position = pos
	return objeto

func _construir() -> void:
	var plastico := _material(Color("252b2e"))
	var painel := _material(Color("343c3e"))
	var banco := _material(Color("303435"))
	var detalhe := _material(Color("9aa99e"))
	var visor := _material(Color("172327"))
	_caixa(self, "PainelFrontal", Vector3(0, 1.76, -3.97), Vector3(2.18, 0.38, 0.46), plastico)
	_caixa(self, "Console", Vector3(0.0, 1.94, -3.77), Vector3(0.48, 0.22, 0.12), painel)
	_caixa(self, "Mostrador", Vector3(0.42, 2.02, -3.78), Vector3(0.46, 0.22, 0.07), visor)
	_caixa(self, "Indicador", Vector3(0.42, 2.03, -3.735), Vector3(0.25, 0.025, 0.015), detalhe)
	for lado in [-1, 1]:
		_caixa(self, "ColunaEsquerda" if lado < 0 else "ColunaDireita", Vector3(lado * 1.14, 2.53, -3.88), Vector3(0.13, 1.38, 0.14), painel)
	_caixa(self, "BarraSuperior", Vector3(0, 3.19, -3.88), Vector3(2.38, 0.14, 0.14), painel)
	for lado in [-1, 1]:
		var x := -0.62 if lado < 0 else 0.42
		var nome := "Passageiro" if lado < 0 else "Motorista"
		_caixa(self, "Base" + nome, Vector3(x, 1.30, -2.35), Vector3(0.68, 0.20, 0.65), banco)
		_caixa(self, "Encosto" + nome, Vector3(x, 1.73, -2.03), Vector3(0.68, 0.85, 0.18), banco)
	var suporte := Node3D.new()
	suporte.name = "SuporteVolante"
	suporte.position = Vector3(0.42, 2.23, -3.55)
	suporte.rotation.x = deg_to_rad(65.0)
	add_child(suporte)
	pivo_volante = Node3D.new()
	pivo_volante.name = "PivoVolante"
	suporte.add_child(pivo_volante)
	var aro := MeshInstance3D.new()
	aro.name = "Aro"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.19
	torus.outer_radius = 0.25
	torus.rings = 24
	torus.ring_segments = 8
	aro.mesh = torus
	aro.material_override = plastico
	aro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivo_volante.add_child(aro)
	_caixa(pivo_volante, "RaioHorizontal", Vector3.ZERO, Vector3(0.42, 0.035, 0.035), painel)
	_caixa(pivo_volante, "RaioVertical", Vector3(0, 0, 0.05), Vector3(0.035, 0.035, 0.32), painel)
	var cubo := MeshInstance3D.new()
	cubo.name = "CuboVolante"
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = 0.06
	cilindro.bottom_radius = 0.06
	cilindro.height = 0.05
	cilindro.radial_segments = 12
	cubo.mesh = cilindro
	cubo.material_override = painel
	cubo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pivo_volante.add_child(cubo)

func definir_primeira_pessoa(ativa: bool) -> void:
	visible = ativa

func atualizar(delta: float, direcao: float) -> void:
	if not is_instance_valid(pivo_volante): return
	var alvo := -clampf(direcao, -1.0, 1.0) * deg_to_rad(clampf(angulo_max_volante_graus, 0.0, 360.0))
	var peso := 1.0 - exp(-maxf(suavizacao_volante, 0.1) * clampf(delta, 0.0, 0.1))
	angulo_atual = lerpf(angulo_atual, alvo, peso)
	pivo_volante.rotation.y = angulo_atual

func reiniciar() -> void:
	angulo_atual = 0.0
	if is_instance_valid(pivo_volante): pivo_volante.rotation.y = 0.0
