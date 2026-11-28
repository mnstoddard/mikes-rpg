## Dresses an indoor area: furniture built from the tiles (bookcases full of
## books, beds, tables, iron grilles, braziers with real fire), and for the
## Emberhall its polished marble floor, white walls with gold trim, the Heart
## Shrine's flame on its dais, the Ember Circle's statues and the drifting embers.
class_name InteriorDresser
extends RefCounted

const T := WorldMap.TILE
const SCENERY := "res://assets/scenery/%s.glb"
const WALLS := ["wall", "marblewall", "cavewall", "house"]
const FLOORS := ["marble", "floor", "boards", "carpet", "door", "innerdoor", "glow"]

## The Ember Circle's statues in the great hall: which figure each plinth holds.
const CIRCLE := {
	"circle_aldemar": "hero_man", "circle_vale": "boss_vale", "circle_crowe": "hero_man", "circle_flint": "hero_man",
	"circle_ivy": "hero_woman", "circle_merrow": "hero_woman", "circle_dunn": "hero_man", "circle_reed": "hero_man",
}

var map: WorldMap
var area: Dictionary
var covered := {}
var restyle := {}
var _kit := MeshKit.new()
var _models := {}
var _lights: Array = []
var _fires: Array = [] # [position, size, light energy, light range]
var _statues: Array = []
var _marble := false
var _hall_mid := Vector3.ZERO


func _init(m: WorldMap, a: Dictionary) -> void:
	map = m
	area = a
	# The Emberhall (and any marble room): the dresser draws the floor and walls itself.
	var n := 0
	var sum := Vector3.ZERO
	for y in range(int(a.y), int(a.y) + int(a.h)):
		for x in range(int(a.x), int(a.x) + int(a.w)):
			var t := map.tile(x, y)
			if t == "marblewall" or t == "marble" or t == "carpet":
				_marble = true
			if t == "carpet" or t == "glow":
				sum += Vector3((x + 0.5) * T, 0, (y + 0.5) * T)
				n += 1
	for y in range(int(a.y), int(a.y) + int(a.h)):
		for x in range(int(a.x), int(a.x) + int(a.w)):
			var t := map.tile(x, y)
			if _marble and t != "void":
				covered[y * map.w + x] = ""
			elif t in ["shelf", "bed", "table", "crates", "grille", "statue", "glow", "brazier"]:
				covered[y * map.w + x] = "planks" # furniture stands on plain boards
	if n > 0:
		_hall_mid = sum / n


func build() -> Node3D:
	var root := Node3D.new()
	root.name = "Interior"
	var x0 := int(area.x)
	var y0 := int(area.y)
	var glow: Array[Vector2i] = []
	for y in range(y0, y0 + int(area.h)):
		for x in range(x0, x0 + int(area.w)):
			var t := map.tile(x, y)
			var idx := y * map.w + x
			if not covered.has(idx):
				continue
			var p := Vector3((x + 0.5) * T, map.ground(x, y), (y + 0.5) * T)
			if t in WALLS:
				_wall(x, y, p)
				continue
			if t == "void":
				continue
			_floor(x, y, p, t)
			match t:
				"shelf":
					_bookcase(x, y, p)
				"bed":
					_bed(x, y, p)
				"table":
					_table(p)
				"crates":
					_model(SCENERY % "props/prop_crate_stack", Transform3D(Basis(Vector3.UP, (x + y) % 4 * PI * 0.5), p))
				"grille":
					_grille(x, y, p)
				"statue":
					_statue(x, y, p)
				"brazier":
					_brazier(p)
				"glow":
					glow.append(Vector2i(x, y))
				"innerdoor", "door":
					_door_frame(x, y, p, t == "door")
	if not glow.is_empty():
		_heart_shrine(glow)
	if _marble:
		_sconces()
	_kit.commit(root, "Interior")
	for path in _models:
		map.place_model(root, path, _models[path])
	for s in _statues:
		root.add_child(Statue.make(s[0], s[1], s[2], s[3]))
	for f in _fires:
		root.add_child(Flames.make(f[0], f[1], f[2], f[3]))
	for l in _lights:
		var o := OmniLight3D.new()
		o.position = l[0]
		o.light_color = l[1]
		o.light_energy = l[2]
		o.omni_range = l[3]
		o.omni_attenuation = 1.2
		root.add_child(o)
	if not glow.is_empty():
		root.add_child(_embers())
	return root


func _model(path: String, xf: Transform3D) -> void:
	if not _models.has(path):
		_models[path] = []
	_models[path].append(xf)


func _is_wall(x: int, y: int) -> bool:
	return map.tile(x, y) in WALLS or map.tile(x, y) == "void"


## The direction from a tile to the wall it backs onto (or zero).
func _wall_dir(x: int, y: int) -> Vector2i:
	for d: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]:
		if _is_wall(x + d.x, y + d.y):
			return d
	return Vector2i.ZERO


# ------------------------------------------------------------------ floors and walls

func _floor(x: int, y: int, p: Vector3, t: String) -> void:
	var base := map.tile(x, y)
	if not _marble:
		return # ordinary rooms keep WorldMap's floor
	# Polished marble in big squares, two shades like a chessboard.
	for i in 2:
		for j in 2:
			var light := (x * 2 + i + y * 2 + j) % 2 == 0
			var c := Color(0.96, 0.95, 0.93) if light else Color(0.66, 0.64, 0.62)
			_kit.quad("marble_floor", Vector3(x * T + i, p.y, y * T + j + 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector2.ZERO, c)
	if base == "carpet":
		_kit.block("cloth", p + Vector3(0, 0.02, 0), Vector3(T, 0.04, T), Color(0.62, 0.08, 0.07))
		# Gold edging where the carpet ends.
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			if map.tile(x + d.x, y + d.y) != "carpet":
				var n := Vector3(d.x, 0, d.y)
				var along := Vector3(d.y, 0, -d.x)
				_kit.block_turned("gold", p + n * (T * 0.5 - 0.14) + Vector3(0, 0.045, 0), Vector3(T, 0.02, 0.1), atan2(-along.z, along.x))
				_kit.block_turned("cloth", p + n * (T * 0.5 - 0.06) + Vector3(0, 0.03, 0), Vector3(T, 0.02, 0.1), atan2(-along.z, along.x), Color(0.85, 0.65, 0.25))


func _wall(x: int, y: int, p: Vector3) -> void:
	var h := 4.6
	# A wall tile standing on its own in a room is a column.
	var walls := 0
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		if map.tile(x + d.x, y + d.y) in WALLS:
			walls += 1
	if walls == 0:
		_floor(x, y, p, "marble")
		_kit.block("marble", p + Vector3(0, 0.2, 0), Vector3(1.5, 0.4, 1.5), Color(0.8, 0.78, 0.74))
		_kit.cylinder("marble", p + Vector3(0, 0.4, 0), 0.6, 0.25, 16, Color(0.9, 0.88, 0.85))
		_kit.cylinder("marble", p + Vector3(0, 0.65, 0), 0.5, h - 1.3, 16, Color(0.97, 0.96, 0.94), false, 0.45)
		_kit.cylinder("gold", p + Vector3(0, h - 0.65, 0), 0.47, 0.15, 16)
		_kit.cylinder("marble", p + Vector3(0, h - 0.5, 0), 0.5, 0.3, 16, Color(0.92, 0.9, 0.87), true, 0.75)
		_kit.block("marble", p + Vector3(0, h - 0.1, 0), Vector3(1.6, 0.25, 1.6), Color(0.9, 0.88, 0.85))
		return
	_kit.block("marble", Vector3(p.x, p.y + h * 0.5, p.z), Vector3(T, h, T), Color(0.97, 0.96, 0.93))
	# Trim facing the room: a skirting stone, a gold rail and a cornice at the top.
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var nt := map.tile(x + d.x, y + d.y)
		if nt in WALLS or nt == "void" or nt == "":
			continue
		var n := Vector3(d.x, 0, d.y)
		var along := Vector3(d.y, 0, -d.x)
		var yaw := atan2(-along.z, along.x)
		var face := Vector3(p.x, p.y, p.z) + n * T * 0.5
		_kit.block_turned("marble", face + n * 0.06 + Vector3(0, 0.22, 0), Vector3(T, 0.44, 0.12), yaw, Color(0.8, 0.78, 0.74))
		_kit.block_turned("gold", face + n * 0.03 + Vector3(0, 1.1, 0), Vector3(T, 0.07, 0.05), yaw)
		_kit.block_turned("marble", face + n * 0.1 + Vector3(0, h - 0.15, 0), Vector3(T, 0.3, 0.2), yaw, Color(0.9, 0.88, 0.84))
		_kit.block_turned("gold", face + n * 0.21 + Vector3(0, h - 0.32, 0), Vector3(T, 0.05, 0.03), yaw)
		# A pilaster every few tiles.
		if (x + y) % 3 == 0:
			_kit.block_turned("marble", face + n * 0.12 + Vector3(0, h * 0.5, 0), Vector3(0.55, h, 0.24), yaw, Color(0.93, 0.91, 0.88))
			_kit.block_turned("gold", face + n * 0.25 + Vector3(0, h - 0.6, 0), Vector3(0.6, 0.12, 0.04), yaw)


func _door_frame(x: int, y: int, p: Vector3, outside: bool) -> void:
	# Which way the wall runs through this door.
	var along_x := _is_wall(x - 1, y) or _is_wall(x + 1, y)
	var along := Vector3.RIGHT if along_x else Vector3.BACK
	var yaw := atan2(-along.z, along.x)
	var c := Color(0.85, 0.83, 0.79)
	for s: float in [-1.0, 1.0]:
		_kit.block_turned("marble", p + along * (T * 0.5 - 0.15) * s + Vector3(0, 1.6, 0), Vector3(0.3, 3.2, T * 0.9), yaw, c)
	_kit.block_turned("marble", p + Vector3(0, 3.9, 0), Vector3(T, 1.4, T * 0.9), yaw, Color(0.97, 0.96, 0.93))
	_kit.block_turned("gold", p + Vector3(0, 3.25, 0), Vector3(T, 0.1, T * 0.95), yaw)
	if outside:
		# Daylight beyond the front doors.
		_kit.block_turned("glass_lit", p + Vector3(0, 1.6, 0), Vector3(T - 0.6, 3.1, 0.05), yaw + PI * 0.5 * 0.0)


# ------------------------------------------------------------------ furniture

func _bookcase(x: int, y: int, p: Vector3) -> void:
	var d := _wall_dir(x, y)
	var back := Vector3(d.x, 0, d.y)
	if d == Vector2i.ZERO:
		back = Vector3(0, 0, -1)
	var along := Vector3(back.z, 0, -back.x)
	var yaw := atan2(-along.z, along.x)
	var c := p + back * (T * 0.5 - 0.35)
	var wood := Color(0.55, 0.37, 0.24)
	var h := 2.6
	_kit.block_turned("wood_oak", c + Vector3(0, h * 0.5, 0) + back * 0.25, Vector3(T - 0.1, h, 0.08), yaw, wood * Color(0.8, 0.8, 0.8))
	for s: float in [-1.0, 1.0]:
		_kit.block_turned("wood_oak", c + along * (T * 0.5 - 0.1) * s + Vector3(0, h * 0.5, 0), Vector3(0.1, h, 0.6), yaw, wood)
	var rng := RandomNumberGenerator.new()
	rng.seed = x * 131 + y
	for shelf in 5:
		var sy := 0.08 + shelf * 0.55
		_kit.block_turned("wood_oak", c + Vector3(0, sy, 0), Vector3(T - 0.2, 0.06, 0.56), yaw, wood)
		if shelf == 4:
			break
		var u := -T * 0.5 + 0.16
		while u < T * 0.5 - 0.3:
			var bw := rng.randf_range(0.06, 0.12)
			var bh := rng.randf_range(0.32, 0.46)
			var col := Color.from_hsv(rng.randf(), rng.randf_range(0.35, 0.7), rng.randf_range(0.3, 0.6))
			if rng.randf() < 0.08:
				u += 0.15 # a gap
				continue
			_kit.block_turned("paint", c + along * (u + bw * 0.5) + Vector3(0, sy + 0.03 + bh * 0.5, 0) + back * 0.02, Vector3(bw, bh, rng.randf_range(0.3, 0.42)), yaw, col)
			u += bw + 0.01
	_kit.block_turned("wood_oak", c + Vector3(0, h, 0), Vector3(T, 0.12, 0.66), yaw, wood * Color(0.85, 0.85, 0.85))


func _bed(x: int, y: int, p: Vector3) -> void:
	var d := _wall_dir(x, y)
	var head := Vector3(d.x, 0, d.y) if d != Vector2i.ZERO else Vector3(0, 0, -1)
	var side := Vector3(head.z, 0, -head.x)
	var yaw := atan2(-side.z, side.x)
	var c := p + head * 0.0
	_kit.block_turned("wood_oak", c + Vector3(0, 0.3, 0), Vector3(1.1, 0.3, 1.95), yaw, Color(0.55, 0.38, 0.25))
	_kit.block_turned("linen", c + Vector3(0, 0.52, 0), Vector3(1.0, 0.16, 1.85), yaw, Color(0.95, 0.93, 0.88))
	_kit.block_turned("cloth", c + Vector3(0, 0.6, 0) - head * 0.25, Vector3(1.06, 0.06, 1.3), yaw, Color(0.6, 0.12, 0.1))
	_kit.block_turned("linen", c + Vector3(0, 0.66, 0) + head * 0.7, Vector3(0.8, 0.12, 0.35), yaw, Color(1, 1, 1))
	_kit.block_turned("wood_oak", c + Vector3(0, 0.6, 0) + head * 0.95, Vector3(1.1, 1.0, 0.08), yaw, Color(0.5, 0.34, 0.22))


func _table(p: Vector3) -> void:
	var wood := Color(0.6, 0.42, 0.28)
	_kit.block("wood_oak", p + Vector3(0, 0.8, 0), Vector3(1.4, 0.08, 0.9), wood)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			_kit.block("wood_oak", p + Vector3(sx * 0.6, 0.4, sz * 0.36), Vector3(0.08, 0.8, 0.08), wood * Color(0.85, 0.85, 0.85))
	_kit.cylinder("linen", p + Vector3(0.3, 0.84, 0.1), 0.04, 0.22, 6, Color(1, 0.97, 0.9))
	_kit.block("ember_glow", p + Vector3(0.3, 1.1, 0.1), Vector3(0.03, 0.06, 0.03))
	_lights.append([p + Vector3(0.3, 1.3, 0.1), Color(1, 0.72, 0.42), 0.5, 3.5])


func _grille(x: int, y: int, p: Vector3) -> void:
	var along_x := map.tile(x - 1, y) in ["grille", "marblewall", "wall"] or map.tile(x + 1, y) in ["grille", "marblewall", "wall"]
	var along := Vector3.RIGHT if along_x else Vector3.BACK
	var yaw := atan2(-along.z, along.x)
	var iron := Color(0.22, 0.22, 0.24)
	for i in 9:
		var u := -T * 0.5 + 0.11 + i * (T - 0.22) / 8.0
		_kit.block_turned("iron", p + along * u + Vector3(0, 1.7, 0), Vector3(0.06, 3.4, 0.06), yaw, iron)
	for yy: float in [0.3, 1.7, 3.2]:
		_kit.block_turned("iron", p + Vector3(0, yy, 0), Vector3(T, 0.1, 0.1), yaw, iron)
	for i in 9:
		var u := -T * 0.5 + 0.11 + i * (T - 0.22) / 8.0
		_kit.cone("iron", p + along * u + Vector3(0, 3.4, 0), 0.07, 0.2, 4, iron)


func _statue(x: int, y: int, p: Vector3) -> void:
	_kit.block("marble", p + Vector3(0, 0.5, 0), Vector3(1.5, 1.0, 1.5), Color(0.84, 0.82, 0.78))
	_kit.block("marble", p + Vector3(0, 1.05, 0), Vector3(1.25, 0.1, 1.25), Color(0.95, 0.94, 0.9))
	_kit.block("gold", p + Vector3(0, 0.6, 0.76), Vector3(0.7, 0.3, 0.03))
	var look := ""
	for n in map.npcs:
		if int(n.x) == x and int(n.y) == y and CIRCLE.has(str(n.id)):
			look = CIRCLE[str(n.id)]
	if look == "":
		return # Wick's empty plinth
	var to := _hall_mid - p
	_statues.append([p + Vector3(0, 1.1, 0), atan2(to.x, to.z), look, 1.3])


func _brazier(p: Vector3) -> void:
	var iron := Color(0.25, 0.24, 0.24)
	for i in 3:
		var a := TAU * i / 3.0
		var foot := p + Vector3(cos(a) * 0.45, 0, sin(a) * 0.45)
		var xf := Transform3D(Basis(Vector3(-sin(a), 0, cos(a)), 0.25), (foot + p + Vector3(0, 1.0, 0)) * 0.5)
		_kit.box("iron", xf, Vector3(0.07, 1.05, 0.07), iron)
	_kit.cylinder("iron", p + Vector3(0, 0.95, 0), 0.32, 0.3, 10, iron, true, 0.55)
	_kit.cylinder("ember_glow", p + Vector3(0, 1.18, 0), 0.45, 0.05, 10)
	_fires.append([p + Vector3(0, 1.25, 0), 0.9, 2.2, 10.0])


## The Heart Shrine: a round marble dais with steps, a gold-rimmed bowl and its great flame.
func _heart_shrine(tiles: Array[Vector2i]) -> void:
	var lo := Vector2(1e9, 1e9)
	var hi := Vector2(-1e9, -1e9)
	for t in tiles:
		lo = Vector2(minf(lo.x, t.x), minf(lo.y, t.y))
		hi = Vector2(maxf(hi.x, t.x + 1), maxf(hi.y, t.y + 1))
	var c := Vector3((lo.x + hi.x) * 0.5 * T, map.ground(tiles[0].x, tiles[0].y), (lo.y + hi.y) * 0.5 * T)
	var r := minf(hi.x - lo.x, hi.y - lo.y) * T * 0.5
	_kit.cylinder("marble", c, r, 0.3, 32, Color(0.86, 0.84, 0.8))
	_kit.cylinder("gold", c + Vector3(0, 0.3, 0), r - 0.05, 0.04, 32)
	_kit.cylinder("marble", c + Vector3(0, 0.3, 0), r - 0.7, 0.3, 32, Color(0.94, 0.92, 0.88))
	_kit.cylinder("marble", c + Vector3(0, 0.6, 0), r - 1.4, 0.3, 32, Color(0.98, 0.97, 0.94))
	_kit.cylinder("marble", c + Vector3(0, 0.9, 0), 1.0, 0.9, 16, Color(0.9, 0.88, 0.84), true, 0.7)
	_kit.cylinder("gold", c + Vector3(0, 1.8, 0), 0.75, 0.35, 16, Color(1, 1, 1), true, 1.25)
	_kit.cylinder("ember_glow", c + Vector3(0, 2.1, 0), 1.1, 0.06, 16)
	_fires.append([c + Vector3(0, 2.2, 0), 2.6, 5.0, 22.0])


## Gilded wall lamps round the marble rooms, each with a candle-warm glow.
func _sconces() -> void:
	var placed: Array[Vector3] = []
	for y in range(int(area.y), int(area.y) + int(area.h)):
		for x in range(int(area.x), int(area.x) + int(area.w)):
			if not map.tile(x, y) in WALLS:
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var nt := map.tile(x + d.x, y + d.y)
				if nt != "marble" and nt != "carpet":
					continue
				var p := Vector3((x + 0.5) * T, map.ground(x, y), (y + 0.5) * T) + Vector3(d.x, 0, d.y) * (T * 0.5 + 0.12)
				var near := false
				for q in placed:
					if q.distance_to(p) < 9.0:
						near = true
				if near:
					continue
				placed.append(p)
				var n := Vector3(d.x, 0, d.y)
				_kit.block("gold", p + Vector3(0, 2.6, 0), Vector3(0.22, 0.4, 0.22))
				_kit.block("gold", p + n * 0.15 + Vector3(0, 2.85, 0), Vector3(0.3, 0.06, 0.3))
				_kit.cylinder("linen", p + n * 0.15 + Vector3(0, 2.88, 0), 0.05, 0.25, 6, Color(1, 0.97, 0.9))
				_kit.block("ember_glow", p + n * 0.15 + Vector3(0, 3.17, 0), Vector3(0.04, 0.08, 0.04))
				_lights.append([p + n * 0.5 + Vector3(0, 3.0, 0), Color(1, 0.75, 0.45), 0.9, 6.5])


## Small embers drifting up through the great hall's air, one for every hero honoured.
func _embers() -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = 90
	p.lifetime = 9.0
	p.preprocess = 9.0
	p.position = _hall_mid + Vector3(0, 0.5, 0)
	p.visibility_aabb = AABB(Vector3(-20, -2, -30), Vector3(40, 16, 60))
	var m := ParticleProcessMaterial.new()
	m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	m.emission_box_extents = Vector3(9, 0.5, 18)
	m.direction = Vector3.UP
	m.spread = 20.0
	m.initial_velocity_min = 0.25
	m.initial_velocity_max = 0.6
	m.gravity = Vector3(0, 0.05, 0)
	m.turbulence_enabled = true
	m.turbulence_noise_strength = 0.4
	m.turbulence_noise_scale = 3.0
	var grad := Gradient.new()
	grad.set_color(0, Color(1, 0.7, 0.3, 0))
	grad.set_color(1, Color(1, 0.4, 0.1, 0))
	grad.add_point(0.15, Color(1, 0.75, 0.35, 1))
	grad.add_point(0.8, Color(1, 0.5, 0.2, 0.8))
	var gt := GradientTexture1D.new()
	gt.gradient = grad
	m.color_ramp = gt
	p.process_material = m
	var q := QuadMesh.new()
	q.size = Vector2(0.08, 0.08)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_color = Color(3, 2, 1.2)
	mat.albedo_texture = Flames._soft_dot()
	q.material = mat
	p.draw_pass_1 = q
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p
