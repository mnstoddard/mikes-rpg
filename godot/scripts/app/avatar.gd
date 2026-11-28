## One person or creature in the world: a model, a name over its head, and
## smooth movement toward where the server says it is.
class_name Avatar
extends Node3D

const PEOPLE_DIR := "res://assets/characters/people/"
const CREATURE_DIR := "res://assets/characters/creatures/"
## Monster kinds whose model has a different name: [folder, file, size].
const MONSTER_MODELS := {
	"spider": ["creature", "giant_spider", 1.0],
	"goblin": ["people", "foe_goblin", 1.0],
	"bandit": ["people", "foe_ashbound_raider", 1.0],
	"ashbound_scout": ["people", "foe_ashbound_scout", 1.0],
}


## The model file for a player ("hero_man"), townsperson (their id, e.g. "maren")
## or monster kind ("wolf"). Townsfolk without their own model get a hero model.
static func model_path(kind: String, look: String) -> Array:
	if kind == "monster":
		if MONSTER_MODELS.has(look):
			var m: Array = MONSTER_MODELS[look]
			return [(CREATURE_DIR + "creature_" if m[0] == "creature" else PEOPLE_DIR) + m[1] + ".glb", m[2]]
		return [CREATURE_DIR + "creature_" + look + ".glb", 1.0]
	if look.begins_with("hero_"):
		return [PEOPLE_DIR + look + ".glb", 1.0]
	var own := PEOPLE_DIR + "npc_" + look + ".glb"
	if ResourceLoader.exists(own):
		return [own, 1.0]
	return [PEOPLE_DIR + ("hero_woman" if hash(look) % 2 == 1 else "hero_man") + ".glb", 1.0]


## How fast the feet travel in each motion at normal playback (metres per
## second, worked out from each motion's leg swing and leg length). Playback is sped up or slowed down to
## match how fast someone really moves, so feet stay planted instead of
## sliding. [walk, run]
const STRIDE := {
	"person": [1.21, 4.0],
	"wolf": [0.64, 2.17], "hollow_wolf": [0.64, 2.17], "alpha_wolf": [0.76, 2.6], "dire_wolf": [0.95, 3.25],
	"chicken": [0.41, 1.1], "boar": [0.43, 1.47], "rat": [0.24, 0.82], "cow": [0.45, 1.5],
	"giant_spider": [0.85, 2.5], "spider": [0.85, 2.5], "thornmother": [2.1, 6.0],
}
const STRIDE_CREATURE := [0.45, 1.3]
## Walking faster than its natural pace: up to this much quicker playback.
## (The game's walking pace is 3.3 m/s, brisk for a person, so the walk plays
## quick steps rather than switching to a jog; feet slide a little at top pace.)
const MAX_STEP_RATE := 1.8
## Everyday motions townsfolk drift into now and then, so a town feels alive.
const FIDGETS := ["look", "talk", "drink"]

var target := Vector3.ZERO
var speed := 3.4 # metres per second; set from the server's step time
var is_moving := false
var _anim: AnimationPlayer
var _idle := ""
var _walk := ""
var _run := ""
var _label: Label3D
var _hp_label: Label3D
var _model: Node3D
var running := false
var _kind := ""
var _stride: Array = STRIDE_CREATURE
var _vel := 0.0 # smoothed real speed, m/s
var _last_pos := Vector3.ZERO
var _one_shot := "" # a motion that plays once (hit, wave...) before going back
var _one_shot_left := 0.0
var _fidget_in := 0.0
var _fidgets: Array = []
var _hp := -1.0
var _face_yaw := NAN # turn to face someone (talking)
var _rng := RandomNumberGenerator.new()


## kind: "player", "npc" or "monster". look: which model ("hero_man", "maren", "wolf"...).
func setup(kind: String, look: String, display_name: String, color: Color) -> void:
	var found := model_path(kind, look)
	var path: String = found[0]
	var scale_by: float = found[1]
	if path != "" and ResourceLoader.exists(path):
		_model = (load(path) as PackedScene).instantiate() as Node3D
	else:
		_model = _capsule(color)
	_model.scale = Vector3.ONE * scale_by
	add_child(_model)
	var is_person := path.contains("/people/")
	CharacterLook.apply(_model, is_person)
	_kind = kind
	_rng.seed = hash(display_name + look)
	_stride = STRIDE["person"] if is_person else STRIDE.get(look, STRIDE_CREATURE)
	_anim = _find_anim(_model)
	if _anim:
		_anim.playback_default_blend_time = 0.3
		for a in _anim.get_animation_list():
			var n := String(a).to_lower()
			if _idle == "" and n.begins_with("idle"):
				_idle = a
			if _walk == "" and n.begins_with("walk"):
				_walk = a
			if _run == "" and n.begins_with("run"):
				_run = a
			if kind == "npc":
				for f in FIDGETS:
					if n.begins_with(f):
						_fidgets.append(a)
		for a in [_idle, _walk, _run]:
			if a != "":
				_anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
		var rest := _rest_anim()
		if rest != "":
			_anim.play(rest)
			# Everyone starts at a different point, so a crowd doesn't breathe in step.
			_anim.seek(_rng.randf() * _anim.current_animation_length, true)
		_fidget_in = _rng.randf_range(4.0, 12.0)
	_label = Label3D.new()
	_label.text = display_name
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.fixed_size = true
	_label.pixel_size = 0.0012
	_label.font_size = 28
	_label.outline_size = 8
	_label.modulate = Color(1, 0.97, 0.88) if kind != "monster" else Color(1, 0.8, 0.7)
	_label.position = Vector3(0, 2.15 * scale_by if kind != "monster" else 1.2 * scale_by, 0)
	add_child(_label)
	_hp_label = Label3D.new()
	_hp_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_hp_label.no_depth_test = true
	_hp_label.fixed_size = true
	_hp_label.pixel_size = 0.0011
	_hp_label.font_size = 22
	_hp_label.outline_size = 6
	_hp_label.modulate = Color(0.55, 1, 0.55)
	_hp_label.position = _label.position + Vector3(0, -0.18, 0)
	_hp_label.visible = false
	add_child(_hp_label)


func set_health(hp: float, max_hp: float) -> void:
	if _hp >= 0.0 and hp < _hp and hp > 0.0:
		play_once("hit")
	_hp = hp
	if max_hp <= 0 or hp >= max_hp:
		_hp_label.visible = false
		return
	_hp_label.visible = true
	var blocks := int(round(10.0 * clampf(hp / max_hp, 0, 1)))
	_hp_label.text = "█".repeat(blocks) + "░".repeat(10 - blocks)
	_hp_label.modulate = Color(0.55, 1, 0.55) if hp / max_hp > 0.35 else Color(1, 0.45, 0.4)


## Jumps straight to a spot (first sighting, or going through a door).
func place(at: Vector3) -> void:
	position = at
	target = at
	_last_pos = at


## Plays a motion once ("hit", "wave", "talk"...), then goes back to what
## they were doing. Does nothing if this model doesn't have it.
func play_once(motion: String, seconds: float = 0.0) -> void:
	if _anim == null:
		return
	for a in _anim.get_animation_list():
		if String(a).begins_with(motion):
			_one_shot = a
			var length := _anim.get_animation(a).length
			_one_shot_left = seconds if seconds > 0.0 else length
			_anim.speed_scale = 1.0
			_anim.play(a, 0.15)
			if _anim.get_animation(a).loop_mode == Animation.LOOP_NONE:
				_one_shot_left = minf(_one_shot_left, length)
			return


## Turns to look at a spot (someone talking to them) and says something.
func greet(from: Vector3) -> void:
	var d := from - position
	if Vector2(d.x, d.z).length() > 0.1:
		_face_yaw = atan2(d.x, d.z)
	play_once("talk", 3.0)


func _process(delta: float) -> void:
	var to := target - position
	var flat := Vector3(to.x, 0, to.z)
	var dist := flat.length()
	if dist > 12.0:
		position = target # too far behind (a door, or lag): jump
		_last_pos = position
		dist = 0.0
	var moving := dist > 0.03
	if moving:
		# Ease into and out of steps instead of starting and stopping dead.
		var want := speed * (1.0 + maxf(0.0, dist - 1.5)) # catch up if falling behind
		var step := minf(dist, want * delta)
		if dist < 0.35:
			step = minf(dist, maxf(step * 0.6, 0.4 * delta))
		position += flat / dist * step
		var face := atan2(flat.x, flat.z)
		rotation.y = lerp_angle(rotation.y, face, minf(1.0, delta * 9.0))
		_face_yaw = NAN
	elif not is_nan(_face_yaw):
		rotation.y = lerp_angle(rotation.y, _face_yaw, minf(1.0, delta * 6.0))
	position.y = lerpf(position.y, target.y, minf(1.0, delta * 10.0))
	# How fast they really moved this frame, smoothed.
	var moved := Vector2(position.x - _last_pos.x, position.z - _last_pos.z).length()
	_last_pos = position
	if delta > 0.0:
		_vel = lerpf(_vel, moved / delta, minf(1.0, delta * 8.0))
	if _anim == null:
		return
	if _one_shot != "":
		_one_shot_left -= delta
		if _one_shot_left > 0.0 and not moving:
			return
		_one_shot = ""
		is_moving = not moving # force the switch below
	if moving != is_moving or (moving and _anim.current_animation != _move_anim()):
		is_moving = moving
		var a := _move_anim() if moving else _rest_anim()
		if a != "":
			_anim.play(a, 0.3)
	if moving:
		# Feet match the ground: play the steps exactly as fast as they move.
		var natural: float = _stride[1] if _anim.current_animation == _run else _stride[0]
		_anim.speed_scale = clampf(maxf(_vel, 0.3) / natural, 0.6, MAX_STEP_RATE)
	else:
		_anim.speed_scale = 1.0
		_fidget(delta)


## Townsfolk at rest now and then look around, chat, wave or have a drink.
func _fidget(delta: float) -> void:
	if _kind != "npc" or _fidgets.is_empty():
		return
	_fidget_in -= delta
	if _fidget_in > 0.0:
		return
	_fidget_in = _rng.randf_range(7.0, 16.0)
	play_once(_fidgets[_rng.randi() % _fidgets.size()], _rng.randf_range(2.5, 4.5))


func _rest_anim() -> String:
	return _idle


func _move_anim() -> String:
	if _run == "":
		return _walk
	if running or (_kind == "monster" and _vel > _stride[0] * 2.2):
		return _run
	return _walk


func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var a := _find_anim(c)
		if a:
			return a
	return null


func _capsule(color: Color) -> Node3D:
	var mi := MeshInstance3D.new()
	var c := CapsuleMesh.new()
	c.radius = 0.35
	c.height = 1.7
	mi.mesh = c
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.7
	mi.material_override = m
	mi.position.y = 0.85
	var n := Node3D.new()
	n.add_child(mi)
	return n
