extends Node

## NODE REFERENCES
@onready var coin_scene  = preload("res://01_Scenes/coin.tscn")
@onready var spawn_timer := $Timer


## VARIABLES
@export var spawn_interval := 1.0

func _ready() -> void:
	spawn_timer.wait_time = spawn_interval
	spawn_timer.start()


func _on_timer_timeout() -> void:
	var new_coin = coin_scene.instantiate()
	
	# Spawn the coins just inside the edge of the map
	var new_x = randi_range(16, 384)
	var new_y = randi_range(16, 224)
	new_coin.position = Vector2(new_x, new_y)
	add_child(new_coin)
