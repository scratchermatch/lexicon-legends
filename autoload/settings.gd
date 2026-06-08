extends Node

var DEFAULT_PORT := 51234
var DEFAULT_PLAYER_MAX := 16

var COLOR_DEFAULT := Color(0x060573ff)
var COLOR_USED := Color(0, 0, 255)
var COLOR_OLD := Color(255, 234, 0.0, 1.0)
var COLOR_NEW := Color(0.0, 164, 0.0, 1.0)
var COLOR_BAD := Color(242, 0.0, 0.0, 1.0)

var color_timeout := 0.5

var custom_words_by_length := {
	3: PackedStringArray(["lol", "jew", "ufo"]),
	4: PackedStringArray(["jews", "lols", "mech", "chem", "soba", "cowe"]),
	5: PackedStringArray(["sobas", "gauss", "wisen", "mecha", "cowes", "gater"]),
	6: PackedStringArray(["tasker", "gaters",]),
	7: PackedStringArray(["skibidi", "taskers"]),
}

var board_size = Vector2i(4, 4)

var board_settings = {
	"required_high_score": 50,
	"required_words": 100,
	"required_usage_per_letter": 2,
}

var match_settings = {
	"game_time": 150,
	"summary_time": 30,
	"leaderboard_time": 30,
}

@rpc("authority", "call_remote", "reliable")
func receive_server_match_settings(settings):
	match_settings = settings
