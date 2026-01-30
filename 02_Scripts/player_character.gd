extends CharacterBody2D

## NODE REFERENCES
@onready var light := $PointLight2D
@onready var particle_system := $GPUParticles2D
@onready var in_light_particle_system := $InLightGPUParticles2D
## VARIABLES

## Speed in pixels per second
@export_range (0,1000) var max_speed := 150.0
var current_speed := 0.0
@export var acceleration := 5.0

@export var boost_speed := 300
@export var boost_acceleration := 15.0
@export var is_boosting := false
@onready var boost_timer := $TimerBoost
@onready var boost_timer_cooldown := 3.0
@onready var can_boost := true

## Storing our light energy in a variable, then we assign it to the light node
@export var light_energy = 1.0 :
	# Use a setter to cap our light energy & scale
	set(value):
		if value >= max_light_energy:
			light_energy = max_light_energy
		if value < max_light_energy:
			light_energy = value
		
		# Check if we have the UI properly loaded first
		if GameManager.new_UI.light_bar:
			GameManager.new_UI.light_bar.value = light_energy
		if light_energy <= 0:
			GameManager.game_over()
@export var max_light_energy = 5.0
@export var light_falloff_speed := 1.0
@export var darkess_falloff_speed := 0.5
var in_dark := false
@export var light_scale = 1.0 :
	set(value):
		if value >= max_light_scale:
			light_scale = max_light_scale
		if value < max_light_scale:
			light_scale = value
@export var max_light_scale = 5.0

var in_light_source := false


## FUNCTIONS
func _ready() -> void:
	light.energy = light_energy
	light.enabled = true
	light.scale = Vector2(light_scale, light_scale)
	
	in_light_source = false
	
	boost_timer.wait_time = boost_timer_cooldown

	GameManager.new_UI.light_bar.max_value = max_light_energy
func _physics_process(_delta: float) -> void:
	get_player_input()
	move_and_slide()

func _process(delta: float) -> void:

	# We check if we are standing in light, if not then we can reduce our light energy
	if in_light_source == false:
		in_light_particle_system.emitting = false
		if light.energy > 0:
			if light.enabled == true:
				
				# Reduce our light energy
				light_energy -= light_falloff_speed * delta
				if in_dark == true:
					light_energy -= darkess_falloff_speed * delta
				light.energy = light_energy
				if light_scale > 0:
					# Reduce our light scale, so our circle of light gets smaller.
					light_scale -= light_falloff_speed * delta
					light.scale = Vector2(light_scale, light_scale)
		# Give a small buffer before we turn off the light
		# In case the player just about makes it to a light source before they lost all light
		if light_energy <= -0.1:
			light.enabled = false
	
	if in_light_source == true:
		in_light_particle_system.emitting = true
		
		light_energy += 0.5 * delta
		light.energy = light_energy
		light_scale += 0.5 * delta
		light.scale = Vector2(light_scale, light_scale)
		

func get_player_input() -> void:
	## THIS FUNCTIONS HANDLES CHANGING OUR VELOCITY FROM PLAYER INPUT
	## PLAYER MOVEMENT
	## Check our input and convert to a vector for whatever direction we are wanting to move to
	var vector := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	
	## ACCELERATION
	## Check if we have reached our max speed, if not, then we can accelerate
	if current_speed < max_speed:
		# We want to move normally, only if not boosting
		if is_boosting == false:
			current_speed += vector.length() * acceleration
			
	if current_speed > max_speed:
		if is_boosting == false:
			current_speed = lerp(current_speed, max_speed,0.03)
	
	## BOOST
	if Input.is_action_just_pressed("Boost"):
		if can_boost == true:
			is_boosting = true
			boost_timer.start()
			can_boost = false
			
	## We want to seperate out the is boosting check from the input check
	# Otherwise we could only boost on the frame we pressed the boost button
	if is_boosting == true:
		current_speed += vector.length() * boost_acceleration
		if current_speed >= boost_speed:
			current_speed = boost_speed
			is_boosting = false

	## Change our velocity
	velocity = vector * current_speed
	
	## RETURN SPEED TO 0 WHEN NOT MOVING
	if vector.length() == 0:
		current_speed -= acceleration
		if current_speed <= 0:
			current_speed = 0
	
## Called whenever we activate a light
func light_activated() -> void:
	# We add to the amount ratio, because if we updated the amount, the particle system restarts
	particle_system.amount_ratio += 0.01
	
## Called whenever we enter a light source
func in_light() -> void:
	in_light_source = true
	print("in light")

## Called whenever we exit a light source
func outside_light() -> void:
	in_light_source = false
	print("out light")

func in_darkness() -> void:
	in_dark = true

func out_darkness() -> void:
	in_dark = false

## Called whenever we pick up a coin
func coin_pickup(light_energy_reward) -> void:
	# Increase our light energy & scale a small amount
	print(light_energy)
	light_energy += light_energy_reward
	print(light_energy)
	light.energy = light_energy
	light_scale += light_energy_reward 
	light.scale = Vector2(light_scale, light_scale)
	
	particle_system.amount_ratio += 0.01
	
	GameManager.coin_pickup()

func _on_timer_boost_timeout() -> void:
	can_boost = true
