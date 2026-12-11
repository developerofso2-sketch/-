class_name AudioBuses
## Creates the SFX and UI buses at runtime (no default_bus_layout.tres needed).

static func ensure() -> void:
	for bus_name in ["SFX", "UI"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")
