extends Node
## Uji gameplay KOIN RIMBA: tangkap koin, bom, hati, lalu game over.

func _ready() -> void:
	var had := FileAccess.file_exists(Scores.SAVE_PATH)
	var backup := FileAccess.get_file_as_string(Scores.SAVE_PATH) if had else ""
	var best_before := Scores.best

	var game: Node2D = (load("res://scenes/game.tscn") as PackedScene).instantiate()
	add_child(game)
	await get_tree().create_timer(0.3).timeout
	var basket: Node2D = game.get("basket")

	game.call("_spawn_item_at", "coin", Vector2(basket.position.x, 560), 300.0)
	await get_tree().create_timer(0.4).timeout
	print("SMOKE: score_after_coin=", game.get("score"))

	game.call("_spawn_item_at", "bomb", Vector2(basket.position.x, 560), 300.0)
	await get_tree().create_timer(0.4).timeout
	print("SMOKE: lives_after_bomb=", game.get("lives"))

	game.call("_spawn_item_at", "heart", Vector2(basket.position.x, 560), 300.0)
	await get_tree().create_timer(0.4).timeout
	print("SMOKE: lives_after_heart=", game.get("lives"))

	game.call("_spawn_item_at", "hourglass", Vector2(basket.position.x, 560), 300.0)
	await get_tree().create_timer(0.4).timeout
	print("SMOKE: slow_time=", game.get("_slow_time"))

	game.call("_spawn_item_at", "magnet", Vector2(basket.position.x, 560), 300.0)
	await get_tree().create_timer(0.4).timeout
	print("SMOKE: magnet_time=", game.get("_magnet_time"))
	var magnet_ok: bool = float(game.get("_magnet_time")) > 0.0

	var coin_node = game.call("_spawn_item_at", "coin", Vector2(basket.position.x + 220.0, 400), 60.0)
	var dist_start: float = absf(coin_node.position.x - basket.position.x)
	await get_tree().create_timer(0.5).timeout
	var dist_end: float = absf(coin_node.position.x - basket.position.x)
	print("SMOKE: coin_dist ", dist_start, " -> ", dist_end)
	var attract_ok: bool = dist_end < dist_start - 40.0

	for i in 6:
		game.call("_spawn_item_at", "bomb", Vector2(basket.position.x, 560), 300.0)
		await get_tree().create_timer(0.4).timeout
	print("SMOKE: playing_after_death=", game.get("playing"))

	var passed: bool = not bool(game.get("playing")) and int(game.get("score")) >= 10 and magnet_ok and attract_ok
	print("SMOKE: ", "PASS" if passed else "FAIL")

	if had:
		var f := FileAccess.open(Scores.SAVE_PATH, FileAccess.WRITE)
		if f:
			f.store_string(backup)
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(Scores.SAVE_PATH))
	Scores.best = best_before
	get_tree().quit(0 if passed else 1)
