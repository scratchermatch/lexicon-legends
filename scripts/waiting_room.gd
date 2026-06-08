extends PanelContainer

@rpc("authority", "call_local", "reliable")
func sync_lobby(peers):
	for child in %PlayerNameVBox.get_children():
		child.queue_free()
	for peer in peers:
		var label = Label.new()
		label.text = peers[peer]["username"]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 24)
		%PlayerNameVBox.add_child(label)
