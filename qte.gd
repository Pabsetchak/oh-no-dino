extends CanvasLayer
signal failed
signal succeeded
var done = false
var pool = [KEY_G, KEY_B, KEY_V]
var keys = []
var time_left = 6.0
var started = false
@onready var dino = get_tree().get_first_node_in_group("player")

func show_letters():
	var text = ""
	for i in keys:
		text += OS.get_keycode_string(i) + " "
	$Box/Label.text = text

func finish(won):
	done = true
	if won:
		Game.play_sfx(preload("res://audio/customer/order_done.ogg"))
		succeeded.emit()
		dino.iframes(2)
		dino.modulate.a = 0.4
	else:
		Game.play_sfx(preload("res://audio/notes/note_miss.ogg"))
		failed.emit()
	queue_free()
	
func _ready() -> void:
	var Qtes = get_tree().get_nodes_in_group("qte")
	if Qtes.size() > 1:
		queue_free()
		return
		
	for i in range(3):
		keys.append(pool.pick_random())
		
	show_letters()
	Engine.time_scale = 0.3
	started = true
	
func _process(delta: float) -> void:
	if done:
		return
	time_left -= delta / Engine.time_scale
	$Box/TimeBar.value = time_left
	
	if time_left <= 0:
		finish(false)
		
func _unhandled_input(event: InputEvent) -> void:
	if done:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in keys:
		if event.keycode == keys[0]:
			# Each correct key plays a little higher than the last.
			Game.play_sfx(preload("res://audio/notes/note_perfect.ogg"), 1.0 + (3 - keys.size()) * 0.15)
			keys.pop_front()
			show_letters()
			if keys == []:
				finish(true)
		else:
			return
func _exit_tree() -> void:
	if started:
		Engine.time_scale = 1
