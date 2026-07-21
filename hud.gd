extends Control
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var character_body_3d: CharacterBody3D = $"../../.."
@onready var battery_bar: TextureProgressBar = $TextureProgressBar

signal out_of_stamina
signal can_sprint_again
signal out_of_battery
signal full_battery

var refill_battery = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	if refill_battery == true:
		if battery_bar.value >= battery_bar.max_value:
			full_battery.emit()
			refill_battery = false
			battery_bar.tint_progress = Color("ffffffff")
			battery_bar.tint_under = Color("ffffffff")
		else:
			battery_bar.value += 0.1


func _on_character_body_3d_sprint_start() -> void:
	if progress_bar.value <= progress_bar.min_value:
		out_of_stamina.emit()
		change_color(Color("d1003eff"))
	else:
		progress_bar.value -= 0.2


func _on_player_sprint_stop() -> void:
	progress_bar.value += 0.1
	if progress_bar.value == progress_bar.max_value:
		can_sprint_again.emit()
		change_color(Color("4fb400"))
		
func change_color(new_color: Color):
	var stylebox = progress_bar.get_theme_stylebox("fill").duplicate()
	stylebox.bg_color = new_color
	progress_bar.add_theme_stylebox_override("fill", stylebox)


func _on_character_body_3d_flashlight_signal() -> void:
	if battery_bar.value > battery_bar.min_value:
		refill_battery = false
		battery_bar.value -= 0.01
		print("bar drained")
	elif battery_bar.value <= battery_bar.min_value:
		out_of_battery.emit()
		refill_battery = true
		battery_bar.tint_progress = Color("d1003eff")
		battery_bar.tint_under = Color("d1003eff")
