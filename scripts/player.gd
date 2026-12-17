extends CharacterBody2D

signal changed

const RUN_SPEED := 285.0
const GROUND_ACCEL := 1900.0
const AIR_ACCEL := 1250.0
const FRICTION := 2100.0
const JUMP_VELOCITY := -455.0
const DASH_SPEED := 760.0
const DASH_DURATION := 0.17
const DASH_COOLDOWN := 0.42
const GRAVITY := 1250.0

var health := 100.0
var max_health := 100.0
var facing := 1
var coyote_timer := 0.0
var dash_timer := 0.0
var dash_cooldown := 0.0
var invulnerability_timer := 0.0
var swing_timer := 0.0
var ability_cooldown := 0.0
var ability_flash := 0.0
var hit_flash := 0.0
var animation_clock := 0.0
var attack_chain := 0
var attack_chain_timer := 0.0
var mutation_index := 0
var race_index := 0
var unlocked_mutations: Array[int] = [0]
var unlocked_races: Array[int] = [0]
var mutation_names := ["Shadow Claws", "Venom Gland", "Carapace Heart"]
var race_names := ["Unbound", "Elf", "Demon"]
var is_dashing := false
var is_dead := false

func _ready() -> void:
	add_to_group("player")
	var collision := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 14.0
	capsule.height = 62.0
	collision.shape = capsule
	collision.position = Vector2(0, -31)
	add_child(collision)
	var camera := Camera2D.new()
	camera.position = Vector2(0, -90)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	camera.limit_left = 0
	camera.limit_right = 2850
	camera.limit_top = 0
	camera.limit_bottom = 760
	camera.drag_horizontal_enabled = true
	camera.drag_vertical_enabled = false
	add_child(camera)
	queue_redraw()

func _physics_process(delta: float) -> void:
	if is_dead:
		return
	animation_clock += delta
	coyote_timer = 0.11 if is_on_floor() else maxf(0.0, coyote_timer - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	invulnerability_timer = maxf(0.0, invulnerability_timer - delta)
	swing_timer = maxf(0.0, swing_timer - delta)
	ability_cooldown = maxf(0.0, ability_cooldown - delta)
	ability_flash = maxf(0.0, ability_flash - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	attack_chain_timer = maxf(0.0, attack_chain_timer - delta)
	if attack_chain_timer <= 0.0:
		attack_chain = 0

	var axis := Input.get_axis("move_left", "move_right")
	if absf(axis) > 0.1 and not is_dashing:
		facing = 1 if axis > 0.0 else -1

	if Input.is_action_just_pressed("evolve"):
		_cycle_mutation()
	if Input.is_action_just_pressed("change_form"):
		_cycle_race()
	if Input.is_action_just_pressed("ability"):
		_use_ability()
	if Input.is_action_just_pressed("light_attack"):
		_attack(false)
	if Input.is_action_just_pressed("heavy_attack"):
		_attack(true)

	var jumped_this_frame := false
	if Input.is_action_just_pressed("jump"):
		if is_on_floor() or coyote_timer > 0.0:
			velocity.y = JUMP_VELOCITY
			coyote_timer = 0.0
			jumped_this_frame = true
		elif is_on_wall():
			velocity.y = JUMP_VELOCITY * 0.92
			velocity.x = -get_wall_normal().x * RUN_SPEED * 1.18
			facing = 1 if velocity.x > 0.0 else -1
			jumped_this_frame = true

	if Input.is_action_just_pressed("dash") and dash_cooldown <= 0.0:
		var dash_axis := Input.get_axis("move_left", "move_right")
		if absf(dash_axis) > 0.1:
			facing = 1 if dash_axis > 0.0 else -1
		is_dashing = true
		dash_timer = DASH_DURATION
		dash_cooldown = DASH_COOLDOWN
		velocity = Vector2(float(facing) * DASH_SPEED, 0.0)

	if is_dashing:
		dash_timer -= delta
		velocity = Vector2(float(facing) * DASH_SPEED, 0.0)
		if dash_timer <= 0.0 or is_on_wall():
			is_dashing = false
			velocity.x *= 0.42
	else:
		# A grounded jump is issued before move_and_slide(), so is_on_floor()
		# still reports the previous frame. Preserve the launch velocity here.
		if not is_on_floor() or jumped_this_frame:
			velocity.y += GRAVITY * delta
		else:
			velocity.y = maxf(velocity.y, 0.0)
		var target_speed := axis * RUN_SPEED
		var accel := GROUND_ACCEL if is_on_floor() else AIR_ACCEL
		if absf(axis) > 0.1:
			velocity.x = move_toward(velocity.x, target_speed, accel * delta)
		else:
			velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)

	if Input.is_action_just_released("jump") and velocity.y < -150.0:
		velocity.y *= 0.56

	move_and_slide()
	if global_position.y > 900.0:
		take_damage(20.0)
		global_position = Vector2(maxf(global_position.x, 100.0), 500.0)
		velocity = Vector2.ZERO
	queue_redraw()

func _attack(heavy: bool) -> void:
	var damage := 34.0 if heavy else 18.0
	var reach := 108.0 if heavy else 88.0
	if heavy:
		swing_timer = 0.27
		velocity.x += float(facing) * 95.0
	else:
		swing_timer = 0.19
		attack_chain = (attack_chain + 1) % 3
		attack_chain_timer = 0.48
		velocity.x += float(facing) * 28.0
	if mutation_index == 1:
		damage *= 1.12
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy) or not enemy.has_method("receive_hit"):
			continue
		var enemy_body := enemy as Node2D
		if enemy_body == null:
			continue
		var offset: Vector2 = enemy_body.global_position - global_position
		if absf(offset.x) <= reach and absf(offset.y) <= 86.0 and signf(offset.x) == float(facing):
			enemy.call("receive_hit", damage, Vector2(float(facing) * (430.0 if heavy else 280.0), -115.0))
	changed.emit()

func _use_ability() -> void:
	if ability_cooldown > 0.0:
		return
	ability_cooldown = 3.2
	ability_flash = 0.32
	match mutation_index:
		0:
			# Shadow Step: a short, invulnerable burst through danger.
			global_position.x += float(facing) * 118.0
			invulnerability_timer = maxf(invulnerability_timer, 0.34)
			velocity = Vector2(float(facing) * 240.0, minf(velocity.y, 0.0))
		1:
			# Venom Burst: a close-range pulse that staggers nearby foes.
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(enemy) and enemy.has_method("receive_hit"):
					var enemy_body := enemy as Node2D
					if enemy_body != null and global_position.distance_to(enemy_body.global_position) < 190.0:
						enemy.call("receive_hit", 28.0, Vector2(float(facing) * 360.0, -170.0))
		2:
			# Carapace Guard: a short defensive shell.
			invulnerability_timer = maxf(invulnerability_timer, 0.9)
	changed.emit()

func _cycle_mutation() -> void:
	if unlocked_mutations.size() <= 1:
		return
	var current_slot := unlocked_mutations.find(mutation_index)
	mutation_index = unlocked_mutations[(current_slot + 1) % unlocked_mutations.size()]
	changed.emit()

func _cycle_race() -> void:
	if unlocked_races.size() <= 1:
		return
	var current_slot := unlocked_races.find(race_index)
	race_index = unlocked_races[(current_slot + 1) % unlocked_races.size()]
	changed.emit()

func unlock_mutation(index: int) -> void:
	if index >= 0 and index < mutation_names.size() and not unlocked_mutations.has(index):
		unlocked_mutations.append(index)
		mutation_index = index
		changed.emit()

func unlock_race(index: int) -> void:
	if index >= 0 and index < race_names.size() and not unlocked_races.has(index):
		unlocked_races.append(index)
		race_index = index
		changed.emit()

func take_damage(amount: float) -> void:
	if invulnerability_timer > 0.0 or is_dead:
		return
	var actual_damage := amount * 0.72 if mutation_index == 2 else amount
	health = maxf(0.0, health - actual_damage)
	invulnerability_timer = 0.82
	hit_flash = 0.22
	velocity = Vector2(-float(facing) * 250.0, -215.0)
	if health <= 0.0:
		is_dead = true
		velocity = Vector2.ZERO
	changed.emit()

func heal(amount: float) -> void:
	health = minf(max_health, health + amount)
	changed.emit()

func _draw() -> void:
	var bob := sin(animation_clock * (13.0 if absf(velocity.x) > 35.0 else 2.8)) * (2.4 if is_on_floor() else 1.0)
	var lean := clampf(velocity.x / 650.0, -0.18, 0.18)
	draw_set_transform(Vector2(0, bob), lean, Vector2(float(facing), 1.0))
	var body := Color("171724")
	var armor := Color("343448")
	var glow := Color("b9a6ff")
	if mutation_index == 1:
		glow = Color("8cffb6")
	elif mutation_index == 2:
		glow = Color("ff8d91")
	if hit_flash > 0.0:
		body = Color("f0d9e1")
	if invulnerability_timer > 0.0 and int(animation_clock * 24.0) % 2 == 0:
		body.a = 0.55

	# Long mantle and tail: the silhouette remains recognizable across forms.
	draw_colored_polygon(PackedVector2Array([Vector2(-10, -24), Vector2(-27, -9), Vector2(-38, 17), Vector2(-24, 10), Vector2(-12, 27), Vector2(1, 7)]), Color("242236"))
	draw_colored_polygon(PackedVector2Array([Vector2(-8, -15), Vector2(-23, 1), Vector2(-18, 17), Vector2(-5, 7)]), glow.darkened(0.55))
	# Legs
	draw_colored_polygon(PackedVector2Array([Vector2(-9, -17), Vector2(-1, -14), Vector2(-3, 0), Vector2(-13, 0), Vector2(-17, -9)]), body)
	draw_colored_polygon(PackedVector2Array([Vector2(1, -16), Vector2(10, -17), Vector2(15, -3), Vector2(10, 1), Vector2(2, -4)]), armor)
	draw_line(Vector2(-14, -1), Vector2(-24, 2), Color("c8c1d9"), 3.0)
	draw_line(Vector2(9, -1), Vector2(20, 2), Color("c8c1d9"), 3.0)
	# Torso and shoulders
	draw_colored_polygon(PackedVector2Array([Vector2(-13, -43), Vector2(0, -48), Vector2(13, -42), Vector2(11, -19), Vector2(0, -12), Vector2(-12, -20)]), body)
	draw_colored_polygon(PackedVector2Array([Vector2(-13, -41), Vector2(-22, -34), Vector2(-15, -22), Vector2(-7, -27)]), armor)
	draw_colored_polygon(PackedVector2Array([Vector2(10, -43), Vector2(20, -37), Vector2(14, -25), Vector2(7, -29)]), armor)
	draw_line(Vector2(-3, -40), Vector2(5, -23), glow, 2.2)
	# Head
	draw_colored_polygon(PackedVector2Array([Vector2(-11, -54), Vector2(-8, -68), Vector2(1, -73), Vector2(12, -65), Vector2(12, -52), Vector2(2, -45), Vector2(-8, -49)]), body)
	# Crown horns / racial silhouette
	if race_index == 1:
		draw_colored_polygon(PackedVector2Array([Vector2(-8, -61), Vector2(-22, -72), Vector2(-7, -57)]), Color("d8c8e7"))
		draw_colored_polygon(PackedVector2Array([Vector2(8, -61), Vector2(25, -72), Vector2(9, -56)]), Color("d8c8e7"))
	elif race_index == 2:
		draw_colored_polygon(PackedVector2Array([Vector2(-8, -64), Vector2(-19, -88), Vector2(-2, -70)]), Color("6e293f"))
		draw_colored_polygon(PackedVector2Array([Vector2(8, -64), Vector2(21, -88), Vector2(3, -70)]), Color("6e293f"))
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(-7, -65), Vector2(-17, -83), Vector2(-4, -68)]), Color("8d82b2"))
		draw_colored_polygon(PackedVector2Array([Vector2(7, -65), Vector2(18, -85), Vector2(4, -68)]), Color("8d82b2"))
	# Eyes
	draw_circle(Vector2(5, -60), 3.2, glow)
	draw_circle(Vector2(5, -60), 1.2, Color.WHITE)
	# Mutation-specific details
	if mutation_index == 1:
		draw_colored_polygon(PackedVector2Array([Vector2(-13, -42), Vector2(-28, -51), Vector2(-24, -35)]), Color("426d5e"))
		draw_circle(Vector2(0, -31), 3.4, Color("8cffb6"))
	elif mutation_index == 2:
		draw_colored_polygon(PackedVector2Array([Vector2(-15, -44), Vector2(-25, -55), Vector2(-23, -38)]), Color("77394b"))
		draw_colored_polygon(PackedVector2Array([Vector2(10, -43), Vector2(25, -52), Vector2(19, -34)]), Color("77394b"))
	else:
		draw_line(Vector2(-9, -30), Vector2(10, -30), glow, 2.0)
	# Attack arc
	if swing_timer > 0.0:
		var alpha := clampf(swing_timer / 0.27, 0.0, 1.0)
		draw_arc(Vector2(22, -34), 43.0 if swing_timer > 0.20 else 34.0, -1.05, 1.1, 18, Color(glow.r, glow.g, glow.b, alpha), 5.0, true)
		draw_line(Vector2(15, -35), Vector2(58, -47), Color(1, 1, 1, alpha * 0.8), 2.0)
	# Ability aura
	if ability_flash > 0.0:
		draw_arc(Vector2(0, -34), 54.0 + (0.32 - ability_flash) * 75.0, 0.0, TAU, 36, Color(glow.r, glow.g, glow.b, ability_flash * 1.8), 3.0, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
