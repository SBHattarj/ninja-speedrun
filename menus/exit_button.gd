class_name ExitButton extends SelectableButton

@export
var tab: Tab

func _on_select() -> void:
	if tab == null:
		get_tree().quit()
		return
	if tab.prev_tab == null:
		get_tree().quit()
		return
	var grand_parent := tab.get_parent()
	grand_parent.remove_child(tab)
	grand_parent.add_child(tab.prev_tab.instantiate())
