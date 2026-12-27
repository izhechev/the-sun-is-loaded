# Writes down whose work is inside the finished game: the engine, its libraries and the two typefaces. -- <file>
extends SceneTree

func _initialize() -> void:
	var file := FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	file.store_line("The Sun Is Loaded runs on the Godot Engine and uses the typefaces Fredoka and Figtree.\n")
	file.store_line("== Godot Engine ==\n\n"+Engine.get_license_text())
	file.store_line("== What the Godot Engine is made of ==\n")
	for part in Engine.get_copyright_info():
		file.store_line(part.name)
		for piece in part.parts:
			file.store_line("  Copyright: "+", ".join(piece.copyright))
			file.store_line("  License: "+piece.license)
		file.store_line("")
	file.store_line("== Those licenses in full ==\n")
	var texts := Engine.get_license_info()
	for title in texts:
		file.store_line(title+"\n\n"+texts[title]+"\n")
	for font in ["Fredoka","Figtree"]:
		for path in DirAccess.get_files_at("res://art/type"):
			if path.to_lower().contains(font.to_lower()) and path.ends_with(".txt"):
				file.store_line("== "+font+" ==\n\n"+FileAccess.get_file_as_string("res://art/type/"+path))
	quit()
