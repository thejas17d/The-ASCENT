extends SceneTree
## Regression tests for the v0.12 bug hunt + mobile pass.
## godot --headless --path . -s res://tests/test_fixes.gd
var _user_files := preload("res://tests/user_files.gd").backup()   # never touch the player's save
var fails := 0
var gs: Node
var dread: Node

func check(cond: bool, name: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + name)
	if not cond: fails += 1

func wait(s: float) -> void:
	await create_timer(s).timeout

func open(path: String, mode := "normal") -> Node:
	gs.new_game(mode)
	var f = load(path).instantiate(); root.add_child(f)
	await wait(0.5)
	if "director" in f and f.director:
		f.director.enabled = false
	return f

func close(f: Node) -> void:
	f.queue_free()
	await process_frame; await process_frame

func _initialize() -> void:
	gs = root.get_node("GameState"); dread = root.get_node("Dread")
	await process_frame; await process_frame
	gs.test_mode = true
	root.get_node("Graphics").auto_mode = false

	# 1. no dread build-up while a dialog is open or a cutscene holds your controls
	var f = await open("res://scenes/floor_03.tscn")
	f.player.light.visible = false
	dread.reset(20.0)
	f.player.input_enabled = false
	await wait(1.0)
	check(dread.value <= 20.01, "dread: doesn't rise while a scripted moment holds your controls (%.1f)" % dread.value)
	f.player.input_enabled = true
	await wait(1.0)
	check(dread.value > 20.5, "dread: rises again in the dark once you can act (%.1f)" % dread.value)
	# 3. the Supervisor watches you hide (Floor 3)
	f.sup.activate(f.player.global_position + Vector3(0, 0, -4))
	f.sup._set_state(f.sup.S.CHASE)
	f.sup.last_perception = {"seen": true, "heard": false, "light": false, "strength": 1.0}
	var spot := Node3D.new(); spot.set_meta("hide_kind", "locker"); f.add_child(spot)
	f.on_player_hid(spot)
	check(f.sup.saw_player_hide and int(f.sup.hide_memory.get("locker", 0)) == 1, "floor 3: hiding in front of it is noticed (and remembered)")
	await close(f)
	f = await open("res://scenes/floor_05.tscn")
	f.sup._set_state(f.sup.S.CHASE)
	f.sup.last_perception = {"seen": false, "heard": true, "light": false, "strength": 1.0}
	spot = Node3D.new(); spot.set_meta("hide_kind", "locker"); f.add_child(spot)
	f.on_player_hid(spot)
	check(f.sup.saw_player_hide, "floor 5: the blind hunter hears you climb into the locker")
	# 4. a voice note lowers dread relative to what else happens
	gs.items["voice"] = 1
	dread.reset(80.0)
	f.play_voice_note()
	await wait(0.5)
	dread.add(20.0)
	await wait(0.3)
	check(dread.value > 82.0, "voice note: a scare during it still counts (%.1f)" % dread.value)
	await close(f)

	# 2. the stairwell is safe
	gs.new_game(); gs.stair_from = 2
	f = load("res://scenes/stairwell.tscn").instantiate(); root.add_child(f)
	await wait(0.5)
	f.player.light.visible = false
	dread.reset(50.0)
	await wait(1.0)
	check(dread.value <= 50.01 and f.in_safe_zone(), "stairwell: dread can't build between floors")
	var falls: int = gs.falls
	gs.last_scene_request = ""
	dread.reset(99.0); dread.add(5.0)
	await wait(0.4)
	check(gs.falls == falls and gs.last_scene_request == "" and dread.value <= 40.01, "stairwell: a breakdown steadies you, no fall")
	await close(f)

	# 6. Floor 1: the 25th chair re-arms if you were at the entrance when it was due
	f = await open("res://scenes/floor_01.tscn")
	f.player.teleport(Vector3(0, 0.05, 0.6))
	f._extra_due = 0.05
	await wait(0.3)
	check(f.extra_chair == null and f._extra_due > 0.0, "floor 1: the 25th chair waits while you're at the entrance")
	f.player.teleport(Vector3(0, 0.05, -5.0))
	await wait(3.5)
	check(f.extra_chair != null, "floor 1: …and appears once you're back in the office")
	await close(f)

	# 7. no duplicate collectibles; burning on a retry removes the kept letter
	f = await open("res://scenes/floor_04.tscn")
	f.choose_letter(true); f.choose_letter(true)
	check(gs.collectibles.count("h_letter") == 1, "floor 4: keeping the letter twice records it once")
	f.choose_letter(false)
	check(not gs.collectibles.has("h_letter") and gs.choices.letter == "burned", "floor 4: burning it on a retry removes it")
	await close(f)
	# Floor 3 revisit after solving: no pages to pick up again
	gs.new_game(); gs.solved[3] = true
	f = load("res://scenes/floor_03.tscn").instantiate(); root.add_child(f)
	await wait(0.4)
	var pages_left := 0
	for b in f.find_children("*", "StaticBody3D", true, false):
		if str(b.get_meta("item", "")).begins_with("r_page_"):
			pages_left += 1
	check(pages_left == 0, "floor 3 revisit: the report is whole, no stray pages (%d)" % pages_left)
	await close(f)

	# 5. Floor 8: the ending can't be interrupted or doubled
	f = await open("res://scenes/floor_08.tscn")
	f.start_chase()
	await wait(0.2)
	f.on_tank = true
	f.confront()
	check(f.sup.state == f.sup.S.DORMANT or not f.sup.is_physics_processing() or not f.sup.visible, "floor 8: the Supervisor stops when you reach Papa")
	gs.last_scene_request = ""
	f.end_game("escape")
	var first: String = gs.choices.get("ending", "")
	f.end_game("truth")
	check(gs.choices.get("ending", "") == first, "floor 8: the ending can only be chosen once")
	await close(f)

	# mobile: pause on back / background, hidden buttons aren't dead spots, controls text, brightness
	gs.settings.touch_controls = 1
	f = await open("res://scenes/floor_g.tscn")
	f.pause_menu.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(f.pause_menu.is_open(), "android back: pauses the game")
	f.pause_menu.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(not f.pause_menu.is_open(), "android back again: resumes")
	f.pause_menu.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(f.pause_menu.is_open(), "app loses focus (notification shade, call): auto-pause")
	f.pause_menu.close()
	var br = f.touch.buttons.breath
	br.visible = false
	var centre: Vector2 = br.position + Vector2(br.get_meta("radius"), br.get_meta("radius"))
	check(not f.touch.on_button(centre), "touch: the hidden BREATH button isn't a dead spot for looking")
	f.touch._toggle_crouch()
	check(f.touch.buttons.crouch.modulate != Color.WHITE, "touch: crouch shows when it's on")
	f.touch._toggle_crouch()
	var Hud = load("res://scripts/ui/hud.gd")
	check(not ("[E]" in Hud.controls_text("[E] close")) and not ("[Space]" in Hud.controls_text("Hold [Space] to hold your breath")), "hints name the on-screen buttons")
	var G = root.get_node("Graphics")
	var e0: float = G.env.tonemap_exposure
	gs.settings.brightness = 1.4; gs.apply_settings()
	check(G.env.tonemap_exposure > e0 * 1.3, "brightness setting raises exposure live (%.2f -> %.2f)" % [e0, G.env.tonemap_exposure])
	gs.settings.brightness = 1.0; gs.apply_settings()
	check(ProjectSettings.get_setting("application/config/quit_on_go_back") == false and ProjectSettings.get_setting("input_devices/sensors/enable_gyroscope") == true, "project: back button doesn't quit, gyroscope enabled")
	check(int(ProjectSettings.get_setting("display/window/size/viewport_height")) == 720, "project: 720p canvas (UI 25% bigger on phones)")
	await close(f)
	gs.settings.touch_controls = 0

	print("\n%d failure(s)" % fails)
	quit(1 if fails > 0 else 0)

func _finalize() -> void:
	preload("res://tests/user_files.gd").restore(_user_files)
