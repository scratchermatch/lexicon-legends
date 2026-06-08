extends RichTextLabel



func _enter_tree() -> void:
	SignalBus.score_updated.connect(_on_score_updated)
	SignalBus.start_game.connect(_on_start_game)

func _on_score_updated(score):
	text = "Score: " + str(score + GameState.calculate_bonus_points(GameState.bonuses))

func _on_start_game():
	text = "Score: 0"
