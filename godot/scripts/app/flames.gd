## A living flame: a glowing core and rising sparks, with a flickering light.
## Used for the Heart Shrine, the braziers and the flame on the Emberhall's spire.
class_name Flames
extends Node3D

var _light: OmniLight3D
var _base_energy := 1.0
var _t := 0.0


static func make(at: Vector3, size := 1.0, light_energy := 0.0, light_range := 0.0) -> Flames:
	var f := Flames.new()
	f.position = at
	f._build(size, light_energy, light_range)
	return f


func _build(size: float, light_energy: float, light_range: float) -> void:
	var flame := GPUParticles3D.new()
	flame.amount = int(40 * size) + 10
	flame.lifetime = 0.8
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	pm.emission_sphere_radius = 0.25 * size
	pm.direction = Vector3.UP
	pm.spread = 12.0
	pm.initial_velocity_min = 0.9 * size
	pm.initial_velocity_max = 1.6 * size
	pm.gravity = Vector3(0, 0.6, 0)
	pm.scale_min = 0.7
	pm.scale_max = 1.2
	var curve := Curve.new()
	curve.add_point(Vector2(0, 0.6))
	curve.add_point(Vector2(0.3, 1.0))
	curve.add_point(Vector2(1, 0.0))
	var ct := CurveTexture.new()
	ct.curve = curve
	pm.scale_curve = ct
	var grad := Gradient.new()
	grad.set_color(0, Color(1.0, 0.9, 0.5, 1))
	grad.set_color(1, Color(0.9, 0.2, 0.05, 0))
	grad.add_point(0.4, Color(1.0, 0.55, 0.15, 0.9))
	var gt := GradientTexture1D.new()
	gt.gradient = grad
	pm.color_ramp = gt
	flame.process_material = pm
	var quad := QuadMesh.new()
	quad.size = Vector2(0.55, 0.7) * size
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.vertex_color_use_as_albedo = true
	mat.albedo_texture = _soft_dot()
	mat.albedo_color = Color(2.2, 1.6, 1.0)
	quad.material = mat
	flame.draw_pass_1 = quad
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(flame)
	# Sparks drifting higher.
	var sparks := GPUParticles3D.new()
	sparks.amount = int(14 * size) + 4
	sparks.lifetime = 2.5
	var sm := ParticleProcessMaterial.new()
	sm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	sm.emission_sphere_radius = 0.3 * size
	sm.direction = Vector3.UP
	sm.spread = 25.0
	sm.initial_velocity_min = 1.0
	sm.initial_velocity_max = 2.2
	sm.gravity = Vector3(0, 0.2, 0)
	sm.turbulence_enabled = true
	sm.turbulence_noise_strength = 0.6
	sm.color_ramp = gt
	sparks.process_material = sm
	var sq := QuadMesh.new()
	sq.size = Vector2(0.07, 0.07)
	sq.material = mat
	sparks.draw_pass_1 = sq
	sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sparks)
	if light_energy > 0:
		_light = OmniLight3D.new()
		_light.light_color = Color(1.0, 0.62, 0.3)
		_light.light_energy = light_energy
		_light.omni_range = light_range
		_light.position = Vector3(0, 0.6 * size, 0)
		_light.shadow_enabled = false
		_base_energy = light_energy
		add_child(_light)


static var _dot: Texture2D
static func _soft_dot() -> Texture2D:
	if _dot:
		return _dot
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.width = 64
	t.height = 64
	_dot = t
	return t


func _process(delta: float) -> void:
	if _light:
		_t += delta
		_light.light_energy = _base_energy * (0.88 + 0.08 * sin(_t * 11.0) + 0.05 * sin(_t * 23.0 + 1.3))
