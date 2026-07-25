extends CharacterBody2D

@export var speed: float = 150.0

func _ready():
	print("Player ready!")
	var body = ColorRect.new()
	body.color = Color(0.2, 0.8, 0.2)
	body.offset_left = -20.0
	body.offset_top = -20.0
	body.offset_right = 20.0
	body.offset_bottom = 20.0
	add_child(body)

func _physics_process(delta):
	var input_dir: Vector2 = Vector2.ZERO
	
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_dir.y -= 1
		print("Up pressed")
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_dir.y += 1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_dir.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_dir.x += 1
	
	input_dir = input_dir.normalized()
	
	if input_dir.length() > 0:
		rotation = input_dir.angle()
		velocity = input_dir * speed
		print("Moving: ", input_dir)
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
