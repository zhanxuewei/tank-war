extends Node

var game: Node2D = null

@onready var score_label: Label = $"../ScoreLabel"
@onready var lives_label: Label = $"../LivesLabel"
@onready var stars_label: Label = $"../StarsLabel"
@onready var level_label: Label = $"../LevelLabel"
@onready var enemy_count_label: Label = $"../EnemyCountLabel"
@onready var game_over_label: Label = $"../GameOverLabel"
@onready var final_score_label: Label = $"../FinalScoreLabel"
@onready var restart_hint_label: Label = $"../RestartHintLabel"
@onready var level_complete_label: Label = $"../LevelCompleteLabel"
@onready var victory_label: Label = $"../VictoryLabel"
@onready var pause_label: Label = $"../PauseLabel"
@onready var combo_label: Label = $"../ComboLabel"
@onready var boss_hp_bar: Panel = $"../BossHPBar"
@onready var boss_hp_fill: ColorRect = $"../BossHPBar/BossHPBarFill"
@onready var boss_hp_label: Label = $"../BossHPBar/BossHPLabel"

func _ready():
	# 父节点 Main 可能还没完成 _ready()，延迟一帧获取 game
	await get_tree().process_frame
	game = get_tree().get_first_node_in_group("game")
	
	if game:
		game.score_updated.connect(_on_score_updated)
		game.lives_updated.connect(_on_lives_updated)
		game.stars_updated.connect(_on_stars_updated)
		game.level_changed.connect(_on_level_changed)
		game.combo_updated.connect(_on_combo_updated)
		game.boss_hp_updated.connect(_on_boss_hp_updated)
		game.boss_defeated.connect(_on_boss_defeated)
		game.enemy_killed.connect(_on_enemy_killed)
	
	update_ui()

func update_ui():
	if not game:
		return
	if score_label:
		score_label.text = "Score: " + str(game.score)
	if lives_label:
		lives_label.text = "Lives: " + str(game.lives)
	if stars_label:
		var stars_text = "Stars: "
		for i in range(game.player_stars):
			stars_text += "★"
		stars_label.text = stars_text
	if level_label:
		level_label.text = "第 " + str(game.current_level) + " 关"
	update_enemy_count()
	if combo_label:
		combo_label.visible = false
	if boss_hp_bar:
		boss_hp_bar.visible = false

func update_enemy_count():
	if enemy_count_label and game:
		var killed = game.get_enemies_killed()
		var total = game.get_total_enemies()
		enemy_count_label.text = "Enemies: " + str(killed) + "/" + str(total)

func _on_score_updated(new_score: int):
	if score_label:
		score_label.text = "Score: " + str(new_score)

func _on_lives_updated(new_lives: int):
	if lives_label:
		lives_label.text = "Lives: " + str(new_lives)

func _on_stars_updated(new_stars: int):
	if stars_label:
		var stars_text = "Stars: "
		for i in range(new_stars):
			stars_text += "★"
		stars_label.text = stars_text

func _on_level_changed(new_level: int):
	if level_label:
		level_label.text = "第 " + str(new_level) + " 关"
	update_enemy_count()
	if combo_label:
		combo_label.visible = false
	if boss_hp_bar:
		boss_hp_bar.visible = false

func show_game_over():
	if game_over_label:
		game_over_label.visible = true
	if final_score_label and game:
		final_score_label.text = "Final Score: " + str(game.score)
		final_score_label.visible = true
	if restart_hint_label:
		restart_hint_label.text = "Press R to Restart | M for Menu"
		restart_hint_label.visible = true

func show_level_complete():
	if level_complete_label and game:
		level_complete_label.visible = true
		level_complete_label.text = "第 " + str(game.current_level) + " 关 完成！"

func hide_level_complete():
	if level_complete_label:
		level_complete_label.visible = false

func show_victory():
	if victory_label:
		victory_label.visible = true
		victory_label.text = "🎉 VICTORY! 🎉\nAll Levels Cleared!"
	if game_over_label:
		game_over_label.visible = true
		game_over_label.text = "YOU WIN!"
	if final_score_label and game:
		final_score_label.text = "Final Score: " + str(game.score)
		final_score_label.visible = true
	if restart_hint_label:
		restart_hint_label.text = "Press R to Play Again | M for Menu"

# ========== 连击显示 ==========

func _on_combo_updated(combo: int, multiplier: int):
	if not combo_label:
		return
	if combo >= 2:
		combo_label.visible = true
		combo_label.text = "🔥 连击 x" + str(combo) + "  (x" + str(multiplier) + " 分数)"
		# 脉冲动画
		var tween = create_tween()
		tween.tween_property(combo_label, "scale", Vector2(1.3, 1.3), 0.08)
		tween.tween_property(combo_label, "scale", Vector2(1.0, 1.0), 0.15)
	else:
		combo_label.visible = false

# ========== Boss 血条 ==========

func _on_boss_hp_updated(current_hp: int, max_hp: int):
	if not boss_hp_bar or not boss_hp_fill:
		return
	boss_hp_bar.visible = true
	var ratio = float(current_hp) / float(max_hp) if max_hp > 0 else 0.0
	boss_hp_fill.size = Vector2(496.0 * ratio, 24.0)
	
	# 血条颜色随阶段变化
	if ratio <= 0.25:
		boss_hp_fill.color = Color(1.0, 0.0, 0.0)  # 残血红
	elif ratio <= 0.5:
		boss_hp_fill.color = Color(1.0, 0.5, 0.0)  # 半血橙
	else:
		boss_hp_fill.color = Color(1.0, 0.1, 0.0)  # 正常红
	
	if boss_hp_label:
		boss_hp_label.text = "BOSS  [" + str(current_hp) + "/" + str(max_hp) + "]"

func _on_boss_defeated():
	if boss_hp_bar:
		boss_hp_bar.visible = false

func _on_enemy_killed(killed: int, total: int):
	if enemy_count_label:
		enemy_count_label.text = "Enemies: " + str(killed) + "/" + str(total)
		restart_hint_label.visible = true

func show_pause(paused: bool):
	if pause_label:
		pause_label.visible = paused

# ========== 升级面板 ==========

var upgrade_keys: Array = []
var upgrade_name_labels: Array = []
var upgrade_level_labels: Array = []
var upgrade_cost_labels: Array = []
var upgrade_panels: Array = []

func _collect_upgrade_nodes():
	if not upgrade_keys.is_empty():
		return
	upgrade_keys = ["firepower", "speed", "armor", "hp", "firerate"]
	for i in range(1, 6):
		var panel = get_node_or_null("../UpgradePanel/Upgrade" + str(i))
		upgrade_panels.append(panel)
		upgrade_name_labels.append(get_node_or_null("../UpgradePanel/Upgrade" + str(i) + "/NameLabel"))
		upgrade_level_labels.append(get_node_or_null("../UpgradePanel/Upgrade" + str(i) + "/LevelLabel"))
		upgrade_cost_labels.append(get_node_or_null("../UpgradePanel/Upgrade" + str(i) + "/CostLabel"))

func show_upgrade_panel():
	var panel = get_node_or_null("../UpgradePanel")
	if not panel or not game:
		return
	panel.visible = true
	_collect_upgrade_nodes()
	refresh_upgrade_panel()

func hide_upgrade_panel():
	var panel = get_node_or_null("../UpgradePanel")
	if panel:
		panel.visible = false

func refresh_upgrade_panel():
	if not game:
		return
	_collect_upgrade_nodes()
	
	var points_label = get_node_or_null("../UpgradePanel/PointsLabel")
	if points_label:
		points_label.text = "可用分数: " + str(game.score)
	
	for i in range(len(upgrade_keys)):
		var key = upgrade_keys[i]
		var level = game.get_upgrade_level(key)
		var cost = game.get_upgrade_cost(key)
		var can_afford = game.can_afford_upgrade(key)
		
		if upgrade_name_labels[i]:
			upgrade_name_labels[i].text = game.upgrade_names.get(key, key)
		if upgrade_level_labels[i]:
			if level >= 3:
				upgrade_level_labels[i].text = "MAX"
			else:
				upgrade_level_labels[i].text = "Lv." + str(level)
		if upgrade_cost_labels[i]:
			if cost < 0:
				upgrade_cost_labels[i].text = "已满级"
			else:
				upgrade_cost_labels[i].text = "费用: " + str(cost)
		
		# 根据是否可购买高亮
		if upgrade_panels[i]:
			if can_afford:
				upgrade_panels[i].color = Color(0.2, 0.4, 0.2, 0.8)
			elif cost < 0:
				upgrade_panels[i].color = Color(0.3, 0.3, 0.3, 0.5)
			else:
				upgrade_panels[i].color = Color(0.3, 0.2, 0.2, 0.8)

# ========== 建筑菜单 ==========

func show_build_menu():
	var menu = get_node_or_null("../BuildMenu")
	if menu:
		menu.visible = true
	refresh_build_menu(-1)

func hide_build_menu():
	var menu = get_node_or_null("../BuildMenu")
	if menu:
		menu.visible = false

func refresh_build_menu(selected: int):
	if not game:
		return
	for i in range(3):
		var panel = get_node_or_null("../BuildMenu/Build" + str(i + 1))
		var cost_label = get_node_or_null("../BuildMenu/Build" + str(i + 1) + "/CostLabel")
		if cost_label:
			cost_label.text = str(game.building_costs[i])
		if panel:
			var can_afford = game.score >= game.building_costs[i]
			if i == selected:
				panel.color = Color(0.3, 0.6, 0.3, 0.9)
			elif can_afford:
				panel.color = Color(0.2, 0.3, 0.5, 0.8)
			else:
				panel.color = Color(0.3, 0.2, 0.2, 0.6)
