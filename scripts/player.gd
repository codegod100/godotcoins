extends CharacterBody3D

@export var move_speed: float = 6.0
@export var acceleration: float = 10.0

var follow_camera: FollowCamera

func _ready() -> void:
    add_to_group("player")
    follow_camera = get_tree().get_first_node_in_group("follow_camera") as FollowCamera

func _physics_process(delta: float) -> void:
    var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var direction := Vector3.ZERO
    if input_dir != Vector2.ZERO:
        direction = _input_to_world(input_dir)
        if direction.length_squared() > 1.0:
            direction = direction.normalized()

    var target_velocity := direction * move_speed
    velocity.x = lerp(velocity.x, target_velocity.x, acceleration * delta)
    velocity.z = lerp(velocity.z, target_velocity.z, acceleration * delta)
    velocity.y = 0.0

    if direction.length_squared() > 0.0001:
        look_at(global_position + direction, Vector3.UP)

    move_and_slide()

func _input_to_world(input_dir: Vector2) -> Vector3:
    var mapped := Vector3.ZERO
    if follow_camera:
        var basis := follow_camera.get_camera_basis()
        var forward := -basis.z
        var right := basis.x
        forward.y = 0.0
        right.y = 0.0
        forward = forward.normalized()
        right = right.normalized()
        mapped = (forward * -input_dir.y) + (right * input_dir.x)
    else:
        mapped = Vector3(input_dir.x, 0.0, -input_dir.y)
    return mapped
