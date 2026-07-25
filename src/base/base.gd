extends StaticBody2D

var game: Node2D = null

var health: int = 1
var fortified: bool = false

@export var sprite_texture: Texture2D = null

signal destroyed()

func _ready():
	game = get_tree().get_first_node_in_group("game")
	
	if sprite_texture:
		var sprite = Sprite2D.new()
		sprite.texture = sprite_texture
		sprite.centered = true
		add_child(sprite)
	else:
		var body = ColorRect.new()
		body.color = Color(1.0, 0.5, 0.0)
		body.offset_left = -25.0
		body.offset_top = -25.0
		body.offset_right = 25.0
		body.offset_bottom = 25.0
		add_child(body)
		
		var flag = ColorRect.new()
		flag.color = Color(1.0, 0.0, 0.0)
		flag.offset_left = -10.0
		flag.offset_top = -40.0
		flag.offset_right = 10.0
		flag.offset_bottom = -20.0
		add_child(flag)

func on_hit(damage: int):
	if fortified:
		return
	health -= damage
	if health <= 0:
		queue_free()
		if game:
			game.destroy_base()
		emit_signal("destroyed")

func fortify():
	for child in get_children():
		if child is ColorRect:
			child.color = Color(0.8, 0.8, 0.8)
	fortified = true
