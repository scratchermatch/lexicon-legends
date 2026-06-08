extends Control

var menues : Dictionary

func _enter_tree() -> void:
	SignalBus.start_game.connect(_on_start_game)
	SignalBus.start_summary.connect(_on_start_summary)
	SignalBus.start_leaderboard.connect(_on_start_leaderboard)
	SignalBus.tick.connect(_on_tick)

func _ready() -> void:
	menues = {
		"game": %GameMenu,
		"summary": %ScoreMenu,
		"leaderboard": %LeaderboardMenu,
	}
	
	switch_menu("game")

func switch_menu(menu_name: String) -> void:
	for menu in menues:
		menues[menu].visible = (menu_name == menu)

#region function_callbacks

func _on_start_game():
	switch_menu("game")

func _on_start_summary():
	switch_menu("summary")

func _on_start_leaderboard():
	switch_menu("leaderboard")

func _on_tick(remaining_ticks: int) -> void:
	%SummaryTimeLabel.text = "Leaderboard in: " + str(remaining_ticks)

#endregion function_callbacks
