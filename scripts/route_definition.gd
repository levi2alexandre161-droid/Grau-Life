extends Node3D

@export var nome_rota := "Nova rota"
@export_range(0, 100000, 50) var recompensa_base := 500
@export_node_path("Node3D") var coleta: NodePath
@export_node_path("Node3D") var entrega: NodePath
@export var checkpoints: Array[NodePath] = []

func marcador(caminho: NodePath) -> Node3D:
	return get_node_or_null(caminho) as Node3D if not caminho.is_empty() else null
