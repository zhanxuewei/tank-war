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
	
	# 深色渐变背景
	var bg = ColorRect.new()
	bg.color = Color(0.03, 0.03, 0.08)
	bg.offset_left = 0
	bg.offset_top = 0
	bg.offset_right = 800
	bg.offset_bottom = 600
	add_child(bg)
	
	# 顶部光晕
	var glow_top = ColorRect.new()
	glow_top.color = Color(0.2, 0.1, 0.0, 0.15)
	glow_top.offset_left = 100
	glow_top.offset_top = 0
	glow_top.offset_right = 700
	glow_top.offset_bottom = 200
	add_child(glow_top)
	
	# 底部光晕
	var glow_bottom = ColorRect.new()
	glow_bottom.color = Color(0.0, 0.1, 0.2, 0.1)
	glow_bottom.offset_left = 200
	glow_bottom.offset_top = 400
	glow_bottom.offset_right = 600
	glow_bottom.offset_bottom = 600
	add_child(glow_bottom)
	
	# 网格背景（更淡）
	for x in range(0, 801, 50):
		var line = ColorRect.new()
		line.color = Color(0.12, 0.12, 0.18)
		line.size = Vector2(1, 600)
		line.position = Vector2(x, 0)
		add_child(line)
	for y in range(0, 601, 50):
		var line = ColorRect.new()
		line.color = Color(0.12, 0.12, 0.18)
		line.size = Vector2(800, 1)
		line.position = Vector2(0, y)
		add_child(line)
	
	# 标题背景装饰条
	var title_line = ColorRect.new()
	title_line.color = Color(1.0, 0.7, 0.2, 0.3)
	title_line.offset_left = 150
	title_line.offset_top = 155
	title_line.offset_right = 650
	title_line.offset_bottom = 157
	add_child(title_line)
	
	# 标题
	var title = Label.new()
	title.text = "坦 克 大 战"
	title.position = Vector2(100, 60)
	title.size = Vector2(600, 90)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.2))
	add_child(title)
	
	# 标题阴影
	var title_shadow = Label.new()
	title_shadow.text = "坦 克 大 战"
	title_shadow.position = Vector2(102, 62)
	title_shadow.size = Vector2(600, 90)
	title_shadow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_shadow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title_shadow.add_theme_font_size_override("font_size", 72)
	title_shadow.add_theme_color_override("font_color", Color(0.0, 0.0, 0.0, 0.5))
	add_child(title_shadow)
	
	# 副标题
	var subtitle = Label.new()
	subtitle.text = "⚔  TANK BATTLE  ⚔"
	subtitle.position = Vector2(200, 140)
	subtitle.size = Vector2(400, 25)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 16)
	subtitle.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	add_child(subtitle)
	
	# 坦克装饰 — 更精致的绘制
	# 车身
	var tank_body = ColorRect.new()
	tank_body.color = Color(0.15, 0.6, 0.15)
	tank_body.position = Vector2(350, 185)
	tank_body.size = Vector2(100, 65)
	add_child(tank_body)
	
	# 车身装饰线
	var tank_stripe = ColorRect.new()
	tank_stripe.color = Color(0.1, 0.4, 0.1)
	tank_stripe.position = Vector2(350, 215)
	tank_stripe.size = Vector2(100, 5)
	add_child(tank_stripe)
	
	# 履带
	for side_x in [345, 445]:
		var track = ColorRect.new()
		track.color = Color(0.15, 0.15, 0.15)
		track.position = Vector2(side_x, 185)
		track.size = Vector2(10, 65)
		add_child(track)
		# 履带纹路
		for i in range(3):
			var track_line = ColorRect.new()
			track_line.color = Color(0.3, 0.3, 0.3)
			track_line.position = Vector2(side_x + 2, 190 + i * 20)
			track_line.size = Vector2(6, 8)
			add_child(track_line)
	
	# 炮塔
	var turret = ColorRect.new()
	turret.color = Color(0.1, 0.5, 0.1)
	turret.position = Vector2(395, 195)
	turret.size = Vector2(40, 45)
	add_child(turret)
	
	# 炮塔圆顶
	var turret_dome = ColorRect.new()
	turret_dome.color = Color(0.2, 0.7, 0.2)
	turret_dome.position = Vector2(400, 200)
	turret_dome.size = Vector2(30, 30)
	add_child(turret_dome)
	
	# 炮管
	var cannon = ColorRect.new()
	cannon.color = Color(0.25, 0.25, 0.25)
	cannon.position = Vector2(435, 213)
	cannon.size = Vector2(45, 8)
	add_child(cannon)
	
	# 炮口
	var muzzle = ColorRect.new()
	muzzle.color = Color(0.4, 0.4, 0.4)
	muzzle.position = Vector2(475, 211)
	muzzle.size = Vector2(8, 12)
	add_child(muzzle)
	
	# 炮口火焰（装饰）
	var muzzle_flash = ColorRect.new()
	muzzle_flash.color = Color(1.0, 0.6, 0.0, 0.4)
	muzzle_flash.position = Vector2(480, 208)
	muzzle_flash.size = Vector2(12, 18)
	add_child(muzzle_flash)
	
	# 最高分面板
	var hs_bg = ColorRect.new()
	hs_bg.color = Color(0.1, 0.1, 0.15, 0.8)
	hs_bg.position = Vector2(260, 260)
	hs_bg.size = Vector2(280, 30)
	hs_bg.z_index = 0
	add_child(hs_bg)
	
	var hs_label = Label.new()
	hs_label.text = "🏆 最高分: " + str(Global.high_score)
	hs_label.position = Vector2(260, 260)
	hs_label.size = Vector2(280, 30)
	hs_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hs_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hs_label.add_theme_font_size_override("font_size", 16)
	hs_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	add_child(hs_label)
	
	# 按钮
	var start_btn = create_menu_button("开 始 游 戏", Vector2(250, 310), 28)
	add_child(start_btn)
	
	var diff_btn = create_menu_button("难 度 选 择", Vector2(250, 370), 22)
	add_child(diff_btn)
	
	var ctrl_btn = create_menu_button("操 作 说 明", Vector2(250, 420), 22)
	add_child(ctrl_btn)
	
	# 难度显示
	var diff_bg = ColorRect.new()
	diff_bg.color = Color(0.08, 0.08, 0.12, 0.6)
	diff_bg.position = Vector2(150, 470)
	diff_bg.size = Vector2(500, 25)
	diff_bg.z_index = 0
	add_child(diff_bg)
	
	var diff_label = Label.new()
	diff_label.name = "DiffLabel"
	var dc = Global.get_config()
	diff_label.text = "当前难度: " + dc["name"] + "  |  " + dc["desc"]
	diff_label.position = Vector2(150, 470)
	diff_label.size = Vector2(500, 25)
	diff_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	diff_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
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
	# 按钮边框
	var border = ColorRect.new()
	border.color = Color(0.6, 0.5, 0.2, 0.6)
	border.position = Vector2(pos.x - 2, pos.y - 2)
	border.size = Vector2(304, 49)
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(border)
	
	var container = ColorRect.new()
	container.color = Color(0.12, 0.12, 0.22, 0.95)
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
		border.color = Color(1.0, 0.8, 0.3, 0.8)
	)
	container.mouse_exited.connect(func():
		container.color = Color(0.12, 0.12, 0.22, 0.95)
		border.color = Color(0.6, 0.5, 0.2, 0.6)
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
	bg.color = Color(0.03, 0.03, 0.08)
	bg.offset_left = 0
	bg.offset_top = 0
	bg.offset_right = 800
	bg.offset_bottom = 600
	add_child(bg)
	
	# 光晕
	var glow = ColorRect.new()
	glow.color = Color(0.2, 0.1, 0.0, 0.12)
	glow.offset_left = 150
	glow.offset_top = 50
	glow.offset_right = 650
	glow.offset_bottom = 200
	add_child(glow)
	
	# 标题装饰
	var title_line = ColorRect.new()
	title_line.color = Color(1.0, 0.7, 0.2, 0.3)
	title_line.offset_left = 250
	title_line.offset_top = 133
	title_line.offset_right = 550
	title_line.offset_bottom = 135
	add_child(title_line)
	
	var title = Label.new()
	title.text = "选 择 难 度"
	title.position = Vector2(150, 60)
	title.size = Vector2(500, 70)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color(1.0, 0.75, 0.2))
	add_child(title)
	
	var difficulties = ["简单", "普通", "困难"]
	var y_start = 170
	for i in range(3):
		var dc = Global.difficulty_config[i]
		
		# 面板边框
		var panel_border = ColorRect.new()
		panel_border.color = Color(0.6, 0.5, 0.2, 0.4) if i == Global.difficulty else Color(0.2, 0.2, 0.2, 0.3)
		panel_border.position = Vector2(198, y_start + i * 80 - 2)
		panel_border.size = Vector2(404, 69)
		panel_border.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(panel_border)
		
		var panel = ColorRect.new()
		panel.color = Color(0.12, 0.12, 0.2, 0.9) if i != Global.difficulty else Color(0.15, 0.3, 0.15, 0.9)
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
				panel_border.color = Color(0.8, 0.7, 0.3, 0.5)
		)
		panel.mouse_exited.connect(func(idx=i):
			panel.color = Color(0.12, 0.12, 0.2, 0.9) if idx != Global.difficulty else Color(0.15, 0.3, 0.15, 0.9)
			panel_border.color = Color(0.6, 0.5, 0.2, 0.4) if idx == Global.difficulty else Color(0.2, 0.2, 0.2, 0.3)
		)
		panel.gui_input.connect(func(event, idx=i):
			if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
				Global.difficulty = idx
				show_difficulty_select()
		)
		
		add_child(panel)
	
	# 返回按钮
	var back_btn = create_menu_button("返 回", Vector2(250, 490), 22)
	add_child(back_btn)

func _unhandled_input(event: InputEvent):
	if event.is_action_pressed("ui_cancel") and state == "controls":
		build_menu()
		get_viewport().set_input_as_handled()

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
	
	# 返回按钮（固定在可见位置）
	if y + 20 > 520:
		y = 520
	var back_btn = create_menu_button("返回菜单", Vector2(250, y + 10), 22)
	add_child(back_btn)
	
	# ESC 返回提示
	var esc_hint = Label.new()
	esc_hint.text = "按 ESC 返回"
	esc_hint.position = Vector2(680, 570)
	esc_hint.size = Vector2(110, 20)
	esc_hint.add_theme_font_size_override("font_size", 12)
	esc_hint.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	add_child(esc_hint)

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
