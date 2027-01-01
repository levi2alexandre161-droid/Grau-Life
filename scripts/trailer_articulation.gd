extends Node3D

# Coordenadas locais: o cavalo aponta para -Z e a traseira fica em +Z.
@export var engate_pos := Vector3(0, 1.0, 0.9)
@export var pino_rei_pos := Vector3(0, 1.0, -2.8)
@export_range(0.5, 20.0, 0.1) var distancia_engate := 4.0
@export_range(5.0, 85.0, 1.0) var angulo_max_graus := 65.0
@export_range(0.1, 3.0, 0.1) var suavizacao_articulacao := 1.0

var cavalo: Node3D
var angulo := 0.0
var ultimo_engate := Vector3.ZERO
var inicializado := false

func iniciar(no_cavalo: Node3D) -> void:
	cavalo = no_cavalo
	alinhar()

func _angulo_cavalo() -> float:
	var frente := -cavalo.global_basis.z
	return atan2(-frente.x, -frente.z)

func alinhar() -> void:
	if not is_instance_valid(cavalo): return
	angulo = _angulo_cavalo()
	ultimo_engate = cavalo.to_global(engate_pos)
	inicializado = true
	_posicionar(ultimo_engate)

func _posicionar(engate: Vector3) -> void:
	var base := Basis(Vector3.UP, angulo)
	global_transform = Transform3D(base, engate - base * pino_rei_pos)

# Integra o deslocamento do engate sobre a direção lateral da carreta.
# O sinal do deslocamento diferencia avanço de ré, sem juntas físicas.
func atualizar(_delta: float, velocidade: float) -> void:
	if not is_instance_valid(cavalo): return
	if not inicializado:
		alinhar()
		return
	var engate := cavalo.to_global(engate_pos)
	var deslocamento := engate - ultimo_engate
	deslocamento.y = 0.0
	if absf(velocidade) > 0.03 and deslocamento.length_squared() > 0.000001:
		var passos := clampi(ceili(deslocamento.length() / 0.25), 1, 100)
		var passo := deslocamento / passos
		var limite := deg_to_rad(clampf(angulo_max_graus, 5.0, 85.0))
		for i in passos:
			var direita := Basis(Vector3.UP, angulo).x
			angulo -= atan2(passo.dot(direita), maxf(distancia_engate, 0.5)) * maxf(suavizacao_articulacao, 0.0)
			var diferenca := wrapf(angulo - _angulo_cavalo(), -PI, PI)
			angulo = _angulo_cavalo() + clampf(diferenca, -limite, limite)
	ultimo_engate = engate
	_posicionar(engate)
