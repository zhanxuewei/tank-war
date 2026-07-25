extends CharacterBody2D

@export var speed: float = 150.0
@export var bullet_scene: PackedScene
@export var shoot_cooldown: float = 0.5

var last_shoot_time: float = 0.0
var last_move_sound_time: float = 0.0
var space_pressed: bool = false
var enter_pressed: bool = false

func _ready():
	var body = ColorRect.new()
	body.color = Color(0.2, 0.8, 0.2)
	body.offset_left = -20.0
	body.offset_top = -20.0
	body.offset_right = 20.0
	body.offset_bottom = 20.0
	add_child(body)
	
	var turret = ColorRect.new()
	turret.color = Color(0.1, 0.6, 0.1)
	turret.offset_left = -5.0
	turret.offset_top = -10.0
	turret.offset_right = 30.0
	turret.offset_bottom = 10.0
	add_child(turret)
	
	var track_left = ColorRect.new()
	track_left.name = "TrackLeft"
	track_left.color = Color(0.3, 0.3, 0.3)
	track_left.offset_left = -22.0
	track_left.offset_top = -18.0
	track_left.offset_right = -16.0
	track_left.offset_bottom = 18.0
	add_child(track_left)
	
	var track_right = ColorRect.new()
	track_right.name = "TrackRight"
	track_right.color = Color(0.3, 0.3, 0.3)
	track_right.offset_left = 16.0
	track_right.offset_top = -18.0
	track_right.offset_right = 22.0
	track_right.offset_bottom = 18.0
	add_child(track_right)

func _physics_process(delta):
	var input_dir: Vector2 = Vector2.ZERO
	
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_dir = Vector2(0, -1)
		rotation = -PI / 2
		print("W/UP pressed, input_dir: ", input_dir)
	elif Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_dir = Vector2(0, 1)
		rotation = PI / 2
		print("S/DOWN pressed, input_dir: ", input_dir)
	elif Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_dir = Vector2(-1, 0)
		rotation = PI
		print("A/LEFT pressed, input_dir: ", input_dir)
	elif Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_dir = Vector2(1, 0)
		rotation = 0.0
		print("D/RIGHT pressed, input_dir: ", input_dir)
	
	if input_dir != Vector2.ZERO:
		velocity = input_dir * speed
		var current_time = Time.get_ticks_msec() / 1000.0
		if current_time - last_move_sound_time >= 0.2:
			last_move_sound_time = current_time
			var am = get_audio_manager()
			if am:
				am.play_move()
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
	
	var space_now = Input.is_key_pressed(KEY_SPACE)
	var enter_now = Input.is_key_pressed(KEY_ENTER)
	
	if (space_now and not space_pressed) or (enter_now and not enter_pressed):
		shoot()
	
	space_pressed = space_now
	enter_pressed = enter_now

func shoot():
	var current_time: float = Time.get_ticks_msec() / 1000.0
	if current_time - last_shoot_time >= shoot_cooldown:
		last_shoot_time = current_time
		var am = get_audio_manager()
		if am:
			am.play_shoot(true)
		var bullet = bullet_scene.instantiate()
		bullet.position = position + Vector2(cos(rotation), sin(rotation)) * 30
		bullet.rotation = rotation
		bullet.set("is_player_bullet", true)
		get_parent().add_child(bullet)

func get_audio_manager():
	return get_tree().root.get_node_or_null("AudioManager")
