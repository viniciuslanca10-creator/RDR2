extends Node
## Primeira camada de progressao do mundo: HUD, ciclo de luz e missao inicial.
## Sistemas originais, leves e preparados para expansao no Android.

var mission_started := false
var mission_done := false
var world_minutes := 9.0 * 60.0
var day_speed := 3.0
var hud: CanvasLayer
var objective_label: Label
var status_label: Label
var clock_label: Label
var player: CharacterBody3D
var sun: DirectionalLight3D
var board_position := Vector3(22.0, 0.0, -24.0)

func _ready() -> void:
	player = get_parent().get_node_or_null("Player") as CharacterBody3D
	sun = get_parent().get_node_or_null("Sun") as DirectionalLight3D
	if not InputMap.has_action("interact"):
		InputMap.add_action("interact")
	_build_hud()
	_build_mission_board()
	_update_objective()

func _process(delta: float) -> void:
	world_minutes = fposmod(world_minutes + delta * day_speed, 1440.0)
	_update_sun()
	_update_clock()
	if player == null:
		return
	var distance := player.global_position.distance_to(board_position + Vector3(0, 1, 0))
	if distance < 4.0 and not mission_started and not mission_done:
		status_label.text = "APERTE X PARA ACEITAR A MISSAO"
		if Input.is_action_just_pressed("interact"):
			mission_started = true
			_update_objective()
	elif mission_started and not mission_done:
		status_label.text = "SIGA A ESTRADA ATE O MARCADOR DOURADO"
	elif mission_done:
		status_label.text = "MISSAO CONCLUIDA  •  RECOMPENSA: $25"
	else:
		status_label.text = "EXPLORE O VALE E ENCONTRE O QUADRO DE MISSOES"

func _build_hud() -> void:
	hud = CanvasLayer.new()
	hud.layer = 5
	add_child(hud)
	var panel := PanelContainer.new()
	panel.position = Vector2(24, 20)
	panel.custom_minimum_size = Vector2(390, 112)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.025, 0.018, 0.78)
	style.border_color = Color(0.63, 0.43, 0.22, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	hud.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 5)
	panel.add_child(stack)
	var title := Label.new()
	title.text = "FRONTIER  •  VALE DA FRONTEIRA"
	title.add_theme_color_override("font_color", Color(0.95, 0.76, 0.48))
	title.add_theme_font_size_override("font_size", 17)
	stack.add_child(title)
	objective_label = Label.new()
	objective_label.add_theme_color_override("font_color", Color(1, 1, 1))
	objective_label.add_theme_font_size_override("font_size", 15)
	stack.add_child(objective_label)
	status_label = Label.new()
	status_label.add_theme_color_override("font_color", Color(0.83, 0.82, 0.76))
	status_label.add_theme_font_size_override("font_size", 13)
	stack.add_child(status_label)
	clock_label = Label.new()
	clock_label.position = Vector2(0, 0)
	clock_label.anchor_left = 1.0
	clock_label.anchor_right = 1.0
	clock_label.offset_left = -170
	clock_label.offset_right = -24
	clock_label.offset_top = 20
	clock_label.offset_bottom = 58
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	clock_label.add_theme_color_override("font_color", Color(1, 0.92, 0.72))
	clock_label.add_theme_font_size_override("font_size", 22)
	hud.add_child(clock_label)

func _build_mission_board() -> void:
	var board := MeshInstance3D.new()
	board.name = "MissionBoardMarker"
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.65
	mesh.bottom_radius = 0.65
	mesh.height = 0.12
	board.mesh = mesh
	board.position = board_position + Vector3(0, 0.12, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.62, 0.12)
	mat.emission_enabled = true
	mat.emission = Color(0.55, 0.25, 0.035)
	board.material_override = mat
	get_parent().add_child(board)

func _update_objective() -> void:
	if mission_done:
		objective_label.text = "OBJETIVO: Contrato concluido"
	elif mission_started:
		objective_label.text = "OBJETIVO: Alcance o marco dourado na estrada"
	else:
		objective_label.text = "OBJETIVO: Encontre o quadro de missoes na cidade"

func _update_sun() -> void:
	if sun == null:
		return
	var hour := world_minutes / 60.0
	sun.rotation.x = deg_to_rad(-maxf(8.0, 75.0 * sin((hour - 6.0) * PI / 12.0)))
	sun.light_energy = lerpf(0.18, 1.35, clampf(sin((hour - 5.0) * PI / 14.0), 0.12, 1.0))

func _update_clock() -> void:
	if clock_label == null:
		return
	var total := int(world_minutes)
	clock_label.text = "%02d:%02d" % [total / 60, total % 60]
