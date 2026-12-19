extends CharacterBody3D
class_name DriveableVehicle

@export var vehicle_name: String = "NIGHTRUNNER"
@export var is_aircraft: bool = false
@export var drive_speed: float = 22.0
@export var boost_speed: float = 34.0
@export var turn_rate: float = 1.8

var occupant: CharacterBody3D
var vehicle_camera: Camera3D
var vertical_speed: float = 0.0
var _gravity: float = 18.0
var touch_direction: Vector2 = Vector2.ZERO
var touch_boost: bool = false
var touch_lift: float = 0.0

func _ready() -> void:
    _build_vehicle()
    set_physics_process(false)

func _build_vehicle() -> void:
    var body := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = Vector3(2.2, 0.65, 4.2) if not is_aircraft else Vector3(3.2, 0.75, 5.0)
    body.mesh = mesh
    body.position.y = 0.75
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.035, 0.09, 0.16) if not is_aircraft else Color(0.08, 0.12, 0.2)
    material.metallic = 0.82
    material.roughness = 0.22
    material.emission_enabled = true
    material.emission = Color(0.0, 0.72, 1.0)
    material.emission_energy_multiplier = 1.2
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

    if not is_aircraft:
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
    else:
        for side in [-1.0, 1.0]:
            var wing := MeshInstance3D.new()
            var wing_mesh := BoxMesh.new()
            wing_mesh.size = Vector3(5.8, 0.12, 1.0)
            wing.mesh = wing_mesh
            wing.position = Vector3(0.0, 0.72, 0.3)
            add_child(wing)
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

    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = Vector3(2.2, 1.1, 4.2) if not is_aircraft else Vector3(3.2, 1.2, 5.0)
    collision.shape = shape
    collision.position.y = 0.75
    add_child(collision)

    vehicle_camera = Camera3D.new()
    vehicle_camera.position = Vector3(0.0, 4.2, 8.5)
    vehicle_camera.rotation_degrees.x = -17.0
    vehicle_camera.fov = 78.0
    add_child(vehicle_camera)

func interact_with(player: CharacterBody3D) -> void:
    if occupant == player:
        exit_vehicle()
        return
    if occupant != null:
        return
    occupant = player
    player.visible = false
    player.set_physics_process(false)
    var player_camera := player.get_node_or_null("CameraPivot/ThirdPersonCamera") as Camera3D
    if player_camera != null:
        player_camera.current = false
    vehicle_camera.current = true
    set_physics_process(true)

func set_touch_direction(direction: Vector2) -> void:
    touch_direction = direction.limit_length(1.0)

func set_touch_boost(value: bool) -> void:
    touch_boost = value

func set_touch_lift(value: float) -> void:
    touch_lift = clampf(value, -1.0, 1.0)

func exit_vehicle() -> void:
    if occupant == null:
        return
    var player := occupant
    occupant = null
    player.global_position = global_position + global_transform.basis.x * 2.5 + Vector3.UP
    player.velocity = Vector3.ZERO
    player.visible = true
    player.set_physics_process(true)
    vehicle_camera.current = false
    var player_camera := player.get_node_or_null("CameraPivot/ThirdPersonCamera") as Camera3D
    if player_camera != null:
        player_camera.current = true
    set_physics_process(false)

func _physics_process(delta: float) -> void:
    if occupant == null:
        return
    var throttle := 0.0
    if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
        throttle += 1.0
    if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
        throttle -= 0.65
    if absf(touch_direction.y) > 0.1:
        throttle = -touch_direction.y
    var steering := 0.0
    if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
        steering += 1.0
    if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
        steering -= 1.0
    if absf(touch_direction.x) > 0.1:
        steering = touch_direction.x
    var speed := boost_speed if Input.is_key_pressed(KEY_SHIFT) or touch_boost else drive_speed
    var forward := -global_transform.basis.z
    velocity.x = forward.x * throttle * speed
    velocity.z = forward.z * throttle * speed
    rotation.y += steering * turn_rate * delta * clampf(absf(throttle) + 0.2, 0.2, 1.0)
    if is_aircraft:
        var lift := 0.0
        if Input.is_key_pressed(KEY_SPACE):
            lift += 1.0
        if Input.is_key_pressed(KEY_CTRL):
            lift -= 1.0
        lift += touch_lift
        vertical_speed = move_toward(vertical_speed, lift * 9.0, delta * 5.0)
        velocity.y = vertical_speed
    else:
        if not is_on_floor():
            velocity.y -= _gravity * delta
        else:
            velocity.y = -0.5
    move_and_slide()
