@tool
extends EditorScript

func _run():
	var input_dir = "res://assets/data/raw"
	var output_dir = "res://assets/data/words"

	DirAccess.make_dir_recursive_absolute(output_dir)

	var dir = DirAccess.open(input_dir)
	if dir == null:
		push_error("Cannot open input directory: " + input_dir)
		return

	dir.list_dir_begin()
	var file_name = dir.get_next()

	while file_name != "":
		if dir.current_is_dir():
			file_name = dir.get_next()
			continue

		if file_name.ends_with(".txt"):
			_convert_file(input_dir + "/" + file_name, output_dir)

		file_name = dir.get_next()

	dir.list_dir_end()

	print("Wordlist conversion complete.")

func _convert_file(source_path: String, output_dir: String):
	var file = FileAccess.open(source_path, FileAccess.READ)
	if file == null:
		push_error("Failed to open: " + source_path)
		return

	var words := PackedStringArray()

	while not file.eof_reached():
		var w = file.get_line().strip_edges().to_lower()
		if w != "":
			words.append(w)

	var res = WordArray.new()
	res.words = words

	var base_name = source_path.get_file().get_basename()
	var save_path = output_dir + "/" + base_name + ".res"

	var err = ResourceSaver.save(res, save_path)

	if err == OK:
		print("Saved:", save_path)
	else:
		push_error("Failed to save: " + save_path)
