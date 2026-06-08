extends RichTextLabel


# Called when the node enters the scene tree for the first time.
func _enter_tree() -> void:
	SignalBus.valid_word_submitted.connect(_on_valid_word_submitted)
	SignalBus.bonus_updated.connect(_on_bonus_updated)
	SignalBus.board_cleared.connect(_on_board_cleared)

func _on_valid_word_submitted(word):
	text = text + "\n"+ str(GameDictionary.calculate_points(word)) + " - " + word

func _on_bonus_updated(bonus):
	if bonus == 1:
		text = text +  "\n[color=green]* Bonus: 50[/color]"
	elif bonus == 2:
		text = text +  "\n[color=yellow]*[/color][color=green]*[/color] [color=yellow]Bonus: 100[/color]"

func _on_board_cleared():
	text = "" # Could probably call from start_game instead?
