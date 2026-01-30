extends Node

@onready var main_game := preload("res://01_Scenes/MainGame.tscn")
@onready var UI := preload("res://01_Scenes/ui.tscn")
@onready var end_screen := preload("res://01_Scenes/end_screen.tscn")

# Declare our game elements as global variable
var new_UI = Node
var new_game = Node
var score := 0
var new_end_screen = Node

func start_game() -> void:
	
	score = 0
	
	new_UI = UI.instantiate()
	get_tree().root.add_child(new_UI)
	new_UI.score_label.text = str(score)
	
	new_game = main_game.instantiate()
	get_tree().root.add_child(new_game)

func coin_pickup() -> void:
	score += 1
	new_UI.score_label.text = str(score)

func game_over() -> void:
	
	# Pause our game
	new_game.set_process_mode(4)
	
	# Add our end screen
	new_end_screen = end_screen.instantiate()
	get_tree().root.add_child(new_end_screen)
	new_end_screen.score_label.text = str(score)

	
	# Delete our game & UI
	new_game.queue_free()
	new_UI.queue_free()

func restart() -> void:
	new_end_screen.queue_free()
	start_game()

func quit() -> void:
	get_tree().quit()
