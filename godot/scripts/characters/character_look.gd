## The "lifelike" finish for people and creatures, applied when they appear in
## the world (see Avatar.setup). The .glb files stay as they are; this swaps in
## richer Godot materials:
## - skin: light that soaks into the skin (subsurface scattering), a soft
##   velvet edge glow and a little oily shine, like the Lifelike Heroes page;
## - hair: a stretched strand highlight (anisotropy) and soft back light;
## - eyes: a wet, glassy coat;
## - clothes: a finer weave, so cloth reads as cloth and not as sacking;
## - creatures: soft fur sheen.
## It also hides skin under clothes, so nothing pokes through.
class_name CharacterLook
extends RefCounted

## Materials already upgraded, shared by everyone with the same original
## material (keeps memory and draw-call batching the same as before).
static var _done := {}


static func apply(model: Node, is_person: bool) -> void:
	if is_person:
		Outfit.hide_covered(model)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		for s in m.mesh.get_surface_count():
			var src := m.get_active_material(s)
			if not (src is StandardMaterial3D):
				continue
			var key := src.get_instance_id()
			if not _done.has(key):
				_done[key] = _upgrade(src as StandardMaterial3D, m.name, is_person)
			if _done[key] != src:
				m.set_surface_override_material(s, _done[key])


static func _upgrade(src: StandardMaterial3D, mesh_name: String, is_person: bool) -> Material:
	var n := (src.resource_name + " " + mesh_name).to_lower()
	var m := src.duplicate() as StandardMaterial3D
	if not is_person:
		if n.contains("eye"):
			_glassy_eye(m)
		else:
			_fur(m)
		return m
	if n.contains("skin") or n.begins_with("body"):
		_skin(m)
	elif n.contains("eye"):
		_glassy_eye(m)
	elif n.contains("beard") or n.contains("buzz") or n.contains("stubble"):
		_short_hair(m)
	elif n.contains("hair"):
		_hair(m)
	elif n.contains("lash"):
		m.roughness = 0.9
	elif m.albedo_texture != null:
		_cloth(m)
	else:
		m.roughness = maxf(m.roughness, 0.85)
	return m


static func _skin(m: StandardMaterial3D) -> void:
	m.roughness = 0.6
	m.metallic = 0.0
	m.metallic_specular = 0.32 # skin reflects a little less than plastic
	m.subsurf_scatter_enabled = true
	m.subsurf_scatter_skin_mode = true
	m.subsurf_scatter_strength = 0.5
	# Thin parts (ears, fingers) glow warm when the sun is behind them.
	m.subsurf_scatter_transmittance_enabled = true
	m.subsurf_scatter_transmittance_color = Color(1.0, 0.36, 0.22)
	m.subsurf_scatter_transmittance_depth = 0.35
	m.subsurf_scatter_transmittance_boost = 0.15
	# Velvet edge: skin catches light at grazing angles (the "peach fuzz").
	m.rim_enabled = true
	m.rim = 0.22
	m.rim_tint = 0.75
	m.clearcoat_enabled = true
	m.clearcoat = 0.05
	m.clearcoat_roughness = 0.6


static func _glassy_eye(m: StandardMaterial3D) -> void:
	m.roughness = 0.12
	m.clearcoat_enabled = true
	m.clearcoat = 1.0
	m.clearcoat_roughness = 0.03


static func _hair(m: StandardMaterial3D) -> void:
	m.roughness = 0.5
	m.metallic_specular = 0.55
	# Strands stretch highlights across the hair, not into a round blob.
	m.anisotropy_enabled = true
	m.anisotropy = 0.65
	m.rim_enabled = true
	m.rim = 0.3
	m.rim_tint = 0.9
	m.backlight_enabled = true
	m.backlight = Color(0.22, 0.16, 0.12)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED


## Beards and buzz cuts: short, matte hair over skin.
static func _short_hair(m: StandardMaterial3D) -> void:
	m.roughness = 0.85
	m.metallic_specular = 0.25
	m.clearcoat_enabled = false
	m.rim_enabled = true
	m.rim = 0.2
	m.rim_tint = 0.9


static func _cloth(m: StandardMaterial3D) -> void:
	# The shared cloth textures were sized for 2 m tiles; on a person the weave
	# needs to be about three times finer to look like real fabric.
	var fine := 3.0
	var name := m.resource_name.to_lower()
	var metal := name.contains("plate") or name.contains("mantle") or name.contains("metal")
	if name.contains("boot") or name.contains("belt") or name.contains("glove"):
		fine = 2.0
	elif metal:
		fine = 1.5
	m.uv1_scale = m.uv1_scale * fine
	# Clothes are thin shells: draw both sides, so a fold that turns inside out
	# (a bent knee, a raised arm) never shows a hole.
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.normal_scale = minf(m.normal_scale, 0.6)
	if not metal:
		# Fabric: soft velvet sheen at the edges instead of plastic shine.
		m.rim_enabled = true
		m.rim = 0.18
		m.rim_tint = 0.5
		m.metallic_specular = 0.3
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC


static func _fur(m: StandardMaterial3D) -> void:
	m.rim_enabled = true
	m.rim = 0.3
	m.rim_tint = 0.6
	m.metallic_specular = 0.3
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
