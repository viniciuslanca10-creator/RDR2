extends CanvasLayer
## Controles de toque: direcional, pulo e corrida.

var held_actions: Dictionary = {}

func _ready() -> void:
    _add_button("▲", "move_forward", Vector2(90, -226), Vector2(72, 72), true)
    _add_button("◀", "move_left", Vector2(18, -148), Vector2(72, 72), true)
    _add_button("▼", "move_back", Vector2(90, -148), Vector2(72, 72), true)
    _add_button("▶", "move_right", Vector2(162, -148), Vector2(72, 72), true)
    _add_button("PULAR", "jump", Vector2(-112, -150), Vector2(94, 76), false)
    _add_button("CORRER", "sprint", Vector2(-210, -92), Vector2(92, 62), false)

func _add_button(label_text: String, action: String, offset: Vector2, button_size: Vector2, left_side: bool) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var b := Button.new()
    b.name = "Touch_" + action
    b.text = label_text
    b.focus_mode = Control.FOCUS_NONE
    b.custom_minimum_size = button_size
    b.size = button_size
    b.add_theme_font_size_override("font_size", 17 if left_side else 14)
    b.add_theme_color_override("font_color", Color(1, 1, 1, 1))
    b.add_theme_color_override("font_hover_color", Color(1, 1, 1, 1))
    b.add_theme_color_override("font_pressed_color", Color(1, 0.86, 0.55, 1))
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.08, 0.07, 0.06, 0.68)
    normal.border_color = Color(0.82, 0.69, 0.46, 0.85)
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(18)
    normal.content_margin_left = 5
    normal.content_margin_right = 5
    normal.content_margin_top = 5
    normal.content_margin_bottom = 5
    var pressed := normal.duplicate() as StyleBoxFlat
    pressed.bg_color = Color(0.42, 0.27, 0.12, 0.9)
    b.add_theme_stylebox_override("normal", normal)
    b.add_theme_stylebox_override("hover", normal)
    b.add_theme_stylebox_override("pressed", pressed)
    if left_side:
        b.anchor_left = 0.0
        b.anchor_right = 0.0
        b.offset_left = offset.x
        b.offset_right = offset.x + button_size.x
    else:
        b.anchor_left = 1.0
        b.anchor_right = 1.0
        b.offset_left = offset.x
        b.offset_right = offset.x + button_size.x
    b.anchor_top = 1.0
    b.anchor_bottom = 1.0
    b.offset_top = offset.y
    b.offset_bottom = offset.y + button_size.y
    b.button_down.connect(_press.bind(action))
    b.button_up.connect(_release.bind(action))
    add_child(b)

func _press(action: String) -> void:
    held_actions[action] = true
    Input.action_press(action)

func _release(action: String) -> void:
    held_actions.erase(action)
    Input.action_release(action)

func _exit_tree() -> void:
    for action in held_actions.keys():
        Input.action_release(action)
