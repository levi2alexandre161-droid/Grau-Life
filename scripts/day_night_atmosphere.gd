extends Node3D

signal modo_alterado(nome: String)

enum Modo { AUTOMATICO, DIA, FIM_DE_TARDE, NOITE }
@export var modo_inicial: Modo = Modo.AUTOMATICO
@export_node_path("WorldEnvironment") var caminho_ambiente: NodePath
@export_node_path("DirectionalLight3D") var caminho_sol: NodePath
@export_group("Cores do céu")
@export var cor_ceu_dia := Color("8acded")
@export var cor_ceu_fim_de_tarde := Color("bd8179")
@export var cor_ceu_noite := Color("14223a")
@export_group("Qualidade e iluminação")
@export_range(0.0, 0.02, 0.0001) var densidade_nevoa := 0.001
@export_range(0.0, 3.0, 0.05) var intensidade_luz := 1.0
@export_range(10.0, 150.0, 5.0) var distancia_sombras := 60.0
@export var sombras_ativas := true
@export_range(60.0, 3600.0, 10.0) var duracao_ciclo_segundos := 900.0

var modo: Modo = Modo.AUTOMATICO
var luminosidade := 1.0
var relogio := 0.36
var ambiente: WorldEnvironment
var sol: DirectionalLight3D
var configuracao: Environment

func _ready() -> void:
	ambiente = get_node_or_null(caminho_ambiente) as WorldEnvironment
	sol = get_node_or_null(caminho_sol) as DirectionalLight3D
	if ambiente and ambiente.environment:
		# Evita que duas instâncias da cena alterem o mesmo recurso.
		ambiente.environment = ambiente.environment.duplicate(true)
		configuracao = ambiente.environment
	modo = modo_inicial
	aplicar_atmosfera()

func _process(delta: float) -> void:
	if GameManager.pausado: return
	if modo == Modo.AUTOMATICO:
		relogio = fposmod(relogio + delta / maxf(duracao_ciclo_segundos, 1.0), 1.0)
		aplicar_atmosfera()

func alternar_modo() -> String:
	modo = (int(modo) + 1) % 4 as Modo
	aplicar_atmosfera()
	var nome := nome_modo()
	modo_alterado.emit(nome)
	return nome

func nome_modo() -> String:
	match modo:
		Modo.DIA: return "DIA"
		Modo.FIM_DE_TARDE: return "TARDE"
		Modo.NOITE: return "NOITE"
		_: return "AUTO"

func aplicar_atmosfera() -> void:
	var crepusculo := 0.0
	match modo:
		Modo.DIA: luminosidade = 1.0
		Modo.FIM_DE_TARDE:
			luminosidade = 0.35
			crepusculo = 1.0
		Modo.NOITE: luminosidade = 0.0
		_:
			luminosidade = clampf(sin((relogio - .23) * TAU) * .5 + .5, 0.0, 1.0)
			crepusculo = pow(1.0 - absf(luminosidade * 2.0 - 1.0), 3.0) * 0.8
	var cor_base := cor_ceu_noite.lerp(cor_ceu_dia, luminosidade)
	var cor := cor_base.lerp(cor_ceu_fim_de_tarde, crepusculo)
	if is_instance_valid(configuracao):
		configuracao.background_mode = Environment.BG_COLOR
		configuracao.background_color = cor
		configuracao.ambient_light_energy = 0.18 + luminosidade * 0.55
		configuracao.fog_enabled = densidade_nevoa > 0.0
		configuracao.fog_mode = Environment.FOG_MODE_EXPONENTIAL
		configuracao.fog_density = maxf(densidade_nevoa, 0.0)
		configuracao.fog_light_color = cor.lerp(Color.WHITE, 0.18)
	if is_instance_valid(sol):
		sol.rotation_degrees.x = lerpf(-8.0, -78.0, luminosidade)
		sol.light_energy = maxf(intensidade_luz, 0.0) * (0.12 + luminosidade * 0.88)
		sol.light_color = Color.WHITE.lerp(Color("ffc49a"), crepusculo * 0.45)
		sol.shadow_enabled = sombras_ativas
		sol.directional_shadow_max_distance = maxf(distancia_sombras, 1.0)
