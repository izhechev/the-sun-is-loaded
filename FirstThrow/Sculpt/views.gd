# Takes the pictures you see through the portals. Run it again after changing a room, from this folder's parent:
#   godot --path Game --script "$PWD/Sculpt/views.gd" -- <folder for the PNGs> [numbers of single places]
# Then save each one as a 576 × 672 WebP in Game/art/views. What the numbers mean is in Game/places.gd.
extends SceneTree

func _initialize() -> void:
	await process_frame
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	root.size = Vector2i(720,840)
	root.msaa_3d = Viewport.MSAA_4X
	var only := OS.get_cmdline_user_args().slice(1)
	for place in preload("res://places.gd").ALL:
		if not only.is_empty() and not str(place) in only:
			continue
		var game = load("res://first_throw.tscn").instantiate()
		root.add_child(game)
		game.set_physics_process(false)
		var h = game.health
		var level: int = place%10
		if h.looks.has(level):
			h.looks[level] = floori(place/10.)
		h.level = level
		h.traps = []
		h.jelly = h.full(h.cast_in(level)[0])
		h.twin = h.full(h.cast_in(level)[1])
		game.start_round(false)
		# Rooms are empty in their pictures. Only the boss looks back at you.
		game.umbra.pause = 99.
		for i in 250 if level == 8 else 72:
			game.advance(1./60.)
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
		# The red moon opens its eye every twenty seconds.
		while place == 12 and absf(fposmod(Time.get_ticks_msec()*.001,TAU/.31)-6.2) > 1.2:
			await create_timer(.2).timeout
		for i in 3:
			await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%d.png" % [OS.get_cmdline_user_args()[0],place])
		game.queue_free()
		await create_timer(.3).timeout
	quit()
