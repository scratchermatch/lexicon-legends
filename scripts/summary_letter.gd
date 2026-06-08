extends PanelContainer

var letter: String
var points: int
var board_pos: Vector2i

func set_letter(s: String):
	s = s.strip_edges().to_upper()
	if s == "Q":
		s = "QU"
	%LetterLabel.text = s
	letter = s
	points = 0
	for l in s:
		points += GameDictionary.ALPHABET[l]
	%PointsLabel.text = str(points) + " "

func set_color(color: Color) -> void:
	var style_box = StyleBoxFlat.new()
	style_box.bg_color = color
	add_theme_stylebox_override("panel", style_box)

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		#Globals.selected_summary_letter = self
		pass
