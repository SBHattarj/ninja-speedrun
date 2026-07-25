class_name CheckpointButton extends SelectableButton

@export
var checkpoint_index: int = -1

func _on_select() -> void:
	if checkpoint_index < 0: return
	Signals.go_to_checkpoint_emit(checkpoint_index)
	Signals.unpause_emit()
