extends Node

# Caminhos relativos a este controlador; referências ausentes são ignoradas.
@export_node_path("Node3D") var visual_cabine: NodePath
@export var eixos_dianteiros: Array[NodePath] = []
@export var rodas_giro: Array[NodePath] = []
@export_group("Inclinação visual")
@export_range(0.0, 12.0, 0.1) var roll_max_graus := 3.0
@export_range(0.0, 8.0, 0.1) var pitch_aceleracao_graus := 1.1
@export_range(0.0, 8.0, 0.1) var pitch_freio_graus := 1.6
@export_range(0.1, 20.0, 0.1) var suavizacao := 4.5
@export_group("Motor e rodas")
@export_range(0.0, 0.03, 0.0005) var vibracao_ociosa := 0.003
@export_range(0.0, 25.0, 0.5) var frequencia_vibracao := 12.0
@export_range(0.1, 3.0, 0.01) var raio_roda := 0.53
@export_range(0.0, 45.0, 1.0) var esterco_max_graus := 13.0

var cabine: Node3D
var eixos: Array[Node3D] = []
var rodas: Array[Node3D] = []
var posicao_original := Vector3.ZERO
var rotacao_original := Vector3.ZERO
var base_eixos: Array[Vector3] = []
var base_rodas: Array[Vector3] = []
var fase := 0.0
var giro := 0.0
var roll := 0.0
var pitch := 0.0

func _ready() -> void:
	cabine = get_node_or_null(visual_cabine) as Node3D if not visual_cabine.is_empty() else null
	if is_instance_valid(cabine):
		posicao_original = cabine.position
		rotacao_original = cabine.rotation
	for caminho in eixos_dianteiros:
		var eixo := get_node_or_null(caminho) as Node3D if not caminho.is_empty() else null
		if is_instance_valid(eixo):
			eixos.append(eixo)
			base_eixos.append(eixo.rotation)
	for caminho in rodas_giro:
		var roda := get_node_or_null(caminho) as Node3D if not caminho.is_empty() else null
		if is_instance_valid(roda):
			rodas.append(roda)
			base_rodas.append(roda.rotation)

func atualizar(delta: float, velocidade: float, maxima: float, direcao: float, aceleracao_atual: float, freando: bool, motor_ligado: bool = true) -> void:
	var dt := clampf(delta, 0.0, 0.1)
	var proporcao := clampf(absf(velocidade) / maxf(maxima, 0.1), 0.0, 1.0)
	var alvo_roll := -clampf(direcao, -1.0, 1.0) * proporcao * deg_to_rad(maxf(roll_max_graus, 0.0))
	var intensidade_aceleracao := clampf(aceleracao_atual / 2.0, 0.0, 1.0)
	var alvo_pitch := intensidade_aceleracao * deg_to_rad(maxf(pitch_aceleracao_graus, 0.0))
	if freando: alvo_pitch = -deg_to_rad(maxf(pitch_freio_graus, 0.0))
	var peso := 1.0 - exp(-maxf(suavizacao, 0.1) * dt)
	roll = lerpf(roll, alvo_roll, peso)
	pitch = lerpf(pitch, alvo_pitch, peso)
	fase = fposmod(fase + TAU * maxf(frequencia_vibracao, 0.0) * dt, TAU)
	var ocioso := 1.0 - clampf(absf(velocidade) / 3.0, 0.0, 1.0)
	var vibracao := sin(fase) * maxf(vibracao_ociosa, 0.0) * ocioso if motor_ligado else 0.0
	if is_instance_valid(cabine):
		cabine.rotation = rotacao_original + Vector3(pitch, 0.0, roll)
		cabine.position = posicao_original + Vector3(0.0, vibracao, 0.0)
	giro = fposmod(giro - velocidade * dt / maxf(raio_roda, 0.1), TAU)
	for i in eixos.size():
		if is_instance_valid(eixos[i]):
			eixos[i].rotation = base_eixos[i] + Vector3(0.0, clampf(direcao, -1.0, 1.0) * deg_to_rad(esterco_max_graus), 0.0)
	for i in rodas.size():
		if is_instance_valid(rodas[i]):
			rodas[i].rotation = base_rodas[i] + Vector3(giro, 0.0, 0.0)

func reiniciar() -> void:
	fase = 0.0
	giro = 0.0
	roll = 0.0
	pitch = 0.0
	if is_instance_valid(cabine):
		cabine.position = posicao_original
		cabine.rotation = rotacao_original
	for i in eixos.size():
		if is_instance_valid(eixos[i]): eixos[i].rotation = base_eixos[i]
	for i in rodas.size():
		if is_instance_valid(rodas[i]): rodas[i].rotation = base_rodas[i]
