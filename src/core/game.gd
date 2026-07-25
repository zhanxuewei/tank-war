extends Node2D

var player_scene: PackedScene = preload("res://src/player/player.tscn")
var enemy_scene: PackedScene = preload("res://src/enemy/enemy.tscn")
var bullet_scene: PackedScene = preload("res://src/bullet/bullet.tscn")
var obstacle_scene: PackedScene = preload("res://src/obstacle/obstacle.tscn")
var base_scene: PackedScene = preload("res://src/base/base.tscn")
var power_up_scene: PackedScene = preload("res://src/powerup/power_up.tscn")
var building_script: GDScript = preload("res://src/building/building.gd")

var player: Node2D = null
var base: Node2D = null
var camera: Camera2D = null
var camera_shake_intensity: float = 0.0
var enemies_alive: int = 0
var enemy_spawn_timer: float = 0.0
var enemy_spawn_interval: float = 3.0

var current_level: int = 1
var level_count: int = 5
var score: int = 0
var lives: int = 3
var player_stars: int = 0
var is_game_over: bool = false
var is_level_complete: bool = false
var is_level_transitioning: bool = false
var enemies_killed_in_level: int = 0
var enemies_spawned_in_level: int = 0
var max_enemies_on_screen: int = 5
var base_destroyed: bool = false
var shield_active: bool = false
var shield_timer: float = 0.0
var freeze_timer: float = 0.0
var is_frozen: bool = false
var base_fortified: bool = false
var power_up_probability: float = 0.2

var total_enemies: int = 0
var is_paused: bool = false
var respawn_delay: float = 0.0

# ========== 连击系统 ==========
var combo_count: int = 0
var combo_timer: float = 0.0
var combo_timeout: float = 3.0
var combo_multiplier: int = 1
var max_combo_count: int = 0

# ========== Boss 系统 ==========
var boss_active: bool = false
var boss_node: Node2D = null
var boss_max_health: int = 0
var boss_phase: int = 0  # 0=正常, 1=半血狂暴, 2=残血暴走

# ========== 升级体系 ==========
var upgrade_firepower: int = 0   # 火力 0-3
var upgrade_speed: int = 0       # 速度 0-3
var upgrade_armor: int = 0       # 装甲 0-3
var upgrade_hp: int = 0          # 生命 0-3
var upgrade_firerate: int = 0    # 射速 0-3

# 升级花费表 [升到1级, 升到2级, 升到3级]
var upgrade_cost_table: Dictionary = {
	"firepower": [500, 1500, 3000],
	"speed": [300, 800, 2000],
	"armor": [400, 1200, 2500],
	"hp": [300, 800, 2000],
	"firerate": [500, 1500, 3000]
}

var upgrade_names: Dictionary = {
	"firepower": "火力",
	"speed": "速度",
	"armor": "装甲",
	"hp": "生命",
	"firerate": "射速"
}

var upgrade_descs: Dictionary = {
	"firepower": "子弹伤害+1",
	"speed": "移动速度+30",
	"armor": "伤害减免+1",
	"hp": "最大生命+1",
	"firerate": "射击间隔-0.1s"
}

var showing_upgrades: bool = false

# ========== 防御体系相关 ==========
var player_armor: int = 0
var player_max_hp_bonus: int = 0
var upgrade_points: int = 0  # 可用于升级的分数

# ========== 建筑体系 ==========
var building_mode: bool = false
var selected_building: int = 0  # 0=炮塔, 1=修复站, 2=路障
var building_costs: Array[int] = [500, 300, 200]
var building_names: Array[String] = ["炮塔", "修复站", "路障"]
var building_place_cooldown: float = 0.0

enum PowerUpType {
	STAR,
	SHIELD,
	GRENADE,
	TIMER,
	LIFE,
	SHOVEL
}

enum EnemyType {
	BASIC,
	FAST,
	ARMORED,
	HEAVY,
	SNIPER,
	BOSS
}

enum WallType { BRICK, STONE, STEEL, FORTIFIED }

# 关卡地图格式: [x, y, wall_type]
# wall_type: 0=砖墙, 1=石墙, 2=钢墙
var level_maps: Array = [
	{
		"name": "第1关 · 训练场",
		"enemies": [EnemyType.BASIC, EnemyType.BASIC, EnemyType.FAST, EnemyType.BASIC, EnemyType.FAST, EnemyType.BASIC, EnemyType.FAST, EnemyType.BASIC, EnemyType.FAST],
		"spawn_interval": 3.0,
		"max_on_screen": 3,
		"walls": [
			# 中央十字走廊 — 开阔布局，砖墙为主
			[300, 200, 0], [500, 200, 0],
			[300, 400, 0], [500, 400, 0],
			[200, 300, 0], [400, 300, 0], [600, 300, 0],
			# 两侧掩护
			[100, 150, 0], [700, 150, 0],
			[100, 450, 0], [700, 450, 0],
			# 中部散点
			[200, 100, 0], [600, 100, 0],
			[200, 500, 0], [600, 500, 0],
		]
	},
	{
		"name": "第2关 · 堡垒",
		"enemies": [EnemyType.BASIC, EnemyType.FAST, EnemyType.ARMORED, EnemyType.FAST, EnemyType.BASIC, EnemyType.ARMORED, EnemyType.FAST, EnemyType.BASIC, EnemyType.FAST, EnemyType.ARMORED, EnemyType.FAST, EnemyType.BASIC, EnemyType.ARMORED, EnemyType.FAST],
		"spawn_interval": 2.8,
		"max_on_screen": 4,
		"walls": [
			# 外层石墙堡垒
			[150, 150, 1], [350, 150, 1], [550, 150, 1],
			[150, 450, 1], [350, 450, 1], [550, 450, 1],
			# 内层砖墙
			[250, 250, 0], [450, 250, 0],
			[250, 350, 0], [450, 350, 0],
			# 通道掩护
			[200, 200, 0], [600, 200, 0],
			[200, 400, 0], [600, 400, 0],
			# 中心掩体
			[400, 300, 1],
			# 侧翼
			[100, 300, 0], [700, 300, 0],
		]
	},
	{
		"name": "第3关 · 迷宫",
		"enemies": [EnemyType.FAST, EnemyType.ARMORED, EnemyType.FAST, EnemyType.HEAVY, EnemyType.ARMORED, EnemyType.FAST, EnemyType.ARMORED, EnemyType.HEAVY, EnemyType.FAST, EnemyType.ARMORED, EnemyType.BASIC, EnemyType.HEAVY, EnemyType.FAST, EnemyType.ARMORED, EnemyType.FAST, EnemyType.HEAVY, EnemyType.ARMORED, EnemyType.FAST],
		"spawn_interval": 2.5,
		"max_on_screen": 5,
		"walls": [
			# 迷宫通道 — 水平走廊
			[200, 100, 0], [400, 100, 0], [600, 100, 0],
			[200, 500, 0], [400, 500, 0], [600, 500, 0],
			# 垂直走廊 — 石墙间隔
			[100, 250, 1], [300, 250, 0], [500, 250, 1], [700, 250, 0],
			[100, 350, 0], [300, 350, 1], [500, 350, 0], [700, 350, 1],
			# 中央钢墙核心
			[400, 200, 2], [400, 400, 2],
			# 对角加固
			[250, 200, 1], [550, 200, 1],
			[250, 400, 1], [550, 400, 1],
		]
	},
	{
		"name": "第4关 · 钢铁要塞",
		"enemies": [EnemyType.FAST, EnemyType.ARMORED, EnemyType.HEAVY, EnemyType.SNIPER, EnemyType.ARMORED, EnemyType.HEAVY, EnemyType.FAST, EnemyType.ARMORED, EnemyType.HEAVY, EnemyType.SNIPER, EnemyType.ARMORED, EnemyType.HEAVY, EnemyType.FAST, EnemyType.SNIPER, EnemyType.HEAVY, EnemyType.ARMORED, EnemyType.FAST, EnemyType.HEAVY, EnemyType.SNIPER, EnemyType.ARMORED, EnemyType.HEAVY],
		"spawn_interval": 2.2,
		"max_on_screen": 5,
		"walls": [
			# 外层钢墙框架
			[100, 100, 2], [300, 100, 1], [500, 100, 1], [700, 100, 2],
			[100, 500, 2], [300, 500, 1], [500, 500, 1], [700, 500, 2],
			# 中层防御线 — 石墙+钢墙混合
			[200, 200, 1], [400, 200, 2], [600, 200, 1],
			[200, 400, 1], [400, 400, 2], [600, 400, 1],
			# 狙击手掩体
			[150, 300, 1], [650, 300, 1],
			# 中央堡垒
			[350, 250, 2], [450, 250, 2],
			[350, 350, 2], [450, 350, 2],
			# 通道砖墙
			[300, 150, 0], [500, 150, 0],
			[300, 450, 0], [500, 450, 0],
		]
	},
	{
		"name": "第5关 · 最终决战",
		"enemies": [EnemyType.HEAVY, EnemyType.SNIPER, EnemyType.ARMORED, EnemyType.HEAVY, EnemyType.SNIPER, EnemyType.FAST, EnemyType.HEAVY, EnemyType.ARMORED, EnemyType.SNIPER, EnemyType.HEAVY, EnemyType.FAST, EnemyType.ARMORED, EnemyType.HEAVY, EnemyType.SNIPER, EnemyType.HEAVY, EnemyType.ARMORED, EnemyType.SNIPER, EnemyType.FAST, EnemyType.HEAVY, EnemyType.SNIPER, EnemyType.ARMORED, EnemyType.HEAVY, EnemyType.SNIPER, EnemyType.HEAVY, EnemyType.ARMORED, EnemyType.HEAVY, EnemyType.SNIPER, EnemyType.HEAVY, EnemyType.FAST, EnemyType.ARMORED, EnemyType.BOSS],
		"spawn_interval": 1.8,
		"max_on_screen": 6,
		"walls": [
			# 四面钢墙 — 封闭竞技场
			[100, 80, 2], [300, 80, 2], [500, 80, 2], [700, 80, 2],
			[100, 520, 2], [300, 520, 2], [500, 520, 2], [700, 520, 2],
			[80, 200, 2], [80, 400, 2],
			[720, 200, 2], [720, 400, 2],
			# 三层环形防御
			[200, 200, 1], [400, 200, 2], [600, 200, 1],
			[200, 300, 2], [600, 300, 2],
			[200, 400, 1], [400, 400, 2], [600, 400, 1],
			# 十字通道 — 砖墙
			[300, 150, 0], [500, 150, 0],
			[300, 450, 0], [500, 450, 0],
			[150, 300, 0], [350, 300, 1], [450, 300, 1], [650, 300, 0],
			# Boss 区域标记
			[400, 120, 1], [400, 480, 1],
		]
	}
]

@onready var AudioManager = get_node("/root/AudioManager")
@onready var Global = get_node("/root/Global")

signal score_updated(new_score: int)
signal lives_updated(new_lives: int)
signal stars_updated(new_stars: int)
signal level_changed(new_level: int)
signal game_over()
signal level_complete()
signal shield_toggled(active: bool)
signal freeze_toggled(frozen: bool)
signal base_fortified_toggled(fortified: bool)
signal combo_updated(combo: int, multiplier: int)
signal boss_hp_updated(current_hp: int, max_hp: int)
signal boss_defeated()
signal enemy_killed(killed: int, total: int)

func _ready():
	add_to_group("game")
	process_mode = Node.PROCESS_MODE_ALWAYS
	camera = get_node_or_null("Camera2D")
	create_background()
	create_grid_background()
	setup_boundaries()
	
	# 应用难度设置
	apply_difficulty()
	
	start_level(current_level)
	AudioManager.play_bgm()
	game_over.connect(_on_game_over)
	level_complete.connect(_on_level_complete)
	
	# 连击信号
	combo_updated.connect(_on_combo_updated)
	boss_defeated.connect(_on_boss_defeated)
	
	# 设置 UI 节点颜色（tscn 中无法直接设置 theme_override_colors）
	var combo_label = get_node_or_null("UI/ComboLabel")
	if combo_label:
		combo_label.add_theme_color_override("font_color", Color(1, 0.8, 0.2))
	var boss_hp_label = get_node_or_null("UI/BossHPBar/BossHPLabel")
	if boss_hp_label:
		boss_hp_label.add_theme_color_override("font_color", Color(1, 1, 1))
	
	# 设置 HUD 文字颜色
	var score_label = get_node_or_null("UI/ScoreLabel")
	if score_label:
		score_label.add_theme_color_override("font_color", Color(0.3, 1.0, 0.3))
	var lives_label = get_node_or_null("UI/LivesLabel")
	if lives_label:
		lives_label.add_theme_color_override("font_color", Color(1.0, 0.4, 0.4))
	var stars_label = get_node_or_null("UI/StarsLabel")
	if stars_label:
		stars_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
	var level_label = get_node_or_null("UI/LevelLabel")
	if level_label:
		level_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.2))
	var enemy_count_label = get_node_or_null("UI/EnemyCountLabel")
	if enemy_count_label:
		enemy_count_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))

func apply_difficulty():
	var config = Global.get_config()
	lives = config["lives"]
	emit_signal("lives_updated", lives)

func _physics_process(delta):
	if is_paused:
		return
	
	# 屏幕震动衰减
	if camera_shake_intensity > 0:
		camera_shake_intensity = max(0, camera_shake_intensity - delta * 30.0)
		if camera:
			camera.offset = Vector2(
				randf_range(-camera_shake_intensity, camera_shake_intensity),
				randf_range(-camera_shake_intensity, camera_shake_intensity)
			)
	elif camera and camera.offset.length() > 0:
		camera.offset = Vector2.ZERO
	
	if respawn_delay > 0:
		respawn_delay -= delta
		if respawn_delay <= 0 and lives > 0 and not is_game_over:
			respawn_player()
	
	if is_game_over or is_level_complete:
		return
	
	update_shield(delta)
	update_freeze(delta)
	
	# 连击计时
	if combo_count > 0:
		combo_timer -= delta
		if combo_timer <= 0:
			reset_combo()
	
	enemy_spawn_timer += delta
	
	if enemies_alive < max_enemies_on_screen and has_more_enemies() and enemy_spawn_timer >= enemy_spawn_interval:
		enemy_spawn_timer = 0.0
		spawn_enemy()

func start_level(level: int):
	cleanup_level()
	current_level = level
	is_level_complete = false
	is_level_transitioning = false
	enemies_killed_in_level = 0
	enemies_spawned_in_level = 0
	boss_active = false
	boss_node = null
	reset_combo()
	emit_signal("level_changed", current_level)
	
	spawn_base()
	spawn_player()
	setup_map(level)
	
	enemies_alive = 0
	enemy_spawn_timer = 0.0
	total_enemies = len(level_maps[level - 1]["enemies"])
	var level_data = level_maps[level - 1]
	enemy_spawn_interval = level_data.get("spawn_interval", 3.0)
	max_enemies_on_screen = level_data.get("max_on_screen", 5)
	# 最后一关可同时出现更多敌人
	if level == level_count:
		max_enemies_on_screen = max(max_enemies_on_screen, 7)

func cleanup_level():
	# 先移除玩家引用，避免 queue_free 延迟导致重复
	if player and is_instance_valid(player):
		player.queue_free()
		player = null
	for child in get_children():
		if child.name in ["Enemy", "Obstacle", "Base", "PowerUp", "Bullet", "Building"]:
			child.queue_free()
	enemies_alive = 0

func create_background():
	var bg = ColorRect.new()
	bg.color = Color(0.08, 0.08, 0.12)
	bg.offset_left = 0.0
	bg.offset_top = 0.0
	bg.offset_right = 800.0
	bg.offset_bottom = 600.0
	add_child(bg)
	
	# 底部基地发光区域
	var base_glow = ColorRect.new()
	base_glow.color = Color(1.0, 0.5, 0.0, 0.05)
	base_glow.offset_left = 350.0
	base_glow.offset_top = 490.0
	base_glow.offset_right = 450.0
	base_glow.offset_bottom = 590.0
	add_child(base_glow)

func spawn_player():
	player = player_scene.instantiate()
	player.position = Vector2(400, 320)
	player.bullet_scene = bullet_scene
	player.game = self
	player.speed = 150.0 + get_player_speed_bonus()
	player.shoot_cooldown = get_player_firerate()
	add_child(player)

func spawn_base():
	base = base_scene.instantiate()
	base.position = Vector2(400, 540)
	base.game = self
	add_child(base)

func spawn_enemy():
	var enemy_type = spawn_next_enemy()
	if enemy_type == -1:
		return
	
	var enemy = enemy_scene.instantiate()
	var spawn_positions: Array[Vector2] = [
		Vector2(100, 50),
		Vector2(300, 50),
		Vector2(500, 50),
		Vector2(700, 50)
	]
	# 选择未被占用的生成点
	var available_positions: Array[Vector2] = []
	for pos in spawn_positions:
		var space_state = get_world_2d().direct_space_state
		var query = PhysicsPointQueryParameters2D.new()
		query.position = pos
		query.collision_mask = 1
		var result = space_state.intersect_point(query)
		if result.is_empty():
			available_positions.append(pos)
	
	if available_positions.is_empty():
		# 所有生成点都被占用，随机选一个
		enemy.position = spawn_positions[randi() % spawn_positions.size()]
	else:
		enemy.position = available_positions[randi() % available_positions.size()]
	
	# Boss 特殊处理：从中间生成，尺寸放大
	if enemy_type == EnemyType.BOSS:
		enemy.position = Vector2(400, 80)
		enemy.scale = Vector2(2.0, 2.0)
		enemy.boss_spawned = true
		boss_active = true
	
	enemy.bullet_scene = bullet_scene
	enemy.enemy_type = enemy_type
	enemy.game = self
	add_child(enemy)
	enemies_alive += 1

func setup_map(level: int):
	var level_data = level_maps[level - 1]
	var walls = level_data["walls"]
	
	for wall_data in walls:
		var obstacle = obstacle_scene.instantiate()
		obstacle.position = Vector2(wall_data[0], wall_data[1])
		var wall_type = wall_data[2] if wall_data.size() > 2 else 0
		obstacle.wall_type = wall_type
		# 砖墙=1血, 石墙=3血, 钢墙=不可摧毁(但玩家3星可打)
		match wall_type:
			WallType.BRICK:
				obstacle.health = 1
			WallType.STONE:
				obstacle.health = 3
			WallType.STEEL:
				obstacle.health = 5
		add_child(obstacle)
	
	var base_walls = [
		Vector2(370, 540), Vector2(430, 540),
		Vector2(370, 500), Vector2(400, 500), Vector2(430, 500)
	]
	for wall_pos in base_walls:
		var obstacle = obstacle_scene.instantiate()
		obstacle.position = wall_pos
		obstacle.destructible = true
		obstacle.health = 2
		add_child(obstacle)

func create_grid_background():
	# 添加网格线
	for x in range(0, 801, 50):
		var line = ColorRect.new()
		line.color = Color(0.15, 0.15, 0.15)
		line.size = Vector2(1, 600)
		line.position = Vector2(x, 0)
		line.z_index = -1
		add_child(line)
	for y in range(0, 601, 50):
		var line = ColorRect.new()
		line.color = Color(0.15, 0.15, 0.15)
		line.size = Vector2(800, 1)
		line.position = Vector2(0, y)
		line.z_index = -1
		add_child(line)

func setup_boundaries():
	var left_wall = StaticBody2D.new()
	left_wall.name = "Boundary"
	var left_shape = RectangleShape2D.new()
	left_shape.extents = Vector2(10, 300)
	var left_collision = CollisionShape2D.new()
	left_collision.shape = left_shape
	left_wall.add_child(left_collision)
	left_wall.position = Vector2(0, 300)
	add_child(left_wall)
	
	var right_wall = StaticBody2D.new()
	right_wall.name = "Boundary"
	var right_shape = RectangleShape2D.new()
	right_shape.extents = Vector2(10, 300)
	var right_collision = CollisionShape2D.new()
	right_collision.shape = right_shape
	right_wall.add_child(right_collision)
	right_wall.position = Vector2(800, 300)
	add_child(right_wall)
	
	var top_wall = StaticBody2D.new()
	top_wall.name = "Boundary"
	var top_shape = RectangleShape2D.new()
	top_shape.extents = Vector2(400, 10)
	var top_collision = CollisionShape2D.new()
	top_collision.shape = top_shape
	top_wall.add_child(top_collision)
	top_wall.position = Vector2(400, 0)
	add_child(top_wall)
	
	var bottom_wall = StaticBody2D.new()
	bottom_wall.name = "Boundary"
	var bottom_shape = RectangleShape2D.new()
	bottom_shape.extents = Vector2(400, 10)
	var bottom_collision = CollisionShape2D.new()
	bottom_collision.shape = bottom_shape
	bottom_wall.add_child(bottom_collision)
	bottom_wall.position = Vector2(400, 600)
	add_child(bottom_wall)

func spawn_next_enemy() -> int:
	var level_data = level_maps[current_level - 1]
	if enemies_spawned_in_level >= len(level_data["enemies"]):
		return -1
	var enemy_type = level_data["enemies"][enemies_spawned_in_level]
	enemies_spawned_in_level += 1
	return enemy_type

func has_more_enemies() -> bool:
	var level_data = level_maps[current_level - 1]
	return enemies_spawned_in_level < len(level_data["enemies"])

func add_score(points: int):
	var mul = get_combo_score_mul()
	var config = Global.get_config()
	var final_points = int(points * mul * config["score_mul"])
	score += final_points
	emit_signal("score_updated", score)
	# 记录最高分
	if score > Global.high_score:
		Global.high_score = score
		Global.save_high_score()

func get_total_enemies() -> int:
	return total_enemies

func get_enemies_killed() -> int:
	return enemies_killed_in_level

# ========== 连击系统 ==========

func reset_combo():
	combo_count = 0
	combo_timer = 0.0
	combo_multiplier = 1
	emit_signal("combo_updated", 0, 1)

func update_combo_multiplier():
	if combo_count >= 10:
		combo_multiplier = 5
	elif combo_count >= 7:
		combo_multiplier = 4
	elif combo_count >= 4:
		combo_multiplier = 3
	elif combo_count >= 2:
		combo_multiplier = 2
	else:
		combo_multiplier = 1

func get_combo_score_mul() -> int:
	return combo_multiplier

func _on_combo_updated(combo: int, mul: int):
	var combo_label = get_node_or_null("UI/ComboLabel")
	if combo_label:
		if combo >= 2:
			combo_label.visible = true
			combo_label.text = "🔥 连击 x" + str(combo) + "  (x" + str(mul) + " 分数)"
			# 连击动画
			var tween = create_tween()
			tween.tween_property(combo_label, "scale", Vector2(1.3, 1.3), 0.1)
			tween.tween_property(combo_label, "scale", Vector2(1.0, 1.0), 0.2)
		else:
			combo_label.visible = false

# ========== Boss 系统 ==========

func register_boss(boss: Node2D, max_hp: int):
	boss_active = true
	boss_node = boss
	boss_max_health = max_hp
	boss_phase = 0
	emit_signal("boss_hp_updated", max_hp, max_hp)

func update_boss_hp(current_hp: int):
	emit_signal("boss_hp_updated", current_hp, boss_max_health)
	# 阶段检测
	if boss_max_health > 0:
		var hp_ratio = float(current_hp) / float(boss_max_health)
		if hp_ratio <= 0.25 and boss_phase < 2:
			boss_phase = 2
			show_floating_score(Vector2(400, 200), "⚠ BOSS暴走！")
		elif hp_ratio <= 0.5 and boss_phase < 1:
			boss_phase = 1
			show_floating_score(Vector2(400, 200), "⚡ BOSS狂暴！")

func _on_boss_defeated():
	var boss_hp_bar = get_node_or_null("UI/BossHPBar")
	if boss_hp_bar:
		boss_hp_bar.visible = false
	# 剧烈震动
	shake_camera(10.0)

func spawn_power_up_at(pos: Vector2):
	# 检查位置是否有效
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = pos
	query.collision_mask = 1
	var result = space_state.intersect_point(query)
	if not result.is_empty():
		return
	var power_up = power_up_scene.instantiate()
	power_up.position = pos
	power_up.power_up_type = get_random_power_up_type()
	power_up.game = self
	add_child(power_up)

func lose_life():
	lives -= 1
	player_stars = 0
	reset_combo()  # 死亡连击中断
	emit_signal("lives_updated", lives)
	emit_signal("stars_updated", player_stars)
	if lives <= 0:
		is_game_over = true
		# 保存最高分
		Global.save_high_score()
		emit_signal("game_over")
	else:
		respawn_delay = 2.0

func gain_life():
	lives += 1
	emit_signal("lives_updated", lives)

func add_star():
	if player_stars < 3:
		player_stars += 1
		emit_signal("stars_updated", player_stars)

func kill_enemy(is_boss: bool = false):
	enemies_alive -= 1
	enemies_killed_in_level += 1
	emit_signal("enemy_killed", enemies_killed_in_level, total_enemies)
	
	if is_boss:
		boss_active = false
		boss_node = null
		emit_signal("boss_defeated")
		# Boss 额外奖励
		add_score(2000 * current_level)
		show_floating_score(Vector2(400, 300), "BOSS击杀! +" + str(2000 * current_level))
		# Boss 掉落多个道具
		for i in range(3):
			var drop_pos = Vector2(200 + i * 200, 300)
			spawn_power_up_at(drop_pos)
	else:
		# 连击系统
		if combo_timer > 0:
			combo_count += 1
		else:
			combo_count = 1
		combo_timer = combo_timeout
		update_combo_multiplier()
		emit_signal("combo_updated", combo_count, combo_multiplier)
		if combo_count > max_combo_count:
			max_combo_count = combo_count
	
	var level_data = level_maps[current_level - 1]
	if enemies_killed_in_level >= len(level_data["enemies"]):
		is_level_complete = true
		emit_signal("level_complete")

func activate_shield(duration: float = 10.0):
	shield_active = true
	shield_timer = duration
	emit_signal("shield_toggled", true)

func deactivate_shield():
	shield_active = false
	emit_signal("shield_toggled", false)

func update_shield(delta: float):
	if shield_active:
		shield_timer -= delta
		if shield_timer <= 0:
			deactivate_shield()

func freeze_enemies(duration: float = 5.0):
	is_frozen = true
	freeze_timer = duration
	emit_signal("freeze_toggled", true)

func unfreeze_enemies():
	is_frozen = false
	emit_signal("freeze_toggled", false)

func update_freeze(delta: float):
	if is_frozen:
		freeze_timer -= delta
		if freeze_timer <= 0:
			unfreeze_enemies()

func fortify_base():
	base_fortified = true
	if base:
		base.fortify()
	emit_signal("base_fortified_toggled", true)

func destroy_base():
	base_destroyed = true
	is_game_over = true
	emit_signal("game_over")

func spawn_power_up(position: Vector2):
	# 越往后概率越高
	var prob = power_up_probability + (current_level - 1) * 0.03
	if randf() >= prob:
		return
	# 检查位置是否有效（不与障碍物重叠）
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = position
	query.collision_mask = 1
	var result = space_state.intersect_point(query)
	if not result.is_empty():
		return
	var power_up = power_up_scene.instantiate()
	power_up.position = position
	power_up.power_up_type = get_random_power_up_type()
	power_up.game = self
	add_child(power_up)

func get_random_power_up_type() -> int:
	var types = [PowerUpType.STAR, PowerUpType.STAR, PowerUpType.SHIELD, PowerUpType.GRENADE, PowerUpType.TIMER, PowerUpType.LIFE, PowerUpType.SHOVEL]
	return types[randi() % len(types)]

func get_bullet_speed() -> float:
	match player_stars:
		0:
			return 400.0
		1:
			return 500.0
		2:
			return 600.0
		3:
			return 700.0
	return 400.0

func get_bullet_count() -> int:
	match player_stars:
		0:
			return 1
		1:
			return 1
		2:
			return 2
		3:
			return 3
	return 1

func can_destroy_steel() -> bool:
	return player_stars >= 3

func respawn_player():
	var spawn_pos = Vector2(400, 320)
	
	# 重生闪烁特效
	for i in range(3):
		var flash = ColorRect.new()
		flash.color = Color(1.0, 1.0, 1.0, 0.3)
		flash.size = Vector2(44, 44)
		flash.position = spawn_pos - Vector2(22, 22)
		flash.z_index = 5
		add_child(flash)
		var tween = get_tree().create_tween()
		tween.tween_property(flash, "modulate:a", 0.0, 0.3)
		tween.tween_callback(flash.queue_free)
		await get_tree().create_timer(0.15).timeout
	
	if player and is_instance_valid(player):
		player.reset()
		player.position = spawn_pos
	else:
		spawn_player()

func show_floating_score(pos: Vector2, points):
	var label = Label.new()
	label.text = points if points is String else "+" + str(points)
	label.position = pos - Vector2(20, 0)
	label.z_index = 10
	add_child(label)
	
	var tween = get_tree().create_tween()
	tween.tween_property(label, "position:y", pos.y - 40, 0.8)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.8)
	tween.tween_callback(label.queue_free)

func toggle_pause():
	is_paused = not is_paused
	get_tree().paused = is_paused
	var ui_updater = get_node_or_null("UI/UIUpdater")
	if ui_updater:
		ui_updater.show_pause(is_paused)

func shake_camera(intensity: float = 3.0):
	camera_shake_intensity = max(camera_shake_intensity, intensity)

# ========== 升级系统 ==========

func get_upgrade_level(key: String) -> int:
	match key:
		"firepower": return upgrade_firepower
		"speed": return upgrade_speed
		"armor": return upgrade_armor
		"hp": return upgrade_hp
		"firerate": return upgrade_firerate
	return 0

func get_upgrade_cost(key: String) -> int:
	var level = get_upgrade_level(key)
	if level >= 3:
		return -1  # 已满级
	return upgrade_cost_table[key][level]

func can_afford_upgrade(key: String) -> bool:
	var cost = get_upgrade_cost(key)
	return cost > 0 and score >= cost

func purchase_upgrade(key: String) -> bool:
	var cost = get_upgrade_cost(key)
	if cost < 0 or score < cost:
		return false
	score -= cost
	match key:
		"firepower": upgrade_firepower += 1
		"speed": upgrade_speed += 1
		"armor": upgrade_armor += 1
		"hp": upgrade_hp += 1
		"firerate": upgrade_firerate += 1
	emit_signal("score_updated", score)
	return true

func get_all_upgrade_keys() -> Array:
	return ["firepower", "speed", "armor", "hp", "firerate"]

# ========== 玩家增强属性 ==========

func get_player_speed_bonus() -> float:
	return upgrade_speed * 30.0

func get_player_firerate() -> float:
	return max(0.15, 0.5 - upgrade_firerate * 0.1)

func get_player_max_hp() -> int:
	return 3 + upgrade_hp

func get_player_armor() -> int:
	return upgrade_armor

func get_player_damage() -> int:
	return 1 + upgrade_firepower

# ========== 防御系统 ==========

func get_damage_after_armor(raw_damage: int) -> int:
	var reduced = raw_damage - upgrade_armor
	return max(1, reduced)  # 至少受到1点伤害

# ========== 关卡难度缩放 ==========

func get_level_scaled_speed(base_speed: float) -> float:
	return base_speed + (current_level - 1) * 5.0

func get_level_scaled_health(base_health: int) -> int:
	return base_health + (current_level - 1) / 2

# ========== 升级UI ==========

func show_upgrade_panel():
	showing_upgrades = true
	is_paused = true
	get_tree().paused = true
	var ui_updater = get_node_or_null("UI/UIUpdater")
	if ui_updater:
		ui_updater.show_upgrade_panel()

func hide_upgrade_panel():
	showing_upgrades = false
	is_paused = false
	get_tree().paused = false
	var ui_updater = get_node_or_null("UI/UIUpdater")
	if ui_updater:
		ui_updater.hide_upgrade_panel()

# ========== 建筑系统 ==========

func enter_build_mode():
	building_mode = true
	var ui_updater = get_node_or_null("UI/UIUpdater")
	if ui_updater:
		ui_updater.show_build_menu()

func exit_build_mode():
	building_mode = false
	var ui_updater = get_node_or_null("UI/UIUpdater")
	if ui_updater:
		ui_updater.hide_build_menu()

func select_building(index: int):
	if index < 0 or index >= len(building_costs):
		return
	selected_building = index
	var ui_updater = get_node_or_null("UI/UIUpdater")
	if ui_updater:
		ui_updater.refresh_build_menu(selected_building)

func place_building():
	if not player or building_place_cooldown > 0:
		return
	var cost = building_costs[selected_building]
	if score < cost:
		return
	if not is_valid_build_position(player.position):
		return
	
	score -= cost
	emit_signal("score_updated", score)
	
	# 创建建筑
	var building = StaticBody2D.new()
	building.name = "Building"
	building.set_script(building_script)
	building.building_type = selected_building
	building.position = player.position + Vector2(0, 40)  # 放在玩家前方
	building.game = self
	add_child(building)
	
	building_place_cooldown = 0.5
	
	var ui_updater = get_node_or_null("UI/UIUpdater")
	if ui_updater:
		ui_updater.refresh_build_menu(selected_building)

func is_valid_build_position(pos: Vector2) -> bool:
	# 检查是否与现有障碍物重叠
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = pos
	query.collision_mask = 1
	var result = space_state.intersect_point(query)
	return result.is_empty()

func get_building_count() -> int:
	var count = 0
	for child in get_children():
		if child is StaticBody2D and child.has_method("on_hit"):
			if child.has_method("is_destroyed"):
				pass
			count += 1
	return count

func restart_game():
	is_game_over = false
	is_level_complete = false
	is_paused = false
	get_tree().paused = false
	score = 0
	lives = 3
	player_stars = 0
	current_level = 1
	base_destroyed = false
	shield_active = false
	is_frozen = false
	base_fortified = false
	boss_active = false
	boss_node = null
	reset_combo()
	# 重置升级
	upgrade_firepower = 0
	upgrade_speed = 0
	upgrade_armor = 0
	upgrade_hp = 0
	upgrade_firerate = 0
	# 应用难度
	apply_difficulty()
	emit_signal("score_updated", score)
	emit_signal("lives_updated", lives)
	emit_signal("stars_updated", player_stars)
	start_level(current_level)

func _input(event):
	if showing_upgrades:
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_1: try_upgrade("firepower")
				KEY_2: try_upgrade("speed")
				KEY_3: try_upgrade("armor")
				KEY_4: try_upgrade("hp")
				KEY_5: try_upgrade("firerate")
				KEY_ENTER, KEY_SPACE: continue_to_next_level()
		return
	
	# 建筑模式
	if event.is_action_pressed("ui_build") and not is_game_over and not is_level_complete:
		if building_mode:
			exit_build_mode()
		else:
			enter_build_mode()
		return
	
	if building_mode:
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_1: select_building(0)  # 炮塔
				KEY_2: select_building(1)  # 修复站
				KEY_3: select_building(2)  # 路障
				KEY_SPACE, KEY_ENTER: place_building()
				KEY_ESCAPE: exit_build_mode()
		return
	
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()
	
	if event.is_action_pressed("ui_restart") and is_game_over:
		restart_game()
	
	# M 键返回主菜单
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		if is_game_over or is_level_complete:
			get_tree().change_scene_to_file("res://src/core/menu.tscn")

func try_upgrade(key: String):
	if purchase_upgrade(key):
		var ui_updater = get_node_or_null("UI/UIUpdater")
		if ui_updater:
			ui_updater.refresh_upgrade_panel()

func _on_game_over():
	var ui_updater = get_node_or_null("UI/UIUpdater")
	if ui_updater:
		ui_updater.show_game_over()

func _on_level_complete():
	if is_level_transitioning:
		return
	is_level_transitioning = true
	
	var ui_updater = get_node_or_null("UI/UIUpdater")
	if ui_updater:
		ui_updater.show_level_complete()
	
	# 通关奖励
	add_score(1000 * current_level)
	
	await get_tree().create_timer(2.0).timeout
	
	if current_level < level_count:
		# 显示升级面板
		if ui_updater:
			ui_updater.hide_level_complete()
		show_upgrade_panel()
	else:
		# 全部通关！胜利
		is_game_over = true
		ui_updater = get_node_or_null("UI/UIUpdater")
		if ui_updater:
			ui_updater.show_game_over()
			ui_updater.show_victory()
	
	is_level_transitioning = false

func continue_to_next_level():
	current_level += 1
	start_level(current_level)
	hide_upgrade_panel()
