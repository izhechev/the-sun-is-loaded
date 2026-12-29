extends RefCounted
# In the browser the game travels in several files. First comes everything you need at home, and while you play the other dimensions arrive one
# after another (Release/packs.gd makes these files, Game/browser/page.html brings them). An app has everything from the start.
const FILES := ["home","fair","lower"]        # by dimension
const FIRST := ["home","cast","sounds"]       # and what has to be there before the game begins
static var opened := {}

static func open(file: String) -> bool:
	if not opened.get(file,false):
		var path := "/%s.pck" % file
		opened[file] = FileAccess.file_exists(path) and ProjectSettings.load_resource_pack(path,false)
	return opened[file]

# To look at a later day without beating every boss before it, add ?day=3 to the address of the browser version, or start an app with -- --day=3.
static func wished_day() -> int:
	for word in OS.get_cmdline_user_args():
		if word.begins_with("--day="):
			return clampi(int(word.trim_prefix("--day=")),1,99)
	return 0

# Has this dimension arrived?
static func here(world: int) -> bool:
	return not OS.has_feature("web") or (FIRST if world == 0 else [FILES[world]]).all(open)
