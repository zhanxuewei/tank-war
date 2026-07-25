extends Area2D

@export var speed: float = 400.0
@export var damage: int = 1
@export var sprite_texture: Texture2D = null

var is_player_bullet: bool = false
var can_destroy_steel: bool = false

func _ready():
	if sprite_texture:
		var sprite = Sprite2D.new()
		sprite.texture = sprite_texture
		sprite.centered = true
		add_child(sprite)
	else:
		var body = ColorRect.new()
		if is_player_bullet:
			body.color = Color(1.0, 1.0, 0.2)
		else:
			body.color = Color(1.0, 0.4, 0.0)
		body.offset_left = -4.0
		body.offset_top = -4.0
		body.offset_right = 4.0
		body.offset_bottom = 4.0
		add_child(body)
		
		var glow = ColorRect.new()
		glow.color = Color(1.0, 1.0, 0.0, 0.3)
		glow.offset_left = -7.0
		glow.offset_top = -7.0
		glow.offset_right = 7.0
		glow.offset_bottom = 7.0
		add_child(glow)

func _physics_process(delta):
	var direction: Vector2 = Vector2(cos(rotation), sin(rotation))
	position += direction * speed * delta
	
	# 尾迹效果
	spawn_trail()
	
	# 边界检测 - 子弹不能出屏幕
	var margin = 20
	if position.x < -margin or position.x > 820 + margin or position.y < -margin or position.y > 620 + margin:
		queue_free()

func spawn_trail():
	var trail = ColorRect.new()
	trail.color = Color(1.0, 1.0, 0.0, 0.3) if is_player_bullet else Color(1.0, 0.5, 0.0, 0.3)
	trail.size = Vector2(4, 4)
	trail.position = position - Vector2(cos(rotation), sin(rotation)) * 8
	trail.z_index = -1
	get_parent().add_child(trail)
	
	var tween = get_tree().create_tween()
	tween.tween_property(trail, "modulate:a", 0.0, 0.15)
	tween.tween_callback(trail.queue_free)

func _on_body_entered(body):
	# 玩家子弹不击中自己
	if is_player_bullet and body.name == "Player":
		return
	
	# 边界处理
	if body.name == "Boundary":
		spawn_impact_effect()
		queue_free()
		return
	
	# 调用目标的 on_hit 方法（支持障碍物、敌人、基地等）
	if body.has_method("on_hit"):
		body.on_hit(damage)
		spawn_impact_effect()
	
	# 子弹销毁
	queue_free()

func _on_area_entered(area):
	# 子弹与子弹相互抵消
	if area.get("is_player_bullet") != null:
		spawn_impact_effect()
		queue_free()
		return
	
	# 处理 PowerUp 等特殊区域
	if area.has_method("on_bullet_hit"):
		area.on_bullet_hit()
		spawn_impact_effect()
		queue_free()

func spawn_impact_effect():
	# 命中闪光
	var flash = ColorRect.new()
	flash.color = Color(1.0, 1.0, 0.8, 0.6)
	flash.size = Vector2(12, 12)
	flash.position = position - Vector2(6, 6)
	flash.z_index = 10
	get_parent().add_child(flash)
	var flash_tween = get_tree().create_tween()
	flash_tween.tween_property(flash, "modulate:a", 0.0, 0.1)
	flash_tween.tween_callback(flash.queue_free)
	
	# 火花粒子
	var count = 8
	for i in range(count):
		var angle = PI * 2 * i / count + randf_range(-0.3, 0.3)
		var spark = ColorRect.new()
		spark.color = Color(1.0, 0.9, 0.3) if is_player_bullet else Color(1.0, 0.5, 0.0)
		spark.size = Vector2(randf_range(2, 5), randf_range(2, 5))
		spark.position = position
		spark.z_index = 10
		get_parent().add_child(spark)
		
		var tween = get_tree().create_tween()
		tween.tween_property(spark, "position", position + Vector2(cos(angle), sin(angle)) * randf_range(10, 25), 0.25)
		tween.parallel().tween_property(spark, "modulate:a", 0.0, 0.25)
		tween.parallel().tween_property(spark, "size", Vector2(1, 1), 0.25)
		tween.tween_callback(spark.queue_free)
	
	# 触发屏幕震动
	var game = get_parent()
	if game and game.has_method("shake_camera"):
		game.shake_camera(2.0)
