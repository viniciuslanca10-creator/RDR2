extends CanvasLayer
## Controles touch circulares com aneis luminosos, inspirados na referencia enviada.

var held_actions: Dictionary = {}

func _ready() -> void:
    _add_button("▲", "move_forward", Vector2(82, -226), Vector2(62, 62), Color(0.48, 0.52, 0.56), "dpad")
    _add_button("◀", "move_left", Vector2(18, -162), Vector2(62, 62), Color(0.48, 0.52, 0.56), "dpad")
    _add_button("▼", "move_back", Vector2(82, -98), Vector2(62, 62), Color(0.48, 0.52, 0.56), "dpad")
    _add_button("▶", "move_right", Vector2(146, -162), Vector2(62, 62), Color(0.48, 0.52, 0.56), "dpad")

    # Grupo de acoes no lado direito: aneis coloridos e centro escuro.
    _add_button("Y", "weapon", Vector2(-174, -342), Vector2(76, 76), Color(0.82, 0.61, 0.20), "ARMA")
    _add_button("LB", "aim", Vector2(-82, -250), Vector2(72, 72), Color(0.58, 0.61, 0.66), "MIRAR")
    _add_button("X", "interact", Vector2(-270, -250), Vector2(76, 76), Color(0.20, 0.55, 0.83), "USAR")
    _add_button("B", "sprint", Vector2(-82, -154), Vector2(76, 76), Color(0.82, 0.30, 0.24), "CORRER")
    _add_button("A", "jump", Vector2(-270, -142), Vector2(76, 76), Color(0.22, 0.68, 0.42), "PULAR")
    _add_button("RB", "attack", Vector2(-176, -142), Vector2(112, 112), Color(0.91, 0.49, 0.13), "ATACAR")

func _add_button(label_text: String, action: String, offset: Vector2, button_size: Vector2, ring_color: Color, caption: String) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)

    var b := Button.new()
    b.name = "Touch_" + action
    b.text = label_text
    b.focus_mode = Control.FOCUS_NONE
    b.custom_minimum_size = button_size
    b.size = button_size
    b.add_theme_font_size_override("font_size", 18 if button_size.x < 90 else 23)
    b.add_theme_color_override("font_color", Color(0.92, 0.94, 0.96, 1.0))
    b.add_theme_color_override("font_pressed_color", Color.WHITE)
    b.add_theme_color_override("font_hover_color", Color.WHITE)

    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.035, 0.045, 0.06, 0.78)
    normal.border_color = ring_color
    normal.set_border_width_all(4)
    normal.set_corner_radius_all(100)
    normal.content_margin_left = 2
    normal.content_margin_right = 2
    normal.content_margin_top = 2
    normal.content_margin_bottom = 2

    var pressed := normal.duplicate() as StyleBoxFlat
    pressed.bg_color = ring_color.darkened(0.48)
    pressed.border_color = ring_color.lightened(0.35)
    pressed.set_border_width_all(5)
    b.add_theme_stylebox_override("normal", normal)
    b.add_theme_stylebox_override("hover", normal)
    b.add_theme_stylebox_override("pressed", pressed)

    if offset.x >= 0.0:
        b.anchor_left = 0.0
        b.anchor_right = 0.0
    else:
        b.anchor_left = 1.0
        b.anchor_right = 1.0
    b.anchor_top = 1.0
    b.anchor_bottom = 1.0
    b.offset_left = offset.x
    b.offset_right = offset.x + button_size.x
    b.offset_top = offset.y
    b.offset_bottom = offset.y + button_size.y

    b.button_down.connect(_press.bind(action))
    b.button_up.connect(_release.bind(action))
    add_child(b)

    if caption != "dpad":
        var tag := Label.new()
        tag.text = caption
        tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        tag.add_theme_font_size_override("font_size", 10)
        tag.add_theme_color_override("font_color", Color(0.83, 0.85, 0.88, 0.9))
        tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
        tag.anchor_left = b.anchor_left
        tag.anchor_right = b.anchor_right
        tag.anchor_top = 1.0
        tag.anchor_bottom = 1.0
        tag.offset_left = offset.x - 8
        tag.offset_right = offset.x + button_size.x + 8
        tag.offset_top = offset.y + button_size.y + 1
        tag.offset_bottom = offset.y + button_size.y + 18
        add_child(tag)

func _press(action: String) -> void:
    held_actions[action] = true
    Input.action_press(action)

func _release(action: String) -> void:
    held_actions.erase(action)
    Input.action_release(action)

func _exit_tree() -> void:
    for action in held_actions.keys():
        Input.action_release(action)
