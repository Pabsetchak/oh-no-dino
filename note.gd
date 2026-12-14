extends Area2D
signal judged(result)
var t = 0.0
@export var approach_time = 1.0
var done = false
var radius = 40

func judge(result):
	if done:
		return
	done = true
	judged.emit(result)
	queue_free()

func _draw() -> void:
	var fraction = min(t / approach_time, 1.0)
	var ring_radius = lerp( 120, 40, fraction)
	draw_circle(Vector2.ZERO, 40, Color.GREEN)
	draw_arc(Vector2.ZERO, ring_radius, 0, TAU, 70, Color.RED, 4 )

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not done:
		var off = abs(t - approach_time)
		if off <= 0.1:
			judge("perfect")
		elif off <= 0.25:
			judge("good")
		else:
			judge("miss")
func _process(delta: float) -> void:
	t += delta
	queue_redraw()
	if t > approach_time + 0.25 and not done:
		judge("miss")
