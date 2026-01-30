extends Node2D

## NODE REFERECES
@onready var light := $PointLight2D
@onready var particle_system := $GPUParticles2D
@onready var light_detection_area := $LightDetectionArea
@onready var player_detection_area := $PlayerDetectionArea


## VARIABLES
## How fast the light dims 
@export var light_falloff_speed := 1.0
## The normal energy of the light
@export var normal_light_energy := 2.0
## The size of our light
@export var light_scale := 0.5
## The energy of the initial flash once the light is turned on
@export var flash_light_energy := 4.0
## The rate at which the flash dims
@export var flash_light_falloff := 3

var player_in_light := false

## FUNCTIONS
func _ready() -> void:
	light.enabled = false
	light.energy = normal_light_energy
	light.scale = Vector2(light_scale,light_scale)
	
	# Tie the light detection area scale to the light scale
	light_detection_area.scale = light.scale


func _process(delta: float) -> void:
	
	## LIGHT DIMMING/FLASHING
	# If the light is turned on, then we dim
	if light.enabled == true:
		
		# If the energy is greater than our normal energy
		# i.e: If our light is set to flash, then we want to reduce that initial flash
		# faster than normal so it appears as a flash
		if light.energy > normal_light_energy:
			light.energy -= light_falloff_speed * flash_light_falloff * delta
			
	
		##LIGHT DIMMING
		#if light.energy > 0:
			#light.energy -= light_falloff_speed * delta
		# If the energy reaches 0, then turn off the light
		if light.energy <= 0:
			light.enabled = false
			particle_system.emitting = false
	
	
	## Reduce our light when the player is inside.
	# Effectively transferring our light energy to the player
	if player_in_light == true:
		# Reduce our light energy, scale and detection area
		light.energy -= light_falloff_speed * delta
		light_scale -= light_falloff_speed * delta
		light.scale = Vector2(light_scale, light_scale)
		light_detection_area.scale = Vector2(light_scale, light_scale)
		
		if light_scale <= 0.2:
			queue_free()

func _on_player_detection_area_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		## TURN ON OUR LIGHT
		if light.enabled == false:
			light.enabled = true
			# Set our energy to our flash energy amount
			# So we get that initial burst of light
			light.energy = flash_light_energy
			
			# Enable our particle system
			# And restart it, otherwise we have to wait for all particles to dissappear
			particle_system.emitting = true
			particle_system.restart()
			body.light_activated()
			# We tell the player they are in light, as the collider can't detect when already inside
			body.in_light()
			player_in_light = true

func _on_light_detection_area_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		if light.enabled == true:
			# If the player is inside the light source 
			# We want to slowly reduce the amount of light available
			body.in_light()
			player_in_light = true
		

func _on_light_detection_area_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		if light.enabled == true:
			body.outside_light()
			player_in_light = false
