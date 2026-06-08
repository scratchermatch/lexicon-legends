extends GridContainer

var state = INPUT_STATE.IDLE
enum INPUT_STATE {
	SELECTING,
	BLOCKED,
	IDLE
}

var letters := []
var used_letters := []

var current_word : String

func get_bonus() -> int:
	var bonus_count = INF
	for letter in letters:
		if letter.times_used < bonus_count:
			bonus_count = letter.times_used
	return bonus_count

func submit_word():
	if current_word.strip_edges() != "":
		SignalBus.word_finished.emit(current_word)
		var old_letters = used_letters.duplicate()
		if !GameDictionary.is_valid_word(current_word):
			pass
			set_letters_color(old_letters, Settings.COLOR_BAD, Settings.color_timeout)
		elif current_word in GameState.found_words:
			pass
			set_letters_color(old_letters, Settings.COLOR_OLD, Settings.color_timeout)
		else:
			set_letters_color(old_letters, Settings.COLOR_NEW, Settings.color_timeout)
			for letter in used_letters:
				letter.increment_times_used()
			GameState.found_words.append(current_word)
			var score = GameDictionary.calculate_points(current_word)
			GameState.points += score
			GameState.num_found_words += 1
			SignalBus.valid_word_submitted.emit(current_word)
			SignalBus.score_updated.emit(GameState.points)
			var new_bonus = get_bonus()
			if new_bonus > GameState.bonuses:
				GameState.bonuses = min(new_bonus, 2)
				SignalBus.bonus_updated.emit(GameState.bonuses)
		used_letters.clear()
		current_word = ""

func new_board():
	print("Constructing letter grid")
	clear_board()
	await get_tree().process_frame
	var board_size = GameState.board_data.board_size
	var board = GameState.board_data.board
	columns = board_size.y # Columns of THIS grid container
	for y in range(board_size.x):
		for x in range(board_size.y):
			var letter = preload("uid://b8rfu81pgh3n").instantiate()
			var letter_text = board[y][x]
			letter.set_letter(letter_text)
			letter.set_color(Settings.COLOR_DEFAULT)
			letter.board_pos = Vector2i(y, x)
			letter.grid = self
			add_child(letter)
			letters.append(letter)
	await get_tree().process_frame
	create_hitboxes()

func clear_board():
	for child in get_children():
		child.queue_free()
	letters.clear()
	used_letters.clear()
	SignalBus.board_cleared.emit()

func create_hitboxes():
	for letter in get_children():
		letter.create_hitbox()

func set_letters_color(letter_refs, color: Color, time = -1.0, timeout_color = Settings.COLOR_DEFAULT):
	for letter in letter_refs:
		if letter != null:
			letter.set_color(color, time, timeout_color)

func get_used_positions():
	var used_positions = []
	for letter in used_letters:
		used_positions.append(letter.board_pos)
	return used_positions

#region signal_callbacks

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			state = INPUT_STATE.SELECTING
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			state = INPUT_STATE.IDLE
			submit_word()

func _on_mouse_exited() -> void:
	if !get_rect().has_point(get_global_mouse_position()):
		state = INPUT_STATE.IDLE
		submit_word()

func _on_word_updated(_word):
	for letter in used_letters:
		letter.set_color(Settings.COLOR_USED)

func _on_start_game():
	new_board()


#endregion signal_callbacks

#region lifecycle

func _enter_tree() -> void:
	SignalBus.start_game.connect(_on_start_game)
	SignalBus.word_updated.connect(_on_word_updated)

#endregion lifecycle
