extends RefCounted
# Which key is which. What counts is where a key sits, as with W A S D, so everything also works when the keyboard writes Cyrillic.
const OURS := [KEY_W,KEY_A,KEY_S,KEY_D,KEY_E,KEY_R,KEY_F,KEY_Q,KEY_SPACE]
const TALKATIVE := ["Windows","macOS","X11","Wayland"]   # these systems tell which letter is where. A browser doesn't
static var printed := {}   # the letters we have seen so far, by the place of their key

# A letter counts too, unless its key already has a job: on a French keyboard the Q sits where you walk left.
static func of(event: InputEventKey) -> Key:
	return event.physical_keycode if event.physical_keycode in OURS else event.keycode

# Every key you press tells which letter is printed on it. True if we thought it was another one.
static func learn(event: InputEventKey) -> bool:
	var place := event.physical_keycode
	if not letter(place) or not letter(event.keycode) or cap(place) == OS.get_keycode_string(event.keycode):
		return false
	printed[place] = event.keycode
	return true

# What the picture of a key shows: the letter in this place, or the one you know from other keyboards if it is not a Latin one.
static func cap(place: Key) -> String:
	var found: int = place
	if printed.has(place):
		found = printed[place]
	elif place in printed.values():
		# This letter sits somewhere else. Then the two have changed places.
		found = printed.find_key(place)
	elif DisplayServer.get_name() in TALKATIVE:
		found = DisplayServer.keyboard_get_label_from_physical(place)
	return OS.get_keycode_string(found if letter(found) else place)

static func letter(key: int) -> bool:
	return key >= KEY_A and key <= KEY_Z
