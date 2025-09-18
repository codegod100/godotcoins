extends Node3D

@export var player_scene: PackedScene
@export var coin_scene: PackedScene
@export var coin_positions: Array[Vector3] = [
    Vector3(-4, 0.5, -4),
    Vector3(0, 0.5, -4),
    Vector3(4, 0.5, -4),
    Vector3(-2, 0.5, 0),
    Vector3(2, 0.5, 0),
    Vector3(-4, 0.5, 4),
    Vector3(0, 0.5, 4),
    Vector3(4, 0.5, 4)
]

var score: int = 0
var coins_remaining: int = 0
var player: CharacterBody3D

@onready var coins_parent: Node3D = $Coins
@onready var player_spawn: Node3D = $PlayerSpawn
@onready var follow_camera: FollowCamera = $FollowCamera
@onready var score_label: Label = $CanvasLayer/HUD/ScoreLabel
@onready var message_label: Label = $CanvasLayer/HUD/MessageLabel

func _ready() -> void:
    message_label.text = "Collect all the coins!"
    spawn_player()
    spawn_coins()
    update_score_label()

func spawn_player() -> void:
    if player_scene == null:
        push_warning("Player scene not assigned.")
        return
    player = player_scene.instantiate() as CharacterBody3D
    player.position = Vector3.ZERO
    player_spawn.add_child(player)
    if follow_camera:
        follow_camera.set_target(player)

func spawn_coins() -> void:
    if coin_scene == null:
        push_warning("Coin scene not assigned.")
        return
    coins_remaining = coin_positions.size()
    for coin_position in coin_positions:
        var coin := coin_scene.instantiate()
        coin.position = coin_position
        coins_parent.add_child(coin)
        coin.collected.connect(_on_coin_collected)
    if coins_remaining == 0:
        message_label.text = "Add positions to coin_positions to play."

func _on_coin_collected() -> void:
    score += 1
    coins_remaining -= 1
    update_score_label()
    if coins_remaining <= 0:
        message_label.text = "Nice! Press R to play again."

func update_score_label() -> void:
    score_label.text = "Coins: %d / %d" % [score, coin_positions.size()]

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
        get_tree().reload_current_scene()
