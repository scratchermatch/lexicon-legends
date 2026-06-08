extends Node

var server_timer: Timer
var remaining_ticks := 150
var ticks_until_join := -1

signal join_time

enum MatchPhase {
	LOBBY,
	PLAYING,
	SUMMARY,
	LEADERBOARD
}

var phase := MatchPhase.LOBBY

func _enter_tree() -> void:
	server_timer = Timer.new()
	server_timer.autostart = false
	server_timer.ignore_time_scale = true
	add_child(server_timer)
	if multiplayer.is_server():
		server_timer.timeout.connect(tick.rpc)


@rpc("authority", "call_local", "reliable")
func tick():
	if ticks_until_join > 1:
		ticks_until_join -= 1
		SignalBus.join_wait_tick.emit(ticks_until_join)
	elif ticks_until_join == 1:
		ticks_until_join = -1
		join_time.emit()
	else:
		remaining_ticks -= 1
		SignalBus.tick.emit(remaining_ticks)
	
		if remaining_ticks <= 0:
			if multiplayer.is_server():
				server_timer.stop()
			cycle_phase(phase)

func cycle_phase(previous_phase):
	match previous_phase:
		MatchPhase.LOBBY:
			phase = MatchPhase.PLAYING
			remaining_ticks = Settings.match_settings.game_time
			SignalBus.start_game.emit()
		MatchPhase.PLAYING:
			phase = MatchPhase.SUMMARY
			remaining_ticks = Settings.match_settings.summary_time
			SignalBus.start_summary.emit()
		MatchPhase.SUMMARY:
			if multiplayer.is_server():
				GameState.get_next_board()
				GameState.receive_server_board_data.rpc(GameState.board_data)
			phase = MatchPhase.LEADERBOARD
			remaining_ticks = Settings.match_settings.leaderboard_time
			SignalBus.start_leaderboard.emit()
		MatchPhase.LEADERBOARD:
			phase = MatchPhase.PLAYING
			remaining_ticks = Settings.match_settings.game_time
			SignalBus.start_game.emit()
	if multiplayer.is_server():
		server_timer.start(1.0)

@rpc("authority", "call_local", "reliable")
func switch_to_game_scene():
	print("Switching to game scene")
	get_tree().change_scene_to_file("res://scenes/game.tscn")
	await get_tree().scene_changed
	cycle_phase(phase)

## Assumes the peer has already had the relevant board data sent to it by the server
@rpc("authority", "call_remote", "reliable")
func mid_game_join(server_phase, ticks):
	match server_phase:
		MatchPhase.PLAYING:
			ticks_until_join = ticks + Settings.match_settings.summary_time + Settings.match_settings.leaderboard_time
		MatchPhase.SUMMARY:
			ticks_until_join = ticks + Settings.match_settings.leaderboard_time
		MatchPhase.LEADERBOARD:
			ticks_until_join = ticks
	join_time.connect(_on_join_time)
	SignalBus.mid_game_join_requested.emit(ticks)

func _on_join_time():
	switch_to_game_scene()
