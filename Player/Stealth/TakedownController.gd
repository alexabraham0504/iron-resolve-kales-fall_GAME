## TakedownController.gd
## Attach to: Area3D (Player -> Stealth/TakedownArea)
## Purpose: Finds valid enemies within takedown arc/distance

class_name TakedownController
extends Area3D

@export var takedown_arc_degrees := 120.0
@export var max_distance := 2.0

func get_valid_target(player_forward: Vector3) -> Enemy:
	var forward: Vector3 = player_forward.normalized()
	for body in get_overlapping_bodies():
		if body is Enemy and not body.is_dead:
			var offset: Vector3 = body.global_transform.origin - global_transform.origin
			var distance: float = offset.length()
			if distance > max_distance:
				continue
			var direction: Vector3 = offset.normalized()
			var angle_deg: float = rad_to_deg(acos(clamp(forward.dot(direction), -1.0, 1.0)))
			if angle_deg <= takedown_arc_degrees * 0.5:
				return body
	return null
