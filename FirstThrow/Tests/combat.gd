extends SceneTree

const DT := 1./60.
const Scene := "res://first_throw.tscn"
var game
var failed := 0
var passed := 0
var tally := []
var shots := []
var outcomes := []
var stamp := 0.
var counter := 0

func _initialize() -> void:
	preload("res://health.gd").small = true
	await process_frame
	preload("res://health.gd").rig([0,4,1,5])
	if "--verify-exit-code" in OS.get_cmdline_user_args():
		check(false,"Deliberate failure to test the runner")
	else:
		for method in ["glove","jump","flying","avoid","sweep","timing","dodge_window","limits","practice"]:
			if call(method) != true:
				check(false,method+" stopped before it finished")
				break
	for action in ["walk_left","walk_right","walk_back","walk_forward"]:
		Input.action_release(action)
	await create_timer(.61).timeout
	if is_instance_valid(game):
		game.queue_free()
	await create_timer(.33).timeout
	print("Combat — %d passed, %d failed" % [passed,failed])
	quit(1 if failed>0 else 0)

func check(ok: bool, label: String) -> void:
	if ok:
		passed += 1
	else:
		failed += 1
		push_error("FAIL  "+label)

func start() -> void:
	if is_instance_valid(game):
		game.queue_free()
	game = load(Scene).instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	stamp = 0.
	counter += 1
	tally.clear()
	shots.clear()
	outcomes.clear()
	game.motion.warned.connect(func():tally.append(["warning",stamp]))
	game.motion.lunged.connect(func():tally.append(["lunge",stamp]))
	game.motion.hopped.connect(func():tally.append(["jump",stamp]))
	game.motion.resolved.connect(func(hit):
		tally.append(["resolved",stamp])
		outcomes.append(hit))
	game.sun.booped.connect(func(back,_seat):shots.append("back" if back else "out"))
	game.sun.caught.connect(func():shots.append("caught"))

func tick(t := DT) -> void:
	stamp += t
	game.advance(t)

func aim() -> Vector2:
	return game.camera.unproject_position(game.jelly.body_center())

func shoot(at: Vector2) -> void:
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.position = at
	mouse.pressed = true
	game._unhandled_input(mouse)

func leap(echo := false) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = KEY_SPACE
	e.keycode = KEY_SPACE
	e.pressed = true
	e.echo = echo
	game._unhandled_input(e)

func glove() -> bool:
	start()
	var hand = game.glove
	var arm = hand.rig.get_node("ARM_Solstice/Skeleton3D")
	check(arm.get_bone_count()==17,"All wrist and finger joints imported")
	check(hand.animation.has_animation("Cast"),"Cast clip imported")
	var id: int = arm.find_bone("R_index_2")
	check(id>=0 and arm.find_bone("R_thumb_3")>=0,"Middle index joint and thumb tip present")
	var rest: Quaternion = arm.get_bone_pose_rotation(id)
	check(hand.spool.visible and hand.rig.get_node("AnimationPlayer")!=null,"Gripped sun at rest")
	shoot(aim())
	tick(.145)
	check(not hand.spool.visible and game.sun.active,"Single sun on release")
	check(arm.get_bone_pose_rotation(id).angle_to(rest)>.15,"Finger bends between the knuckles on release")
	tick(1.67)
	check(not hand.spool.visible and hand.previous_pose>1.8,"Empty hand reaches to catch")
	tick(.21)
	check(hand.spool.visible and not game.sun.active,"Sun returns to the gauntlet")
	tick(.45)
	check(arm.get_bone_pose_rotation(id).angle_to(rest)<.002,"Grip returns to the original pose")
	return true

func jump() -> bool:
	for hz in [12,30,60,144]:
		start()
		var base: Vector3 = game.camera.position
		leap(true)
		check(not game.footwork.airborne,"Key echo cannot jump")
		leap()
		var high := 0.
		var step := 1./float(hz)
		for f in ceili(1.08/step):
			if f==floori(.32/step):
				leap()
			tick(step)
			high = maxf(high,game.camera.position.y-base.y)
		check(absf(high-1.12)<.014,"Jump height is consistent at "+str(hz))
		check(game.camera.position.distance_to(base)<.001 and not game.footwork.airborne,"No second jump in the air")
		check(is_equal_approx(game.camera.rotation_degrees.x,-4.5),"Original camera pitch restored")
		check(shots.is_empty() and not game.sun.active,"Space never throws a sun")
		check(tally.is_empty(),"Jumping before the first throw is safe")
	start()
	leap()
	tick(.90)
	leap()
	tick(.15)
	check(game.footwork.airborne and game.footwork.height>.1,"A press just before landing is buffered once")
	tick(1.12)
	check(not game.footwork.airborne,"No auto-jumping from a single press")
	return true

func flying() -> bool:
	start()
	var ground: Vector3=game.hand
	shoot(aim())
	var fixed: Vector3 = game.sun.center
	tick(.60)
	leap()
	Input.action_press("walk_left")
	tick(.45)
	check(game.sun.active and game.camera.position.y>3.1,"Can jump with the sun away")
	check(game.hand.x<ground.x-.8 and game.hand.y>ground.y+.7,"The gauntlet follows lateral and vertical motion")
	check(game.sun.center.is_equal_approx(fixed),"No homing when the player moves")
	Input.action_release("walk_left")
	tick(.91)
	tick(.02)
	check(shots.count("caught")==1 and game.sun.position.distance_to(game.hand)<.002,"Returns to the player's new hand")
	start()
	leap()
	tick(.42)
	shoot(aim())
	tick(.55)
	check(shots==["out"],"Can aim a throw in midair")
	tick(1.5)
	check(shots.count("caught")==1 and not game.footwork.airborne,"Midair throw lands back in the hand")
	return true

func avoid() -> bool:
	for response in ["stand","jump","immediate","left","right","back","forward"]:
		start()
		var initial: Vector3 = game.camera.position
		shoot(aim())
		var high := 0.
		for f in 180:
			tick()
			high=maxf(high,game.jelly.position.y)
			if game.lane.visible:
				break
		check(game.lane.visible and game.sight.warned and game.hint.warning,"Visual warning before lunge, "+response)
		check(high>game.motion.home.y+.70 and absf(game.jelly.position.x-game.motion.home.x)>.92,"Jelly hops out of the way")
		check(tally.size()==2 and tally[0][0]=="jump" and tally[1][0]=="warning","Jelly jumps before winding up")
		var locked: Vector3=game.motion.locked
		if response=="immediate":
			leap()
		for i in 12:
			tick()
		if response=="jump":
			leap()
		var moving: bool = response in ["left","right","back","forward"]
		if moving:
			Input.action_press("walk_"+response)
		var distance := 10.
		for f in 45:
			tick()
			distance=minf(distance,game.camera.position.z-game.jelly.position.z)
		if moving:
			Input.action_release("walk_"+response)
		check(locked.is_equal_approx(game.motion.locked),"Lunge never follows a sidestep")
		check(tally.size()==4 and tally[2][0]=="lunge" and tally[3][0]=="resolved","One resolution per warning")
		check(tally[2][1]-tally[1][1]>=.54,"Warning lasts at least half a second")
		check(distance>=2.10,"No passing through the camera")
		check(outcomes.size()==1,"A single hit test on entry")
		if response=="stand":
			check(outcomes==[true],"Standing in the lane takes the bump")
		elif response!="forward":
			check(outcomes==[false],"Avoid with "+response)
		tick(.46)
		check(not game.lane.visible and not game.sight.warned,"Warning clears")
		if response=="stand":
			check(absf(initial.distance_to(game.camera.position)-.64)<.01,"Knockback stays gentle")
		if response in ["jump","immediate"]:
			check(initial.distance_to(game.camera.position)<.001,"A jump clears the lunge without displacement")
	return true

func sweep() -> bool:
	start()
	var sun=game.sun
	var r:=Vector3(.89,.74,.89)
	sun.launch(Vector3(0,0,3),Vector3.ZERO)
	sun.test_contact(Vector3(-3,0,0),Vector3(3,0,0),Vector3.ZERO,Vector3.ZERO,r,false)
	sun.test_contact(Vector3(-3,0,0),Vector3(3,0,0),Vector3.ZERO,Vector3.ZERO,r,false)
	check(shots==["out"],"Fast crossings count once on the way out")
	sun.test_contact(Vector3(0,2,0),Vector3(0,2,0),Vector3(0,4,0),Vector3.ZERO,r,true)
	check(shots==["out","back"],"Moving body can collide on return")
	start()
	sun=game.sun
	sun.launch(Vector3(0,0,3),Vector3.ZERO)
	sun.test_contact(Vector3(-3,.77,0),Vector3(3,.77,0),Vector3.ZERO,Vector3.ZERO,r,false)
	sun.test_contact(Vector3(4,0,0),Vector3(4,0,0),Vector3.ZERO,Vector3.ZERO,r,true)
	check(shots.is_empty(),"A close miss and a stationary miss stay misses")
	start()
	sun=game.sun
	sun.launch(Vector3(0,0,3),Vector3.ZERO)
	for i in 130:
		sun.advance(DT,Vector3(0,0,3),[Vector3.ZERO],[Vector3.ZERO],[Vector3(.63,.61,.63)])
	check(shots==["out","back","caught"],"A stationary target can be hit twice")
	return true

func timing() -> bool:
	for hz in [12,30,60,144]:
		start()
		shoot(Vector2(82,80))
		for f in ceili(4.05*hz):
			tick(1./float(hz))
		check(shots==["caught"],"No false hit on a wide miss at "+str(hz))
		check(outcomes==[true],"One lunge at "+str(hz))
		check(game.camera.position.z>6.3 and game.camera.position.z<6.41,"Stable push distance at "+str(hz))
	return true

func dodge_window() -> bool:
	start()
	var results := []
	var fired := 0
	var throws := [0,123,255,386,515]
	var centered := true
	for frame in 640:
		if frame in throws:
			var spot := aim()
			var center: Vector3 = game.jelly.body_center()
			shoot(spot)
			centered = centered and center.distance_to(game.sun.center)<.001
			fired += 1
		if game.motion.phase==game.Motion.Phase.WARNING and game.motion.age<DT:
			leap()
		tick()
		if not shots.is_empty() and shots.back()=="caught":
			results.append(shots.duplicate())
			shots.clear()
	check(fired==5 and results.size()==5 and centered,"All five casts start on the jelly and return to the hand")
	check(results.has(["caught"]),"Timing a throw badly lets the jelly dodge both passes")
	check(results.has(["back","caught"]),"A moving jelly can get caught on the return alone")
	check(results.has(["out","back","caught"]),"A well-timed throw can catch the jelly twice")
	check(outcomes==[false,false,false],"A jump at each warning consistently clears the lunge")
	return true

func limits() -> bool:
	for x in [-1,1]:
		for z in [3.65,8.5]:
			start()
			game.camera.position=game.motion.home+Vector3(x*1.55,0,z)
			tick()
			shoot(aim())
			var inside:=true
			var in_view:=true
			for i in 400:
				tick()
				var camera: Vector3=game.camera.position
				var offset: Vector3=camera-game.motion.home
				inside=inside and absf(offset.x)<1.552 and offset.z>3.648 and offset.z<8.502
				in_view=in_view and game.camera.is_position_in_frustum(game.jelly.body_center())
			check(inside,"Stay on the terrace after two attacks at the edge")
			check(in_view,"Jelly remains visible at the edge")
			check(shots.has("out") and shots.has("caught"),"Can aim and catch from each corner")
	return true

func practice() -> bool:
	start()
	var hits:=0
	var misses:=0
	var attempts:=0
	for i in 1600:
		if game.health.portal_open:
			game.health.enter_portal()
		if i%131==0:
			shoot(aim() if attempts%2==0 else Vector2(90,118))
			attempts+=1
		if game.motion.phase==game.Motion.Phase.WARNING and game.motion.age<DT:
			leap()
		tick()
		if shots.size()>0 and shots.back()=="caught":
			if shots.size()>1:
				hits+=1
			else:
				misses+=1
			shots.clear()
	check(hits>2 and misses>=4,"Aimed shots and genuine misses across a long series")
	check(outcomes.size()>=6,"Jelly keeps attacking after repeated catches")
	check(tally.filter(func(e): return e[0] == "jump").size()>=6,"Multiple jump cycles")
	check(shots.size()<=2 and game.glove.rig.visible,"Remains playable without extra projectiles")
	return true
