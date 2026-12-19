extends Node3D
## Crowd, character personality and vehicle showcase layer for the cyberpunk city.
signal crowd_message(message: String)

const NPC_DATA := [
    {"name":"KING VELVET","role":"Luxury nightlife promoter","personality":"charismatic • extravagant • secretly generous","line":"The skyline is my guest list. Bring me a story worth hearing.","color":Color(0.75,0.18,0.55),"pos":Vector3(2,0, -8)},
    {"name":"DIAMOND DRE","role":"Flying-car boulevard kingpin","personality":"flashy • ambitious • fiercely loyal","line":"You want the high life? Earn a seat above the traffic.","color":Color(0.95,0.68,0.16),"pos":Vector3(8,0,-5)},
    {"name":"AUNTIE HEX","role":"Street-market fixer","personality":"sharp • protective • knows everybody","line":"I know what you need before you ask. Don't waste my time.","color":Color(0.18,0.85,0.75),"pos":Vector3(72,0,42)},
    {"name":"PATCH","role":"Rogue cybernetic mechanic","personality":"sarcastic • inventive • anxious genius","line":"I can fix anything with a pulse. Probably.","color":Color(0.25,0.65,1.0),"pos":Vector3(-72,0,50)},
    {"name":"SISTER STATIC","role":"Underground DJ and information broker","personality":"enigmatic • playful • observant","line":"Every beat hides a message. Listen between them.","color":Color(1.0,0.2,0.65),"pos":Vector3(0,0,-100)},
    {"name":"MONK ZERO","role":"Vajra Mountain mentor","personality":"patient • disciplined • quietly funny","line":"Control your breath first. The city can wait.","color":Color(0.65,0.78,1.0),"pos":Vector3(-15,0,-12)},
    {"name":"RHEA NIGHTJAR","role":"Dawnwatch vigilante scout","personality":"guarded • principled • relentless","line":"I protect people, not reputations. Decide where you stand.","color":Color(0.3,0.9,1.0),"pos":Vector3(-72,0,-50)},
    {"name":"COUNTESS VESPER","role":"Vampire court emissary","personality":"elegant • calculating • ancient","line":"Immortality is boring. Politics keeps it interesting.","color":Color(0.7,0.25,1.0),"pos":Vector3(75,0,-60)},
    {"name":"MICAH TWO-TONE","role":"Chrome Serpents negotiator","personality":"witty • volatile • opportunistic","line":"One deal, two outcomes. Pick the one you can live with.","color":Color(1.0,0.42,0.12),"pos":Vector3(-75,0,60)},
    {"name":"OLD WIRE","role":"Retired street racer","personality":"gruff • nostalgic • honorable","line":"The fastest car is useless if you don't know the road.","color":Color(0.75,0.8,0.85),"pos":Vector3(10,0,8)}
]

const HOVER_CAR_DATA := [
    {"name":"AURORA IMPERIAL","owner":"King Velvet","color":Color(0.72,0.18,0.62),"pos":Vector3(4,10,-18)},
    {"name":"GILDED PHANTOM","owner":"Diamond Dre","color":Color(0.9,0.68,0.18),"pos":Vector3(15,13,-28)},
    {"name":"NOCTURNE SOVEREIGN","owner":"Countess Vesper","color":Color(0.45,0.2,0.9),"pos":Vector3(72,12,-58)},
    {"name":"SKYLINE MONARCH","owner":"Velvet Knives","color":Color(0.12,0.78,0.95),"pos":Vector3(-70,11,-48)}
]
const SUPERCAR_DATA := [
    {"name":"VANTA R-9","color":Color(0.04,0.05,0.08),"pos":Vector3(-8,0.35,-7)},
    {"name":"NEON VIPER","color":Color(0.05,0.65,0.85),"pos":Vector3(8,0.35,-7)},
    {"name":"SCARLET COMET","color":Color(0.85,0.08,0.16),"pos":Vector3(-8,0.35,7)},
    {"name":"CHROME PHOENIX","color":Color(0.65,0.68,0.75),"pos":Vector3(8,0.35,7)},
    {"name":"MIDNIGHT APEX","color":Color(0.35,0.15,0.7),"pos":Vector3(18,0.35,12)},
    {"name":"TURBO SAINT","color":Color(0.85,0.55,0.08),"pos":Vector3(-18,0.35,12)}
]

var nearby_npc: Dictionary = {}
var player_ref: Node3D
var hover_cars: Array[Node3D] = []
var hover_origins: Array[Vector3] = []
var elapsed := 0.0

func _ready() -> void:
    _spawn_npcs()
    _spawn_hover_cars()
    _spawn_supercars()

func _process(delta: float) -> void:
    elapsed += delta
    for i in range(hover_cars.size()):
        var car := hover_cars[i]
        var origin: Vector3 = hover_origins[i]
        car.position = origin + Vector3(sin(elapsed * 0.55 + float(i)) * 2.0, sin(elapsed * 1.3 + float(i)) * 0.35, cos(elapsed * 0.4 + float(i)) * 1.4)
        car.rotation.y = sin(elapsed * 0.25 + float(i)) * 0.12

func _material(color: Color, glow: bool = false) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    if glow:
        m.emission_enabled = true
        m.emission = color
        m.emission_energy_multiplier = 1.8
    return m

func _mesh_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color, glow: bool = false) -> void:
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.position = pos
    mesh.material_override = _material(color, glow)
    parent.add_child(mesh)

func _spawn_npcs() -> void:
    for data in NPC_DATA:
        var npc := Node3D.new()
        npc.name = String(data.name).replace(" ","_")
        npc.position = data.pos
        npc.set_meta("personality", data.personality)
        npc.set_meta("dialogue", data.line)
        npc.set_meta("role", data.role)
        var coat := MeshInstance3D.new()
        var body := CapsuleMesh.new()
        body.radius = 0.38
        body.height = 1.55
        coat.mesh = body
        coat.position.y = 0.82
        coat.material_override = _material(data.color)
        npc.add_child(coat)
        var head := MeshInstance3D.new()
        var sphere := SphereMesh.new()
        sphere.radius = 0.25
        sphere.height = 0.5
        head.mesh = sphere
        head.position.y = 1.72
        head.material_override = _material(Color(0.72,0.53,0.4))
        npc.add_child(head)
        var name_tag := Label3D.new()
        name_tag.text = data.name + "\n" + data.role
        name_tag.position.y = 2.35
        name_tag.font_size = 22
        name_tag.modulate = data.color
        name_tag.outline_size = 7
        npc.add_child(name_tag)
        var aura := MeshInstance3D.new()
        var ring := TorusMesh.new()
        ring.inner_radius = 0.48
        ring.outer_radius = 0.55
        aura.mesh = ring
        aura.position.y = 0.08
        aura.material_override = _material(data.color, true)
        npc.add_child(aura)
        var area := Area3D.new()
        var collision := CollisionShape3D.new()
        var sphere_shape := SphereShape3D.new()
        sphere_shape.radius = 3.2
        collision.shape = sphere_shape
        area.add_child(collision)
        area.body_entered.connect(_on_npc_entered.bind(data))
        area.body_exited.connect(_on_npc_exited.bind(data))
        npc.add_child(area)
        add_child(npc)

func _on_npc_entered(body: Node3D, data: Dictionary) -> void:
    if body.is_in_group("player"):
        player_ref = body
        nearby_npc = data
        crowd_message.emit(data.name + " • " + data.role + " • " + data.personality + " • PRESS Q / INTERACT")

func _on_npc_exited(body: Node3D, data: Dictionary) -> void:
    if body == player_ref and nearby_npc.get("name","") == data.name:
        nearby_npc = {}
        crowd_message.emit("You step away from the contact.")

func interact() -> void:
    if nearby_npc.is_empty():
        crowd_message.emit("No one close enough to talk. Explore the nightlife and street hubs.")
        return
    crowd_message.emit(nearby_npc.name + ": \"" + nearby_npc.line + "\"")

func _spawn_hover_cars() -> void:
    for data in HOVER_CAR_DATA:
        var car := Node3D.new()
        car.name = data.name
        car.position = data.pos
        _mesh_box(car, Vector3(3.2,0.65,5.4), Vector3.ZERO, data.color)
        _mesh_box(car, Vector3(2.25,0.72,2.4), Vector3(0,0.55,-0.25), Color(0.035,0.055,0.09))
        _mesh_box(car, Vector3(3.35,0.08,0.18), Vector3(0,-0.28,-2.55), Color(0.1,0.85,1.0), true)
        _mesh_box(car, Vector3(3.35,0.08,0.18), Vector3(0,-0.28,2.55), Color(1.0,0.08,0.42), true)
        for side in [-1.0,1.0]:
            var pod := MeshInstance3D.new()
            var cylinder := CylinderMesh.new()
            cylinder.top_radius = 0.38
            cylinder.bottom_radius = 0.48
            cylinder.height = 0.18
            pod.mesh = cylinder
            pod.position = Vector3(side * 1.25,-0.55,0)
            pod.material_override = _material(Color(0.1,0.9,1.0),true)
            car.add_child(pod)
        var tag := Label3D.new()
        tag.text = data.name + "\nOWNER: " + data.owner
        tag.position.y = 1.3
        tag.font_size = 20
        tag.modulate = data.color
        car.add_child(tag)
        add_child(car)
        hover_cars.append(car)
        hover_origins.append(data.pos)

func _spawn_supercars() -> void:
    for data in SUPERCAR_DATA:
        var car := Node3D.new()
        car.name = data.name
        car.position = data.pos
        _mesh_box(car, Vector3(2.2,0.55,4.5), Vector3.ZERO, data.color)
        _mesh_box(car, Vector3(1.65,0.62,1.8), Vector3(0,0.5,-0.2), Color(0.025,0.04,0.07))
        _mesh_box(car, Vector3(2.25,0.08,0.15), Vector3(0,-0.22,-2.18), Color(1.0,0.08,0.12),true)
        _mesh_box(car, Vector3(2.25,0.08,0.15), Vector3(0,-0.22,2.18), Color(0.1,0.8,1.0),true)
        for side in [-1.0,1.0]:
            for z in [-1.45,1.45]:
                var wheel := MeshInstance3D.new()
                var cylinder := CylinderMesh.new()
                cylinder.top_radius = 0.38
                cylinder.bottom_radius = 0.38
                cylinder.height = 0.22
                wheel.mesh = cylinder
                wheel.rotation_degrees.z = 90
                wheel.position = Vector3(side * 1.12,-0.18,z)
                wheel.material_override = _material(Color(0.01,0.01,0.02))
                car.add_child(wheel)
        var label := Label3D.new()
        label.text = data.name
        label.position.y = 1.0
        label.font_size = 18
        label.modulate = Color(0.45,0.9,1.0)
        car.add_child(label)
        add_child(car)
