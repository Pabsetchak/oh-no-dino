extends Node2D
@export var event_scenes : Array[PackedScene]
@export var chaos_scenes : Array[PackedScene]
@onready var dino = get_tree().get_first_node_in_group("player")
var hurt_timer

func _ready() -> void:
	Game.reset()
	hurt_timer = dino.get_child(4)
	for i in $HUD/Stats/Hearts.get_children():
		var heart = i.get_child(0)
		heart.play("full")
	Game.hearts_changed.connect(_on_hearts_changed)
	add_child(preload("res://pause_menu.tscn").instantiate())
	play_music(preload("res://audio/music/battle.ogg"), 0.0)

var music = AudioStreamPlayer.new()

func play_music(track, from):
	# Plays a track on loop. At level 11 the dirty version takes over from the same spot.
	track.loop = true
	music.stream = track
	music.volume_db = -10.0
	music.bus = "Music"
	if not music.is_inside_tree():
		add_child(music)
	music.play(from)
	
func spawn_event(list, unlocked, container):
	var event_thing = list[randi_range(0, unlocked - 1)]
	var event = event_thing.instantiate()
	event.failed.connect(_on_event_failed.bind(event))
	event.succeeded.connect(_on_event_succeeded)
	
	container.add_child(event)

func _on_timer_timeout() -> void:
	var unlocked = min(Game.level, event_scenes.size())
	var max_events = 1 + Game.level / 2
	if $Events.get_child_count() < max_events:
		spawn_event(event_scenes,unlocked, $Events)
	$SpawnTimer.start(randf_range(1.0, 2.5) * (1.0 - (Game.level - 1) * 0.05))

func _process(delta: float) -> void:
	$Parallax2D.autoscroll.x = -(Game.speed + Game.boost)
	Game.seconds_passed += delta / Engine.time_scale
	Game.score += Game.level * delta
	$HUD/Stats/TimeLabel.text = "Time: " + str(int(Game.seconds_passed))
	$HUD/Stats/ScoreLabel.text = "Score: "+ str(int(Game.score))
	
	if Game.shake > 0:
		$Camera2D.offset = Vector2(randf_range(-Game.shake, Game.shake), randf_range(-Game.shake, Game.shake))
		Game.shake = move_toward(Game.shake, 0, 40 * delta)
	else:
		$Camera2D.offset = Vector2.ZERO
	

func _on_dino_died() -> void:
	$GameOver.show_results()
	get_tree().paused = true


func _on_event_failed(event):
	# Parry-everything mode: parrying at the moment something would hurt you blocks it.
	if Game.parry_everything and dino.is_parrying():
		_on_event_succeeded()
		if is_instance_valid(event) and event.get_parent() == $Events:
			knock_away(event)
		Game.parry(dino)
		return
	$Dino.hit()
	if not hurt_timer.is_stopped():
		Game.add_shake(12)
	
func knock_away(thing):
	# Send a parried cactus or dirt clod spinning off the screen.
	thing.set_physics_process(false)
	var tween = thing.create_tween()
	tween.tween_property(thing, "position", thing.position + Vector2(700, -600), 0.5)
	tween.parallel().tween_property(thing, "rotation", 8.0, 0.5)
	tween.tween_callback(thing.queue_free)

func _on_event_succeeded():

	Game.score += 10 * Game.level
	#print(Game.score)
func _on_hearts_changed():
	var heart = $HUD/Stats/Hearts.get_child(Game.hearts).get_child(0)
	heart.play("drain")
	await heart.animation_finished
	heart.play("empty")
	
func _on_level_timer_timeout() -> void:
	if Game.level < 11:
		Game.level += 1
		Game.speed += 40
		if Game.level == 11:
			Game.time_at_11 = Game.seconds_passed
			play_music(preload("res://audio/music/battle_dirty.ogg"), music.get_playback_position())
	#print(Game.level)


func _on_chaos_timer_timeout() -> void:
	var unlocked = min(Game.level - 3, chaos_scenes.size())
	var max_chaos = (Game.level - 2) / 2
	if unlocked > 0 and $Chaos.get_child_count() < max_chaos:
		spawn_event(chaos_scenes, unlocked, $Chaos)
		#print($Chaos.get_children())
	$ChaosTimer.start(randf_range(2.0, 4.0)* (1.0 - (Game.level - 1) * 0.05))
