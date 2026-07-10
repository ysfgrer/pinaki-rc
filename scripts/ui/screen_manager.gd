extends RefCounted
class_name ScreenManager

signal screen_changed(screen_name: String)

var current_screen: String = "splash"

func change_to(screen_name: String) -> void:
	current_screen = screen_name
	screen_changed.emit(screen_name)
