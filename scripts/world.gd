extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const TRAINING_SCRIPT = preload("res://scripts/training_station.gd")
const OPEN_WORLD_SCRIPT = preload("res://scripts/open_world_system.gd")
const CITY_LIFE_SCRIPT = preload("res://scripts/city_life.gd")
const ECOSYSTEM_SCRIPT = preload("res://scripts/world_ecosystem.gd")
const COMMERCE_SCRIPT = preload("res://scripts/commerce_system.gd")
const POPULATION_SCRIPT = preload("res://scripts/population_system.gd")
const VEHICLE_SCRIPT = preload("res://scripts/vehicle_system.gd")

var hud_layer: CanvasLayer
var status_label: Label
var wheel_panel: Panel
var player_ref: CharacterBody3D
var open_world_ref: Node3D
var city_life_ref: Node3D
var ecosystem_ref: Node3D
var commerce_ref: Node3D
var shop_panel: Panel
var population_ref: Node3D
var vehicle_ref: Node3D
var vehicle_controls: Panel
var flight_up_button: Button
var flight_down_button: Button

func _ready() -> void:
    _setup_environment()
    _build_city()
    _build_open_world_layer()
    _build_training_district()
    _spawn_player()
    _build_city_life()
    _build_ecosystem()
    _build_commerce()
    _build_population()
    _build_vehicles()
    _build_hud()

func _unhandled_input(event: InputEvent) -> void:
    if event.is_action_pressed("ui_focus_next") or (event is InputEventKey and event.pressed and event.keycode == KEY_Q):
        if vehicle_ref and vehicle_ref.interact():
            return
        if open_world_ref:
            if city_life_ref and city_life_ref.interact():
                return
            if ecosystem_ref and ecosystem_ref.interact():
                return
            if commerce_ref and commerce_ref.interact():
                return
            if population_ref and population_ref.interact():
                return
            if open_world_ref:
                open_world_ref.interact()

func _setup_environment() -> void:
    var world_env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.sky.sky_material = ProceduralSkyMaterial.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.16, 0.19, 0.34)
    environment.ambient_light_energy = 0.65
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    world_env.environment = environment
    add_child(world_env)
    var moon := DirectionalLight3D.new()
    moon.rotation_degrees = Vector3(-48, -25, 0)
    moon.light_energy = 0.35
    add_child(moon)

func _mat(color: Color, glow: bool = false) -> StandardMaterial3D:
    var m := StandardMaterial3D.new()
    m.albedo_color = color
    if glow:
        m.emission_enabled = true
        m.emission = color
        m.emission_energy_multiplier = 2.0
    return m

func _box(parent: Node3D, pos: Vector3, size: Vector3, material: Material) -> void:
    var body := StaticBody3D.new()
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    mesh.material_override = material
    body.add_child(mesh)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = size
    collision.shape = shape
    body.add_child(collision)
    parent.add_child(body)

func _build_city() -> void:
    _box(self, Vector3(0, -0.35, 0), Vector3(520, 0.6, 520), _mat(Color(0.035, 0.045, 0.07)))
    var building_colors := [Color(0.055,0.07,0.13), Color(0.09,0.055,0.14), Color(0.045,0.09,0.12)]
    for x in range(-3, 4):
        for z in range(-3, 4):
            if x == 0 and z == 0:
                continue
            var height := 8.0 + float(abs(x * 7 + z * 11) % 5) * 2.8
            var width := 7.0
            var pos := Vector3(float(x) * 14.0, height * 0.5, float(z) * 14.0)
            var building := StaticBody3D.new()
            building.position = pos
            var mesh := MeshInstance3D.new()
            var box := BoxMesh.new()
            box.size = Vector3(width, height, width)
            mesh.mesh = box
            mesh.material_override = _mat(building_colors[abs(x + z) % building_colors.size()])
            building.add_child(mesh)
            var col := CollisionShape3D.new()
            var shape := BoxShape3D.new()
            shape.size = box.size
            col.shape = shape
            building.add_child(col)
            add_child(building)
            var strip := MeshInstance3D.new()
            var strip_mesh := BoxMesh.new()
            strip_mesh.size = Vector3(width + 0.12, 0.12, width + 0.12)
            strip.mesh = strip_mesh
            strip.position = Vector3(0, height * 0.5 + 0.08, 0)
            strip.material_override = _mat(Color(0.0, 0.75, 1.0) if (x + z) % 2 == 0 else Color(1.0, 0.08, 0.55), true)
            building.add_child(strip)
    _box(self, Vector3(0, 0.15, -10), Vector3(10, 0.3, 7), _mat(Color(0.07,0.08,0.13)))
    var sign := Label3D.new()
    sign.text = "AFTERGLOW  //  NIGHT DISTRICT"
    sign.font_size = 48
    sign.position = Vector3(0, 4.2, -5.0)
    sign.modulate = Color(0.1, 0.9, 1.0)
    sign.outline_size = 8
    add_child(sign)

func _build_open_world_layer() -> void:
    open_world_ref = Node3D.new()
    open_world_ref.name = "OpenWorldDistrictsAndActivities"
    open_world_ref.set_script(OPEN_WORLD_SCRIPT)
    open_world_ref.world_message.connect(_show_status)
    add_child(open_world_ref)

func _build_city_life() -> void:
    city_life_ref = Node3D.new()
    city_life_ref.name = "LivingCityNPCsAndVehicles"
    city_life_ref.set_script(CITY_LIFE_SCRIPT)
    city_life_ref.crowd_message.connect(_show_status)
    add_child(city_life_ref)

func _build_vehicles() -> void:
    vehicle_ref = Node3D.new()
    vehicle_ref.name = "DrivableCarsAndStarfoxFlightDeck"
    vehicle_ref.set_script(VEHICLE_SCRIPT)
    vehicle_ref.vehicle_message.connect(_show_status)
    vehicle_ref.vehicle_mode_changed.connect(_on_vehicle_mode_changed)
    add_child(vehicle_ref)

func _build_population() -> void:
    population_ref = Node3D.new()
    population_ref.name = "StreamingCityPopulationAndShadowMarket"
    population_ref.set_script(POPULATION_SCRIPT)
    population_ref.population_message.connect(_show_status)
    add_child(population_ref)

func _build_commerce() -> void:
    commerce_ref = Node3D.new()
    commerce_ref.name = "ClothingAndTechStores"
    commerce_ref.set_script(COMMERCE_SCRIPT)
    commerce_ref.shop_message.connect(_show_status)
    commerce_ref.item_purchased.connect(func(item_name: String): _show_status("UNLOCKED: " + item_name))
    commerce_ref.shop_opened.connect(_show_shop_panel)
    add_child(commerce_ref)

func _build_ecosystem() -> void:
    ecosystem_ref = Node3D.new()
    ecosystem_ref.name = "PolicePublicLifeAndOldWorldRegions"
    ecosystem_ref.set_script(ECOSYSTEM_SCRIPT)
    ecosystem_ref.ecosystem_message.connect(_show_status)
    add_child(ecosystem_ref)

func _build_training_district() -> void:
    var stations := [
        ["IRON CORNER BOXING", "Boxing", Vector3(-13, 0.1, 5), Color(1.0, 0.25, 0.12)],
        ["DRAGON GATE KUNG FU", "Dragon Fist Kung Fu", Vector3(13, 0.1, 5), Color(1.0, 0.55, 0.08)],
        ["HIMALAYAN STILLNESS HALL", "Vajra Mountain Art", Vector3(-13, 0.1, -10), Color(0.55, 0.75, 1.0)],
        ["PHOTON DOJO", "Neon Saber Form", Vector3(13, 0.1, -10), Color(0.2, 0.9, 1.0)],
        ["CAPOEIRA ROOFTOP", "Capoeira", Vector3(-13, 0.1, -25), Color(0.2, 1.0, 0.55)],
        ["EIGHT LIMBS GYM", "Muay Thai", Vector3(13, 0.1, -25), Color(1.0, 0.2, 0.55)]
    ]
    for item in stations:
        var station := Area3D.new()
        station.set_script(TRAINING_SCRIPT)
        station.position = item[2]
        station.set("display_name", item[0])
        station.set("style_name", item[1])
        var shape_node := CollisionShape3D.new()
        var sphere := SphereShape3D.new()
        sphere.radius = 4.0
        shape_node.shape = sphere
        station.add_child(shape_node)
        var ring := MeshInstance3D.new()
        var torus := TorusMesh.new()
        torus.inner_radius = 2.2
        torus.outer_radius = 2.45
        ring.mesh = torus
        ring.position.y = 0.08
        ring.material_override = _mat(item[3], true)
        station.add_child(ring)
        var label := Label3D.new()
        label.text = item[0] + "\n[ E ] TRAIN"
        label.position.y = 2.0
        label.font_size = 28
        label.modulate = item[3]
        label.outline_size = 8
        station.add_child(label)
        add_child(station)

func _spawn_player() -> void:
    player_ref = CharacterBody3D.new()
    player_ref.set_script(PLAYER_SCRIPT)
    player_ref.position = Vector3(0, 1.2, 5)
    player_ref.combat_message.connect(_show_status)
    add_child(player_ref)

func _build_hud() -> void:
    hud_layer = CanvasLayer.new()
    add_child(hud_layer)
    var title := Label.new()
    title.text = "NEON UNDERWORLD  •  NIGHT DISTRICT"
    title.position = Vector2(24, 18)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.15, 0.9, 1.0))
    hud_layer.add_child(title)
    status_label = Label.new()
    status_label.text = "OPEN WORLD • F: ATTACK  G: BLOCK  E: TRAIN  Q: INTERACT"
    status_label.position = Vector2(24, 52)
    status_label.add_theme_color_override("font_color", Color(0.85, 0.9, 1.0))
    hud_layer.add_child(status_label)

    var attack := _make_button("ATTACK", Vector2(1080, 510), Vector2(150, 68))
    attack.pressed.connect(func(): player_ref.begin_attack())
    var block := _make_button("BLOCK", Vector2(1080, 585), Vector2(150, 68))
    block.button_down.connect(func(): player_ref.set_block(true))
    block.button_up.connect(func(): player_ref.set_block(false))
    var train := _make_button("TRAIN  [E]", Vector2(900, 585), Vector2(150, 68))
    train.pressed.connect(func(): player_ref.learn_nearby_style())
    var inventory := _make_button("ITEM WHEEL", Vector2(900, 510), Vector2(150, 68))
    inventory.pressed.connect(_toggle_inventory_wheel)
    var interact := _make_button("INTERACT", Vector2(720, 510), Vector2(150, 68))
    interact.pressed.connect(func():
        if vehicle_ref.interact():
            return
        if city_life_ref.interact():
            return
        if ecosystem_ref.interact():
            return
        if commerce_ref.interact():
            return
        if population_ref.interact():
            return
        open_world_ref.interact())
    _build_inventory_wheel()
    vehicle_controls = Panel.new()
    vehicle_controls.position = Vector2(430, 500)
    vehicle_controls.size = Vector2(400, 190)
    vehicle_controls.visible = false
    hud_layer.add_child(vehicle_controls)
    _build_vehicle_touch_controls()
    shop_panel = Panel.new()
    shop_panel.position = Vector2(280, 90)
    shop_panel.size = Vector2(720, 500)
    shop_panel.visible = false
    hud_layer.add_child(shop_panel)

    var pad := HBoxContainer.new()
    pad.position = Vector2(28, 590)
    pad.add_theme_constant_override("separation", 8)
    hud_layer.add_child(pad)
    _add_move_button(pad, "◀", Vector2(-1, 0))
    _add_move_button(pad, "▲", Vector2(0, -1))
    _add_move_button(pad, "▼", Vector2(0, 1))
    _add_move_button(pad, "▶", Vector2(1, 0))
    var jump := _make_button("JUMP", Vector2(700, 585), Vector2(110, 68))
    jump.button_down.connect(func(): Input.action_press("ui_accept"))
    jump.button_up.connect(func(): Input.action_release("ui_accept"))

func _make_button(caption: String, pos: Vector2, size: Vector2) -> Button:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.custom_minimum_size = size
    button.add_theme_font_size_override("font_size", 16)
    hud_layer.add_child(button)
    return button

func _add_move_button(parent: Control, caption: String, direction: Vector2) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(66, 66)
    parent.add_child(button)
    button.button_down.connect(func(): player_ref.set_move_input(direction))
    button.button_up.connect(func(): player_ref.set_move_input(Vector2.ZERO))

func _build_inventory_wheel() -> void:
    wheel_panel = Panel.new()
    wheel_panel.position = Vector2(390, 105)
    wheel_panel.size = Vector2(500, 500)
    wheel_panel.visible = false
    hud_layer.add_child(wheel_panel)
    var heading := Label.new()
    heading.text = "INVENTORY  •  SELECT A LOADOUT"
    heading.position = Vector2(120, 18)
    heading.add_theme_color_override("font_color", Color(0.1, 0.9, 1.0))
    wheel_panel.add_child(heading)
    var choices := [
        ["FISTS", "Unarmed"],
        ["TRAINING GLOVES", "Boxing Gloves"],
        ["PHOTON SABER", "Practice Saber"],
        ["FIRST AID", "Med Kit"],
        ["SMOKE BOMB", "Smoke Capsule"],
        ["CLOSE", "Close"]
    ]
    var positions := [Vector2(185, 70), Vector2(300, 145), Vector2(300, 280), Vector2(185, 355), Vector2(45, 280), Vector2(45, 145)]
    for i in range(choices.size()):
        var button := Button.new()
        button.text = choices[i][0]
        button.position = positions[i]
        button.custom_minimum_size = Vector2(145, 58)
        wheel_panel.add_child(button)
        var item_name: String = choices[i][1]
        button.pressed.connect(func(): _select_inventory_item(item_name))


func _show_shop_panel(shop_name: String, items: Array, balance: int) -> void:
    for child in shop_panel.get_children():
        child.queue_free()
    shop_panel.visible = true
    var heading := Label.new()
    heading.text = shop_name + "  •  CREDITS: " + str(balance)
    heading.position = Vector2(24, 18)
    heading.add_theme_font_size_override("font_size", 22)
    shop_panel.add_child(heading)
    var close := Button.new()
    close.text = "CLOSE"
    close.position = Vector2(600, 12)
    close.pressed.connect(func(): shop_panel.visible = false)
    shop_panel.add_child(close)
    for i in range(items.size()):
        var item: Dictionary = items[i]
        var buy := Button.new()
        buy.text = item.name + "  •  " + str(item.price) + " CR"
        buy.position = Vector2(32 + (i % 2) * 340, 80 + int(i / 2) * 105)
        buy.custom_minimum_size = Vector2(310, 72)
        var item_name: String = item.name
        buy.pressed.connect(func(): commerce_ref.purchase_item(item_name))
        shop_panel.add_child(buy)

func _toggle_inventory_wheel() -> void:
    wheel_panel.visible = not wheel_panel.visible

func _select_inventory_item(item_name: String) -> void:
    if item_name == "Close":
        wheel_panel.visible = false
        return
    _show_status("SELECTED: " + item_name)
    wheel_panel.visible = false

func _show_status(message: String) -> void:
    if status_label:
        status_label.text = message

func _build_vehicle_touch_controls() -> void:
    var title := Label.new()
    title.text = "VEHICLE CONTROLS"
    title.position = Vector2(125, 8)
    vehicle_controls.add_child(title)
    var forward := _vehicle_button("THROTTLE", Vector2(135, 38), Vector2(125, 48))
    forward.button_down.connect(func(): vehicle_ref.set_touch_throttle(1.0))
    forward.button_up.connect(func(): vehicle_ref.set_touch_throttle(0.0))
    var reverse := _vehicle_button("BRAKE / REVERSE", Vector2(135, 92), Vector2(125, 48))
    reverse.button_down.connect(func(): vehicle_ref.set_touch_throttle(-1.0))
    reverse.button_up.connect(func(): vehicle_ref.set_touch_throttle(0.0))
    var left := _vehicle_button("◀", Vector2(15, 65), Vector2(90, 58))
    left.button_down.connect(func(): vehicle_ref.set_touch_steering(-1.0))
    left.button_up.connect(func(): vehicle_ref.set_touch_steering(0.0))
    var right := _vehicle_button("▶", Vector2(290, 65), Vector2(90, 58))
    right.button_down.connect(func(): vehicle_ref.set_touch_steering(1.0))
    right.button_up.connect(func(): vehicle_ref.set_touch_steering(0.0))
    flight_up_button = _vehicle_button("ASCEND", Vector2(15, 10), Vector2(90, 48))
    flight_up_button.button_down.connect(func(): vehicle_ref.set_touch_lift(1.0))
    flight_up_button.button_up.connect(func(): vehicle_ref.set_touch_lift(0.0))
    flight_down_button = _vehicle_button("DESCEND", Vector2(290, 10), Vector2(90, 48))
    flight_down_button.button_down.connect(func(): vehicle_ref.set_touch_lift(-1.0))
    flight_down_button.button_up.connect(func(): vehicle_ref.set_touch_lift(0.0))
    flight_up_button.visible = false
    flight_down_button.visible = false

func _vehicle_button(caption: String, pos: Vector2, size: Vector2) -> Button:
    var button := Button.new()
    button.text = caption
    button.position = pos
    button.custom_minimum_size = size
    vehicle_controls.add_child(button)
    return button

func _on_vehicle_mode_changed(active: bool, is_flight: bool) -> void:
    if vehicle_controls:
        vehicle_controls.visible = active
    if flight_up_button:
        flight_up_button.visible = active and is_flight
    if flight_down_button:
        flight_down_button.visible = active and is_flight
