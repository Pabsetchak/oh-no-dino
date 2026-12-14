extends Node2D
@export var style : LabelSettings
var last_level = 0
var tween

func _ready() -> void:
	for i in range(1, 12):
		var ting = Label.new()
		var dist = (i - 1) / 10.0
		var angle = lerp(-135, 135, dist)
		ting.text = str(i)
		ting.size = Vector2(40, 30)
		ting.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		ting.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ting.label_settings = style
		var hue = lerp(0.33, 0.0, dist)
		ting.modulate = Color.from_hsv(hue, 1, 1)
		
		var direction = Vector2.UP.rotated(deg_to_rad(angle))
		direction = direction * 58
		ting.position = direction - (ting.size / 2)
		$Numbers.add_child(ting)
		
		
func _process(delta: float) -> void:
	if not Game.level == last_level:
		
		last_level = Game.level
		var dist = (Game.level - 1) / 10.0
		var angle = lerp(-135, 135, dist)
		if tween:
			tween.kill()
		# Level-up sound gets higher as the dial climbs. No sound at the start of a run.
		if last_level == 11:
			Game.play_sfx(preload("res://audio/level/level_11.ogg"))
		elif last_level > 1:
			Game.play_sfx(preload("res://audio/level/level_up.ogg"), lerp(1.0, 1.6, dist))
		if last_level == 11:
			tween = create_tween()
			tween.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_ELASTIC)
			tween.tween_property($Numbers/Line2D, "rotation_degrees", angle, 0.6)
			tween.set_ease(Tween.EASE_OUT)
			tween.tween_property($Numbers, "modulate:a", 0.0, 0.4)
			tween.set_ease(Tween.EASE_OUT)
			tween.parallel()
			tween.tween_property($Eleven, "modulate:a", 1.0, 0.4)
		else:
			tween = create_tween()
			tween.set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_ELASTIC)
			tween.tween_property($Numbers/Line2D, "rotation_degrees", angle, 0.6)
