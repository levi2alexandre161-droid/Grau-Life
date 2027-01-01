extends RefCounted

# Convenção: os conectores devem ocupar a mesma posição e seus eixos -Z
# devem apontar em sentidos opostos.
static func conectores_alinhados(a: Node3D, b: Node3D, distancia_maxima := 0.15, angulo_maximo_graus := 5.0) -> bool:
	if not is_instance_valid(a) or not is_instance_valid(b): return false
	if a.global_position.distance_to(b.global_position) > distancia_maxima: return false
	var frente_a := -a.global_basis.orthonormalized().z
	var frente_b := -b.global_basis.orthonormalized().z
	return rad_to_deg(frente_a.angle_to(-frente_b)) <= angulo_maximo_graus

static func ponto_na_pista(posicao: Vector3, pistas: Array) -> bool:
	for pista in pistas:
		if not is_instance_valid(pista) or not pista.is_visible_in_tree(): continue
		var local: Vector3 = pista.to_local(posicao)
		if absf(local.x) <= 6.0 and absf(local.z) <= 20.0 and absf(local.y) <= 2.0:
			return true
	return false
