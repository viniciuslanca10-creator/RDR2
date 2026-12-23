extends CanvasLayer
## Layout touch inspirado na referencia: aneis circulares finos, centro escuro,
## direcional a esquerda e botoes de acao em duas colunas a direita.

var held_actions: Dictionary = {}

func _ready() -> void:
    var joystick := preload("res://scripts/virtual_joystick.gd").new()
    joystick.name = "VirtualJoystick"
    joystick.anchor_left = 0.0
    joystick.anchor_right = 0.0
    joystick.anchor_top = 1.0
    joystick.anchor_bottom = 1.0
    joystick.offset_left = 28.0
    joystick.offset_right = 188.0
    joystick.offset_top = -208.0
    joystick.offset_bottom = -48.0
    joystick.direction_changed.connect(_on_joystick_direction_changed)
    add_child(joystick)

    # Grupo de seis botoes em duas colunas, com ataque maior na parte inferior.
    _add_button("X", "interact", Vector2(-292, -350), Vector2(76, 76), Color(0.25, 0.62, 0.88), "INTERAGIR")
    _add_button("Y", "weapon", Vector2(-164, -350), Vector2(76, 76), Color(0.82, 0.64, 0.25), "ARMA")
    _add_button("LB", "aim", Vector2(-292, -252), Vector2(76, 76), Color(0.58, 0.62, 0.68), "MIRAR")
    _add_button("B", "sprint", Vector2(-164, -252), Vector2(76, 76), Color(0.84, 0.34, 0.29), "CORRER")
    _add_button("A", "jump", Vector2(-292, -154), Vector2(76, 76), Color(0.22, 0.68, 0.46), "PULAR")
    _add_button("RB", "attack", Vector2(-164, -154), Vector2(112, 112), Color(0.91, 0.51, 0.16), "ATACAR")

func _add_button(label_text: String, action: String, offset: Vector2, button_size: Vector2, ring_color: Color, caption: String) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)

    var b := Button.new()
    b.name = "Touch_" + action + "_" + str(get_child_count())
    b.text = label_text
    b.focus_mode = Control.FOCUS_NONE
    b.custom_minimum_size = button_size
    b.size = button_size
    b.add_theme_font_size_override("font_size", 10 if label_text.length() > 2 else (16 if button_size.x < 90 else 24))
    b.add_theme_color_override("font_color", Color(0.88, 0.9, 0.94, 0.96))
    b.add_theme_color_override("font_pressed_color", Color.WHITE)

    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.025, 0.035, 0.055, 0.68)
    normal.border_color = ring_color
    normal.set_border_width_all(3)
    normal.set_corner_radius_all(100)
    normal.content_margin_left = 1
    normal.content_margin_right = 1
    normal.content_margin_top = 1
    normal.content_margin_bottom = 1

    var pressed := normal.duplicate() as StyleBoxFlat
    pressed.bg_color = ring_color.darkened(0.42)
    pressed.border_color = ring_color.lightened(0.32)
    pressed.set_border_width_all(4)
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

    if caption != "":
        var tag := Label.new()
        tag.text = caption
        tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        tag.add_theme_font_size_override("font_size", 9)
        tag.add_theme_color_override("font_color", Color(0.84, 0.86, 0.9, 0.88))
        tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
        tag.anchor_left = b.anchor_left
        tag.anchor_right = b.anchor_right
        tag.anchor_top = 1.0
        tag.anchor_bottom = 1.0
        tag.offset_left = offset.x - 8
        tag.offset_right = offset.x + button_size.x + 8
        tag.offset_top = offset.y + button_size.y
        tag.offset_bottom = offset.y + button_size.y + 16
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

func _on_joystick_direction_changed(direction: Vector2) -> void:
    _set_axis_action("move_left", maxf(0.0, -direction.x))
    _set_axis_action("move_right", maxf(0.0, direction.x))
    _set_axis_action("move_forward", maxf(0.0, -direction.y))
    _set_axis_action("move_back", maxf(0.0, direction.y))

func _set_axis_action(action: String, strength: float) -> void:
    if strength > 0.05:
        Input.action_press(action, strength)
    else:
        Input.action_release(action)
