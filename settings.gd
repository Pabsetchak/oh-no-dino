extends Control

@onready var music_slider = $Panel/Box/Sliders/MusicSlider
@onready var sfx_slider = $Panel/Box/Sliders/SfxSlider
@onready var parry_toggle = $Panel/Box/Parry

func _ready() -> void:
	visible = false
	$Warning.visible = false

func open():
	# Show the saved values without setting anything off.
	music_slider.set_value_no_signal(Game.music_volume)
	sfx_slider.set_value_no_signal(Game.sfx_volume)
	parry_toggle.set_pressed_no_signal(Game.parry_everything)
	show_values()
	$Warning.visible = false
	visible = true

func show_values():
	$Panel/Box/Sliders/MusicValue.text = str(roundi(Game.music_volume * 100)) + "%"
	$Panel/Box/Sliders/SfxValue.text = str(roundi(Game.sfx_volume * 100)) + "%"

func _on_music_slider_value_changed(value: float) -> void:
	Game.music_volume = value
	Game.apply_settings()
	show_values()

func _on_sfx_slider_value_changed(value: float) -> void:
	Game.sfx_volume = value
	Game.apply_settings()
	show_values()

func _on_sfx_slider_drag_ended(value_changed: bool) -> void:
	# Play a sound when you let go, so you can hear the new volume.
	Game.play_sfx(preload("res://audio/notes/note_good.ogg"))

func _on_parry_toggled(on: bool) -> void:
	if on:
		# Don't switch it on yet: show the warning first.
		parry_toggle.set_pressed_no_signal(false)
		$Warning.visible = true
	else:
		Game.parry_everything = false
		Game.save_settings()

func _on_warning_yes_pressed() -> void:
	Game.parry_everything = true
	Game.save_settings()
	parry_toggle.set_pressed_no_signal(true)
	$Warning.visible = false

func _on_warning_cancel_pressed() -> void:
	$Warning.visible = false

func _on_close_pressed() -> void:
	Game.save_settings()
	visible = false

func _unhandled_input(event: InputEvent) -> void:
	# Escape or P closes the warning first, then the settings.
	# Handling the key here stops the pause menu from also unpausing the game.
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ESCAPE, KEY_P]:
		if $Warning.visible:
			_on_warning_cancel_pressed()
		else:
			_on_close_pressed()
		get_viewport().set_input_as_handled()
