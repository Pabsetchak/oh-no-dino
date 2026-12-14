extends Area2D
signal failed
signal succeeded
var done = false
@export var start_y = 576
@onready var dino = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	position.x -= (Game.speed + Game.boost) * delta

func _ready() -> void:
	position = Vector2(1350, start_y)
	var swords = get_tree().get_nodes_in_group("sword")
	if swords.size() > 1:
		queue_free()
		return
	Game.play_sfx(preload("res://audio/parry/sword_appear.ogg"), 1.0, -6.0)

func _on_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	if body.is_in_group("player") and not done:
		done = true
		if body.is_parrying():
			succeeded.emit()
			# The parry itself (sounds, freeze, shake, critical launch) lives in game.gd,
			# so parry-everything mode can use it too.
			await Game.parry(dino)
			queue_free()
		else:
			failed.emit()
 

func _on_visible_on_screen_notifier_2d_screen_exited() -> void:
	if not done:
		succeeded.emit()
	queue_free()
