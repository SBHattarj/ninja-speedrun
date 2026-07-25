class_name PauseExitButton extends SelectableButton


func _on_select() -> void:
	Signals.unpause_emit()
