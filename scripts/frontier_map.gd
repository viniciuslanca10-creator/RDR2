extends Node3D
## Cenário procedural do Vale Frontier: colinas, estrada, rio, pinheiros e pedras.
## Elementos decorativos leves para manter o protótipo adequado a celulares.

var rng := RandomNumberGenerator.new()

func _ready() -> void:
    rng.seed = 82461
    _make_hills()
    _make_road()
    _make_river()
    _scatter_trees(95)
    _scatter_rocks(38)
    _make_town()

func _mat(color: Color) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    m.roughness = 1.0
    return m

func _mesh(mesh: PrimitiveMesh, node_name: String, pos: Vector3, scale_value: Vector3, material: Material, parent: Node = self) -> MeshInstance3D:
    var n := MeshInstance3D.new()
    n.name = node_name
    n.mesh = mesh
    n.position = pos
    n.scale = scale_value
    n.material_override = material
    parent.add_child(n)
    return n

func _make_hills() -> void:
    var grass := _mat(Color(0.39, 0.43, 0.22))
    for i in range(13):
        var hill := SphereMesh.new()
        hill.radius = 1.0
        hill.height = 2.0
        var x := rng.randf_range(-105.0, 105.0)
        var z := rng.randf_range(-100.0, 100.0)
        _mesh(hill, "RollingHill", Vector3(x, -1.8, z), Vector3(rng.randf_range(9.0, 19.0), rng.randf_range(3.0, 8.0), rng.randf_range(10.0, 22.0)), grass)

func _make_road() -> void:
    var road := PlaneMesh.new()
    road.size = Vector2(9, 210)
    _mesh(road, "DustRoad", Vector3(7, 0.015, 0), Vector3.ONE, _mat(Color(0.42, 0.31, 0.19)))
    var track := PlaneMesh.new()
    track.size = Vector2(1.2, 210)
    _mesh(track, "RoadTrackLeft", Vector3(4.8, 0.025, 0), Vector3.ONE, _mat(Color(0.34, 0.25, 0.16)))
    _mesh(track, "RoadTrackRight", Vector3(9.2, 0.025, 0), Vector3.ONE, _mat(Color(0.34, 0.25, 0.16)))

func _make_river() -> void:
    var water := PlaneMesh.new()
    water.size = Vector2(240, 11)
    var river := _mesh(water, "BlueRiver", Vector3(-38, 0.04, 0), Vector3.ONE, _mat(Color(0.12, 0.32, 0.39, 0.92)))
    river.rotation_degrees.y = -12.0

func _make_tree(pos: Vector3, size_value: float) -> void:
    var trunk := CylinderMesh.new()
    trunk.top_radius = 0.12 * size_value
    trunk.bottom_radius = 0.2 * size_value
    trunk.height = 2.1 * size_value
    _mesh(trunk, "PineTrunk", pos + Vector3(0, size_value, 0), Vector3.ONE, _mat(Color(0.25, 0.14, 0.075)))
    var leaves := ConeMesh.new()
    leaves.bottom_radius = 1.0 * size_value
    leaves.height = 2.8 * size_value
    _mesh(leaves, "PineCrown", pos + Vector3(0, 2.8 * size_value, 0), Vector3.ONE, _mat(Color(0.16, 0.25, 0.13)))

func _scatter_trees(count: int) -> void:
    for i in range(count):
        var x := rng.randf_range(-112.0, 112.0)
        var z := rng.randf_range(-108.0, 108.0)
        if abs(x - 7.0) < 10.0 or abs(x + 38.0) < 9.0:
            continue
        _make_tree(Vector3(x, 0, z), rng.randf_range(0.65, 1.45))

func _scatter_rocks(count: int) -> void:
    var rock_mat := _mat(Color(0.34, 0.32, 0.27))
    for i in range(count):
        var rock := SphereMesh.new()
        rock.radius = 1.0
        rock.height = 2.0
        var p := Vector3(rng.randf_range(-112, 112), 0.2, rng.randf_range(-108, 108))
        _mesh(rock, "Boulder", p, Vector3(rng.randf_range(0.5, 1.8), rng.randf_range(0.35, 1.0), rng.randf_range(0.5, 1.4)), rock_mat)

func _make_town() -> void:
    var wood := _mat(Color(0.29, 0.17, 0.095))
    var roof_mat := _mat(Color(0.16, 0.12, 0.09))
    for i in range(3):
        var building := BoxMesh.new()
        building.size = Vector3(7, 4, 6)
        var x := 22.0 + float(i) * 10.0
        _mesh(building, "FrontierTownBuilding", Vector3(x, 2.0, -24.0), Vector3.ONE, wood)
        var roof := PrismMesh.new()
        roof.size = Vector3(8, 2.2, 7)
        _mesh(roof, "TownRoof", Vector3(x, 5.0, -24.0), Vector3.ONE, roof_mat)
