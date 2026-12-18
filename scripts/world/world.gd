extends Node2D

const PLAYER_SCENE: PackedScene = preload("res://scenes/player/player.tscn")

@onready var status_label: Label = %StatusLabel

var local_player: CharacterBody2D


func _ready() -> void:
	_spawn_local_player()
	_update_status()
	Network.status_changed.connect(_on_network_status_changed)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		_return_to_menu()


func _draw() -> void:
	# Temporary procedural ground while the first environment tileset is prepared.
	var ground_color := Color(0.105, 0.12, 0.11)
	var grid_color := Color(0.13, 0.15, 0.135, 0.55)
	draw_rect(Rect2(-4000, -4000, 8000, 8000), ground_color)

	var grid_size := 64
	for x in range(-2000, 2001, grid_size):
		draw_line(Vector2(x, -2000), Vector2(x, 2000), grid_color, 1.0)
	for y in range(-2000, 2001, grid_size):
		draw_line(Vector2(-2000, y), Vector2(2000, y), grid_color, 1.0)


func _spawn_local_player() -> void:
	local_player = PLAYER_SCENE.instantiate()
	local_player.name = "LocalPlayer"
	add_child(local_player)


func _update_status() -> void:
	var role := "ХОСТ" if multiplayer.is_server() else "КЛИЕНТ"
	status_label.text = "%s  |  ID: %s  |  WASD — движение  |  ESC — меню" % [
		role,
		multiplayer.get_unique_id()
	]


func _on_network_status_changed(message: String) -> void:
	status_label.text = message


func _return_to_menu() -> void:
	Network.close_session()
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
