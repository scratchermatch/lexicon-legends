extends Node

const ADJACENT_VECTORS = [
	Vector2i.DOWN,
	Vector2i.UP,
	Vector2i.LEFT,
	Vector2i.RIGHT,
	Vector2i.DOWN + Vector2i.LEFT,
	Vector2i.UP + Vector2i.LEFT,
	Vector2i.DOWN + Vector2i.RIGHT,
	Vector2i.UP + Vector2i.RIGHT,
]

## Returns all adjacent positions that are inside the board and not already used.
func get_valid_adjacent_positions(
	pos: Vector2i,
	used_positions: Array,
	board_size: Vector2i
) -> Array:
	var valid_positions := []
	var board_rect := Rect2i(Vector2i.ZERO, board_size)

	for adjacent_vector in ADJACENT_VECTORS:
		var new_pos = pos + adjacent_vector

		if board_rect.has_point(new_pos):
			if new_pos not in used_positions:
				valid_positions.append(new_pos)

	return valid_positions


## Converts a path of tile positions into a word.
## Supports digraphs and arbitrary multi-letter tiles.
func path_to_word(board: Array, path: Array) -> String:
	var word := ""

	for pos in path:
		word += board[pos.y][pos.x]

	return word


## Recursive DFS used to discover every valid word occurrence.
##
## Each occurrence stores:
## {
##     "word": String,
##     "path": Array[Vector2i]
## }
func calculate_words_from_letter(
	board,
	board_size: Vector2i,
	pos: Vector2i,
	trie_node,
	move_state: Array,
	occurrences: Array
) -> void:

	var letter = board[pos.y][pos.x].to_lower()

	if not trie_node.children.has(letter):
		return

	var next_node = trie_node.children[letter]

	var new_state := move_state.duplicate()
	new_state.append(pos)

	if next_node.is_end and new_state.size() >= 3:
		occurrences.append({
			"word": path_to_word(board, new_state),
			"path": new_state.duplicate()
		})

	if new_state.size() >= board_size.x * board_size.y:
		return

	for next_pos in get_valid_adjacent_positions(
		pos,
		new_state,
		board_size
	):
		calculate_words_from_letter(
			board,
			board_size,
			next_pos,
			next_node,
			new_state,
			occurrences
		)


## Creates a random board.
func generate_board(size: Vector2i) -> Array:
	var board := []

	for y in range(size.y):
		board.append([])

		for x in range(size.x):
			var letter = GameDictionary.ALPHABET.keys().pick_random()

			if letter == "Q":
				letter = "QU"

			board[y].append(letter)

	return board


## Builds solution metadata and lookup tables.
func build_solution_data(board: Array, occurrences: Array) -> Dictionary:
	var solution := {}
	var tile_index := {}
	var highest_scoring_word := ""
	var highest_scoring_word_score := 0
	var total_unique_score := 0
	var tile_usage := {}

	for y in range(board.size()):
		for x in range(board[0].size()):
			tile_usage[Vector2i(x, y)] = 0

	for occurrence in occurrences:
		var word: String = occurrence.word
		var path: Array = occurrence.path

		if not solution.has(word):
			solution[word] = []

			var score = GameDictionary.calculate_points(word)
			total_unique_score += score

			if score > highest_scoring_word_score:
				highest_scoring_word_score = score
				highest_scoring_word = word

		solution[word].append(path)

		for pos in path:
			tile_usage[pos] += 1

			if not tile_index.has(pos):
				tile_index[pos] = []

			if word not in tile_index[pos]:
				tile_index[pos].append(word)

	var metadata := {
		"total_words": solution.size(),
		"highest_scoring_word": highest_scoring_word,
		"highest_scoring_word_score": highest_scoring_word_score,
		"max_score_without_bonus": total_unique_score,
		"tile_usage": tile_usage
	}

	return {
		"solution": solution,
		"tile_index": tile_index,
		"metadata": metadata
	}


## Finds every valid word occurrence on the board.
func solve_board(board: Array, board_size: Vector2i) -> Dictionary:

	var occurrences := []

	for y in range(board_size.y):
		for x in range(board_size.x):

			calculate_words_from_letter(
				board,
				board_size,
				Vector2i(x, y),
				GameDictionary.trie_root,
				[],
				occurrences
			)

	return build_solution_data(board, occurrences)


## Validates a solved board against current generation settings.
func validate_solution(solution: Dictionary, settings: Dictionary) -> bool:

	var metadata = solution.metadata
	if metadata.total_words < settings.required_words:
		return false
	if metadata.highest_scoring_word_score < settings.required_high_score:
		return false
	var tile_usage = metadata.tile_usage
	for tile in tile_usage:
		if tile_usage[tile] < settings.required_usage_per_letter:
			return false
	return true


## Generates boards until one satisfies all requirements.
##
## Returns:
## {
##     "board": Array,
##     "solution": Dictionary
## }
func generate_valid_board(size: Vector2i, settings: Dictionary) -> Dictionary:
	var attempts := 0
	var board_is_valid = false
	var board
	var solution
	while not board_is_valid:
		attempts += 1
		board = generate_board(size)
		solution = solve_board(board, size)
		if validate_solution(solution, settings):
			print("Found valid board after ", attempts, " attempts")
			print(
				"Words: ",
				solution.metadata.total_words,
				" Highest Word: ",
				solution.metadata.highest_scoring_word,
				" (",
				solution.metadata.highest_scoring_word_score,
				")"
			)
			board_is_valid = true
	return {
		"board": board,
		"board_size": size,
		"paths_by_word": solution.solution,
		"words_by_tile": solution.tile_index,
		"total_words": solution.metadata.total_words,
		"best_word": solution.metadata.highest_scoring_word,
		"best_word_score": solution.metadata.highest_scoring_word_score,
		"tile_usage": solution.metadata.tile_usage,
		"total_score": solution.metadata.max_score_without_bonus,
	}


## Calculates maximum attainable score from all unique words.
func get_board_max_score(solution_data: Dictionary, include_bonus := true) -> int:
	var score := 0

	if include_bonus:
		score += 150

	for word in solution_data.solution.keys():
		score += GameDictionary.calculate_points(word)

	return score
