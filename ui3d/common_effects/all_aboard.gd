extends RefCounted
const GROUP = preload("res://ui3d/common_effects/group5/effect.gd")
static var meshes: Array = []
static func prepare_unit(index: int) -> void:
	if index == 0: CelPass.one()
	else: GROUP.prepare_variant("all_aboard",index-1)
	meshes = GROUP.effect_meshes("all_aboard")
static func burst(camera: Node3D) -> Node3D:
	var result: Node3D = GROUP.burst(camera,"all_aboard")
	meshes = GROUP.effect_meshes("all_aboard")
	return result
