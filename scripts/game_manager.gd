extends Node3D

@export var player_scene: PackedScene
@export var target_scene: PackedScene
@export var target_positions: Array[Vector3] = [
    Vector3(6, 1.2, -8),
    Vector3(-6, 1.2, -8),
    Vector3(0, 1.2, -12),
    Vector3(4, 1.5, -14),
    Vector3(-4, 1.5, -14)
]

var player: CharacterBody3D
var targets_remaining: int = 0

@onready var player_spawn: Node3D = $PlayerSpawn
@onready var targets_parent: Node3D = $Targets
@onready var info_label: Label = $CanvasLayer/HUD/InfoLabel
@onready var hotbar: Hotbar = $CanvasLayer/HUD/Hotbar

func _ready() -> void:
    spawn_player()
    spawn_targets()
    update_info()

func spawn_player() -> void:
    if player_scene == null:
        push_warning("Player scene not assigned.")
        return
    player = player_scene.instantiate() as CharacterBody3D
    player.position = Vector3.ZERO
    player_spawn.add_child(player)
    if hotbar and player.has_method("set_hotbar"):
        player.set_hotbar(hotbar)

func spawn_targets() -> void:
    if target_scene == null:
        push_warning("Target scene not assigned.")
        return
    targets_remaining = 0
    for target_position in target_positions:
        var target := target_scene.instantiate()
        target.position = target_position
        targets_parent.add_child(target)
        if target.has_signal("destroyed"):
            target.destroyed.connect(_on_target_destroyed)
        targets_remaining += 1

func _on_target_destroyed() -> void:
    targets_remaining = max(targets_remaining - 1, 0)
    update_info()
    if targets_remaining == 0:
        info_label.text = "All targets cleared! Press R to reset."

func update_info() -> void:
    info_label.text = "Targets remaining: %d" % targets_remaining

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
        get_tree().reload_current_scene()