## Renders preview pictures of an area: godot --path godot --script tools/shots/shots.gd -- <area id> <out dir> [x,y,yaw,pitch,dist ...]
## Each view is a point in tiles (x, y), camera turn and tilt (radians) and distance (m).
extends SceneTree

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var area_id := args[0] if args.size() > 0 else "emberhold"
	var out := args[1] if args.size() > 1 else "/tmp/shots"
	DirAccess.make_dir_recursive_absolute(out)
	var root3d := Node3D.new()
	get_root().add_child(root3d)
	var light: Node3D = load("res://assets/environment/emberfall_lighting.tscn").instantiate()
	root3d.add_child(light)
	var map := WorldMap.load_default()
	var area := {}
	for a in map.areas:
		if a.id == area_id:
			area = a
	var t0 := Time.get_ticks_msec()
	var node := map.build_area(area)
	root3d.add_child(node)
	print("built in ", Time.get_ticks_msec() - t0, " ms")
	var env := (light.get_node("WorldEnvironment") as WorldEnvironment).environment
	TownLook.apply(env, light.get_node("Sun") as DirectionalLight3D, str(area.get("kind", "outdoor")), area_id)
	var cam := Camera3D.new()
	cam.fov = 50
	cam.far = 600
	root3d.add_child(cam)
	cam.make_current()
	await process_frame
	get_root().size = Vector2i(1280, 720)
	var i := 0
	for v in args.slice(2):
		var p := (v as String).split(",")
		var fx := float(p[0]); var fy := float(p[1])
		var yaw := float(p[2]); var pitch := float(p[3]); var dist := float(p[4])
		var focus := WorldMap.to_world(fx, fy, map.ground_at(fx, fy) + 1.4)
		cam.global_position = focus + Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * dist
		cam.look_at(focus, Vector3.UP)
		for f in 12:
			await process_frame
		var img := get_root().get_texture().get_image()
		img.save_png("%s/view_%02d.png" % [out, i])
		print("saved view ", i)
		i += 1
	quit()
