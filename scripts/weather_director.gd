extends Node

## Lightweight city weather director. Weather is local to the streamed city,
## uses one GPU rain emitter, and scales particle counts for mobile devices.
signal weather_changed(message: String)

const WEATHER_STATES: Array[Dictionary] = [
    {"id": "CLEAR", "label": "CLEAR SKIES", "fog": 0.006, "light": Color(1.0, 1.0, 1.0), "rain": false, "storm": false},
    {"id": "RAIN", "label": "NEON RAIN", "fog": 0.009, "light": Color(0.72, 0.82, 1.0), "rain": true, "storm": false},
    {"id": "STORM", "label": "ELECTRIC STORM", "fog": 0.014, "light": Color(0.48, 0.58, 0.86), "rain": true, "storm": true},
    {"id": "HAZE", "label": "INDUSTRIAL HAZE", "fog": 0.018, "light": Color(1.0, 0.72, 0.48), "rain": false, "storm": false}
]
const WEATHER_INTERVAL := 165.0

var world_root: Node3D
var environment: Environment
var key_light: DirectionalLight3D
var player: Node3D
var rain_particles: GPUParticles3D
var lightning_light: OmniLight3D
var weather_index: int = 0
var cycle_clock: float = 0.0
var lightning_clock: float = 0.0
var flash_timer: float = 0.0
var citizen_sync_clock: float = 0.0
var rng := RandomNumberGenerator.new()

func initialize(root: Node3D, city_environment: Environment, sun: DirectionalLight3D, player_node: Node3D) -> void:
    world_root = root
    environment = city_environment
    key_light = sun
    player = player_node
    rng.randomize()
    _build_weather_effects()
    _apply_weather(0)

func _build_weather_effects() -> void:
    rain_particles = GPUParticles3D.new()
    rain_particles.name = "CityRain"
    rain_particles.amount = 420 if OS.has_feature("mobile") else 1100
    rain_particles.lifetime = 1.55
    rain_particles.explosiveness = 0.0
    rain_particles.emitting = false
    var process := ParticleProcessMaterial.new()
    process.direction = Vector3(0.0, -1.0, 0.0)
    process.spread = 2.0
    process.gravity = Vector3(0.0, -20.0, 0.0)
    process.initial_velocity_min = 18.0
    process.initial_velocity_max = 25.0
    process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
    process.emission_box_extents = Vector3(100.0, 12.0, 100.0)
    rain_particles.process_material = process
    var streak := QuadMesh.new()
    streak.size = Vector2(0.035, 0.9)
    var rain_material := StandardMaterial3D.new()
    rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
    rain_material.albedo_color = Color(0.48, 0.72, 1.0, 0.34)
    rain_material.emission_enabled = true
    rain_material.emission = Color(0.12, 0.3, 0.65)
    rain_material.emission_energy_multiplier = 0.45
    streak.material = rain_material
    rain_particles.draw_pass_1 = streak
    rain_particles.position = Vector3(0.0, 12.0, 0.0)
    world_root.add_child(rain_particles)

    lightning_light = OmniLight3D.new()
    lightning_light.name = "StormLightningFlash"
    lightning_light.light_color = Color(0.55, 0.72, 1.0)
    lightning_light.light_energy = 0.0
    lightning_light.omni_range = 78.0
    lightning_light.position = Vector3(0.0, 28.0, 0.0)
    world_root.add_child(lightning_light)

func _process(delta: float) -> void:
    citizen_sync_clock += delta
    if citizen_sync_clock >= 3.0:
        citizen_sync_clock = 0.0
        _sync_citizen_weather()
    cycle_clock += delta
    if cycle_clock >= WEATHER_INTERVAL:
        cycle_clock = 0.0
        var next_index := rng.randi_range(0, WEATHER_STATES.size() - 1)
        if next_index == weather_index:
            next_index = (next_index + 1) % WEATHER_STATES.size()
        _apply_weather(next_index)
    if is_instance_valid(player) and is_instance_valid(rain_particles):
        rain_particles.global_position = player.global_position + Vector3(0.0, 12.0, 0.0)
    if weather_index == 2:
        lightning_clock -= delta
        if lightning_clock <= 0.0:
            lightning_clock = rng.randf_range(8.0, 15.0)
            flash_timer = 0.16
        if flash_timer > 0.0:
            flash_timer = maxf(0.0, flash_timer - delta)
            if is_instance_valid(lightning_light):
                lightning_light.light_energy = 7.5 if flash_timer > 0.07 else 3.0
        elif is_instance_valid(lightning_light):
            lightning_light.light_energy = 0.0
    elif is_instance_valid(lightning_light):
        lightning_light.light_energy = 0.0

func _apply_weather(index: int) -> void:
    weather_index = clampi(index, 0, WEATHER_STATES.size() - 1)
    var state: Dictionary = WEATHER_STATES[weather_index]
    if is_instance_valid(environment):
        environment.fog_density = float(state.fog)
    if is_instance_valid(key_light):
        key_light.light_color = state.light
    if is_instance_valid(rain_particles):
        rain_particles.emitting = bool(state.rain)
    lightning_clock = rng.randf_range(3.0, 8.0) if bool(state.storm) else 0.0
    flash_timer = 0.0
    if is_instance_valid(lightning_light):
        lightning_light.light_energy = 0.0
    weather_changed.emit("WEATHER UPDATE • " + str(state.label) + " • CITY CONDITIONS HAVE SHIFTED.")

func get_weather_id() -> String:
    return str(WEATHER_STATES[weather_index].id)


func get_weather_label() -> String:
    return str(WEATHER_STATES[weather_index].label)

func _sync_citizen_weather() -> void:
    var state_id := str(WEATHER_STATES[weather_index].id)
    for citizen in get_tree().get_nodes_in_group("city_citizens"):
        if is_instance_valid(citizen):
            citizen.call("react_to_weather", state_id)
