extends Control
## Layar judul KOIN RIMBA: koin jatuh, judul bergoyang, menu.

var _t := 0.0
var _coins: Array = []
var _title: Label


func _ready() -> void:
	_build()


func _process(delta: float) -> void:
	_t += delta
	for c in _coins:
		var s: Sprite2D = c["node"]
		s.position.y += float(c["vy"]) * delta
		s.rotation += delta * float(c["spin"])
		if s.position.y > 660.0:
			s.position = Vector2(randf_range(60, 1220), randf_range(-140, -20))
			c["vy"] = randf_range(40, 110)
	if _title:
		_title.pivot_offset = _title.size * 0.5
		_title.rotation = sin(_t * 1.4) * 0.012
		_title.scale = Vector2.ONE * (1.0 + sin(_t * 2.2) * 0.012)


func _build() -> void:
	var bg := ColorRect.new()
	bg.color = Color("0d1420")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	for i in 40:
		var star := ColorRect.new()
		star.size = Vector2(randf_range(2, 5), randf_range(2, 5))
		star.position = Vector2(randf_range(0, 1280), randf_range(0, 520))
		var a := randf_range(0.15, 0.6)
		star.color = Color(1, 1, 1, a)
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(star)

	var coin_tex: Texture2D = load("res://assets/sprites/coin.png")
	for i in 14:
		var s := Sprite2D.new()
		s.texture = coin_tex
		s.scale = Vector2(3, 3)
		s.position = Vector2(randf_range(60, 1220), randf_range(-200, 600))
		add_child(s)
		_coins.append({"node": s, "vy": randf_range(40, 110), "spin": randf_range(-2.0, 2.0)})

	var basket := Sprite2D.new()
	basket.texture = load("res://assets/sprites/basket.png")
	basket.scale = Vector2(3, 3)
	basket.position = Vector2(640, 668)
	add_child(basket)

	_title = Label.new()
	_title.text = "KOIN RIMBA"
	_title.add_theme_font_size_override("font_size", 92)
	_title.add_theme_color_override("font_color", Color("f6d04d"))
	_title.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	_title.add_theme_constant_override("outline_size", 12)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_title.offset_left = -620
	_title.offset_right = 620
	_title.offset_top = 70
	_title.offset_bottom = 190
	add_child(_title)

	var sub := Label.new()
	sub.text = "Spin-off arcade dari dunia BURU"
	sub.add_theme_font_size_override("font_size", 20)
	sub.add_theme_color_override("font_color", Color("8fa3b8"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.set_anchors_preset(Control.PRESET_CENTER_TOP)
	sub.offset_left = -400
	sub.offset_right = 400
	sub.offset_top = 200
	sub.offset_bottom = 232
	add_child(sub)

	var best := Label.new()
	best.text = "TERBAIK: %d" % Scores.best
	best.add_theme_font_size_override("font_size", 24)
	best.add_theme_color_override("font_color", Color("e8f0f4"))
	best.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	best.set_anchors_preset(Control.PRESET_CENTER_TOP)
	best.offset_left = -400
	best.offset_right = 400
	best.offset_top = 250
	best.offset_bottom = 286
	add_child(best)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.offset_top = 170
	add_child(center)

	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.1, 0.09, 0.92)
	style.border_color = Color("4f9e4a")
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.content_margin_left = 40
	style.content_margin_right = 40
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	_button(box, "MULAI", func() -> void:
		get_tree().change_scene_to_file("res://scenes/game.tscn")
	)
	_button(box, "KELUAR", func() -> void:
		get_tree().quit()
	)

	var hint := Label.new()
	hint.text = "Tangkap koin & gading. Hindari bom. Geser layar atau pakai A/D."
	hint.add_theme_font_size_override("font_size", 16)
	hint.add_theme_color_override("font_color", Color("6b7f90"))
	hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hint.offset_left = -420
	hint.offset_right = 420
	hint.offset_top = -40
	hint.offset_bottom = -14
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)


func _button(parent: Node, text: String, handler: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(320, 52)
	b.add_theme_font_size_override("font_size", 22)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("1d2b1f")
	normal.border_color = Color("4f9e4a")
	normal.set_border_width_all(3)
	normal.set_corner_radius_all(8)
	var hover := StyleBoxFlat.new()
	hover.bg_color = Color("2a3d2c")
	hover.border_color = Color("63c74d")
	hover.set_border_width_all(3)
	hover.set_corner_radius_all(8)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", normal)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_color_override("font_color", Color("e8f0dc"))
	b.pressed.connect(func() -> void:
		Sfx.play("ui")
		handler.call()
	)
	parent.add_child(b)
	return b
