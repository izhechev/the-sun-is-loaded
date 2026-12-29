extends Control
# The first thing that runs. The game can only be read once its models are here, and a saved run may go on in a dimension that is still on its way.
const Packs := preload("res://packs.gd")
const SAVE := "user://first_throw_run.json"
var words := Label.new()

func _ready() -> void:
	if not Packs.here(0):
		push_error("The first packs are missing")
	var world := 0
	if Packs.wished_day():
		world = load("res://health.gd").world_of(Packs.wished_day())
	elif OS.has_feature("web") and FileAccess.file_exists(SAVE):
		var run: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAVE))
		if run is Dictionary and run.get("world",0) is float:
			world = clampi(int(run.get("world",0)),0,Packs.FILES.size()-1)
	Packs.want(world)
	if not Packs.here(world):
		var wall := ColorRect.new()
		wall.color = Color("2c2374")
		wall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(wall)
		words.text = "%s is on its way" % load("res://health.gd").WORLDS[world].name
		words.add_theme_font_override("font",load("res://art/type/fredoka_name.tres"))
		words.add_theme_font_size_override("font_size",30)
		words.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(words)
		while not Packs.here(world):
			await get_tree().create_timer(.25).timeout
	get_tree().change_scene_to_file.call_deferred("res://first_throw.tscn")
