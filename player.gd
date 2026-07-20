extends CharacterBody3D
@onready var camera: Camera3D = $head/Camera3D
@onready var flashlight: SpotLight3D = $head/Camera3D/SpotLight3D
@onready var head: Node3D = $head

@export_group("headbob")
@export var headbob_frequency := 2.0
@export var headbob_amplitude := 0.04
var headbob_time := 0.0

const SPEED = 3.0
const JUMP_VELOCITY = 4.5
const TILT_AMOUNT = 0.05
const TILT_SPEED = 5.0

var DEFAULT_CAM_HEIGHT
var walking = false
var flashlight_on = false

func _ready() -> void:
	DEFAULT_CAM_HEIGHT = camera.transform.origin

func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta
	
	if Input.is_action_pressed("W") or Input.is_action_pressed("A") or Input.is_action_pressed("S") or Input.is_action_pressed("D"):
		walking = true
	else:
		walking = false
	
	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var input_dir := Input.get_vector("A", "D", "W", "S")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = clampf(direction.x * SPEED, -SPEED, SPEED)
		velocity.z = clampf(direction.z * SPEED, -SPEED, SPEED)
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		velocity.z = move_toward(velocity.z, 0, SPEED)
	
	handle_camera_tilt(input_dir, delta)
	handle_flashlght()
	move_and_slide()
	
	if walking == true:
		headbob_time += delta * velocity.length() * float(is_on_floor())
		camera.transform.origin = handle_viewbobbing(headbob_time) + DEFAULT_CAM_HEIGHT

	print(camera.transform.origin.y)
func handle_camera_tilt(input_dir, delta):
	var target_tilt := 0.0
	if input_dir.x > 0.0:
		target_tilt = -TILT_AMOUNT
	elif input_dir.x < 0.0:
		target_tilt = TILT_AMOUNT

	camera.rotation.z = lerp(camera.rotation.z, target_tilt, TILT_SPEED * delta)
	
func handle_viewbobbing(headbob_time):
	var headbob_position = Vector3.ZERO
	headbob_position.y = sin(headbob_time * headbob_frequency) * headbob_amplitude
	return headbob_position
		
		
func handle_flashlght():
	if Input.is_action_just_pressed("F"):
		if flashlight_on == false:
			flashlight.light_energy = 4.6
			flashlight_on = true
		elif flashlight_on == true:
			flashlight.light_energy = 0.0
			flashlight_on = false
		
