extends Node
## Perfil de desempenho para celulares Android.
## Mantem a renderizacao leve e reduz efeitos caros em aparelhos modestos.

@export_range(30, 60, 5) var target_fps: int = 60
@export var disable_realtime_shadows := true
@export var disable_expensive_post_fx := true

func _ready() -> void:
	Engine.max_fps = target_fps
	Engine.physics_ticks_per_second = 60
	_apply_mobile_profile(get_tree().root)

func _apply_mobile_profile(node: Node) -> void:
	if node is DirectionalLight3D or node is OmniLight3D or node is SpotLight3D:
		if disable_realtime_shadows:
			node.shadow_enabled = false
	if node is Camera3D:
		node.far = minf(node.far, 350.0)
	if node is WorldEnvironment and node.environment:
		var env: Environment = node.environment
		if disable_expensive_post_fx:
			env.glow_enabled = false
			env.ssr_enabled = false
			env.ssil_enabled = false
	for child in node.get_children():
		_apply_mobile_profile(child)
