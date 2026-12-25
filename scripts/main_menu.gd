extends CanvasLayer

var notice: Label
var play_button: Button
var file_picker: FileDialog

func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	var bg := ColorRect.new()
	bg.color = Color(0.035, 0.025, 0.02, 1.0)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var cover_path := "res://assets/rdr2_cover.jpg"
	if ResourceLoader.exists(cover_path):
		var cover := TextureRect.new()
		cover.texture = load(cover_path)
		cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		root.add_child(cover)
	var shade := ColorRect.new()
	shade.color = Color(0.015, 0.01, 0.025, 0.48)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	var top_title := Label.new()
	top_title.text = "RDR2  •  VALE DA FRONTEIRA"
	top_title.position = Vector2(34, 20)
	top_title.add_theme_font_size_override("font_size", 25)
	top_title.add_theme_color_override("font_color", Color(1.0, 0.82, 0.58))
	root.add_child(top_title)
	var subtitle := Label.new()
	subtitle.text = "AVENTURA NO VELHO OESTE"
	subtitle.position = Vector2(36, 54)
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color(0.88, 0.86, 0.82))
	root.add_child(subtitle)
	var menu_panel := PanelContainer.new()
	menu_panel.position = Vector2(28, 112)
	menu_panel.custom_minimum_size = Vector2(360, 0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.025, 0.02, 0.025, 0.84)
	panel_style.border_color = Color(0.62, 0.39, 0.2, 0.9)
	panel_style.set_border_width_all(2)
	panel_style.set_corner_radius_all(8)
	panel_style.content_margin_left = 18
	panel_style.content_margin_right = 18
	panel_style.content_margin_top = 15
	panel_style.content_margin_bottom = 15
	menu_panel.add_theme_stylebox_override("panel", panel_style)
	root.add_child(menu_panel)
	var menu := VBoxContainer.new()
	menu.add_theme_constant_override("separation", 7)
	menu_panel.add_child(menu)
	_add_menu_button(menu, "01    IMPORTAR ARQUIVOS DO JOGO", _open_file_picker, true)
	play_button = _add_menu_button(menu, "02    JOGAR", _start_game, false)
	_add_menu_button(menu, "03    CONTROLES", func(): _show_notice("Use o direcional esquerdo e os botoes de acao da direita."), false)
	_add_menu_button(menu, "04    GRAFICOS", func(): _show_notice("Perfil otimizado para Android."), false)
	_add_menu_button(menu, "05    SOBRE", func(): _show_notice("Protótipo original de faroeste para Android."), false)
	var hero := Label.new()
	hero.text = "EXPLORE O\nVALE DA FRONTEIRA"
	hero.anchor_left = 0.48
	hero.anchor_right = 0.96
	hero.anchor_top = 0.52
	hero.anchor_bottom = 0.78
	hero.add_theme_font_size_override("font_size", 38)
	hero.add_theme_color_override("font_color", Color(1.0, 0.91, 0.78))
	hero.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hero.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hero.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(hero)
	notice = Label.new()
	notice.anchor_left = 0.08
	notice.anchor_right = 0.94
	notice.anchor_top = 0.84
	notice.anchor_bottom = 0.93
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	notice.add_theme_font_size_override("font_size", 15)
	notice.add_theme_color_override("font_color", Color(1.0, 0.82, 0.52))
	root.add_child(notice)
	file_picker = FileDialog.new()
	file_picker.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	file_picker.access = FileDialog.ACCESS_FILESYSTEM
	file_picker.add_filter("*.pck", "Pacote de conteudo Godot (*.pck)")
	file_picker.title = "Selecione seu pacote base compativel"
	file_picker.file_selected.connect(_on_pack_selected)
	add_child(file_picker)
	_refresh_play_state()
	if not ContentPacks.has_base_pack():
		_show_notice("Importe seu arquivo PCK compativel para liberar JOGAR.")

func _add_menu_button(parent: VBoxContainer, text_value: String, action: Callable, selected: bool) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(320, 50)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", 19 if selected else 18)
	button.add_theme_color_override("font_color", Color(1.0, 0.88, 0.68) if selected else Color(0.9, 0.88, 0.84))
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.25, 0.13, 0.07, 0.9) if selected else Color(0.08, 0.06, 0.05, 0.48)
	normal.border_color = Color(0.85, 0.58, 0.3, 0.95) if selected else Color(0.42, 0.32, 0.24, 0.55)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(4)
	normal.content_margin_left = 12
	button.add_theme_stylebox_override("normal", normal)
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.38, 0.2, 0.1, 0.96)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	parent.add_child(button)
	button.pressed.connect(action)
	return button

func _open_file_picker() -> void:
	file_picker.popup_centered_ratio(0.9)

func _on_pack_selected(path: String) -> void:
	_show_notice("Importando pacote...")
	var success := ContentPacks.import_base_pack(path)
	if success:
		_show_notice("Pacote carregado. JOGAR foi liberado.")
	else:
		_show_notice("Nao foi possivel carregar esse PCK. Verifique se e compativel.")
	_refresh_play_state()

func _refresh_play_state() -> void:
	if is_instance_valid(play_button):
		play_button.disabled = not ContentPacks.has_base_pack()
		play_button.text = "02    JOGAR" if not play_button.disabled else "02    JOGAR (IMPORTE O PACOTE)"

func _show_notice(message: String) -> void:
	if is_instance_valid(notice):
		notice.text = message

func _start_game() -> void:
	if not ContentPacks.has_base_pack():
		_show_notice("Importe o pacote base antes de jogar.")
		_refresh_play_state()
		return
	queue_free()
