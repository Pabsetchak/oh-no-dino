extends Area2D
signal failed
signal succeeded
var done = false
@export var start_y = 576

func _physics_process(delta: float) -> void:
	position.x -=( Game.speed + Game.boost )* delta
	

func _ready() -> void:
	position = Vector2(1350, start_y)
	match randi_range(0,2):
		0:
			$HighSprite.visible = false
			$HighShape.disabled = true
		1:
			$LowShape.disabled = true
			$LowSprite.visible = false
		2:
			$HighSprite.visible = true
			$HighShape.disabled = false
			$LowShape.disabled = false
			$LowSprite.visible = true

func _on_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	if body.is_in_group("player") and not done:
		done = true
		failed.emit()
 

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if not done:
		succeeded.emit()
	queue_free()
