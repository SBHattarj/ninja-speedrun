extends Tab

func _ready() -> void:
	super()
	Signals.unpause.connect(_unpause)

func _unpause():
	Signals.restart_root_emit(true, false)
