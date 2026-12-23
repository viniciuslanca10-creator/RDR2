extends Node3D
## Atividades originais do Vale: habitantes, fauna, pesca e acampamento.
## Interacoes simples para a primeira versao Android.

var player: CharacterBody3D
var prompt_layer: CanvasLayer
var prompt: Label
var status_label: Label
var animals: Array[Node3D] = []
var npc_positions: Array[Vector3] = []
var fishing_position := Vector3(-38.0, 0.0, 12.0)
var camp_position := Vector3(13.0, 0.0, 18.0)
var selected_kind := ""
var selected_node: Node3D
var pelts := 0
var fish_count := 0
var talked_to_townsperson := false
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 20261223
	player = get_parent().get_node_or_null("Player") as CharacterBody3D
	_build_animals()
	_build_townspeople()
	_build_fishing_spot()
	_build_camp()
	_build_ui()

func _process(_delta: float) -> void:
	if player == null:
		return
	_find_nearest_activity()
	if Input.is_action_just_pressed("interact") and selected_kind != "":
		_do_activity()

func _build_ui() -> void:
	prompt_layer = CanvasLayer.new()
	prompt_layer.layer = 9
	add_child(prompt_layer)
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left = -260
	panel.offset_top = -115
	panel.offset_right = 260
	panel.offset_bottom = -62
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025, 0.02, 0.015, 0.82)
	style.border_color = Color(0.72, 0.52, 0.25, 0.9)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	prompt_layer.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	prompt = Label.new()
	prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt.add_theme_font_size_override("font_size", 17)
	prompt.add_theme_color_override("font_color", Color(1.0, 0.86, 0.58))
	stack.add_child(prompt)
	status_label = Label.new()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.add_theme_color_override("font_color", Color(0.92, 0.9, 0.82))
	stack.add_child(status_label)
	prompt_layer.visible = false

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.95
	return material

func _add_mesh(parent: Node3D, mesh: PrimitiveMesh, node_name: String, pos: Vector3, scale_value: Vector3, material: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = node_name
	item.mesh = mesh
	item.position = pos
	item.scale = scale_value
	item.material_override = material
	parent.add_child(item)
	return item

func _build_animals() -> void:
	for i in range(6):
		var deer := Node3D.new()
		deer.name = "WildDeer"
		deer.position = Vector3(rng.randf_range(-75.0, 75.0), 0.0, rng.randf_range(-65.0, 65.0))
		if absf(deer.position.x - 7.0) < 13.0:
			deer.position.x += 18.0
		var brown := _mat(Color(0.38, 0.22, 0.12))
		var dark := _mat(Color(0.16, 0.10, 0.06))
		var body := SphereMesh.new()
		_add_mesh(deer, body, "Body", Vector3(0, 1.0, 0), Vector3(0.42, 0.48, 0.78), brown)
		var head := SphereMesh.new()
		_add_mesh(deer, head, "Head", Vector3(0, 1.48, -0.62), Vector3(0.22, 0.3, 0.25), brown)
		var leg := CylinderMesh.new()
		leg.top_radius = 0.045
		leg.bottom_radius = 0.06
		leg.height = 0.68
		for x in [-0.23, 0.23]:
			for z in [-0.48, 0.48]:
				_add_mesh(deer, leg, "Leg", Vector3(x, 0.36, z), Vector3.ONE, dark)
		var ear := SphereMesh.new()
		_add_mesh(deer, ear, "EarL", Vector3(-0.17, 1.72, -0.57), Vector3(0.06, 0.15, 0.045), dark)
		_add_mesh(deer, ear, "EarR", Vector3(0.17, 1.72, -0.57), Vector3(0.06, 0.15, 0.045), dark)
		add_child(deer)
		animals.append(deer)

func _build_townspeople() -> void:
	var visual_script = load("res://scripts/cowboy_visual.gd")
	for i in range(2):
		var person := Node3D.new()
		person.name = "Townsperson"
		person.position = Vector3(32.0 + i * 5.0, 1.0, -18.0 - i * 5.0)
		person.set_script(visual_script)
		person.set("coat_color", Color(0.18 + i * 0.08, 0.12, 0.07))
		person.set("shirt_color", Color(0.55, 0.42, 0.27))
		add_child(person)
		npc_positions.append(person.position)

func _build_fishing_spot() -> void:
	var ring := TorusMesh.new()
	ring.inner_radius = 1.0
	ring.outer_radius = 1.15
	var marker := _add_mesh(self, ring, "FishingSpot", fishing_position + Vector3(0, 0.12, 0), Vector3(1.2, 1.0, 1.2), _mat(Color(0.22, 0.72, 0.83)))
	marker.rotation_degrees.x = 90.0

func _build_camp() -> void:
	var stone_mat := _mat(Color(0.25, 0.22, 0.18))
	for i in range(8):
		var stone := SphereMesh.new()
		var angle := TAU * float(i) / 8.0
		_add_mesh(self, stone, "CampStone", camp_position + Vector3(cos(angle) * 1.0, 0.18, sin(angle) * 1.0), Vector3(0.28, 0.2, 0.28), stone_mat)
	var wood := _mat(Color(0.19, 0.09, 0.035))
	var log := CylinderMesh.new()
	log.top_radius = 0.12
	log.bottom_radius = 0.12
	log.height = 1.6
	var a := _add_mesh(self, log, "CampLogA", camp_position + Vector3(0, 0.22, 0), Vector3.ONE, wood)
	a.rotation_degrees.z = 90
	var b := _add_mesh(self, log, "CampLogB", camp_position + Vector3(0, 0.25, 0), Vector3.ONE, wood)
	b.rotation_degrees.x = 90
	var flame := OmniLight3D.new()
	flame.position = camp_position + Vector3(0, 1.0, 0)
	flame.light_color = Color(1.0, 0.42, 0.12)
	flame.light_energy = 0.8
	flame.omni_range = 7.0
	add_child(flame)
	var fire := SphereMesh.new()
	_add_mesh(self, fire, "CampfireGlow", camp_position + Vector3(0, 0.55, 0), Vector3(0.28, 0.48, 0.28), _mat(Color(1.0, 0.32, 0.045)))

func _find_nearest_activity() -> void:
	selected_kind = ""
	selected_node = null
	var best_distance := 3.6
	for animal in animals:
		var distance := player.global_position.distance_to(animal.global_position)
		if distance < best_distance:
			best_distance = distance
			selected_kind = "hunt"
			selected_node = animal
	for person in get_children():
		if person.name == "Townsperson":
			var distance := player.global_position.distance_to(person.global_position)
			if distance < best_distance:
				best_distance = distance
				selected_kind = "talk"
				selected_node = person
	var fish_distance := player.global_position.distance_to(fishing_position)
	if fish_distance < best_distance:
		best_distance = fish_distance
		selected_kind = "fish"
		selected_node = null
	var camp_distance := player.global_position.distance_to(camp_position)
	if camp_distance < best_distance:
		selected_kind = "camp"
		selected_node = null
	prompt_layer.visible = selected_kind != ""
	if selected_kind == "hunt":
		prompt.text = "X  CAÇAR ANIMAL"
	elif selected_kind == "talk":
		prompt.text = "X  CONVERSAR"
	elif selected_kind == "fish":
		prompt.text = "X  PESCAR"
	elif selected_kind == "camp":
		prompt.text = "X  DESCANSAR NO ACAMPAMENTO"
	status_label.text = "Peles: %d   •   Peixes: %d" % [pelts, fish_count]

func _do_activity() -> void:
	match selected_kind:
		"hunt":
			if is_instance_valid(selected_node):
				selected_node.queue_free()
				animals.erase(selected_node)
				pelts += 1
				status_label.text = "Animal caçado. Peles: %d" % pelts
		"talk":
			talked_to_townsperson = true
			status_label.text = "Morador: ouvi dizer que há trabalho no quadro da cidade."
		"fish":
			fish_count += 1
			status_label.text = "Você pescou um peixe. Total: %d" % fish_count
		"camp":
			status_label.text = "Você descansou junto à fogueira."
	prompt_layer.visible = false
	selected_kind = ""
