extends PanelContainer

var leaderboard = []

func _enter_tree() -> void:
	SignalBus.start_leaderboard.connect(_on_start_leaderboard)
	SignalBus.start_summary.connect(_on_start_summary)
	SignalBus.tick.connect(_on_tick)

func _on_start_leaderboard() -> void:
	leaderboard.clear()
	%NextGameLabel.text = "Next Game in: " + str(MatchController.remaining_ticks)

func _on_tick(remaining_ticks):
	%NextGameLabel.text = "Next Game in: " + str(remaining_ticks)

@rpc("authority", "call_local")
func sync_leaderboard(peer_data):
	leaderboard.append(peer_data)
	leaderboard.sort_custom(func(a, b): return a.game_stats.score\
	+ GameState.calculate_bonus_points(a.game_stats.bonuses) > \
	b.game_stats.score + GameState.calculate_bonus_points(b.game_stats.bonuses))
	display_leaderboard()

@rpc("any_peer", "call_local", "reliable")
func request_score_posting(game_stats):
	if multiplayer.is_server():
		var sender = multiplayer.get_remote_sender_id()
		var peer_data = Multiplayer.peers[sender]
		peer_data["game_stats"] = game_stats
		sync_leaderboard.rpc(peer_data)

func display_leaderboard():
	clear_leaderboard()
	var count := 1
	#var tiebreak_count := 0
	#var prev_score := -1
	for player in leaderboard:
		var player_hbox = HBoxContainer.new()
		player_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		%LeaderboardVBox.add_child(player_hbox)
		
		var player_summary_hbox = HBoxContainer.new()
		player_summary_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		%LeaderboardVBox.add_child(player_summary_hbox)
		
		var rank_label = Label.new()
		rank_label.text = "    " + str(count)
		
		count += 1 # do some tiebreak magic here or something
		
		rank_label.add_theme_font_size_override("font_size", 24)
		rank_label.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_BEGIN
		
		var name_label = Label.new()
		name_label.text = player.username
		name_label.add_theme_font_size_override("font_size", 24)
		
		var score_label = Label.new()
		var score = player.game_stats.score + GameState.calculate_bonus_points(player.game_stats.bonuses)
		score_label.text = str(score) + "    "
		score_label.add_theme_font_size_override("font_size", 24)
		score_label.size_flags_horizontal = Control.SIZE_EXPAND | Control.SIZE_SHRINK_END
		
		player_hbox.add_child(rank_label)
		player_hbox.add_child(name_label)
		player_hbox.add_child(score_label)
		
		var total_words_label = RichTextLabel.new()
		total_words_label.bbcode_enabled = true
		total_words_label.fit_content = true
		total_words_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		total_words_label.add_theme_font_size_override("normalfont_size", 24)
		var bonus_string = ""
		if player.game_stats.bonuses == 1:
			bonus_string = " [color=green]*[/color]"
		elif player.game_stats.bonuses >= 2:
			bonus_string = " [color=yellow]*[/color][color=green]*[/color]"
		total_words_label.text = "Total Words: " + str(player.game_stats.total_words) + bonus_string + "    "
		
		var best_word_label = Label.new()
		var best_word = player.game_stats.best_word
		var best_word_score = str(player.game_stats.best_word_score)
		best_word_label.text = "Best word: " + best_word + " (" + best_word_score + " Points)"
		
		player_summary_hbox.add_child(total_words_label)
		player_summary_hbox.add_child(best_word_label)
		
		var tagline = RichTextLabel.new()
		tagline.fit_content = true
		tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tagline.bbcode_enabled = true
		tagline.text = player.tagline
		
		%LeaderboardVBox.add_child(tagline)
		%LeaderboardVBox.add_child(HSeparator.new())

func clear_leaderboard():
	for child in %LeaderboardVBox.get_children():
		child.queue_free()

func _on_start_summary():
	clear_leaderboard()
	var best_word := ""
	var best_word_points := 0
	for word in GameState.found_words:
		var p = GameDictionary.calculate_points(word)
		if p > best_word_points:
			best_word_points = p
			best_word = word
	var game_stats = {
		"score": GameState.points,
		"bonuses": GameState.bonuses,
		"total_words": GameState.num_found_words,
		"best_word": best_word,
		"best_word_score": best_word_points,
	}
	request_score_posting.rpc_id(1, game_stats)
	
