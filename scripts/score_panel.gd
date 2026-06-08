extends PanelContainer

func _enter_tree() -> void:
	SignalBus.start_summary.connect(_on_start_summary)

func display_stats():
	var score = GameState.points + GameState.calculate_bonus_points(GameState.bonuses)
	var max_score = GameState.board_data.total_score
	var total_words = GameState.board_data.total_words
	var bonus_string = "Bonus: "
	var words_found = GameState.num_found_words
	if GameState.bonuses == 1:
		bonus_string += "[color=green]50 *[/color]"
	elif GameState.bonuses >= 2:
		bonus_string +=  "[color=yellow]100 * [/color][color=green]50 *[/color]"
	var total_word_length := 0
	for word in GameState.found_words:
		total_word_length += word.length()
	var average_length := 0.0
	var average_points_per_word := 0.0
	if words_found > 0:
		average_length = snappedf(float(total_word_length) / float(words_found), 0.01)
		average_points_per_word = snappedf(float(GameState.points) / float(words_found), 0.01)
	%SummaryScoreLabel.text = "[b]Score: " + str(score) + "[/b]"
	%StatsLabel.text = "Score: " + str(score) + " / " + str(max_score) + "\n"\
		+ "Words: " + str(words_found) + " / " + str(total_words)\
		+ "\n" + bonus_string + "\n" + "Average Length: " + str(average_length) + "\n"\
		+ "Average Points Per Word: " + str(average_points_per_word) + "\n"\
		+ "Board Type: " + GameState.board_type

func _on_start_summary():
	display_stats()
