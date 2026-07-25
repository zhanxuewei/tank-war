extends CanvasLayer

# ========== 主菜单 + 难度选择 ==========

var selected_difficulty: int = 1
var state: String = "menu"  # "menu" | "difficulty" | "controls"

@onready var Global = get_node("/root/Global")

func _ready():
	Global.load_high_score()
	build_menu()

func build_menu():
	# 清空
	for c in get_children():
		c.queue_free()
	await get_tree().process_frame
	
	state = "menu"
	
	# 背景
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.1)
	bg.offset_left = 0
	bg.offset_top = 0
	bg.offset_right = 800
	bg.offset_bottom = 600
	add_child(bg)
	
	# 网格背景
	for x in range(0, 801, 40):
		var line = ColorRect.new()
		line.color = Color(0.1, 0.1, 0.15)
		line.size = Vector2(1, 600)
		line.position = Vector2(x, 0)
		add_child(line)
	for y in range(0, 601, 40):
		var line = ColorRect.new()
		line.color = Color(0.1, 0.1, 0.15)
		line.size = Vector2(800, 1)
		line.position = Vector2(0, y)
		add_child(line)
	
	# 标题
	var title = Label.new()
	title.text = "坦 克 大 战"
	title.position = Vector2(100, 80)
	title.size = Vector2(600, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(1.0, 0.7, 0.2))
	add_child(title)
	
	# 副标题 /版本
	var subtitle = Label.new()
	subtitle.text = "TANK BATTLE"
	subtitle.position = Vector2(200, 145)
	subtitle.size = Vector2(400, 30)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 18)
	subtitle.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	add_child(subtitle)
	
	# 坦克装饰
	var tank_demo = ColorRect.new()
	tank_demo.color = Color(0.2, 0.8, 0.2)
	tank_demo.position = Vector2(360, 190)
	tank_demo.size = Vector2(80, 60)
	add_child(tank_demo)
	
	var turret_demo = ColorRect.new()
	turret_demo.color = Color(0.1, 0.6, 0.1)
	turret_demo.position = Vector2(400, 195)
	turret_demo.size = Vector2(50, 50)
	add_child(turret_demo)
	
	var cannon_demo = ColorRect.new()
	cannon_demo.color = Color(0.3, 0.3, 0.3)
	cannon_demo.position = Vector2(450, 215)
	cannon_demo.size = Vector2(40, 10)
	add_child(cannon_demo)
	
	# 最高分
	var hs_label = Label.new()
	hs_label.text = "最高分: " + str(Global.high_score)
	hs_label.position = Vector2(250, 260)
	hs_label.size = Vector2(300, 30)
	hs_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hs_label.add_theme_font_size_override("font_size", 16)
	hs_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.3))
	add_child(hs_label)
	
	# 按钮：开始游戏
	var start_btn = create_menu_button("开 始 游 戏", Vector2(250, 310), 28)
	add_child(start_btn)
	
	# 按钮：难度选择
	var diff_btn = create_menu_button("难度选择", Vector2(250, 370), 22)
	add_child(diff_btn)
	
	# 按钮：操作说明
	var ctrl_btn = create_menu_button("操作说明", Vector2(250, 420), 22)
	add_child(ctrl_btn)
	
	# 当前难度显示
	var diff_label = Label.new()
	diff_label.name = "DiffLabel"
	var dc = Global.get_config()
	diff_label.text = "当前难度: " + dc["name"] + "  |  " + dc["desc"]
	diff_label.position = Vector2(150, 470)
	diff_label.size = Vector2(500, 25)
	diff_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	diff_label.add_theme_font_size_override("font_size", 14)
	diff_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	add_child(diff_label)
	
	# 底部提示
	var bottom = Label.new()
	bottom.text = "Godot 4.7  |  Made with ❤️"
	bottom.position = Vector2(250, 560)
	bottom.size = Vector2(300, 20)
	bottom.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bottom.add_theme_font_size_override("font_size", 11)
	bottom.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4))
	add_child(bottom)

func create_menu_button(text: String, pos: Vector2, font_size: int) -> Node:
	var container = ColorRect.new()
	container.color = Color(0.15, 0.15, 0.25, 0.9)
	container.position = pos
	container.size = Vector2(300, 45)
	container.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var label = Label.new()
	label.text = text
	label.position = Vector2(0, 0)
	label.size = Vector2(300, 45)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
	container.add_child(label)
	
	# 悬停效果
	container.mouse_entered.connect(func():
		container.color = Color(0.25, 0.25, 0.4, 0.95)
	)
	container.mouse_exited.connect(func():
		container.color = Color(0.15, 0.15, 0.25, 0.9)
	)
	
	# 点击处理
	container.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			_on_button_click(text)
	)
	
	return container

func _on_button_click(text: String):
	match text:
		"开 始 游 戏":
			start_game()
		"难度选择":
			show_difficulty_select()
		"操作说明":
			show_controls()
		"简单", "普通", "困难":
			select_difficulty(text)
		"返 回":
			build_menu()
		"返回菜单":
			build_menu()

func show_difficulty_select():
	state = "difficulty"
	for c in get_children():
		c.queue_free()
	await get_tree().process_frame
	
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.1)
	bg.offset_left = 0
	bg.offset_top = 0
	bg.offset_right = 800
	bg.offset_bottom = 600
	add_child(bg)
	
	var title = Label.new()
	title.text = "选择难度"
	title.position = Vector2(150, 80)
	title.size = Vector2(500, 60)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(1.0, 0.7, 0.2))
	add_child(title)
	
	var difficulties = ["简单", "普通", "困难"]
	var y_start = 180
	for i in range(3):
		var dc = Global.difficulty_config[i]
		var panel = ColorRect.new()
		panel.color = Color(0.12, 0.12, 0.2, 0.9) if i != Global.difficulty else Color(0.2, 0.35, 0.2, 0.9)
		panel.position = Vector2(200, y_start + i * 80)
		panel.size = Vector2(400, 65)
		panel.mouse_filter = Control.MOUSE_FILTER_STOP
		
		var name_label = Label.new()
		name_label.text = dc["name"]
		name_label.position = Vector2(15, 5)
		name_label.size = Vector2(150, 30)
		name_label.add_theme_font_size_override("font_size", 24)
		name_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.3) if i == 2 else Color(1.0, 1.0, 1.0))
		panel.add_child(name_label)
		
		var desc_label = Label.new()
		desc_label.text = dc["desc"]
		desc_label.position = Vector2(15, 35)
		desc_label.size = Vector2(370, 25)
		desc_label.add_theme_font_size_override("font_size", 13)
		desc_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		panel.add_child(desc_label)
		
		if i == Global.difficulty:
			var check = Label.new()
			check.text = "✓ 当前"
			check.position = Vector2(300, 5)
			check.size = Vector2(85, 30)
			check.add_theme_font_size_override("font_size", 16)
			check.add_theme_color_override("font_color", Color(0.3, 1.0, 0.3))
			panel.add_child(check)
		
		panel.mouse_entered.connect(func(idx=i):
			if idx != Global.difficulty:
				panel.color = Color(0.2, 0.2, 0.35, 0.95)
		)
		panel.mouse_exited.connect(func(idx=i):
			panel.color = Color(0.12, 0.12, 0.2, 0.9) if idx != Global.difficulty else Color(0.2, 0.35, 0.2, 0.9)
		)
		panel.gui_input.connect(func(event, idx=i):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				Global.difficulty = idx
				show_difficulty_select()
		)
		
		add_child(panel)
	
	# 返回按钮
	var back_btn = create_menu_button("返 回", Vector2(250, 480), 22)
	add_child(back_btn)

func show_controls():
	state = "controls"
	for c in get_children():
		c.queue_free()
	await get_tree().process_frame
	
	var bg = ColorRect.new()
	bg.color = Color(0.05, 0.05, 0.1)
	bg.offset_left = 0
	bg.offset_top = 0
	bg.offset_right = 800
	bg.offset_bottom = 600
	add_child(bg)
	
	var title = Label.new()
	title.text = "操作说明"
	title.position = Vector2(150, 60)
	title.size = Vector2(500, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	title.add_theme_color_override("font_color", Color(1.0, 0.7, 0.2))
	add_child(title)
	
	var controls_info = [
		["W/A/S/D 或 方向键", "移动坦克"],
		["空格 / Enter", "射击"],
		["B", "打开/关闭建筑模式"],
		["建筑模式: 1/2/3", "选择炮塔/修复站/路障"],
		["建筑模式: 空格", "放置建筑"],
		["建筑模式: ESC", "退出建筑模式"],
		["ESC", "暂停游戏"],
		["R", "游戏结束后重新开始"],
		["过关后: 1-5", "选择升级项目"],
		["过关后: Enter/空格", "继续下一关"],
	]
	
	var y = 140
	for info in controls_info:
		var key_label = Label.new()
		key_label.text = info[0]
		key_label.position = Vector2(150, y)
		key_label.size = Vector2(280, 25)
		key_label.add_theme_font_size_override("font_size", 15)
		key_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
		add_child(key_label)
		
		var desc_label = Label.new()
		desc_label.text = info[1]
		desc_label.position = Vector2(440, y)
		desc_label.size = Vector2(250, 25)
		desc_label.add_theme_font_size_override("font_size", 15)
		desc_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
		add_child(desc_label)
		
		y += 35
	
	# 道具说明
	y += 15
	var pu_title = Label.new()
	pu_title.text = "道具说明"
	pu_title.position = Vector2(150, y)
	pu_title.size = Vector2(500, 30)
	pu_title.add_theme_font_size_override("font_size", 22)
	pu_title.add_theme_color_override("font_color", Color(1.0, 0.7, 0.2))
	add_child(pu_title)
	y += 35
	
	var powerups = [
		["★ 星星", "提升火力等级（最多3星）"],
		["● 护盾", "10秒内无敌"],
		["✱ 手雷", "消灭所有在场敌人"],
		["◎ 冰冻", "冻结敌人5秒"],
		["♥ 生命", "增加一条命"],
		["◆ 铁锹", "加固基地（变灰无敌）"],
	]
	
	for pu in powerups:
		var key_label = Label.new()
		key_label.text = pu[0]
		key_label.position = Vector2(180, y)
		key_label.size = Vector2(180, 22)
		key_label.add_theme_font_size_override("font_size", 14)
		key_label.add_theme_color_override("font_color", Color(0.5, 1.0, 0.5))
		add_child(key_label)
		
		var desc_label = Label.new()
		desc_label.text = pu[1]
		desc_label.position = Vector2(370, y)
		desc_label.size = Vector2(280, 22)
		desc_label.add_theme_font_size_override("font_size", 14)
		desc_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
		add_child(desc_label)
		
		y += 26
	
	# 返回按钮
	var back_btn = create_menu_button("返回菜单", Vector2(250, y + 20), 22)
	add_child(back_btn)

func select_difficulty(text: String):
	match text:
		"简单":
			Global.difficulty = 0
		"普通":
			Global.difficulty = 1
		"困难":
			Global.difficulty = 2
	build_menu()

func start_game():
	get_tree().change_scene_to_file("res://src/core/main.tscn")
