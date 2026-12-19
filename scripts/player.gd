extends CharacterBody3D

signal attack_requested
signal player_message(message: String)

@export var walk_speed: float = 6.0
@export var sprint_speed: float = 9.0
@export var jump_velocity: float = 6.0
@export var gravity: float = 18.0

var touch_direction: Vector2 = Vector2.ZERO
var blocking: bool = false
var camera_pivot: Node3D
var camera: Camera3D
var attack_cooldown: float = 0.0

func _ready() -> void:
    add_to_group("player")
    _build_body()
    _build_camera()
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_body() -> void:
    var body_mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.9
    var body_material := StandardMaterial3D.new()
    body_material.albedo_color = Color(0.04, 0.78, 0.92)
    body_material.emission_enabled = true
    body_material.emission = Color(0.01, 0.25, 0.36)
    body_material.emission_energy_multiplier = 1.2
    body_mesh.material_override = body_material
    add_child(body_mesh)

    var collision := CollisionShape3D.new()
    var capsule_shape := CapsuleShape3D.new()
    capsule_shape.radius = 0.42
    capsule_shape.height = 1.8
    collision.shape = capsule_shape
    collision.position.y = 0.9
    add_child(collision)

func _build_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.name = "CameraPivot"
    camera_pivot.position = Vector3(0.0, 1.5, 0.0)
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.name = "ThirdPersonCamera"
    camera.position = Vector3(0.0, 1.0, 5.8)
    camera.rotation_degrees.x = -10.0
    camera.fov = 72.0
    camera.current = true
    camera_pivot.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        camera_pivot.rotate_y(-event.relative.x * 0.0025)
        camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - event.relative.y * 0.002, -0.65, 0.25)
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        elif event.keycode == KEY_F:
            attack()
        elif event.keycode == KEY_G:
            blocking = true
    if event is InputEventKey and not event.pressed and event.keycode == KEY_G:
        blocking = false

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    var keyboard := Vector2.ZERO
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        keyboard.x -= 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        keyboard.x += 1.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        keyboard.y -= 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        keyboard.y += 1.0
    var input_vector := touch_direction if touch_direction.length() > 0.1 else keyboard
    input_vector = input_vector.limit_length(1.0)
    var forward := -camera_pivot.global_transform.basis.z
    var right := camera_pivot.global_transform.basis.x
    var move_direction := right * input_vector.x + forward * -input_vector.y
    move_direction.y = 0.0
    move_direction = move_direction.normalized()
    var speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else walk_speed
    if blocking:
        speed *= 0.45
    velocity.x = move_direction.x * speed
    velocity.z = move_direction.z * speed
    if move_direction.length() > 0.1:
        rotation.y = lerp_angle(rotation.y, atan2(-move_direction.x, -move_direction.z), delta * 9.0)
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_key_pressed(KEY_SPACE) and Input.is_action_just_pressed("ui_accept"):
        velocity.y = jump_velocity
    move_and_slide()

func set_touch_direction(direction: Vector2) -> void:
    touch_direction = direction

func jump() -> void:
    if is_on_floor():
        velocity.y = jump_velocity

func attack() -> void:
    if attack_cooldown > 0.0:
        return
    attack_cooldown = 0.55
    attack_requested.emit()

func set_block(value: bool) -> void:
    blocking = value
