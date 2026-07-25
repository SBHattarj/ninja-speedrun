extends Node
class_name DramaticShowSpawner

@export
var DramaticShowPlaceholder: Node
@export
var threshold: int

func _ready() -> void:
	Signals.countdown_change.connect(_on_countdown_change)

func _on_countdown_change(value: int):
	if DramaticShowPlaceholder is not InstancePlaceholder: return
	if value >= threshold:
		return
	var ph: InstancePlaceholder = DramaticShowPlaceholder
	var label: DramaticShowAnimation = ph.create_instance()
	if value <= 0:
		label.text = "Too Slow"
		return
	label.text = str(value)
