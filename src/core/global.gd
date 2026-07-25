extends Node

# ========== 全局游戏状态管理 ==========

var difficulty: int = 1  # 0=简单, 1=普通, 2=困难
var high_score: int = 0

# 难度配置表
var difficulty_config: Dictionary = {
	0: {
		"name": "简单",
		"lives": 5,
		"enemy_speed_mul": 0.7,
		"enemy_count_mul": 0.7,
		"spawn_interval_mul": 1.3,
		"score_mul": 0.8,
		"desc": "更多生命，敌人更弱"
	},
	1: {
		"name": "普通",
		"lives": 3,
		"enemy_speed_mul": 1.0,
		"enemy_count_mul": 1.0,
		"spawn_interval_mul": 1.0,
		"score_mul": 1.0,
		"desc": "标准游戏体验"
	},
	2: {
		"name": "困难",
		"lives": 2,
		"enemy_speed_mul": 1.3,
		"enemy_count_mul": 1.3,
		"spawn_interval_mul": 0.7,
		"score_mul": 1.5,
		"desc": "更少生命，敌人更强，高分挑战"
	}
}

func get_config() -> Dictionary:
	return difficulty_config.get(difficulty, difficulty_config[1])

func save_high_score():
	var score_file = "user://tank_battle_data.cfg"
	var config = ConfigFile.new()
	config.load(score_file)
	config.set_value("stats", "high_score", high_score)
	config.save(score_file)

func load_high_score() -> int:
	var score_file = "user://tank_battle_data.cfg"
	var config = ConfigFile.new()
	if config.load(score_file) == OK:
		high_score = config.get_value("stats", "high_score", 0)
	return high_score
