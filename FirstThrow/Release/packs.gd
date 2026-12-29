extends SceneTree
# Packs the models for the browser version: home.pck has everything the first two days need, and every other dimension has a file of its own.
# The rest of the game (scripts, sounds, lettering, small pictures) is what the preset "Browser" exports. So a new version only brings a few
# megabytes, and the other dimensions arrive while you play.
#   godot --headless --path Game --script Release/packs.gd -- <folder>
const HOME := ["art","art/hides","art/heroes","art/dens"]     # only the models in the first one
const Packs := preload("res://packs.gd")

func _initialize() -> void:
	var folder: String = OS.get_cmdline_user_args()[0]
	for file: String in Packs.FILES:
		var packer := PCKPacker.new()
		var path := folder.path_join(file+".pck")
		assert(packer.pck_start(path) == OK)
		var count := 0
		for place: String in (HOME if file == "home" else ["art/"+file]):
			var names := Array(DirAccess.get_files_at("res://"+place))
			names.sort()
			for name: String in names:
				if name.ends_with(".import") and (place != "art" or name.ends_with(".glb.import")):
					add(packer,"res://%s/%s" % [place,name])
					count += 1
		assert(packer.flush() == OK)
		print("%s: %d things, %d bytes" % [file,count,FileAccess.get_file_as_bytes(path).size()])
	quit()

# What Godot has made of a file, and the note that says where to find it.
func add(packer: PCKPacker, note: String) -> void:
	assert(packer.add_file(note,note) == OK)
	var card := ConfigFile.new()
	assert(card.load(note) == OK)
	for made: String in card.get_value("deps","dest_files",[]):
		if ".etc2." not in made and ".astc." not in made:
			assert(packer.add_file(made,made) == OK)
