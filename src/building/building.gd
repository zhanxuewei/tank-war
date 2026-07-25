extends StaticBody2D

enum BuildingType { TURRET, REPAIR, BARRICADE }

@export var building_type: int = BuildingType.TURRET
@export var health: int = 3
@export var sprite_texture: Texture2D = null

var game: Node2D = null
var max_health: int = 3
var shoot_timer: float = 0.0
var shoot_interval: float = 1.5

var building_config: Dictionary = {
	BuildingType.TURRET: {"name": "炮塔", "color": Color(0.3, 0.5, 0.8), "turret_color": Color(0.2, 0.4, 0.7), "size": 18, "health": 3},
	BuildingType.REPAIR: {"name": "修复站", "color": Color(0.2, 0.8, 0.4), "turret_color": Color(0.1, 0.6, 0.3), "size": 18, "health": 2},
	BuildingType.BARRICADE: {"name": "路障", "color": Color(0.6, 0.4, 0.2), "turret_color": Color(0.5, 0.3, 0.1), "size": 15, "health": 5}
}

var body_node: Node = null
var turret_node: Node = null
var sprite_node: Sprite2D = null

func _ready():
	game = get_tree().get_first_node_in_group("game")
	var config = building_config.get(building_type, building_config[BuildingType.TURRET])
	health = config["health"]
	max_health = health
	
	# 碰撞体
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	var s = config["size"]
	shape.extents = Vector2(s, s)
	collision.shape = shape
	add_child(collision)
	
	if sprite_texture:
		sprite_node = Sprite2D.new()
		sprite_node.texture = sprite_texture
		sprite_node.centered = true
		add_child(sprite_node)
	else:
		# 主体
		body_node = ColorRect.new()
		(body_node as ColorRect).color = config["color"]
		(body_node as ColorRect).offset_left = -s
		(body_node as ColorRect).offset_top = -s
		(body_node as ColorRect).offset_right = s
		(body_node as ColorRect).offset_bottom = s
		add_child(body_node)
		
		# 炮塔/顶部标记
		turret_node = ColorRect.new()
		(turret_node as ColorRect).color = config["turret_color"]
		(turret_node as ColorRect).offset_left = -s * 0.4
		(turret_node as ColorRect).offset_top = -s * 0.4
		(turret_node as ColorRect).offset_right = s * 0.4
		(turret_node as ColorRect).offset_bottom = s * 0.4
		add_child(turret_node)
		
		# 类型标记
		var marker = ColorRect.new()
		match building_type:
			BuildingType.TURRET:
				marker.color = Color(1.0, 0.8, 0.2)  # 黄色炮口
				marker.offset_left = s * 0.5
				marker.offset_top = -2
				marker.offset_right = s * 0.5 + 8
				marker.offset_bottom = 2
			BuildingType.REPAIR:
				marker.color = Color(1.0, 1.0, 1.0)  # 白色十字
				marker.offset_left = -2
				marker.offset_top = -s * 0.5
				marker.offset_right = 2
				marker.offset_bottom = -s * 0.5 - 6
			BuildingType.BARRICADE:
				marker.color = Color(0.3, 0.3, 0.3)  # 灰色条纹
				marker.offset_left = -s
				marker.offset_top = -2
				marker.offset_right = s
				marker.offset_bottom = 2
		add_child(marker)

func _physics_process(delta):
	if not game or game.is_paused or game.is_frozen:
		return
	
	match building_type:
		BuildingType.TURRET:
			update_turret(delta)
		BuildingType.REPAIR:
			update_repair(delta)

func update_turret(delta):
	shoot_timer += delta
	if shoot_timer >= shoot_interval:
		# 找最近的敌人
		var target = find_nearest_enemy()
		if target:
			shoot_timer = 0.0
			var bullet = preload("res://src/bullet/bullet.tscn").instantiate()
			bullet.position = position + Vector2(cos(rotation), sin(rotation)) * 25
			var dir = (target.position - position).normalized()
			bullet.rotation = dir.angle()
			bullet.is_player_bullet = true
			bullet.damage = 1
			bullet.speed = 300.0
			get_parent().add_child(bullet)
			# 炮塔转向
			rotation = dir.angle()
			if turret_node:
				turret_node.rotation = dir.angle()

func update_repair(delta):
	# 检测玩家是否在附近
	if not game or not game.player:
		return
	var dist = position.distance_to(game.player.position)
	if dist < 60.0:
		if game.player.health < game.player.max_health:
			game.player.health = min(game.player.max_health, game.player.health + 10 * delta)
			game.player.emit_signal("health_changed", game.player.health)

func find_nearest_enemy() -> Node2D:
	var nearest: Node2D = null
	var min_dist: float = 300.0  # 射程
	for child in get_parent().get_children():
		if child.name == "Enemy" and is_instance_valid(child):
			var d = position.distance_to(child.position)
			if d < min_dist:
				min_dist = d
				nearest = child
	return nearest

func on_hit(damage: int):
	health -= damage
	if health <= 0:
		# 销毁特效
		var debris = ColorRect.new()
		debris.color = building_config.get(building_type, building_config[BuildingType.TURRET])["color"]
		debris.size = Vector2(8, 8)
		debris.position = position
		debris.z_index = 10
		get_parent().add_child(debris)
		var tween = get_tree().create_tween()
		tween.tween_property(debris, "modulate:a", 0.0, 0.3)
		tween.tween_callback(debris.queue_free)
		
		queue_free()
