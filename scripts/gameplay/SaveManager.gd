extends Node

const SAVE_PATH := "user://save.json"

func load_progress() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Não foi possível abrir o progresso salvo.")
		return {}
	var data: Variant = JSON.parse_string(file.get_as_text())
	if not data is Dictionary:
		push_warning("Progresso salvo inválido; iniciando com valores padrão.")
		return {}
	return data

func save_progress(data: Dictionary) -> bool:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Não foi possível salvar o progresso.")
		return false
	file.store_string(JSON.stringify(data))
	file.flush()
	return file.get_error() == OK
