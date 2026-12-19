extends CharacterBody3D
class_name CityCitizen

var citizen_name: String = "Unknown"
var occupation: String = "Resident"
var personality: String = "Friendly"
var temperament: String = "Calm"
var interest: String = "Music"
var home_position: Vector3
var work_position: Vector3
var social_position: Vector3
var relationship: float = 0.0
var routine_clock: float = 0.0
var destination: Vector3
var pause_timer: float = 0.0
var walk_speed: float = 1.5
var body_color: Color = Color(0.2, 0.7, 0.9)
var _gravity: float = 18.0

func configure(profile_name: String, job: String, trait: String, mood: String, hobby: String, color: Color, home: Vector3, work: Vector3, social: Vector3) -> void:
    citizen_name = profile_name
    occupation = job
    personality = trait
    temperament = mood
    interest = hobby
    body_color = color
    home_position = home
    work_position = work
    social_position = social
    destination = work_position
    walk_speed = 1.0 + float(abs(profile_name.hash()) % 9) * 0.12

func _ready() -> void:
    _build_appearance()
    pause_timer = float(abs(citizen_name.hash()) % 8) * 0.4

func _build_appearance() -> void:
    var body_mesh := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.34
    capsule.height = 1.65
    body_mesh.mesh = capsule
    body_mesh.position.y = 0.83
    var material := StandardMaterial3D.new()
    material.albedo_color = body_color
    material.roughness = 0.72
    body_mesh.material_override = material
    add_child(body_mesh)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.25
    head_mesh.height = 0.5
    head.mesh = head_mesh
    head.position.y = 1.72
    head.material_override = material
    add_child(head)

    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.34
    shape.height = 1.65
    collision.shape = shape
    collision.position.y = 0.83
    add_child(collision)

    var name_tag := Label3D.new()
    name_tag.text = citizen_name + " • " + occupation
    name_tag.position.y = 2.25
    name_tag.font_size = 14
    name_tag.modulate = Color(0.82, 0.92, 1.0)
    name_tag.outline_size = 5
    add_child(name_tag)

func _physics_process(delta: float) -> void:
    routine_clock += delta
    if routine_clock >= 45.0:
        routine_clock = 0.0
        _choose_routine_destination()
    pause_timer = maxf(0.0, pause_timer - delta)
    if pause_timer <= 0.0:
        var offset := destination - global_position
        offset.y = 0.0
        if offset.length() < 1.3:
            pause_timer = 3.0 + float(abs(citizen_name.hash()) % 5)
            _choose_routine_destination()
        else:
            var direction := offset.normalized()
            velocity.x = direction.x * walk_speed
            velocity.z = direction.z * walk_speed
            rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, delta * 2.5)
        velocity.z = move_toward(velocity.z, 0.0, delta * 2.5)
    if not is_on_floor():
        velocity.y -= _gravity * delta
    else:
        velocity.y = -0.3
    move_and_slide()

func _choose_routine_destination() -> void:
    var phase := int(Time.get_ticks_msec() / 45000) % 3
    if phase == 0:
        destination = work_position
    elif phase == 1:
        destination = social_position
    else:
        destination = home_position

func speak_to_player() -> String:
    relationship = clampf(relationship + 0.08, -1.0, 1.0)
    var greeting := "Hey. "
    if relationship < -0.25:
        greeting = "I don't know you. "
    elif relationship > 0.45:
        greeting = "Good to see you again. "
    var line := ""
    match personality:
        "Optimistic":
            line = "This city can still become something great. "
        "Cynical":
            line = "Everybody's selling something around here. "
        "Bold":
            line = "If trouble starts, don't expect me to run. "
        "Shy":
            line = "Sorry, I'm not great at talking to strangers. "
        "Curious":
            line = "You ever wonder what goes on behind those locked doors? "
        "Ambitious":
            line = "I'm working on a way to get out of this district. "
        "Funny":
            line = "I had a plan today. Then the city happened. "
        "Protective":
            line = "Keep your eyes open. People here look after their own. "
        _:
            line = "Just trying to get through the day. "
    var job_line := "I work as a " + occupation.to_lower() + ". "
    var hobby_line := "When I'm off, I'm usually into " + interest.to_lower() + "."
    if temperament == "Hot-headed" and relationship < 0.2:
        return citizen_name + ": " + "What do you want? Don't waste my time."
    if temperament == "Nervous":
        return citizen_name + ": " + greeting + "Things feel tense lately. " + hobby_line
    return citizen_name + ": " + greeting + line + job_line + hobby_line

func react_to_player_action(action: String) -> void:
    if action == "help":
        relationship = clampf(relationship + 0.35, -1.0, 1.0)
    elif action == "threaten":
        relationship = clampf(relationship - 0.45, -1.0, 1.0)
