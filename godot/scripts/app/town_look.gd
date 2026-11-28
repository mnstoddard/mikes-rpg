## The look of places: the materials the town kit uses, and the light for each
## kind of area (sunny Heartvale and Emberhold outside, warm lamplight indoors,
## dim caves). The shared art style guide is the starting point; these presets
## are tuned on top of it.
class_name TownLook
extends RefCounted

const MAT_DIR := "res://assets/materials/%s.tres"

## Materials that aren't one of the texture library's: name -> settings.
const SPECIAL := {
	"paint": {"rough": 0.8},
	"glass": {"albedo": Color(0.16, 0.22, 0.3), "rough": 0.08, "metal": 0.4},
	"glass_lit": {"albedo": Color(0.95, 0.75, 0.45), "rough": 0.3, "emit": Color(1.0, 0.72, 0.38), "emit_e": 1.6},
	"fire": {"albedo": Color(1.0, 0.6, 0.2), "emit": Color(1.0, 0.55, 0.18), "emit_e": 5.0, "unshaded": true},
	"ember_glow": {"albedo": Color(1.0, 0.7, 0.3), "emit": Color(1.0, 0.62, 0.25), "emit_e": 3.0},
	"cloth": {"rough": 0.95},
	"marble": {"base": "plaster", "rough": 0.45, "normal": 0.15, "uv": 0.3, "plain": true},
	"marble_floor": {"base": "plaster", "rough": 0.12, "normal": 0.1, "uv": 0.25, "plain": true},
	"gold": {"base": "metal_gold", "rough": 0.38, "metal": 0.65},
	"iron": {"base": "metal_iron"},
}

static var _cache := {}


## The material for a MeshKit key: a library texture ("stone_brick"), or a special one above.
## Kit meshes carry UVs in metres and a tint colour per vertex.
static func material(key: String) -> Material:
	if _cache.has(key):
		return _cache[key]
	var spec: Dictionary = SPECIAL.get(key, {})
	var base: String = spec.get("base", key if not SPECIAL.has(key) else "")
	var m: StandardMaterial3D
	if base != "" and ResourceLoader.exists(MAT_DIR % base):
		m = (load(MAT_DIR % base) as StandardMaterial3D).duplicate() as StandardMaterial3D
		m.uv1_triplanar = false
		m.uv1_world_triplanar = false
		m.uv1_scale = Vector3(0.5, 0.5, 0.5)
	else:
		m = StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	if spec.has("albedo"):
		m.albedo_color = spec.albedo
	if spec.has("rough"):
		m.roughness = spec.rough
		m.roughness_texture = null
	if spec.get("plain", false):
		m.albedo_texture = null # smooth polished stone: keep only the fine bumps
	if spec.has("normal"):
		m.normal_scale = spec.normal
	if spec.has("uv"):
		m.uv1_scale = Vector3(spec.uv, spec.uv, spec.uv)
	if spec.has("metal"):
		m.metallic = spec.metal
	if spec.has("emit"):
		m.emission_enabled = true
		m.emission = spec.emit
		m.emission_energy_multiplier = spec.emit_e
	if spec.get("unshaded", false):
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_cache[key] = m
	return m


static func no_shadow(key: String) -> bool:
	return key in ["fire", "glass", "glass_lit", "ember_glow"]


static var _outdoor: Environment
static var _indoor: Environment
static var _cave: Environment


## Sets the light for an area. Outdoors keeps the shared style guide's sunny day
## (assets/environment/emberfall_day.tres, Heartvale's bright sun); indoors gets
## warm lamplight and caves a dim, cool light. kind: "outdoor", "indoor" or "cave".
static func apply(world_env: WorldEnvironment, sun: DirectionalLight3D, kind: String) -> void:
	if _outdoor == null:
		_outdoor = world_env.environment
	if kind == "outdoor":
		world_env.environment = _outdoor
		if sun:
			sun.visible = true
		return
	if sun:
		sun.visible = false
	var cave := kind == "cave"
	if cave and _cave == null:
		_cave = _lamplight(true)
	if not cave and _indoor == null:
		_indoor = _lamplight(false)
	world_env.environment = _cave if cave else _indoor


static func _lamplight(cave: bool) -> Environment:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.02, 0.03)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.36, 0.4, 0.5) if cave else Color(0.9, 0.85, 0.8)
	env.ambient_light_energy = 0.35 if cave else 0.55
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.ssao_enabled = true
	env.ssao_intensity = 2.0
	env.ssil_enabled = true
	env.ssil_intensity = 1.0
	env.ssr_enabled = not cave # polished marble floors reflect the fire
	env.ssr_max_steps = 48
	env.glow_enabled = true
	env.glow_intensity = 0.7
	env.glow_bloom = 0.08
	env.glow_hdr_threshold = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.1
	return env
