extends RichTextLabel

func _enter_tree() -> void:
	SignalBus.valid_word_submitted.connect(_on_valid_word_submitted)
	SignalBus.start_game.connect(_on_start_game)
	SignalBus.tick.connect(_on_tick)

func _on_valid_word_submitted(_word):
	sync_info_bar()

func set_info_bar(num_words: int, max_words: int, num_bonus: int, time_remaining: int):
	var bonus_text
	if num_bonus == 0:
		bonus_text = "Bonus:"
	elif num_bonus == 1:
		bonus_text = "Bonus: [color=green]50 *[/color]"
	elif num_bonus == 2:
		bonus_text = "Bonus: [color=yellow]100 *[/color] [color=green]50 *[/color]"
	else:
		bonus_text = "Bonus: ???                                                "
	text = "Words: " + str(num_words) + "/" + str(max_words) + "    "\
	+ "Time Remaining: " + format_time(time_remaining) + "    " + bonus_text

func format_time(seconds: int) -> String:
	var minutes = seconds / 60
	var remaining_seconds = seconds % 60
	return "%d:%02d" % [minutes, remaining_seconds]

func sync_info_bar():
	set_info_bar(GameState.num_found_words, GameState.board_data.total_words, GameState.bonuses, MatchController.remaining_ticks)

func _on_start_game():
	sync_info_bar()

func _on_tick(_remaining_ticks):
	sync_info_bar()
