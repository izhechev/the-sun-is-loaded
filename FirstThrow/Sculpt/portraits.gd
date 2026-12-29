extends SceneTree
# Takes a small picture of every item for the satchel, the shop and the pause menu. Run it from FirstThrow:
#   godot --path Game --script "$PWD/Sculpt/portraits.gd" -- Game/art/items
# The website shows them larger: -- ../docs/items 320
const SIDE := 640
var small := 128
func _initialize() -> void:
	await process_frame
	var words := OS.get_cmdline_user_args()
	var to := words[0]
	if words.size() > 1:
		small = int(words[1])
	if to.is_relative_path():
		to = ProjectSettings.globalize_path("res://").path_join("..").path_join(to)
	var Goods: GDScript = load("res://goods.gd")
	var Items: GDScript = load("res://items.gd")
	DirAccess.make_dir_recursive_absolute(to)
	var room := SubViewport.new()
	room.size = Vector2i.ONE*SIDE
	room.transparent_bg = true
	room.own_world_3d = true
	room.msaa_3d = Viewport.MSAA_8X
	room.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(room)
	var eye := Camera3D.new()
	eye.projection = Camera3D.PROJECTION_ORTHOGONAL
	eye.size = .72
	eye.position = Vector3(0,.10,2.)
	room.add_child(eye)
	eye.look_at_from_position(eye.position,Vector3.ZERO)
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = Color(0,0,0,0)
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.ambient_light_color = Color("d8d4ff")
	air.ambient_light_energy = .62
	air.tonemap_mode = Environment.TONE_MAPPER_ACES
	air.tonemap_exposure = .86
	eye.environment = air
	for entry in [[Vector3(-38,-32,0),"fff2dc",1.5],[Vector3(-12,140,0),"a08cff",.7]]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = entry[0]
		light.light_color = Color(entry[1])
		light.light_energy = entry[2]
		room.add_child(light)
	var Pills: GDScript = load("res://pills.gd")
	for entry in Items.ALL.keys()+range(Pills.MDMA,Pills.ALL.size()).map(func(pill: int) -> int: return -pill):
		var kind: int = Items.PILL if entry < 0 else entry
		var thing: Node3D = Goods.make(kind,-entry if entry < 0 else -1)
		room.add_child(thing)
		thing.rotation.y = -.30
		for i in 4:
			await process_frame
		await RenderingServer.frame_post_draw
		var picture := room.get_texture().get_image()
		picture.convert(Image.FORMAT_RGBA8)
		# As large as it fits, in the middle.
		var used := picture.get_used_rect()
		var half := maxi(used.size.x,used.size.y)/2+14
		var square := Image.create_empty(half*2,half*2,false,Image.FORMAT_RGBA8)
		square.blit_rect(picture,Rect2i(used.get_center()-Vector2i.ONE*half,Vector2i.ONE*half*2).intersection(Rect2i(0,0,SIDE,SIDE)),(Vector2i.ONE*half-used.get_center()).max(Vector2i.ZERO))
		square.resize(small,small,Image.INTERPOLATE_LANCZOS)
		var name: String = "pill_"+Pills.ALL[-entry].model.to_lower() if entry < 0 else Goods.model_name(kind).to_snake_case()
		square.save_webp(to.path_join(name+".webp"),true,.92)
		thing.free()
	quit()
