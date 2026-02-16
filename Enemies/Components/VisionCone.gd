## VisionCone.gd
## Attach to: MeshInstance3D under an enemy
## Purpose: Visualize detection intensity

class_name VisionCone
extends MeshInstance3D

@export var enemy_path: NodePath = ".."

@onready var enemy: Enemy = get_node_or_null(enemy_path)

func _ready() -> void:
	if material_override == null:
		var mat: StandardMaterial3D = StandardMaterial3D.new()
		mat.albedo_color = Color(0.1, 0.6, 0.2, 0.15)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material_override = mat

func _process(delta: float) -> void:
	if not enemy or not material_override:
		return
	var ratio := 0.0
	if enemy.detection_threshold > 0:
		ratio = clamp(enemy.detection_level / enemy.detection_threshold, 0.0, 1.0)
	var mat := material_override as StandardMaterial3D
	mat.albedo_color = Color(lerp(0.1, 1.0, ratio), lerp(0.6, 0.2, ratio), 0.2, lerp(0.15, 0.5, ratio))

