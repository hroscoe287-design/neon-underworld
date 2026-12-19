extends CharacterBody3D
class_name DriveableVehicle

signal vehicle_damaged(vehicle_name: String, health: float, max_health: float)

@export var vehicle_name: String = "NIGHTRUNNER"
@export var is_aircraft: bool = false
@export var is_watercraft: bool = false
@export var drive_speed: float = 22.0
@export var boost_speed: float = 34.0
@export var turn_rate: float = 1.8
@export var acceleration: float = 16.0
@export var braking_force: float = 28.0
@export var rolling_drag: float = 5.5
@export var steering_speed_floor: float = 0.18
@export var aircraft_lift_response: float = 7.0

var current_speed: float = 0.0
var occupant: CharacterBody3D
var vehicle_camera: Camera3D
var vertical_speed: float = 0.0
var is_submerged: bool = false
var surface_condition: String = "CLEAR"
var hover_mode: bool = false
var _gravity: float = 18.0
var touch_direction: Vector2 = Vector2.ZERO
var touch_boost: bool = false
var touch_lift: float = 0.0
var max_vehicle_health: float = 100.0
var vehicle_health: float = 100.0
var crash_damage_cooldown: float = 0.0
var wrecked: bool = false
var _wheels: Array[MeshInstance3D] = []
var _front_wheels: Array[MeshInstance3D] = []
var _body_material: StandardMaterial3D
var _body_visual: MeshInstance3D
var _thruster_materials: Array[StandardMaterial3D] = []
var _visual_clock: float = 0.0

func _ready() -> void:
    _build_vehicle()
    set_physics_process(false)

func _build_vehicle() -> void:
    var body := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(4.2, 0.7, 10.5) if is_watercraft else (Vector3(2.2, 0.65, 4.2) if not is_aircraft else Vector3(3.2, 0.75, 5.0))
    body.mesh = mesh
    body.position.y = 0.75
    _body_visual = body
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.035, 0.16, 0.22) if is_watercraft else (Color(0.035, 0.09, 0.16) if not is_aircraft else Color(0.08, 0.12, 0.2))
    material.metallic = 0.82
    material.roughness = 0.22
    material.emission_enabled = true
    material.emission = Color(0.0, 0.72, 1.0)
    material.emission_energy_multiplier = 1.2
    _body_material = material
    body.material_override = material
    add_child(body)

    var canopy := MeshInstance3D.new()
    var canopy_mesh := BoxMesh.new()
    canopy_mesh.size = Vector3(1.45, 0.55, 1.7)
    canopy.mesh = canopy_mesh
    canopy.position = Vector3(0.0, 1.25, -0.35)
    var glass := StandardMaterial3D.new()
    glass.albedo_color = Color(0.015, 0.28, 0.38, 0.78)
    glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    glass.metallic = 0.6
    canopy.material_override = glass
    add_child(canopy)

    if is_watercraft:
        var deck := MeshInstance3D.new()
        var deck_mesh := BoxMesh.new()
        deck_mesh.size = Vector3(3.4, 0.32, 6.0)
        deck.mesh = deck_mesh
        deck.position = Vector3(0.0, 0.62, -0.2)
        deck.material_override = material
        add_child(deck)
        var cabin := MeshInstance3D.new()
        var cabin_mesh := BoxMesh.new()
        cabin_mesh.size = Vector3(2.3, 1.35, 2.8)
        cabin.mesh = cabin_mesh
        cabin.position = Vector3(0.0, 1.55, 0.45)
        cabin.material_override = glass
        add_child(cabin)
        for side in [-1.0, 1.0]:
            var rail := MeshInstance3D.new()
            var rail_mesh := BoxMesh.new()
            rail_mesh.size = Vector3(0.12, 0.48, 5.4)
            rail.mesh = rail_mesh
            rail.position = Vector3(side * 1.75, 1.0, -0.25)
            rail.material_override = material
            add_child(rail)
        for thruster_side in [-1.0, 1.0]:
            var thruster := MeshInstance3D.new()
            var thruster_mesh := CylinderMesh.new()
            thruster_mesh.top_radius = 0.28
            thruster_mesh.bottom_radius = 0.28
            thruster_mesh.height = 0.8
            thruster.mesh = thruster_mesh
            thruster.rotation_degrees.x = 90.0
            thruster.position = Vector3(thruster_side * 1.25, 0.55, 4.5)
            thruster.material_override = material
            add_child(thruster)
            _thruster_materials.append(material)
    elif not is_aircraft:
        for side in [-1.0, 1.0]:
            for front_back in [-1.0, 1.0]:
                var wheel := MeshInstance3D.new()
                var wheel_mesh := CylinderMesh.new()
                wheel_mesh.top_radius = 0.38
                wheel_mesh.bottom_radius = 0.38
                wheel_mesh.height = 0.22
                wheel.mesh = wheel_mesh
                wheel.rotation_degrees.z = 90.0
                wheel.position = Vector3(side * 1.05, 0.38, front_back * 1.25)
                var tire := StandardMaterial3D.new()
                tire.albedo_color = Color(0.012, 0.015, 0.025)
                wheel.material_override = tire
                add_child(wheel)
                _wheels.append(wheel)
                if front_back < 0.0:
                    _front_wheels.append(wheel)
    else:
        var wing := MeshInstance3D.new()
        var wing_mesh := BoxMesh.new()
        wing_mesh.size = Vector3(5.8, 0.12, 1.0)
        wing.mesh = wing_mesh
        wing.position = Vector3(0.0, 0.72, 0.3)
        wing.material_override = material
        add_child(wing)
        for side in [-1.0, 1.0]:
            var thruster := MeshInstance3D.new()
            var thruster_mesh := CylinderMesh.new()
            thruster_mesh.top_radius = 0.24
            thruster_mesh.bottom_radius = 0.24
            thruster_mesh.height = 0.7
            thruster.mesh = thruster_mesh
            thruster.rotation_degrees.x = 90.0
            thruster.position = Vector3(side * 2.0, 0.55, 0.55)
            thruster.material_override = material
            add_child(thruster)
            _thruster_materials.append(material)

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(4.2, 1.5, 10.5) if is_watercraft else (Vector3(2.2, 1.1, 4.2) if not is_aircraft else Vector3(3.2, 1.2, 5.0))
    collision.shape = shape
    collision.position.y = 0.75
    add_child(collision)

    vehicle_camera = Camera3D.new()
    vehicle_camera.position = Vector3(0.0, 4.2, 8.5)
    vehicle_camera.rotation_degrees.x = -17.0
    vehicle_camera.fov = 78.0
    add_child(vehicle_camera)

func interact_with(player: CharacterBody3D) -> void:
    # A disabled wreck must never hide the player inside an unusable vehicle.
    if wrecked:
        return
    if occupant == player:
        exit_vehicle()
        return
    if occupant != null:
        return
    # Start each driving session with neutral controls, even if a prior
    # touch release was missed while the vehicle was unoccupied.
    set_touch_direction(Vector2.ZERO)
    set_touch_boost(false)
    set_touch_lift(0.0)
    occupant = player
    player.visible = false
    player.set_physics_process(false)
    var player_camera := player.get_node_or_null("CameraPivot/ThirdPersonCamera") as Camera3D
    if player_camera != null:
        player_camera.current = false
    if vehicle_camera != null:
        vehicle_camera.current = true
    set_physics_process(true)

func toggle_water_mode(mode: String) -> void:
    if not is_watercraft or wrecked:
        return
    if mode == "hover":
        hover_mode = not hover_mode
        is_submerged = false
    elif mode == "submerge" and global_position.x >= 168.0:
        is_submerged = not is_submerged
        hover_mode = false

func set_surface_condition(condition: String) -> void:
    surface_condition = condition if condition in ["CLEAR", "RAIN", "STORM", "HAZE"] else "CLEAR"


func _get_surface_grip() -> float:
    match surface_condition:
        "RAIN":
            return 0.76
        "STORM":
            return 0.58
        _:
            return 1.0


func set_touch_direction(direction: Vector2) -> void:
    touch_direction = direction.limit_length(1.0)

func set_touch_boost(value: bool) -> void:
    touch_boost = value

func set_touch_lift(value: float) -> void:
    touch_lift = clampf(value, -1.0, 1.0)

func _find_safe_exit_position(player: CharacterBody3D) -> Vector3:
    var shape_node := player.get_node_or_null("CollisionShape3D") as CollisionShape3D
    var right := global_transform.basis.x.normalized()
    var forward := -global_transform.basis.z.normalized()
    var candidates: Array[Vector3] = [
        global_position + right * 2.7 + Vector3.UP,
        global_position - right * 2.7 + Vector3.UP,
        global_position + forward * 3.4 + Vector3.UP,
        global_position - forward * 3.4 + Vector3.UP,
        global_position + Vector3.UP * 2.4
    ]
    if shape_node == null or shape_node.shape == null or not is_inside_tree():
        return candidates[0]
    var space := get_world_3d().direct_space_state
    for candidate in candidates:
        var query := PhysicsShapeQueryParameters3D.new()
        query.shape = shape_node.shape
        query.transform = Transform3D(player.global_basis * shape_node.transform.basis, candidate + player.global_basis * shape_node.position)
        query.collision_mask = player.collision_mask
        query.exclude = [player.get_rid(), get_rid()]
        query.margin = 0.05
        if space.intersect_shape(query, 1).is_empty():
            return candidate
    # If every side is blocked, place the player above the vehicle rather than
    # embedding them in a wall or another parked vehicle.
    return global_position + Vector3.UP * 3.0


func exit_vehicle() -> void:
    if occupant == null:
        return
    var player := occupant
    # Never carry held touch input into the next driver or a later re-entry.
    set_touch_direction(Vector2.ZERO)
    set_touch_boost(false)
    set_touch_lift(0.0)
    occupant = null
    player.global_position = _find_safe_exit_position(player)
    player.velocity = Vector3.ZERO
    player.visible = true
    player.set_physics_process(true)
    if vehicle_camera != null:
        vehicle_camera.current = false
    var player_camera := player.get_node_or_null("CameraPivot/ThirdPersonCamera") as Camera3D
    if player_camera != null:
        player_camera.current = true
    set_physics_process(false)

func _physics_process(delta: float) -> void:
    if occupant == null or wrecked:
        return
    crash_damage_cooldown = maxf(0.0, crash_damage_cooldown - delta)

    var throttle := 0.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        throttle += 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        throttle -= 1.0
    if absf(touch_direction.y) > 0.1:
        # Combine keyboard and touch axes so either input can assist the other.
        throttle = clampf(throttle - touch_direction.y, -1.0, 1.0)

    var steering := 0.0
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        steering += 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        steering -= 1.0
    if absf(touch_direction.x) > 0.1:
        steering = clampf(steering + touch_direction.x, -1.0, 1.0)

    var boosting := Input.is_key_pressed(KEY_SHIFT) or touch_boost
    var target_speed := boost_speed if boosting else drive_speed
    var max_reverse := drive_speed * 0.32
    var desired_speed := throttle * (target_speed if throttle >= 0.0 else max_reverse)
    var response := acceleration
    if is_aircraft:
        response *= 0.72
    # Brake to a full stop before engaging reverse. Applying reverse
    # acceleration and braking in the same frame made direction changes abrupt.
    if not is_aircraft and throttle < -0.05 and current_speed > 0.0:
        current_speed = move_toward(current_speed, 0.0, braking_force * _get_surface_grip() * delta)
    elif absf(throttle) > 0.05:
        current_speed = move_toward(current_speed, desired_speed, response * delta)
    else:
        current_speed = move_toward(current_speed, 0.0, rolling_drag * delta)

    var speed_ratio := clampf(absf(current_speed) / maxf(target_speed, 1.0), 0.0, 1.0)
    var forward := -global_transform.basis.z
    var horizontal_velocity := Vector3(velocity.x, 0.0, velocity.z)
    var desired_velocity := forward * current_speed
    var grip := 1.0 if is_aircraft else (1.8 if is_watercraft else 4.5 * _get_surface_grip())
    horizontal_velocity = horizontal_velocity.lerp(desired_velocity, clampf(grip * delta, 0.0, 1.0))
    velocity.x = horizontal_velocity.x
    velocity.z = horizontal_velocity.z

    var steering_authority := lerpf(steering_speed_floor, 1.0, speed_ratio)
    if is_aircraft:
        steering_authority = lerpf(0.45, 1.0, speed_ratio)
    elif not is_watercraft:
        steering_authority *= _get_surface_grip()
    rotation.y += steering * turn_rate * steering_authority * delta * (1.0 if current_speed >= 0.0 else -1.0)

    if is_watercraft:
        if Input.is_key_just_pressed(KEY_H):
            toggle_water_mode("hover")
        if Input.is_key_just_pressed(KEY_C):
            toggle_water_mode("submerge")
        var vertical_input := 0.0
        if Input.is_key_pressed(KEY_SPACE):
            vertical_input += 1.0
        if Input.is_key_pressed(KEY_CTRL):
            vertical_input -= 1.0
        var target_depth := 0.85
        if hover_mode:
            target_depth = 2.8
        elif is_submerged and global_position.x >= 168.0:
            target_depth = -8.0
        elif is_submerged:
            is_submerged = false
        var target_vertical_speed := clampf((target_depth - global_position.y) * 2.2, -5.0, 5.0) + vertical_input * 3.2
        vertical_speed = move_toward(vertical_speed, target_vertical_speed, delta * 4.0)
        velocity.y = vertical_speed
        rotation.z = lerpf(rotation.z, -steering * 0.08 * speed_ratio, clampf(delta * 2.0, 0.0, 1.0))
        rotation.x = lerpf(rotation.x, -throttle * 0.035 * speed_ratio, clampf(delta * 2.0, 0.0, 1.0))
    elif is_aircraft:
        var lift := 0.0
        if Input.is_key_pressed(KEY_SPACE):
            lift += 1.0
        if Input.is_key_pressed(KEY_CTRL):
            lift -= 1.0
        lift = clampf(lift + touch_lift, -1.0, 1.0)
        # Wing lift builds with forward airspeed; a stationary aircraft
        # cannot climb vertically just because the player holds lift.
        var lift_authority := clampf(speed_ratio / 0.35, 0.0, 1.0)
        # Airspeed supplies wing lift, while slow flight loses lift and sinks.
        # The lift control adds pilot input on top of the aerodynamic force.
        var aerodynamic_lift := _gravity * lift_authority
        var lift_target := lift * 10.0 * lift_authority + aerodynamic_lift - _gravity
        vertical_speed = move_toward(vertical_speed, lift_target, delta * aircraft_lift_response)
        velocity.y = vertical_speed
        var bank_target := -steering * 0.28 * speed_ratio
        rotation.z = lerpf(rotation.z, bank_target, clampf(delta * 2.8, 0.0, 1.0))
        var pitch_target := -throttle * 0.12 * speed_ratio
        rotation.x = lerpf(rotation.x, pitch_target, clampf(delta * 2.0, 0.0, 1.0))
    else:
        rotation.z = lerpf(rotation.z, 0.0, clampf(delta * 5.0, 0.0, 1.0))
        if not is_on_floor():
            velocity.y -= _gravity * delta
        else:
            velocity.y = -0.5

    var impact_vertical_speed := vertical_speed
    move_and_slide()
    _animate_vehicle_visuals(delta, steering)
    if is_watercraft and is_on_floor() and not is_submerged:
        vertical_speed = 0.0
        velocity.y = 0.0
    if is_aircraft and is_on_floor():
        # A hard touchdown damages the airframe; a gentle landing is safe.
        if impact_vertical_speed <= -7.5 and crash_damage_cooldown <= 0.0:
            var landing_damage := clampf((absf(impact_vertical_speed) - 6.0) * 2.4, 4.0, 35.0)
            _apply_vehicle_damage(landing_damage, 1.0)
        # Keep the aircraft settled on the runway until it accelerates again.
        vertical_speed = 0.0
        velocity.y = 0.0
    if not is_aircraft and is_on_wall():
        if crash_damage_cooldown <= 0.0 and absf(current_speed) >= 8.0:
            var impact_damage := clampf((absf(current_speed) - 6.0) * 0.85, 4.0, 22.0)
            _apply_vehicle_damage(impact_damage, 0.8)
        current_speed *= 0.72

func _apply_vehicle_damage(amount: float, cooldown: float) -> void:
    if wrecked or amount <= 0.0:
        return
    vehicle_health = maxf(0.0, vehicle_health - amount)
    crash_damage_cooldown = maxf(crash_damage_cooldown, cooldown)
    vehicle_damaged.emit(vehicle_name, vehicle_health, max_vehicle_health)
    if vehicle_health <= 0.0:
        wrecked = true
        _set_wreck_visual_state(true)
        current_speed = 0.0
        vertical_speed = 0.0
        velocity = Vector3.ZERO
        set_touch_direction(Vector2.ZERO)
        set_touch_boost(false)
        set_touch_lift(0.0)
        # A destroyed vehicle must not leave its driver hidden or trapped.
        if occupant != null:
            exit_vehicle()
        else:
            set_physics_process(false)


func _animate_vehicle_visuals(delta: float, steering: float = 0.0) -> void:
    # Keep the wreck presentation stable; ordinary wear animation must not
    # overwrite the emergency-red disabled state.
    if wrecked:
        return
    _visual_clock += delta
    if is_aircraft or is_watercraft:
        var thrust_ratio := clampf(absf(current_speed) / maxf(boost_speed, 1.0), 0.0, 1.0)
        var pulse := 0.75 + sin(_visual_clock * 18.0) * 0.12 + thrust_ratio * 0.55
        for thruster_material in _thruster_materials:
            if is_instance_valid(thruster_material):
                thruster_material.emission_energy_multiplier = pulse
    else:
        # A subtle body roll makes high-speed cornering readable without
        # changing the vehicle collision body or its physical handling.
        var speed_ratio := clampf(absf(current_speed) / maxf(boost_speed, 1.0), 0.0, 1.0)
        if is_instance_valid(_body_visual):
            var lean_target := -steering * 0.075 * speed_ratio
            _body_visual.rotation.z = lerpf(_body_visual.rotation.z, lean_target, clampf(delta * 7.0, 0.0, 1.0))
        # Wheels roll in proportion to actual forward/reverse speed; front
        # wheels visibly steer so cornering reads clearly from the chase camera.
        var wheel_rotation := current_speed * delta / 0.38
        for wheel in _wheels:
            if is_instance_valid(wheel):
                wheel.rotate_object_local(Vector3.RIGHT, wheel_rotation)
        for wheel in _front_wheels:
            if is_instance_valid(wheel):
                wheel.rotation.y = lerp_angle(wheel.rotation.y, -steering * 0.42, clampf(delta * 10.0, 0.0, 1.0))
    if is_instance_valid(_body_material):
        var damage_ratio := 1.0 - clampf(vehicle_health / maxf(max_vehicle_health, 1.0), 0.0, 1.0)
        var base_color := Color(0.035, 0.16, 0.22) if is_watercraft else (Color(0.08, 0.12, 0.2) if is_aircraft else Color(0.035, 0.09, 0.16))
        _body_material.emission_energy_multiplier = 1.2 + damage_ratio * 0.9
        _body_material.albedo_color = base_color.lerp(Color(0.22, 0.035, 0.045), damage_ratio * 0.62)


func _set_wreck_visual_state(is_wrecked: bool) -> void:
    if not is_instance_valid(_body_material):
        return
    if is_wrecked:
        _body_material.albedo_color = Color(0.12, 0.025, 0.035)
        _body_material.emission = Color(0.9, 0.035, 0.01)
        _body_material.emission_energy_multiplier = 0.35
        _body_material.roughness = 0.88
        if is_instance_valid(_body_visual):
            _body_visual.rotation.z = -0.12
    else:
        _body_material.albedo_color = Color(0.035, 0.16, 0.22) if is_watercraft else (Color(0.035, 0.09, 0.16) if not is_aircraft else Color(0.08, 0.12, 0.2))
        _body_material.emission = Color(0.0, 0.72, 1.0)
        _body_material.emission_energy_multiplier = 1.2
        _body_material.roughness = 0.22
        if is_instance_valid(_body_visual):
            _body_visual.rotation.z = 0.0


func repair_vehicle() -> void:
    # A garage repair restores a safe, neutral vehicle state as well as health.
    vehicle_health = max_vehicle_health
    wrecked = false
    _set_wreck_visual_state(false)
    crash_damage_cooldown = 0.0
    current_speed = 0.0
    vertical_speed = 0.0
    velocity = Vector3.ZERO
    hover_mode = false
    is_submerged = false
    rotation.x = 0.0
    rotation.z = 0.0
    set_touch_direction(Vector2.ZERO)
    set_touch_boost(false)
    set_touch_lift(0.0)
    vehicle_damaged.emit(vehicle_name, vehicle_health, max_vehicle_health)
