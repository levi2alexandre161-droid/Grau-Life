extends Node3D

signal rota_alterada(nome: String, recompensa: int)
signal checkpoint_alcancado(indice: int)

@export var rotas: Array[NodePath] = []
@export_range(0, 100, 1) var rota_inicial := 0
@export_range(1.0, 30.0, 0.5) var raio_checkpoint := 8.0
@export_node_path("Node3D") var caminho_jogo: NodePath
@export_node_path("Node3D") var caminho_caminhao: NodePath
@export_node_path("Node3D") var caminho_area_entrega: NodePath
@export_node_path("Node3D") var caminho_galpao: NodePath

var indice_rota := -1
var ultimo_checkpoint := -1
var jogo: Node3D
var caminhao: Node3D
var area_entrega: Node3D
var galpao: Node3D
var deslocamento_galpao := Transform3D.IDENTITY
var rota: Node3D
const RoadHelper = preload("res://scripts/road_segment_helper.gd")

func _ready() -> void:
	jogo = get_node_or_null(caminho_jogo) as Node3D
	caminhao = get_node_or_null(caminho_caminhao) as Node3D
	area_entrega = get_node_or_null(caminho_area_entrega) as Node3D
	galpao = get_node_or_null(caminho_galpao) as Node3D
	if area_entrega and galpao:
		deslocamento_galpao = area_entrega.global_transform.affine_inverse() * galpao.global_transform
	selecionar_rota(rota_inicial)

func selecionar_rota(indice: int) -> bool:
	if indice < 0 or indice >= rotas.size(): return false
	var candidata := get_node_or_null(rotas[indice]) as Node3D
	if not candidata or not candidata.has_method("marcador"): return false
	var coleta: Node3D = candidata.marcador(candidata.coleta)
	var entrega: Node3D = candidata.marcador(candidata.entrega)
	if not coleta or not entrega or not area_entrega: return false
	rota = candidata
	indice_rota = indice
	ultimo_checkpoint = -1
	area_entrega.global_transform = entrega.global_transform
	if galpao: galpao.global_transform = entrega.global_transform * deslocamento_galpao
	var zona := area_entrega.get_node_or_null("ZonaEntrega")
	if zona: zona.recompensa = rota.recompensa_base
	rota_alterada.emit(rota.nome_rota, rota.recompensa_base)
	return true

func reiniciar_checkpoints() -> void:
	ultimo_checkpoint = -1

func atualizar_checkpoints() -> void:
	if not is_instance_valid(rota) or not is_instance_valid(caminhao): return
	var proximo := ultimo_checkpoint + 1
	if proximo >= rota.checkpoints.size(): return
	var ponto: Node3D = rota.marcador(rota.checkpoints[proximo])
	if not ponto: return
	var delta := caminhao.global_position - ponto.global_position
	if Vector2(delta.x, delta.z).length() <= raio_checkpoint and absf(delta.y) < 3.0:
		ultimo_checkpoint = proximo
		checkpoint_alcancado.emit(proximo)

func _ponto_livre(ponto: Node3D) -> bool:
	if not is_instance_valid(ponto) or not is_instance_valid(jogo) or not is_instance_valid(caminhao): return false
	if not RoadHelper.ponto_na_pista(ponto.global_position, jogo.roads): return false
	if not caminhao.is_inside_tree() or caminhao.get_world_3d() == null: return false
	var box := BoxShape3D.new()
	box.size = Vector3(2.2, 3.0, 7.5)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.transform = ponto.global_transform.orthonormalized() * Transform3D(Basis.IDENTITY, Vector3(0, 1.7, 0))
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return caminhao.get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()

# Prefere o checkpoint mais recente; se ocupado ou fora da estrada,
# tenta os anteriores e por último a coleta/início. Não teleporta sem lugar livre.
func recuperar_caminhao() -> bool:
	if not is_instance_valid(rota) or not is_instance_valid(caminhao) or not is_instance_valid(jogo): return false
	for indice in range(mini(ultimo_checkpoint, rota.checkpoints.size() - 1), -1, -1):
		var ponto: Node3D = rota.marcador(rota.checkpoints[indice])
		if _ponto_livre(ponto):
			jogo.recuperar_em(ponto.global_transform)
			return true
	var inicio: Node3D = rota.marcador(rota.coleta)
	if _ponto_livre(inicio):
		jogo.recuperar_em(inicio.global_transform)
		return true
	return false
