extends RefCounted
# In the browser the game travels in several files. First comes everything you need at home, and while you play the other dimensions arrive one
# after another (Release/packs.gd makes these files, Game/browser/page.html brings them). An app has everything from the start.
const FILES := ["home","fair"]        # by dimension
static var opened := {}

static func open(file: String) -> bool:
	if not opened.get(file,false):
		var path := "/%s.pck" % file
		opened[file] = FileAccess.file_exists(path) and ProjectSettings.load_resource_pack(path,false)
	return opened[file]

# Has this dimension arrived?
static func here(world: int) -> bool:
	return not OS.has_feature("web") or open(FILES[world])
