# Writes the licenses next to the browser version, where the website links to them. -- <file>
extends SceneTree

func _initialize() -> void:
	FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE).store_string(load("res://licenses.gd").plain())
	quit()
