extends Node
## Registra um arquivo de jogo PS4 selecionado pelo proprio usuario.
## A selecao nao executa nem converte o jogo de PS4 para Android.
signal game_file_selected(file_path: String)
signal selection_failed(file_path: String)

const SETTINGS_PATH := "user://god_of_war_launcher.cfg"
var selected_game_file: String = ""

func _ready() -> void:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		selected_game_file = str(config.get_value("game", "file_path", ""))
		if not selected_game_file.is_empty() and not FileAccess.file_exists(selected_game_file):
			selected_game_file = ""

func has_selected_game_file() -> bool:
	return not selected_game_file.is_empty() and FileAccess.file_exists(selected_game_file)

func select_game_file(file_path: String) -> bool:
	var lower_path := file_path.to_lower()
	if file_path.is_empty() or not FileAccess.file_exists(file_path) or not (lower_path.ends_with(".pkg") or lower_path.ends_with(".zip")):
		selection_failed.emit(file_path)
		return false
	selected_game_file = file_path
	var config := ConfigFile.new()
	config.set_value("game", "file_path", selected_game_file)
	var save_error := config.save(SETTINGS_PATH)
	if save_error != OK:
		selection_failed.emit(file_path)
		return false
	game_file_selected.emit(file_path)
	return true

func clear_selection() -> void:
	selected_game_file = ""
	var config := ConfigFile.new()
	config.set_value("game", "file_path", "")
	config.save(SETTINGS_PATH)
