extends Control

# Caminhos opcionais para quem criar uma HUD própria no editor.
@export_group("Informações opcionais")
@export_node_path("Label") var velocidade_label: NodePath
@export_node_path("Label") var combustivel_label: NodePath
@export_node_path("Label") var carga_label: NodePath
@export_node_path("Label") var dinheiro_label: NodePath
@export_node_path("Label") var status_label: NodePath
@export_group("Botões opcionais")
@export_node_path("BaseButton") var acelerar_botao: NodePath
@export_node_path("BaseButton") var frear_botao: NodePath
@export_node_path("BaseButton") var esquerda_botao: NodePath
@export_node_path("BaseButton") var direita_botao: NodePath
@export_node_path("BaseButton") var camera_botao: NodePath
@export_node_path("BaseButton") var reiniciar_botao: NodePath
@export_node_path("Node") var jogo_path: NodePath

var jogo: Node
var resumo: PanelContainer
var resumo_texto: Label
var saldo := 0
var combustivel := 100.0
var integridade := 100.0
var status := "em_andamento"
var pausado := false
var jogo_tem_velocidade := false

func _ready() -> void:
	jogo = get_node_or_null(jogo_path) if not jogo_path.is_empty() else null
	if is_instance_valid(jogo) and not velocidade_label.is_empty():
		for propriedade in jogo.get_property_list():
			if propriedade.name == "speed":
				jogo_tem_velocidade = true
				break
	GameManager.progresso_alterado.connect(_ao_progresso)
	GameManager.combustivel_alterado.connect(_ao_combustivel)
	GameManager.integridade_alterada.connect(_ao_integridade)
	GameManager.entrega_alterada.connect(_ao_status)
	GameManager.pausa_alterada.connect(_ao_pausa)
	saldo = GameManager.dinheiro
	combustivel = GameManager.combustivel
	integridade = GameManager.integridade_carga
	status = GameManager.status_entrega
	pausado = GameManager.pausado
	_criar_resumo()
	_conectar_botoes()
	_atualizar()

func _criar_resumo() -> void:
	resumo = PanelContainer.new()
	resumo.name = "ResumoViagem"
	resumo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	resumo.set_anchors_preset(Control.PRESET_CENTER)
	resumo.offset_left = -165
	resumo.offset_top = 115
	resumo.offset_right = 165
	resumo.offset_bottom = 190
	resumo_texto = Label.new()
	resumo_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	resumo_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	resumo_texto.add_theme_font_size_override("font_size", 17)
	resumo.add_child(resumo_texto)
	add_child(resumo)

func _conectar_botoes() -> void:
	if not is_instance_valid(jogo): return
	for item in [[acelerar_botao, "GÁS"], [frear_botao, "FREIO"], [esquerda_botao, "ESQ"], [direita_botao, "DIR"]]:
		var botao := get_node_or_null(item[0]) as BaseButton if not item[0].is_empty() else null
		if not botao: continue
		var down := Callable(jogo, "hold_start").bind(item[1])
		var up := Callable(jogo, "hold_end").bind(item[1])
		if jogo.has_method("hold_start") and not botao.button_down.is_connected(down): botao.button_down.connect(down)
		if jogo.has_method("hold_end") and not botao.button_up.is_connected(up): botao.button_up.connect(up)
	for item in [[camera_botao, "CÂMERA"], [reiniciar_botao, "REINICIAR"]]:
		var botao := get_node_or_null(item[0]) as BaseButton if not item[0].is_empty() else null
		if not botao or not jogo.has_method("action"): continue
		var acionada := Callable(jogo, "action").bind(item[1])
		if not botao.pressed.is_connected(acionada): botao.pressed.connect(acionada)

func formatar_velocidade(metros_por_segundo: float) -> String:
	return "%d km/h" % roundi(absf(metros_por_segundo) * 3.6)

func formatar_porcentagem(valor: float) -> String:
	return "%d%%" % roundi(clampf(valor, 0.0, 100.0))

func formatar_dinheiro(valor: int) -> String:
	return "$ %d" % valor

func _process(_delta: float) -> void:
	if jogo_tem_velocidade and is_instance_valid(jogo): _escrever(velocidade_label, formatar_velocidade(jogo.speed))

func _escrever(caminho: NodePath, texto: String) -> void:
	if caminho.is_empty(): return
	var campo := get_node_or_null(caminho) as Label
	if campo: campo.text = texto

func _atualizar() -> void:
	_escrever(combustivel_label, formatar_porcentagem(combustivel))
	_escrever(carga_label, formatar_porcentagem(integridade))
	_escrever(dinheiro_label, formatar_dinheiro(saldo))
	_escrever(status_label, "PAUSADO" if pausado else status.to_upper())
	if is_instance_valid(resumo):
		resumo.visible = status in ["concluida", "falhou"] and not pausado
		resumo_texto.text = ("ENTREGA CONCLUÍDA" if status == "concluida" else "ENTREGA FALHOU") + "\nSaldo: " + formatar_dinheiro(saldo) + "  |  Carga: " + formatar_porcentagem(integridade) + "\nToque em REINICIAR para outra viagem"

func _ao_progresso(valor: int, _entregas: int) -> void:
	saldo = valor
	_atualizar()

func _ao_combustivel(valor: float) -> void:
	combustivel = valor
	_atualizar()

func _ao_integridade(valor: float) -> void:
	integridade = valor
	_atualizar()

func _ao_status(valor: String) -> void:
	status = valor
	_atualizar()

func _ao_pausa(valor: bool) -> void:
	pausado = valor
	_atualizar()
