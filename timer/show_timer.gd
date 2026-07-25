extends RichTextLabel
class_name ShowTimer

@export
var starter := ""

func _on_timer_change(time: int):
	text = starter+str(time)
