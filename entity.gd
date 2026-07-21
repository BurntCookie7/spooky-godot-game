extends CharacterBody3D
@onready var player: CharacterBody3D = $"../CharacterBody3D"

const SPEED = 0.5

func _physics_process(delta: float) -> void:
	var direction = (player.position - position).normalized()
	velocity = direction * SPEED
	move_and_slide()
