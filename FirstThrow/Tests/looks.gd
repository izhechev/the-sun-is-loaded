# The three looks of every fight room: the right things are there, and a look can be taken off again without a trace.
extends SceneTree

const Health := preload("res://health.gd")
const Places := preload("res://places.gd")
const Jelly := preload("res://jelly.gd")
var game
var h
var failed := 0
var passed := 0

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error(label)

func start() -> void:
	if is_instance_valid(game):
		game.free()
	Health.rig([0,3,1,5])
	game = load("res://first_throw.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	h = game.health

func set_of(room: int) -> Node3D:
	return {1:game.garden,2:game.court,5:game.forge,7:game.temple}[room]

func enter(room: int, look: int) -> void:
	h.looks[room] = look
	h.fill()
	h._arrive(room,false)
	game.advance(.1)

# Every number of every material in the room, and every light.
func paint_of(node: Node, skip: Array, into := {}, path := "") -> Dictionary:
	for i in node.get_child_count():
		var part := node.get_child(i)
		if part in skip:
			continue
		var here := "%s/%d" % [path,i]
		if part is GeometryInstance3D and part.material_override is ShaderMaterial:
			for entry in part.material_override.shader.get_shader_uniform_list():
				var value: Variant = part.material_override.get_shader_parameter(entry.name)
				if value is Basis and value.is_equal_approx(Basis.IDENTITY):
					value = null   # turning nothing is the same as not being set
				into[here+entry.name] = value
		elif part is Light3D:
			into[here] = [part.light_color.to_html(),snappedf(part.light_energy,.001),part.visible]
		paint_of(part,skip,into,here)
	return into

func _initialize():
	await process_frame
	catalogue()
	wardrobe()
	taking_off()
	game.free()
	await create_timer(.48).timeout
	print("Looks — %d passed, %d failed" % [passed, failed])
	quit(0 if failed == 0 and passed == 41 else 1)

func catalogue() -> void:
	var names := {}
	var pictures := {}
	var whole := true
	for place in Places.ALL:
		var card: Dictionary = Places.ALL[place]
		names[card.name] = true
		pictures[card.view.resource_path] = true
		whole = whole and card.view.get_size() == Vector2(576,672) and card.ink is Color and card.glow is Color
		for key in ["ambient","light","haze","fog","exposure","contrast","colour"]:
			whole = whole and card.air.has(key)
	check(whole and names.size() == 17 and pictures.size() == 17,"Seventeen places, each with its own name, air and picture")
	check(Health.LOOKS[Health.ECLIPSE] == Health.BOSSES.size() and Places.ALL.has(18),"A place for each boss")
	for room in Health.ARENAS:
		check(Health.LOOKS[room] == 3 and Places.ALL.has(room) and Places.ALL.has(room+10) and Places.ALL.has(room+20),"Three looks for room %d" % room)
	check(Jelly.NATIVE.keys().size() == 12 and Jelly.NATIVE.values().all(func(kinds): return kinds.all(func(kind): return Jelly.KINDS.has(kind))),"A jelly for every place")

func wardrobe() -> void:
	start()
	for room in Health.ARENAS:
		for look in 3:
			enter(room,look)
			var set_piece := set_of(room)
			var place: int = room+10*look
			check(set_piece.visible and set_piece.worn == look and h.place() == place,"%s is dressed" % Places.ALL[place].name)
			var right := true
			for other in 3:
				for part in set_piece.only[other]:
					right = right and part.visible == (part in set_piece.only[look])
			check(right and (look == 0 or set_piece.only[look].size() > 1),"%s shows only its own things" % Places.ALL[place].name)
		check(game.camera.environment.ambient_light_color.is_equal_approx(Color(Places.ALL[room+20].air.ambient)) and game.title.room == room+20 and (not game.cast.has(Health.JELLY) or game.jelly.kind in Jelly.NATIVE[room+20]),"Air, title and jelly go with the place")

func taking_off() -> void:
	# The forge and the temple turn every colour with one matrix, whatever they wore before.
	for room in [5,7]:
		start()
		var turned := true
		for look in [0,1,2,1,2,0]:
			enter(room,look)
			var worn: Node3D = set_of(room)
			for name in worn.things:
				var thing: Object = worn.things[name]
				if thing is ShaderMaterial and name not in ["Sparks","Pearls","Specks"] and not worn.LOOKS[look].get(name,{}).has("dye"):
					turned = turned and thing.get_shader_parameter("dye").is_equal_approx(worn.TURNS[look])
		check(turned,"One matrix for all of room %d" % room)
	for room in Health.ARENAS:
		start()
		enter(room,0)
		var set_piece := set_of(room)
		var plain := paint_of(set_piece,[])
		for look in [1,2,1,0]:
			enter(room,look)
		var extra := []
		for part in set_piece.only[1]+set_piece.only[2]:
			if part not in set_piece.only[0]:
				extra.append(part)
		var after := paint_of(set_piece,extra)
		var stray := []
		for key in plain:
			if not after.has(key) or after[key] != plain[key]:
				stray.append("%s: %s, not %s" % [key,after.get(key),plain[key]])
		for line in stray.slice(0,4):
			print(line)
		print("room ",room,": ",plain.size()," values")
		check(plain.size() > 100 and stray.is_empty(),"Room %d looks the same as before" % room)
