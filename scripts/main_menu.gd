extends CanvasLayer

var notice: Label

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

    var version := Label.new()
    version.text = "ANDROID  •  BETA"
    version.anchor_left = 1.0
    version.anchor_right = 1.0
    version.offset_left = -245
    version.offset_right = -24
    version.offset_top = 25
    version.offset_bottom = 55
    version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    version.add_theme_font_size_override("font_size", 17)
    version.add_theme_color_override("font_color", Color(1.0, 0.9, 0.76))
    root.add_child(version)

    var menu_panel := PanelContainer.new()
    menu_panel.position = Vector2(28, 112)
    menu_panel.custom_minimum_size = Vector2(330, 0)
    var panel_style := StyleBoxFlat.new()
    panel_style.bg_color = Color(0.025, 0.02, 0.025, 0.76)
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
    menu.add_theme_constant_override("separation", 5)
    menu_panel.add_child(menu)

    _add_menu_button(menu, "01    JOGAR", _start_game, true)
    _add_menu_button(menu, "02    CONTROLES", func(): _show_notice("CONTROLES: use o direcional esquerdo e os botoes de acao da direita."), false)
    _add_menu_button(menu, "03    GRAFICOS", func(): _show_notice("GRAFICOS: perfil otimizado para Android ativo."), false)
    _add_menu_button(menu, "04    IDIOMA", func(): _show_notice("IDIOMA: Portugues."), false)
    _add_menu_button(menu, "05    SOBRE", func(): _show_notice("Protótipo original de faroeste para Android."), false)
    _add_menu_button(menu, "06    SAIR", func(): _show_notice("Use o botao voltar do Android para sair."), false)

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

    var footer := Label.new()
    footer.text = "TOQUE EM JOGAR PARA ENTRAR NA FRONTEIRA"
    footer.anchor_left = 0.0
    footer.anchor_right = 1.0
    footer.anchor_top = 0.91
    footer.anchor_bottom = 0.99
    footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    footer.add_theme_font_size_override("font_size", 16)
    footer.add_theme_color_override("font_color", Color(0.92, 0.88, 0.82))
    root.add_child(footer)

    notice = Label.new()
    notice.anchor_left = 0.28
    notice.anchor_right = 0.96
    notice.anchor_top = 0.84
    notice.anchor_bottom = 0.9
    notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    notice.add_theme_font_size_override("font_size", 15)
    notice.add_theme_color_override("font_color", Color(1.0, 0.82, 0.52))
    root.add_child(notice)

func _add_menu_button(parent: VBoxContainer, text_value: String, action: Callable, selected: bool) -> void:
    var button := Button.new()
    button.text = text_value
    button.custom_minimum_size = Vector2(285, 48)
    button.alignment = HORIZONTAL_ALIGNMENT_LEFT
    button.add_theme_font_size_override("font_size", 21 if selected else 18)
    button.add_theme_color_override("font_color", Color(1.0, 0.88, 0.68) if selected else Color(0.9, 0.88, 0.84))
    button.add_theme_color_override("font_hover_color", Color.WHITE)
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

func _show_notice(message: String) -> void:
    if is_instance_valid(notice):
        notice.text = message

func _start_game() -> void:
    queue_free()
