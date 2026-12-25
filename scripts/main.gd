extends Node3D

## Original greybox arena, not a copy of a Counter-Strike map.

func _ready() -> void:
	_build_arena()

func _build_arena() -> void:
	add_child(_make_box("ArenaFloor", Vector3(0, -0.25, 0), Vector3(42, 0.5, 42), Color("#343d48")))
	var cover_data := [
		[Vector3(-8, 1, -5), Vector3(4, 2, 2)],
		[Vector3(8, 1, 5), Vector3(4, 2, 2)],
		[Vector3(0, 1, -11), Vector3(8, 2, 2)],
		[Vector3(0, 1, 11), Vector3(8, 2, 2)],
		[Vector3(-13, 1, 7), Vector3(2, 2, 7)],
		[Vector3(13, 1, -7), Vector3(2, 2, 7)],
		[Vector3(-4, 0.75, 3), Vector3(2, 1.5, 2)],
		[Vector3(5, 0.75, -3), Vector3(2, 1.5, 2)]
	]
	for item in cover_data:
		add_child(_make_box("Cover", item[0], item[1], Color("#596675")))

func _make_box(node_name: String, pos: Vector3, dimensions: Vector3, tint: Color) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	body.add_child(collision)
	return body
