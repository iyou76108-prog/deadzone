extends Node

signal status_changed(message: String)
signal peer_joined(peer_id: int)
signal peer_left(peer_id: int)

const DEFAULT_PORT: int = 7000
const MAX_CLIENTS: int = 3

var peer: ENetMultiplayerPeer


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)


func create_server(port: int = DEFAULT_PORT) -> Error:
	close_session()

	peer = ENetMultiplayerPeer.new()
	var error: Error = peer.create_server(port, MAX_CLIENTS)
	if error != OK:
		status_changed.emit("Не удалось создать комнату (ошибка %s)." % error)
		return error

	multiplayer.multiplayer_peer = peer
	status_changed.emit("Комната создана. Ожидаем игроков...")
	return OK


func join_server(address: String, port: int = DEFAULT_PORT) -> Error:
	close_session()

	var clean_address := address.strip_edges()
	if clean_address.is_empty():
		status_changed.emit("Укажи IP-адрес хоста.")
		return ERR_INVALID_PARAMETER

	peer = ENetMultiplayerPeer.new()
	var error: Error = peer.create_client(clean_address, port)
	if error != OK:
		status_changed.emit("Не удалось начать подключение (ошибка %s)." % error)
		return error

	multiplayer.multiplayer_peer = peer
	status_changed.emit("Подключаемся к %s..." % clean_address)
	return OK


func close_session() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	peer = null


func _on_peer_connected(id: int) -> void:
	peer_joined.emit(id)
	status_changed.emit("Игрок %s подключился." % id)


func _on_peer_disconnected(id: int) -> void:
	peer_left.emit(id)
	status_changed.emit("Игрок %s отключился." % id)


func _on_connected_to_server() -> void:
	status_changed.emit("Подключение установлено.")


func _on_connection_failed() -> void:
	close_session()
	status_changed.emit("Не удалось подключиться к хосту.")


func _on_server_disconnected() -> void:
	close_session()
	status_changed.emit("Соединение с хостом потеряно.")
