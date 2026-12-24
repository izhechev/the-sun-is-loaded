# Takes the pictures you see through the portals. Run it again after changing a room, from this folder's parent:
#   godot --path Game --script "$PWD/Sculpt/views.gd" -- <folder for the PNGs>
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
	for level in 7:
		h.level = level+1
		h.jelly = 5
		h.twin = 5
		game.start_round(false)
		game.advance(1.2)
		for thing in [game.jelly,game.twin,game.moth,game.shade,game.twin_shadow,game.sea.crab,game.sea.squid,game.glove,game.sun,game.back_gate,game.portal,game.treasure,game.curse]:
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
