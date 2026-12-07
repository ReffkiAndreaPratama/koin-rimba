extends Node2D
## Gameplay KOIN RIMBA: tangkap koin/gading, hindari bom, jaga nyawa.

const AREA_W := 1280.0
const BASKET_Y := 600.0

var score := 0
var combo := 0
var lives := 3
var playing := false

var _items: Array = []
var _spawn_timer := 0.6
var _elapsed := 0.0
var _target_x := 640.0
var _shake := 0.0
var _t := 0.0
var _slow_time := 0.0
var _magnet_time := 0.0

var _tex := {}
var basket: Sprite2D
var _hud: CanvasLayer
var _score_label: Label
var _combo_label: Label
var _hearts: Array[TextureRect] = []
var _flash: ColorRect
var _panel: Control = null


func _ready() -> void:
	_tex = {
		"coin": load("res://assets/sprites/coin.png"),
		"tusk": load("res://assets/sprites/tusk.png"),
		"bomb": load("res://assets/sprites/bomb.png"),
		"heart": load("res://assets/sprites/heart.png"),
		"hourglass": load("res://assets/sprites/hourglass.png"),
		"magnet": load("res://assets/sprites/magnet.png"),
	}
	_build_background()
	_build_basket()
	_build_hud()
	_start_round()


func _process(delta: float) -> void:
	_t += delta
	_shake = maxf(0.0, _shake - delta * 30.0)
	position = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake
	if not playing:
		return

	_elapsed += delta
	_slow_time = maxf(0.0, _slow_time - delta)
	_magnet_time = maxf(0.0, _magnet_time - delta)

	var dir := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir += 1.0
	if dir != 0.0:
		_target_x += dir * 900.0 * delta
	_target_x = clampf(_target_x, 60.0, AREA_W - 60.0)
	basket.position.x = lerpf(basket.position.x, _target_x, clampf(delta * 14.0, 0.0, 1.0))

	_spawn_timer -= delta
	if _spawn_timer <= 0.0:
		_spawn_timer = lerpf(0.75, 0.32, clampf(_elapsed / 90.0, 0.0, 1.0)) * randf_range(0.8, 1.2)
		_spawn_item()

	var fall_mult := 0.4 if _slow_time > 0.0 else 1.0
	for it in _items.duplicate():
		var node: Sprite2D = it["node"]
		var kind: String = str(it["kind"])
		node.position.y += float(it["vy"]) * fall_mult * delta
		if _magnet_time > 0.0 and kind != "bomb" and absf(node.position.x - basket.position.x) < 320.0:
			node.position.x = move_toward(node.position.x, basket.position.x, 520.0 * delta)
		if node.position.y > BASKET_Y - 10.0 and node.position.y < BASKET_Y + 32.0 and absf(node.position.x - basket.position.x) < 46.0:
			_catch(it)
		elif node.position.y > 760.0:
			_items.erase(it)
			node.queue_free()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		_target_x = event.position.x
	elif event is InputEventScreenDrag:
		_target_x = event.position.x
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		_target_x = event.position.x
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if playing:
			_toggle_pause()


# ---------------------------------------------------------------- dunia

func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = Color("0d1420")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var spark_layer := Node2D.new()
	add_child(spark_layer)
	for i in 46:
		var star := ColorRect.new()
		star.size = Vector2(randf_range(2, 5), randf_range(2, 5))
		star.position = Vector2(randf_range(0, AREA_W), randf_range(0, 640))
		star.color = Color(1, 1, 1, randf_range(0.12, 0.5))
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		spark_layer.add_child(star)

	var ground := ColorRect.new()
	ground.color = Color("18251a")
	ground.position = Vector2(0, 660)
	ground.size = Vector2(AREA_W, 60)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ground)


func _build_basket() -> void:
	basket = Sprite2D.new()
	basket.texture = load("res://assets/sprites/basket.png")
	basket.scale = Vector2(3, 3)
	basket.position = Vector2(640, BASKET_Y)
	add_child(basket)


func _build_hud() -> void:
	_hud = CanvasLayer.new()
	_hud.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_hud)

	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(root)

	_score_label = Label.new()
	_score_label.text = "0"
	_score_label.position = Vector2(28, 14)
	_score_label.add_theme_font_size_override("font_size", 40)
	_score_label.add_theme_color_override("font_color", Color("f6d04d"))
	_score_label.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	_score_label.add_theme_constant_override("outline_size", 8)
	root.add_child(_score_label)

	var hearts_box := HBoxContainer.new()
	hearts_box.position = Vector2(30, 66)
	hearts_box.add_theme_constant_override("separation", 6)
	root.add_child(hearts_box)
	for i in 5:
		var h := TextureRect.new()
		h.texture = _tex["heart"]
		h.custom_minimum_size = Vector2(30, 27)
		h.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		h.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hearts_box.add_child(h)
		_hearts.append(h)

	_combo_label = Label.new()
	_combo_label.text = ""
	_combo_label.add_theme_font_size_override("font_size", 28)
	_combo_label.add_theme_color_override("font_color", Color("f6a04d"))
	_combo_label.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	_combo_label.add_theme_constant_override("outline_size", 6)
	_combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_combo_label.offset_left = -300
	_combo_label.offset_right = 300
	_combo_label.offset_top = 20
	_combo_label.offset_bottom = 60
	root.add_child(_combo_label)

	var pause_btn := Button.new()
	pause_btn.text = "II"
	pause_btn.add_theme_font_size_override("font_size", 20)
	pause_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pause_btn.offset_left = -74
	pause_btn.offset_top = 16
	pause_btn.offset_right = -20
	pause_btn.offset_bottom = 66
	_style(pause_btn)
	pause_btn.pressed.connect(_toggle_pause)
	root.add_child(pause_btn)

	var best := Label.new()
	best.text = "TERBAIK %d" % Scores.best
	best.add_theme_font_size_override("font_size", 16)
	best.add_theme_color_override("font_color", Color("8fa3b8"))
	best.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	best.offset_left = -220
	best.offset_top = 72
	best.offset_right = -20
	best.offset_bottom = 96
	best.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	root.add_child(best)

	_flash = ColorRect.new()
	_flash.color = Color(1, 0, 0, 0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(_flash)


# ---------------------------------------------------------------- ronde

func _start_round() -> void:
	score = 0
	combo = 0
	lives = 3
	_elapsed = 0.0
	_slow_time = 0.0
	_magnet_time = 0.0
	_spawn_timer = 0.5
	_target_x = 640.0
	basket.position = Vector2(640, BASKET_Y)
	for it in _items:
		(it["node"] as Node).queue_free()
	_items.clear()
	_refresh_hud()
	playing = true


func _refresh_hud() -> void:
	_score_label.text = str(score)
	for i in _hearts.size():
		_hearts[i].modulate = Color.WHITE if i < lives else Color(1, 1, 1, 0.18)
	_update_combo()


func _mult() -> int:
	return 1 + mini(4, int(combo / 5))


func _update_combo() -> void:
	_combo_label.text = ("COMBO x%d" % _mult()) if _mult() > 1 else ""


func _gain(n: int) -> void:
	score += n
	_score_label.text = str(score)


# ---------------------------------------------------------------- item

func _spawn_item() -> void:
	var bomb_chance := clampf(0.06 + _elapsed / 240.0, 0.0, 0.32)
	var roll := randf()
	var kind := "coin"
	if roll < bomb_chance:
		kind = "bomb"
	elif roll < bomb_chance + 0.12:
		kind = "tusk"
	elif roll < bomb_chance + 0.13:
		kind = "heart"
	elif roll < bomb_chance + 0.14:
		kind = "hourglass"
	elif roll < bomb_chance + 0.15:
		kind = "magnet"
	_spawn_item_at(kind, Vector2(randf_range(70.0, AREA_W - 70.0), -24.0), randf_range(170.0, 220.0) + _elapsed * 1.1)


func _spawn_item_at(kind: String, pos: Vector2, vy := 0.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _tex[kind]
	s.scale = Vector2(3, 3)
	s.position = pos
	add_child(s)
	_items.append({"node": s, "kind": kind, "vy": vy})
	return s


func _catch(it: Dictionary) -> void:
	var node: Sprite2D = it["node"]
	var kind: String = it["kind"]
	_items.erase(it)
	match kind:
		"coin":
			combo += 1
			_gain(10 * _mult())
			Sfx.play("catch")
			_popup("+%d" % (10 * _mult()), node.position, Color("f6d04d"))
		"tusk":
			combo += 1
			_gain(25 * _mult())
			Sfx.play("tusk")
			_popup("+%d" % (25 * _mult()), node.position, Color("efe4c8"))
		"heart":
			lives = mini(5, lives + 1)
			Sfx.play("heart")
			_popup("+1 NYAWA", node.position, Color("e43b44"))
		"hourglass":
			_slow_time = 4.0
			Sfx.play("combo", 0.8)
			_popup("PELAN 4 DETIK", node.position, Color("8fd3ff"))
		"magnet":
			_magnet_time = 6.0
			Sfx.play("combo", 0.9)
			_popup("MAGNET 6 DETIK", node.position, Color("ff8fa3"))
		"bomb":
			combo = 0
			lives -= 1
			_shake = 14.0
			Sfx.play("bomb")
			_flash_red()
			_refresh_hud()
			if lives <= 0:
				node.queue_free()
				_game_over()
				return
	_refresh_hud()
	node.queue_free()


func _popup(text: String, pos: Vector2, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 24)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color("1a1c2c"))
	l.add_theme_constant_override("outline_size", 5)
	l.position = pos + Vector2(-20, -30)
	add_child(l)
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "position:y", l.position.y - 46.0, 0.5)
	tw.tween_property(l, "modulate:a", 0.0, 0.5).set_delay(0.15)
	tw.set_parallel(false)
	tw.tween_callback(l.queue_free)


func _flash_red() -> void:
	_flash.color = Color(1, 0.15, 0.15, 0.35)
	var tw := create_tween()
	tw.tween_property(_flash, "color:a", 0.0, 0.35)


# ---------------------------------------------------------------- panel & skor

func _game_over() -> void:
	playing = false
	var new_best := Scores.submit(score)
	Sfx.play("over")
	_show_panel("GAME OVER", func(vb: VBoxContainer) -> void:
		var l := Label.new()
		l.text = "SKOR: %d" % score
		l.add_theme_font_size_override("font_size", 34)
		l.add_theme_color_override("font_color", Color("f6d04d"))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(l)
		var b := Label.new()
		b.text = "REKOR BARU!" if new_best else ("TERBAIK: %d" % Scores.best)
		b.add_theme_font_size_override("font_size", 20)
		b.add_theme_color_override("font_color", Color("9df07a") if new_best else Color("8fa3b8"))
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(b)
		_button(vb, "MAIN LAGI", func() -> void:
			get_tree().paused = false
			get_tree().reload_current_scene()
		)
		_button(vb, "KE JUDUL", func() -> void:
			get_tree().paused = false
			get_tree().change_scene_to_file("res://scenes/title.tscn")
		)
	)


func _toggle_pause() -> void:
	if _panel:
		_close_panel()
		get_tree().paused = false
		return
	get_tree().paused = true
	_show_panel("JEDA", func(vb: VBoxContainer) -> void:
		_button(vb, "LANJUTKAN", func() -> void:
			_close_panel()
			get_tree().paused = false
		)
		_button(vb, "KE JUDUL", func() -> void:
			get_tree().paused = false
			get_tree().change_scene_to_file("res://scenes/title.tscn")
		)
	)


func _show_panel(title: String, build_content: Callable) -> void:
	_close_panel()
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.add_child(root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.07, 0.1, 0.09, 0.96)
	style.border_color = Color("4f9e4a")
	style.set_border_width_all(3)
	style.set_corner_radius_all(10)
	style.content_margin_left = 40
	style.content_margin_right = 40
	style.content_margin_top = 24
	style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", style)
	center.add_child(panel)
	var vb := VBoxContainer.new()
	vb.custom_minimum_size = Vector2(420, 0)
	vb.add_theme_constant_override("separation", 12)
	panel.add_child(vb)
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 34)
	t.add_theme_color_override("font_color", Color("f6d04d"))
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(t)
	build_content.call(vb)
	_panel = root


func _close_panel() -> void:
	if _panel:
		_panel.queue_free()
		_panel = null


func _button(parent: Node, text: String, handler: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, 48)
	b.add_theme_font_size_override("font_size", 20)
	_style(b)
	b.pressed.connect(func() -> void:
		Sfx.play("ui")
		handler.call()
	)
	parent.add_child(b)
	return b


func _style(b: Button) -> void:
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
	b.focus_mode = Control.FOCUS_NONE
