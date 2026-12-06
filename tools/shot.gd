extends Node
## QA visual KOIN RIMBA: tangkap screenshot lalu keluar.
## Jalankan: godot --path . res://tools/shot.tscn -- <title|game>

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var target := args[0] if args.size() > 0 else "title"
	var scene_path := "res://scenes/title.tscn"
	if target == "game":
		scene_path = "res://scenes/game.tscn"
	var scene: Node = (load(scene_path) as PackedScene).instantiate()
	add_child(scene)
	await get_tree().create_timer(1.0).timeout
	if target == "game":
		scene.call("_spawn_item_at", "coin", Vector2(500, 300), 0.0)
		scene.call("_spawn_item_at", "tusk", Vector2(700, 200), 0.0)
		scene.call("_spawn_item_at", "bomb", Vector2(900, 350), 0.0)
		scene.call("_spawn_item_at", "heart", Vector2(1100, 250), 0.0)
		await get_tree().create_timer(0.3).timeout
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://shots"))
	img.save_png("res://shots/%s.png" % target)
	var small := img.duplicate()
	small.resize(640, 360, Image.INTERPOLATE_BILINEAR)
	small.save_png("res://shots/%s_small.png" % target)
	print("SHOT saved: ", target)
	get_tree().quit()
