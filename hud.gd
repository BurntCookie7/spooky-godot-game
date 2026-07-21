extends Control
@onready var progress_bar: ProgressBar = $ProgressBar
@onready var character_body_3d: CharacterBody3D = $"../../.."

signal out_of_stamina
signal can_sprint_again

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_character_body_3d_sprint_start() -> void:
	if progress_bar.value <= 0:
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
