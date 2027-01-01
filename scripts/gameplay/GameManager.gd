extends Node

signal progresso_alterado(dinheiro: int, entregas: int)
signal entrega_alterada(status: String)
signal notificacao(texto: String)
signal combustivel_alterado(valor: float)
signal integridade_alterada(valor: float)
signal pausa_alterada(valor: bool)

var dinheiro := 0
var entregas := 0
var status_entrega := "em_andamento"
var combustivel := 100.0
var integridade_carga := 100.0
var pausado := false

func _ready() -> void:
	var data := SaveManager.load_progress()
	var saldo: Variant = data.get("dinheiro", 0)
	var total: Variant = data.get("entregas", 0)
	if saldo is int or saldo is float: dinheiro = maxi(0, int(saldo))
	if total is int or total is float: entregas = maxi(0, int(total))
	progresso_alterado.emit(dinheiro, entregas)

func concluir_entrega(recompensa: int) -> bool:
	if status_entrega != "em_andamento": return false
	status_entrega = "concluida"
	dinheiro += maxi(0, recompensa)
	entregas += 1
	var salvo := SaveManager.save_progress({"dinheiro": dinheiro, "entregas": entregas})
	progresso_alterado.emit(dinheiro, entregas)
	entrega_alterada.emit(status_entrega)
	notificacao.emit("ENTREGA CONCLUÍDA  + R$ %d" % recompensa if salvo else "ENTREGA CONCLUÍDA  /  ERRO AO SALVAR")
	return true

func reiniciar_entrega() -> void:
	status_entrega = "em_andamento"
	entrega_alterada.emit(status_entrega)

func definir_combustivel(valor: float) -> void:
	var anterior := roundi(combustivel)
	combustivel = clampf(valor, 0.0, 100.0)
	if roundi(combustivel) != anterior: combustivel_alterado.emit(combustivel)

func definir_integridade(valor: float) -> void:
	var anterior := roundi(integridade_carga)
	integridade_carga = clampf(valor, 0.0, 100.0)
	if roundi(integridade_carga) != anterior: integridade_alterada.emit(integridade_carga)

func definir_pausa(valor: bool) -> void:
	if pausado == valor: return
	pausado = valor
	pausa_alterada.emit(pausado)

func falhar_entrega() -> void:
	if status_entrega != "em_andamento": return
	status_entrega = "falhou"
	entrega_alterada.emit(status_entrega)
