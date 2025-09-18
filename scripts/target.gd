extends StaticBody3D

signal destroyed

@export var hit_color: Color = Color(1, 0.2, 0.2, 1)

@onready var mesh: MeshInstance3D = $MeshInstance3D

func _ready() -> void:
    add_to_group("targets")

func hit() -> void:
    destroyed.emit()
    if mesh:
        var temp_mat := StandardMaterial3D.new()
        temp_mat.albedo_color = hit_color
        mesh.material_override = temp_mat
    call_deferred("queue_free")