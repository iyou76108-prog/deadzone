extends Control

@onready var status_label: Label = %StatusLabel
@onready var address_input: LineEdit = %AddressInput
@onready var host_button: Button = %HostButton
@onready var join_button: Button = %JoinButton

const WORLD_SCENE: String = "res://scenes/world.tscn"


func _ready() -> void:
	host_button.pressed.connect(_on_host_pressed)
	join_button.pressed.connect(_on_join_pressed)
	Network.status_changed.connect(_on_network_status_changed)


func _on_host_pressed() -> void:
	var error := Network.create_server()
	if error == OK:
		_enter_world()


func _on_join_pressed() -> void:
	var error := Network.join_server(address_input.text)
	if error == OK:
		_enter_world()


func _on_network_status_changed(message: String) -> void:
	status_label.text = message


func _enter_world() -> void:
	get_tree().change_scene_to_file(WORLD_SCENE)
