extends Control

# Limites em metros do mundo: X para horizontal, Z para vertical.
@export var limite_x_min := -40.0
@export var limite_x_max := 120.0
@export var limite_z_min := -1000.0
@export var limite_z_max := 100.0
@export_range(0.1, 3.0, 0.1) var escala_icones := 1.0
@export_node_path("Node3D") var caminho_caminhao: NodePath
@export_node_path("Node3D") var caminho_entrega: NodePath
@export_node_path("Node3D") var caminho_jogo: NodePath

@onready var caminhao := get_node_or_null(caminho_caminhao) as Node3D
@onready var entrega := get_node_or_null(caminho_entrega) as Node3D
@onready var jogo := get_node_or_null(caminho_jogo)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(_delta: float) -> void:
	if not is_instance_valid(jogo):
		visible = false
		return
	visible = not GameManager.pausado
	if visible and is_instance_valid(caminhao) and is_instance_valid(entrega):
		queue_redraw()

func mapear(posicao: Vector3) -> Vector2:
	var area := Rect2(Vector2(14, 14), size - Vector2(28, 28))
	var largura := maxf(limite_x_max - limite_x_min, 0.001)
	var comprimento := maxf(limite_z_max - limite_z_min, 0.001)
	return area.position + area.size * Vector2(
		clampf((posicao.x - limite_x_min) / largura, 0.0, 1.0),
		clampf((posicao.z - limite_z_min) / comprimento, 0.0, 1.0))

func _draw() -> void:
	if not is_instance_valid(caminhao) or not is_instance_valid(entrega): return
	draw_rect(Rect2(Vector2.ZERO, size), Color("0b1420e8"))
	# Desenha os centros das peças reais, inclusive curvas.
	if is_instance_valid(jogo):
		for pista in jogo.roads:
			if not is_instance_valid(pista) or not pista.is_visible_in_tree(): continue
			draw_line(mapear(pista.to_global(Vector3(0, 0, 20))), mapear(pista.to_global(Vector3(0, 0, -20))), Color("718093"), 5.0)
	var casa := mapear(entrega.global_position)
	var r := 5.0 * escala_icones
	draw_rect(Rect2(casa - Vector2(r, r), Vector2(r * 2, r * 2)), Color("ffd05b"))
	var pos := mapear(caminhao.global_position)
	# A frente local é -Z; usar a base global preserva a rotação do pai.
	var frente3 := -caminhao.global_basis.z
	var frente := Vector2(frente3.x, frente3.z).normalized()
	if frente.length_squared() < 0.001: frente = Vector2.UP
	var lado := Vector2(-frente.y, frente.x)
	var tam := 8.0 * escala_icones
	draw_colored_polygon(PackedVector2Array([pos + frente * tam, pos - frente * tam * .7 + lado * tam * .6, pos - frente * tam * .7 - lado * tam * .6]), Color("64f0c0"))
