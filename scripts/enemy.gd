extends CharacterBody2D

var is_boss := false
var max_health := 70.0
var health := 70.0
var move_speed := 88.0
var attack_cooldown := 0.0
var hit_flash := 0.0
var local_clock := 0.0
var patrol_origin := 0.0
var patrol_direction := -1.0
var boss_name := "FAILED PROTOTYPE"

func configure(boss: bool = false) -> void:
	is_boss = boss
	max_health = 360.0 if boss else 78.0
	health = max_health
	move_speed = 118.0 if boss else 92.0
	if boss:
		boss_name = "FAILED PROTOTYPE"

func _ready() -> void:
	add_to_group("enemies")
	if is_boss:
		add_to_group("boss")
	patrol_origin = global_position.x
	var collision := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 22.0 if is_boss else 15.0
	capsule.height = 78.0 if is_boss else 50.0
	collision.shape = capsule
	collision.position = Vector2(0, -capsule.height * 0.5)
	add_child(collision)
	queue_redraw()

func _physics_process(delta: float) -> void:
	local_clock += delta
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	var gravity := 1250.0
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0.0
	var player_nodes := get_tree().get_nodes_in_group("player")
	if player_nodes.size() > 0:
		var player = player_nodes[0]
		var player_body := player as Node2D
		if is_instance_valid(player_body) and not bool(player.get("is_dead")):
			var dx: float = player_body.global_position.x - global_position.x
			var dy: float = absf(player_body.global_position.y - global_position.y)
			if absf(dx) < (460.0 if is_boss else 300.0) and dy < 110.0:
				if absf(dx) > (62.0 if is_boss else 49.0):
					velocity.x = signf(dx) * move_speed
				else:
					velocity.x = move_toward(velocity.x, 0.0, 1100.0 * delta)
					if attack_cooldown <= 0.0:
						attack_cooldown = 1.25 if is_boss else 1.65
						if player.has_method("take_damage"):
							player.call("take_damage", 19.0 if is_boss else 11.0)
			else:
				var patrol_span := 165.0 if is_boss else 105.0
				if global_position.x < patrol_origin - patrol_span:
					patrol_direction = 1.0
				elif global_position.x > patrol_origin + patrol_span:
					patrol_direction = -1.0
				velocity.x = patrol_direction * move_speed * 0.36
	move_and_slide()
	queue_redraw()

func receive_hit(damage: float, impulse: Vector2) -> void:
	health -= damage
	hit_flash = 0.13
	velocity = impulse
	if health <= 0.0:
		if is_boss:
			queue_free()
		else:
			queue_free()
	queue_redraw()

func _draw() -> void:
	var s := 1.45 if is_boss else 1.0
	draw_set_transform(Vector2(0, sin(local_clock * 4.0) * 1.5), 0.0, Vector2(s, s))
	var shell := Color("271f32") if hit_flash <= 0.0 else Color("ead5e9")
	var plate := Color("554056")
	var eye := Color("f18aaf") if is_boss else Color("a78cff")
	draw_colored_polygon(PackedVector2Array([Vector2(-18, -10), Vector2(-21, -37), Vector2(-9, -54), Vector2(12, -51), Vector2(22, -30), Vector2(15, -7), Vector2(2, 3), Vector2(-13, 0)]), shell)
	draw_colored_polygon(PackedVector2Array([Vector2(-15, -34), Vector2(-31, -49), Vector2(-25, -22)]), plate)
	draw_colored_polygon(PackedVector2Array([Vector2(12, -37), Vector2(31, -53), Vector2(22, -20)]), plate)
	draw_colored_polygon(PackedVector2Array([Vector2(-12, -12), Vector2(-22, 5), Vector2(-7, 1)]), plate)
	draw_colored_polygon(PackedVector2Array([Vector2(10, -12), Vector2(24, 4), Vector2(3, 1)]), plate)
	draw_circle(Vector2(8, -35), 4.0, eye)
	draw_circle(Vector2(8, -35), 1.5, Color.WHITE)
	draw_line(Vector2(-6, -14), Vector2(2, -5), Color("b9a7c9"), 2.0)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if is_boss:
		var ratio := clampf(health / max_health, 0.0, 1.0)
		draw_rect(Rect2(-47, -104, 94, 7), Color("100f18"))
		draw_rect(Rect2(-46, -103, 92.0 * ratio, 5), Color("df5a81"))
