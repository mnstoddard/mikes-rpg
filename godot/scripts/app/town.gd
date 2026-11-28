## Dresses an outdoor area: real houses (walls, windows, shutters, doors, roofs,
## chimneys) from the town plan in world.json, the Emberhall as the castle the
## lore describes, the bell tower, wall towers and battlements, the crafting
## stations, statues, lanterns, and grass, flowers and bushes on the lawns.
## WorldMap builds the ground; this adds everything standing on it.
class_name TownDresser
extends RefCounted

const T := WorldMap.TILE
const FLOOR_H := 3.0
const SECTOR := 24 # buildings are merged in squares this many tiles wide, so off-screen ones aren't drawn
const SCENERY := "res://assets/scenery/%s.glb"

var map: WorldMap
var area: Dictionary
## Tiles a building or model stands on: tile index -> the ground material to draw there instead of a block.
var covered := {}
## Tile kinds drawn differently in this area: kind -> [material, height, prop].
## The river's tiles become its muddy bed; the water surface is drawn over them.
var restyle := {"water": ["mud", -1.3, ""], "boards": ["wood_pine", 0.0, ""]}
var _buildings: Array = []
var _kits := {} # sector -> MeshKit
var _models := {} # model path -> Array[Transform3D]
var _flowers: Array[Transform3D] = []
var _lights: Array = [] # [position, colour, energy, range]
var _fires: Array[Vector3] = []
var _statues: Array = [] # [position, yaw, model, scale]
var _towers: Array[Vector2i] = []


func _init(m: WorldMap, a: Dictionary) -> void:
	map = m
	area = a
	for b in map.buildings:
		if _inside(int(b.x), int(b.y)):
			_buildings.append(b)
	for b in _buildings:
		var ground_mat := "flagstone" if b.get("landmark", "") == "emberhall" else "cobblestone"
		for y in range(int(b.y), int(b.y) + int(b.h)):
			for x in range(int(b.x), int(b.x) + int(b.w)):
				covered[y * map.w + x] = ground_mat
	_find_towers()


func _inside(x: int, y: int) -> bool:
	return x >= int(area.x) and y >= int(area.y) and x < int(area.x) + int(area.w) and y < int(area.y) + int(area.h)


func _kit(at: Vector3) -> MeshKit:
	var key := Vector2i(int(at.x / T) / SECTOR, int(at.z / T) / SECTOR)
	if not _kits.has(key):
		_kits[key] = MeshKit.new()
	return _kits[key]


func _model(path: String, xf: Transform3D) -> void:
	if not _models.has(path):
		_models[path] = []
	_models[path].append(xf)


func _center(x: int, y: int) -> Vector3:
	return Vector3((x + 0.5) * T, map.ground(x, y), (y + 0.5) * T)


## Builds everything and returns it as one node.
func build() -> Node3D:
	var root := Node3D.new()
	root.name = "Town"
	for b in _buildings:
		match str(b.get("landmark", "")):
			"emberhall":
				_emberhall(b)
			"belltower":
				_bell_tower(b)
			_:
				_house(b)
	_walls_and_towers()
	_water(root)
	_stations_and_statues()
	_foliage()
	for key in _kits:
		(_kits[key] as MeshKit).commit(root, "Sector_%d_%d" % [key.x, key.y])
	for key in _models:
		# Grass and flowers are split into squares and not drawn far away.
		var parts := str(key).split("|")
		var small := parts.size() > 1
		map.place_model(root, parts[0], _models[key], not small, 70.0 if small else 0.0)
	if not _flowers.is_empty():
		var kinds := ["plants/plant_flowers_mixed", "plants/plant_flowers_pink", "plants/plant_flowers_yellow", "plants/plant_flowers_blue"]
		var split := [[], [], [], []]
		for i in _flowers.size():
			split[i % 4].append(_flowers[i])
		for k in 4:
			map.place_model(root, SCENERY % kinds[k], split[k], false, 90.0)
	for s in _statues:
		root.add_child(Statue.make(s[0], s[1], s[2], s[3]))
	for l in _lights:
		var o := OmniLight3D.new()
		o.position = l[0]
		o.light_color = l[1]
		o.light_energy = l[2]
		o.omni_range = l[3]
		o.shadow_enabled = false
		root.add_child(o)
	for f in _fires:
		root.add_child(Flames.make(f, 1.0))
	return root


# ------------------------------------------------------------------ houses

## Which side the front door is on: 0 south (+z), 1 north, 2 east (+x), 3 west.
func _front(b: Dictionary) -> Array:
	var x0 := int(b.x)
	var y0 := int(b.y)
	var x1 := x0 + int(b.w) - 1
	var y1 := y0 + int(b.h) - 1
	for d in map.doors:
		var dx := int(d.x)
		var dy := int(d.y)
		if dx >= x0 and dx <= x1 and dy >= y0 and dy <= y1:
			var along := 0.0
			var side := 0
			if dy == y1:
				side = 0
			elif dy == y0:
				side = 1
			elif dx == x1:
				side = 2
			else:
				side = 3
			along = (dx + 0.5) * T if side < 2 else (dy + 0.5) * T
			return [side, along]
	# Backdrop houses: face the side with the most street in front of it.
	var best := 0
	var best_n := -1
	for side in 4:
		var n := 0
		if side < 2:
			var yy := y1 + 1 if side == 0 else y0 - 1
			for x in range(x0, x1 + 1):
				n += int(map.walkable(x, yy))
		else:
			var xx := x1 + 1 if side == 2 else x0 - 1
			for y in range(y0, y1 + 1):
				n += int(map.walkable(xx, y))
		if n > best_n:
			best_n = n
			best = side
	return [best, -1.0]


const SHUTTERS := [Color(0.28, 0.46, 0.32), Color(0.26, 0.38, 0.58), Color(0.62, 0.27, 0.2), Color(0.62, 0.5, 0.26), Color(0.35, 0.3, 0.26)]
const PLASTER := [Color(1, 1, 1), Color(1.0, 0.95, 0.86), Color(1.0, 0.9, 0.78), Color(0.98, 0.93, 0.9), Color(0.95, 0.96, 1.0)]


func _house(b: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(b.seed) + 77
	var g := map.ground(int(b.x), int(b.y))
	var W := int(b.w) * T - 0.3
	var D := int(b.h) * T - 0.3
	var mid := Vector3((float(b.x) + float(b.w) * 0.5) * T, g, (float(b.y) + float(b.h) * 0.5) * T)
	var k := _kit(mid)
	var floors := int(b.floors)
	var wall := str(b.wall)
	var detail := bool(b.get("detail", false))
	var front: Array = _front(b)
	var beam := Color(0.42, 0.3, 0.22)
	var shutter: Color = SHUTTERS[rng.randi() % SHUTTERS.size()]
	var has_shutters := rng.randf() < 0.65
	var plaster: Color = PLASTER[rng.randi() % PLASTER.size()]
	var stone_tint := Color(1, 0.97, 0.92).lerp(Color(0.85, 0.85, 0.86), rng.randf())
	if str(b.district) == "hill":
		stone_tint = Color(1, 0.98, 0.94)
	# Footing all round.
	k.block("stone_brick", mid + Vector3(0, 0.22, 0), Vector3(W + 0.2, 0.45, D + 0.2), Color(0.62, 0.6, 0.56))
	var top := 0.0
	var jetty := 0.0
	for f in floors:
		var mat := "stone_brick"
		var tint := stone_tint
		match wall:
			"timber":
				if f == 0 and floors > 1:
					mat = "stone_brick"
				else:
					mat = "plaster"
					tint = plaster
			"plank":
				mat = "planks"
				tint = Color(1, 0.95, 0.9).lerp(Color(0.8, 0.72, 0.65), rng.randf())
			"marble":
				mat = "marble"
				tint = Color(1, 1, 1)
			"guild":
				mat = "stone_brick" if f == 0 else "plaster"
				tint = Color(0.72, 0.62, 0.9)
		if wall == "timber" and f > 0:
			jetty = 0.25 * f
		var fw := W + jetty * 2
		var fd := D + jetty * 2
		var y0 := g + f * FLOOR_H
		k.block(mat, mid + Vector3(0, y0 - g + FLOOR_H * 0.5, 0), Vector3(fw, FLOOR_H, fd), tint)
		# A beam or a stone band between storeys.
		if f > 0:
			var band := beam if wall in ["timber", "plank"] else stone_tint * Color(0.82, 0.8, 0.76)
			k.block("wood_oak" if wall in ["timber", "plank"] else "stone_brick", mid + Vector3(0, y0 - g, 0), Vector3(fw + 0.16, 0.24, fd + 0.16), band)
		if mat == "plaster" and wall == "timber":
			_timber_frame(k, mid, y0, fw, fd, beam)
		if wall == "plank" or (wall == "stone" and true):
			_corner_posts(k, mid, y0, fw, fd, wall, beam, stone_tint)
		_windows(k, rng, mid, y0, fw, fd, f, front, has_shutters, shutter, wall, detail)
		top = y0 + FLOOR_H
	_door(k, mid, g, W + 0.0, D + 0.0, front, wall, detail)
	_roof(k, rng, b, mid, top, W + jetty * 2, D + jetty * 2, wall, plaster, stone_tint, beam)
	if detail:
		_shop_front(b, mid, g, W, D, front)
	elif rng.randf() < 0.45:
		_clutter(rng, mid, g, W, D, front)


## Half-timbering: dark posts, rails and corner braces on plaster walls.
func _timber_frame(k: MeshKit, mid: Vector3, y0: float, W: float, D: float, beam: Color) -> void:
	var h := FLOOR_H
	for face in 4:
		var n := _face_normal(face)
		var along := Vector3(n.z, 0, -n.x) # sideways along the face
		var len := W if face < 2 else D
		var depth := D if face < 2 else W
		var c := Vector3(mid.x, y0, mid.z) + n * (depth * 0.5 + 0.04)
		# Rails at the bottom and top, posts every ~1.8 m.
		k.block_turned("wood_oak", c + Vector3(0, 0.12, 0), Vector3(len, 0.2, 0.1), _yaw(along), beam)
		k.block_turned("wood_oak", c + Vector3(0, h - 0.12, 0), Vector3(len, 0.2, 0.1), _yaw(along), beam)
		var posts := int(max(2, round(len / 1.8))) + 1
		for i in posts:
			var t := -len * 0.5 + len * i / (posts - 1)
			t = clampf(t, -len * 0.5 + 0.1, len * 0.5 - 0.1)
			k.block_turned("wood_oak", c + along * t + Vector3(0, h * 0.5, 0), Vector3(0.18, h, 0.1), _yaw(along), beam)
		# Braces from the corners.
		for s: float in [-1.0, 1.0]:
			var p0: Vector3 = c + along * (len * 0.5 - 0.15) * s + Vector3(0, 0.2, 0)
			var p1: Vector3 = c + along * (len * 0.5 - 1.2) * s + Vector3(0, h * 0.62, 0)
			var d := p1 - p0
			var xa := d.normalized()
			var xf := Transform3D(Basis(xa, n.cross(xa).normalized(), n), (p0 + p1) * 0.5)
			k.box("wood_oak", xf, Vector3(d.length(), 0.14, 0.08), beam)


func _corner_posts(k: MeshKit, mid: Vector3, y0: float, W: float, D: float, wall: String, beam: Color, stone: Color) -> void:
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var p := Vector3(mid.x + sx * (W * 0.5 - 0.1), y0, mid.z + sz * (D * 0.5 - 0.1))
			if wall == "plank":
				k.block("wood_oak", p + Vector3(0, FLOOR_H * 0.5, 0), Vector3(0.34, FLOOR_H, 0.34), beam)
			else:
				# Quoins: big corner stones, a shade lighter, every other course sticking out.
				for i in 5:
					var w := 0.62 if i % 2 == 0 else 0.42
					k.block("stone_brick", p + Vector3(0, 0.3 + i * 0.6, 0), Vector3(w, 0.5, w), stone * Color(1.08, 1.07, 1.05))


func _face_normal(face: int) -> Vector3:
	return [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)][face]


func _yaw(along: Vector3) -> float:
	return atan2(-along.z, along.x)


func _windows(k: MeshKit, rng: RandomNumberGenerator, mid: Vector3, y0: float, W: float, D: float, f: int, front: Array, shutters: bool, shutter: Color, wall: String, detail: bool) -> void:
	var frame_c := Color(0.95, 0.93, 0.88) if wall in ["stone", "marble", "guild"] else Color(0.4, 0.29, 0.21)
	var frame_m := "stone_brick" if wall in ["stone", "marble", "guild"] else "wood_oak"
	for face in 4:
		var n := _face_normal(face)
		var along := Vector3(n.z, 0, -n.x)
		var len := W if face < 2 else D
		var depth := D if face < 2 else W
		var count := int(floor((len - 0.6) / 2.6))
		if count < 1:
			continue
		var yaw := _yaw(along)
		for i in count:
			var t := -len * 0.5 + (i + 0.5) * len / count
			var c := Vector3(mid.x, y0, mid.z) + n * (depth * 0.5) + along * t
			# Leave room for the front door.
			if f == 0 and face == int(front[0]):
				var door_at: float = front[1]
				var door_t := 0.0 if door_at < 0 else (door_at - (mid.x if face < 2 else mid.z)) * (1.0 if along.x + along.z > 0 else -1.0)
				if absf(t - door_t) < 1.3:
					continue
			var ww := 0.85
			var wh := 1.2
			var wy := 1.55
			var wc := c + Vector3(0, wy, 0)
			k.block_turned("glass", wc + n * 0.02, Vector3(ww, wh, 0.04), yaw)
			# Frame, cross bars, sill and lintel.
			k.block_turned(frame_m, wc + n * 0.06 + Vector3(0, wh * 0.5 + 0.06, 0), Vector3(ww + 0.24, 0.14, 0.12), yaw, frame_c)
			k.block_turned(frame_m, wc + n * 0.08 + Vector3(0, -wh * 0.5 - 0.07, 0), Vector3(ww + 0.34, 0.12, 0.2), yaw, frame_c)
			for s: float in [-1.0, 1.0]:
				k.block_turned(frame_m, wc + n * 0.06 + along * (ww * 0.5 + 0.06) * s, Vector3(0.12, wh + 0.1, 0.12), yaw, frame_c)
			k.block_turned("wood_oak", wc + n * 0.05, Vector3(0.06, wh, 0.05), yaw, Color(0.35, 0.26, 0.2))
			k.block_turned("wood_oak", wc + n * 0.05, Vector3(ww, 0.06, 0.05), yaw, Color(0.35, 0.26, 0.2))
			if shutters:
				for s: float in [-1.0, 1.0]:
					k.block_turned("wood_pine", wc + n * 0.07 + along * (ww * 0.5 + 0.36) * s, Vector3(0.44, wh + 0.05, 0.05), yaw, shutter)
			# Window boxes full of flowers on some windows.
			if rng.randf() < (0.35 if detail else 0.22):
				var bx := wc + n * 0.22 + Vector3(0, -wh * 0.5 - 0.22, 0)
				k.block_turned("wood_oak", bx, Vector3(ww + 0.2, 0.26, 0.3), yaw, Color(0.5, 0.36, 0.25))
				_flowers.append(Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(1.0, 0.75, 0.42)), bx + Vector3(0, 0.1, 0)))


func _door(k: MeshKit, mid: Vector3, g: float, W: float, D: float, front: Array, wall: String, detail: bool) -> void:
	var face: int = front[0]
	var n := _face_normal(face)
	var along := Vector3(n.z, 0, -n.x)
	var depth := D if face < 2 else W
	var c := Vector3(mid.x, g, mid.z) + n * (depth * 0.5)
	if float(front[1]) >= 0:
		if face < 2:
			c.x = front[1]
		else:
			c.z = front[1]
	var yaw := _yaw(along)
	var dw := 1.3 if detail else 1.1
	var dh := 2.3
	k.block_turned("wood_oak", c + n * 0.04 + Vector3(0, dh * 0.5 + 0.1, 0), Vector3(dw, dh, 0.08), yaw, Color(0.55, 0.36, 0.22))
	# Planks' dark lines and iron straps.
	for i in 3:
		k.block_turned("iron", c + n * 0.09 + Vector3(0, 0.5 + i * 0.75, 0), Vector3(dw * 0.9, 0.07, 0.03), yaw, Color(0.4, 0.4, 0.42))
	var fm := "stone_brick" if wall in ["stone", "marble", "guild"] else "wood_oak"
	var fc := Color(0.92, 0.9, 0.85) if fm == "stone_brick" else Color(0.38, 0.27, 0.2)
	for s: float in [-1.0, 1.0]:
		k.block_turned(fm, c + n * 0.08 + along * (dw * 0.5 + 0.1) * s + Vector3(0, dh * 0.5 + 0.1, 0), Vector3(0.2, dh + 0.2, 0.16), yaw, fc)
	k.block_turned(fm, c + n * 0.1 + Vector3(0, dh + 0.3, 0), Vector3(dw + 0.6, 0.26, 0.2), yaw, fc)
	k.block_turned("stone_brick", c + n * 0.35 + Vector3(0, 0.08, 0), Vector3(dw + 0.6, 0.16, 0.6), yaw, Color(0.75, 0.73, 0.7))


func _roof(k: MeshKit, rng: RandomNumberGenerator, b: Dictionary, mid: Vector3, top: float, W: float, D: float, wall: String, plaster: Color, stone: Color, beam: Color) -> void:
	var roof := str(b.roof)
	var along_x := W >= D
	var span := (D if along_x else W) + 0.9
	var length := (W if along_x else D) + 0.6
	var thatch := roof == "thatch"
	var rise := clampf(span * (0.5 if thatch else 0.42), 1.6, 5.0)
	var mat := "roof_tiles"
	var c := Color(1, 1, 1)
	match roof:
		"red":
			c = Color(1, 0.95, 0.92).lerp(Color(0.9, 0.78, 0.72), rng.randf())
		"slate":
			mat = "slate"
			c = Color(0.85, 0.9, 1.0).lerp(Color(0.7, 0.74, 0.8), rng.randf())
		"dark":
			mat = "roof_tiles"
			c = Color(0.55, 0.47, 0.45).lerp(Color(0.45, 0.4, 0.42), rng.randf())
		"thatch":
			mat = "thatch"
			c = Color(0.86, 0.76, 0.6).lerp(Color(0.72, 0.64, 0.52), rng.randf())
		"gold":
			mat = "gold"
	var end_mat := "plaster" if wall == "timber" else ("planks" if wall == "plank" else "stone_brick")
	var end_c := plaster if wall == "timber" else (stone if end_mat == "stone_brick" else Color(0.9, 0.85, 0.8))
	var dir := Vector3.RIGHT if along_x else Vector3.BACK
	var eave := Vector3(mid.x, top, mid.z)
	k.gable_roof(mat, end_mat, eave, dir, length, span, rise, 0.35 if thatch else 0.16, c, end_c)
	# The ridge cap.
	var thick := 0.35 if thatch else 0.16
	k.block_turned(mat, eave + Vector3(0, rise + thick * 0.6, 0), Vector3(length, thick + 0.2, 0.3 + thick * 2.0), _yaw(dir), c * Color(0.85, 0.85, 0.85))
	if bool(b.chimney):
		var off := (rng.randf() - 0.5) * length * 0.6
		var side := span * 0.2 * (1.0 if rng.randf() < 0.5 else -1.0)
		var across := Vector3.UP.cross(dir)
		var p := eave + dir * off + across * side
		var h := rise + 1.3
		k.block("stone_brick", p + Vector3(0, h * 0.5, 0), Vector3(0.85, h, 0.85), Color(0.78, 0.72, 0.66))
		k.block("stone_brick", p + Vector3(0, h + 0.08, 0), Vector3(1.05, 0.16, 1.05), Color(0.55, 0.52, 0.5))


## Outside a shop or home you can enter: a hanging sign, a lantern and a few things by the door.
func _shop_front(b: Dictionary, mid: Vector3, g: float, W: float, D: float, front: Array) -> void:
	var face: int = front[0]
	var n := _face_normal(face)
	var along := Vector3(n.z, 0, -n.x)
	var depth := D if face < 2 else W
	var c := Vector3(mid.x, g, mid.z) + n * (depth * 0.5)
	if float(front[1]) >= 0:
		if face < 2:
			c.x = front[1]
		else:
			c.z = front[1]
	var k := _kit(c)
	var yaw := _yaw(along)
	var sp := c + along * 1.5 + Vector3(0, 3.0, 0)
	k.block_turned("iron", sp + n * 0.45, Vector3(0.06, 0.06, 0.9), yaw, Color(0.3, 0.3, 0.32))
	k.block_turned("planks", sp + n * 0.7 + Vector3(0, -0.45, 0), Vector3(0.06, 0.6, 0.8), yaw, Color(0.8, 0.6, 0.4))
	var lp := c - along * 1.2 + n * 0.25 + Vector3(0, 2.4, 0)
	k.block_turned("iron", lp, Vector3(0.28, 0.4, 0.28), yaw, Color(0.25, 0.25, 0.27))
	k.block_turned("glass_lit", lp, Vector3(0.2, 0.3, 0.2), yaw)
	_model(SCENERY % "props/prop_barrel_closed", Transform3D(Basis(Vector3.UP, yaw), c + along * 2.2 + n * 0.5))
	_model(SCENERY % "props/prop_crate_single", Transform3D(Basis(Vector3.UP, yaw + 0.4), c + along * 2.9 + n * 0.45))
	_model(SCENERY % "props/prop_planter", Transform3D(Basis(Vector3.UP, yaw), c - along * 2.2 + n * 0.45))


## Little things outside ordinary houses: a barrel, crates, a bench or a planter, against the wall.
func _clutter(rng: RandomNumberGenerator, mid: Vector3, g: float, W: float, D: float, front: Array) -> void:
	var face: int = front[0]
	var n := _face_normal(face)
	var along := Vector3(n.z, 0, -n.x)
	var depth := D if face < 2 else W
	var len := W if face < 2 else D
	var c := Vector3(mid.x, g, mid.z) + n * (depth * 0.5 + 0.45)
	var yaw := _yaw(along)
	var t := (rng.randf() - 0.5) * (len - 3.0)
	if absf(t) < 1.4:
		t = 1.6 * (1.0 if t >= 0 else -1.0)
	var p := c + along * t
	var pick := rng.randi() % 5
	var what: String = ["props/prop_barrel_closed", "props/prop_crate_stack", "props/prop_bench", "props/prop_planter", "props/prop_sacks"][pick]
	if what == "props/prop_planter" or what == "props/prop_bench":
		_model(SCENERY % what, Transform3D(Basis(Vector3.UP, yaw), p))
	else:
		_model(SCENERY % what, Transform3D(Basis(Vector3.UP, rng.randf() * TAU), p))


# ------------------------------------------------------------------ the Emberhall

## The Emberhall as the lore has it: a white castle-temple on Ember Hill, round
## towers with gold roofs at the corners (the north-east one tallest, with your
## lit window at the top), two square gate towers hung with red and gold
## banners, battlements, arched oak doors with gold bands, the ring-of-fire mark
## over the door, and the Heart's flame burning on its spire.
func _emberhall(b: Dictionary) -> void:
	var g := map.ground(int(b.x) + int(b.w) / 2, int(b.y) + int(b.h) / 2)
	var x0 := float(b.x) * T
	var z0 := float(b.y) * T
	var W := float(b.w) * T
	var D := float(b.h) * T
	var cx := x0 + W * 0.5
	var k := _kit(Vector3(cx, g, z0 + D * 0.5))
	var white := Color(0.97, 0.96, 0.93)
	var shade := Color(0.86, 0.84, 0.8)
	# The hall: a long block, inset so the corner towers stand proud.
	var hx0 := x0 + 3.5
	var hx1 := x0 + W - 3.5
	var hz0 := z0 + 3.0
	var hz1 := z0 + D - 2.5
	var hw := hx1 - hx0
	var hd := hz1 - hz0
	var hc := Vector3((hx0 + hx1) * 0.5, g, (hz0 + hz1) * 0.5)
	var wall_h := 12.0
	k.block("marble", hc + Vector3(0, 0.5, 0), Vector3(hw + 0.6, 1.0, hd + 0.6), shade) # plinth course
	k.block("marble", hc + Vector3(0, wall_h * 0.5, 0), Vector3(hw, wall_h, hd), white)
	# String courses.
	for y: float in [4.2, 8.4]:
		k.block("marble", hc + Vector3(0, y, 0), Vector3(hw + 0.25, 0.3, hd + 0.25), shade)
	# Battlements round the top, with a parapet.
	k.block("marble", hc + Vector3(0, wall_h + 0.2, 0), Vector3(hw + 0.5, 0.4, hd + 0.5), shade)
	var tp := g + wall_h + 0.4
	var corners := [Vector3(hx0 - 0.25, tp, hz0 - 0.25), Vector3(hx1 + 0.25, tp, hz0 - 0.25), Vector3(hx1 + 0.25, tp, hz1 + 0.25), Vector3(hx0 - 0.25, tp, hz1 + 0.25)]
	for i in 4:
		var a: Vector3 = corners[i]
		var c: Vector3 = corners[(i + 1) % 4]
		var inward := (hc - (a + c) * 0.5)
		inward.y = 0
		k.battlements("marble", a + inward.normalized() * 0.2, c + inward.normalized() * 0.2, 0.5, 1.0, white)
	# The great roof: gold, pitched, ridge running north-south, set inside the parapet.
	k.gable_roof("gold", "marble", hc + Vector3(0, wall_h + 0.4, 0), Vector3.BACK, hd - 0.6, hw - 1.4, 6.5, 0.2, Color(1, 1, 1), white)
	k.block_turned("gold", hc + Vector3(0, wall_h + 0.4 + 6.6, 0), Vector3(hd - 0.6, 0.3, 0.4), _yaw(Vector3.BACK), Color(0.9, 0.85, 0.8))
	# Tall arched windows down both long sides and on the back, warm light inside.
	for side: float in [-1.0, 1.0]:
		var n := Vector3(side, 0, 0)
		var xw := hc.x + side * hw * 0.5
		for i in 5:
			var zz := hz0 + 4.0 + i * (hd - 8.0) / 4.0
			_arch_window(k, Vector3(xw, g + 2.6, zz), n, 1.3, 5.2, white)
	for i in 3:
		var xx := hx0 + hw * (i + 1) / 4.0
		_arch_window(k, Vector3(xx, g + 2.6, hz0), Vector3(0, 0, -1), 1.3, 5.2, white)
	# Round towers at the corners, gold cone roofs; the north-east one is the tallest.
	var tower_spots := [Vector3(hx0, g, hz0), Vector3(hx1, g, hz0), Vector3(hx0, g, hz1), Vector3(hx1, g, hz1)]
	for i in 4:
		var p: Vector3 = tower_spots[i]
		var tall := 26.0 if i == 1 else 17.0
		k.cylinder("marble", p, 3.6, 1.0, 16, shade)
		k.cylinder("marble", p, 3.3, tall, 16, white)
		k.cylinder("marble", p + Vector3(0, tall, 0), 3.7, 0.5, 16, shade)
		for m in 10:
			var a := TAU * m / 10.0
			k.block_turned("marble", p + Vector3(cos(a) * 3.45, tall + 1.0, sin(a) * 3.45), Vector3(1.0, 1.0, 0.5), -a + PI * 0.5, white)
		k.cone("gold", p + Vector3(0, tall + 0.5, 0), 3.4, 6.5 if i == 1 else 5.0, 16)
		k.cylinder("gold", p + Vector3(0, tall + (6.4 if i == 1 else 4.9), 0), 0.12, 1.6, 6)
		# Slit windows up the towers.
		var out := (p - hc)
		out.y = 0
		out = out.normalized()
		for s in range(1, int(tall / 4.0)):
			k.block_turned("glass", p + out * 3.28 + Vector3(0, s * 4.0, 0), Vector3(0.35, 1.3, 0.1), _yaw(Vector3(out.z, 0, -out.x)))
		if i == 1:
			# Your room's window at the top of the tall tower, lit.
			var lw := p + out * 3.3 + Vector3(0, tall - 2.4, 0)
			k.block_turned("glass_lit", lw, Vector3(1.1, 1.6, 0.12), _yaw(Vector3(out.z, 0, -out.x)))
			_lights.append([lw + out * 1.2, Color(1, 0.75, 0.45), 1.5, 6.0])
	# Two square gate towers either side of the doors, with banners.
	var front_z := hz1
	for s: float in [-1.0, 1.0]:
		var gp := Vector3(cx + s * 5.2, g, front_z + 0.8)
		k.block("marble", gp + Vector3(0, 8.0, 0), Vector3(4.6, 16.0, 4.6), white)
		k.block("marble", gp + Vector3(0, 0.5, 0), Vector3(5.0, 1.0, 5.0), shade)
		k.block("marble", gp + Vector3(0, 16.2, 0), Vector3(5.0, 0.4, 5.0), shade)
		var c0 := gp + Vector3(-2.4, 16.4, -2.4)
		k.battlements("marble", c0, c0 + Vector3(4.8, 0, 0), 0.45, 1.0, white)
		k.battlements("marble", c0 + Vector3(0, 0, 4.8), c0 + Vector3(4.8, 0, 4.8), 0.45, 1.0, white)
		k.battlements("marble", c0, c0 + Vector3(0, 0, 4.8), 0.45, 1.0, white)
		k.battlements("marble", c0 + Vector3(4.8, 0, 0), c0 + Vector3(4.8, 0, 4.8), 0.45, 1.0, white)
		# The Emberguard's banner: red with a gold border and a gold flame.
		var bp := gp + Vector3(0, 9.5, 2.33)
		k.block("iron", bp + Vector3(0, 3.3, 0.1), Vector3(2.2, 0.1, 0.1), Color(0.3, 0.3, 0.3))
		k.block("cloth", bp, Vector3(1.9, 6.4, 0.05), Color(0.7, 0.1, 0.08))
		k.block("gold", bp + Vector3(0, 0, 0.03), Vector3(1.9, 0.18, 0.04))
		k.block("gold", bp + Vector3(0, 2.9, 0.03), Vector3(1.9, 0.18, 0.04))
		for e: float in [-1.0, 1.0]:
			k.block("gold", bp + Vector3(e * 0.9, 0, 0.03), Vector3(0.14, 6.4, 0.04))
		k.cone("gold", bp + Vector3(0, 0.6, 0.05), 0.5, 1.4, 6)
		k.tri("cloth", bp + Vector3(-0.95, -3.2, 0.03), bp + Vector3(0.95, -3.2, 0.03), bp + Vector3(0, -4.0, 0.03), Vector3(0, 0, 1), Color(0.7, 0.1, 0.08))
		_arch_window(k, gp + Vector3(0, 12.0, 2.3), Vector3(0, 0, 1), 0.8, 2.0, white)
	# The doors: a carved stone arch, a pair of tall oak doors with gold bands and studs.
	var dp := Vector3(cx, g, front_z + 0.05)
	var dw := 4.2
	var dh := 5.6
	k.block("glass", dp + Vector3(0, dh * 0.5, 0.01), Vector3(dw, dh, 0.05), Color(0.2, 0.15, 0.1))
	for s: float in [-1.0, 1.0]:
		var leaf := dp + Vector3(s * dw * 0.25, dh * 0.5 - 0.3, 0.12)
		k.block("wood_oak", leaf, Vector3(dw * 0.5 - 0.06, dh - 0.6, 0.14), Color(0.62, 0.4, 0.24))
		for yb: float in [0.8, 2.4, 4.0]:
			k.block("gold", dp + Vector3(s * dw * 0.25, yb, 0.21), Vector3(dw * 0.5 - 0.2, 0.14, 0.04))
			for st in 4:
				k.block("gold", dp + Vector3(s * (0.35 + st * 0.45), yb + 0.22, 0.21), Vector3(0.08, 0.08, 0.06))
		k.block("gold", dp + Vector3(s * 0.25, 2.6, 0.24), Vector3(0.1, 0.5, 0.1))
	# The arch: two pillars and a ring of carved stones.
	for s: float in [-1.0, 1.0]:
		k.block("marble", dp + Vector3(s * (dw * 0.5 + 0.35), dh * 0.5 - 0.6, 0.25), Vector3(0.7, dh - 1.2, 0.6), shade)
	var r := dw * 0.5 + 0.35
	var arch_y := dh - 1.2
	for i in 9:
		var a := PI * i / 8.0
		var p := dp + Vector3(cos(a) * r, arch_y + sin(a) * r, 0.25)
		k.box("marble", Transform3D(Basis(Vector3.BACK, a - PI * 0.5), p), Vector3(0.75, 0.7, 0.6), shade)
	k.block("marble", dp + Vector3(0, arch_y + r + 0.6, 0.2), Vector3(dw + 2.0, 0.4, 0.5), shade)
	# The ring-of-fire mark over the door.
	var ring := dp + Vector3(0, arch_y + r + 2.2, 0.1)
	for i in 16:
		var a := TAU * i / 16.0
		k.box("ember_glow", Transform3D(Basis(Vector3.BACK, a), ring + Vector3(cos(a), sin(a), 0) * 1.1), Vector3(0.22, 0.5, 0.12))
		k.box("ember_glow", Transform3D(Basis(Vector3.BACK, a + 0.2), ring + Vector3(cos(a + 0.2), sin(a + 0.2), 0) * 1.35), Vector3(0.12, 0.38, 0.1))
	_lights.append([ring + Vector3(0, 0, 1.2), Color(1, 0.6, 0.25), 1.2, 6.0])
	# Lamps either side of the doors.
	for s: float in [-1.0, 1.0]:
		var lp := dp + Vector3(s * 3.4, 3.4, 0.5)
		k.block("iron", lp, Vector3(0.36, 0.5, 0.36), Color(0.2, 0.2, 0.22))
		k.block("glass_lit", lp, Vector3(0.26, 0.38, 0.26))
	# The lantern turret on the ridge, where the Heart's flame burns for all the city to see.
	var sp := Vector3(cx, g + wall_h + 0.4 + 6.0, hc.z)
	k.block("marble", sp + Vector3(0, 2.5, 0), Vector3(3.4, 5.0, 3.4), white)
	k.block("marble", sp + Vector3(0, 5.1, 0), Vector3(3.9, 0.3, 3.9), shade)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.block("marble", sp + Vector3(sx * 1.5, 6.6, sz * 1.5), Vector3(0.5, 2.8, 0.5), white)
	k.block("marble", sp + Vector3(0, 8.1, 0), Vector3(3.9, 0.3, 3.9), shade)
	k.cone("gold", sp + Vector3(0, 8.25, 0), 2.6, 7.0, 4, Color(1, 1, 1), PI * 0.25)
	k.cylinder("gold", sp + Vector3(0, 5.25, 0), 0.9, 0.5, 10, Color(1, 1, 1), true, 1.2)
	_fires.append(sp + Vector3(0, 5.8, 0))
	_lights.append([sp + Vector3(0, 6.6, 0), Color(1, 0.62, 0.28), 3.0, 14.0])


func _arch_window(k: MeshKit, base: Vector3, n: Vector3, w: float, h: float, stone: Color) -> void:
	var along := Vector3(n.z, 0, -n.x)
	var yaw := _yaw(along)
	var c := base + Vector3(0, h * 0.5, 0)
	k.block_turned("glass_lit", c + n * 0.03, Vector3(w, h, 0.06), yaw)
	k.box("glass_lit", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, PI * 0.25), base + Vector3(0, h, 0) + n * 0.03), Vector3(w * 0.707, w * 0.707, 0.06))
	for s: float in [-1.0, 1.0]:
		k.block_turned("marble", c + n * 0.1 + along * (w * 0.5 + 0.12) * s, Vector3(0.24, h, 0.2), yaw, stone)
		k.box("marble", Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.BACK, PI * 0.25 * s), base + Vector3(0, h + w * 0.28, 0) + n * 0.1 + along * (w * 0.27) * s), Vector3(0.24, w * 0.9, 0.2), stone)
	k.block_turned("marble", base + n * 0.14 + Vector3(0, -0.1, 0), Vector3(w + 0.5, 0.2, 0.3), yaw, stone)
	k.block_turned("iron", c + n * 0.06, Vector3(0.05, h, 0.04), yaw, Color(0.3, 0.3, 0.3))


# ------------------------------------------------------------------ bell tower, walls, gates

func _bell_tower(b: Dictionary) -> void:
	var p := Vector3((float(b.x) + float(b.w) * 0.5) * T, map.ground(int(b.x), int(b.y)), (float(b.y) + float(b.h) * 0.5) * T)
	_kit(p).block("stone_brick", p + Vector3(0, 0.4, 0), Vector3(float(b.w) * T - 0.4, 0.8, float(b.h) * T - 0.4), Color(0.8, 0.78, 0.74))
	_model(SCENERY % "buildings/building_bell_tower", Transform3D(Basis.IDENTITY.scaled(Vector3(1.75, 1.75, 1.75)), p + Vector3(0, 0.8, 0)))


func _find_towers() -> void:
	# Wall towers are 3 x 3 squares of "tower" tiles: find their middles.
	for y in range(int(area.y) + 1, int(area.y) + int(area.h) - 1):
		for x in range(int(area.x) + 1, int(area.x) + int(area.w) - 1):
			if map.tile(x, y) != "tower":
				continue
			var all := true
			for dy in [-1, 0, 1]:
				for dx in [-1, 0, 1]:
					if map.tile(x + dx, y + dy) != "tower":
						all = false
			if all:
				_towers.append(Vector2i(x, y))
				for dy in [-1, 0, 1]:
					for dx in [-1, 0, 1]:
						covered[(y + dy) * map.w + x + dx] = "cobblestone"


func _walls_and_towers() -> void:
	for t in _towers:
		var p := _center(t.x, t.y)
		_model(SCENERY % "buildings/building_wall_tower", Transform3D(Basis(Vector3.UP, (t.x * 7 + t.y) % 4 * PI * 0.5).scaled(Vector3(1.0, 1.0, 1.0)), p))
	var wall_kinds := ["rampart", "tower", "gateway"]
	for y in range(int(area.y), int(area.y) + int(area.h)):
		for x in range(int(area.x), int(area.x) + int(area.w)):
			var t := map.tile(x, y)
			if t == "rampart":
				var p := _center(x, y)
				var k := _kit(p)
				var top := p.y + 6.0
				# Battlements on each edge that faces out of the wall.
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if map.tile(x + d.x, y + d.y) in wall_kinds:
						continue
					var n := Vector3(d.x, 0, d.y)
					var along := Vector3(d.y, 0, -d.x)
					var e := Vector3(p.x, top, p.z) + n * (T * 0.5 - 0.25)
					k.block_turned("stone_brick", e + Vector3(0, 0.5, 0) + along * 0.5, Vector3(0.75, 1.0, 0.5), _yaw(along), Color(0.92, 0.9, 0.86))
					k.block_turned("stone_brick", e + Vector3(0, 0.2, 0), Vector3(T, 0.4, 0.5), _yaw(along), Color(0.92, 0.9, 0.86))
					# A darker plinth at the foot of the wall.
					k.block_turned("stone_brick", Vector3(p.x, p.y + 0.4, p.z) + n * (T * 0.5 + 0.05), Vector3(T, 0.8, 0.3), _yaw(along), Color(0.7, 0.68, 0.64))
			elif t == "gateway":
				# An arch over the gate: the wall carries on above it.
				var p := _center(x, y)
				var k := _kit(p)
				k.block("stone_brick", Vector3(p.x, p.y + 5.2, p.z), Vector3(T, 1.6, T), Color(0.9, 0.88, 0.84))
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var nt := map.tile(x + d.x, y + d.y)
					if nt in wall_kinds:
						continue
					var n := Vector3(d.x, 0, d.y)
					var along := Vector3(d.y, 0, -d.x)
					k.block_turned("stone_brick", Vector3(p.x, p.y + 6.5, p.z) + n * (T * 0.5 - 0.25) + along * 0.5, Vector3(0.75, 1.0, 0.5), _yaw(along), Color(0.92, 0.9, 0.86))
					k.block_turned("stone_brick", Vector3(p.x, p.y + 4.3, p.z) + n * (T * 0.5 + 0.02), Vector3(T, 0.3, 0.1), _yaw(along), Color(0.75, 0.72, 0.68))


# ------------------------------------------------------------------ the river

const WATER_Y := -0.3


static var _water_mat: ShaderMaterial
static func water_material() -> ShaderMaterial:
	if _water_mat == null:
		_water_mat = ShaderMaterial.new()
		_water_mat.shader = load("res://assets/shaders/water.gdshader")
		var tex := load("res://assets/textures/water/water_normal.png") as Texture2D
		_water_mat.set_shader_parameter("ripples", tex)
	return _water_mat


## One moving water surface over all the river's tiles, with stone banks (a quay
## in town) down to the riverbed, and mooring posts along the wharf.
func _water(root: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any := false
	for y in range(int(area.y), int(area.y) + int(area.h)):
		for x in range(int(area.x), int(area.x) + int(area.w)):
			var t := map.tile(x, y)
			if t != "water" and t != "bridge":
				continue
			any = true
			var g := map.ground(x, y) + WATER_Y
			var a := Vector3(x * T, g, y * T)
			for v in [a, a + Vector3(T, 0, 0), a + Vector3(T, 0, T), a, a + Vector3(T, 0, T), a + Vector3(0, 0, T)]:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(v.x, v.z) * 0.25)
				st.add_vertex(v)
			if t == "bridge":
				# Low stone parapets along the bridge's sides.
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					if map.tile(x + d.x, y + d.y) == "water":
						var n := Vector3(d.x, 0, d.y)
						var along := Vector3(n.z, 0, -n.x)
						var e := Vector3((x + 0.5) * T, map.ground(x, y), (y + 0.5) * T) + n * (T * 0.5 - 0.2)
						var k := _kit(e)
						k.block_turned("stone_brick", e + Vector3(0, 0.45, 0), Vector3(T, 0.9, 0.4), _yaw(along), Color(0.88, 0.86, 0.82))
						k.block_turned("stone_brick", e + Vector3(0, 0.95, 0), Vector3(T, 0.12, 0.5), _yaw(along), Color(0.95, 0.93, 0.9))
						k.block_turned("stone_brick", e + Vector3(0, -0.9, 0), Vector3(T, 1.0, 0.4), _yaw(along), Color(0.78, 0.76, 0.72))
				continue
			# Banks: a stone face wherever the river meets dry land.
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nt := map.tile(x + d.x, y + d.y)
				if nt == "water" or nt == "bridge" or nt == "void":
					continue
				var n := Vector3(-d.x, 0, -d.y) # faces back into the river
				var along := Vector3(n.z, 0, -n.x)
				var mid := Vector3((x + 0.5) * T, 0, (y + 0.5) * T) - n * (T * 0.5)
				var top := map.ground(x + d.x, y + d.y)
				var k := _kit(mid)
				k.quad("stone_brick", mid - along * (T * 0.5) + Vector3(0, top - 1.4, 0), along * T, Vector3(0, 1.4, 0), Vector2.ZERO, Color(0.78, 0.76, 0.72))
				k.block_turned("stone_brick", mid + Vector3(0, top + 0.06, 0) - n * 0.15, Vector3(T, 0.14, 0.4), _yaw(along), Color(0.9, 0.88, 0.84))
				if nt == "boards" and (x + y) % 3 == 0:
					k.cylinder("wood_oak", mid + n * 0.2 + Vector3(0, top - 1.2, 0), 0.14, 2.0, 8, Color(0.45, 0.33, 0.24))
	if not any:
		return
	var mi := MeshInstance3D.new()
	mi.name = "Water"
	mi.mesh = st.commit()
	mi.material_override = water_material()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi)


# ------------------------------------------------------------------ stations, statues, lanterns

const STATION_MODELS := {
	"furnace": "crafting_stations/station_furnace", "anvil": "crafting_stations/station_anvil",
	"workbench": "crafting_stations/station_workbench", "tanning_rack": "crafting_stations/station_tanning_rack",
	"spinning_wheel": "crafting_stations/station_spinning_wheel", "alchemy_table": "crafting_stations/station_alchemy",
	"altar": "crafting_stations/station_altar", "stove": "crafting_stations/station_stove",
	"chest_farm": "crafting_stations/station_chest_iron_bands", "board": "crafting_stations/station_guild_board",
}
## The Extinguished in the Emberhall's garden: which carved figure each one is.
const EXTINGUISHED := {"extinguished_1": "hero_man", "extinguished_2": "hero_woman", "extinguished_3": "hero_woman", "extinguished_4": "hero_woman"}


func _stations_and_statues() -> void:
	for n in map.npcs:
		var x := int(n.x)
		var y := int(n.y)
		if str(n.get("kind", "")) != "station" or not _inside(x, y):
			continue
		var id := str(n.id)
		var p := _center(x, y)
		if STATION_MODELS.has(id):
			# Face the nearest open ground (where you stand to use it).
			_model(SCENERY % STATION_MODELS[id], Transform3D(Basis(Vector3.UP, _face_open(x, y)), p))
		elif EXTINGUISHED.has(id):
			var k := _kit(p)
			k.block("marble", p + Vector3(0, 0.45, 0), Vector3(1.6, 0.9, 1.6), Color(0.86, 0.84, 0.8))
			k.block("marble", p + Vector3(0, 0.95, 0), Vector3(1.3, 0.1, 1.3), Color(0.95, 0.94, 0.9))
			var to_hall := Vector3(155, p.y, 489) - p
			_statues.append([p + Vector3(0, 1.0, 0), atan2(to_hall.x, to_hall.z), EXTINGUISHED[id], 1.25])
			covered[y * map.w + x] = "grass"
		elif id.begins_with("lantern_") or id == "round_3":
			_lantern(p)


func _face_open(x: int, y: int) -> float:
	for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
		if map.walkable(x + d.x, y + d.y):
			return atan2(float(d.x), float(d.y))
	return 0.0


## A Light the Way lantern: an iron lantern with a warm glow on a short stone post.
func _lantern(p: Vector3) -> void:
	var k := _kit(p)
	k.block("marble", p + Vector3(0, 0.5, 0), Vector3(0.5, 1.0, 0.5), Color(0.9, 0.88, 0.84))
	k.block("iron", p + Vector3(0, 1.1, 0), Vector3(0.6, 0.12, 0.6), Color(0.22, 0.22, 0.24))
	k.block("glass_lit", p + Vector3(0, 1.45, 0), Vector3(0.38, 0.55, 0.38))
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			k.block("iron", p + Vector3(sx * 0.22, 1.45, sz * 0.22), Vector3(0.06, 0.6, 0.06), Color(0.22, 0.22, 0.24))
	k.cone("iron", p + Vector3(0, 1.75, 0), 0.38, 0.35, 4, Color(0.22, 0.22, 0.24), PI * 0.25)
	_lights.append([p + Vector3(0, 1.5, 0), Color(1, 0.72, 0.4), 0.8, 5.0])


# ------------------------------------------------------------------ grass, flowers, bushes

func _foliage() -> void:
	var tufts: Array = []
	var tall: Array[Transform3D] = []
	var bushes: Array[Transform3D] = []
	var flowering: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	var big := int(area.w) * int(area.h) > 20000 # the open countryside: lighter grass
	var by_sector := {}
	for y in range(int(area.y), int(area.y) + int(area.h)):
		for x in range(int(area.x), int(area.x) + int(area.w)):
			var idx := y * map.w + x
			var sk := "%d_%d" % [x / 16, y / 16]
			if not by_sector.has(sk):
				by_sector[sk] = []
			tufts = by_sector[sk]
			if covered.has(idx) and covered[idx] != "grass":
				continue
			var t := map.tile(x, y)
			rng.seed = idx * 7919 + 13
			var g := map.ground(x, y)
			if t == "hedge":
				var p := Vector3((x + 0.5) * T, g, (y + 0.5) * T)
				var s := rng.randf_range(1.05, 1.25)
				var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * 0.85, s)), p)
				(flowering if rng.randf() < 0.25 else bushes).append(xf)
				continue
			if t != "grass" and t != "tree":
				continue
			# Is this lawn by a wall or a path? Edges get a little more growth.
			var garden := g > 2.5 # the Emberhall's garden on Ember Hill
			var n := (1 + rng.randi() % 2) if big else (3 + rng.randi() % 3)
			for i in n:
				var p := Vector3((x + rng.randf()) * T, g, (y + rng.randf()) * T)
				var s := rng.randf_range(0.7, 1.3)
				tufts.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.3), s)), p))
			var fl := 0.5 if garden else 0.14
			if rng.randf() < fl:
				var p := Vector3((x + rng.randf()) * T, g, (y + rng.randf()) * T)
				_flowers.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), p))
			if rng.randf() < 0.05 and t == "grass":
				var p := Vector3((x + rng.randf()) * T, g, (y + rng.randf()) * T)
				tall.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU), p))
			if rng.randf() < (0.06 if garden else 0.015) and t == "grass":
				var p := Vector3((x + 0.5) * T, g, (y + 0.5) * T)
				var s := rng.randf_range(0.6, 0.9)
				(flowering if garden else bushes).append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), p))
	for sk in by_sector:
		_models[SCENERY % "plants/plant_grass_tuft" + "|" + sk] = by_sector[sk]
	_models[SCENERY % "plants/plant_grass_tall"] = tall
	_models[SCENERY % "plants/plant_bush_leafy"] = bushes
	_models[SCENERY % "plants/plant_bush_flowering"] = flowering
