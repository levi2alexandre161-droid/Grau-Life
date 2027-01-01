extends RefCounted

# Convenção: os conectores devem ocupar a mesma posição e seus eixos -Z
# devem apontar em sentidos opostos.
static func conectores_alinhados(a: Node3D, b: Node3D, distancia_maxima := 0.15, angulo_maximo_graus := 5.0) -> bool:
	if not is_instance_valid(a) or not is_instance_valid(b): return false
	if a.global_position.distance_to(b.global_position) > distancia_maxima: return false
	var frente_a := -a.global_basis.orthonormalized().z
	var frente_b := -b.global_basis.orthonormalized().z
	return rad_to_deg(frente_a.angle_to(-frente_b)) <= angulo_maximo_graus

static func superficie(posicao: Vector3, pistas: Array) -> Dictionary:
	var melhor := {}
	var menor_diferenca := INF
	for pista in pistas:
		if not is_instance_valid(pista) or not pista.is_visible_in_tree(): continue
		var transformacao: Transform3D = pista.global_transform
		var normal := transformacao.basis.y.normalized()
		if absf(normal.y) < 0.2: continue
		var origem := transformacao.origin
		var altura := origem.y - (normal.x * (posicao.x - origem.x) + normal.z * (posicao.z - origem.z)) / normal.y
		var diferenca := absf(altura - posicao.y)
		if diferenca > 2.0 or diferenca >= menor_diferenca: continue
		var local: Vector3 = pista.to_local(Vector3(posicao.x, altura, posicao.z))
		if absf(local.x) <= 6.6 and absf(local.z) <= 20.08:
			melhor = {"altura": altura, "pista": pista}
			menor_diferenca = diferenca
	return melhor

static func ponto_na_pista(posicao: Vector3, pistas: Array) -> bool:
	return not superficie(posicao, pistas).is_empty()
