extends CharacterBody3D

@export var move_speed: float = 8.0
@export var mouse_sensitivity: float = 0.003
@export var jump_velocity: float = 4.8
@export var projectile_scene: PackedScene
@export var projectile_spawn_distance: float = 0.8

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var pitch: float = 0.0
var fire_cooldown: float = 0.0

var weapons: Array[Dictionary] = [
	{
		"name": "Pistol",
		"speed": 45.0,
		"scale": 1.0,
		"cooldown": 0.25,
		"color": Color(1, 0.85, 0.4, 1)
	},
	{
		"name": "Sniper",
		"speed": 90.0,
		"scale": 0.7,
		"cooldown": 0.7,
		"color": Color(0.6, 0.9, 1, 1)
	},
	{
		"name": "Blaster",
		"speed": 30.0,
		"scale": 1.4,
		"cooldown": 0.15,
		"color": Color(1, 0.4, 0.4, 1)
	}
]

var current_weapon_index: int = 0
var hotbar: Hotbar

@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if Input.get_mouse_mode() != Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		shoot()
	elif event is InputEventMouseButton and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and event.pressed:
		var direction := -1 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1
		_cycle_weapon(direction)
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		elif event.keycode == KEY_F1:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		elif event.keycode in [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5]:
			var index: int = event.keycode - KEY_1
			if index < weapons.size():
				_select_weapon(index)

func _physics_process(delta: float) -> void:
	if fire_cooldown > 0.0:
		fire_cooldown = max(fire_cooldown - delta, 0.0)

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity

	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	forward.y = 0.0
	right.y = 0.0
	forward = forward.normalized()
	right = right.normalized()

	var direction := (forward * input_dir.y) + (right * input_dir.x)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()

	var target_velocity := direction * move_speed
	velocity.x = target_velocity.x
	velocity.z = target_velocity.z

	move_and_slide()

func _apply_look(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity)
	pitch = clamp(pitch - relative.y * mouse_sensitivity, -PI * 0.5, PI * 0.5)
	camera.rotation.x = pitch

func shoot() -> void:
	if projectile_scene == null or weapons.is_empty():
		return
	if fire_cooldown > 0.0:
		return
	var weapon: Dictionary = weapons[current_weapon_index]
	fire_cooldown = weapon.get("cooldown", 0.2)
	var projectile := projectile_scene.instantiate() as Node3D
	if projectile == null:
		return
	var forward := -camera.global_transform.basis.z
	var spawn_position := camera.global_transform.origin + forward * projectile_spawn_distance
	projectile.global_transform = Transform3D(camera.global_transform.basis, spawn_position)
	if projectile.has_method("initialize"):
		projectile.initialize(
			forward,
			self,
			weapon.get("speed", 40.0),
			weapon.get("scale", 1.0),
			weapon.get("color", Color(1, 1, 0.6, 1))
		)
	projectile.look_at(spawn_position + forward, Vector3.UP)
	get_tree().current_scene.add_child(projectile)

func set_hotbar(new_hotbar: Hotbar) -> void:
	hotbar = new_hotbar
	if hotbar:
		hotbar.set_weapons(get_weapon_names())
		hotbar.update_selection(current_weapon_index)

func get_weapon_names() -> Array[String]:
	var names: Array[String] = []
	for weapon in weapons:
		names.append(weapon.get("name", "Weapon"))
	return names

func _select_weapon(index: int) -> void:
	current_weapon_index = clamp(index, 0, weapons.size() - 1)
	if hotbar:
		hotbar.update_selection(current_weapon_index)

func _cycle_weapon(direction: int) -> void:
	if weapons.is_empty():
		return
	var next_index := (current_weapon_index + direction) % weapons.size()
	if next_index < 0:
		next_index += weapons.size()
	_select_weapon(next_index)
