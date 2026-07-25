class_name Set


@export
var values_arr: Array:
	set(val):
		for v in val:
			_values.set(v, null)
		_sync(_values, values_arr)

@export_storage
var _values: Dictionary = {}:
	set(val):
		_values = val
		_sync(_values, values_arr)
func _sync(dic: Dictionary, values_arr: Array) -> void:
	values_arr.clear()
	values_arr.assign(dic.keys())

func add(value: Variant):
	if has(value): return
	_values[value] = null
	values_arr.append(value)

func delete(value: Variant):
	if not has(value): return
	_values.erase(value)
	values_arr.erase(value)

func has(value: Variant) -> bool:
	return _values.has(value)

func is_empty() -> bool:
	return _values.is_empty()

func values() -> Array:
	return values_arr

func clear():
	_values.clear()
	values_arr.clear()
