class_name RestartButton extends SelectableButton

@export
var dont_open_main_menu := false

func _on_select() -> void:
	Signals.restart_root_emit(dont_open_main_menu)
	Signals.unpause_emit()
