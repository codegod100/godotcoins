class_name FollowCamera
extends Node3D

@export var offset: Vector3 = Vector3(0, 6, -8)
@export var follow_speed: float = 5.0

var target: Node3D

@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
    add_to_group("follow_camera")
    camera.current = true

func _process(delta: float) -> void:
    if target == null:
        return
    var desired_global := target.global_transform.origin + offset
    global_transform.origin = global_transform.origin.lerp(desired_global, follow_speed * delta)
    look_at(target.global_transform.origin, Vector3.UP)

func set_target(new_target: Node3D, snap: bool = true) -> void:
    target = new_target
    if target == null:
        return
    if snap:
        global_transform.origin = target.global_transform.origin + offset
        look_at(target.global_transform.origin, Vector3.UP)

func get_camera_basis() -> Basis:
    return camera.global_transform.basis
