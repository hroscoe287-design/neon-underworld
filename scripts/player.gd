extends CharacterBody3D

signal attack_requested
signal player_message(message: String)

@export var walk_speed: float = 6.0
@export var sprint_speed: float = 9.0
@export var jump_velocity: float = 6.0
@export var gravity: float = 18.0
@export var ground_acceleration: float = 30.0
@export var ground_braking: float = 38.0
@export var air_control: float = 0.32
var jump_buffer_timer: float = 0.0
var coyote_timer: float = 0.0
var attack_animation_timer: float = 0.0
var dodge_timer: float = 0.0
var dodge_cooldown: float = 0.0
var dodge_direction: Vector3 = Vector3.ZERO
var _attack_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _left_arm: Node3D
var _head_pivot: Node3D
var _gait_clock: float = 0.0
var _movement_blend: float = 0.0

var touch_direction: Vector2 = Vector2.ZERO
var touch_sprinting: bool = false
var blocking: bool = false
var stamina: float = 100.0
var max_stamina: float = 100.0
var stamina_regen_delay: float = 0.0
var sprint_exhausted: bool = false
var is_sprinting: bool = false
const STAMINA_REGEN_DELAY := 0.7
const BLOCK_RELEASE_REGEN_DELAY := 0.35
const ATTACK_STAMINA_COST := 8.0
const DODGE_STAMINA_COST := 22.0
const BLOCK_STAMINA_DRAIN := 14.0
const SPRINT_STAMINA_DRAIN := 10.0
const SPRINT_REGEN_DELAY := 0.25
const SPRINT_RECOVERY_THRESHOLD := 20.0
const STAMINA_REGEN_RATE := 18.0
var camera_pivot: Node3D
var camera: Camera3D
var attack_cooldown: float = 0.0
var attack_animation_duration: float = 0.22
var combo_window_timer: float = 0.0
var combo_step: int = 0
var jetpack_fuel: float = 100.0
var _last_mobility_item: String = ""
var _last_armor_item: String = ""
var _last_weapon_item: String = ""
var _last_outfit_item: String = ""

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

    # Readable third-person silhouette: head, hair, eyes, articulated limbs,
    # and footwear layered over the capsule collision body.
    var skin_material := StandardMaterial3D.new()
    skin_material.albedo_color = Color(0.56, 0.36, 0.27)
    skin_material.roughness = 0.82
    _head_pivot = Node3D.new()
    _head_pivot.name = "PlayerHeadPivot"
    _head_pivot.position = Vector3(0.0, 1.78, 0.0)
    add_child(_head_pivot)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.245
    head_mesh.height = 0.49
    head.mesh = head_mesh
    head.material_override = skin_material
    _head_pivot.add_child(head)
    var hair := MeshInstance3D.new()
    var hair_mesh := SphereMesh.new()
    hair_mesh.radius = 0.25
    hair_mesh.height = 0.28
    hair.mesh = hair_mesh
    hair.position = Vector3(0.0, 0.13, 0.025)
    var hair_material := StandardMaterial3D.new()
    hair_material.albedo_color = Color(0.025, 0.035, 0.065)
    hair_material.roughness = 0.7
    hair.material_override = hair_material
    _head_pivot.add_child(hair)
    for side in [-1.0, 1.0]:
        var eye := MeshInstance3D.new()
        var eye_mesh := SphereMesh.new()
        eye_mesh.radius = 0.035
        eye_mesh.height = 0.07
        eye.mesh = eye_mesh
        eye.position = Vector3(side * 0.09, 0.015, -0.218)
        var eye_material := StandardMaterial3D.new()
        eye_material.albedo_color = Color(0.12, 0.82, 1.0)
        eye_material.emission_enabled = true
        eye_material.emission = eye_material.albedo_color
        eye_material.emission_energy_multiplier = 0.8
        eye.material_override = eye_material
        _head_pivot.add_child(eye)

    for side in [-1.0, 1.0]:
        var leg_pivot := Node3D.new()
        leg_pivot.name = "LeftLegPivot" if side < 0.0 else "RightLegPivot"
        leg_pivot.position = Vector3(side * 0.16, 0.67, 0.0)
        add_child(leg_pivot)
        var leg_mesh := CapsuleMesh.new()
        leg_mesh.radius = 0.13
        leg_mesh.height = 0.78
        var leg := MeshInstance3D.new()
        leg.mesh = leg_mesh
        leg.position.y = -0.28
        var leg_material := StandardMaterial3D.new()
        leg_material.albedo_color = Color(0.045, 0.075, 0.13)
        leg_material.roughness = 0.76
        leg.material_override = leg_material
        leg_pivot.add_child(leg)
        var shoe := MeshInstance3D.new()
        var shoe_mesh := BoxMesh.new()
        shoe_mesh.size = Vector3(0.28, 0.16, 0.42)
        shoe.mesh = shoe_mesh
        shoe.position = Vector3(0.0, -0.59, -0.055)
        var shoe_material := StandardMaterial3D.new()
        shoe_material.albedo_color = Color(0.018, 0.03, 0.055)
        shoe_material.emission_enabled = true
        shoe_material.emission = Color(0.0, 0.36, 0.55)
        shoe_material.emission_energy_multiplier = 0.55
        shoe.material_override = shoe_material
        leg_pivot.add_child(shoe)
        if side < 0.0:
            _left_leg = leg_pivot
        else:
            _right_leg = leg_pivot

    _left_arm = Node3D.new()
    _left_arm.name = "LeftArmPivot"
    _left_arm.position = Vector3(-0.43, 1.2, -0.02)
    add_child(_left_arm)
    var left_arm_mesh := CapsuleMesh.new()
    left_arm_mesh.radius = 0.13
    left_arm_mesh.height = 0.72
    var left_arm_visual := MeshInstance3D.new()
    left_arm_visual.mesh = left_arm_mesh
    left_arm_visual.position = Vector3(0.0, -0.22, 0.0)
    left_arm_visual.rotation.z = 0.18
    left_arm_visual.material_override = body_material
    _left_arm.add_child(left_arm_visual)
    var left_hand := MeshInstance3D.new()
    var left_hand_mesh := SphereMesh.new()
    left_hand_mesh.radius = 0.14
    left_hand_mesh.height = 0.24
    left_hand.mesh = left_hand_mesh
    left_hand.position = Vector3(0.0, -0.52, -0.06)
    left_hand.material_override = skin_material
    _left_arm.add_child(left_hand)

    _attack_arm = Node3D.new()
    _attack_arm.name = "RightCombatArm"
    _attack_arm.position = Vector3(0.43, 1.2, -0.02)
    add_child(_attack_arm)
    var arm_mesh := CapsuleMesh.new()
    arm_mesh.radius = 0.13
    arm_mesh.height = 0.72
    var arm_visual := MeshInstance3D.new()
    arm_visual.name = "ArmVisual"
    arm_visual.mesh = arm_mesh
    arm_visual.position = Vector3(0.0, -0.22, -0.02)
    arm_visual.rotation.z = -0.18
    arm_visual.material_override = body_material
    _attack_arm.add_child(arm_visual)
    var glove := MeshInstance3D.new()
    glove.name = "CombatGlove"
    var glove_mesh := SphereMesh.new()
    glove_mesh.radius = 0.14
    glove_mesh.height = 0.24
    glove.mesh = glove_mesh
    glove.position = Vector3(0.0, -0.52, -0.06)
    var glove_material := StandardMaterial3D.new()
    glove_material.albedo_color = Color(0.035, 0.12, 0.2)
    glove_material.emission_enabled = true
    glove_material.emission = Color(0.02, 0.48, 0.72)
    glove_material.emission_energy_multiplier = 0.75
    glove.material_override = glove_material
    _attack_arm.add_child(glove)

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
    var spring_arm := SpringArm3D.new()
    spring_arm.name = "CameraCollisionArm"
    spring_arm.spring_length = 5.8
    spring_arm.margin = 0.25
    spring_arm.collision_mask = 1
    spring_arm.rotation_degrees.x = -10.0
    camera_pivot.add_child(spring_arm)
    camera = Camera3D.new()
    camera.name = "ThirdPersonCamera"
    camera.position = Vector3.ZERO
    camera.fov = 72.0
    camera.current = true
    spring_arm.add_child(camera)

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventScreenDrag and OS.has_feature("mobile"):
        # Touch controls consume their own gestures; unhandled drags rotate the
        # camera so mobile players can look around without a physical mouse.
        camera_pivot.rotate_y(-event.relative.x * 0.004)
        camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - event.relative.y * 0.0032, -0.65, 0.25)
    elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        camera_pivot.rotate_y(-event.relative.x * 0.0025)
        camera_pivot.rotation.x = clampf(camera_pivot.rotation.x - event.relative.y * 0.002, -0.65, 0.25)
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_ESCAPE:
            Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
        elif event.keycode == KEY_F:
            attack()
        elif event.keycode == KEY_G:
            blocking = true
        elif event.keycode == KEY_SPACE:
            jump_buffer_timer = 0.16
        elif event.keycode == KEY_C:
            dodge()
    if event is InputEventKey and not event.pressed and event.keycode == KEY_G:
        blocking = false

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    _update_stamina(delta)
    combo_window_timer = maxf(0.0, combo_window_timer - delta)
    if combo_window_timer <= 0.0:
        combo_step = 0
    attack_animation_timer = maxf(0.0, attack_animation_timer - delta)
    dodge_timer = maxf(0.0, dodge_timer - delta)
    dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
    if is_instance_valid(_attack_arm):
        var swing := sin(clampf(attack_animation_timer / maxf(0.01, attack_animation_duration), 0.0, 1.0) * PI)
        _attack_arm.rotation.z = lerpf(_attack_arm.rotation.z, -1.15 * swing, clampf(delta * 18.0, 0.0, 1.0))
        _attack_arm.rotation.x = lerpf(_attack_arm.rotation.x, -0.38 * swing, clampf(delta * 18.0, 0.0, 1.0))
    jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)
    coyote_timer = 0.12 if is_on_floor() else maxf(0.0, coyote_timer - delta)
    _sync_equipment_visuals()
    if is_on_floor():
        jetpack_fuel = minf(100.0, jetpack_fuel + delta * 12.0)
    elif (str(get_meta("mobility_item", "")) == "Jetpack Rig" or str(get_meta("mobility_item", "")) == "Flying Boots") and Input.is_key_pressed(KEY_SPACE) and jetpack_fuel > 0.0:
        velocity.y = maxf(velocity.y, 4.5)
        jetpack_fuel = maxf(0.0, jetpack_fuel - delta * 28.0)
    if jump_buffer_timer > 0.0 and (is_on_floor() or coyote_timer > 0.0):
        velocity.y = jump_velocity
        jump_buffer_timer = 0.0
        coyote_timer = 0.0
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
    if dodge_timer > 0.0:
        is_sprinting = false
        velocity.x = dodge_direction.x * 13.0
        velocity.z = dodge_direction.z * 13.0
        if not is_on_floor():
            velocity.y -= gravity * delta
        else:
            velocity.y = -0.3
        move_and_slide()
        _animate_player_body(delta)
        return
    var forward := -camera_pivot.global_transform.basis.z
    var right := camera_pivot.global_transform.basis.x
    var move_direction := right * input_vector.x + forward * -input_vector.y
    move_direction.y = 0.0
    move_direction = move_direction.normalized()
    var wants_sprint := (Input.is_key_pressed(KEY_SHIFT) or touch_sprinting) and input_vector.length_squared() > 0.01 and not blocking
    var can_sprint := wants_sprint and stamina > 0.0
    if stamina <= 0.0:
        sprint_exhausted = true
    if sprint_exhausted and stamina >= SPRINT_RECOVERY_THRESHOLD:
        sprint_exhausted = false
    can_sprint = wants_sprint and stamina > 0.0 and not sprint_exhausted
    is_sprinting = can_sprint
    if wants_sprint and can_sprint:
        stamina_regen_delay = maxf(stamina_regen_delay, SPRINT_REGEN_DELAY)
        stamina = maxf(0.0, stamina - SPRINT_STAMINA_DRAIN * delta)
        if stamina <= 0.0:
            sprint_exhausted = true
    var speed := sprint_speed if can_sprint else walk_speed
    var mobility_item := str(get_meta("mobility_item", ""))
    if mobility_item == "Hoverboard Core":
        speed *= 1.45
    elif mobility_item == "Jetpack Rig" or mobility_item == "Flying Boots":
        speed *= 1.12
    if blocking:
        speed *= 0.45
    var desired_horizontal := move_direction * speed
    var current_horizontal := Vector3(velocity.x, 0.0, velocity.z)
    var response := ground_acceleration if move_direction.length_squared() > 0.01 else ground_braking
    if not is_on_floor():
        response *= air_control
    current_horizontal = current_horizontal.move_toward(desired_horizontal, response * delta)
    velocity.x = current_horizontal.x
    velocity.z = current_horizontal.z
    if move_direction.length() > 0.1:
        rotation.y = lerp_angle(rotation.y, atan2(-move_direction.x, -move_direction.z), delta * 9.0)
    if not is_on_floor():
        velocity.y -= gravity * delta
    move_and_slide()
    _animate_player_body(delta)


func _animate_player_body(delta: float) -> void:
    var horizontal_speed := Vector2(velocity.x, velocity.z).length()
    var target_blend := clampf(horizontal_speed / maxf(sprint_speed, 0.1), 0.0, 1.0)
    _movement_blend = move_toward(_movement_blend, target_blend, delta * 5.0)
    _gait_clock += delta * (5.0 + horizontal_speed * 1.7)
    var stride := sin(_gait_clock) * 0.62 * _movement_blend
    if is_instance_valid(_left_leg):
        _left_leg.rotation.x = stride
    if is_instance_valid(_right_leg):
        _right_leg.rotation.x = -stride
    var arm_swing := -stride * 0.7 + sin(_gait_clock * 0.5) * 0.035
    if is_instance_valid(_left_arm):
        _left_arm.rotation.x = lerpf(_left_arm.rotation.x, -0.85 if blocking else arm_swing, clampf(delta * 9.0, 0.0, 1.0))
    if is_instance_valid(_attack_arm) and attack_animation_timer <= 0.0:
        _attack_arm.rotation.x = lerpf(_attack_arm.rotation.x, -0.85 if blocking else arm_swing, clampf(delta * 9.0, 0.0, 1.0))
        _attack_arm.rotation.z = lerpf(_attack_arm.rotation.z, -0.28 if blocking else 0.0, clampf(delta * 9.0, 0.0, 1.0))
    if is_instance_valid(_head_pivot):
        var look_scan := sin(_gait_clock * 0.22) * 0.035
        var head_bob := absf(sin(_gait_clock * 2.0)) * 0.025 * _movement_blend
        _head_pivot.position.y = lerpf(_head_pivot.position.y, 1.78 + head_bob, clampf(delta * 12.0, 0.0, 1.0))
        _head_pivot.rotation.x = lerpf(_head_pivot.rotation.x, -0.025 * _movement_blend, clampf(delta * 8.0, 0.0, 1.0))
        _head_pivot.rotation.y = lerp_angle(_head_pivot.rotation.y, look_scan, clampf(delta * 2.0, 0.0, 1.0))


func dodge() -> void:
    if dodge_cooldown > 0.0 or blocking or not is_on_floor() or not spend_stamina(DODGE_STAMINA_COST):
        return
    var direction := Vector3.ZERO
    if touch_direction.length() > 0.1:
        direction = camera_pivot.global_transform.basis.x * touch_direction.x + (-camera_pivot.global_transform.basis.z) * -touch_direction.y
    else:
        direction = -global_transform.basis.z
    direction.y = 0.0
    dodge_direction = direction.normalized() if direction.length_squared() > 0.01 else -global_transform.basis.z
    dodge_timer = 0.28
    dodge_cooldown = 0.9

func is_dodging() -> bool:
    return dodge_timer > 0.0

func set_touch_direction(direction: Vector2) -> void:
    touch_direction = direction

func set_touch_sprint(enabled: bool) -> void:
    touch_sprinting = enabled

func jump() -> void:
    var mobility_item := str(get_meta("mobility_item", ""))
    var has_air_boost := mobility_item == "Jetpack Rig" or mobility_item == "Flying Boots"
    if not is_on_floor() and coyote_timer <= 0.0 and has_air_boost and jetpack_fuel >= 8.0:
        # Keep the mid-air mobility boost as a separate action from a normal jump.
        velocity.y = 7.5
        jetpack_fuel -= 8.0
    else:
        # Always buffer ordinary jump input. The physics step consumes it on
        # landing or during coyote time, so slightly early mobile taps register.
        jump_buffer_timer = 0.16

func _sync_equipment_visuals() -> void:
    var mobility_item := str(get_meta("mobility_item", ""))
    var armor_item := str(get_meta("armor_item", ""))
    var weapon_item := str(get_meta("weapon_item", ""))
    var outfit_item := str(get_meta("outfit_item", ""))
    if outfit_item != _last_outfit_item:
        # Remove both pieces synchronously: queue_free() leaves the old
        # named child in the tree until frame end and can collide with the
        # replacement when equipment changes twice in one frame.
        var old_outfit := get_node_or_null("OutfitVisual")
        if old_outfit != null:
            old_outfit.free()
        var old_trim := get_node_or_null("OutfitTrim")
        if old_trim != null:
            old_trim.free()
        _last_outfit_item = outfit_item
        if outfit_item in ["Neon Runner Outfit", "Harbor Deck Jacket", "Solar Nomad Wrap", "Chrome Minimal Suit", "Nightlife Circuit Set", "Foundry Utility Rig"]:
            var jacket := MeshInstance3D.new()
            jacket.name = "OutfitVisual"
            var jacket_mesh := BoxMesh.new()
            var jacket_color := Color(0.08, 0.1, 0.18)
            var accent_color := Color(0.95, 0.08, 0.42)
            match outfit_item:
                "Harbor Deck Jacket":
                    jacket_mesh.size = Vector3(0.94, 0.72, 0.48)
                    jacket_color = Color(0.08, 0.22, 0.3)
                    accent_color = Color(0.95, 0.62, 0.18)
                "Solar Nomad Wrap":
                    jacket_mesh.size = Vector3(1.0, 0.68, 0.5)
                    jacket_color = Color(0.52, 0.3, 0.14)
                    accent_color = Color(0.95, 0.78, 0.36)
                "Chrome Minimal Suit":
                    jacket_mesh.size = Vector3(0.86, 0.78, 0.4)
                    jacket_color = Color(0.32, 0.42, 0.5)
                    accent_color = Color(0.68, 0.9, 1.0)
                "Nightlife Circuit Set":
                    jacket_mesh.size = Vector3(0.9, 0.62, 0.42)
                    jacket_color = Color(0.12, 0.035, 0.16)
                    accent_color = Color(0.08, 0.95, 0.82)
                "Foundry Utility Rig":
                    jacket_mesh.size = Vector3(1.0, 0.72, 0.52)
                    jacket_color = Color(0.2, 0.18, 0.12)
                    accent_color = Color(1.0, 0.38, 0.08)
            jacket.mesh = jacket_mesh
            jacket.position = Vector3(0.0, 1.02, 0.0)
            var jacket_material := StandardMaterial3D.new()
            jacket_material.albedo_color = jacket_color
            jacket_material.metallic = 0.28 if outfit_item == "Chrome Minimal Suit" else 0.08
            jacket_material.emission_enabled = true
            jacket_material.emission = accent_color
            jacket_material.emission_energy_multiplier = 0.9
            jacket.material_override = jacket_material
            add_child(jacket)
            var trim := MeshInstance3D.new()
            trim.name = "OutfitTrim"
            var trim_mesh := BoxMesh.new()
            trim_mesh.size = Vector3(0.94, 0.07, 0.54)
            trim.mesh = trim_mesh
            trim.position = Vector3(0.0, 0.78, 0.0)
            var trim_material := StandardMaterial3D.new()
            trim_material.albedo_color = accent_color
            trim_material.emission_enabled = true
            trim_material.emission = accent_color
            trim_material.emission_energy_multiplier = 1.25
            trim.material_override = trim_material
            add_child(trim)
    if mobility_item != _last_mobility_item:
        var old_mobility := get_node_or_null("MobilityVisual")
        if old_mobility != null:
            old_mobility.queue_free()
        _last_mobility_item = mobility_item
        if mobility_item == "Hoverboard Core":
            var board := MeshInstance3D.new()
            board.name = "MobilityVisual"
            var board_mesh := BoxMesh.new()
            board_mesh.size = Vector3(0.95, 0.12, 1.5)
            board.mesh = board_mesh
            board.position = Vector3(0.0, 0.2, 0.05)
            var board_material := StandardMaterial3D.new()
            board_material.albedo_color = Color(0.03, 0.72, 0.95)
            board_material.emission_enabled = true
            board_material.emission = Color(0.02, 0.65, 1.0)
            board_material.emission_energy_multiplier = 2.0
            board.material_override = board_material
            add_child(board)
        elif mobility_item == "Flying Boots":
            for side in [-1.0, 1.0]:
                var boot := MeshInstance3D.new()
                boot.name = "FlyingBoot_" + str(side)
                var boot_mesh := BoxMesh.new()
                boot_mesh.size = Vector3(0.25, 0.2, 0.38)
                boot.mesh = boot_mesh
                boot.position = Vector3(side * 0.16, 0.12, 0.0)
                var boot_material := StandardMaterial3D.new()
                boot_material.albedo_color = Color(0.12, 0.18, 0.28)
                boot_material.emission_enabled = true
                boot_material.emission = Color(0.0, 0.7, 1.0)
                boot_material.emission_energy_multiplier = 1.8
                boot.material_override = boot_material
                add_child(boot)
        elif mobility_item == "Jetpack Rig":
            var pack := MeshInstance3D.new()
            pack.name = "MobilityVisual"
            var pack_mesh := BoxMesh.new()
            pack_mesh.size = Vector3(0.55, 0.72, 0.28)
            pack.mesh = pack_mesh
            pack.position = Vector3(0.0, 1.05, 0.34)
            var pack_material := StandardMaterial3D.new()
            pack_material.albedo_color = Color(0.08, 0.22, 0.3)
            pack_material.metallic = 0.8
            pack_material.emission_enabled = true
            pack_material.emission = Color(0.0, 0.55, 0.9)
            pack.material_override = pack_material
            add_child(pack)
    if armor_item != _last_armor_item:
        var old_armor := get_node_or_null("ArmorVisual")
        if old_armor != null:
            old_armor.queue_free()
        _last_armor_item = armor_item
        if armor_item == "Powered Exosuit" or armor_item == "Gundam-Class Frame":
            var armor := MeshInstance3D.new()
            armor.name = "ArmorVisual"
            var armor_mesh := BoxMesh.new()
            armor_mesh.size = Vector3(1.05, 0.95, 0.48) if armor_item == "Gundam-Class Frame" else Vector3(0.82, 0.82, 0.38)
            armor.mesh = armor_mesh
            armor.position = Vector3(0.0, 1.0, 0.0)
            var armor_material := StandardMaterial3D.new()
            armor_material.albedo_color = Color(0.13, 0.18, 0.28)
            armor_material.metallic = 0.9
            armor_material.emission_enabled = true
            armor_material.emission = Color(0.05, 0.5, 0.9)
            armor_material.emission_energy_multiplier = 1.0
            armor.material_override = armor_material
            add_child(armor)
    if weapon_item != _last_weapon_item:
        var old_weapon := get_node_or_null("WeaponVisual")
        if old_weapon != null:
            old_weapon.queue_free()
        _last_weapon_item = weapon_item
        if weapon_item == "Pulse Saber":
            var blade := MeshInstance3D.new()
            blade.name = "WeaponVisual"
            var blade_mesh := BoxMesh.new()
            blade_mesh.size = Vector3(0.07, 1.05, 0.07)
            blade.mesh = blade_mesh
            blade.position = Vector3(0.55, 0.95, -0.1)
            var blade_material := StandardMaterial3D.new()
            blade_material.albedo_color = Color(0.1, 0.9, 1.0)
            blade_material.emission_enabled = true
            blade_material.emission = Color(0.0, 0.75, 1.0)
            blade_material.emission_energy_multiplier = 3.0
            blade.material_override = blade_material
            add_child(blade)

func attack() -> void:
    if attack_cooldown > 0.0 or not spend_stamina(ATTACK_STAMINA_COST):
        return
    if combo_window_timer > 0.0:
        combo_step = mini(3, combo_step + 1)
    else:
        combo_step = 1
    combo_window_timer = 1.05
    var combo_multiplier := 1.0
    if combo_step == 2:
        combo_multiplier = 1.25
    elif combo_step >= 3:
        combo_multiplier = 1.6
    attack_cooldown = 0.68 if combo_step >= 3 else 0.55
    attack_animation_duration = 0.22 + float(combo_step - 1) * 0.035
    attack_animation_timer = attack_animation_duration
    set_meta("combo_step", combo_step)
    set_meta("combo_damage_multiplier", combo_multiplier)
    attack_requested.emit()

func set_block(value: bool) -> void:
    blocking = value and stamina > 0.0

func spend_stamina(amount: float) -> bool:
    if amount <= 0.0:
        return true
    if stamina + 0.001 < amount:
        return false
    stamina = maxf(0.0, stamina - amount)
    stamina_regen_delay = STAMINA_REGEN_DELAY
    return true

func _update_stamina(delta: float) -> void:
    stamina_regen_delay = maxf(0.0, stamina_regen_delay - delta)
    if blocking:
        stamina = maxf(0.0, stamina - BLOCK_STAMINA_DRAIN * delta)
        stamina_regen_delay = maxf(stamina_regen_delay, BLOCK_RELEASE_REGEN_DELAY)
        if stamina <= 0.0:
            blocking = false
            set_meta("combat_notice", "GUARD BROKEN • RECOVER STAMINA")
    elif dodge_timer <= 0.0 and stamina_regen_delay <= 0.0:
        stamina = minf(max_stamina, stamina + STAMINA_REGEN_RATE * delta)
    if sprint_exhausted and stamina >= SPRINT_RECOVERY_THRESHOLD:
        sprint_exhausted = false
