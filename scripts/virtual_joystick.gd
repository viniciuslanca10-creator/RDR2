extends Control
## Analogue virtual joystick drawn directly on the touch interface.

signal direction_changed(direction: Vector2)

const RADIUS := 66.0
const KNOB_RADIUS := 27.0
const DEADZONE := 0.16

var _finger_id := -1
var _mouse_active := false
var _knob_offset := Vector2.ZERO

func _ready() -> void:
    custom_minimum_size = Vector2(160, 160)
    mouse_filter = Control.MOUSE_FILTER_STOP
    queue_redraw()

func _draw() -> void:
    var center := size * 0.5
    draw_circle(center, RADIUS, Color(0.025, 0.035, 0.055, 0.48))
    draw_arc(center, RADIUS, 0.0, TAU, 72, Color(0.72, 0.78, 0.86, 0.82), 3.0, true)
    draw_circle(center, RADIUS - 9.0, Color(0.12, 0.16, 0.22, 0.24))
    var knob_center := center + _knob_offset
    draw_circle(knob_center, KNOB_RADIUS, Color(0.08, 0.11, 0.16, 0.88))
    draw_arc(knob_center, KNOB_RADIUS, 0.0, TAU, 48, Color(0.88, 0.92, 0.98, 0.96), 3.0, true)
    draw_circle(knob_center, 7.0, Color(0.72, 0.8, 0.9, 0.35))

func _gui_input(event: InputEvent) -> void:
    if event is InputEventScreenTouch:
        if event.pressed and _finger_id == -1:
            _finger_id = event.index
            _update_stick(event.position)
            accept_event()
        elif not event.pressed and event.index == _finger_id:
            _finger_id = -1
            _reset_stick()
            accept_event()
    elif event is InputEventScreenDrag and event.index == _finger_id:
        _update_stick(event.position)
        accept_event()
    elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
        _mouse_active = event.pressed
        if _mouse_active:
            _update_stick(event.position)
        else:
            _reset_stick()
        accept_event()
    elif event is InputEventMouseMotion and _mouse_active:
        _update_stick(event.position)
        accept_event()

func _update_stick(point: Vector2) -> void:
    var delta := point - size * 0.5
    _knob_offset = delta.limit_length(RADIUS - KNOB_RADIUS * 0.35)
    var direction := _knob_offset / (RADIUS - KNOB_RADIUS * 0.35)
    if direction.length() < DEADZONE:
        direction = Vector2.ZERO
    direction_changed.emit(direction)
    queue_redraw()

func _reset_stick() -> void:
    _knob_offset = Vector2.ZERO
    direction_changed.emit(Vector2.ZERO)
    queue_redraw()
