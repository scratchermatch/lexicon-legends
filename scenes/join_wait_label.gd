extends Label

func _enter_tree() -> void:
	SignalBus.mid_game_join_requested.connect(_on_mid_game_join_requested)
	SignalBus.join_wait_tick.connect(_on_join_wait_tick)

func _on_mid_game_join_requested(ticks):
	text = "Joining Game in: " + str(ticks)

func _on_join_wait_tick(ticks):
	text = "Joining Game in: " + str(ticks)
