extends StaticBody2D

@onready var AudioManager = get_node("/root/AudioManager")

enum WallType { BRICK, STONE, STEEL, FORTIFIED }

@export var wall_type: int = WallType.BRICK
@export var health: int = 1
@export var destructible: bool = true
@export var brick_texture: Texture2D = null
@export var stone_texture: Texture2D = null
@export var steel_texture: Texture2D = null
var max_health: int = 1

var wall_colors: Dictionary = {
	WallType.BRICK: Color(0.6, 0.3, 0.1),
	WallType.STONE: Color(0.5, 0.5, 0.5),
	WallType.STEEL: Color(0.7, 0.7, 0.8),
	WallType.FORTIFIED: Color(0.9, 0.9, 0.5)
}

var wall_textures: Dictionary = {}
var body_node: Node = null
var damage_overlay: ColorRect = null

func _ready():
	max_health = health
	wall_textures = {
		WallType.BRICK: brick_texture,
		WallType.STONE: stone_texture,
		WallType.STEEL: steel_texture,
	}
	
	var tex = wall_textures.get(wall_type)
	if tex:
		var sprite = Sprite2D.new()
		sprite.texture = tex
		sprite.centered = true
		add_child(sprite)
		body_node = sprite
	else:
		body_node = ColorRect.new()
		(body_node as ColorRect).color = wall_colors.get(wall_type, Color(0.5, 0.5, 0.5))
		(body_node as ColorRect).offset_left = -15.0
		(body_node as ColorRect).offset_top = -15.0
		(body_node as ColorRect).offset_right = 15.0
		(body_node as ColorRect).offset_bottom = 15.0
		add_child(body_node)
		
		# 砖墙添加砖纹效果
		if wall_type == WallType.BRICK:
			var line1 = ColorRect.new()
			line1.color = Color(0.4, 0.2, 0.05)
			line1.offset_left = -15.0
			line1.offset_top = -2.0
			line1.offset_right = 15.0
			line1.offset_bottom = 2.0
			add_child(line1)
			
			var line2 = ColorRect.new()
			line2.color = Color(0.4, 0.2, 0.05)
			line2.offset_left = -2.0
			line2.offset_top = -15.0
			line2.offset_right = 2.0
			line2.offset_bottom = 15.0
			add_child(line2)
	
	# 钢墙添加高光
	if wall_type == WallType.STEEL or wall_type == WallType.FORTIFIED:
		var highlight = ColorRect.new()
		highlight.color = Color(1.0, 1.0, 1.0, 0.2)
		highlight.offset_left = -12.0
		highlight.offset_top = -12.0
		highlight.offset_right = -2.0
		highlight.offset_bottom = -2.0
		add_child(highlight)
	
	# 耐久度指示器
	damage_overlay = ColorRect.new()
	damage_overlay.color = Color(0.0, 0.0, 0.0, 0.0)
	damage_overlay.offset_left = -15.0
	damage_overlay.offset_top = -15.0
	damage_overlay.offset_right = 15.0
	damage_overlay.offset_bottom = 15.0
	add_child(damage_overlay)

func on_bullet_hit():
	take_damage(1)

func on_hit(damage: int):
	take_damage(damage)

func take_damage(dmg: int):
	if not destructible:
		return
	if wall_type == WallType.FORTIFIED:
		return
	if wall_type == WallType.STEEL and dmg < 2:
		AudioManager.play_hit()
		return
	
	health -= dmg
	AudioManager.play_hit()
	
	# 根据剩余血量更新视觉
	var ratio = float(health) / float(max_health)
	if ratio <= 0.5:
		damage_overlay.color = Color(0.3, 0.1, 0.1, 0.4)
	elif ratio <= 0.75:
		damage_overlay.color = Color(0.2, 0.1, 0.0, 0.2)
	
	if health <= 0:
		# 产生碎片效果
		spawn_debris()
		queue_free()

func spawn_debris():
	var debris_count = 8
	for i in range(debris_count):
		var debris = ColorRect.new()
		debris.color = wall_colors.get(wall_type, Color(0.5, 0.5, 0.5))
		debris.size = Vector2(randf_range(3, 7), randf_range(3, 7))
		debris.position = position + Vector2(randf_range(-8, 8), randf_range(-8, 8))
		debris.z_index = 5
		get_parent().add_child(debris)
		
		var angle = PI * 2 * i / debris_count
		var tween = get_tree().create_tween()
		var target_pos = debris.position + Vector2(cos(angle), sin(angle)) * randf_range(15, 35)
		tween.tween_property(debris, "position", target_pos, 0.3)
		tween.parallel().tween_property(debris, "modulate:a", 0.0, 0.3)
		tween.parallel().tween_property(debris, "size", Vector2(1, 1), 0.3)
		tween.tween_callback(debris.queue_free)
