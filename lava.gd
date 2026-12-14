extends Node2D
signal failed
signal succeeded
var done = false
var active = false
var heat = 0.0
var loop_sound = AudioStreamPlayer.new()
@onready var dino = get_tree().get_first_node_in_group("player")

func fade_out():
	# Hide the lava, fade its loop out, then delete it, so the sound doesn't cut off.
	visible = false
	var fade = create_tween()
	fade.tween_property(loop_sound, "volume_db", -40.0, 0.5)
	await fade.finished
	queue_free()

func _ready() -> void:
	var lavas = get_tree().get_nodes_in_group("lava")
	if lavas.size() > 1:
		queue_free()
		return
	modulate.a = 0.35


func _on_warning_timer_timeout() -> void:
	active = true
	Game.play_sfx(preload("res://audio/lava/lava_start.ogg"))
	var loop = preload("res://audio/lava/lava_loop.ogg")
	loop.loop = true
	loop_sound.stream = loop
	loop_sound.volume_db = -4.0
	loop_sound.bus = "SFX"
	add_child(loop_sound)
	loop_sound.play()
	modulate.a =1
	$HeatBar.visible = true
	$BurnTimer.start()
	
func _physics_process(delta: float) -> void:
	if not active or done:
		return
	heat = clamp(heat, 0, 2)
	$HeatBar.value = heat
	if dino.is_on_floor():
		heat += delta
	else:
		heat -= delta
	
	if heat >= 2:
		done = true
		failed.emit()
		fade_out()


func _on_burn_timer_timeout() -> void:
	if not done:
		done = true
		succeeded.emit()
		fade_out()
