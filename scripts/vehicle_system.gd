extends Node3D
## Drivable ground vehicles and aircraft with dedicated chase/cockpit cameras.
signal vehicle_message(message: String)
signal vehicle_mode_changed(active: bool, is_flight: bool)

var touch_throttle := 0.0
var touch_steering := 0.0
var touch_lift := 0.0

const VEHICLES := [
    {"name":"VANTA R-9","kind":"GROUND","color":Color(0.035,0.055,0.09),"pos":Vector3(-8,0.45,-7),"speed":27.0},
    {"name":"NEON VIPER","kind":"GROUND","color":Color(0.04,0.62,0.82),"pos":Vector3(8,0.45,-7),"speed":31.0},
    {"name":"SCARLET COMET","kind":"GROUND","color":Color(0.85,0.07,0.15),"pos":Vector3(-8,0.45,7),"speed":34.0},
    {"name":"CHROME PHOENIX","kind":"GROUND","color":Color(0.62,0.68,0.76),"pos":Vector3(8,0.45,7),"speed":29.0},
    {"name":"STARFIRE INTERCEPTOR","kind":"FLIGHT","color":Color(0.1,0.72,1.0),"pos":Vector3(25,5,-18),"speed":48.0},
    {"name":"NOVA RAPTOR","kind":"FLIGHT","color":Color(0.9,0.18,0.52),"pos":Vector3(-25,6,-18),"speed":55.0}
]

var vehicles: Array[CharacterBody3D] = []
var player: CharacterBody3D
var active_vehicle: CharacterBody3D
var active_data: Dictionary = {}
var vehicle_camera: Camera3D
var cockpit_view := false
var throttle := 0.0
var steering := 0.0
var vertical_input := 0.0
var speed_now := 0.0
var nearby_vehicle: CharacterBody3D

func _ready() -> void:
    _spawn_vehicles()

func _unhandled_input(event: InputEvent) -> void:
    if active_vehicle == null:
        return
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_C and active_data.get("kind","") == "FLIGHT":
            _set_camera_view(not cockpit_view)
        elif event.keycode == KEY_Q or event.keycode == KEY_E:
            exit_vehicle()

func _physics_process(delta: float) -> void:
    if active_vehicle == null:
        _find_nearby_vehicle()
        return
    var forward_input := Input.get_axis("ui_down", "ui_up")
    var turn_input := Input.get_axis("ui_left", "ui_right")
    if absf(touch_throttle) > absf(forward_input): forward_input = touch_throttle
    if absf(touch_steering) > absf(turn_input): turn_input = touch_steering
    if Input.is_key_pressed(KEY_W): forward_input = 1.0
    elif Input.is_key_pressed(KEY_S): forward_input = -1.0
    if Input.is_key_pressed(KEY_A): turn_input = -1.0
    elif Input.is_key_pressed(KEY_D): turn_input = 1.0
    throttle = move_toward(throttle, forward_input, delta * 1.8)
    steering = move_toward(steering, turn_input, delta * 3.5)
    var kind: String = active_data.get("kind","GROUND")
    var max_speed: float = float(active_data.get("speed",28.0))
    speed_now = move_toward(speed_now, throttle * max_speed, delta * (20.0 if kind == "GROUND" else 13.0))
    active_vehicle.rotate_y(-steering * delta * (1.35 if kind == "GROUND" else 1.0) * clampf(absf(speed_now) / 12.0, 0.25, 1.5))
    var forward := -active_vehicle.global_transform.basis.z
    if kind == "GROUND":
        active_vehicle.velocity.x = forward.x * speed_now
        active_vehicle.velocity.z = forward.z * speed_now
        active_vehicle.velocity.y = -1.0
        active_vehicle.move_and_slide()
        active_vehicle.global_position.y = 0.45
    else:
        var lift := Input.get_axis("ui_page_down", "ui_page_up")
        if absf(touch_lift) > absf(lift): lift = touch_lift
        if Input.is_key_pressed(KEY_SPACE): lift = 1.0
        elif Input.is_key_pressed(KEY_CTRL): lift = -1.0
        vertical_input = move_toward(vertical_input, lift, delta * 2.0)
        active_vehicle.velocity = forward * speed_now + Vector3.UP * vertical_input * 18.0
        active_vehicle.move_and_slide()
        active_vehicle.global_position.y = clampf(active_vehicle.global_position.y, 2.0, 90.0)
        active_vehicle.rotation.x = lerpf(active_vehicle.rotation.x, -forward_input * 0.18, delta * 2.0)
    if vehicle_camera and not cockpit_view:
        vehicle_camera.look_at(active_vehicle.global_position + forward * 7.0 + Vector3.UP * 1.2, Vector3.UP)

func _spawn_vehicles() -> void:
    for data in VEHICLES:
        var vehicle := CharacterBody3D.new()
        vehicle.name = String(data.name).replace(" ","_")
        vehicle.position = data.pos
        vehicle.set_meta("vehicle_data",data)
        _build_vehicle_mesh(vehicle,data)
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = Vector3(2.5,1.2,4.8) if data.kind == "GROUND" else Vector3(3.6,1.1,5.8)
        collision.shape = shape
        collision.position.y = 0.2
        vehicle.add_child(collision)
        add_child(vehicle)
        vehicles.append(vehicle)

func _build_vehicle_mesh(root: Node3D, data: Dictionary) -> void:
    var flight: bool = data.kind == "FLIGHT"
    _part(root,Vector3(2.25,0.65,4.4) if not flight else Vector3(2.0,0.65,5.0),Vector3(0,0.15,0),data.color)
    _part(root,Vector3(1.55,0.58,1.65),Vector3(0,0.68,-0.35),Color(0.025,0.055,0.09))
    if flight:
        _part(root,Vector3(5.6,0.12,1.15),Vector3(0,0.05,0.2),data.color)
        _part(root,Vector3(0.18,0.12,2.8),Vector3(0,0.25,1.7),data.color)
        _part(root,Vector3(0.45,0.3,0.55),Vector3(0,-0.2,-2.45),Color(0.1,0.85,1.0),true)
    else:
        for side in [-1.0,1.0]:
            for z in [-1.35,1.35]:
                var wheel := MeshInstance3D.new()
                var mesh := CylinderMesh.new()
                mesh.top_radius=0.4
                mesh.bottom_radius=0.4
                mesh.height=0.25
                wheel.mesh=mesh
                wheel.rotation_degrees.z=90
                wheel.position=Vector3(side*1.18,-0.15,z)
                wheel.material_override=_material(Color(0.012,0.012,0.02))
                root.add_child(wheel)
    _part(root,Vector3(2.3,0.08,0.14),Vector3(0,-0.18,-2.18),Color(0.1,0.85,1.0),true)
    var tag := Label3D.new()
    tag.text = data.name + "  •  " + ("FLIGHT" if flight else "DRIVE")
    tag.position.y = 1.65
    tag.font_size = 20
    tag.modulate = Color(0.35,0.9,1.0)
    root.add_child(tag)

func _part(parent: Node3D, size: Vector3, pos: Vector3, color: Color, glow: bool=false) -> void:
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size=size
    mesh.mesh=box
    mesh.position=pos
    mesh.material_override=_material(color,glow)
    parent.add_child(mesh)

func _material(color: Color, glow: bool=false) -> StandardMaterial3D:
    var mat := StandardMaterial3D.new()
    mat.albedo_color=color
    if glow:
        mat.emission_enabled=true
        mat.emission=color
        mat.emission_energy_multiplier=2.0
    return mat

func _find_nearby_vehicle() -> void:
    var players := get_tree().get_nodes_in_group("player")
    if players.is_empty():
        return
    player = players[0] as CharacterBody3D
    var nearest: CharacterBody3D
    var nearest_distance := 4.8
    for vehicle in vehicles:
        var distance := player.global_position.distance_to(vehicle.global_position)
        if distance < nearest_distance:
            nearest = vehicle
            nearest_distance = distance
    if nearest != nearby_vehicle:
        nearby_vehicle = nearest
        if nearby_vehicle:
            var data: Dictionary = nearby_vehicle.get_meta("vehicle_data")
            vehicle_message.emit("PRESS Q / INTERACT TO ENTER " + data.name)
        else:
            vehicle_message.emit("")

func interact() -> bool:
    if active_vehicle:
        exit_vehicle()
        return true
    if nearby_vehicle:
        enter_vehicle(nearby_vehicle)
        return true
    return false

func enter_vehicle(vehicle: CharacterBody3D) -> void:
    player = get_tree().get_first_node_in_group("player") as CharacterBody3D
    if player == null:
        return
    active_vehicle=vehicle
    active_data=vehicle.get_meta("vehicle_data")
    player.visible=false
    player.set_physics_process(false)
    player.collision_layer=0
    player.collision_mask=0
    var player_camera := player.find_child("ThirdPersonCamera",true,false) as Camera3D
    if player_camera:
        player_camera.current=false
    vehicle_camera=Camera3D.new()
    vehicle_camera.name="VehicleCamera"
    vehicle.add_child(vehicle_camera)
    vehicle_camera.current=true
    cockpit_view=false
    _set_camera_view(false)
    speed_now=0.0
    vehicle_mode_changed.emit(true, active_data.kind == "FLIGHT")
    vehicle_message.emit("PILOTING " + active_data.name + " • W/S THROTTLE • A/D STEER" + (" • SPACE/CTRL ALTITUDE • C COCKPIT VIEW" if active_data.kind=="FLIGHT" else " • Q EXIT"))

func exit_vehicle() -> void:
    if active_vehicle == null:
        return
    var exit_position := active_vehicle.global_position + active_vehicle.global_transform.basis.x * 3.0
    if player:
        player.global_position=exit_position
        player.visible=true
        player.collision_layer=1
        player.collision_mask=1
        player.set_physics_process(true)
        var player_camera := player.find_child("ThirdPersonCamera",true,false) as Camera3D
        if player_camera:
            player_camera.current=true
    if vehicle_camera:
        vehicle_camera.queue_free()
    vehicle_camera=null
    active_vehicle=null
    active_data={}
    speed_now=0.0
    touch_throttle=0.0
    touch_steering=0.0
    touch_lift=0.0
    nearby_vehicle=null
    vehicle_mode_changed.emit(false, false)
    vehicle_message.emit("EXITED VEHICLE")

func _set_camera_view(cockpit: bool) -> void:
    cockpit_view=cockpit
    if vehicle_camera == null or active_vehicle == null:
        return
    if cockpit:
        vehicle_camera.position=Vector3(0,1.0,-0.25)
        vehicle_camera.rotation=Vector3.ZERO
        vehicle_camera.fov=88.0
        vehicle_camera.current=true
        vehicle_message.emit("COCKPIT VIEW • C TO SWITCH")
    else:
        vehicle_camera.position=Vector3(0,3.4,8.5) if active_data.kind=="GROUND" else Vector3(0,4.8,11.5)
        vehicle_camera.rotation_degrees=Vector3(-12,0,0)
        vehicle_camera.fov=78.0 if active_data.kind=="GROUND" else 84.0
        vehicle_camera.current=true

func set_touch_throttle(value: float) -> void:
    touch_throttle = clampf(value,-1.0,1.0)

func set_touch_steering(value: float) -> void:
    touch_steering = clampf(value,-1.0,1.0)

func set_touch_lift(value: float) -> void:
    touch_lift = clampf(value,-1.0,1.0)
