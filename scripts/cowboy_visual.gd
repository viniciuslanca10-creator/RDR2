extends Node3D
## Personagem original de faroeste, montado proceduralmente para o projeto Frontier.

@export var coat_color: Color = Color(0.24, 0.105, 0.055)
@export var shirt_color: Color = Color(0.72, 0.58, 0.37)
@export var hat_color: Color = Color(0.10, 0.055, 0.03)
@export var pants_color: Color = Color(0.19, 0.18, 0.16)
@export var skin_color: Color = Color(0.68, 0.43, 0.29)

var parts: Dictionary = {}

func _ready() -> void:
	_build_character()

func _material(color: Color, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	material.metallic = metallic
	return material

func _part(mesh: PrimitiveMesh, part_name: String, pos: Vector3, rot: Vector3, color: Color, metallic: float = 0.0) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = part_name
	item.mesh = mesh
	item.position = pos
	item.rotation_degrees = rot
	item.material_override = _material(color, metallic)
	add_child(item)
	parts[part_name] = item
	return item

func _capsule(part_name: String, pos: Vector3, radius: float, height: float, color: Color, rot: Vector3 = Vector3.ZERO) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	_part(mesh, part_name, pos, rot, color)

func _sphere(part_name: String, pos: Vector3, scale_value: Vector3, color: Color) -> void:
	var mesh := SphereMesh.new()
	_part(mesh, part_name, pos, Vector3.ZERO, color).scale = scale_value

func _box(part_name: String, pos: Vector3, size_value: Vector3, color: Color, rot: Vector3 = Vector3.ZERO, metallic: float = 0.0) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size_value
	_part(mesh, part_name, pos, rot, color, metallic)

func _cylinder(part_name: String, pos: Vector3, top_radius: float, bottom_radius: float, height: float, color: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	_part(mesh, part_name, pos, Vector3.ZERO, color)

func _build_character() -> void:
	var leather := Color(0.105, 0.052, 0.025)
	var dark_leather := Color(0.065, 0.035, 0.02)
	var brass := Color(0.72, 0.49, 0.18)
	var beard := Color(0.16, 0.085, 0.045)
	# Botas altas, cano e esporas.
	_capsule("LeftBoot", Vector3(-0.14, -0.91, -0.035), 0.115, 0.34, dark_leather)
	_capsule("RightBoot", Vector3(0.14, -0.91, -0.035), 0.115, 0.34, dark_leather)
	_box("LeftBootToe", Vector3(-0.14, -1.035, -0.105), Vector3(0.19, 0.10, 0.25), leather)
	_box("RightBootToe", Vector3(0.14, -1.035, -0.105), Vector3(0.19, 0.10, 0.25), leather)
	_capsule("LeftLeg", Vector3(-0.14, -0.59, 0.015), 0.105, 0.72, pants_color, Vector3(0, 0, -3))
	_capsule("RightLeg", Vector3(0.14, -0.59, 0.015), 0.105, 0.72, pants_color, Vector3(0, 0, 3))
	_box("LeftSpur", Vector3(-0.14, -0.91, 0.09), Vector3(0.22, 0.035, 0.12), brass)
	_box("RightSpur", Vector3(0.14, -0.91, 0.09), Vector3(0.22, 0.035, 0.12), brass)
	# Camisa, colete, casaco comprido e lenço.
	_capsule("ShirtTorso", Vector3(0, 0.02, 0), 0.235, 0.78, shirt_color)
	_capsule("CowboyCoat", Vector3(0, -0.04, 0.018), 0.255, 0.76, coat_color)
	_box("LeftCoatLap", Vector3(-0.105, 0.22, -0.222), Vector3(0.105, 0.39, 0.035), coat_color, Vector3(0, 0, -13))
	_box("RightCoatLap", Vector3(0.105, 0.22, -0.222), Vector3(0.105, 0.39, 0.035), coat_color, Vector3(0, 0, 13))
	_capsule("NeckScarf", Vector3(0, 0.39, -0.005), 0.13, 0.18, Color(0.48, 0.075, 0.045))
	_box("ScarfTail", Vector3(0.10, 0.24, -0.245), Vector3(0.10, 0.25, 0.035), Color(0.43, 0.055, 0.035), Vector3(0, 0, -12))
	# Bracos, punhos e maos.
	_capsule("LeftArm", Vector3(-0.31, 0.015, 0), 0.095, 0.65, coat_color, Vector3(0, 0, -12))
	_capsule("RightArm", Vector3(0.31, 0.015, 0), 0.095, 0.65, coat_color, Vector3(0, 0, 12))
	_capsule("LeftCuff", Vector3(-0.38, -0.245, -0.008), 0.092, 0.12, leather)
	_capsule("RightCuff", Vector3(0.38, -0.245, -0.008), 0.092, 0.12, leather)
	_sphere("LeftHand", Vector3(-0.38, -0.33, -0.005), Vector3(0.075, 0.085, 0.07), skin_color)
	_sphere("RightHand", Vector3(0.38, -0.33, -0.005), Vector3(0.075, 0.085, 0.07), skin_color)
	# Cinto, fivela, coldre e cartucheira.
	_capsule("LeatherBelt", Vector3(0, -0.29, 0), 0.258, 0.085, leather)
	_box("BeltBuckle", Vector3(0, -0.29, -0.255), Vector3(0.105, 0.075, 0.025), brass, Vector3.ZERO, 0.55)
	_box("Holster", Vector3(0.235, -0.40, -0.12), Vector3(0.13, 0.31, 0.18), dark_leather, Vector3(0, 0, -10))
	_box("HolsterFlap", Vector3(0.235, -0.25, -0.205), Vector3(0.14, 0.08, 0.035), leather)
	for i in range(6):
		_sphere("BeltCartridge" + str(i), Vector3(-0.19 + i * 0.065, -0.285, -0.255), Vector3(0.018, 0.045, 0.018), brass)
	# Pescoco e cabeca com cabelo, barba, olhos e nariz.
	_capsule("Neck", Vector3(0, 0.43, 0), 0.105, 0.20, skin_color)
	_sphere("Head", Vector3(0, 0.59, 0), Vector3(0.17, 0.205, 0.155), skin_color)
	_sphere("EarLeft", Vector3(-0.166, 0.59, -0.005), Vector3(0.045, 0.065, 0.035), skin_color)
	_sphere("EarRight", Vector3(0.166, 0.59, -0.005), Vector3(0.045, 0.065, 0.035), skin_color)
	_sphere("HairBack", Vector3(0, 0.62, 0.105), Vector3(0.17, 0.17, 0.075), beard)
	_sphere("JawBeard", Vector3(0, 0.49, -0.095), Vector3(0.135, 0.105, 0.085), beard)
	_sphere("MustacheLeft", Vector3(-0.052, 0.565, -0.145), Vector3(0.07, 0.027, 0.035), beard)
	_sphere("MustacheRight", Vector3(0.052, 0.565, -0.145), Vector3(0.07, 0.027, 0.035), beard)
	_sphere("Nose", Vector3(0, 0.595, -0.16), Vector3(0.035, 0.055, 0.045), skin_color.lightened(0.08))
	for side in [-1.0, 1.0]:
		_sphere("Eye" + str(side), Vector3(side * 0.065, 0.635, -0.142), Vector3(0.022, 0.018, 0.012), Color(0.12, 0.075, 0.045))
		_box("Eyebrow" + str(side), Vector3(side * 0.065, 0.672, -0.145), Vector3(0.055, 0.014, 0.018), beard)
	# Chapeu de aba larga com faixa e costura simples.
	_cylinder("HatBrim", Vector3(0, 0.79, 0), 0.36, 0.36, 0.055, hat_color)
	_cylinder("HatCrown", Vector3(0, 0.925, 0), 0.205, 0.205, 0.24, hat_color)
	_cylinder("HatBand", Vector3(0, 0.845, 0), 0.211, 0.211, 0.045, leather)
	_box("HatBandBuckle", Vector3(0.13, 0.85, -0.16), Vector3(0.055, 0.04, 0.018), brass, Vector3(0, -35, 0), 0.45)
