extends GridContainer

func _enter_tree() -> void:
	SignalBus.start_game.connect(_on_start_game)

func _on_start_game():
	clear_board()
	await get_tree().process_frame
	var board_size = GameState.board_data.board_size
	var board = GameState.board_data.board
	columns = board_size.y
	for row in board:
		for c in row:
			var letter = preload("uid://xn5sjo7ao83e").instantiate()
			letter.set_letter(c)
			letter.set_color(Settings.COLOR_DEFAULT)
			add_child(letter)

func clear_board():
	for child in get_children():
		child.queue_free()
