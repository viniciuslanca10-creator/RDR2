extends CanvasLayer
## Layout touch inspirado em controle Xbox: direcional e botoes ABXY.

var held_actions: Dictionary = {}

func _ready() -> void:
    _add_button("▲", "move_forward", Vector2(82, -222), Vector2(64, 64), "dpad")
    _add_button("◀", "move_left", Vector2(18, -158), Vector2(64, 64), "dpad")
    _add_button("▼", "move_back", Vector2(82, -94), Vector2(64, 64), "dpad")
    _add_button("▶", "move_right", Vector2(146, -158), Vector2(64, 64), "dpad")

    # Grupo ABXY no lado direito, como em um controle Xbox.
    _add_button("Y", "weapon", Vector2(-88, -250), Vector2(58, 58), "yellow")
    _add_button("X", "interact", Vector2(-152, -186), Vector2(58, 58), "blue")
    _add_button("B", "sprint", Vector2(-24, -186), Vector2(58, 58), "red")
    _add_button("A", "jump", Vector2(-88, -122), Vector2(58, 58), "green")

    _add_button("LB", "aim", Vector2(-176, -72), Vector2(72, 42), "bumper")
    _add_button("RB", "attack", Vector2(-92, -72), Vector2(72, 42), "bumper")

func _add_button(label_text: String, action: String, offset: Vector2, button_size: Vector2, style: String) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)

    var b := Button.new()
    b.name = "XboxTouch_" + action
    b.text = label_text
    b.focus_mode = Control.FOCUS_NONE
    b.custom_minimum_size = button_size
    b.size = button_size
    b.add_theme_font_size_override("font_size", 15 if style == "bumper" else 20)
    b.add_theme_color_override("font_color", Color(1, 1, 1, 1))
    b.add_theme_color_override("font_pressed_color", Color(1, 1, 1, 1))

    var fill := Color(0.10, 0.11, 0.12, 0.78)
    var edge := Color(0.82, 0.84, 0.86, 0.9)
    match style:
        "green":
            fill = Color(0.10, 0.58, 0.25, 0.9)
        "red":
            fill = Color(0.72, 0.12, 0.13, 0.9)
        "blue":
            fill = Color(0.10, 0.34, 0.78, 0.9)
        "yellow":
            fill = Color(0.82, 0.60, 0.08, 0.95)
        "dpad":
            fill = Color(0.09, 0.10, 0.11, 0.82)
            edge = Color(0.65, 0.68, 0.7, 0.8)
        "bumper":
            fill = Color(0.12, 0.12, 0.13, 0.82)

    var normal := StyleBoxFlat.new()
    normal.bg_color = fill
    normal.border_color = edge
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(30 if style != "bumper" else 12)
    normal.content_margin_left = 3
    normal.content_margin_right = 3
    normal.content_margin_top = 3
    normal.content_margin_bottom = 3

    var pressed := normal.duplicate() as StyleBoxFlat
    pressed.bg_color = fill.lightened(0.22)
    pressed.border_color = Color(1, 1, 1, 1)
    b.add_theme_stylebox_override("normal", normal)
    b.add_theme_stylebox_override("hover", normal)
    b.add_theme_stylebox_override("pressed", pressed)

    if offset.x >= 0:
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

func _press(action: String) -> void:
    held_actions[action] = true
    Input.action_press(action)

func _release(action: String) -> void:
    held_actions.erase(action)
    Input.action_release(action)

func _exit_tree() -> void:
    for action in held_actions.keys():
        Input.action_release(action)
