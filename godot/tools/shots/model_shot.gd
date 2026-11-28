extends SceneTree
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var out := args[0]
	var light: Node3D = load("res://assets/environment/emberfall_lighting.tscn").instantiate()
	get_root().add_child(light)
	var cam := Camera3D.new(); get_root().add_child(cam); cam.make_current()
	get_root().size = Vector2i(800, 800)
	var i := 0
	for p in args.slice(1):
		var n: Node3D = load(p).instantiate()
		get_root().add_child(n)
		var r := 1.0
		for c in n.find_children("*", "MeshInstance3D", true, false):
			r = maxf(r, (c as MeshInstance3D).get_aabb().size.length())
		cam.position = Vector3(r*0.9, r*0.6, r*1.1); cam.look_at(Vector3(0, r*0.25, 0))
		for f in 8: await process_frame
		get_root().get_texture().get_image().save_png("%s/m_%02d.png" % [out, i]); i += 1
		n.queue_free()
	quit()
