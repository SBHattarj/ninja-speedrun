class_name DramaticCheckpoint extends Node
var current_countdown: int = 0

@export
var dramatic_show_placeholder: Node

@export
var excelent_time_limit: int = 5
@export
var excelent_time_text: String = "Well Done"
@export
var normal_time_limit: int = 3
@export
var normal_time_text: String = "Good"
@export
var late_time_text: String = "Go Faster"

func _ready() -> void:
	Signals.checkpoint_reached.connect(_on_checkpoint_reached)
	Signals.countdown_change.connect(
		func (value: int):
			await get_tree().process_frame
			self.current_countdown=value
	)

func get_text() -> String:
	if current_countdown > excelent_time_limit+Core.timer_buffer*2:
		return excelent_time_text
	if current_countdown > normal_time_limit+Core.timer_buffer:
		return normal_time_text
	return late_time_text

func _on_checkpoint_reached(_new_timeout: int) -> void:
	if dramatic_show_placeholder is not InstancePlaceholder: return
	var placeholder: InstancePlaceholder = dramatic_show_placeholder
	var shower: DramaticShowAnimation = placeholder.create_instance()
	shower.text = get_text()
