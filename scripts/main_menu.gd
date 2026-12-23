extends Control

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color(0.025, 0.02, 0.02, 1.0)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var cover := TextureRect.new()
	cover.texture = load("res://assets/rdr2_cover.jpg")
	cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	cover.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cover)
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.18)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var play := Button.new()
	play.text = "JOGAR"
	play.custom_minimum_size = Vector2(250, 72)
	play.add_theme_font_size_override("font_size", 30)
	play.add_theme_color_override("font_color", Color(1, 0.9, 0.72))
	play.add_theme_color_override("font_hover_color", Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.25, 0.12, 0.07, 0.92)
	style.border_color = Color(0.86, 0.61, 0.34)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.content_margin_left = 28
	style.content_margin_right = 28
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	play.add_theme_stylebox_override("normal", style)
	play.add_theme_stylebox_override("hover", style)
	play.add_theme_stylebox_override("pressed", style)
	play.anchor_left = 0.5
	play.anchor_right = 0.5
	play.anchor_top = 0.78
	play.anchor_bottom = 0.78
	play.offset_left = -125
	play.offset_right = 125
	play.offset_top = -36
	play.offset_bottom = 36
	add_child(play)
	play.pressed.connect(func(): queue_free())
