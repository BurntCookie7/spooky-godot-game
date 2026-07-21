extends Camera3D
@onready var player: CharacterBody3D = $"../.."
@onready var head: Node3D = $".."

var SENSITIVITY = 1.0
var camera_anglev = 0.0
var mouse_locked = true
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass
	
func _physics_process(_delta: float) -> void:
	pass

func _input(event):
	if event is InputEventMouseMotion:
		if mouse_locked == true:
			player.rotate_y(deg_to_rad(-event.relative.x*SENSITIVITY))
			var changev = -event.relative.y*SENSITIVITY
			if camera_anglev + changev > -90 and camera_anglev + changev < 90:
				camera_anglev += changev
				head.rotate_x( deg_to_rad(changev))
			
	if Input.is_action_just_pressed("ui_cancel"):
		if mouse_locked == true:
			mouse_locked = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif mouse_locked == false:
			mouse_locked = true
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			
		
