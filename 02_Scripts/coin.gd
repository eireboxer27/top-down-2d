extends Node2D

##NODE REFERENCES
@onready var particle_system := $GPUParticles2D
@onready var player_collision_area := $PlayerCollisionArea
@onready var sprite := $Sprite2D

## VARIABLES
@export var light_energy_reward := 0.05

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.





func _on_player_collision_area_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		body.coin_pickup(light_energy_reward)
		## Set off our particle system, then delete the coin
		# First hide everything except the particle system
		sprite.hide()
		
		# Then turn off collision for the coin, so the player does not trigger it multiple times
		# We use set deferred as it safely changes the value at the end of the physics step
		player_collision_area.set_deferred("monitoring", false)
		player_collision_area.set_deferred("monitorable", false)
		$PlayerCollisionArea/CollisionShape2D.set_deferred("disabled", true)
		
		# Turn on our particle system
		particle_system.emitting = true
		# Wait till it is finished
		await particle_system.finished
		# Then delete ourselves
		queue_free()
