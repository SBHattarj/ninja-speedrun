extends Node

enum Difficulty {
	Impossible = -1,
	Hard = 0,
	Normal = 1,
	Easy = 2
}

var timer_buffer := 0:
	set(val):
		timer_buffer = val
		Signals.save_emit()

var reached = -1:
	set(val):
		reached = val
		Signals.save_emit()

var master_sound: float:
	get():
		return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Master"))
	set(val):
		AudioServer.set_bus_volume_linear(
			AudioServer.get_bus_index("Master"),
			val
		)
		Signals.save_emit()

var music_sound: float:
	get():
		return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("music"))
	set(val):
		AudioServer.set_bus_volume_linear(
			AudioServer.get_bus_index("music"),
			val
		)
		Signals.save_emit()
var fx_sound: float:
	get():
		return AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("fx"))
	set(val):
		AudioServer.set_bus_volume_linear(
			AudioServer.get_bus_index("fx"),
			val
		)
		Signals.save_emit()
var binary_converter := BinaryConverter.new().add_part(
	BinaryConverter.U8.new(
		func(): return reached-1,
		func(val): reached = val+1 
	)
).add_part(
	BinaryConverter.Float.new(
		func(): return master_sound,
		func(val): master_sound = val
	)
).add_part(
	BinaryConverter.Float.new(
		func(): return music_sound,
		func(val): music_sound = val
	)
).add_part(
	BinaryConverter.Float.new(
		func(): return fx_sound,
		func(val): fx_sound = val
	)
).add_part(
	BinaryConverter.S8.new(
		func(): return timer_buffer,
		func(val): timer_buffer = val
	)
)
func to_bytes() -> PackedByteArray:
	return binary_converter.to_bytes()

func from_bytes(bytes: PackedByteArray):
	binary_converter.from_bytes(bytes)
