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


## Sets the sky, sun, fog and ambient light for an area.
## kind: "outdoor", "indoor" or "cave". region: the area id, for regional moods later.
static func apply(env: Environment, sun: DirectionalLight3D, kind: String, _region := "") -> void:
	if kind == "outdoor":
		# Heartvale and Emberhold: a bright, clear, sunny day.
		var sky_mat := ProceduralSkyMaterial.new()
		sky_mat.sky_top_color = Color(0.2, 0.45, 0.85)
		sky_mat.sky_horizon_color = Color(0.66, 0.8, 0.94)
		sky_mat.sky_curve = 0.12
		sky_mat.ground_bottom_color = Color(0.3, 0.38, 0.25)
		sky_mat.ground_horizon_color = Color(0.66, 0.78, 0.86)
		sky_mat.sun_angle_max = 20.0
		sky_mat.sun_curve = 0.1
		var sky := Sky.new()
		sky.sky_material = sky_mat
		env.background_mode = Environment.BG_SKY
		env.sky = sky
		env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		env.ambient_light_energy = 0.75
		env.ambient_light_sky_contribution = 1.0
		env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
		env.ssr_enabled = false
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		env.tonemap_exposure = 1.05
		env.tonemap_white = 6.0
		env.fog_enabled = true
		env.fog_light_color = Color(0.74, 0.85, 0.96)
		env.fog_density = 0.0011
		env.fog_sky_affect = 0.25
		env.fog_aerial_perspective = 0.35
		env.ssao_enabled = true
		env.ssao_radius = 1.2
		env.ssao_intensity = 1.6
		env.ssil_enabled = true
		env.ssil_radius = 4.0
		env.ssil_intensity = 0.8
		env.glow_enabled = true
		env.glow_intensity = 0.4
		env.glow_bloom = 0.03
		env.glow_hdr_threshold = 1.2
		env.adjustment_enabled = true
		env.adjustment_contrast = 1.06
		env.adjustment_saturation = 1.12
		if sun:
			sun.visible = true
			sun.light_color = Color(1.0, 0.95, 0.85)
			sun.light_energy = 2.1
			sun.rotation = Vector3(deg_to_rad(-52), deg_to_rad(-35), 0)
			sun.shadow_enabled = true
			sun.shadow_blur = 1.2
			sun.light_angular_distance = 0.6
			sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
			sun.directional_shadow_max_distance = 140.0
	else:
		# Indoors: warm lamplight and a dark background. Caves: dimmer and cooler.
		var cave := kind == "cave"
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.02, 0.02, 0.03)
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = Color(0.36, 0.4, 0.5) if cave else Color(0.9, 0.85, 0.8)
		env.ambient_light_energy = 0.35 if cave else 0.55
		env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
		env.fog_enabled = false
		env.ssao_enabled = true
		env.ssao_intensity = 2.0
		env.ssil_enabled = true
		env.ssil_intensity = 1.0
		env.glow_enabled = true
		env.glow_intensity = 0.7
		env.glow_bloom = 0.08
		env.glow_hdr_threshold = 0.9
		env.ssr_enabled = not cave # polished marble floors reflect the fire
		env.ssr_max_steps = 48
		env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
		env.tonemap_exposure = 1.1
		if sun:
			sun.visible = false
