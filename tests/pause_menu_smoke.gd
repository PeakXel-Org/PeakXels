extends SceneTree


func _initialize():
	run.call_deferred()


func run():
	seed(143)
	var level = load("res://scenes/tutorial/tutorial.tscn").instantiate()
	root.add_child(level)
	current_scene = level
	await process_frame
	var ui = level.get_node("Player/UI")
	var pause = ui.get_node("PauseButton")
	var menu = ui.get_node("SettingsPanel")
	var panel = menu.get_node("PanelContainer")
	var actions = panel.get_node("Actions")
	var confirm = panel.get_node("Confirm")
	var gears = panel.get_node("Gears")
	for i in 3:
		pause.pressed.emit()
		var start = gears.get_node("TopLarge").rotation
		await create_timer(0.5,true,false,true).timeout
		var a = gears.get_node("TopLarge").rotation
		assert(paused and Engine.time_scale == 0 and menu.visible)
		assert(a > start and gears.get_node("TopSmall").rotation < 0.226893)
		assert(gears.get_node("BottomLarge").rotation < 0 and gears.get_node("BottomSmall").rotation > 0.226893)
		actions.get_node("Resume").pressed.emit()
		await create_timer(0.15,true,false,true).timeout
		assert(gears.get_node("TopLarge").rotation == a)
	pause.pressed.emit()
	var sfx_bus := AudioServer.get_bus_index(&"SFX")
	assert(sfx_bus >= 0)
	for sound in [level.get_node("Player/WalkingSound"), menu.get_node("Chime"), menu.get_node("ReactionSound")]:
		assert(sound.bus == &"SFX")
	var music := root.get_node("BackgroundMusic") as AudioStreamPlayer
	var music_db := music.volume_db
	actions.get_node("SFX").value = 0
	assert(AudioServer.is_bus_mute(sfx_bus))
	actions.get_node("SFX").value = 42
	assert(not AudioServer.is_bus_mute(sfx_bus))
	assert(is_equal_approx(AudioServer.get_bus_volume_linear(sfx_bus), 0.42))
	assert(music.bus != &"SFX" and music.volume_db == music_db)
	actions.get_node("Quit").pressed.emit()
	assert(confirm.visible)
	confirm.get_node("Cancel").pressed.emit()
	assert(actions.visible)
	var preview = panel.get_node("IdlePreview")
	var seen = {}
	for i in 50:
		var last = preview.last_reaction
		panel.get_node("TapPlayer").pressed.emit()
		assert(preview.last_reaction != last)
		assert(preview.burst.sparks[0].visible)
		if not seen.has(preview.last_reaction):
			seen[preview.last_reaction] = true
			await create_timer(1.0,true,false,true).timeout
			assert(preview.animation == &"idle_south" and preview.position == preview.rest)
		await process_frame
	print("Reactions ", seen)
	assert(seen.size() == 4)
	actions.get_node("Resume").pressed.emit()
	assert(not paused and not menu.visible and Engine.time_scale == 1)
	print("PASS")
	quit()
