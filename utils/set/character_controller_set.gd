class_name CharacterControllerSet extends Resource


@export
var values_arr: Array[CharacterController]:
	set(val):
		for v in val:
			_values.set(v, null)
		_sync(_values, values_arr)

@export_storage
var _values: Dictionary[CharacterController, Variant] = {}:
	set(val):
		_values = val
		_sync(_values, values_arr)

func _sync(dic: Dictionary[CharacterController, Variant], values_arr_: Array[CharacterController]) -> void:
	values_arr_.clear()
	values_arr_.assign(dic.keys())

func add(value: CharacterController):
	if has(value): return
	_values[value] = null
	values_arr.append(value)

func delete(value: CharacterController):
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

func _iter_init(iter: Array) -> bool:
	iter[0] = 0
	return not is_empty()

func _iter_next(iter: Array) -> bool:
	iter[0] += 1
	return len(values_arr) > iter[0]

func _iter_get(iter: Variant) -> CharacterController:
	var index: int = iter
	if len(values_arr) <= index: return null
	return values_arr[index]
