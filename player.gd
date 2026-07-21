extends CharacterBody3D
@onready var camera: Camera3D = $head/Camera3D
@onready var head: Node3D = $head
@onready var flashlight: SpotLight3D = $head/Marker3D/MeshInstance3D/SpotLight3D

signal sprint_start
signal sprint_stop
signal flashlight_signal

@export_group("headbob")
@export var headbob_frequency := 2.0
@export var headbob_amplitude := 0.04
var headbob_time := 0.0

const JUMP_VELOCITY = 2.4
const TILT_AMOUNT = 0.05
const TILT_SPEED = 5.0

var SPEED = 1.0
var DEFAULT_CAM_HEIGHT
var walking = false
var flashlight_on = false
var sprinting = false
var can_sprint = true
var battery_full = true

func _ready() -> void:
	DEFAULT_CAM_HEIGHT = camera.transform.origin

func _unhandled_input(event: InputEvent) -> void:
	handle_flashlght()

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
	
	if flashlight_on == true:
		flashlight_signal.emit()
	
	handle_camera_tilt(input_dir, delta)
	handle_sprint()
	move_and_slide()
	
	if walking == true:
		headbob_time += delta * velocity.length() * float(is_on_floor())
		camera.transform.origin = handle_viewbobbing(headbob_time) + DEFAULT_CAM_HEIGHT
	#print(sprinting)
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
		
func handle_sprint():
	if Input.is_action_pressed("Shift") and can_sprint == true and walking == true:
		sprint_start.emit()
		#sprinting = true
		SPEED = 2.0
	else:
		sprinting = false
		SPEED = 1.0
		sprint_stop.emit()

func handle_flashlght():
	if Input.is_action_just_pressed("F") and battery_full == true:
		if flashlight_on == false:
			flashlight.light_energy = 4.6
			flashlight_on = true
			flashlight_signal.emit()
		elif flashlight_on == true:
			flashlight.light_energy = 0.0
			flashlight_on = false
		


func _on_control_out_of_stamina() -> void:
	SPEED = 1.0
	sprinting = false
	can_sprint = false


func _on_control_can_sprint_again() -> void:
	can_sprint = true


func _on_control_out_of_battery() -> void:
	battery_full = false
	flashlight_on = false
	flashlight.light_energy = 0.0

func _on_control_full_battery() -> void:
	battery_full = true
