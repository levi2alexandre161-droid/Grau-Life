extends Area3D

signal estado_alterado(mensagem: String)
signal reabastecimento_solicitado(caminhao: Node3D)

@export_node_path("Node") var caminho_jogo: NodePath
@export_range(0.01, 5.0, 0.01) var velocidade_parada := 0.15 # m/s
@export_range(0.0, 10.0, 0.1) var espera_segundos := 0.8
@export_range(0.1, 100.0, 0.5) var taxa_por_segundo := 12.0
@onready var volume := get_node_or_null("CollisionShape3D") as CollisionShape3D
@onready var jogo := get_node_or_null(caminho_jogo)
@onready var gerenciador := get_node_or_null("/root/GameManager")

var tempo_parado := 0.0
var solicitado := false
var estado_atual := ""
var jogo_compativel := false
var jogo_tem_combustivel := false
var gerenciador_tem_pausa := false

func _ready() -> void:
	if is_instance_valid(jogo):
		jogo_compativel = _tem_propriedade(jogo, "truck") and _tem_propriedade(jogo, "speed")
		jogo_tem_combustivel = _tem_propriedade(jogo, "fuel")
	if is_instance_valid(gerenciador): gerenciador_tem_pausa = _tem_propriedade(gerenciador, "pausado")

func _process(delta: float) -> void:
	if not is_instance_valid(jogo) or not is_instance_valid(volume):
		_definir_estado("")
		return
	if is_instance_valid(gerenciador) and gerenciador_tem_pausa and gerenciador.get("pausado") == true: return
	if not jogo_compativel:
		_definir_estado("")
		return
	var caminhao: Node3D = jogo.get("truck") as Node3D
	var velocidade: Variant = jogo.get("speed")
	if not is_instance_valid(caminhao) or not (velocidade is float or velocidade is int):
		_definir_estado("")
		return
	if not _dentro_da_zona(caminhao.global_position):
		tempo_parado = 0.0
		solicitado = false
		_definir_estado("")
		return
	if absf(float(velocidade)) > velocidade_parada:
		tempo_parado = 0.0
		solicitado = false
		_definir_estado("POSTO: PARE PERTO DA BOMBA")
		return
	tempo_parado += maxf(delta, 0.0)
	if tempo_parado < espera_segundos:
		_definir_estado("POSTO: AGUARDE PARA ABASTECER")
		return
	if not solicitado:
		solicitado = true
		reabastecimento_solicitado.emit(caminhao)
	# O jogo atual mantém o combustível do caminhão e o espelha no GameManager.
	# Sem esse contrato, o sinal acima permite ligar outro sistema futuramente.
	if not is_instance_valid(gerenciador) or not gerenciador.has_method("definir_combustivel"):
		_definir_estado("POSTO: REABASTECIMENTO SOLICITADO")
		return
	if not jogo_tem_combustivel:
		_definir_estado("POSTO: REABASTECIMENTO SOLICITADO")
		return
	var valor: Variant = jogo.get("fuel")
	if not (valor is float or valor is int):
		_definir_estado("POSTO: REABASTECIMENTO SOLICITADO")
		return
	var combustivel := clampf(float(valor) + taxa_por_segundo * maxf(delta, 0.0), 0.0, 100.0)
	jogo.set("fuel", combustivel)
	gerenciador.definir_combustivel(combustivel)
	_definir_estado("POSTO: TANQUE CHEIO" if combustivel >= 100.0 else "POSTO: ABASTECENDO")

func _dentro_da_zona(posicao: Vector3) -> bool:
	var caixa := volume.shape as BoxShape3D
	if caixa == null: return false
	var local := volume.to_local(posicao)
	var metade := caixa.size * 0.5
	return absf(local.x) <= metade.x and absf(local.y) <= metade.y and absf(local.z) <= metade.z

func _definir_estado(mensagem: String) -> void:
	if estado_atual == mensagem: return
	estado_atual = mensagem
	estado_alterado.emit(mensagem)

func _tem_propriedade(objeto: Object, nome: StringName) -> bool:
	for propriedade in objeto.get_property_list():
		if propriedade.name == nome: return true
	return false
