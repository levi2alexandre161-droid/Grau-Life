@tool
extends Node3D

# Coloque instâncias de trecho_modular.tscn como filhos diretos, na ordem da pista.
# Rotacione cada filho em Y (curva) e X (inclinação) antes de organizar.
@export_tool_button("Alinhar segmentos", "Callable") var alinhar_botao = alinhar_segmentos
@export_range(0.0, 1.0, 0.01) var sobreposicao := 0.75

func alinhar_segmentos() -> void:
	var saida := Vector3.ZERO
	for segmento in get_children():
		if not segmento is Node3D: continue
		var entrada := segmento.get_node_or_null("Entrada") as Marker3D
		var fim := segmento.get_node_or_null("Saida") as Marker3D
		if not entrada or not fim: continue
		var base: Basis = segmento.basis.orthonormalized()
		segmento.position = saida - base * entrada.position
		saida = segmento.position + base * fim.position + base.z * sobreposicao
