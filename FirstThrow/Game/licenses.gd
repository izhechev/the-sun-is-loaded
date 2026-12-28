extends RefCounted
# Whose work is inside the finished game: the engine, its libraries and the two typefaces.
# Each app is a single file with no text next to it, so the game carries all of this itself. The pause menu shows it.
const MADE_OF := "The Sun Is Loaded runs on the Godot Engine and uses the typefaces Fredoka and Figtree."

# Every chapter as [headline, words].
static func chapters() -> Array:
	var libraries := PackedStringArray()
	for part in Engine.get_copyright_info():
		libraries.append(part.name)
		for piece in part.parts:
			libraries.append("  Copyright: "+", ".join(piece.copyright))
			libraries.append("  License: "+piece.license)
		libraries.append("")
	var texts := Engine.get_license_info()
	var full := PackedStringArray()
	for title in texts:
		full.append(title+"\n\n"+texts[title]+"\n")
	return [
		["Godot Engine",Engine.get_license_text()],
		["Fredoka",FileAccess.get_file_as_string("res://art/type/FREDOKA-LICENSE.txt")],
		["Figtree",FileAccess.get_file_as_string("res://art/type/FIGTREE-LICENSE.txt")],
		["What the Godot Engine is made of","\n".join(libraries)],
		["Those licenses in full","\n".join(full)],
	]

# The same as one plain text, for the website.
static func plain() -> String:
	var words := MADE_OF+"\n"
	for chapter in chapters():
		words += "\n== "+chapter[0]+" ==\n\n"+chapter[1].strip_edges()+"\n"
	return words
