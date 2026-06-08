extends PanelContainer

var cost_dict = {}

func _enter_tree() -> void:
	SignalBus.start_summary.connect(_on_start_summary)

func _on_start_summary():
	clear()
	sort_all()

func clear():
	cost_dict.clear()
	for child in %ObscureWordsVBox.get_children():
		child.queue_free()
	for child in %ObscurePointsVBox.get_children():
		child.queue_free()

func sort_all():
	fill_cost_dict()
	var sorted_words = get_words_by_cost()
	for word in sorted_words:
		var word_label = RichTextLabel.new()
		word_label.bbcode_enabled = true
		word_label.fit_content = true
		if word in GameState.found_words:
			
			word_label.text = "[color=green]" + word + "[/color]"
		else:
			word_label.text = word
		var point_label = Label.new()
		point_label.text = str(cost_dict[word])
		point_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		point_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		%ObscureWordsVBox.add_child(word_label)
		%ObscurePointsVBox.add_child(point_label)

func get_words_by_cost() -> Array:
	var keys = cost_dict.keys()
	keys.sort_custom(func(a, b):
		return cost_dict[a] > cost_dict[b]
	)
	return keys

func fill_cost_dict():
	cost_dict.clear()

	for word in GameState.board_data.paths_by_word:
		cost_dict[word] = GameDictionary.calculate_points(word)

func sort_letters(_summary_letters: Array):
	pass
