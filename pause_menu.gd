extends CanvasLayer

func _ready() -> void:
	visible = false

func set_paused(on):
	get_tree().paused = on
	visible = on

func game_is_over():
	# The game-over screen pauses the game too. The pause key must not unpause a dead game.
	return get_tree().paused and not visible

func _unhandled_input(event: InputEvent) -> void:
	# P as well as Escape: in a fullscreen browser, Escape leaves fullscreen and may never reach the game.
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE, KEY_P]:
		if game_is_over():
			return
		set_paused(not visible)
		get_viewport().set_input_as_handled()

func _notification(what):
	# Pause by itself when the player clicks away from the game.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and not get_tree().paused:
		set_paused(true)

func _on_resume_pressed() -> void:
	set_paused(false)

func _on_settings_pressed() -> void:
	$Settings.open()

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://main_menu.tscn")
