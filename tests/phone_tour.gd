extends SceneTree
## Phone visual tour: every scene as a phone player sees it — Mobile renderer,
## Medium (the phone default), 20:9, touch controls on.
##   godot --rendering-method mobile --resolution 1600x720 --path . -s res://tests/phone_tour.gd -- [keys…]
## Images: user://phone_<key>_<i>.png
var _user_files := preload("res://tests/user_files.gd").backup()   # never touch the player's save

const VIEWS := {
	"g": ["res://scenes/floor_g.tscn", [[Vector3(0, 0.05, 4.6), 0.0, -0.05], [Vector3(-1.0, 0.05, 0.5), 0.75, -0.1], [Vector3(2.0, 0.05, -1.5), -2.4, -0.05]]],
	"stair": ["res://scenes/stairwell.tscn", [[Vector3(0, 0.05, -0.8), 0.0, 0.35]]],
	"1": ["res://scenes/floor_01.tscn", [[Vector3(0, 0.05, -2.0), 0.0, -0.05], [Vector3(-6, 0.05, -10), 1.57, -0.05]]],
	"2": ["res://scenes/floor_02.tscn", [[Vector3(0.2, 0.05, 1.0), 0.0, 0.0], [Vector3(0.2, 0.05, -20.0), 0.0, 0.0]]],
	"3": ["res://scenes/floor_03.tscn", [[Vector3(0, 0.05, 14), 0.0, 0.0], [Vector3(-4, 0.05, -1), 1.57, 0.0]]],
	"4": ["res://scenes/floor_04.tscn", [[Vector3(4.0, 0.05, 1.0), 0.0, -0.05], [Vector3(-1.2, 0.05, 0.2), 0.3, -0.2], [Vector3(-3, 0.05, -4), 1.2, -0.05]]],
	"5": ["res://scenes/floor_05.tscn", [[Vector3(0, 0.05, 10.5), 0.0, -0.02], [Vector3(-8, 0.05, -4), -0.8, -0.05]]],
	"6": ["res://scenes/floor_06.tscn", [[Vector3(0, 0.05, 9.0), 0.0, 0.1], [Vector3(-3.5, 0.05, 1.5), -1.2, 0.35]]],
	"7": ["res://scenes/floor_07.tscn", [[Vector3(0, 0.05, 10.5), 0.0, 0.0], [Vector3(-7.5, 0.05, 10.0), 0.55, 0.0]]],
	"8": ["res://scenes/floor_08.tscn", [[Vector3(0, 0.05, 11.0), 0.0, 0.0], [Vector3(5.6, 7.25, -6.0), -1.57, 0.0]]],
	"9": ["res://scenes/floor_09.tscn", [[Vector3(0, 0.05, 6), 0.0, -0.15]]],
}

func _initialize() -> void:
	await process_frame; await process_frame
	var gs = root.get_node("GameState"); gs.test_mode = true
	var G = root.get_node("Graphics"); G.apply(1); G.auto_mode = false
	gs.settings.touch_controls = 1
	print("renderer ", RenderingServer.get_current_rendering_method(), " window ", DisplayServer.window_get_size())
	var keys: Array = OS.get_cmdline_user_args()
	if keys.is_empty():
		keys = ["menu", "intro", "g", "stair", "1", "2", "3", "4", "5", "6", "7", "8", "9"]
	for key in keys:
		if key == "menu":
			var m = load("res://scenes/menu.tscn").instantiate(); root.add_child(m)
			for i in 90: await process_frame
			root.get_texture().get_image().save_png("user://phone_menu_0.png")
			m.queue_free(); await process_frame; await process_frame
			continue
		if key == "intro":
			gs.new_game()
			var it = load("res://scenes/intro.tscn").instantiate(); root.add_child(it)
			var k := 0
			for t in [4.0, 18.5]:
				while it._t < t:
					await process_frame
				root.get_texture().get_image().save_png("user://phone_intro_%d.png" % k); k += 1
			it.set_process(false); it.queue_free(); await process_frame; await process_frame
			continue
		var cfg: Array = VIEWS[key]
		gs.new_game("floor9" if key == "9" else "normal")
		gs.stair_from = 3
		var f = load(cfg[0]).instantiate(); root.add_child(f)
		await create_timer(0.7).timeout
		if "director" in f and f.director:
			f.director.enabled = false
		f.busy = true
		f.hud.fade_to(0.0, 0.01)
		var i := 0
		for v in cfg[1]:
			f.player.teleport(v[0]); f.player.rotation.y = v[1]; f.player.cam.rotation.x = v[2]
			f.player.light.visible = key != "9"
			for n in 45: await process_frame
			root.get_texture().get_image().save_png("user://phone_%s_%d.png" % [key, i])
			i += 1
		f.queue_free(); await process_frame; await process_frame
	print("saved"); quit()

func _finalize() -> void:
	preload("res://tests/user_files.gd").restore(_user_files)
