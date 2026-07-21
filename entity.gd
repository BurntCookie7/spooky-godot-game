extends CharacterBody3D
@onready var player: CharacterBody3D = $"../player"

const SPEED = 0.5

func _physics_process(delta: float) -> void:
	var direction = (player.position - position).normalized()
	
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	velocity.x = direction.x * SPEED
	velocity.z = direction.z * SPEED
	move_and_slide()
