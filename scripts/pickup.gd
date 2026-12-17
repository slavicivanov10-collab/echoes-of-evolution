extends Area2D

signal collected(kind: String, label_text: String)

@export var kind := "mutation"
@export var label_text := "GENOME FRAGMENT"
var clock := 0.0

func _ready() -> void:
	var collision := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 25.0
	collision.shape = circle
	add_child(collision)
	body_entered.connect(_on_body_entered)
	queue_redraw()

func _process(delta: float) -> void:
	clock += delta
	queue_redraw()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		collected.emit(kind, label_text)
		queue_free()

func _draw() -> void:
	var pulse := 1.0 + sin(clock * 3.2) * 0.12
	var color := Color("b49aff")
	if kind == "race_elf":
		color = Color("a5e8bb")
	elif kind == "race_demon":
		color = Color("f07b91")
	draw_circle(Vector2.ZERO, 17.0 * pulse, Color(color.r, color.g, color.b, 0.12))
	draw_circle(Vector2.ZERO, 8.5 * pulse, color)
	draw_circle(Vector2(-2, -2), 3.0, Color.WHITE)
	draw_arc(Vector2.ZERO, 23.0 * pulse, 0.0, TAU, 30, Color(color.r, color.g, color.b, 0.72), 2.0)
