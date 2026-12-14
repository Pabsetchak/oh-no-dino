extends Area2D
signal succeeded
signal failed
var done = false
@export var fall_velocity = Vector2(-120, 300)
var time
var fall_distance
var fall_sound = AudioStreamPlayer.new()
const BREAKS = [preload("res://audio/meteor/meteor_break_1.ogg")]

func _ready() -> void:
	fall_sound.stream = preload("res://audio/meteor/meteor_fall.ogg")
	fall_sound.volume_db = -8.0
	fall_sound.bus = "SFX"
	add_child(fall_sound)
	fall_sound.play()
	position.x = randi_range(500, 1250)
	position.y = -50
	time = (560 - position.y) / fall_velocity.y
	fall_distance = fall_velocity * time
	
	$Marker.global_position = Vector2((position.x + fall_distance.x), 600)
	
func _physics_process(delta: float) -> void:
	if done:
		return
	position += fall_velocity * delta
	var closeness = (position.y + 50) / 610
	
	$Marker.modulate.a = lerp(0.3 , 1.0,  closeness)
	
	
	if position.y >= 560 and not done:
		done = true
		fall_sound.stop()
		Game.play_sfx(preload("res://audio/meteor/meteor_land.ogg"))
		failed.emit()
		$CollisionShape2D.disabled = true
		$AnimatedSprite2D.play("blow_up")
		$Marker.visible = false
		await $AnimatedSprite2D.animation_finished
		queue_free()



func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not done:
		done = true
		fall_sound.stop()
		Game.play_sfx(BREAKS.pick_random(), randf_range(0.9, 1.1))
		succeeded.emit()
		Game.add_shake(5)
		$CollisionShape2D.disabled = true
		$AnimatedSprite2D.play("blow_up")
		$Marker.visible = false
		await $AnimatedSprite2D.animation_finished
		queue_free()
