class_name ArrayUtils

class EnumerateItem:
	var index: int
	var item: Variant
	func _init(index_: int, item_: Variant):
		index = index_
		item = item_

class Enumerate:
	var array: Array
	func _init(array_: Array) -> void:
		array = array_
	func _iter_init(iter: Array) -> bool:
		if len(array) <= 0: return false
		iter[0] = 0
		return true
	func _iter_next(iter: Array) -> bool:
		iter[0] += 1
		if len(array) <= iter[0]: return false
		return true
	func _iter_get(iter: Variant) -> EnumerateItem:
		return EnumerateItem.new(iter, array[iter])

static func enumerate(array: Array) -> Enumerate:
	return Enumerate.new(array)
