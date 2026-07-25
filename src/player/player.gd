extends CharacterBody2D

@export var speed: float = 150.0
@export var bullet_scene: PackedScene
@export var shoot_cooldown: float = 0.5
@export var sprite_texture: Texture2D = null

var game: Node2D = null

var last_shoot_time: float = 0.0
var last_move_sound_time: float = 0.0
var health: int = 3
var max_health: int = 3

var invincible: bool = false
var invincible_timer: float = 0.0
var invincible_duration: float = 2.0

signal health_changed(new_health: int)

@onready var AudioManager = get_node("/root/AudioManager")
var shield_node: ColorRect = null
var star_nodes: Array = []
var visual_nodes: Array = []
var sprite_node: Sprite2D = null

var body_node: ColorRect = null
var turret_node: ColorRect = null
var cannon_node: ColorRect = null

var body_colors = [
	Color(0.2, 0.8, 0.2),   # 0星：绿色
	Color(0.2, 0.7, 0.9),   # 1星：蓝绿色
	Color(0.2, 0.5, 1.0),   # 2星：蓝色
	Color(1.0, 0.7, 0.2)    # 3星：金色
]

var turret_colors = [
	Color(0.1, 0.6, 0.1),
	Color(0.1, 0.5, 0.7),
	Color(0.1, 0.3, 0.8),
	Color(0.8, 0.5, 0.1)
]

func _ready():
	game = get_tree().get_first_node_in_group("game")
	
	# 从 game 获取升级后的属性
	if game:
		max_health = game.get_player_max_hp()
		health = max_health
		speed = 150.0 + game.get_player_speed_bonus()
		shoot_cooldown = game.get_player_firerate()
	
	if sprite_texture:
		# 使用贴图
		sprite_node = Sprite2D.new()
		sprite_node.texture = sprite_texture
		sprite_node.centered = true
		add_child(sprite_node)
		visual_nodes.append(sprite_node)
	else:
		# 使用 ColorRect 绘制
		body_node = ColorRect.new()
		body_node.color = body_colors[0]
		body_node.offset_left = -20.0
		body_node.offset_top = -20.0
		body_node.offset_right = 20.0
		body_node.offset_bottom = 20.0
		add_child(body_node)
		visual_nodes.append(body_node)
		
		# 车身装饰线
		var body_detail = ColorRect.new()
		body_detail.color = Color(0.0, 0.3, 0.0, 0.3)
		body_detail.offset_left = -18.0
		body_detail.offset_top = -18.0
		body_detail.offset_right = 18.0
		body_detail.offset_bottom = -10.0
		add_child(body_detail)
		
		# 履带
		for side in [-1, 1]:
			var track = ColorRect.new()
			track.color = Color(0.2, 0.2, 0.2)
			track.offset_left = side * 22.0
			track.offset_top = -18.0
			track.offset_right = side * 16.0
			track.offset_bottom = 18.0
			add_child(track)
		
		turret_node = ColorRect.new()
		turret_node.color = turret_colors[0]
		turret_node.offset_left = 5.0
		turret_node.offset_top = -10.0
		turret_node.offset_right = 25.0
		turret_node.offset_bottom = 10.0
		add_child(turret_node)
		visual_nodes.append(turret_node)
		
		cannon_node = ColorRect.new()
		cannon_node.color = Color(0.3, 0.3, 0.3)
		cannon_node.offset_left = 22.0
		cannon_node.offset_top = -3.0
		cannon_node.offset_right = 38.0
		cannon_node.offset_bottom = 3.0
		add_child(cannon_node)
		visual_nodes.append(cannon_node)
		
		# 0星炮口
		var muzzle = ColorRect.new()
		muzzle.name = "Muzzle0"
		muzzle.color = Color(0.5, 0.5, 0.5)
		muzzle.offset_left = 36.0
		muzzle.offset_top = -5.0
		muzzle.offset_right = 42.0
		muzzle.offset_bottom = 5.0
		add_child(muzzle)
		
		# 1星：双管（上）
		var muzzle_up = ColorRect.new()
		muzzle_up.name = "Muzzle1U"
		muzzle_up.color = Color(0.5, 0.5, 0.5)
		muzzle_up.offset_left = 36.0
		muzzle_up.offset_top = -10.0
		muzzle_up.offset_right = 42.0
		muzzle_up.offset_bottom = -6.0
		muzzle_up.visible = false
		add_child(muzzle_up)
		
		# 1星：双管（下）
		var muzzle_down = ColorRect.new()
		muzzle_down.name = "Muzzle1D"
		muzzle_down.color = Color(0.5, 0.5, 0.5)
		muzzle_down.offset_left = 36.0
		muzzle_down.offset_top = 6.0
		muzzle_down.offset_right = 42.0
		muzzle_down.offset_bottom = 10.0
		muzzle_down.visible = false
		add_child(muzzle_down)
	
	shield_node = ColorRect.new()
	shield_node.color = Color(0.0, 1.0, 1.0, 0.3)
	shield_node.offset_left = -28.0
	shield_node.offset_top = -28.0
	shield_node.offset_right = 28.0
	shield_node.offset_bottom = 28.0
	shield_node.visible = false
	add_child(shield_node)
	
	for i in range(3):
		var star = ColorRect.new()
		star.color = Color(1.0, 1.0, 0.0)
		star.offset_left = -6.0 + i * 12
		star.offset_top = -38.0
		star.offset_right = 6.0 + i * 12
		star.offset_bottom = -28.0
		star.visible = false
		add_child(star)
		star_nodes.append(star)

func _physics_process(delta):
	if game and game.is_frozen:
		return
	
	update_invincibility(delta)
	
	var input_dir: Vector2 = Vector2.ZERO
	if Input.is_action_pressed("ui_up"):
		input_dir.y -= 1
	if Input.is_action_pressed("ui_down"):
		input_dir.y += 1
	if Input.is_action_pressed("ui_left"):
		input_dir.x -= 1
	if Input.is_action_pressed("ui_right"):
		input_dir.x += 1
	
	input_dir = input_dir.normalized()
	
	if input_dir.length() > 0:
		rotation = input_dir.angle()
		velocity = input_dir * speed
		var current_time: float = Time.get_ticks_msec() / 1000.0
		if current_time - last_move_sound_time >= 0.25:
			last_move_sound_time = current_time
			AudioManager.play_move()
	else:
		velocity = Vector2.ZERO
	
	move_and_slide()
	
	# 限制在游戏边界内（800x600）
	position.x = clamp(position.x, 20.0, 780.0)
	position.y = clamp(position.y, 20.0, 580.0)
	
	if Input.is_action_just_pressed("ui_accept"):
		shoot()
	
	if game:
		shield_node.visible = game.shield_active
		update_stars_display()

func update_invincibility(delta: float):
	if invincible:
		invincible_timer -= delta
		var blink = sin(Time.get_ticks_msec() * 0.02) > 0
		for node in visual_nodes:
			node.visible = blink
		if invincible_timer <= 0:
			invincible = false
			for node in visual_nodes:
				node.visible = true

func apply_upgrade_visuals(star_level: int):
	var level = clampi(star_level, 0, 3)
	
	if sprite_texture and sprite_node:
		# 贴图模式：用颜色叠加表示升级
		var tint_colors = [
			Color(1.0, 1.0, 1.0),    # 0星：原色
			Color(0.6, 0.8, 1.0),    # 1星：淡蓝
			Color(0.4, 0.6, 1.0),    # 2星：蓝色
			Color(1.0, 0.8, 0.3)     # 3星：金色
		]
		sprite_node.self_modulate = tint_colors[level]
	else:
		# ColorRect 模式
		if body_node:
			body_node.color = body_colors[level]
		if turret_node:
			turret_node.color = turret_colors[level]
		
		# 炮管长度随等级变化
		if cannon_node:
			var cannon_length = 14 + level * 4  # 0星: 14px, 3星: 26px
			cannon_node.offset_left = 22.0
			cannon_node.offset_right = 22.0 + cannon_length
		
		# 炮口视觉
		var muzzle0 = get_node_or_null("Muzzle0")
		var muzzle1u = get_node_or_null("Muzzle1U")
		var muzzle1d = get_node_or_null("Muzzle1D")
		
		if muzzle0:
			muzzle0.visible = level == 0
		if muzzle1u:
			muzzle1u.visible = level >= 1
		if muzzle1d:
			muzzle1d.visible = level >= 1
	
	# 星星显示
	for i in range(3):
		if i < len(star_nodes):
			star_nodes[i].visible = i < level

func update_stars_display():
	if game:
		apply_upgrade_visuals(game.player_stars)

func shoot():
	if not game:
		return
	var current_time: float = Time.get_ticks_msec() / 1000.0
	if current_time - last_shoot_time >= shoot_cooldown:
		last_shoot_time = current_time
		AudioManager.play_shoot(true)
		var bullet_count = game.get_bullet_count()
		
		if bullet_count == 1:
			spawn_bullet(0)
		elif bullet_count == 2:
			spawn_bullet(-0.3)
			spawn_bullet(0.3)
		elif bullet_count == 3:
			spawn_bullet(-0.4)
			spawn_bullet(0)
			spawn_bullet(0.4)

func spawn_bullet(angle_offset: float):
	var bullet = bullet_scene.instantiate()
	var angle = rotation + angle_offset
	bullet.position = position + Vector2(cos(angle), sin(angle)) * 30
	bullet.rotation = angle
	bullet.is_player_bullet = true
	bullet.speed = game.get_bullet_speed()
	bullet.damage = game.get_player_damage()
	var can_destroy = game.can_destroy_steel()
	bullet.can_destroy_steel = can_destroy
	if can_destroy:
		bullet.damage = max(bullet.damage, 2)
	get_parent().add_child(bullet)

func on_hit(damage: int):
	if invincible:
		return
	if game and game.shield_active:
		return
	# 装甲减伤
	if game:
		damage = game.get_damage_after_armor(damage)
	health -= damage
	emit_signal("health_changed", health)
	invincible = true
	invincible_timer = invincible_duration
	AudioManager.play_hit()
	if health <= 0:
		spawn_explosion_effect()
		hide()
		if game:
			game.lose_life()

func spawn_explosion_effect():
	var colors = [Color(1.0, 0.3, 0.0), Color(1.0, 0.6, 0.0), Color(1.0, 1.0, 0.0), Color(0.5, 0.5, 0.5)]
	for i in range(16):
		var angle = PI * 2 * i / 16
		var particle = ColorRect.new()
		particle.color = colors[i % colors.size()]
		particle.size = Vector2(randf_range(4, 8), randf_range(4, 8))
		particle.position = position
		particle.z_index = 10
		get_parent().add_child(particle)
		var distance = randf_range(20, 55)
		var tween = get_tree().create_tween()
		tween.tween_property(particle, "position", position + Vector2(cos(angle), sin(angle)) * distance, 0.4)
		tween.parallel().tween_property(particle, "modulate:a", 0.0, 0.4)
		tween.parallel().tween_property(particle, "size", Vector2(1, 1), 0.4)
		tween.tween_callback(particle.queue_free)

func reset():
	if game:
		max_health = game.get_player_max_hp()
		speed = 150.0 + game.get_player_speed_bonus()
	health = max_health
	invincible = true
	invincible_timer = invincible_duration
	show()
	for node in visual_nodes:
		node.visible = true
	emit_signal("health_changed", health)
