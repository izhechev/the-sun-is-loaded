extends Node3D
# The baby suns you carry. They bob beside you, and every four seconds each of them throws itself at whoever is closest.
# Up to eight of them have room next to you. If you have more, each of them hits harder.
signal struck(seat: int, hurt: int)
signal made(cue: String)
const Goods := preload("res://goods.gd")
const Items := preload("res://items.gd")
const EVERY := 4.
const OUT := .42
const BACK := .55
const MOST := 8
var suns: Array[Node3D] = []
var many := 0
var waits: Array[float] = []
var clocks: Array[float] = []      # since it left, or below zero while it is with you
var from: Array[Vector3] = []
var goal: Array[int] = []
var age := 0.

func gather(owned: int) -> void:
	many = owned
	while suns.size() < mini(owned,MOST):
		var baby := Goods.make(Items.BABY)
		add_child(baby)
		baby.scale = Vector3.ONE*.01
		suns.append(baby)
		waits.append(1.6+EVERY*fposmod(suns.size()*.37,1.))
		clocks.append(-1.)
		from.append(Vector3.ZERO)
		goal.append(-1)
	for i in suns.size():
		suns[i].visible = i < owned

# How much this one costs a monster. Whoever has no room lends its strength to the others.
func strength(i: int) -> int:
	return floori(many/float(MOST))+int(i < many%MOST)

# Where it floats: at your left hand, in a small swarm.
func place(i: int, camera: Camera3D) -> Vector3:
	var a := i*2.39996+age*.5
	var out := .20*sqrt(float(i))
	return camera.to_global(Vector3(-.78+out*cos(a),-.05+out*sin(a)+.03*sin(age*2.1+i),-1.72-.10*i))

func come(camera: Camera3D) -> void:
	for i in suns.size():
		clocks[i] = -1.
		goal[i] = -1
		suns[i].global_position = place(i,camera)

# `aims` is where everybody is that can be hit, by seat. Nobody is there in times of peace.
func advance(dt: float, camera: Camera3D, aims: Dictionary, still: bool) -> void:
	age += dt
	for i in mini(suns.size(),many):
		var baby := suns[i]
		var home := place(i,camera)
		var size := .56
		if clocks[i] < 0.:
			baby.global_position = baby.global_position.lerp(home,1.-exp(-dt*9.))
			if not aims.is_empty() and not still:
				waits[i] -= dt
			# It takes a breath before it goes.
			size *= 1.+.30*smoothstep(.45,.0,waits[i])
			if waits[i] <= 0. and not aims.is_empty():
				var nearest: Array = aims.keys()
				nearest.sort_custom(func(a: int, b: int) -> bool: return aims[a].distance_squared_to(home) < aims[b].distance_squared_to(home))
				goal[i] = nearest[0]
				from[i] = baby.global_position
				clocks[i] = 0.
				made.emit("baby_fly")
		elif clocks[i] < OUT:
			clocks[i] += dt
			if not aims.has(goal[i]):
				# Somebody else was faster.
				clocks[i] = OUT
				from[i] = baby.global_position
			elif clocks[i] >= OUT:
				from[i] = aims[goal[i]]
				baby.global_position = from[i]
				made.emit("baby_hit")
				struck.emit(goal[i],strength(i))
			else:
				var t := clocks[i]/OUT
				baby.global_position = from[i].lerp(aims[goal[i]],t*t)+Vector3.UP*.5*sin(PI*t)
				size *= 1.+.8*t
		else:
			clocks[i] += dt
			var t := minf(1.,(clocks[i]-OUT)/BACK)
			baby.global_position = from[i].lerp(home,1.-pow(1.-t,2.))+Vector3.UP*.4*sin(PI*t)
			size *= lerpf(1.8,1.,t)
			if t >= 1.:
				clocks[i] = -1.
				waits[i] = EVERY-OUT-BACK
		baby.scale = Vector3.ONE*lerpf(baby.scale.x,size,1.-exp(-dt*12.))
		# It looks where you look, and spins when it flies.
		var turn := Basis(Vector3.UP,camera.rotation.y+.25*sin(age*1.3+i)+(clocks[i]*14. if clocks[i] > 0. else 0.))
		baby.basis = turn.scaled(Vector3.ONE*baby.scale.x)
