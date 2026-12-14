extends Node
var level = 1
var speed = 500
var hearts = 3
var score = 0
var seconds_passed = 0
var boost = 0
var shake = 0
var time_at_11 = 0.0 # when this run reached level 11, for the SSS and SSSS ranks
signal hearts_changed

# Settings, saved between plays.
const SETTINGS_PATH = "user://settings.cfg"
var parry_everything = false
var music_volume = 1.0
var sfx_volume = 1.0

func _ready():
	# Every bit of text without its own font uses the Minecraft font.
	ThemeDB.get_default_theme().default_font = preload("res://fonts/Minecraft.ttf")
	ThemeDB.get_default_theme().default_font_size = 16
	# Two volume channels, so music and sound effects get their own sliders.
	for bus_name in ["Music", "SFX"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus_name)
	load_settings()

func set_bus_volume(bus_name, value):
	var bus = AudioServer.get_bus_index(bus_name)
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	AudioServer.set_bus_mute(bus, value <= 0.0)

func apply_settings():
	set_bus_volume("Music", music_volume)
	set_bus_volume("SFX", sfx_volume)

func save_settings():
	var config = ConfigFile.new()
	config.set_value("audio", "music", music_volume)
	config.set_value("audio", "sfx", sfx_volume)
	config.set_value("game", "parry_everything", parry_everything)
	config.save(SETTINGS_PATH)

func load_settings():
	var config = ConfigFile.new()
	if config.load(SETTINGS_PATH) == OK:
		music_volume = config.get_value("audio", "music", 1.0)
		sfx_volume = config.get_value("audio", "sfx", 1.0)
		parry_everything = config.get_value("game", "parry_everything", false)
	apply_settings()

func reset():
	shake = 0
	level = 1
	speed = 500
	hearts  = 3
	score = 0
	seconds_passed = 0
	time_at_11 = 0.0
	if kick_tween:
		kick_tween.kill()
	boost = 0
	Engine.time_scale = 1

func hit_stop(seconds):
	Engine.time_scale = 0.05
	await get_tree().create_timer(seconds, true, false, true).timeout
	var qtes = get_tree().get_nodes_in_group("qte")
	if qtes.size() > 0:
		Engine.time_scale = 0.3
	else:
		Engine.time_scale = 1
		
var kick_tween

func speed_kick(amount):
	# Jump the speed up by amount, then ease it back to 0 over 1 second.
	if kick_tween:
		kick_tween.kill()
	boost = amount
	kick_tween = create_tween()
	kick_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	kick_tween.tween_property(self, "boost", 0, 1.0)
	
func add_shake(amount):
	shake = max(shake, amount)
	
func play_sfx(sound, pitch = 1.0, volume = 0.0):
	var player = AudioStreamPlayer.new()
	player.stream = sound
	player.pitch_scale = pitch
	player.volume_db = volume
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	player.bus = "SFX"
	add_child(player)
	player.play()
	player.finished.connect(player.queue_free)

func parry(dino):
	# A successful parry: clang, a short freeze and shake.
	# Critical parries (1 in 4, or 1 in 2 in parry-everything mode) also launch the dino and speed the world up.
	play_sfx(preload("res://audio/parry/parry_clang.ogg"))
	play_sfx(preload("res://audio/parry/parry_punch.ogg"))
	var crit_chance = 0.5 if parry_everything else 0.25
	if randf() < crit_chance:
		play_sfx(preload("res://audio/parry/parry_ring.ogg"), 1.0, -6.0)
		await hit_stop(0.12)
		add_shake(12)
		speed_kick(500)
		dino.launch(1000)
	else:
		await hit_stop(0.08)
	add_shake(5)
