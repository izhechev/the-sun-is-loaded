# Takes the pictures you see through the portals. Run it again after changing a room, from this folder's parent:
#   godot --path Game --script "$PWD/Sculpt/views.gd" -- <folder for the PNGs> [number of one room]
# Then save each one as a 576 × 672 WebP in Game/art/views.
extends SceneTree

func _initialize() -> void:
	await process_frame
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(720,840)
	root.msaa_3d = Viewport.MSAA_4X
	var game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	var h = game.health
	var only := int(OS.get_cmdline_user_args()[1]) if OS.get_cmdline_user_args().size() > 1 else 0
	for level in 8:
		if only and only != level+1:
			continue
		h.level = level+1
		h.jelly = h.full(h.cast_in(level+1)[0])
		h.twin = h.full(h.cast_in(level+1)[1])
		game.start_round(false)
		# Rooms are empty in their pictures. Only the boss looks back at you.
		game.umbra.pause = 99.
		game.advance(4.2 if level == 7 else 1.2)
		for thing in [game.jelly,game.twin,game.moth,game.crab,game.squid,game.shade,game.twin_shadow,game.glove,game.sun,game.back_gate,game.portal,game.left_gate,game.right_gate]:
			if thing is Node3D:
				thing.hide()
		for layer in root.find_children("*","CanvasLayer",true,false):
			layer.hide()
		game.camera.attributes = null
		game.camera.keep_aspect = Camera3D.KEEP_HEIGHT
		game.camera.fov = 62.
		game.camera.position = Vector3(0,2.15,5.2)
		game.camera.rotation = Vector3(deg_to_rad(1.5),0,0)
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%d.png" % [OS.get_cmdline_user_args()[0],level+1])
	game.queue_free()
	await create_timer(.3).timeout
	quit()
