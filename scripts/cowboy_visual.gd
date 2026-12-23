extends Node3D
## Modelo 3D procedural original de um cowboy para o prototipo Frontier.
## As cores podem ser alteradas no Inspector para criar outros personagens.

@export var coat_color: Color = Color(0.34, 0.16, 0.09)
@export var shirt_color: Color = Color(0.78, 0.68, 0.48)
@export var hat_color: Color = Color(0.16, 0.09, 0.05)
@export var pants_color: Color = Color(0.22, 0.20, 0.17)
@export var skin_color: Color = Color(0.72, 0.49, 0.34)

func _ready() -> void:
    _build_character()

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.88
    return material

func _part(mesh: PrimitiveMesh, part_name: String, pos: Vector3, rot: Vector3, color: Color) -> void:
    var item := MeshInstance3D.new()
    item.name = part_name
    item.mesh = mesh
    item.position = pos
    item.rotation_degrees = rot
    item.material_override = _material(color)
    add_child(item)

func _capsule(part_name: String, pos: Vector3, radius: float, height: float, color: Color, rot: Vector3 = Vector3.ZERO) -> void:
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    _part(mesh, part_name, pos, rot, color)

func _cylinder(part_name: String, pos: Vector3, radius: float, height: float, color: Color) -> void:
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    _part(mesh, part_name, pos, Vector3.ZERO, color)

func _build_character() -> void:
    # Pernas, botas e cinto
    _capsule("LeftLeg", Vector3(-0.14, -0.62, 0), 0.105, 0.72, pants_color, Vector3(0, 0, -3))
    _capsule("RightLeg", Vector3(0.14, -0.62, 0), 0.105, 0.72, pants_color, Vector3(0, 0, 3))
    _capsule("LeftBoot", Vector3(-0.14, -0.94, -0.035), 0.11, 0.28, Color(0.12, 0.07, 0.04))
    _capsule("RightBoot", Vector3(0.14, -0.94, -0.035), 0.11, 0.28, Color(0.12, 0.07, 0.04))
    _cylinder("LeatherBelt", Vector3(0, -0.27, 0), 0.255, 0.09, Color(0.12, 0.07, 0.035))
    # Tronco, casaco e lenço
    _capsule("ShirtTorso", Vector3(0, 0.02, 0), 0.235, 0.78, shirt_color)
    _capsule("CowboyCoat", Vector3(0, -0.02, 0.018), 0.255, 0.76, coat_color)
    _capsule("NeckScarf", Vector3(0, 0.39, -0.005), 0.13, 0.18, Color(0.48, 0.08, 0.055))
    # Bracos
    _capsule("LeftArm", Vector3(-0.31, 0.02, 0), 0.09, 0.62, coat_color, Vector3(0, 0, -12))
    _capsule("RightArm", Vector3(0.31, 0.02, 0), 0.09, 0.62, coat_color, Vector3(0, 0, 12))
    _capsule("LeftHand", Vector3(-0.38, -0.29, -0.005), 0.075, 0.17, skin_color)
    _capsule("RightHand", Vector3(0.38, -0.29, -0.005), 0.075, 0.17, skin_color)
    # Cabeca e chapeu
    var head := SphereMesh.new()
    head.radius = 0.17
    head.height = 0.34
    _part(head, "Head", Vector3(0, 0.57, 0), Vector3.ZERO, skin_color)
    _cylinder("HatBrim", Vector3(0, 0.76, 0), 0.34, 0.045, hat_color)
    _cylinder("HatCrown", Vector3(0, 0.88, 0), 0.205, 0.22, hat_color)
    # Fivela visivel na frente
    var buckle := BoxMesh.new()
    buckle.size = Vector3(0.09, 0.07, 0.025)
    _part(buckle, "BeltBuckle", Vector3(0, -0.27, -0.25), Vector3.ZERO, Color(0.78, 0.61, 0.22))
