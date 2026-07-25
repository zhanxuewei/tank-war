extends CharacterBody2D

@export var speed: float = 80.0
@export var bullet_scene: PackedScene
@export var shoot_cooldown: float = 2.0
@export var enemy_type: int = 0
@export var sprite_texture: Texture2D = null

var game: Node2D = null

var last_shoot_time: float = 0.0
var health: int = 1
var max_health: int = 1
var move_timer: float = 0.0
var move_duration: float = 2.0
var target_direction: Vector2 = Vector2.ZERO
var is_flashing: bool = false
var flash_timer: float = 0.0

# Boss 专用
var boss_spawned: bool = false
var boss_phase: int = 0  # 0=正常, 1=半血狂暴, 2=残血暴走
var phase_checked: bool = false
var boss_shoot_angle: float = 0.0
var boss_visuals: Array = []

@onready var AudioManager = get_node("/root/AudioManager")

var type_config: Dictionary = {
	0: {"speed": 80.0, "health": 1, "shoot_cooldown": 2.0, "bullet_speed": 300.0, "track_chance": 0.3, "color": Color(0.8, 0.2, 0.2), "turret_color": Color(0.6, 0.1, 0.1), "name": "Basic"},
	1: {"speed": 150.0, "health": 1, "shoot_cooldown": 2.5, "bullet_speed": 350.0, "track_chance": 0.2, "color": Color(0.2, 0.8, 0.8), "turret_color": Color(0.1, 0.6, 0.6), "name": "Fast"},
	2: {"speed": 60.0, "health": 3, "shoot_cooldown": 1.5, "bullet_speed": 280.0, "track_chance": 0.4, "color": Color(0.2, 0.6, 0.2), "turret_color": Color(0.1, 0.4, 0.1), "name": "Armored"},
	3: {"speed": 50.0, "health": 4, "shoot_cooldown": 1.0, "bullet_speed": 300.0, "track_chance": 0.5, "color": Color(0.5, 0.5, 0.5), "turret_color": Color(0.3, 0.3, 0.3), "name": "Heavy"},
	4: {"speed": 70.0, "health": 1, "shoot_cooldown": 1.5, "bullet_speed": 500.0, "track_chance": 0.8, "color": Color(0.7, 0.2, 0.7), "turret_color": Color(0.5, 0.1, 0.5), "name": "Sniper"},
	5: {"speed": 35.0, "health": 15, "shoot_cooldown": 0.9, "bullet_speed": 320.0, "track_chance": 0.9, "color": Color(0.9, 0.1, 0.0), "turret_color": Color(0.7, 0.0, 0.0), "name": "BOSS"}
}

func _ready():
	game = get_tree().get_first_node_in_group("game")
	var config = type_config.get(enemy_type, type_config[0])
	
	# Boss 特殊处理：不应用关卡缩放
	if enemy_type == 5:
		speed = config["speed"]
		health = config["health"]
		max_health = health
		shoot_cooldown = config["shoot_cooldown"]
	else:
		# 关卡难度缩放
		var Global = get_node("/root/Global")
		var diff_config = Global.get_config() if Global else null
		var speed_mul = diff_config["enemy_speed_mul"] if diff_config else 1.0
		var count_mul = diff_config["enemy_count_mul"] if diff_config else 1.0
		
		speed = (config["speed"] + (game.current_level - 1) * 5.0) * speed_mul if game else config["speed"]
		health = config["health"] + int((game.current_level - 1) / 2) if game else config["health"]
		max_health = health
		shoot_cooldown = max(0.5, config["shoot_cooldown"] - (game.current_level - 1) * 0.1) if game else config["shoot_cooldown"]
	
	if sprite_texture:
		# 使用贴图
		var sprite = Sprite2D.new()
		sprite.texture = sprite_texture
		sprite.centered = true
		add_child(sprite)
	else:
		# 使用 ColorRect 绘制
		var body = ColorRect.new()
		body.color = config["color"]
		body.offset_left = -20.0
		body.offset_top = -20.0
		body.offset_right = 20.0
		body.offset_bottom = 20.0
		add_child(body)
		
		var turret = ColorRect.new()
		turret.color = config["turret_color"]
		turret.offset_left = 5.0
		turret.offset_top = -10.0
		turret.offset_right = 25.0
		turret.offset_bottom = 10.0
		add_child(turret)
		
		var cannon = ColorRect.new()
		cannon.color = Color(0.3, 0.3, 0.3)
		cannon.offset_left = 22.0
		cannon.offset_top = -3.0
		cannon.offset_right = 38.0
		cannon.offset_bottom = 3.0
		add_child(cannon)
		
		# 狙击手特殊标记
		if enemy_type == 4:
			var scope = ColorRect.new()
			scope.color = Color(1.0, 0.0, 0.0, 0.5)
			scope.offset_left = 28.0
			scope.offset_top = -1.0
			scope.offset_right = 32.0
			scope.offset_bottom = 1.0
			add_child(scope)
	
	# Boss 视觉增强
	if enemy_type == 5:
		setup_boss_visuals()

func _physics_process(delta):
	if game and game.is_frozen:
		return
	
	# Boss 特殊行为
	if enemy_type == 5:
		process_boss(delta)
		return
		
	move_timer += delta
	
	if move_timer >= move_duration:
		move_timer = 0.0
		choose_new_direction()
	
	rotation = target_direction.angle()
	velocity = target_direction * speed
	var collided = move_and_slide()
	
	# 限制在游戏边界内
	position.x = clamp(position.x, 20.0, 780.0)
	position.y = clamp(position.y, 20.0, 580.0)
	
	if collided:
		choose_new_direction()
	
	shoot()

# ========== Boss 专用方法 ==========

func setup_boss_visuals():
	# 王冠标记
	var crown = ColorRect.new()
	crown.color = Color(1.0, 0.8, 0.0)
	crown.offset_left = -12.0
	crown.offset_top = -32.0
	crown.offset_right = 12.0
	crown.offset_bottom = -24.0
	add_child(crown)
	boss_visuals.append(crown)
	
	var crown_spike_left = ColorRect.new()
	crown_spike_left.color = Color(1.0, 0.8, 0.0)
	crown_spike_left.offset_left = -16.0
	crown_spike_left.offset_top = -36.0
	crown_spike_left.offset_right = -10.0
	crown_spike_left.offset_bottom = -28.0
	add_child(crown_spike_left)
	boss_visuals.append(crown_spike_left)
	
	var crown_spike_right = ColorRect.new()
	crown_spike_right.color = Color(1.0, 0.8, 0.0)
	crown_spike_right.offset_left = 10.0
	crown_spike_right.offset_top = -36.0
	crown_spike_right.offset_right = 16.0
	crown_spike_right.offset_bottom = -28.0
	add_child(crown_spike_right)
	boss_visuals.append(crown_spike_right)
	
	# 警告光晕
	var glow = ColorRect.new()
	glow.name = "BossGlow"
	glow.color = Color(1.0, 0.0, 0.0, 0.15)
	glow.offset_left = -35.0
	glow.offset_top = -35.0
	glow.offset_right = 35.0
	glow.offset_bottom = 35.0
	add_child(glow)
	boss_visuals.append(glow)
	
	# 注册到 game
	if game and boss_spawned:
		game.register_boss(self, max_health)

func process_boss(delta):
	# 缓慢逼近玩家
	var player = get_parent().get_node_or_null("Player")
	if player:
		var dir = (player.position - position).normalized()
		var preferred = Vector2.RIGHT if abs(dir.x) > abs(dir.y) else (Vector2.UP if dir.y < 0 else Vector2.DOWN)
		if abs(dir.x) > abs(dir.y):
			preferred = Vector2.RIGHT if dir.x > 0 else Vector2.LEFT
		else:
			preferred = Vector2.UP if dir.y < 0 else Vector2.DOWN
		target_direction = preferred
		rotation = target_direction.angle()
		
		# Boss 移动：靠近到一定距离后停止
		var dist = position.distance_to(player.position)
		if dist > 200.0:
			velocity = target_direction * speed
		elif dist < 100.0:
			velocity = -target_direction * speed * 0.5
		else:
			# 横向移动
			var side_dir = Vector2.RIGHT if abs(dir.y) > abs(dir.x) else (Vector2.UP if randf() > 0.5 else Vector2.DOWN)
			velocity = side_dir * speed * 0.7
		
		move_and_slide()
		
		# 限制在游戏边界内
		position.x = clamp(position.x, 20.0, 780.0)
		position.y = clamp(position.y, 20.0, 580.0)
		
		# Boss 射击
		boss_shoot()
		
		# 阶段光效
		var glow = get_node_or_null("BossGlow")
		if glow:
			match boss_phase:
				1:
					glow.color = Color(1.0, 0.5, 0.0, 0.25)
				2:
					glow.color = Color(1.0, 0.0, 0.0, 0.4)
				_:
					glow.color = Color(1.0, 0.0, 0.0, 0.15)
		
		# Boss 呼吸脉冲
		var pulse = sin(Time.get_ticks_msec() * 0.004) * 0.05 + 1.0
		scale = Vector2(pulse, pulse) * 2.0

func boss_shoot():
	var current_time: float = Time.get_ticks_msec() / 1000.0
	var config = type_config.get(enemy_type, type_config[0])
	var cd = config["shoot_cooldown"]
	
	# 随阶段降低冷却
	match boss_phase:
		1:
			cd *= 0.6
		2:
			cd *= 0.35
	
	if current_time - last_shoot_time >= cd:
		last_shoot_time = current_time
		AudioManager.play_shoot(false)
		
		# Boss 多角度射击
		var bullet_count = 1
		match boss_phase:
			0:
				bullet_count = 3  # 三发扇形
			1:
				bullet_count = 5  # 五发扇形
			2:
				bullet_count = 7  # 七发全方位
		
		var spread = 0.5  # 扇形角度
		var start_angle = rotation - spread * (bullet_count - 1) / 2.0
		
		for i in range(bullet_count):
			var angle = start_angle + spread * i
			# 暴走阶段追加指向性射击
			if boss_phase >= 2 and i % 2 == 0:
				var player = get_parent().get_node_or_null("Player")
				if player:
					angle = (player.position - position).normalized().angle()
			
			var bullet = bullet_scene.instantiate()
			var bullet_speed = config["bullet_speed"]
			# 暴走阶段子弹加速
			if boss_phase >= 1:
				bullet_speed *= 1.3
			
			bullet.position = position + Vector2(cos(angle), sin(angle)) * 40
			bullet.rotation = angle
			bullet.is_player_bullet = false
			bullet.speed = bullet_speed
			get_parent().add_child(bullet)

# ========== 常规行为 ==========

func choose_new_direction():
	var directions: Array[Vector2] = [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]
	var config = type_config.get(enemy_type, type_config[0])
	var track_chance = config["track_chance"]
	
	# 追踪玩家
	var player = get_parent().get_node_or_null("Player")
	if player and randf() < track_chance:
		var dir = (player.position - position).normalized()
		var preferred = Vector2.RIGHT if dir.x > 0 else Vector2.LEFT
		if abs(dir.y) > abs(dir.x):
			preferred = Vector2.UP if dir.y < 0 else Vector2.DOWN
		# 检查首选方向是否可通行
		if is_direction_clear(preferred):
			target_direction = preferred
			return
	
	# 从可通行的方向中随机选择
	var clear_directions: Array[Vector2] = []
	for d in directions:
		if is_direction_clear(d):
			clear_directions.append(d)
	
	if not clear_directions.is_empty():
		target_direction = clear_directions[randi() % clear_directions.size()]
	else:
		target_direction = directions[randi() % directions.size()]

func spawn_explosion_effect():
	var colors = [Color(1.0, 0.3, 0.0), Color(1.0, 0.6, 0.0), Color(1.0, 1.0, 0.0), Color(1.0, 0.0, 0.0)]
	for i in range(16):
		var angle = PI * 2 * i / 16
		var particle = ColorRect.new()
		particle.color = colors[i % colors.size()]
		particle.size = Vector2(randf_range(3, 7), randf_range(3, 7))
		particle.position = position
		particle.z_index = 10
		get_parent().add_child(particle)
		var distance = randf_range(15, 45)
		var tween = get_tree().create_tween()
		tween.tween_property(particle, "position", position + Vector2(cos(angle), sin(angle)) * distance, 0.35)
		tween.parallel().tween_property(particle, "modulate:a", 0.0, 0.35)
		tween.parallel().tween_property(particle, "size", Vector2(1, 1), 0.35)
		tween.tween_callback(particle.queue_free)

func boss_explosion():
	# Boss 超大爆炸效果 - 多层爆炸环
	var colors = [Color(1.0, 0.0, 0.0), Color(1.0, 0.5, 0.0), Color(1.0, 1.0, 0.0), Color(1.0, 0.3, 0.0), Color(0.9, 0.1, 0.0)]
	
	# 大爆炸圆环
	for ring in range(3):
		var count = 24 + ring * 8
		var size_mul = 1.0 + ring * 0.5
		for i in range(count):
			var angle = PI * 2 * i / count + randf_range(-0.2, 0.2)
			var particle = ColorRect.new()
			particle.color = colors[ring % colors.size()]
			particle.size = Vector2(randf_range(4, 10) * size_mul, randf_range(4, 10) * size_mul)
			particle.position = position
			particle.z_index = 10
			get_parent().add_child(particle)
			var distance = randf_range(20, 80) * size_mul
			var tween = get_tree().create_tween()
			tween.tween_property(particle, "position", position + Vector2(cos(angle), sin(angle)) * distance, 0.5 + ring * 0.15)
			tween.parallel().tween_property(particle, "modulate:a", 0.0, 0.5 + ring * 0.15)
			tween.parallel().tween_property(particle, "size", Vector2(1, 1), 0.5 + ring * 0.15)
			tween.tween_callback(particle.queue_free)
			await get_tree().create_timer(0.01).timeout
	
	# 中心闪光
	var flash = ColorRect.new()
	flash.color = Color(1.0, 1.0, 1.0, 0.8)
	flash.size = Vector2(60, 60)
	flash.position = position - Vector2(30, 30)
	flash.z_index = 15
	get_parent().add_child(flash)
	var flash_tween = get_tree().create_tween()
	flash_tween.tween_property(flash, "modulate:a", 0.0, 0.3)
	flash_tween.tween_callback(flash.queue_free)
	
	# 大震动
	if game:
		game.shake_camera(12.0)

func is_direction_clear(dir: Vector2) -> bool:
	var space_state = get_world_2d().direct_space_state
	var ray_start = position
	var ray_end = position + dir * 40.0
	var query = PhysicsRayQueryParameters2D.new()
	query.from = ray_start
	query.to = ray_end
	query.collision_mask = 1
	query.exclude = [self]
	var result = space_state.intersect_ray(query)
	return result.is_empty()

func shoot():
	var current_time: float = Time.get_ticks_msec() / 1000.0
	if current_time - last_shoot_time >= shoot_cooldown:
		last_shoot_time = current_time
		var config = type_config.get(enemy_type, type_config[0])
		AudioManager.play_shoot(false)
		var bullet = bullet_scene.instantiate()
		bullet.position = position + Vector2(cos(rotation), sin(rotation)) * 30
		bullet.rotation = rotation
		bullet.is_player_bullet = false
		bullet.speed = config["bullet_speed"]
		get_parent().add_child(bullet)

func on_hit(damage: int):
	health -= damage
	AudioManager.play_hit()
	
	# Boss 阶段检测
	if enemy_type == 5:
		var hp_ratio = float(health) / float(max_health)
		var new_phase = boss_phase
		if hp_ratio <= 0.25:
			new_phase = 2
		elif hp_ratio <= 0.5:
			new_phase = 1
		
		if new_phase != boss_phase:
			boss_phase = new_phase
			# 阶段转换时闪烁
			for i in range(3):
				var flash = ColorRect.new()
				flash.color = Color(1.0, 1.0, 1.0, 0.3)
				flash.size = Vector2(80, 80)
				flash.position = position - Vector2(40, 40)
				flash.z_index = 15
				get_parent().add_child(flash)
				var tween = get_tree().create_tween()
				tween.tween_property(flash, "modulate:a", 0.0, 0.4)
				tween.tween_callback(flash.queue_free)
				await get_tree().create_timer(0.2).timeout
		
		if game:
			game.update_boss_hp(health)
	
	if health <= 0:
		# Boss 超大爆炸
		if enemy_type == 5:
			boss_explosion()
		else:
			spawn_explosion_effect()
		
		AudioManager.play_explosion()
		queue_free()
		if game:
			var is_boss = enemy_type == 5
			game.kill_enemy(is_boss)
			
			var points = 100
			if enemy_type == 1:
				points = 200
			elif enemy_type == 2:
				points = 300
			elif enemy_type == 3:
				points = 400
			elif enemy_type == 4:
				points = 500
			elif enemy_type == 5:
				points = 2000
			
			game.add_score(points)
			game.show_floating_score(position, points)
			if not is_boss:
				game.spawn_power_up(position)
