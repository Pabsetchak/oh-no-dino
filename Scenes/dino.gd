extends CharacterBody2D
@onready var duck_shape: CollisionShape2D = $DuckShape
@onready var stand_shape: CollisionShape2D = $StandShape
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2d
signal died


const JUMP_VELOCITY = -850
const STEPS = [preload("res://audio/dino/step_1.ogg"), preload("res://audio/dino/step_2.ogg"), preload("res://audio/dino/step_3.ogg"), preload("res://audio/dino/step_4.ogg"), preload("res://audio/dino/step_5.ogg")]
var was_on_floor = true

func _ready() -> void:
	animated_sprite_2d.frame_changed.connect(_on_frame_changed)

func _on_frame_changed() -> void:
	# Footsteps on the two Run frames where a foot lands. Change 1 and 4 if they feel off.
	if animated_sprite_2d.animation == "Run" and is_on_floor() and animated_sprite_2d.frame in [1, 4]:
		Game.play_sfx(STEPS.pick_random(), randf_range(0.9, 1.1), -10.0)

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	if Input.is_action_just_pressed("parry") and $ParryCooldown.is_stopped():
		$ParryCooldown.start()
		$ParryTimer.start()
	#$Shield.visible = is_parrying()
	
		
	# Handle jump.
	if Input.is_action_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		Game.play_sfx(preload("res://audio/dino/jump.ogg"), randf_range(0.9, 1.1), -4.0)
		
	if Input.is_action_just_released("jump") and velocity.y <= 0:
		velocity.y = velocity.y / 2
		
	
	if Input.is_action_pressed("crouch") and is_on_floor():
		duck_shape.disabled = false
		stand_shape.disabled = true
		animated_sprite_2d.play("Duck")
	else:
		if is_parrying():
			animated_sprite_2d.play("kick")
		else:
			stand_shape.disabled = false
			duck_shape.disabled = true
			animated_sprite_2d.play("Run")
		
	move_and_slide()
	if is_on_floor() and not was_on_floor:
		Game.play_sfx(preload("res://audio/dino/land.ogg"), randf_range(0.9, 1.1), -6.0)
	was_on_floor = is_on_floor()

func hit():
	if not $HurtTimer.is_stopped():
		return
	Game.play_sfx(preload("res://audio/dino/hurt.ogg"))
	Game.hearts -= 1
	Game.hearts_changed.emit()
	if Game.hearts <= 0:
		died.emit()
	else:
		$HurtTimer.start(10)
		modulate.a = 0.4
		  
func iframes(time):
	if not $HurtTimer.is_stopped():
		return
	else:
		$HurtTimer.start(time)
		modulate.a = 0.4
		
func launch(power):
	velocity.y = -power

func _on_hurt_timer_timeout() -> void:
	modulate.a = 1
	
func is_parrying() -> bool:
	return not $ParryTimer.is_stopped()
	
