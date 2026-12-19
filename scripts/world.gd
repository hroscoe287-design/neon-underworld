extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")

func _ready() -> void:
    _setup_environment()
    _build_city()
    _spawn_player()
    _build_hud()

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
    _box(self, Vector3(0, -0.35, 0), Vector3(100, 0.6, 100), _mat(Color(0.035, 0.045, 0.07)))
    var building_colors := [Color(0.055,0.07,0.13), Color(0.09,0.055,0.14), Color(0.045,0.09,0.12)]
    for x in range(-3, 4):
        for z in range(-3, 4):
            if x == 0 and z == 0:
                continue
            var height := 8.0 + float((abs(x * 7 + z * 11) % 5)) * 2.8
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
            # Neon roofline strips give each block a readable silhouette.
            var strip := MeshInstance3D.new()
            var strip_mesh := BoxMesh.new()
            strip_mesh.size = Vector3(width + 0.12, 0.12, width + 0.12)
            strip.mesh = strip_mesh
            strip.position = Vector3(0, height * 0.5 + 0.08, 0)
            strip.material_override = _mat(Color(0.0, 0.75, 1.0) if (x + z) % 2 == 0 else Color(1.0, 0.08, 0.55), true)
            building.add_child(strip)
    # Central plaza and a glowing club sign.
    _box(self, Vector3(0, 0.15, -10), Vector3(10, 0.3, 7), _mat(Color(0.07,0.08,0.13)))
    var sign := Label3D.new()
    sign.text = "AFTERGLOW  //  NIGHT DISTRICT"
    sign.font_size = 48
    sign.position = Vector3(0, 4.2, -5.0)
    sign.modulate = Color(0.1, 0.9, 1.0)
    sign.outline_size = 8
    add_child(sign)

func _spawn_player() -> void:
    var player := CharacterBody3D.new()
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 1.2, 5)
    add_child(player)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var title := Label.new()
    title.text = "NEON UNDERWORLD  •  NIGHT DISTRICT"
    title.position = Vector2(24, 18)
    title.add_theme_font_size_override("font_size", 22)
    title.add_theme_color_override("font_color", Color(0.15, 0.9, 1.0))
    layer.add_child(title)
    var hint := Label.new()
    hint.text = "WASD / ARROWS TO MOVE  •  SPACE TO JUMP  •  SHIFT TO RUN"
    hint.position = Vector2(24, 52)
    hint.add_theme_color_override("font_color", Color(0.75, 0.82, 0.95))
    layer.add_child(hint)
    var player := get_tree().get_first_node_in_group("player")
    if player == null:
        return
    var pad := HBoxContainer.new()
    pad.position = Vector2(28, 590)
    pad.add_theme_constant_override("separation", 8)
    layer.add_child(pad)
    _add_move_button(pad, "◀", Vector2(-1, 0), player)
    _add_move_button(pad, "▲", Vector2(0, -1), player)
    _add_move_button(pad, "▼", Vector2(0, 1), player)
    _add_move_button(pad, "▶", Vector2(1, 0), player)
    var jump := Button.new()
    jump.text = "JUMP"
    jump.custom_minimum_size = Vector2(100, 70)
    jump.position = Vector2(1110, 590)
    layer.add_child(jump)
    jump.button_down.connect(func(): Input.action_press("ui_accept"))
    jump.button_up.connect(func(): Input.action_release("ui_accept"))

func _add_move_button(parent: Control, caption: String, direction: Vector2, player: Node) -> void:
    var button := Button.new()
    button.text = caption
    button.custom_minimum_size = Vector2(66, 66)
    parent.add_child(button)
    button.button_down.connect(func(): player.set_move_input(direction))
    button.button_up.connect(func(): player.set_move_input(Vector2.ZERO))
