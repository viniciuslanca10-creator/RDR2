extends CanvasLayer

var notice: Label
var selected_label: Label
var file_picker: FileDialog

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	var bg := ColorRect.new()
	bg.color = Color(0.025, 0.035, 0.055, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)

	var art := TextureRect.new()
	if ResourceLoader.exists("res://assets/god_of_war_launcher.svg"):
		art.texture = load("res://assets/god_of_war_launcher.svg")
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		root.add_child(art)

	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.02, 0.035, 0.50)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)

	var title := Label.new()
	title.text = "GOD OF WAR"
	title.position = Vector2(28, 24)
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color(0.96, 0.91, 0.83))
	root.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "PLAYSTATION 4  •  LAUNCHER"
	subtitle.position = Vector2(31, 66)
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color(0.78, 0.82, 0.88))
	root.add_child(subtitle)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.05
	panel.anchor_right = 0.95
	panel.anchor_top = 0.55
	panel.anchor_bottom = 0.94
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.04, 0.065, 0.94)
	style.border_color = Color(0.62, 0.68, 0.74, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)

	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 10)
	panel.add_child(menu)

	var import_button := Button.new()
	import_button.text = "IMPORTAR ARQUIVO DO JOGO (PKG / ZIP)"
	import_button.custom_minimum_size = Vector2(0, 54)
	import_button.add_theme_font_size_override("font_size", 17)
	menu.add_child(import_button)
	import_button.pressed.connect(_open_file_picker)

	selected_label = Label.new()
	selected_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	selected_label.add_theme_font_size_override("font_size", 13)
	selected_label.add_theme_color_override("font_color", Color(0.84, 0.88, 0.92))
	menu.add_child(selected_label)

	var play_button := Button.new()
	play_button.text = "JOGAR"
	play_button.custom_minimum_size = Vector2(0, 54)
	play_button.disabled = true
	play_button.add_theme_font_size_override("font_size", 20)
	menu.add_child(play_button)

	notice = Label.new()
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.add_theme_font_size_override("font_size", 13)
	notice.add_theme_color_override("font_color", Color(1.0, 0.82, 0.58))
	menu.add_child(notice)

	file_picker = FileDialog.new()
	file_picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_picker.access = FileDialog.ACCESS_FILESYSTEM
	file_picker.add_filter("*.pkg", "Pacote de jogo PS4 (*.pkg)")
	file_picker.add_filter("*.zip", "Arquivo compactado de backup proprio (*.zip)")
	file_picker.title = "Selecione um arquivo do seu jogo"
	file_picker.file_selected.connect(_on_file_selected)
	add_child(file_picker)

	if ContentPacks.has_selected_game_file():
		selected_label.text = "Arquivo selecionado: " + ContentPacks.selected_game_file.get_file()
	else:
		selected_label.text = "Nenhum arquivo selecionado."
	notice.text = "Aviso: selecionar um arquivo PS4 nao permite executa-lo no Android. Este launcher ainda nao possui um emulador PS4 compatível."

func _open_file_picker() -> void:
	file_picker.popup_centered_ratio(0.9)

func _on_file_selected(path: String) -> void:
	if ContentPacks.select_game_file(path):
		selected_label.text = "Arquivo selecionado: " + path.get_file()
		notice.text = "Arquivo registrado. A execucao de jogos PS4 no Android nao esta disponivel neste launcher."
	else:
		notice.text = "Arquivo invalido. Selecione um arquivo PKG ou ZIP acessivel."

