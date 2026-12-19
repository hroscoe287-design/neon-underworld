extends Node3D
## Police response, wanted publicity, public amenities and old-world frontier regions.
signal ecosystem_message(message: String)

var heat_level := 0
var wanted_billboards: Array[Label3D] = []
var nearby_officer := false
var partner_recruited := false
var wanted_timer := 0.0
var billboard_blink := 0.0

func _ready() -> void:
    _build_police_hub()
    _build_public_spaces()
    _build_old_world_regions()
    _build_city_billboards()

func _process(delta: float) -> void:
    billboard_blink += delta
    for label in wanted_billboards:
        label.visible = heat_level >= 3 and (int(billboard_blink * 2.0) % 2 == 0)
        if heat_level >= 3:
            label.text = "CITY ALERT • WANTED: UNKNOWN SUSPECT\nBOUNTY LEVEL " + str(heat_level)
    if heat_level > 0:
        wanted_timer += delta
        if wanted_timer >= 35.0:
            wanted_timer = 0.0
            heat_level = maxi(0, heat_level - 1)
            ecosystem_message.emit("Heat cools down. Current wanted level: " + str(heat_level))

func add_heat(amount: int = 1) -> void:
    heat_level = clampi(heat_level + amount, 0, 5)
    wanted_timer = 0.0
    ecosystem_message.emit("POLICE ALERT • HEAT " + str(heat_level) + "/5")
    if heat_level >= 3:
        ecosystem_message.emit("YOUR FACE IS ON CITY SCREENS. Police patrols are escalating.")

func clear_heat() -> void:
    heat_level = 0
    wanted_timer = 0.0
    ecosystem_message.emit("WANTED STATUS CLEARED.")

func interact() -> bool:
    if not nearby_officer:
        return false
    if not partner_recruited:
        partner_recruited = true
        ecosystem_message.emit("OFFICER SERA-7: Partner link established. Your android police assistant can advise on patrol alerts and safe routes.")
    else:
        ecosystem_message.emit("OFFICER SERA-7: Partner status green. Keep your choices clean—or don't. I'm logging everything.")
    return true

func _mat(color: Color, glow: bool = false) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    if glow:
        m.emission_enabled = true
        m.emission = color
        m.emission_energy_multiplier = 2.0
    return m

func _block(parent: Node3D, size: Vector3, pos: Vector3, color: Color, glow: bool = false) -> MeshInstance3D:
    var mesh := MeshInstance3D.new()
    var shape := BoxMesh.new()
    shape.size = size
    mesh.mesh = shape
    mesh.position = pos
    mesh.material_override = _mat(color, glow)
    parent.add_child(mesh)
    return mesh

func _label(parent: Node3D, text_value: String, pos: Vector3, color: Color, font_size: int = 22) -> void:
    var label := Label3D.new()
    label.text = text_value
    label.position = pos
    label.modulate = color
    label.font_size = font_size
    label.outline_size = 7
    parent.add_child(label)

func _build_police_hub() -> void:
    var station := Node3D.new()
    station.position = Vector3(42,0,22)
    _block(station,Vector3(13,5,9),Vector3(0,2.5,0),Color(0.045,0.075,0.12))
    _block(station,Vector3(13.2,0.18,9.2),Vector3(0,5.1,0),Color(0.08,0.8,1.0),true)
    _label(station,"METRO SYNTHETIC POLICE • PRECINCT 09",Vector3(0,6.2,0),Color(0.2,0.9,1.0),24)
    add_child(station)
    _spawn_android_officer("OFFICER SERA-7",Vector3(37,0,16),true)
    _spawn_android_officer("OFFICER KAI-3",Vector3(46,0,17),false)
    _spawn_robot_dog(Vector3(40,0,27),"K9-NEON")
    _spawn_robot_dog(Vector3(49,0,25),"K9-ONYX")

func _spawn_android_officer(officer_name: String, pos: Vector3, partner: bool) -> void:
    var officer := Node3D.new()
    officer.position = pos
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.38
    capsule.height = 1.7
    body.mesh = capsule
    body.position.y = 0.9
    body.material_override = _mat(Color(0.18,0.24,0.32))
    officer.add_child(body)
    _block(officer,Vector3(0.62,0.24,0.42),Vector3(0,1.25,-0.03),Color(0.08,0.7,1.0),true)
    var visor := MeshInstance3D.new()
    var visor_mesh := BoxMesh.new()
    visor_mesh.size = Vector3(0.52,0.15,0.12)
    visor.mesh = visor_mesh
    visor.position = Vector3(0,1.65,-0.32)
    visor.material_override = _mat(Color(0.1,0.9,1.0),true)
    officer.add_child(visor)
    _label(officer,officer_name,Vector3(0,2.25,0),Color(0.35,0.9,1.0),19)
    if partner:
        var area := Area3D.new()
        var collision := CollisionShape3D.new()
        var sphere := SphereShape3D.new()
        sphere.radius = 3.5
        collision.shape = sphere
        area.add_child(collision)
        area.body_entered.connect(func(body: Node3D):
            if body.is_in_group("player"):
                nearby_officer = true
                ecosystem_message.emit("OFFICER SERA-7 • ANDROID ASSISTANT • PRESS Q TO REQUEST PARTNER LINK"))
        area.body_exited.connect(func(body: Node3D):
            if body.is_in_group("player"):
                nearby_officer = false)
        officer.add_child(area)
    add_child(officer)

func _spawn_robot_dog(pos: Vector3, dog_name: String) -> void:
    var dog := Node3D.new()
    dog.position = pos
    _block(dog,Vector3(1.35,0.48,0.72),Vector3(0,0.62,0),Color(0.12,0.18,0.25))
    _block(dog,Vector3(0.42,0.42,0.45),Vector3(0,0.92,-0.48),Color(0.16,0.24,0.32))
    _block(dog,Vector3(0.32,0.12,0.08),Vector3(0,0.98,-0.72),Color(1.0,0.1,0.15),true)
    for x in [-0.48,0.48]:
        for z in [-0.23,0.23]:
            var leg := MeshInstance3D.new()
            var box := BoxMesh.new()
            box.size = Vector3(0.16,0.65,0.16)
            leg.mesh = box
            leg.position = Vector3(x,0.27,z)
            leg.material_override = _mat(Color(0.08,0.12,0.18))
            dog.add_child(leg)
    _label(dog,dog_name,Vector3(0,1.55,0),Color(0.3,0.85,1.0),17)
    add_child(dog)

func _build_city_billboards() -> void:
    var screens := [Vector3(-48,17,-50),Vector3(52,22,48),Vector3(0,28,-72),Vector3(82,19,0)]
    for i in range(screens.size()):
        var screen := Node3D.new()
        screen.position = screens[i]
        _block(screen,Vector3(12,7,0.5),Vector3.ZERO,Color(0.02,0.04,0.08))
        _block(screen,Vector3(11.5,6.5,0.08),Vector3(0,0.05,-0.3),Color(0.03,0.25,0.38),true)
        _label(screen,"NEON CITY NETWORK\nNEWS • WEATHER • CULTURE",Vector3(0,0.2,-0.42),Color(0.2,0.9,1.0),20)
        var wanted := Label3D.new()
        wanted.text = "CITY ALERT • WANTED"
        wanted.position = Vector3(0,0.2,-0.55)
        wanted.font_size = 24
        wanted.modulate = Color(1.0,0.12,0.18)
        wanted.outline_size = 9
        wanted.visible = false
        screen.add_child(wanted)
        wanted_billboards.append(wanted)
        add_child(screen)

func _build_public_spaces() -> void:
    var parks := [
        {"name":"MEMORY GARDENS","pos":Vector3(-42,0,36),"color":Color(0.1,0.65,0.3)},
        {"name":"SKYROOT COMMONS","pos":Vector3(48,0,-34),"color":Color(0.18,0.8,0.45)},
        {"name":"OLD TOWN GREEN","pos":Vector3(-35,0,-28),"color":Color(0.28,0.55,0.25)}
    ]
    for park in parks:
        var park_node := Node3D.new()
        park_node.position = park.pos
        _block(park_node,Vector3(24,0.12,18),Vector3(0,0.08,0),park.color)
        for i in range(7):
            var tree := MeshInstance3D.new()
            var trunk := CylinderMesh.new()
            trunk.top_radius = 0.18
            trunk.bottom_radius = 0.25
            trunk.height = 2.3
            tree.mesh = trunk
            tree.position = Vector3(float(i%4)*5.5-8,1.2,float(i/4)*6.0-3)
            tree.material_override = _mat(Color(0.28,0.16,0.09))
            park_node.add_child(tree)
            var crown := MeshInstance3D.new()
            var sphere := SphereMesh.new()
            sphere.radius = 1.2
            sphere.height = 2.4
            crown.mesh = sphere
            crown.position = tree.position + Vector3(0,1.6,0)
            crown.material_override = _mat(Color(0.08,0.42,0.22))
            park_node.add_child(crown)
        _label(park_node,park.name,Vector3(0,3,0),Color(0.65,1.0,0.7),22)
        add_child(park_node)
    var restaurants := [
        ["MAMA LUZ'S","Old-world comfort food",Vector3(-24,0,18),Color(1.0,0.55,0.18)],
        ["SYNTH NOODLE","Android-run noodle bar",Vector3(26,0,-18),Color(0.1,0.85,1.0)],
        ["THE COPPER SKILLET","Frontier-style diner",Vector3(-55,0,-12),Color(0.9,0.28,0.12)],
        ["MOONCAKE 88","Night market tea house",Vector3(55,0,12),Color(0.95,0.25,0.65)],
        ["GREENHOUSE TABLE","Jungle-to-city fusion kitchen",Vector3(0,0,60),Color(0.2,0.8,0.4)]
    ]
    for item in restaurants:
        var shop := Node3D.new()
        shop.position = item[2]
        _block(shop,Vector3(8,3.5,6),Vector3(0,1.75,0),Color(0.08,0.09,0.14))
        _block(shop,Vector3(8.2,0.16,6.2),Vector3(0,3.55,0),item[3],true)
        _label(shop,item[0]+"\n"+item[1],Vector3(0,4.5,0),item[3],20)
        add_child(shop)

func _build_old_world_regions() -> void:
    var caravan := Node3D.new()
    caravan.position = Vector3(-175,0,10)
    _block(caravan,Vector3(20,0.12,16),Vector3(0,0.08,0),Color(0.28,0.22,0.16))
    for i in range(4):
        var tent := MeshInstance3D.new()
        var prism := PrismMesh.new()
        prism.size = Vector3(4.5,3.2,4.0)
        tent.mesh = prism
        tent.position = Vector3(float(i)*5.0-7.5,1.6,0)
        tent.material_override = _mat([Color(0.48,0.12,0.24),Color(0.14,0.28,0.38),Color(0.55,0.38,0.16),Color(0.25,0.34,0.22)][i])
        caravan.add_child(tent)
    _label(caravan,"THE WANDERLIGHT CARAVAN\nORACLES • STORYKEEPERS • TRADERS",Vector3(0,5,0),Color(1.0,0.75,0.35),22)
    _label(caravan,"Madame Solenne • fortune reader",Vector3(0,3.8,6),Color(1.0,0.8,0.55),16)
    add_child(caravan)

    var frontier := Node3D.new()
    frontier.position = Vector3(175,0,15)
    _block(frontier,Vector3(28,0.12,20),Vector3(0,0.08,0),Color(0.43,0.3,0.18))
    _block(frontier,Vector3(10,3.8,6),Vector3(0,1.9,0),Color(0.3,0.16,0.1))
    _label(frontier,"DUSTWIND FRONTIER\nCOWBOY TOWN • STEAMWORKS",Vector3(0,5,0),Color(1.0,0.68,0.28),23)
    _label(frontier,"Marshal Boone • frontier guide",Vector3(0,3.7,5),Color(1.0,0.78,0.48),16)
    add_child(frontier)

    var jungle := Node3D.new()
    jungle.position = Vector3(0,0,178)
    _block(jungle,Vector3(62,0.12,48),Vector3(0,0.08,0),Color(0.035,0.2,0.1))
    for i in range(22):
        var tree := MeshInstance3D.new()
        var trunk := CylinderMesh.new()
        trunk.top_radius = 0.28
        trunk.bottom_radius = 0.42
        trunk.height = 7.0 + float(i%4)
        tree.mesh = trunk
        tree.position = Vector3(float((i*13)%55)-27,3.5,float((i*17)%42)-21)
        tree.material_override = _mat(Color(0.22,0.14,0.08))
        jungle.add_child(tree)
        var canopy := MeshInstance3D.new()
        var crown := SphereMesh.new()
        crown.radius = 3.0
        crown.height = 5.0
        canopy.mesh = crown
        canopy.position = tree.position + Vector3(0,4.8,0)
        canopy.material_override = _mat(Color(0.04,0.34,0.12))
        jungle.add_child(canopy)
    _label(jungle,"THE GREENVEIL WILDS\nANCIENT FOREST • LIVING CULTURE",Vector3(0,12,0),Color(0.3,1.0,0.48),24)
    _label(jungle,"Greenveil Council • sovereign community",Vector3(0,4,20),Color(0.75,1.0,0.65),17)
    _label(jungle,"Dr. Voss's hidden bio-lab • restricted",Vector3(18,4,-12),Color(0.6,0.85,1.0),17)
    add_child(jungle)

    var occult := Node3D.new()
    occult.position = Vector3(-178,0,-85)
    _block(occult,Vector3(20,0.12,18),Vector3(0,0.08,0),Color(0.12,0.08,0.2))
    _label(occult,"THORN & THISTLE\nWITCHES • WARLOCKS • ARCANE LIBRARY",Vector3(0,5,0),Color(0.7,0.4,1.0),22)
    _label(occult,"The Ashen Circle keeps the old rites.",Vector3(0,3.5,6),Color(0.85,0.7,1.0),16)
    add_child(occult)
