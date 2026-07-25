@tool
class_name ChangeMenuButton extends SelectableButton

@export_storage
var next_menu_path: String

@export
var next_menu: PackedScene:
	get():
		if next_menu != null: return next_menu
		if next_menu_path == "": return null
		next_menu = load(next_menu_path)
		return next_menu
	set(val):
		if val == null: return
		next_menu = val
		next_menu_path = val.resource_path
@export
var tab: Node

func _ready() -> void:
	super()
	if tab == null:
		tab = get_parent()

func _on_select() -> void:
	if next_menu == null: return
	if tab == null: return
	var grand_parent := tab.get_parent()
	if grand_parent == null: return
	grand_parent.remove_child(tab)
	var next_menu_node := next_menu.instantiate()
	if next_menu_node is Tab:
		next_menu_node.prev_tab = load(tab.get_scene_file_path())
	grand_parent.add_child(next_menu_node)
