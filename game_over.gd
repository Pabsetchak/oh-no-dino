extends CanvasLayer

# Your rank comes from the level you reached. Reaching level 11 is always at least SS;
# staying alive at level 11 earns SSS and SSSS. Change these numbers to tune it.
const LEVEL_RANKS = [[10, "S"], [9, "A"], [7, "B"], [5, "C"], [3, "D"], [1, "F"]]
const SSS_SECONDS = 30
const SSSS_SECONDS = 60
const RANK_COLOURS = {
	"F": Color(0.6, 0.6, 0.6),
	"D": Color(0.8, 0.55, 0.3),
	"C": Color(0.4, 0.85, 0.4),
	"B": Color(0.35, 0.6, 1.0),
	"A": Color(0.75, 0.45, 1.0),
	"S": Color(1.0, 0.85, 0.2),
	"SS": Color(1.0, 0.6, 0.1),
	"SSS": Color(1.0, 0.3, 0.25),
	"SSSS": Color(1.0, 1.0, 1.0),
}
var rank = "F"

func get_rank():
	if Game.level >= 11:
		var survived = Game.seconds_passed - Game.time_at_11
		if survived >= SSSS_SECONDS:
			return "SSSS"
		elif survived >= SSS_SECONDS:
			return "SSS"
		return "SS"
	for pair in LEVEL_RANKS:
		if Game.level >= pair[0]:
			return pair[1]
	return "F"

func show_results():
	# Fill in the rank and final numbers from this run, then show the screen.
	rank = get_rank()
	var rank_label = $Box/Rank
	rank_label.text = rank
	rank_label.modulate = RANK_COLOURS[rank]
	$Box/Stats.text = "Reached level %d\nScore: %d\nTime: %d s" % [Game.level, int(Game.score), int(Game.seconds_passed)]
	$Box/ParryNote.visible = Game.parry_everything
	visible = true
	# Stamp the rank in: it starts big and see-through, then snaps to size.
	await get_tree().process_frame
	rank_label.pivot_offset = rank_label.size / 2
	rank_label.scale = Vector2(3, 3)
	rank_label.modulate.a = 0.0
	var tween = create_tween().set_parallel()
	tween.tween_property(rank_label, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(rank_label, "modulate:a", 1.0, 0.2)
	await tween.finished
	Game.play_sfx(preload("res://audio/parry/parry_punch.ogg"))

func _process(delta: float) -> void:
	if visible and rank == "SSSS":
		# SSSS cycles through every colour.
		var hue = fmod(Time.get_ticks_msec() / 1000.0, 1.0)
		$Box/Rank.modulate = Color.from_hsv(hue, 0.6, 1.0, $Box/Rank.modulate.a)
	if visible and Input.is_action_just_pressed("jump"):
		get_tree().paused = false
		get_tree().reload_current_scene()
	elif visible and Input.is_action_just_pressed("ui_cancel"):
		get_tree().paused = false
		get_tree().change_scene_to_file("res://main_menu.tscn")
