extends CharacterBody3D

@export var walk_speed := 5.2
@export var sprint_speed := 8.2
@export var jump_velocity := 5.0
@export var gravity := 18.0
@export var mouse_sensitivity := 0.0025

var move_input := Vector2.ZERO
var sprinting := false
var blocking := false
var attack_cooldown := 0.0
var combo_step := 0
var combo_timer := 0.0
var nearby_training_style := ""
var fighting_style := "Street Basics"
var unlocked_styles := ["Street Basics"]
var camera_yaw := 0.0
var camera_pitch := -0.12
var camera_pivot: Node3D
var body_mesh: MeshInstance3D

signal combat_message(message: String)
signal style_changed(style: String)

func _ready() -> void:
    add_to_group("player")
    _build_character()
    _build_camera()
    if not OS.has_feature("mobile"):
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_character() -> void:
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    body_mesh = MeshInstance3D.new()
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.9
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.08, 0.85, 0.95)
    material.emission_enabled = true
    material.emission = Color(0.02, 0.35, 0.5)
    material.emission_energy_multiplier = 1.4
    body_mesh.material_override = material
    add_child(body_mesh)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.42
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    add_child(collision)

func _build_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.name = "OverShoulderCameraPivot"
    camera_pivot.position = Vector3(0, 1.55, 0)
    add_child(camera_pivot)
    var camera := Camera3D.new()
    camera.name = "ThirdPersonCamera"
    camera.position = Vector3(1.15, 0.45, 4.8)
    camera.rotation_degrees = Vector3(-5, 0, 0)
    camera.fov = 72.0
    camera.current = true
    camera_pivot.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        camera_yaw -= event.relative.x * mouse_sensitivity
        camera_pitch = clamp(camera_pitch - event.relative.y * mouse_sensitivity, -0.65, 0.28)
        camera_pivot.rotation = Vector3(camera_pitch, camera_yaw, 0)
    if event.is_action_pressed("ui_cancel"):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    combo_timer = maxf(0.0, combo_timer - delta)
    if combo_timer == 0.0:
        combo_step = 0

    var keyboard := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    var direction_input := move_input if move_input.length() > 0.1 else keyboard
    var camera_forward := -camera_pivot.global_transform.basis.z
    var camera_right := camera_pivot.global_transform.basis.x
    var direction := (camera_right * direction_input.x + camera_forward * -direction_input.y)
    direction.y = 0
    direction = direction.normalized()
    var speed := sprint_speed if sprinting or Input.is_key_pressed(KEY_SHIFT) else walk_speed
    if blocking:
        speed *= 0.45
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if direction.length() > 0.12 and not blocking:
        var target_yaw := atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, 9.0 * delta)
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("ui_accept"):
        velocity.y = jump_velocity
    move_and_slide()

    if Input.is_key_pressed(KEY_F) and attack_cooldown <= 0.0:
        perform_attack()
    if Input.is_key_pressed(KEY_G):
        blocking = true
    else:
        blocking = false
    if Input.is_key_pressed(KEY_E):
        learn_nearby_style()

func set_move_input(value: Vector2) -> void:
    move_input = value

func perform_attack() -> void:
    if attack_cooldown > 0.0:
        return
    combo_step = (combo_step % 3) + 1 if combo_timer > 0.0 else 1
    combo_timer = 1.0
    attack_cooldown = 0.42
    var move_name := ["JAB", "CROSS", "HOOK"][combo_step - 1]
    if fighting_style in ["Dragon Fist Kung Fu", "Vajra Mountain Art"]:
        move_name = ["PALM STRIKE", "RISING FIST", "SPIRAL ELBOW"][combo_step - 1]
    elif fighting_style == "Neon Saber Form":
        move_name = ["HORIZONTAL CUT", "RISING ARC", "SPINNING GUARD"][combo_step - 1]
    combat_message.emit(fighting_style + "  •  " + move_name)

func begin_attack() -> void:
    perform_attack()

func set_block(value: bool) -> void:
    blocking = value

func learn_nearby_style() -> void:
    if nearby_training_style == "":
        combat_message.emit("Find a training hall to learn a new style.")
        return
    if not unlocked_styles.has(nearby_training_style):
        unlocked_styles.append(nearby_training_style)
        combat_message.emit("STYLE LEARNED: " + nearby_training_style)
    fighting_style = nearby_training_style
    style_changed.emit(fighting_style)

func set_nearby_training_style(style: String) -> void:
    nearby_training_style = style

func set_fighting_style(style: String) -> void:
    if unlocked_styles.has(style):
        fighting_style = style
        style_changed.emit(style)
