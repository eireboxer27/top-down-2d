extends Node


func _on_start_button_pressed() -> void:
	GameManager.start_game()
	queue_free()
