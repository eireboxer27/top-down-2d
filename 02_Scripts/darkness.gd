extends Area2D

## NODE REFERENCES

var player := CharacterBody2D
@onready var scale_timer := $TimerScale


## VARIABLES

@export var speed := 50
@export var scaling_amount := 0.1
@export var scale_timer_time := 1.0

@export var max_scale := 5.0



func _ready() -> void:
	
	# Get a reference to the player
	# First get all nodes in the player group
	# Then get the first node, there should only be one as there is one player
	var players_group = get_tree().get_nodes_in_group("Player")
	player = players_group[0]
	
	# Set our scale time and start it
	scale_timer.wait_time = scale_timer_time
	scale_timer.start()

func _physics_process(delta: float) -> void:
	
	# Get direction to the player
	# Normalize it so it's always a value of 1
	# Allowing for consistent movement, no matter the distance from the player
	var direction = (player.position - position).normalized()
	position += direction * delta * speed

func _on_timer_scale_timeout() -> void:
	
	# Scale our darkness a little bit every timeout
	# Take our scale x value (could use Y as they will be uniform), this gives us a float
	# Add our scaling amount
	if scale.x < max_scale:
		var new_scale =  scale.x + scaling_amount
		# Make our scale this new value
		scale = Vector2(new_scale, new_scale)
		

		
	# If we are at the max scale, then turn off the timer
	# Set it to one shot, so once it triggers again, it'll turn off.
	elif scale.x >= max_scale:
		scale_timer.one_shot = true


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.in_darkness()

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		body.out_darkness()
