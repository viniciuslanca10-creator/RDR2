extends Node3D
## Cavalo original procedural, leve e montavel. Usa o botao X / controle.
@export var mount_distance: float = 3.2
var player: CharacterBody3D
var mounted := false
var prompt_layer: CanvasLayer
var prompt: Label
var legs: Array[MeshInstance3D] = []
var horse_material: StandardMaterial3D

func _ready() -> void:
	player = get_parent().get_node_or_null("Player") as CharacterBody3D
	position = Vector3(-5.0, 0.0, 5.0)
	_build_horse()
	_build_prompt()

func _process(_delta: float) -> void:
	if player == null:
		return
	if mounted:
		global_position = player.global_position + Vector3(0.0, -1.35, 0.15)
		global_rotation.y = player.global_rotation.y
		for i in range(legs.size()):
			legs[i].rotation.z = sin(Time.get_ticks_msec() * 0.012 + float(i) * PI) * 0.12
		prompt.text = "X  DESMONTAR"
		prompt.visible = true
	else:
		var distance := player.global_position.distance_to(global_position)
		prompt.visible = distance < mount_distance
		prompt.text = "X  MONTAR NO CAVALO"
		if distance < mount_distance and Input.is_action_just_pressed("interact"):
			_mount()
			return
	if mounted and Input.is_action_just_pressed("interact"):
		_dismount()

func _mount() -> void:
	mounted = true
	player.set("mounted_horse", true)
	player.set("move_speed", 9.0)
	player.set("sprint_speed", 13.0)
	player.global_position = global_position + Vector3(0.0, 1.45, 0.0)
	prompt.text = "X  DESMONTAR"

func _dismount() -> void:
	mounted = false
	player.set("mounted_horse", false)
	player.set("move_speed", 5.5)
	player.set("sprint_speed", 8.0)
	player.global_position = global_position + Vector3(1.8, 0.0, 0.0)
	prompt.visible = false

func _build_prompt() -> void:
	prompt_layer = CanvasLayer.new()
	prompt_layer.layer = 8
	add_child(prompt_layer)
	prompt = Label.new()
	prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt.offset_left = -150
	prompt.offset_top = -105
	prompt.offset_right = 150
	prompt.offset_bottom = -65
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 20)
	prompt.add_theme_color_override("font_color", Color(1.0, 0.86, 0.55))
	prompt.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
	prompt.add_theme_constant_override("shadow_offset_x", 2)
	prompt.add_theme_constant_override("shadow_offset_y", 2)
	prompt.visible = false
	prompt_layer.add_child(prompt)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	return mat

func _part(mesh: PrimitiveMesh, part_name: String, pos: Vector3, scale_value: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.name = part_name
	node.mesh = mesh
	node.position = pos
	node.scale = scale_value
	node.rotation = rot
	node.material_override = mat
	add_child(node)
	return node

func _build_horse() -> void:
	horse_material = _material(Color(0.30, 0.13, 0.065))
	var dark := _material(Color(0.075, 0.045, 0.03))
	var mane := _material(Color(0.055, 0.035, 0.025))
	var body := SphereMesh.new()
	_part(body, "HorseBody", Vector3(0, 1.15, 0), Vector3(0.58, 0.48, 1.05), horse_material)
	var chest := SphereMesh.new()
	_part(chest, "HorseChest", Vector3(0, 1.18, -0.72), Vector3(0.48, 0.56, 0.48), horse_material)
	var neck := CapsuleMesh.new()
	_part(neck, "HorseNeck", Vector3(0, 1.65, -0.88), Vector3(0.34, 0.85, 0.36), horse_material, Vector3(-0.45, 0, 0))
	var head := SphereMesh.new()
	_part(head, "HorseHead", Vector3(0, 2.05, -1.2), Vector3(0.27, 0.34, 0.43), horse_material, Vector3(-0.2, 0, 0))
	var muzzle := SphereMesh.new()
	_part(muzzle, "HorseMuzzle", Vector3(0, 1.92, -1.53), Vector3(0.22, 0.18, 0.24), dark)
	var ear := ConeMesh.new()
	_part(ear, "EarLeft", Vector3(-0.16, 2.35, -1.08), Vector3(0.11, 0.32, 0.11), dark, Vector3(0, 0, -0.18))
	_part(ear, "EarRight", Vector3(0.16, 2.35, -1.08), Vector3(0.11, 0.32, 0.11), dark, Vector3(0, 0, 0.18))
	var mane_mesh := CapsuleMesh.new()
	_part(mane_mesh, "Mane", Vector3(0, 2.0, -0.78), Vector3(0.12, 0.75, 0.16), mane, Vector3(-0.5, 0, 0))
	var leg_mesh := CylinderMesh.new()
	leg_mesh.top_radius = 0.095
	leg_mesh.bottom_radius = 0.13
	leg_mesh.height = 0.82
	for x in [-0.34, 0.34]:
		for z in [-0.72, 0.72]:
			var leg := _part(leg_mesh, "HorseLeg", Vector3(x, 0.48, z), Vector3.ONE, horse_material)
			legs.append(leg)
	var tail := CapsuleMesh.new()
	_part(tail, "Tail", Vector3(0, 1.28, 1.08), Vector3(0.13, 0.65, 0.14), mane, Vector3(0.45, 0, 0))
	var saddle := BoxMesh.new()
	saddle.size = Vector3(0.72, 0.14, 0.72)
	_part(saddle, "Saddle", Vector3(0, 1.58, 0.05), Vector3.ONE, dark)
