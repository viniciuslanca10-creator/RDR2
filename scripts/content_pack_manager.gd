extends Node
## Carrega pacotes PCK opcionais instalados em user://content_packs.
## Os pacotes devem ser criados para esta mesma versao do projeto Godot.
## Nenhum arquivo grande ou ficticio e incluido no APK base.

signal pack_loaded(pack_path: String)
signal pack_failed(pack_path: String, error_code: int)

var loaded_packs: Array[String] = []

func _ready() -> void:
	var directory := "user://content_packs"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(directory))
	_load_installed_packs(directory)

func _load_installed_packs(directory: String) -> void:
	var dir := DirAccess.open(directory)
	if dir == null:
		push_warning("Nao foi possivel abrir a pasta de pacotes de conteudo.")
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
		load_pack(directory.path_join(file_name))

func load_pack(pack_path: String) -> bool:
	if loaded_packs.has(pack_path):
		return true
	if not FileAccess.file_exists(pack_path):
		pack_failed.emit(pack_path, ERR_FILE_NOT_FOUND)
		return false

	# false impede que DLC substitua arquivos do jogo base por acidente.
	var result := ProjectSettings.load_resource_pack(pack_path, false)
	if result:
		loaded_packs.append(pack_path)
		pack_loaded.emit(pack_path)
		print("Pacote de conteudo carregado: ", pack_path)
	else:
		pack_failed.emit(pack_path, ERR_CANT_OPEN)
		push_warning("Falha ao carregar pacote: " + pack_path)
	return result

func get_loaded_pack_count() -> int:
	return loaded_packs.size()
