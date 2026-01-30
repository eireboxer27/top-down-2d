extends Node

## NODE REFERENCES
@onready var spawn_timer := $SpawnTimer


## VARIABLES
@export var spawn_interval := 5.0
var next_light_to_reveal := 0
var lights := []

func _ready() -> void:
	spawn_timer.wait_time = spawn_interval
	lights = get_tree().get_nodes_in_group("Light")
	for light in lights:
		
		# Disable all our light detector collisions
		light.player_detection_area.set_deferred("monitoring", false)
		light.player_detection_area.set_deferred("monitorable", false)
		light.light_detection_area.set_deferred("monitoring", false)
		light.light_detection_area.set_deferred("monitorable", false)
	spawn_timer.start()



func _on_spawn_timer_timeout() -> void:
	if next_light_to_reveal <= lights.size():
		var new_light = lights[next_light_to_reveal -1]
		new_light.show()
		
		# Enable collision for the light
		new_light.player_detection_area.set_deferred("monitoring", true)
		new_light.player_detection_area.set_deferred("monitorable", true)
		new_light.light_detection_area.set_deferred("monitoring", true)
		new_light.light_detection_area.set_deferred("monitorable", true)
		next_light_to_reveal += 1
		
	elif next_light_to_reveal > lights.size():
		spawn_timer.one_shot = true
