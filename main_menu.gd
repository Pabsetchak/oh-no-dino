extends Control

var music = AudioStreamPlayer.new()

func _ready() -> void:
	# Safety net: a run that ended during a hit-stop, a QTE or a pause can leave the game slowed or frozen.
	Engine.time_scale = 1
	get_tree().paused = false
	# Quitting does nothing in a browser, so hide the button there.
	if OS.has_feature("web"):
		$Center/Quit.visible = false
	# Menu music, quieter than in game. In a browser it starts after the first click or key press.
	var track = preload("res://audio/music/battle.ogg")
	track.loop = true
	music.stream = track
	music.volume_db = -16.0
	music.bus = "Music"
	add_child(music)
	music.play()

func _unhandled_input(event: InputEvent) -> void:
	# Space starts the game, but not while How to Play or Settings is open.
	if $HowTo.visible or $Settings.visible:
		return
	if event.is_action_pressed("jump"):
		_on_play_pressed()

func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://Main.tscn")

func _on_how_to_play_pressed() -> void:
	$HowTo.open()

func _on_settings_pressed() -> void:
	$Settings.open()

func _on_quit_pressed() -> void:
	get_tree().quit()
