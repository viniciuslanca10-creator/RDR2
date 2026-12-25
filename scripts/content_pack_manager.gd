extends Node
## Gerencia o pacote base escolhido pelo jogador e pacotes PCK adicionais.
## O pacote base deve ser um arquivo PCK compativel, obtido legalmente pelo usuario.
signal pack_loaded(pack_path: String)
signal pack_failed(pack_path: String, error_code: int)
const PACK_DIR := "user://content_packs"
const BASE_PACK_NAME := "rdr2_base.pck"
var loaded_packs: Array[String] = []

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(PACK_DIR))
	_load_installed_packs()

func _load_installed_packs() -> void:
	var dir := DirAccess.open(PACK_DIR)
	if dir == null:
		push_warning("Nao foi possivel abrir a pasta de pacotes.")
		return
	var files: Array[String] = []
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if not dir.current_is_dir() and file_name.to_lower().ends_with(".pck"):
			files.append(file_name)
		file_name = dir.get_next()
	dir.list_dir_end()
	files.sort()
	for file_name in files:
		load_pack(PACK_DIR.path_join(file_name))

func has_base_pack() -> bool:
	return loaded_packs.has(PACK_DIR.path_join(BASE_PACK_NAME))

func import_base_pack(source_path: String) -> bool:
	if source_path.is_empty() or not source_path.to_lower().ends_with(".pck"):
		pack_failed.emit(source_path, ERR_INVALID_DATA)
		return false
	var destination := PACK_DIR.path_join(BASE_PACK_NAME)
	var absolute_destination := ProjectSettings.globalize_path(destination)
	if FileAccess.file_exists(destination):
		var remove_error := DirAccess.remove_absolute(absolute_destination)
		if remove_error != OK:
			pack_failed.emit(source_path, remove_error)
			return false
	var copy_error := DirAccess.copy_absolute(source_path, absolute_destination)
	if copy_error != OK:
		pack_failed.emit(source_path, copy_error)
		return false
	return load_pack(destination)

func load_pack(pack_path: String) -> bool:
	if loaded_packs.has(pack_path):
		return true
	if not FileAccess.file_exists(pack_path):
		pack_failed.emit(pack_path, ERR_FILE_NOT_FOUND)
		return false
	var result := ProjectSettings.load_resource_pack(pack_path, false)
	if result:
		loaded_packs.append(pack_path)
		pack_loaded.emit(pack_path)
	else:
		pack_failed.emit(pack_path, ERR_CANT_OPEN)
		push_warning("Falha ao carregar pacote: " + pack_path)
	return result

func get_loaded_pack_count() -> int:
	return loaded_packs.size()
