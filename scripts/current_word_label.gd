extends Label


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	SignalBus.word_updated.connect(_on_word_updated)
	SignalBus.start_game.connect(_on_start_game)

func _on_word_updated(word):
	if word.strip_edges() != "":
		text = word
	else:
		text = ""

func _on_start_game():
	text = ""
