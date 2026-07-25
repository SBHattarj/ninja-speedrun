@tool
class_name RangeResource extends Resource

@export
var min_value: float:
	set(val):
		if not Engine.is_editor_hint():
			min_value = val
			return
		if val > max_value:
			min_value = max_value
			return
		min_value = val

@export
var max_value: float:
	set(val):
		if not Engine.is_editor_hint():
			max_value = val
			return
		if val < min_value:
			max_value = min_value
			return
		max_value = val

func get_random_in_range() -> float:
	return randf_range(min_value, max_value)
