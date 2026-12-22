extends Node

var closing := false

func _ready() -> void:
	get_tree().auto_accept_quit=false
	get_tree().root.close_requested.connect(request_close)

func request_close() -> void:
	if closing:
		return
	closing=true
	close_scene.call_deferred()

func close_scene() -> void:
	var tree:=get_tree()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	tree.unload_current_scene()
	# Audio stops on the mixer thread. Keep the tree alive for its final buffers.
	await tree.create_timer(.25,true,false,true).timeout
	tree.quit()
