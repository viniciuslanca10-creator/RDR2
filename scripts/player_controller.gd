extends CharacterBody3D

@export var move_speed: float = 5.5
@export var sprint_speed: float = 8.0
@export var jump_velocity: float = 4.5
@export var mouse_sensitivity: float = 0.003
@export var touch_sensitivity: float = 0.006
@export var gamepad_look_sensitivity: float = 2.2
@export var gamepad_deadzone: float = 0.18

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pitch: float = -0.18
var mounted_horse: bool = false
@onready var camera_pivot: Node3D = $CameraPivot

func _ready() -> void:
    _setup_input_actions()
    camera_pivot.rotation.x = camera_pitch
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _setup_input_actions() -> void:
    _add_key_action("move_forward", KEY_W)
    _add_key_action("move_back", KEY_S)
    _add_key_action("move_left", KEY_A)
    _add_key_action("move_right", KEY_D)
    _add_key_action("jump", KEY_SPACE)
    _add_key_action("sprint", KEY_SHIFT)

    # Controles padrão de um controle Xbox/Bluetooth (layout XInput).
    _add_joy_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
    _add_joy_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
    _add_joy_axis("move_forward", JOY_AXIS_LEFT_Y, -1.0)
    _add_joy_axis("move_back", JOY_AXIS_LEFT_Y, 1.0)
    _add_joy_button("jump", JOY_BUTTON_A)
    _add_joy_button("sprint", JOY_BUTTON_B)
    _add_joy_button("interact", JOY_BUTTON_X)
    _add_joy_button("weapon", JOY_BUTTON_Y)
    _add_joy_button("aim", JOY_BUTTON_LEFT_SHOULDER)
    _add_joy_button("attack", JOY_BUTTON_RIGHT_SHOULDER)

func _add_key_action(action_name: String, key: Key) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    var key_event := InputEventKey.new()
    key_event.physical_keycode = key
    InputMap.action_add_event(action_name, key_event)

func _add_joy_axis(action_name: String, axis: JoyAxis, direction: float) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    var joy_event := InputEventJoypadMotion.new()
    joy_event.axis = axis
    joy_event.axis_value = direction
    InputMap.action_add_event(action_name, joy_event)

func _add_joy_button(action_name: String, button: JoyButton) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    var joy_event := InputEventJoypadButton.new()
    joy_event.button_index = button
    InputMap.action_add_event(action_name, joy_event)

func _process(delta: float) -> void:
    var pads := Input.get_connected_joypads()
    if pads.is_empty():
        return
    var pad_id: int = pads[0]
    var look_x := Input.get_joy_axis(pad_id, JOY_AXIS_RIGHT_X)
    var look_y := Input.get_joy_axis(pad_id, JOY_AXIS_RIGHT_Y)
    if absf(look_x) > gamepad_deadzone:
        rotate_y(-look_x * gamepad_look_sensitivity * delta)
    if absf(look_y) > gamepad_deadzone:
        camera_pitch = clamp(
            camera_pitch + look_y * gamepad_look_sensitivity * delta,
            deg_to_rad(-65),
            deg_to_rad(35)
        )
        camera_pivot.rotation.x = camera_pitch

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative, mouse_sensitivity)
    elif event is InputEventScreenDrag:
        _look(event.relative, touch_sensitivity)
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        if not OS.has_feature("mobile"):
            Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _look(delta: Vector2, sensitivity: float) -> void:
    rotate_y(-delta.x * sensitivity)
    camera_pitch = clamp(camera_pitch - delta.y * sensitivity, deg_to_rad(-65), deg_to_rad(35))
    camera_pivot.rotation.x = camera_pitch

func _physics_process(delta: float) -> void:
    if mounted_horse:
        velocity.y = 0.0
    elif not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity

    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var camera_basis := camera_pivot.global_transform.basis
    var direction := camera_basis.x * input_vector.x + -camera_basis.z * input_vector.y
    direction.y = 0.0
    direction = direction.normalized()

    var current_speed := sprint_speed if Input.is_action_pressed("sprint") else move_speed
    if mounted_horse:
        current_speed *= 1.0
    if direction.length() > 0.0:
        velocity.x = direction.x * current_speed
        velocity.z = direction.z * current_speed
    else:
        velocity.x = move_toward(velocity.x, 0.0, current_speed * 5.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, current_speed * 5.0 * delta)

    move_and_slide()
