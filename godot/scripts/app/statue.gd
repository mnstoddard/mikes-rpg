## A carved white stone statue of a person: one of the character models, held
## still in its standing pose, in marble, on whatever plinth it's given.
class_name Statue
extends Node3D

static var _marble: StandardMaterial3D


static func make(at: Vector3, yaw: float, look: String, size := 1.0) -> Statue:
	var s := Statue.new()
	s.position = at
	s.rotation.y = yaw
	s.scale = Vector3.ONE * size
	var path := "res://assets/characters/people/%s.glb" % look
	if ResourceLoader.exists(path):
		var model := (load(path) as PackedScene).instantiate() as Node3D
		s.add_child(model)
		if _marble == null:
			_marble = StandardMaterial3D.new()
			_marble.albedo_color = Color(0.86, 0.87, 0.89)
			_marble.roughness = 0.5
			_marble.rim_enabled = true
			_marble.rim = 0.25
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			(mi as MeshInstance3D).material_override = _marble
	return s


func _ready() -> void:
	# Hold the standing pose (a moment into the idle motion), then stop: it's stone.
	for ap in find_children("*", "AnimationPlayer", true, false):
		var anim := ap as AnimationPlayer
		for a in anim.get_animation_list():
			if String(a).to_lower().contains("idle"):
				anim.play(a)
				anim.seek(0.4, true)
				anim.pause()
				break
