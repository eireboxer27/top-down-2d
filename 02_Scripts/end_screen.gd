extends Node

## NODE REFERENCES

@onready var score_label := $Control/VBoxContainer/HBoxContainer/ScoreLabel


func _on_restart_button_pressed() -> void:
	GameManager.restart()


func _on_quit_button_pressed() -> void:
	GameManager.quit()
