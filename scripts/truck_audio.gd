extends Node3D

# Sons opcionais: podem permanecer vazios enquanto os arquivos não existirem.
@export var motor_loop: AudioStreamPlayer3D
@export var freio_ar: AudioStreamPlayer3D
@export var impacto: AudioStreamPlayer3D
@export var entrega_ok: AudioStreamPlayer3D
@export_range(0.1, 30.0, 0.1) var limite_impacto := 3.0 # variação de velocidade em m/s
@export_range(0.1, 5.0, 0.1) var intervalo_impacto := 0.7
@export_range(0.1, 15.0, 0.1) var suavizacao_motor := 3.0

var velocidade_anterior := 0.0
var cooldown := 0.0
var estava_freando := false
var pausado := false

func _ready() -> void:
	GameManager.entrega_alterada.connect(_ao_mudar_entrega)
	GameManager.pausa_alterada.connect(_ao_mudar_pausa)
	_ao_mudar_pausa(GameManager.pausado)

func _ao_mudar_entrega(status: String) -> void:
	if status == "concluida" and not pausado:
		_tocar(entrega_ok)

func _ao_mudar_pausa(valor: bool) -> void:
	pausado = valor
	for player in [motor_loop, freio_ar, impacto, entrega_ok]:
		if is_instance_valid(player): player.stream_paused = valor

func _tocar(player: AudioStreamPlayer3D) -> void:
	if is_instance_valid(player) and player.stream != null and not pausado:
		player.play()

# Use após um teleporte/recuperação para não confundir reset com colisão.
func sincronizar_velocidade(velocidade: float) -> void:
	velocidade_anterior = velocidade
	estava_freando = false

# Pode ser chamado por uma futura física de colisão com a variação em m/s.
func registrar_impacto(delta_velocidade: float) -> bool:
	if pausado or cooldown > 0.0 or absf(delta_velocidade) < limite_impacto:
		return false
	if not is_instance_valid(impacto) or impacto.stream == null:
		return false
	_tocar(impacto)
	cooldown = intervalo_impacto
	return true

func atualizar(delta: float, velocidade: float, maxima: float, acelerando: bool, freando: bool) -> void:
	if pausado: return
	var dt := clampf(delta, 0.0, 0.1)
	cooldown = maxf(0.0, cooldown - dt)
	# Só detecta uma perda brusca; frenagem normal é gradual na simulação atual.
	registrar_impacto(maxf(0.0, absf(velocidade_anterior) - absf(velocidade)))
	velocidade_anterior = velocidade
	if freando and not estava_freando:
		_tocar(freio_ar)
	estava_freando = freando
	if not is_instance_valid(motor_loop) or motor_loop.stream == null: return
	if not motor_loop.playing: motor_loop.play()
	var proporcao := clampf(absf(velocidade) / maxf(maxima, 0.1), 0.0, 1.0)
	var pitch_alvo := clampf(0.8 + proporcao * 0.5 + (0.12 if acelerando else 0.0), 0.7, 1.5)
	var volume_alvo := clampf(-17.0 + proporcao * 7.0 + (3.0 if acelerando else 0.0), -24.0, -6.0)
	var peso := 1.0 - exp(-suavizacao_motor * dt)
	motor_loop.pitch_scale = clampf(lerpf(motor_loop.pitch_scale, pitch_alvo, peso), 0.7, 1.5)
	motor_loop.volume_db = clampf(lerpf(motor_loop.volume_db, volume_alvo, peso), -24.0, -6.0)
