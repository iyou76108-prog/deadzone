extends CharacterBody2D

@export var move_speed: float = 190.0
@export var player_color: Color = Color(0.66, 0.72, 0.62)

var is_local_player: bool = true


func _ready() -> void:
	queue_redraw()


func _physics_process(_delta: float) -> void:
	if not is_local_player:
		return

	var input_vector := Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
		"move_down"
	)
	velocity = input_vector * move_speed
	move_and_slide()
	queue_redraw()


func _draw() -> void:
	# Temporary readable placeholder until the first sprite sheet is added.
	draw_circle(Vector2(0, 3), 11.0, Color(0.015, 0.02, 0.02, 0.45))
	draw_circle(Vector2.ZERO, 9.0, player_color)
	draw_arc(Vector2.ZERO, 9.0, 0.0, TAU, 24, Color(0.12, 0.15, 0.13), 1.5)
	draw_circle(Vector2(0, -2), 3.0, Color(0.88, 0.82, 0.68))
