extends Area3D

@export var speed: float = 40.0
@export var lifetime: float = 3.0

var direction: Vector3 = Vector3.ZERO
var time_alive: float = 0.0
var ignore: Node = null

@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var collider: CollisionShape3D = $CollisionShape3D
var base_mesh_scale: Vector3 = Vector3.ONE
var base_collider_scale: Vector3 = Vector3.ONE

func _ready() -> void:
    monitoring = true
    body_entered.connect(_on_body_entered)
    if mesh:
        base_mesh_scale = mesh.scale
    if collider:
        base_collider_scale = collider.scale

func initialize(initial_direction: Vector3, ignore_body: Node = null, new_speed: float = -1.0, scale_multiplier: float = 1.0, color: Color = Color(1, 1, 0.6, 1)) -> void:
    direction = initial_direction.normalized()
    ignore = ignore_body
    if new_speed > 0.0:
        speed = new_speed
    if mesh:
        mesh.scale = base_mesh_scale * scale_multiplier
        mesh.modulate = color
    if collider:
        collider.scale = base_collider_scale * scale_multiplier

func _physics_process(delta: float) -> void:
    if direction == Vector3.ZERO:
        return
    global_position += direction * speed * delta
    time_alive += delta
    if time_alive >= lifetime:
        queue_free()

func _on_body_entered(body: Node) -> void:
    if body == null or body == ignore:
        return
    if body.has_method("hit"):
        body.hit()
    queue_free()