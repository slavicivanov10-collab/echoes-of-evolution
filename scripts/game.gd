extends Node2D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ENEMY_SCRIPT = preload("res://scripts/enemy.gd")
const PICKUP_SCRIPT = preload("res://scripts/pickup.gd")

var player
var hud_layer: CanvasLayer
var status_label: Label
var hint_label: Label
var stats_label: Label
var hp_bar: ProgressBar
var world_label: Label
var message_timer := 0.0
var restored_water := false
var boss_defeated := false
var alt_pressed := false
var world_width := 2850.0
var game_over_label: Label

func _ready() -> void:
	_setup_input()
	_build_world()
	_build_player()
	_build_enemies()
	_build_pickups()
	_build_hud()
	show_message("THE CRUCIBLE // CONTAINMENT FAILURE", 4.0)

func _setup_input() -> void:
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_left", KEY_LEFT)
	_add_key_action("move_right", KEY_D)
	_add_key_action("move_right", KEY_RIGHT)
	_add_key_action("jump", KEY_SPACE)
	_add_key_action("jump", KEY_W)
	_add_key_action("dash", KEY_SHIFT)
	_add_key_action("light_attack", KEY_J)
	_add_key_action("heavy_attack", KEY_K)
	_add_key_action("ability", KEY_F)
	_add_key_action("evolve", KEY_Q)
	_add_key_action("change_form", KEY_R)
	_add_key_action("interact", KEY_E)
	_add_key_action("restart", KEY_ENTER)

func _add_key_action(action_name: String, key: int) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var event := InputEventKey.new()
	event.physical_keycode = key
	if not InputMap.action_has_event(action_name, event):
		InputMap.action_add_event(action_name, event)

func _build_world() -> void:
	# Main floor and staggered platforms build a short movement/exploration route.
	_add_platform(Vector2(1425, 650), Vector2(2850, 100), Color("242331"))
	_add_platform(Vector2(405, 525), Vector2(205, 25), Color("393348"))
	_add_platform(Vector2(690, 435), Vector2(190, 25), Color("393348"))
	_add_platform(Vector2(980, 515), Vector2(225, 25), Color("393348"))
	_add_platform(Vector2(1270, 430), Vector2(205, 25), Color("393348"))
	_add_platform(Vector2(1560, 510), Vector2(220, 25), Color("393348"))
	_add_platform(Vector2(1835, 430), Vector2(190, 25), Color("393348"))
	_add_platform(Vector2(2250, 520), Vector2(260, 25), Color("393348"))
	_add_platform(Vector2(2520, 420), Vector2(180, 25), Color("393348"))
	_add_platform(Vector2(2820, 560), Vector2(80, 240), Color("242331"))
	_add_world_marker("THE CRUCIBLE", Vector2(80, 470))
	_add_world_marker("THE FORGOTTEN BORDER", Vector2(910, 370))
	_add_world_marker("CONTAMINATED SETTLEMENT", Vector2(1510, 365))
	_add_world_marker("THE FAILED CHAMBER", Vector2(2160, 390))
	queue_redraw()

func _add_platform(center: Vector2, size: Vector2, tint: Color) -> void:
	var body := StaticBody2D.new()
	body.position = center
	body.name = "Platform"
	add_child(body)
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	collision.shape = rectangle
	body.add_child(collision)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-size.x * 0.5, -size.y * 0.5), Vector2(size.x * 0.5, -size.y * 0.5),
		Vector2(size.x * 0.5, size.y * 0.5), Vector2(-size.x * 0.5, size.y * 0.5)
	])
	visual.color = tint
	body.add_child(visual)
	var edge := Line2D.new()
	edge.points = PackedVector2Array([Vector2(-size.x * 0.5, -size.y * 0.5), Vector2(size.x * 0.5, -size.y * 0.5)])
	edge.width = 3.0
	edge.default_color = Color("8f7eae")
	body.add_child(edge)

func _add_world_marker(text_value: String, at: Vector2) -> void:
	var label := Label.new()
	label.text = text_value
	label.position = at
	label.add_theme_color_override("font_color", Color("a49ab5"))
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_shadow_color", Color("0a0911"))
	label.add_theme_constant_override("shadow_offset_x", 2)
	label.add_theme_constant_override("shadow_offset_y", 2)
	add_child(label)

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(PLAYER_SCRIPT)
	player.name = "TheUnbound"
	player.position = Vector2(135, 600)
	add_child(player)
	player.changed.connect(_update_hud)

func _build_enemies() -> void:
	_add_enemy(Vector2(805, 600), false)
	_add_enemy(Vector2(1450, 600), false)
	_add_enemy(Vector2(2220, 600), true)

func _add_enemy(at: Vector2, boss: bool) -> void:
	var enemy := CharacterBody2D.new()
	enemy.set_script(ENEMY_SCRIPT)
	enemy.call("configure", boss)
	enemy.position = at
	add_child(enemy)

func _build_pickups() -> void:
	_add_pickup(Vector2(690, 360), "mutation", "VENOM GLAND GENOME")
	_add_pickup(Vector2(1280, 350), "race_elf", "ELVEN RACIAL IMPRINT")
	_add_pickup(Vector2(1920, 360), "race_demon", "DEMONIC RACIAL IMPRINT")
	_add_pickup(Vector2(2450, 355), "mutation_carapace", "CARAPACE HEART CORE")

func _add_pickup(at: Vector2, kind_value: String, text_value: String) -> void:
	var pickup := Area2D.new()
	pickup.set_script(PICKUP_SCRIPT)
	pickup.kind = kind_value
	pickup.label_text = text_value
	pickup.position = at
	add_child(pickup)
	pickup.collected.connect(_on_pickup_collected)

func _build_hud() -> void:
	hud_layer = CanvasLayer.new()
	add_child(hud_layer)
	var panel := PanelContainer.new()
	panel.position = Vector2(22, 18)
	panel.custom_minimum_size = Vector2(365, 112)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.05, 0.08, 0.88)
	style.border_color = Color("615574")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)
	hud_layer.add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 6)
	panel.add_child(box)
	var title := Label.new()
	title.text = "ECHOES OF EVOLUTION  /  PROTOTYPE 01"
	title.add_theme_color_override("font_color", Color("d6c8eb"))
	title.add_theme_font_size_override("font_size", 14)
	box.add_child(title)
	hp_bar = ProgressBar.new()
	hp_bar.custom_minimum_size = Vector2(325, 13)
	hp_bar.max_value = 100.0
	hp_bar.value = 100.0
	hp_bar.show_percentage = false
	var hp_bg := StyleBoxFlat.new()
	hp_bg.bg_color = Color("241c2a")
	hp_bg.set_corner_radius_all(4)
	hp_bar.add_theme_stylebox_override("background", hp_bg)
	var hp_fill := StyleBoxFlat.new()
	hp_fill.bg_color = Color("bb668b")
	hp_fill.set_corner_radius_all(4)
	hp_bar.add_theme_stylebox_override("fill", hp_fill)
	box.add_child(hp_bar)
	stats_label = Label.new()
	stats_label.add_theme_font_size_override("font_size", 13)
	stats_label.add_theme_color_override("font_color", Color("c3bacd"))
	box.add_child(stats_label)
	status_label = Label.new()
	status_label.position = Vector2(420, 24)
	status_label.size = Vector2(440, 50)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 19)
	status_label.add_theme_color_override("font_color", Color("e5d9f5"))
	status_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
	status_label.add_theme_constant_override("shadow_offset_x", 2)
	status_label.add_theme_constant_override("shadow_offset_y", 2)
	hud_layer.add_child(status_label)
	hint_label = Label.new()
	hint_label.position = Vector2(22, 660)
	hint_label.size = Vector2(1235, 32)
	hint_label.add_theme_font_size_override("font_size", 14)
	hint_label.add_theme_color_override("font_color", Color("c5bbd4"))
	hud_layer.add_child(hint_label)
	game_over_label = Label.new()
	game_over_label.position = Vector2(350, 250)
	game_over_label.size = Vector2(580, 160)
	game_over_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_over_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	game_over_label.add_theme_font_size_override("font_size", 30)
	game_over_label.add_theme_color_override("font_color", Color("f0d9e8"))
	game_over_label.visible = false
	hud_layer.add_child(game_over_label)
	_update_hud()

func _update_hud() -> void:
	if not is_instance_valid(player) or not is_instance_valid(stats_label):
		return
	hp_bar.value = player.health
	var mutation_name: String = player.mutation_names[player.mutation_index]
	var race_name: String = player.race_names[player.race_index]
	var eco := "RECOVERING" if restored_water else "DEGRADED"
	stats_label.text = "HP %d/%d   |   MUTATION: %s\nFORM: %s   |   WATERWAY: %s" % [int(player.health), int(player.max_health), mutation_name.to_upper(), race_name.to_upper(), eco]
	if player.is_dead:
		game_over_label.visible = true
		game_over_label.text = "THE EXPERIMENT FALTERS\nPress ENTER to restart"

func show_message(text_value: String, seconds: float = 2.5) -> void:
	if is_instance_valid(status_label):
		status_label.text = text_value
		message_timer = seconds

func _on_pickup_collected(kind: String, label_text: String) -> void:
	match kind:
		"mutation":
			player.unlock_mutation(1)
			player.heal(12.0)
		"race_elf":
			player.unlock_race(1)
		"race_demon":
			player.unlock_race(2)
		"mutation_carapace":
			player.unlock_mutation(2)
	show_message("ACQUIRED // " + label_text, 3.0)
	_update_hud()

func _process(delta: float) -> void:
	message_timer = maxf(0.0, message_timer - delta)
	if message_timer <= 0.0 and is_instance_valid(status_label):
		status_label.text = ""
	if not is_instance_valid(player):
		return
	if player.is_dead:
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
		return
	if player.global_position.distance_to(Vector2(1660, 600)) < 115.0 and not restored_water:
		hint_label.text = "E  //  RESTORE THE CONTAMINATED WATER CONDUIT"
		if Input.is_action_just_pressed("interact"):
			restored_water = true
			show_message("WATER FLOW RESTORED // LOCAL ECOLOGY IMPROVING", 4.0)
			_update_hud()
			queue_redraw()
	elif player.global_position.distance_to(Vector2(1660, 600)) < 115.0 and restored_water:
		hint_label.text = "THE WATERWAY IS RUNNING CLEAN AGAIN"
	else:
		hint_label.text = "A/D MOVE  ·  SPACE JUMP  ·  SHIFT DASH  ·  J/K ATTACK  ·  F ABILITY  ·  Q EVOLVE  ·  R FORM  ·  E INTERACT"
	if not boss_defeated and get_tree().get_nodes_in_group("boss").is_empty():
		boss_defeated = true
		show_message("FAILED PROTOTYPE DEFEATED // THE CHAMBER FALLS SILENT", 4.0)

func _draw() -> void:
	# Atmospheric layered background; all art is drawn procedurally so the project is self-contained.
	draw_rect(Rect2(0, 0, world_width, 760), Color("11111d"))
	for i in range(46):
		var x := float((i * 137) % int(world_width))
		var y := float(35 + (i * 71) % 330)
		draw_circle(Vector2(x, y), 1.0 + float(i % 3) * 0.45, Color(0.68, 0.63, 0.82, 0.28))
	# Distant broken towers.
	for i in range(11):
		var x := float(i * 285 + 80)
		var h := float(150 + (i * 47) % 150)
		draw_colored_polygon(PackedVector2Array([Vector2(x, 565), Vector2(x + 22, 565 - h), Vector2(x + 48, 565)]), Color("1b1a2a"))
		draw_line(Vector2(x + 22, 565 - h), Vector2(x + 22, 565 - h + 55), Color(0.55, 0.48, 0.68, 0.12), 2.0)
	# Ruined laboratory arches near the starting area.
	for i in range(4):
		var x := float(105 + i * 115)
		draw_arc(Vector2(x, 600), 58.0, PI, TAU, 26, Color("51435f"), 7.0)
		draw_line(Vector2(x - 58, 600), Vector2(x - 58, 510), Color("51435f"), 7.0)
		draw_line(Vector2(x + 58, 600), Vector2(x + 58, 510), Color("51435f"), 7.0)
	# Toxic channel / restored water.
	var water_color := Color("3c9f9b", 0.46) if restored_water else Color("9a4d76", 0.38)
	draw_rect(Rect2(1500, 605, 345, 34), water_color)
	for i in range(14):
		var wx := 1515.0 + float(i) * 24.0
		draw_line(Vector2(wx, 613 + sin(float(i) + Time.get_ticks_msec() * 0.002) * 3.0), Vector2(wx + 13, 613), Color(0.72, 0.87, 0.84, 0.36), 2.0)
	# Organic roots and cracked growth around the settlement.
	for i in range(12):
		var x := 1430.0 + float(i) * 37.0
		draw_line(Vector2(x, 600), Vector2(x - 18.0, 572.0 - float(i % 3) * 7.0), Color("4b344d"), 3.0)
	# The conduit console.
	draw_rect(Rect2(1635, 535, 50, 65), Color("292436"))
	draw_rect(Rect2(1644, 546, 32, 22), Color("527e78") if restored_water else Color("a14b77"))
	draw_circle(Vector2(1660, 558), 5.0, Color("b4f0dc") if restored_water else Color("f0a5c6"))
