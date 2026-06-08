extends Control

var menues : = {}

func _enter_tree() -> void:
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	SignalBus.mid_game_join_requested.connect(_on_mid_game_join_requested)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Multiplayer.lobby = %WaitingRoom
	menues = {
		"main": %Main,
		"multiplayer": %MultiplayerMain,
		"host": %HostMenu,
		"join": %JoinMenu,
		"game_config": %GameConfigMenu, 
		"wait": %WaitingRoom,
		"join_wait": %JoinWaitMenu,
		"patch": %PatchNotesMenu,
		"credits": %CreditsMenu,
	}
	switch_menu("main")

func switch_menu(menu_name: String) -> void:
	for menu in menues:
		menues[menu].visible = (menu_name == menu)

func _on_exit_button_pressed() -> void:
	get_tree().quit(0)

func _on_multiplayer_button_pressed() -> void:
	switch_menu("multiplayer")

func _on_singleplayer_button_pressed() -> void:
	%GameConfigMenu.came_from = "main"
	switch_menu("game_config")

func _on_host_button_pressed() -> void:
	%GameConfigMenu.came_from = "multiplayer"
	switch_menu("game_config")

func _on_join_button_pressed() -> void:
	%JoinMenu.came_from = "multiplayer"
	%JoinMenu.unlock_ip()
	switch_menu("join")

func _on_host_back_button_pressed() -> void:
	switch_menu("multiplayer")

func _on_start_hosted_game_button_pressed() -> void:
	%JoinMenu.came_from = "host"
	%JoinMenu.lock_ip(%HostIP.text, %Port.value)
	switch_menu("join")

func _on_join_back_button_pressed() -> void:
	switch_menu(%JoinMenu.came_from)

func _on_multiplayer_back_button_pressed() -> void:
	switch_menu("main")

func _on_config_back_button_pressed() -> void:
	switch_menu(%GameConfigMenu.came_from)

func _on_config_confirm_button_pressed() -> void:
	# Sync all the settings from the UI
	Settings.board_settings = {
		"required_high_score": %MinMaxScore.value,
		"required_words": %MinWords.value,
		"required_usage_per_letter": %MinUses.value,
	}
	Settings.match_settings = {
		"game_time": %GameTimer.value,
		"summary_time": %ResultsTimer.value,
		"leaderboard_time": %LeaderboardTimer.value,
	}
	var selected_size_id = %BoardSize.get_selected_id()
	if selected_size_id == 0:
		Settings.board_size = Vector2i(4, 4)
	elif selected_size_id == 1:
		Settings.board_size = Vector2i(5, 5)
	
	# Start generating the next board ASAP
	if not GameState.next_board_ready and not GameState.board_thread.is_started():
		GameState.board_thread.start(GameState._generate_next_board)
	if %GameConfigMenu.came_from == "main":
		# i.e. they selected singleplayer
		Multiplayer.host_game(Settings.DEFAULT_PORT, 1)
		Multiplayer.add_player(1, %Username.text, %Tagline.text.substr(0, 100).replace("\n", ""))
		await GameState.get_next_board()
		MatchController.switch_to_game_scene()
	else:
		switch_menu("host")

func _on_join_game_button_pressed() -> void:
	if %JoinMenu.came_from == "host":
		%WaitingRoomButtonHBox.visible = true
		Multiplayer.host_game(int(%Port.value), int(%MaxPlayers.value))
		switch_menu("wait")
		Multiplayer.add_player(1, %Username.text, %Tagline.text.substr(0, 100).replace("\n", ""))
	elif %JoinMenu.came_from == "multiplayer":
		%WaitingRoomButtonHBox.visible = false
		Multiplayer.join_game(%JoinIPAddress.text, int(%JoinPort.value))
	else:
		print("A grave error has occured")

func _on_connected_to_server():
	Multiplayer.request_join.rpc_id(1, %Username.text, %Tagline.text.substr(0, 100).replace("\n", ""))
	switch_menu("wait")

func _on_waiting_room_back_button_pressed() -> void:
	if multiplayer.is_server():
		multiplayer.multiplayer_peer = null
		Multiplayer.peers = {}
	switch_menu("join")

## This button ONLY appears for the host, so only they can press it
func _on_waiting_room_start_button_pressed() -> void:
	# can't hurt to check anyways I guess
	if not multiplayer.is_server():
		return
	# Send everyone the match timings
	Settings.receive_server_match_settings.rpc(Settings.match_settings)
	# Ensure board is generated, swap the variables, and start generating the next one
	GameState.get_next_board()
	# Send everyone the board
	GameState.receive_server_board_data.rpc(GameState.board_data)
	await get_tree().create_timer(3).timeout # wait for everyone to finish getting the data
	# Begin the game
	MatchController.switch_to_game_scene.rpc()

func _on_server_disconnected():
	print("Server Disconnected")
	multiplayer.multiplayer_peer = null
	if %WaitingRoom.visible:
		switch_menu("join")
		
func _on_mid_game_join_requested(_ticks):
	switch_menu("join_wait")

func _on_patch_notes_button_pressed() -> void:
	switch_menu("patch")

func _on_patch_back_button_pressed() -> void:
	switch_menu("main")

func _on_credits_button_pressed() -> void:
	switch_menu("credits")

func _on_credits_back_button_pressed() -> void:
	switch_menu("main")
