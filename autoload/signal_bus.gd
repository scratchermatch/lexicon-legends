extends Node

@warning_ignore_start("unused_signal")

signal word_finished(word) # Emitted after the user lets go of the current drag
signal word_updated(word) # Emitted when the currently selected word changes
signal valid_word_submitted(word) # duh
signal start_game # Emitted when the server authority requests a game start
signal start_summary # Emitted when the server authority requests summary start
signal start_leaderboard # Emitted when the server authority requests leaderboard start
signal board_cleared # Emitted when the letter tiles in LetterGrid are cleared
signal score_updated(score) # Emitted when the score changes for any reason
signal bonus_updated(bonus) # Emitted when the bonus changes for any reason
signal tick(ticks_remaining) # Emitted whenever the server sends a tick signal (usually every second)
signal mid_game_join_requested(ticks) # Emitted when requesting to join an in progress game
signal join_wait_tick(ticks_remaining) # Emitted every time a waiting player would receive a tick signal

@warning_ignore_restore("unused_signal")
