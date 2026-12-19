extends CharacterBody3D

@export var walk_speed := 5.2
@export var sprint_speed := 8.2
@export var jump_velocity := 5.0
@export var gravity := 18.0
var move_input := Vector2.ZERO
var sprinting := false

func _ready() -> void:
    add_to_group("player")
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    var body_mesh := MeshInstance3D.new()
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

    var camera := Camera3D.new()
    camera.name = "FollowCamera"
    camera.position = Vector3(0, 4.0, 7.5)
    camera.rotation_degrees = Vector3(-17, 0, 0)
    camera.current = true
    add_child(camera)

func _physics_process(delta: float) -> void:
    var keyboard := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var direction_input := move_input if move_input.length() > 0.1 else keyboard
    var direction := Vector3(direction_input.x, 0, direction_input.y)
    direction = direction.rotated(Vector3.UP, rotation.y).normalized()
    var speed := sprint_speed if sprinting or Input.is_action_pressed("sprint") else walk_speed
    velocity.x = direction.x * speed
    velocity.z = direction.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump"):
        velocity.y = jump_velocity
    move_and_slide()

func set_move_input(value: Vector2) -> void:
    move_input = value
