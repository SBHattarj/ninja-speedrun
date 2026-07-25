class_name DifficultySlider extends Slider


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	max_value = 2
	min_value = -1
	step = 1
	await get_tree().process_frame
	value = Core.timer_buffer

func _value_changed(new_value: float) -> void:
	Core.timer_buffer = floor(new_value)
