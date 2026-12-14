extends Node2D
signal failed
signal succeeded
@export var note_scene : PackedScene
var total = 5 
var spawned = 0
var judged_count = 0
var misses = 0
var max_misses = 2
var done = false

func _ready() -> void:
	var dances = get_tree().get_nodes_in_group("dance")
	if dances.size() > 1:
		queue_free()
		return
	
func _on_beat_timer_timeout() -> void:
	if spawned < total:
		var note = note_scene.instantiate()
		note.position.x = randi_range(350, 1150)
		note.position.y = randi_range(120, 450)
		note.judged.connect(_on_note_judged)
		add_child(note)
		spawned += 1
	else:
		$BeatTimer.stop()
	
func _on_note_judged(result):
	if done:
		return
	if result == "perfect":
		Game.play_sfx(preload("res://audio/notes/note_perfect.ogg"))
	elif result == "good":
		Game.play_sfx(preload("res://audio/notes/note_good.ogg"))
	else:
		Game.play_sfx(preload("res://audio/notes/note_miss.ogg"))
	judged_count += 1
	if result == "miss":
		misses += 1
	if misses >= max_misses:
		finish(false)
	elif judged_count == total:
		finish(true)
	
func finish(won):
	done = true
	if won:
		succeeded.emit()
	else:
		failed.emit()
	queue_free()
	
