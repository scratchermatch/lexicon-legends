extends PanelContainer

var letter: String
var points: int
var times_used: int = 0
var board_pos: Vector2i

var color_timer: Timer
var exit_color: Color

var grid : GridContainer

func _ready() -> void:
	create_hitbox()
	color_timer = Timer.new()
	color_timer.one_shot = true
	color_timer.timeout.connect(_on_color_timer_timeout)
	add_child(color_timer)

func create_hitbox(): 
	for child in %Area.get_children():
		if child is Control:
			if child.mouse_entered.is_connected(_on_hitbox_mouse_entered):
				child.mouse_entered.disconnect(_on_hitbox_mouse_entered)
			child.queue_free()
	
	var letter_rect = %Area.get_rect()
	var side_length = letter_rect.size.x / sqrt(2.0)
	var offset = letter_rect.size.x / 2.0
	var hitbox = Control.new()
	hitbox.position = Vector2(offset, 0)
	hitbox.size = Vector2(side_length, side_length)
	hitbox.rotation_degrees = 45
	hitbox.mouse_filter = Control.MOUSE_FILTER_PASS
	hitbox.mouse_entered.connect(_on_hitbox_mouse_entered)
	%Area.add_child(hitbox)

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

func get_letter() -> String:
	return letter

func get_points() -> int:
	return points

func set_color(color: Color, time := -1.0, timeout_color := Settings.COLOR_DEFAULT) -> void:
	var style_box = StyleBoxFlat.new()
	style_box.bg_color = color
	add_theme_stylebox_override("panel", style_box)
	
	if time != -1.0:
		exit_color = timeout_color
		color_timer.start(time)
	else:
		if color_timer:
			color_timer.stop()

func increment_times_used():
	times_used += 1
	if times_used == 1:
		%TimesUsedLabel.text = "[color=green]*[/color] "
	elif times_used >= 2:
		%TimesUsedLabel.text = "[color=yellow]*[/color][color=green]*[/color] "

func _on_gui_input(event: InputEvent) -> void: # i.e. when clicked
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			grid.current_word = get_letter()
			grid.used_letters.append(self)
			grid.state = grid.INPUT_STATE.SELECTING
			grid.set_letters_color(grid.letters, Settings.COLOR_DEFAULT)
			SignalBus.word_updated.emit(grid.current_word)

func _on_hitbox_mouse_entered() -> void:
	if grid.state == grid.INPUT_STATE.SELECTING:
		if self not in grid.used_letters:
			grid.current_word += get_letter()
			grid.used_letters.append(self)
			SignalBus.word_updated.emit(grid.current_word)
		elif grid.used_letters.get(grid.used_letters.size() -2) == self:
			var old_letter = grid.used_letters.pop_back()
			old_letter.set_color(Settings.COLOR_DEFAULT)
			grid.current_word = grid.current_word.left(-1 * old_letter.get_letter().length())
			SignalBus.word_updated.emit(grid.current_word)
		elif self in grid.used_letters:
			grid.state = grid.INPUT_STATE.BLOCKED
	elif grid.state == grid.INPUT_STATE.BLOCKED:
		if grid.used_letters[-1] == self:
			grid.state = grid.INPUT_STATE.SELECTING
		else:
			grid.state = grid.INPUT_STATE.IDLE
			grid.submit_word()


func _on_resized() -> void:
	create_hitbox()

func _on_color_timer_timeout():
	set_color(exit_color)
