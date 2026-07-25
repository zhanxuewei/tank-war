extends Area2D

@export var power_up_type: int = 0
@export var sprite_texture: Texture2D = null

var game: Node2D = null

@onready var AudioManager = get_node("/root/AudioManager")

var pulse_timer: float = 0.0
var pulse_speed: float = 2.0
var original_scale: Vector2 = Vector2(1, 1)
var lifetime: float = 15.0
var visual_nodes: Array = []
var sprite_node: Sprite2D = null

var color_map: Dictionary = {
	0: Color(1.0, 1.0, 0.0),
	1: Color(0.0, 1.0, 1.0),
	2: Color(1.0, 0.0, 0.0),
	3: Color(0.5, 0.5, 1.0),
	4: Color(0.0, 1.0, 0.0),
	5: Color(0.8, 0.6, 0.4)
}

var symbol_map: Dictionary = {
	0: "★",
	1: "●",
	2: "✱",
	3: "◎",
	4: "♥",
	5: "◆"
}

func _ready():
	game = get_tree().get_first_node_in_group("game")
	original_scale = scale
	
	if sprite_texture:
		sprite_node = Sprite2D.new()
		sprite_node.texture = sprite_texture
		sprite_node.centered = true
		add_child(sprite_node)
		visual_nodes.append(sprite_node)
	else:
		var body = ColorRect.new()
		body.color = color_map.get(power_up_type, Color(1.0, 1.0, 1.0))
		body.offset_left = -15.0
		body.offset_top = -15.0
		body.offset_right = 15.0
		body.offset_bottom = 15.0
		add_child(body)
		visual_nodes.append(body)
		
		var symbol = ColorRect.new()
		symbol.color = Color(0, 0, 0)
		symbol.offset_left = -5.0
		symbol.offset_top = -5.0
		symbol.offset_right = 5.0
		symbol.offset_bottom = 5.0
		add_child(symbol)
		visual_nodes.append(symbol)

func _physics_process(delta):
	pulse_timer += delta
	lifetime -= delta
	
	# 最后 3 秒闪烁
	if lifetime < 3.0:
		var blink = sin(pulse_timer * 12.0) > 0
		for node in visual_nodes:
			node.visible = blink
	
	var pulse = sin(pulse_timer * pulse_speed) * 0.2 + 0.8
	scale = original_scale * pulse
	
	if lifetime <= 0:
		queue_free()

func _on_body_entered(body):
	if body.name == "Player":
		AudioManager.play_power_up()
		apply_power_up()
		queue_free()

func apply_power_up():
	if not game:
		return
	match power_up_type:
		0:
			game.add_star()
		1:
			game.activate_shield()
		2:
			destroy_all_enemies()
		3:
			game.freeze_enemies()
		4:
			game.gain_life()
		5:
			game.fortify_base()

func destroy_all_enemies():
	for child in get_parent().get_children():
		if child.name == "Enemy":
			child.queue_free()
			if game:
				game.kill_enemy()
				game.add_score(100)


