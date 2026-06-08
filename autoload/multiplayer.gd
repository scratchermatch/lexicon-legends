extends Node

var peers := {
	#id: [data]
}

var lobby

func _enter_tree() -> void:
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)

func host_game(port, max_clients) -> void:
	var peer = ENetMultiplayerPeer.new()
	peer.create_server(port, max_clients)
	multiplayer.multiplayer_peer = peer
	print("Server started on port ", port)
	
func join_game(ip: String, port: int):
	var peer = ENetMultiplayerPeer.new()
	peer.create_client(ip, port)
	multiplayer.multiplayer_peer = peer
	print("Connecting to ", ip, ":", port)

@rpc("any_peer")
func ping(msg: String):
	var sender = multiplayer.get_remote_sender_id()
	print("Ping received from ", sender, ": ", msg)
	if multiplayer.is_server():
		pong.rpc_id(sender, "Noted")

func test_send():
	ping.rpc_id(1, "Hello from client!")

@rpc("authority")
func pong(msg: String):
	print("Server says: ", msg)

func _on_connected_to_server():
	print("Successfully connected to server")
	test_send()

func _on_connection_failed():
	print("Failed to connect to server :(")
	
func _on_peer_connected(id: int):
	if !multiplayer.is_server():
		return
	peers[id] = []

@rpc("any_peer")
func request_join(username: String, tagline: String):
	if multiplayer.is_server():
		var sender = multiplayer.get_remote_sender_id()
		add_player(sender, username, tagline)

func add_player(id: int, username: String, tagline: String) -> void:
	if not multiplayer.is_server():
		return
	if username.strip_edges() == "":
		username = "Player " + str(id)
	if id == 1:
		username += " (👑 host 👑)"
	print("Player ", username, " has joined the lobby")
	peers[id] = {"username": username, "tagline": tagline}
	if lobby:
		lobby.sync_lobby.rpc(peers)
	else:
		Settings.receive_server_match_settings.rpc(Settings.match_settings)
		GameState.receive_server_board_data.rpc(GameState.board_data)
		MatchController.mid_game_join.rpc_id(id, MatchController.phase, MatchController.remaining_ticks)

func _on_peer_disconnected(id: int):
	if multiplayer.is_server():
		peers.erase(id)
		if lobby:
			lobby.sync_lobby.rpc(peers)
		else:
			print("Mid game joining currently not supported")
