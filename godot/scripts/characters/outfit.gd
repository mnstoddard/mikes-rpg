## Hides the skin under clothes on an Emberfall person (.glb from assets/characters/people).
## Add this script to the imported person's root node. Call refresh() after showing
## or hiding a piece of clothing or armor.
class_name Outfit
extends Node3D

## Which body regions each piece of clothing covers.
const COVERS := {
	"Tunic": ["Body_Torso", "Body_UpperArms", "Body_Forearms"],
	"Blouse": ["Body_Torso", "Body_UpperArms", "Body_Forearms"],
	"Shirt": ["Body_Torso"],
	"Trousers": ["Body_Thighs", "Body_Shins"],
	"Skirt": ["Body_Thighs", "Body_Shins"],
	"Boots": ["Body_Feet"],
	"Robe": ["Body_Torso", "Body_UpperArms", "Body_Forearms"],
	"RobeSkirt": ["Body_Thighs", "Body_Shins"],
	"Gloves": [],
}

func _ready() -> void:
	refresh()

func refresh() -> void:
	hide_covered(self)


## The same rule for any person, without adding this script to them.
static func hide_covered(person: Node) -> void:
	var hidden := {}
	for piece in COVERS:
		var node := person.find_child(piece, true, false) as Node3D
		if node and node.visible:
			for region in COVERS[piece]:
				hidden[region] = true
	for region in ["Body_Torso", "Body_UpperArms", "Body_Forearms", "Body_Thighs", "Body_Shins", "Body_Feet"]:
		var mesh := person.find_child(region, true, false) as Node3D
		if mesh:
			mesh.visible = not hidden.has(region)
