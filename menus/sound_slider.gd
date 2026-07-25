@tool
extends Slider

@export
var bus: StringName
var bus_id: int:
	get():
		return AudioServer.get_bus_index(bus)

func _validate_property(property: Dictionary) -> void:
	if property.name != "bus": return
	var busses: Array[String] = []
	busses.resize(AudioServer.get_bus_count())
	for i in range(len(busses)):
		busses[i] = AudioServer.get_bus_name(i)
	property.hint_string = ",".join(busses)
	property.hint = PROPERTY_HINT_ENUM

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Engine.is_editor_hint(): return
	var sound_level := AudioServer.get_bus_volume_linear(bus_id)
	value = sound_level*max_value/1.5
	value_changed.connect(_on_value_changed)

func _on_value_changed(value: float):
	if Engine.is_editor_hint(): return
	AudioServer.set_bus_volume_linear(bus_id, value/max_value*1.5)
	Signals.save_emit()
