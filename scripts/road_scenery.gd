extends Node3D

# Recursos compartilhados e lotes por setor mantêm o descarte eficiente.
@export var ativo := true:
	set(valor):
		ativo = valor
		if is_inside_tree() and is_node_ready(): _sincronizar_visibilidade()
@export_range(8.0, 200.0, 1.0) var espacamento_postes := 40.0
@export_range(8.0, 200.0, 1.0) var espacamento_arvores := 24.0
@export_range(50.0, 1000.0, 10.0) var distancia_visao := 280.0
@export_range(40.0, 400.0, 10.0) var tamanho_setor := 160.0
@export_node_path("Node3D") var caminho_referencia := NodePath("../Caminhao")
@export var zonas_exclusao: Array[NodePath] = []
@export_range(0.0, 50.0, 1.0) var distancia_estruturas := 12.0
@export_group("Cores")
@export var cor_faixa_central := Color("e9c24e")
@export var cor_faixa_lateral := Color("e7e7d8")
@export var cor_acostamento := Color("5a574d")
@export var cor_poste := Color("4b514d")
@export var cor_tronco := Color("5e4533")
@export var cor_copa := Color("416e49")
@export var cor_arbusto := Color("638052")
@export var cor_luz_poste := Color("ffd48a")
@export_range(0.0, 3.0, 0.1) var intensidade_luz_poste := 0.65

var lotes: Array[MultiMeshInstance3D] = []
var elementos_originais: Array[Dictionary] = []
var recursos: Dictionary = {}
var elementos_por_setor: Dictionary = {}
var limites_por_lote: Dictionary = {}
var exibindo := false
var referencia: Node3D
var estruturas: Array[Node3D] = []
var tempo_descarte := 0.0

func _ready() -> void:
	referencia = get_node_or_null(caminho_referencia) as Node3D if not caminho_referencia.is_empty() else null
	visibility_changed.connect(_sincronizar_visibilidade)
	call_deferred("reconstruir")

func _process(delta: float) -> void:
	if not exibindo: return
	tempo_descarte -= delta
	if tempo_descarte <= 0.0:
		tempo_descarte = 0.25
		_atualizar_descarte()

func _exit_tree() -> void:
	_restaurar_originais()

func reconstruir() -> void:
	_restaurar_originais()
	for lote in lotes:
		if is_instance_valid(lote): lote.queue_free()
	lotes.clear()
	limites_por_lote.clear()
	elementos_originais.clear()
	elementos_por_setor.clear()
	estruturas.clear()
	for caminho in zonas_exclusao:
		var estrutura := get_node_or_null(caminho) as Node3D if not caminho.is_empty() else null
		if is_instance_valid(estrutura): estruturas.append(estrutura)
	_criar_recursos()
	var raiz := get_parent()
	if not is_instance_valid(raiz): return
	for pista in get_tree().get_nodes_in_group("asfalto"):
		if not pista is Node3D or not raiz.is_ancestor_of(pista) or not pista.is_visible_in_tree(): continue
		_guardar_marcas_existentes(pista)
		_adicionar_trecho(pista)
	_criar_lotes()
	_sincronizar_visibilidade()

func _material(cor: Color, emissao := 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = cor
	material.roughness = 0.95
	if emissao > 0.0:
		material.emission_enabled = true
		material.emission = cor
		material.emission_energy_multiplier = emissao
	return material

func _caixa(tamanho: Vector3, cor: Color, emissao := 0.0) -> BoxMesh:
	var mesh := BoxMesh.new()
	mesh.size = tamanho
	mesh.material = _material(cor, emissao)
	return mesh

func _criar_recursos() -> void:
	recursos = {
		"central": _caixa(Vector3(0.15, 0.025, 4.0), cor_faixa_central),
		"lateral": _caixa(Vector3(0.14, 0.025, 40.0), cor_faixa_lateral),
		"acostamento": _caixa(Vector3(2.0, 0.08, 40.0), cor_acostamento),
		"poste": _caixa(Vector3(0.16, 4.8, 0.16), cor_poste),
		"luminaria": _caixa(Vector3(0.42, 0.18, 0.42), cor_luz_poste, intensidade_luz_poste),
		"tronco": _caixa(Vector3(0.32, 2.4, 0.32), cor_tronco)
	}
	var copa := SphereMesh.new()
	copa.radius = 1.45
	copa.height = 2.9
	copa.radial_segments = 8
	copa.rings = 4
	copa.material = _material(cor_copa)
	recursos["copa"] = copa
	var arbusto := SphereMesh.new()
	arbusto.radius = 0.65
	arbusto.height = 0.9
	arbusto.radial_segments = 8
	arbusto.rings = 4
	arbusto.material = _material(cor_arbusto)
	recursos["arbusto"] = arbusto

func _guardar_marcas_existentes(pista: Node3D) -> void:
	# Apenas os elementos visuais reconhecidos são alternados; piso e colisão ficam intactos.
	var nomes := ["Faixa0", "Faixa1", "Faixa2", "Faixa3", "Faixa4", "Borda0", "Borda1", "AcostamentoEsquerdo", "AcostamentoDireito"]
	for child in pista.get_children():
		if child is MeshInstance3D and child.name in nomes:
			elementos_originais.append({"node": child, "visible": child.visible})

func _restaurar_originais() -> void:
	for registro in elementos_originais:
		var objeto: Variant = registro.node
		if is_instance_valid(objeto): objeto.visible = registro.visible
	exibindo = false

func _sincronizar_visibilidade() -> void:
	var usar := ativo and is_visible_in_tree()
	for registro in elementos_originais:
		var objeto: Variant = registro.node
		if is_instance_valid(objeto): objeto.visible = false if usar else registro.visible
	exibindo = usar
	_atualizar_descarte()

func _atualizar_descarte() -> void:
	# Descarte por CPU também funciona no renderer Compatibility.
	# Usa a distância ao limite do lote, evitando sumiço nas bordas do setor.
	var alcance := maxf(distancia_visao, 1.0)
	for lote in lotes:
		if not is_instance_valid(lote): continue
		if not exibindo or not is_instance_valid(referencia):
			lote.visible = exibindo
			continue
		if not limites_por_lote.has(lote):
			lote.visible = true
			continue
		var caixa: AABB = global_transform * limites_por_lote[lote]
		var centro := caixa.get_center()
		var delta := referencia.global_position - centro
		var dx := maxf(absf(delta.x) - caixa.size.x * 0.5, 0.0)
		var dz := maxf(absf(delta.z) - caixa.size.z * 0.5, 0.0)
		lote.visible = dx * dx + dz * dz <= alcance * alcance

func _perto_de_estrutura(posicao_local: Vector3) -> bool:
	var limite := maxf(distancia_estruturas, 0.0)
	if limite <= 0.0: return false
	var posicao_global := to_global(posicao_local)
	for estrutura in estruturas:
		if not is_instance_valid(estrutura): continue
		var delta := estrutura.global_position - posicao_global
		if Vector2(delta.x, delta.z).length_squared() < limite * limite: return true
	return false

func _colocar(tipo: String, transformacao: Transform3D) -> void:
	var setor := maxf(tamanho_setor, 40.0)
	var origem := transformacao.origin
	# Centros na origem agrupam os dois lados da estrada no mesmo setor.
	var indice := Vector2i(floori((origem.x + setor * 0.5) / setor), floori((origem.z + setor * 0.5) / setor))
	if not elementos_por_setor.has(indice): elementos_por_setor[indice] = {}
	var grupos: Dictionary = elementos_por_setor[indice]
	if not grupos.has(tipo): grupos[tipo] = []
	grupos[tipo].append(transformacao)

func _amostras(pista: Node3D, intervalo: float, deslocamento: float) -> Array[float]:
	var resultado: Array[float] = []
	var tamanho := 40.0
	var passo := maxf(intervalo, 1.0)
	# Mantém a fase entre peças retas; em curvas a fase aproxima a continuidade.
	var frente := pista.global_basis.z.normalized()
	var fase := fposmod(pista.global_position.dot(frente) - tamanho * 0.5 - deslocamento, passo)
	var z := -tamanho * 0.5 + fposmod(passo - fase, passo)
	while z < tamanho * 0.5 - 0.001:
		resultado.append(z)
		z += passo
	return resultado

func _adicionar_trecho(pista: Node3D) -> void:
	var base := global_transform.affine_inverse() * pista.global_transform
	for z in _amostras(pista, 8.0, 0.0):
		_colocar("central", base * Transform3D(Basis.IDENTITY, Vector3(0, 0.035, z)))
	for lado in [-1, 1]:
		_colocar("lateral", base * Transform3D(Basis.IDENTITY, Vector3(lado * 6.65, 0.035, 0)))
		_colocar("acostamento", base * Transform3D(Basis.IDENTITY, Vector3(lado * 8.0, -0.05, 0)))
		for z in _amostras(pista, espacamento_postes, 8.0):
			var base_poste := base * Transform3D(Basis.IDENTITY, Vector3(lado * 10.5, 0, z))
			if _perto_de_estrutura(base_poste.origin): continue
			_colocar("poste", base_poste * Transform3D(Basis.IDENTITY, Vector3(0, 2.4, 0)))
			_colocar("luminaria", base_poste * Transform3D(Basis.IDENTITY, Vector3(0, 4.85, 0)))
		for z in _amostras(pista, espacamento_arvores, 13.0):
			var arvore := base * Transform3D(Basis.IDENTITY, Vector3(lado * 28.0, 0, z))
			if _perto_de_estrutura(arvore.origin): continue
			_colocar("tronco", arvore * Transform3D(Basis.IDENTITY, Vector3(0, 1.2, 0)))
			_colocar("copa", arvore * Transform3D(Basis.IDENTITY, Vector3(0, 3.35, 0)))
		for z in _amostras(pista, espacamento_arvores * 1.5, 7.0):
			var arbusto := base * Transform3D(Basis.IDENTITY, Vector3(lado * 13.0, 0.4, z))
			if not _perto_de_estrutura(arbusto.origin): _colocar("arbusto", arbusto)

func _criar_lotes() -> void:
	var setor := maxf(tamanho_setor, 40.0)
	for indice in elementos_por_setor:
		var origem := Vector3(indice.x * setor, 0.0, indice.y * setor)
		var grupos: Dictionary = elementos_por_setor[indice]
		for tipo in grupos:
			var transforms: Array = grupos[tipo]
			if transforms.is_empty(): continue
			var minimo := Vector3(INF, INF, INF)
			var maximo := Vector3(-INF, -INF, -INF)
			var instancias := MultiMesh.new()
			instancias.transform_format = MultiMesh.TRANSFORM_3D
			instancias.mesh = recursos[tipo]
			instancias.instance_count = transforms.size()
			for i in transforms.size():
				var xf: Transform3D = transforms[i]
				minimo = minimo.min(xf.origin)
				maximo = maximo.max(xf.origin)
				xf.origin -= origem
				instancias.set_instance_transform(i, xf)
			var lote := MultiMeshInstance3D.new()
			lote.name = "%s_%d_%d" % [tipo, indice.x, indice.y]
			lote.multimesh = instancias
			lote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lote.visibility_range_end = maxf(distancia_visao, 1.0) + setor * 0.72 + 25.0
			lote.position = origem
			add_child(lote)
			# Margem conservadora cobre o comprimento das faixas/acostamentos.
			limites_por_lote[lote] = AABB(minimo - Vector3(25, 6, 25), maximo - minimo + Vector3(50, 12, 50))
			lotes.append(lote)
