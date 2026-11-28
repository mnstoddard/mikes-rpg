## A little modelling kit: boxes, slopes, cylinders and cones added to one big
## mesh per material, then turned into a few MeshInstance3D nodes. Used to build
## the town's houses, the Emberhall and the furniture from code, so hundreds of
## buildings cost only a handful of draw calls.
##
## Every face gets UVs in metres (u along the face, v up it), so a brick or
## roof-tile texture keeps the same size on every wall and its rows stay level.
## Each vertex also carries a colour that tints the texture, which is how one
## plaster texture gives cream, white and ochre houses.
class_name MeshKit
extends RefCounted

const MAT_DIR := "res://assets/materials/%s.tres"

var _tools := {} # material key -> SurfaceTool
var _counts := {} # material key -> vertices so far
var color := Color.WHITE


func _st(mat: String) -> SurfaceTool:
	if not _tools.has(mat):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_tools[mat] = st
		_counts[mat] = 0
	return _tools[mat]


func is_empty() -> bool:
	return _tools.is_empty()


## One flat four-sided face: corner a, then along `u`, then up `v`.
## Faces point toward u x v. `uv0` shifts where the texture starts.
func quad(mat: String, a: Vector3, u: Vector3, v: Vector3, uv0 := Vector2.ZERO, c := color) -> void:
	var st := _st(mat)
	var n := u.cross(v).normalized()
	var lu := u.length()
	var lv := v.length()
	var pts := [a, a + u, a + u + v, a + v]
	var uvs := [uv0, uv0 + Vector2(lu, 0), uv0 + Vector2(lu, -lv), uv0 + Vector2(0, -lv)]
	var tan := Plane(u.normalized(), 1.0)
	# Godot draws the side whose corners run clockwise, so the order is 0, 2, 1 / 0, 3, 2.
	for i in [0, 2, 1, 0, 3, 2]:
		st.set_color(c)
		st.set_normal(n)
		st.set_tangent(tan)
		st.set_uv(uvs[i])
		st.add_vertex(pts[i])
	_counts[mat] += 6


## A triangle (corners in any order; it faces toward `facing`).
func tri(mat: String, a: Vector3, b: Vector3, d: Vector3, facing: Vector3, c := color) -> void:
	var st := _st(mat)
	var n := (b - a).cross(d - a).normalized()
	if n.dot(facing) < 0:
		var t := b
		b = d
		d = t
		n = -n
	# UVs: project onto the face's own sideways and up directions.
	var side := Vector3.UP.cross(n).normalized() if absf(n.y) < 0.95 else Vector3.RIGHT
	var up := n.cross(side).normalized()
	var tan := Plane(side, 1.0)
	for p in [a, d, b]:
		st.set_color(c)
		st.set_normal(n)
		st.set_tangent(tan)
		st.set_uv(Vector2(p.dot(side), -p.dot(up)))
		st.add_vertex(p)
	_counts[mat] += 3


## A box. `xf` places and turns it (its middle is at xf.origin); size is width, height, depth.
## `skip_bottom` leaves the underside off (it's never seen on things standing on the ground).
func box(mat: String, xf: Transform3D, size: Vector3, c := color, skip_bottom := true) -> void:
	var h := size * 0.5
	var bx := xf.basis.x
	var by := xf.basis.y
	var bz := xf.basis.z
	var o := xf.origin
	var X := bx * size.x
	var Y := by * size.y
	var Z := bz * size.z
	var c0 := o - bx * h.x - by * h.y - bz * h.z
	# front (+z), back (-z), right (+x), left (-x), top, bottom
	quad(mat, c0 + Z, X, Y, Vector2.ZERO, c)
	quad(mat, c0 + X, -X, Y, Vector2.ZERO, c)
	quad(mat, c0 + X + Z, -Z, Y, Vector2.ZERO, c)
	quad(mat, c0, Z, Y, Vector2.ZERO, c)
	quad(mat, c0 + Y + Z, X, -Z, Vector2.ZERO, c)
	if not skip_bottom:
		quad(mat, c0, X, Z, Vector2.ZERO, c)


## Box with its middle at `at`, level (no turn).
func block(mat: String, at: Vector3, size: Vector3, c := color) -> void:
	box(mat, Transform3D(Basis.IDENTITY, at), size, c)


## A box turned `yaw` radians about the vertical.
func block_turned(mat: String, at: Vector3, size: Vector3, yaw: float, c := color) -> void:
	box(mat, Transform3D(Basis(Vector3.UP, yaw), at), size, c)


## A round post or tower: `base` is the middle of its foot.
func cylinder(mat: String, base: Vector3, r: float, height: float, sides := 12, c := color, top := true, r_top := -1.0) -> void:
	if r_top < 0:
		r_top = r
	var st := _st(mat)
	var circ := TAU * r
	for i in sides:
		var a0 := TAU * i / sides
		var a1 := TAU * (i + 1) / sides
		var d0 := Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), 0, sin(a1))
		var p := [base + d0 * r, base + d1 * r, base + d1 * r_top + Vector3.UP * height, base + d0 * r_top + Vector3.UP * height]
		var slope := (r - r_top) / height
		var n0 := (d0 + Vector3.UP * slope).normalized()
		var n1 := (d1 + Vector3.UP * slope).normalized()
		var u0 := circ * i / sides
		var u1 := circ * (i + 1) / sides
		var uvs := [Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, -height), Vector2(u0, -height)]
		var ns := [n0, n1, n1, n0]
		# Corners here run the other way round (seen from outside), so this order faces out.
		for k in [0, 1, 2, 0, 2, 3]:
			st.set_color(c)
			st.set_normal(ns[k])
			st.set_tangent(Plane(Vector3(-ns[k].z, 0, ns[k].x).normalized(), 1.0))
			st.set_uv(uvs[k])
			st.add_vertex(p[k])
		_counts[mat] += 6
		if top:
			tri(mat, base + Vector3.UP * height, p[2], p[3], Vector3.UP, c)


## A pointed roof (cone) or a pyramid (sides = 4).
func cone(mat: String, base: Vector3, r: float, height: float, sides := 12, c := color, turn := 0.0) -> void:
	var st := _st(mat)
	var tip := base + Vector3.UP * height
	var slant := Vector2(r, height).length()
	for i in sides:
		var a0 := TAU * i / sides + turn
		var a1 := TAU * (i + 1) / sides + turn
		var p0 := base + Vector3(cos(a0), 0, sin(a0)) * r
		var p1 := base + Vector3(cos(a1), 0, sin(a1)) * r
		var mid := (a0 + a1) * 0.5
		var n := Vector3(cos(mid) * height, r, sin(mid) * height).normalized()
		var w := (p1 - p0).length()
		var pts := [p0, p1, tip]
		var uvs := [Vector2(0, 0), Vector2(w, 0), Vector2(w * 0.5, -slant)]
		for k in [0, 1, 2]:
			st.set_color(c)
			st.set_normal(n)
			st.set_tangent(Plane((p1 - p0).normalized(), 1.0))
			st.set_uv(uvs[k])
			st.add_vertex(pts[k])
		_counts[mat] += 3


## A pitched (gable) roof over a rectangle, ridge running along `along` (unit vector, level).
## `mid` is the middle of the eaves level; length is along the ridge, span across it.
## The two slopes get roof material, the triangle ends get `end_mat`.
func gable_roof(mat: String, end_mat: String, mid: Vector3, along: Vector3, length: float, span: float, rise: float, thick: float, c := color, end_c := color) -> void:
	var across := Vector3.UP.cross(along).normalized() # points to one side
	var L := along * (length * 0.5)
	var S := across * (span * 0.5)
	var R := Vector3.UP * rise
	var ridge0 := mid - L + R
	# The two slopes, each a slab `thick` deep: top, underside and the eave edge.
	for side in [1.0, -1.0]:
		var eave0: Vector3 = mid - L + S * side
		var down: Vector3 = eave0 - ridge0 # from ridge to eave
		var u := L * 2.0
		var normal := u.cross(down) if side > 0 else down.cross(u)
		var lift := normal.normalized() * thick
		if side > 0:
			quad(mat, ridge0 + lift, u, down, Vector2.ZERO, c)
			quad(mat, ridge0, down, u, Vector2.ZERO, c * Color(0.75, 0.75, 0.75)) # underside
			quad(mat, eave0, lift, u, Vector2.ZERO, c) # eave edge
		else:
			quad(mat, ridge0 + lift + u, -u, down, Vector2.ZERO, c)
			quad(mat, ridge0 + u, down, -u, Vector2.ZERO, c * Color(0.75, 0.75, 0.75))
			quad(mat, eave0 + u, lift, -u, Vector2.ZERO, c)
	# The triangle ends.
	for e in [-1.0, 1.0]:
		var o: Vector3 = mid + L * e
		tri(end_mat, o + S, o - S, o + R, along * e, end_c)


## A row of battlements (merlons) along a wall top from a to b.
func battlements(mat: String, a: Vector3, b: Vector3, thick: float, height := 0.9, c := color) -> void:
	var d := b - a
	var n := int(max(1, round(d.length() / 1.2)))
	var yaw := atan2(-d.z, d.x)
	for i in n:
		if i % 2 == 1:
			continue
		var t := (i + 0.5) / n
		block_turned(mat, a + d * t + Vector3.UP * height * 0.5, Vector3(d.length() / n, height, thick), yaw, c)


## Turns everything added so far into MeshInstance3D nodes under `parent`.
## `materials` gives a Material for each key (see TownLook.material()).
func commit(parent: Node3D, name: String, shadows := true) -> void:
	for mat in _tools:
		var st: SurfaceTool = _tools[mat]
		var mesh := st.commit()
		var mi := MeshInstance3D.new()
		mi.name = "%s_%s" % [name, mat]
		mi.mesh = mesh
		mi.material_override = TownLook.material(mat)
		if not shadows or TownLook.no_shadow(mat):
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)
	_tools.clear()
	_counts.clear()
