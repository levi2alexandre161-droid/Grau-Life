extends Area3D

@export_range(0, 100000, 50) var recompensa := 500
@export_range(0.01, 5.0, 0.01) var velocidade_parada := 0.1 # m/s
@onready var volume := get_node_or_null("CollisionShape3D") as CollisionShape3D

# O caminhão atual é Node3D, não um PhysicsBody3D. O volume da área
# é consultado em coordenadas locais para respeitar rotação e escala.
func verificar_caminhao(caminhao: Node3D, velocidade: float) -> bool:
	if GameManager.status_entrega != "em_andamento" or absf(velocidade) >= velocidade_parada:
		return false
	if not is_instance_valid(caminhao) or not is_instance_valid(volume): return false
	var caixa := volume.shape as BoxShape3D
	if caixa == null: return false
	var ponto := volume.to_local(caminhao.global_position)
	var metade := caixa.size * 0.5
	if absf(ponto.x) > metade.x or absf(ponto.y) > metade.y or absf(ponto.z) > metade.z:
		return false
	return GameManager.concluir_entrega(recompensa)
