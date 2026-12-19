extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const VEHICLE_SCRIPT = preload("res://scripts/vehicle.gd")
const CITIZEN_SCRIPT = preload("res://scripts/city_citizen.gd")
const SAVE_SYSTEM = preload("res://scripts/save_system.gd")

var player: CharacterBody3D
var enemies: Array[CharacterBody3D] = []
var vehicles: Array = []
var citizens: Array[CharacterBody3D] = []
var hud: CanvasLayer
var status_label: Label
var services: Node
var interior_manager: Node
var traffic_director: Node
var population_manager: Node
var wanted_billboards: Array[Label3D] = []
var service_label: Label
var contract_label: Label
var weather_label: Label
var mission_label: Label
var stamina_bar: ProgressBar
var stamina_value_label: Label
var last_hud_viewport_size: Vector2i = Vector2i.ZERO
var stamina_fill_style: StyleBoxFlat
var stamina_hud_clock: float = 0.0
var credits: int = 500
var mission_step: int = 0
var enemy_attack_timer: float = 0.0
var gang_respawn_clock: float = 0.0
var gang_wave_number: int = 0
var district_scan_clock: float = 0.0
var civilian_threat_scan_clock: float = 0.0
var civilian_threat_scan_cursor: int = 0
var service_hud_refresh_clock: float = 0.0
var witness_report_cooldown: float = 0.0
var shop_positions: Array[Vector3] = [Vector3(-24.0, 0.0, -28.0), Vector3(25.0, 0.0, -28.0)]
var contact_positions: Array[Vector3] = [Vector3(-35.0, 0.0, 25.0), Vector3(34.0, 0.0, 24.0)]
var mission_position: Vector3 = Vector3(0.0, 0.0, -8.0)
var black_market_position: Vector3 = Vector3(38.0, 0.0, 44.0)
var clinic_position: Vector3 = Vector3(-38.0, 0.0, 44.0)
var safehouse_position: Vector3 = Vector3(-62.0, 0.0, 28.0)
var city_environment: Environment
var city_sky_material: ProceduralSkyMaterial
var city_key_light: DirectionalLight3D
var city_clock: float = 0.0
var food_stands: Array[Dictionary] = []
var transit_stops: Array[Dictionary] = []
var transit_director: Node
var city_event_director: Node
var weather_director: Node
var district_control_labels: Array[Label3D] = []
var district_control_names: Array[String] = []
var territory_sign_refresh_clock: float = 0.0
var companion_attack_clock: float = 0.0
var audio_director: Node
var selected_business_index: int = 0
var business_counter_selection: Dictionary = {}
var business_staff_actors: Dictionary = {}
var business_footfall_scan_clock: float = 0.0
var deep_current_scan_clock: float = 0.0
const MANAGED_BUSINESSES := ["Night Market Stall", "Skyline Noodle Bar", "Floodline Marina"]

func _process(delta: float) -> void:
    _refresh_hud_viewport_layout_if_needed()
    witness_report_cooldown = maxf(0.0, witness_report_cooldown - delta)
    stamina_hud_clock += delta
    if stamina_hud_clock >= 0.1:
        stamina_hud_clock = maxf(0.0, stamina_hud_clock - 0.1)
        _refresh_stamina_hud()
    if is_instance_valid(services) and is_instance_valid(interior_manager):
        services.call("set_player_sheltered", bool(interior_manager.call("is_inside")))
        service_hud_refresh_clock += delta
        if service_hud_refresh_clock >= 0.5:
            service_hud_refresh_clock = maxf(0.0, service_hud_refresh_clock - 0.5)
            if is_instance_valid(service_label):
                service_label.text = str(services.call("get_status_text"))
    # One complete in-game day takes roughly thirty minutes of real play.
    city_clock = fposmod(city_clock + delta * 0.0035, TAU)
    var daylight := maxf(0.0, sin(city_clock))
    var twilight := 1.0 - absf(sin(city_clock))
    if is_instance_valid(city_environment):
        city_environment.ambient_light_energy = lerpf(0.22, 0.92, daylight)
        city_environment.ambient_light_color = Color(0.16, 0.2, 0.38).lerp(Color(0.72, 0.76, 0.88), daylight)
        city_environment.fog_light_color = Color(0.035, 0.045, 0.12).lerp(Color(0.42, 0.48, 0.62), daylight)
    if is_instance_valid(city_sky_material):
        city_sky_material.sky_top_color = Color(0.006, 0.012, 0.045).lerp(Color(0.22, 0.48, 0.82), daylight)
        city_sky_material.sky_horizon_color = Color(0.12, 0.025, 0.16).lerp(Color(0.78, 0.58, 0.42), daylight)
        city_sky_material.ground_bottom_color = Color(0.012, 0.018, 0.045).lerp(Color(0.18, 0.2, 0.24), daylight)
    if is_instance_valid(city_key_light):
        city_key_light.light_energy = 0.08 + daylight * 0.9 + twilight * 0.12
        city_key_light.rotation_degrees = Vector3(-90.0 - sin(city_clock) * 68.0, -25.0, 0.0)
    territory_sign_refresh_clock += delta
    if territory_sign_refresh_clock >= 2.0:
        territory_sign_refresh_clock = maxf(0.0, territory_sign_refresh_clock - 2.0)
        _update_district_control_signs()

func _refresh_hud_viewport_layout_if_needed() -> void:
    if not is_instance_valid(hud):
        return
    var viewport_size := get_viewport().get_visible_rect().size
    var viewport_key := Vector2i(roundi(viewport_size.x), roundi(viewport_size.y))
    if viewport_key == last_hud_viewport_size:
        return
    _apply_hud_viewport_layout()


func _apply_hud_viewport_layout() -> void:
    if not is_instance_valid(hud):
        return
    var viewport_size := get_viewport().get_visible_rect().size
    if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
        return
    var fit_scale := minf(viewport_size.x / 1280.0, viewport_size.y / 720.0)
    # Respect narrow and short windows instead of forcing a 0.6 scale that
    # can push the HUD outside the visible viewport on compact devices.
    var ui_scale := clampf(fit_scale, 0.35, 1.0)
    hud.scale = Vector2.ONE * ui_scale
    hud.offset = Vector2(
        maxf(0.0, (viewport_size.x - 1280.0 * ui_scale) * 0.5),
        maxf(0.0, (viewport_size.y - 720.0 * ui_scale) * 0.5)
    )
    last_hud_viewport_size = Vector2i(roundi(viewport_size.x), roundi(viewport_size.y))


func _build_audio() -> void:
    var audio_script: GDScript = load("res://scripts/audio_director.gd")
    audio_director = audio_script.new()
    audio_director.name = "CityAudioDirector"
    add_child(audio_director)
    audio_director.call("start_ambience")


func _ready() -> void:
    _build_audio()
    _setup_environment()
    _build_city()
    _build_skyline_district()
    _build_rooftop_silhouette()
    _build_neon_city_visuals()
    _build_streetscape()
    _build_waterfront_and_greenway()
    _build_vehicle_showrooms()
    _build_waterfront_mansions()
    _build_deep_current_site()
    _build_food_stands()
    _build_neon_commons()
    _build_event_venues()
    _build_casino_exterior()
    _build_strip_club_exterior()
    _build_afterglow_hotel_exterior()
    _build_mirage_spa_exterior()
    _build_residential_and_civic_exteriors()
    _build_eclipse_house_exterior()
    _build_nightlife_valet_district()
    _build_transit_network()
    _build_districts()
    _build_district_life_spaces()
    _build_outer_venues()
    _build_traffic()
    _build_landmarks()
    _spawn_player()
    _build_weather()
    _build_city_services()
    _build_transit_director()
    _build_interiors()
    _build_vehicles()
    _spawn_citizens()
    _build_city_events()
    _spawn_enemies()
    _build_hud()
    _apply_hud_viewport_layout()
    get_window().focus_exited.connect(_clear_held_touch_controls)
    _set_status("WELCOME TO AFTERGLOW. Explore, fight, earn credits and complete the opening job.")

func _physics_process(delta: float) -> void:
    _update_enemies(delta)
    _update_vehicle_trips()
    _update_vehicle_audio()
    _update_civilian_threats(delta)
    _update_district_discovery(delta)
    _update_companion_combat(delta)
    _update_business_footfall(delta)
    _update_deep_current_discovery(delta)


func _update_deep_current_discovery(delta: float) -> void:
    if not is_instance_valid(services):
        return
    deep_current_scan_clock += delta
    if deep_current_scan_clock < 0.5:
        return
    deep_current_scan_clock = maxf(0.0, deep_current_scan_clock - 0.5)
    var platform_position := Vector3(226.0, -10.4, 94.0)
    for vehicle in vehicles:
        if not is_instance_valid(vehicle) or not bool(vehicle.get("is_watercraft")):
            continue
        if not bool(vehicle.get("is_submerged")):
            continue
        if vehicle.global_position.distance_to(platform_position) > 18.0:
            continue
        if bool(services.call("record_deep_current_discovery")):
            _set_status("DEEP CURRENT PLATFORM DISCOVERED • BEACON TELEMETRY MAPPED • PRESS F8 TO REVIEW THE NEW INTELLIGENCE.")
        return


func _update_business_footfall(delta: float) -> void:
    if not is_instance_valid(services):
        return
    business_footfall_scan_clock += delta
    if business_footfall_scan_clock < 4.0:
        return
    business_footfall_scan_clock = maxf(0.0, business_footfall_scan_clock - 4.0)
    var centers := {
        "Night Market Stall": Vector3(-58.0, 0.0, -58.0),
        "Skyline Noodle Bar": Vector3(0.0, 0.0, 82.0),
        "Floodline Marina": Vector3(126.0, 0.0, 54.0)
    }
    var visitors: Dictionary = {}
    for business_name in centers:
        var count := 0
        var center: Vector3 = centers[business_name]
        for citizen in citizens:
            if not is_instance_valid(citizen) or citizen.has_meta("business_employer"):
                continue
            if citizen.global_position.distance_to(center) <= 12.0:
                count += 1
        visitors[business_name] = count
    services.call("update_business_live_visitors", visitors)


func _update_companion_combat(delta: float) -> void:
    if not is_instance_valid(services) or not is_instance_valid(player):
        return
    var companion: Node3D = services.get("companion") as Node3D
    if not is_instance_valid(companion):
        companion_attack_clock = 0.0
        return
    companion_attack_clock = maxf(0.0, companion_attack_clock - delta)
    if companion_attack_clock > 0.0:
        return
    var is_drone := companion.name == "Player_Drone_Companion"
    var attack_range := 18.0 if is_drone else 5.0
    var attack_interval := 1.65 if is_drone else 1.15
    var target: CharacterBody3D = null
    var best_distance := attack_range
    for enemy in enemies:
        if not is_instance_valid(enemy) or int(enemy.get_meta("health", 0)) <= 0:
            continue
        var distance := companion.global_position.distance_to(enemy.global_position)
        if distance < best_distance:
            best_distance = distance
            target = enemy
    if target == null:
        return
    companion_attack_clock = attack_interval
    _spawn_companion_attack_effect(companion, target, is_drone)
    var damage := 1
    var health := int(target.get_meta("health", 1)) - damage
    target.set_meta("health", health)
    var target_max_health := int(target.get_meta("max_health", 3))
    var health_fill := target.get_node_or_null("HealthBarRoot/HealthFill") as MeshInstance3D
    if health_fill != null:
        var health_ratio := clampf(float(health) / float(maxi(1, target_max_health)), 0.0, 1.0)
        health_fill.scale.x = health_ratio
        health_fill.position.x = (-0.55 + 0.5 * health_ratio) if target_max_health <= 3 else (-1.15 + 1.05 * health_ratio)
    var push := target.global_position - companion.global_position
    push.y = 0.0
    if push.length_squared() > 0.01:
        target.velocity = push.normalized() * (3.2 if is_drone else 5.0) + Vector3.UP * 0.8
    target.set_meta("hit_stun", maxf(float(target.get_meta("hit_stun", 0.0)), 0.18))
    var target_mesh := target.get_node_or_null("MeshInstance3D") as MeshInstance3D
    if target_mesh != null:
        var hit_material := target_mesh.material_override as StandardMaterial3D
        if hit_material != null:
            hit_material.albedo_color = Color(0.35, 0.9, 1.0)
            var flash_tween := create_tween()
            flash_tween.tween_property(hit_material, "albedo_color", target.get_meta("base_color", Color.WHITE), 0.18)
    if health <= 0:
        var defeated_name := str(target.get_meta("display_name", "HOSTILE"))
        var is_boss_defeat := bool(target.get_meta("is_boss", false))
        var bounty := 75 if not is_boss_defeat else (2500 if defeated_name.contains("JADE EMPEROR") else 1500)
        services.call("add_credits", bounty, "BOSS BOUNTY" if is_boss_defeat else "COMPANION BOUNTY")
        services.call("record_enemy_defeat", defeated_name)
        if is_boss_defeat:
            services.call("record_boss_defeat", defeated_name)
        services.call("record_crime", 2.0, "COMPANION ASSAULT")
        _set_status(("BOSS TAKEDOWN • " if is_boss_defeat else "COMPANION TAKEDOWN • ") + defeated_name + " • +" + str(bounty) + " CREDITS.")
        target.queue_free()
    else:
        _set_status(("BOSS HIT • " if bool(target.get_meta("is_boss", false)) else ("DRONE COMPANION" if is_drone else "K9 COMPANION") + " HIT • ") + str(health) + "/" + str(target_max_health) + " HEALTH.")

func _spawn_companion_attack_effect(companion: Node3D, target: Node3D, is_drone: bool) -> void:
    var beam := MeshInstance3D.new()
    beam.name = "CompanionAttackPulse"
    var beam_mesh := BoxMesh.new()
    var beam_length := maxf(0.12, companion.global_position.distance_to(target.global_position))
    beam_mesh.size = Vector3(0.065, 0.065, beam_length)
    beam.mesh = beam_mesh
    var beam_material := StandardMaterial3D.new()
    beam_material.albedo_color = Color(0.05, 0.82, 1.0) if is_drone else Color(1.0, 0.24, 0.12)
    beam_material.emission_enabled = true
    beam_material.emission = beam_material.albedo_color
    beam_material.emission_energy_multiplier = 2.2
    beam.material_override = beam_material
    add_child(beam)
    beam.global_position = (companion.global_position + target.global_position) * 0.5
    beam.look_at(target.global_position, Vector3.UP)
    var pulse_tween := create_tween()
    pulse_tween.tween_property(beam, "scale", Vector3(0.02, 0.02, 0.02), 0.14)
    pulse_tween.tween_callback(Callable(beam, "queue_free"))


func _update_vehicle_audio() -> void:
    if not is_instance_valid(audio_director) or not is_instance_valid(player):
        return
    for vehicle in vehicles:
        if not is_instance_valid(vehicle) or vehicle.occupant != player:
            continue
        var speed_ratio := clampf(absf(float(vehicle.current_speed)) / maxf(float(vehicle.boost_speed), 1.0), 0.0, 1.0)
        audio_director.call("set_engine_state", true, speed_ratio, bool(vehicle.is_aircraft))
        return
    audio_director.call("set_engine_state", false, 0.0, false)


func _update_vehicle_trips() -> void:
    if not is_instance_valid(player) or not is_instance_valid(services):
        return
    for vehicle in vehicles:
        if not is_instance_valid(vehicle) or vehicle.occupant != player:
            continue
        if not vehicle.has_meta("trip_start_position"):
            vehicle.set_meta("trip_start_position", vehicle.global_position)
            vehicle.set_meta("trip_recorded", false)
        var charter_type := str(vehicle.get_meta("marina_charter_type", ""))
        if not charter_type.is_empty():
            var charter_start: Vector3 = vehicle.get_meta("marina_charter_start", vehicle.global_position)
            var charter_distance := vehicle.global_position.distance_to(charter_start)
            var charter_complete := charter_distance >= 85.0
            if charter_type == "submersible_tour":
                charter_complete = charter_complete and bool(vehicle.get("is_submerged"))
            if charter_complete:
                vehicle.remove_meta("marina_charter_type")
                vehicle.remove_meta("marina_charter_start")
                services.call("add_credits", 450 if charter_type == "yacht_charter" else 650, "FLOODLINE MARINA CHARTER PAYOUT")
                services.call("add_experience", 45 if charter_type == "yacht_charter" else 65)
                services.call("record_marina_charter", charter_type)
                _set_status("MARINA CHARTER COMPLETE • " + ("HARBOR YACHT RUN" if charter_type == "yacht_charter" else "SUBMERSIBLE DIVE") + " • BONUS PAID.")
        if bool(vehicle.get_meta("trip_recorded", false)):
            continue
        var trip_start: Vector3 = vehicle.get_meta("trip_start_position")
        var distance_travelled: float = vehicle.global_position.distance_to(trip_start)
        if distance_travelled >= 20.0:
            vehicle.set_meta("trip_recorded", true)
            services.call("record_vehicle_use")
            _set_status("DRIVE MILESTONE COMPLETE • 20 METERS TRAVELED.")

func _update_civilian_threats(delta: float) -> void:
    civilian_threat_scan_clock += delta
    if civilian_threat_scan_clock < 0.8:
        return
    civilian_threat_scan_clock = maxf(0.0, civilian_threat_scan_clock - 0.8)
    var bystanders := get_tree().get_nodes_in_group("city_citizens")
    if not bystanders.is_empty():
        # Spread threat checks across frames instead of doing a full crowd-by-enemy
        # sweep at once. Every resident is revisited as the cursor wraps around.
        const MAX_CIVILIANS_PER_SCAN := 48
        var scan_count: int = mini(MAX_CIVILIANS_PER_SCAN, bystanders.size())
        for offset in range(scan_count):
            var citizen_index: int = (civilian_threat_scan_cursor + offset) % bystanders.size()
            var citizen := bystanders[citizen_index] as CharacterBody3D
            if citizen == null or not is_instance_valid(citizen):
                continue
            var response_radius := 11.0
            if citizen.has_method("get_danger_response_radius"):
                response_radius = float(citizen.call("get_danger_response_radius"))
            var nearest_threat_distance := response_radius * response_radius
            var nearest_threat_position := Vector3.ZERO
            var found_threat := false
            for enemy in enemies:
                if not is_instance_valid(enemy):
                    continue
                var threat_distance := citizen.global_position.distance_squared_to(enemy.global_position)
                if threat_distance <= nearest_threat_distance:
                    nearest_threat_distance = threat_distance
                    nearest_threat_position = enemy.global_position
                    found_threat = true
            if found_threat:
                citizen.call("react_to_danger", nearest_threat_position)
        civilian_threat_scan_cursor = (civilian_threat_scan_cursor + scan_count) % bystanders.size()
    else:
        civilian_threat_scan_cursor = 0
    if mission_step >= 2 and _count_active_enemies() == 0:
        gang_respawn_clock += delta
        if gang_respawn_clock >= 35.0:
            gang_respawn_clock = 0.0
            _spawn_gang_wave()

func _update_district_discovery(delta: float) -> void:
    district_scan_clock += delta
    if district_scan_clock < 1.5:
        return
    district_scan_clock = 0.0
    if not is_instance_valid(player) or not is_instance_valid(services):
        return
    var districts: Array[Dictionary] = [
        {"name": "Neon Market", "center": Vector3(-58.0, 0.0, -58.0)},
        {"name": "Glassline Financial", "center": Vector3(58.0, 0.0, -58.0)},
        {"name": "Foundry Row", "center": Vector3(-58.0, 0.0, 58.0)},
        {"name": "Harbor Circuit", "center": Vector3(58.0, 0.0, 58.0)},
        {"name": "Old Quarter", "center": Vector3(0.0, 0.0, -82.0)},
        {"name": "Skygarden Heights", "center": Vector3(0.0, 0.0, 82.0)}
    ]
    for district in districts:
        var center: Vector3 = district["center"]
        var distance := player.global_position.distance_to(center)
        if distance <= 17.0:
            services.call("record_district_visit", str(district["name"]))
            break

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.keycode == KEY_Q or event.keycode == KEY_E:
            interact()
        elif event.keycode == KEY_R:
            _cycle_nearby_business_counter_service()
        elif is_instance_valid(interior_manager) and bool(interior_manager.call("is_inside")) and (event.keycode == KEY_COMMA or event.keycode == KEY_PERIOD):
            interior_manager.call("browse_shop_item", -1 if event.keycode == KEY_COMMA else 1)
        elif event.keycode == KEY_F6:
            _save_game()
        elif event.keycode == KEY_F7:
            _load_game()
        elif event.keycode == KEY_F8 and is_instance_valid(services):
            _set_status(str(services.call("get_story_archive_text")))
        elif event.keycode == KEY_M and is_instance_valid(services):
            _show_district_market_report()
        elif event.keycode == KEY_P and is_instance_valid(services):
            _set_status(str(services.call("get_business_portfolio_text")))
        elif event.keycode == KEY_BRACKETRIGHT and is_instance_valid(services):
            selected_business_index = posmod(selected_business_index + 1, MANAGED_BUSINESSES.size())
            _show_business_management()
        elif event.keycode == KEY_BRACKETLEFT and is_instance_valid(services):
            selected_business_index = posmod(selected_business_index - 1, MANAGED_BUSINESSES.size())
            _show_business_management()
        elif event.keycode == KEY_J and is_instance_valid(services):
            services.call("hire_business_employee", _get_selected_business())
            _show_business_management()
            _refresh_business_staff_actors()
        elif event.keycode == KEY_T and is_instance_valid(services):
            services.call("train_business_employees", _get_selected_business())
            _show_business_management()
        elif event.keycode == KEY_U and is_instance_valid(services):
            services.call("upgrade_business", _get_selected_business())
            _show_business_management()
        elif event.keycode == KEY_G and is_instance_valid(services):
            services.call("award_business_staff_bonus", _get_selected_business())
            _show_business_management()
        elif event.keycode == KEY_X and is_instance_valid(services):
            services.call("fire_business_employee", _get_selected_business())
            _show_business_management()
            _refresh_business_staff_actors()
        elif event.keycode == KEY_K and is_instance_valid(services):
            services.call("upgrade_business_security", _get_selected_business())
            _show_business_management()
        elif event.keycode >= KEY_1 and event.keycode <= KEY_6 and is_instance_valid(services):
            var styles := ["Boxing", "Kung Fu", "Tibetan Flow", "Saber", "Capoeira", "Muay Thai"]
            services.call("train_style", styles[event.keycode - KEY_1])

func _refresh_business_staff_actors() -> void:
    if not is_instance_valid(services):
        return
    var business_data: Array[Dictionary] = [
        {"name": "Night Market Stall", "center": Vector3(-58.0, 1.0, -58.0), "color": Color(0.96, 0.48, 0.18), "roles": ["Market Manager", "Market Associate", "Stock Clerk"]},
        {"name": "Skyline Noodle Bar", "center": Vector3(0.0, 1.0, 82.0), "color": Color(0.28, 0.78, 0.82), "roles": ["Restaurant Manager", "Server", "Kitchen Operator"]},
        {"name": "Floodline Marina", "center": Vector3(58.0, 1.0, 58.0), "color": Color(0.22, 0.62, 0.94), "roles": ["Marina Manager", "Dock Attendant", "Marine Technician"]}
    ]
    var inventory_data: Dictionary = services.get("inventory")
    var employee_data: Dictionary = services.get("business_employees")
    var owned: Array = inventory_data.get("property", [])
    for business in business_data:
        var business_name := str(business["name"])
        var old_actors: Array = business_staff_actors.get(business_name, [])
        for actor in old_actors:
            if is_instance_valid(actor):
                citizens.erase(actor)
                actor.queue_free()
        var new_actors: Array = []
        var staff_count := int(employee_data.get(business_name, 0)) if owned.has(business_name) else 0
        var center: Vector3 = business["center"]
        var roles: Array = business["roles"]
        for index in range(clampi(staff_count, 0, 3)):
            var actor: CharacterBody3D = CITIZEN_SCRIPT.new()
            var spawn_position := center + Vector3(float(index - 1) * 1.8, 0.0, 2.4)
            var role := str(roles[index])
            actor.call("configure", business_name + " Staff " + str(index + 1), role, "Professional", "Focused", "customer service", business["color"], spawn_position, spawn_position, spawn_position, "Local city resident", _district_for_position(center))
            actor.position = spawn_position
            actor.name = "BusinessStaff_" + business_name.replace(" ", "_") + "_" + str(index + 1)
            actor.call("configure_business_employee", business_name, role, index, center)
            add_child(actor)
            citizens.append(actor)
            new_actors.append(actor)
        business_staff_actors[business_name] = new_actors


func _get_selected_business() -> String:
    return MANAGED_BUSINESSES[clampi(selected_business_index, 0, MANAGED_BUSINESSES.size() - 1)]


func _cycle_business() -> void:
    selected_business_index = posmod(selected_business_index + 1, MANAGED_BUSINESSES.size())
    _show_business_management()


func _run_business_action(action: String) -> void:
    if not is_instance_valid(services):
        return
    var business_name := _get_selected_business()
    match action:
        "hire":
            services.call("hire_business_employee", business_name)
        "release":
            services.call("fire_business_employee", business_name)
        "train":
            services.call("train_business_employees", business_name)
        "upgrade":
            services.call("upgrade_business", business_name)
        "bonus":
            services.call("award_business_staff_bonus", business_name)
        "security":
            services.call("upgrade_business_security", business_name)
    _refresh_business_staff_actors()
    _show_business_management()


func _show_business_management() -> void:
    if not is_instance_valid(services):
        return
    var business_name := _get_selected_business()
    _set_status("BUSINESS MANAGEMENT • " + business_name.to_upper() + "\n[ [ ] ] CHANGE BUSINESS • J HIRE • X RELEASE • T TRAIN • U UPGRADE • G STAFF BONUS • K SECURITY • P PORTFOLIO\n" + str(services.call("get_business_portfolio_text")))


func _show_district_market_report() -> void:
    if not is_instance_valid(services):
        return
    _set_status("LIVE DISTRICT CONTROL & ECONOMY • BUSINESS PAYOUT " + str(services.call("get_business_income_rate")) + " CREDITS / CYCLE\n" + str(services.call("get_district_control_text")) + "\n" + str(services.call("get_district_economy_text")))

func _setup_environment() -> void:
    var world_environment := WorldEnvironment.new()
    city_environment = Environment.new()
    city_environment.background_mode = Environment.BG_SKY
    var sky := Sky.new()
    city_sky_material = ProceduralSkyMaterial.new()
    city_sky_material.sky_top_color = Color(0.015, 0.025, 0.09)
    city_sky_material.sky_horizon_color = Color(0.12, 0.035, 0.12)
    sky.sky_material = city_sky_material
    city_environment.sky = sky
    city_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    city_environment.ambient_light_color = Color(0.32, 0.36, 0.58)
    city_environment.ambient_light_energy = 0.75
    city_environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    city_environment.glow_enabled = true
    city_environment.glow_intensity = 0.28 if OS.has_feature("mobile") else 0.48
    city_environment.glow_strength = 0.82
    city_environment.glow_bloom = 0.06
    city_environment.fog_enabled = true
    city_environment.fog_light_color = Color(0.12, 0.09, 0.2)
    city_environment.fog_density = 0.006
    city_environment.fog_sky_affect = 0.28
    world_environment.environment = city_environment
    add_child(world_environment)
    city_key_light = DirectionalLight3D.new()
    city_key_light.rotation_degrees = Vector3(-48.0, -25.0, 0.0)
    city_key_light.light_energy = 0.55
    city_key_light.shadow_enabled = not OS.has_feature("mobile")
    city_key_light.directional_shadow_max_distance = 82.0
    add_child(city_key_light)
    var neon_fill := OmniLight3D.new()
    neon_fill.position = Vector3(0.0, 15.0, 0.0)
    neon_fill.light_color = Color(0.16, 0.28, 0.72)
    neon_fill.light_energy = 1.1
    neon_fill.omni_range = 72.0
    add_child(neon_fill)

func _material(color: Color, glow: bool = false) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    if glow:
        material.emission_enabled = true
        material.emission = color
        material.emission_energy_multiplier = 1.8
    return material

func _make_box(parent: Node3D, position: Vector3, size: Vector3, color: Color, solid: bool = false, glow: bool = false) -> Node3D:
    var root: Node3D
    if solid:
        root = StaticBody3D.new()
    else:
        root = Node3D.new()
    root.position = position
    var mesh_instance := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = size
    mesh_instance.mesh = mesh
    mesh_instance.material_override = _material(color, glow)
    root.add_child(mesh_instance)
    if solid:
        var collision := CollisionShape3D.new()
        var shape := BoxShape3D.new()
        shape.size = size
        collision.shape = shape
        root.add_child(collision)
    parent.add_child(root)
    return root

func _build_city() -> void:
    # Expand the playable footprint to a connected 320m x 320m city grid.
    _make_box(self, Vector3(0.0, -0.5, 0.0), Vector3(320.0, 1.0, 320.0), Color(0.035, 0.045, 0.075), true)
    var road_color := Color(0.025, 0.03, 0.045)
    for avenue in range(-3, 4):
        var road_offset := 11.5 + float(avenue) * 46.0
        _make_box(self, Vector3(road_offset, 0.015, 0.0), Vector3(7.0, 0.035, 320.0), road_color)
        _make_box(self, Vector3(0.0, 0.02, road_offset), Vector3(320.0, 0.04, 7.0), road_color)
        for lane_offset in [-2.4, 2.4]:
            _make_box(self, Vector3(road_offset + lane_offset, 0.045, 0.0), Vector3(0.12, 0.025, 320.0), Color(0.95, 0.72, 0.2), false, true)
            _make_box(self, Vector3(0.0, 0.05, road_offset + lane_offset), Vector3(320.0, 0.025, 0.12), Color(0.95, 0.72, 0.2), false, true)
    _make_box(self, Vector3(0.0, 0.015, 0.0), Vector3(18.0, 0.035, 320.0), road_color)
    _make_box(self, Vector3(0.0, 0.02, 0.0), Vector3(320.0, 0.04, 18.0), road_color)
    for lane_offset in [-4.0, 4.0]:
        _make_box(self, Vector3(lane_offset, 0.045, 0.0), Vector3(0.16, 0.025, 320.0), Color(0.95, 0.72, 0.2), false, true)
        _make_box(self, Vector3(0.0, 0.05, lane_offset), Vector3(320.0, 0.025, 0.16), Color(0.95, 0.72, 0.2), false, true)
    var skyline_lots: Array[Vector2i] = [Vector2i(-4, -4), Vector2i(4, -4), Vector2i(-4, 4), Vector2i(4, 4), Vector2i(-4, -2), Vector2i(4, -2), Vector2i(-4, 2), Vector2i(4, 2), Vector2i(-2, -4), Vector2i(2, -4), Vector2i(-2, 4), Vector2i(2, 4)]
    var building_colors: Array[Color] = [Color(0.045, 0.07, 0.14), Color(0.09, 0.045, 0.13), Color(0.035, 0.095, 0.12), Color(0.08, 0.07, 0.12)]
    for grid_x in range(-6, 7):
        for grid_z in range(-6, 7):
            if abs(grid_x) <= 1 and abs(grid_z) <= 1:
                continue
            if skyline_lots.has(Vector2i(grid_x, grid_z)):
                continue
            # Reserve the six outer-grid lots for named interactive destinations.
            if (abs(grid_x) == 5 and (abs(grid_z) == 5 or grid_z == 0)) or (abs(grid_z) == 5 and abs(grid_x) == 5):
                continue
            var height := 9.0 + float(abs(grid_x * 13 + grid_z * 7) % 6) * 3.2
            var position := Vector3(float(grid_x) * 23.0, height * 0.5, float(grid_z) * 23.0)
            var color_index: int = posmod(grid_x + grid_z, building_colors.size())
            var building := _make_box(self, position, Vector3(12.0, height, 12.0), building_colors[color_index], true)
            _make_box(building, Vector3(0.0, height * 0.5 + 0.12, 0.0), Vector3(12.25, 0.18, 12.25), Color(0.05, 0.8, 1.0) if (grid_x + grid_z) % 2 == 0 else Color(1.0, 0.08, 0.48), false, true)
            for floor_index in range(1, int(height / 3.0)):
                _make_box(building, Vector3(0.0, -height * 0.5 + float(floor_index) * 3.0, 6.08), Vector3(8.5, 0.12, 0.08), Color(0.08, 0.72, 0.95), false, true)
    # Add smaller wayfinding pylons along the new outer avenues.
    for street_index in range(-6, 7):
        var street_x := float(street_index) * 23.0
        _make_box(self, Vector3(street_x, 3.0, -153.0), Vector3(0.22, 6.0, 0.22), Color(0.08, 0.85, 1.0), false, true)
        _make_box(self, Vector3(street_x, 3.0, 153.0), Vector3(0.22, 6.0, 0.22), Color(0.08, 0.85, 1.0), false, true)
        _make_box(self, Vector3(-153.0, 3.0, street_x), Vector3(0.22, 6.0, 0.22), Color(1.0, 0.12, 0.52), false, true)
        _make_box(self, Vector3(153.0, 3.0, street_x), Vector3(0.22, 6.0, 0.22), Color(1.0, 0.12, 0.52), false, true)



func _build_skyline_district() -> void:
    # Twelve landmark towers replace their low-rise procedural lots, creating a
    # recognizable high-rise skyline with distinct crowns and illuminated glass.
    var towers: Array[Dictionary] = [
        {"name": "AURORA SPIRE", "grid": Vector2i(-4, -4), "height": 104.0, "width": 19.0, "depth": 19.0, "accent": Color(0.08, 0.86, 1.0)},
        {"name": "CROWN FINANCIAL", "grid": Vector2i(4, -4), "height": 92.0, "width": 21.0, "depth": 18.0, "accent": Color(1.0, 0.68, 0.22)},
        {"name": "VIOLET NEEDLE", "grid": Vector2i(-4, 4), "height": 116.0, "width": 17.0, "depth": 17.0, "accent": Color(0.72, 0.38, 1.0)},
        {"name": "SKYBRIDGE ONE", "grid": Vector2i(4, 4), "height": 98.0, "width": 22.0, "depth": 19.0, "accent": Color(0.12, 1.0, 0.72)},
        {"name": "BLUE HORIZON", "grid": Vector2i(-4, -2), "height": 78.0, "width": 18.0, "depth": 18.0, "accent": Color(0.08, 0.72, 1.0)},
        {"name": "NOVA TOWER", "grid": Vector2i(4, -2), "height": 88.0, "width": 18.0, "depth": 20.0, "accent": Color(1.0, 0.18, 0.55)},
        {"name": "GARDEN GLASS", "grid": Vector2i(-4, 2), "height": 84.0, "width": 20.0, "depth": 18.0, "accent": Color(0.18, 0.96, 0.62)},
        {"name": "AFTERGLOW CENTRAL", "grid": Vector2i(4, 2), "height": 128.0, "width": 22.0, "depth": 22.0, "accent": Color(0.1, 0.82, 1.0)},
        {"name": "PRISM HEIGHTS", "grid": Vector2i(-2, -4), "height": 72.0, "width": 17.0, "depth": 17.0, "accent": Color(1.0, 0.22, 0.58)},
        {"name": "SOLARIS PLAZA", "grid": Vector2i(2, -4), "height": 82.0, "width": 19.0, "depth": 18.0, "accent": Color(1.0, 0.62, 0.2)},
        {"name": "CLOUDLINE TOWER", "grid": Vector2i(-2, 4), "height": 94.0, "width": 18.0, "depth": 19.0, "accent": Color(0.52, 0.58, 1.0)},
        {"name": "ZENITH 88", "grid": Vector2i(2, 4), "height": 108.0, "width": 20.0, "depth": 20.0, "accent": Color(0.08, 0.92, 0.82)}
    ]
    for tower in towers:
        var grid: Vector2i = tower["grid"]
        var point := Vector3(float(grid.x) * 23.0, 0.0, float(grid.y) * 23.0)
        var height := float(tower["height"])
        var width := float(tower["width"])
        var depth := float(tower["depth"])
        var accent: Color = tower["accent"]
        var shell_color := Color(0.025, 0.055, 0.105)
        var shell := _make_box(self, point + Vector3(0.0, height * 0.5, 0.0), Vector3(width, height, depth), shell_color, true)
        _make_box(shell, Vector3(0.0, height * 0.5 + 0.2, 0.0), Vector3(width + 0.7, 0.35, depth + 0.7), accent, false, true)
        _make_box(shell, Vector3(0.0, -height * 0.5 + 1.2, 0.0), Vector3(width + 2.5, 2.4, depth + 2.5), Color(0.035, 0.045, 0.085), false)
        for side in [-1.0, 1.0]:
            _make_box(shell, Vector3(side * (width * 0.5 - 0.22), 0.0, depth * 0.5 + 0.09), Vector3(0.16, height - 3.0, 0.12), accent, false, true)
            _make_box(shell, Vector3(side * (width * 0.5 - 0.22), 0.0, -depth * 0.5 - 0.09), Vector3(0.16, height - 3.0, 0.12), accent, false, true)
        for floor_index in range(2, int(height / 5.0)):
            var floor_y := -height * 0.5 + float(floor_index) * 5.0
            var band_color := Color(0.12, 0.58, 0.78) if floor_index % 3 == 0 else Color(0.06, 0.2, 0.32)
            _make_box(shell, Vector3(0.0, floor_y, depth * 0.5 + 0.1), Vector3(width - 1.2, 0.12, 0.1), band_color, false, true)
        # Signature stepped crown, antenna and illuminated rooftop crownline.
        _make_box(shell, Vector3(0.0, height * 0.5 + 2.0, 0.0), Vector3(width * 0.72, 3.5, depth * 0.72), Color(0.035, 0.07, 0.13), false, true)
        _make_box(shell, Vector3(0.0, height * 0.5 + 4.0, 0.0), Vector3(width * 0.78, 0.18, depth * 0.78), accent, false, true)
        _make_box(shell, Vector3(0.0, height * 0.5 + 7.0, 0.0), Vector3(0.18, 6.0, 0.18), Color(0.25, 0.3, 0.42))
        _make_box(shell, Vector3(0.0, height * 0.5 + 10.2, 0.0), Vector3(0.7, 0.22, 0.7), accent, false, true)
        _make_label(str(tower["name"]), point + Vector3(0.0, height + 13.0, 0.0), accent)
    # A raised illuminated skyway visually links two towers across the business core.
    _make_box(self, Vector3(0.0, 42.0, -92.0), Vector3(88.0, 1.0, 1.2), Color(0.08, 0.2, 0.32), false, true)
    _make_box(self, Vector3(0.0, 42.7, -92.0), Vector3(88.0, 0.12, 0.12), Color(0.08, 0.86, 1.0), false, true)
    _make_label("AFTERGLOW SKYWAY", Vector3(0.0, 45.0, -92.0), Color(0.12, 0.88, 1.0))

func _build_rooftop_silhouette() -> void:
    # Match the procedural building height formula so every antenna sits on a roof.
    var rooftops: Array[Dictionary] = [
        {"grid": Vector2i(-4, -3), "color": Color(0.08, 0.82, 1.0)},
        {"grid": Vector2i(-2, -1), "color": Color(1.0, 0.12, 0.52)},
        {"grid": Vector2i(0, -4), "color": Color(0.72, 0.48, 1.0)},
        {"grid": Vector2i(2, -2), "color": Color(0.08, 0.82, 1.0)},
        {"grid": Vector2i(4, 0), "color": Color(1.0, 0.58, 0.18)},
        {"grid": Vector2i(-4, 2), "color": Color(0.18, 0.92, 0.58)},
        {"grid": Vector2i(-2, 4), "color": Color(1.0, 0.12, 0.52)},
        {"grid": Vector2i(2, 3), "color": Color(0.72, 0.48, 1.0)},
        {"grid": Vector2i(4, 4), "color": Color(0.08, 0.82, 1.0)}
    ]
    for rooftop in rooftops:
        var grid: Vector2i = rooftop["grid"]
        var height := 9.0 + float(abs(grid.x * 13 + grid.y * 7) % 6) * 3.2
        var roof_position := Vector3(float(grid.x) * 23.0, height, float(grid.y) * 23.0)
        var roof_color: Color = rooftop["color"]
        _make_box(self, roof_position + Vector3(0.0, 2.0, 0.0), Vector3(0.28, 4.0, 0.28), Color(0.16, 0.2, 0.3))
        _make_box(self, roof_position + Vector3(0.0, 4.1, 0.0), Vector3(1.2, 0.12, 0.12), roof_color, false, true)
        _make_box(self, roof_position + Vector3(0.0, 4.8, 0.0), Vector3(0.12, 1.4, 0.12), Color(0.18, 0.24, 0.34))
        _make_box(self, roof_position + Vector3(0.0, 5.55, 0.0), Vector3(0.34, 0.18, 0.34), roof_color, false, true)

func _build_neon_city_visuals() -> void:
    # New landmark dressing: layered holographic signage, rooftop gardens and
    # illuminated pedestrian gateways. Decorative meshes keep mobile costs low.
    var gateway_colors: Array[Color] = [
        Color(0.08, 0.86, 1.0), Color(1.0, 0.16, 0.52), Color(0.62, 0.42, 1.0)
    ]
    for i in range(3):
        var z := -82.0 + float(i) * 82.0
        var accent: Color = gateway_colors[i]
        _make_box(self, Vector3(112.0, 5.2, z), Vector3(0.42, 10.4, 0.42), Color(0.08, 0.14, 0.24))
        _make_box(self, Vector3(112.0, 10.45, z), Vector3(12.0, 0.32, 0.5), accent, false, true)
        _make_box(self, Vector3(106.0, 8.8, z), Vector3(0.18, 2.8, 0.18), accent, false, true)
        _make_box(self, Vector3(118.0, 8.8, z), Vector3(0.18, 2.8, 0.18), accent, false, true)
        _make_label("AFTERGLOW • " + ["MARKET GATE", "CIVIC PROMENADE", "HARBOR GATE"][i], Vector3(112.0, 12.0, z), accent)
    # Rooftop biophilic terraces punctuate the glass-and-steel skyline.
    var garden_roofs: Array[Vector3] = [
        Vector3(-92.0, 18.0, -46.0), Vector3(92.0, 21.0, -46.0),
        Vector3(-92.0, 16.0, 46.0), Vector3(92.0, 19.0, 46.0)
    ]
    for roof in garden_roofs:
        _make_box(self, roof, Vector3(14.0, 0.28, 10.0), Color(0.08, 0.18, 0.2), false)
        for planter in [-4.5, 0.0, 4.5]:
            _make_box(self, roof + Vector3(planter, 0.55, 0.0), Vector3(2.5, 0.75, 2.2), Color(0.12, 0.28, 0.2))
            _make_box(self, roof + Vector3(planter, 1.15, 0.0), Vector3(1.55, 0.65, 1.45), Color(0.08, 0.52, 0.3), false, true)
        _make_box(self, roof + Vector3(0.0, 1.7, -4.65), Vector3(13.0, 0.12, 0.12), Color(0.08, 0.82, 0.95), false, true)
    # Tall digital totems make the event and nightlife quarter readable at distance.
    var totems: Array[Dictionary] = [
        {"p": Vector3(72.0, 8.0, 112.0), "c": Color(1.0, 0.16, 0.48), "label": "LIVE • AFTERGLOW"},
        {"p": Vector3(-72.0, 8.0, -112.0), "c": Color(0.12, 0.84, 1.0), "label": "NEON MARKET"},
        {"p": Vector3(72.0, 8.0, -112.0), "c": Color(0.82, 0.56, 1.0), "label": "CITY NETWORK"}
    ]
    for totem in totems:
        var point: Vector3 = totem["p"]
        var accent: Color = totem["c"]
        _make_box(self, point, Vector3(1.4, 16.0, 0.65), Color(0.018, 0.035, 0.075), false)
        _make_box(self, point + Vector3(0.0, 0.0, -0.36), Vector3(1.15, 13.8, 0.08), accent, false, true)
        _make_label(str(totem["label"]), point + Vector3(0.0, 9.2, 0.0), accent)

func _build_streetscape() -> void:
    # Lightweight street furniture and wayfinding details make the starter blocks
    # read as lived-in public space without adding physics-heavy actors.
    var lamp_positions: Array[Vector3] = [
        Vector3(-12.0, 0.0, -22.0), Vector3(12.0, 0.0, -22.0),
        Vector3(-12.0, 0.0, 22.0), Vector3(12.0, 0.0, 22.0),
        Vector3(-22.0, 0.0, -12.0), Vector3(-22.0, 0.0, 12.0),
        Vector3(22.0, 0.0, -12.0), Vector3(22.0, 0.0, 12.0)
    ]
    for lamp_position in lamp_positions:
        _make_box(self, lamp_position + Vector3(0.0, 3.0, 0.0), Vector3(0.16, 6.0, 0.16), Color(0.12, 0.16, 0.24))
        _make_box(self, lamp_position + Vector3(0.0, 6.0, 0.0), Vector3(0.8, 0.12, 0.8), Color(0.08, 0.78, 1.0), false, true)
    # Transit shelters on the two main avenues.
    for shelter_position in [Vector3(-15.0, 0.0, -34.0), Vector3(15.0, 0.0, 34.0)]:
        _make_box(self, shelter_position + Vector3(0.0, 1.5, 0.0), Vector3(4.8, 0.12, 1.8), Color(0.12, 0.2, 0.3), false, true)
        _make_box(self, shelter_position + Vector3(-2.2, 0.9, 0.0), Vector3(0.12, 1.8, 1.8), Color(0.12, 0.58, 0.72))
        _make_box(self, shelter_position + Vector3(2.2, 0.9, 0.0), Vector3(0.12, 1.8, 1.8), Color(0.12, 0.58, 0.72))
        _make_box(self, shelter_position + Vector3(0.0, 0.55, 0.0), Vector3(3.2, 0.12, 0.55), Color(0.18, 0.24, 0.34))
        _make_label("AFTERGLOW TRANSIT", shelter_position + Vector3(0.0, 2.0, 0.0), Color(0.15, 0.86, 1.0))
    # Public seating and planted corners give pedestrians places to gather.
    for bench_position in [Vector3(-14.0, 0.0, -14.0), Vector3(14.0, 0.0, 14.0), Vector3(-14.0, 0.0, 14.0), Vector3(14.0, 0.0, -14.0)]:
        _make_box(self, bench_position + Vector3(0.0, 0.48, 0.0), Vector3(2.2, 0.14, 0.62), Color(0.18, 0.22, 0.3))
        _make_box(self, bench_position + Vector3(0.0, 0.85, -0.24), Vector3(2.2, 0.72, 0.12), Color(0.14, 0.18, 0.26))
    for planter_position in [Vector3(-18.0, 0.0, -18.0), Vector3(18.0, 0.0, 18.0), Vector3(-18.0, 0.0, 18.0), Vector3(18.0, 0.0, -18.0)]:
        _make_box(self, planter_position + Vector3(0.0, 0.28, 0.0), Vector3(2.0, 0.56, 1.8), Color(0.12, 0.16, 0.22))
        _make_box(self, planter_position + Vector3(0.0, 0.85, 0.0), Vector3(1.55, 0.72, 1.35), Color(0.08, 0.32, 0.2))
        _make_box(self, planter_position + Vector3(0.0, 1.25, 0.0), Vector3(0.9, 0.45, 0.85), Color(0.12, 0.52, 0.28))
    # Holographic street directories add recognizable city landmarks.
    for kiosk_position in [Vector3(-30.0, 0.0, 0.0), Vector3(30.0, 0.0, 0.0)]:
        _make_box(self, kiosk_position + Vector3(0.0, 1.0, 0.0), Vector3(0.8, 2.0, 0.45), Color(0.035, 0.08, 0.15), false, true)
        _make_box(self, kiosk_position + Vector3(0.0, 1.45, -0.24), Vector3(0.62, 0.82, 0.025), Color(0.08, 0.82, 1.0), false, true)
        _make_label("CITY LINK", kiosk_position + Vector3(0.0, 2.35, 0.0), Color(0.2, 0.88, 1.0))



func _build_waterfront_and_greenway() -> void:
    # Eastern Floodline: a walkable waterfront edge with piers, public lighting,
    # seating and a continuous promenade. All walk surfaces have collision.
    _make_box(self, Vector3(151.0, 0.04, 0.0), Vector3(18.0, 0.12, 310.0), Color(0.015, 0.12, 0.2), false, true)
    _make_box(self, Vector3(139.0, 0.12, 0.0), Vector3(5.0, 0.24, 292.0), Color(0.18, 0.22, 0.27), true)
    _make_box(self, Vector3(135.9, 0.52, 0.0), Vector3(0.22, 0.8, 292.0), Color(0.08, 0.78, 0.92), false, true)
    for pier_index in range(3):
        var pier_z := -96.0 + float(pier_index) * 96.0
        _make_box(self, Vector3(148.0, 0.08, pier_z), Vector3(20.0, 0.2, 9.0), Color(0.16, 0.2, 0.27), true)
        _make_box(self, Vector3(157.0, 0.42, pier_z), Vector3(0.22, 0.7, 8.6), Color(1.0, 0.36, 0.16), false, true)
        _make_label("FLOODLINE PIER " + str(pier_index + 1), Vector3(148.0, 3.0, pier_z), Color(0.2, 0.88, 1.0))
        for lamp_side in [-1.0, 1.0]:
            _make_box(self, Vector3(144.0, 2.4, pier_z + lamp_side * 3.2), Vector3(0.16, 4.8, 0.16), Color(0.16, 0.2, 0.3))
            _make_box(self, Vector3(144.0, 4.85, pier_z + lamp_side * 3.2), Vector3(0.72, 0.12, 0.72), Color(0.08, 0.82, 1.0), false, true)
    # West Greenway gives the opposite edge a quieter pedestrian route.
    _make_box(self, Vector3(-140.0, 0.08, 0.0), Vector3(8.0, 0.18, 286.0), Color(0.08, 0.19, 0.16), true)
    for grove_index in range(15):
        var grove_z := -126.0 + float(grove_index) * 18.0
        for side in [-1.0, 1.0]:
            var tree_x := -142.0 + side * 2.4
            var trunk := MeshInstance3D.new()
            var trunk_mesh := CylinderMesh.new()
            trunk_mesh.top_radius = 0.16
            trunk_mesh.bottom_radius = 0.24
            trunk_mesh.height = 2.6
            trunk.mesh = trunk_mesh
            trunk.material_override = _material(Color(0.24, 0.14, 0.1))
            trunk.position = Vector3(tree_x, 1.3, grove_z)
            add_child(trunk)
            var crown := MeshInstance3D.new()
            var crown_mesh := SphereMesh.new()
            crown_mesh.radius = 1.0
            crown_mesh.height = 2.0
            crown.mesh = crown_mesh
            crown.material_override = _material(Color(0.08, 0.38, 0.25), true)
            crown.position = Vector3(tree_x, 3.0, grove_z)
            add_child(crown)
    for rest_z in [-108.0, -36.0, 36.0, 108.0]:
        _make_box(self, Vector3(-140.0, 0.52, rest_z), Vector3(2.4, 0.14, 0.62), Color(0.2, 0.24, 0.3))
        _make_box(self, Vector3(-140.0, 0.9, rest_z - 0.24), Vector3(2.4, 0.72, 0.12), Color(0.14, 0.19, 0.24))
    _make_label("EASTERN FLOODLINE • BOARDWALK", Vector3(139.0, 5.0, -140.0), Color(0.12, 0.86, 1.0))
    _make_label("WEST GREENWAY • PUBLIC PARK", Vector3(-140.0, 5.0, -140.0), Color(0.24, 1.0, 0.58))


func _build_neon_commons() -> void:
    # A public recreation hub between the central districts and waterfront.
    _make_box(self, Vector3(104.0, 0.06, 108.0), Vector3(48.0, 0.18, 38.0), Color(0.11, 0.13, 0.19), true)
    # Two marked streetball courts.
    for court_x in [92.0, 116.0]:
        _make_box(self, Vector3(court_x, 0.17, 108.0), Vector3(19.0, 0.08, 27.0), Color(0.12, 0.19, 0.25), false)
        for edge_x in [-9.2, 9.2]:
            _make_box(self, Vector3(court_x + edge_x, 0.23, 108.0), Vector3(0.12, 0.035, 26.0), Color(0.12, 0.86, 1.0), false, true)
        for edge_z in [-13.0, 13.0]:
            _make_box(self, Vector3(court_x, 0.23, 108.0 + edge_z), Vector3(18.4, 0.035, 0.12), Color(0.12, 0.86, 1.0), false, true)
        _make_box(self, Vector3(court_x, 0.23, 108.0), Vector3(0.12, 0.035, 26.0), Color(0.8, 0.86, 0.94), false)
        for hoop_z in [-11.0, 11.0]:
            _make_box(self, Vector3(court_x, 2.0, 108.0 + hoop_z), Vector3(0.16, 4.0, 0.16), Color(0.2, 0.24, 0.3))
            _make_box(self, Vector3(court_x, 3.8, 108.0 + hoop_z * 0.82), Vector3(1.6, 1.0, 0.12), Color(0.16, 0.82, 1.0), false, true)
            _make_box(self, Vector3(court_x, 3.15, 108.0 + hoop_z * 0.72), Vector3(0.9, 0.08, 0.9), Color(1.0, 0.42, 0.12), false, true)
    # Skate plaza: low, collision-enabled ramps and grindable-looking rails.
    _make_box(self, Vector3(104.0, 0.42, 91.0), Vector3(15.0, 0.72, 5.0), Color(0.22, 0.25, 0.31), true)
    _make_box(self, Vector3(104.0, 0.92, 91.0), Vector3(0.16, 0.12, 5.2), Color(0.12, 0.86, 1.0), false, true)
    _make_box(self, Vector3(104.0, 0.75, 125.0), Vector3(10.0, 1.2, 4.0), Color(0.19, 0.22, 0.28), true)
    _make_box(self, Vector3(104.0, 1.42, 125.0), Vector3(0.16, 0.12, 4.2), Color(1.0, 0.32, 0.16), false, true)
    for rail_z in [96.0, 120.0]:
        _make_box(self, Vector3(126.0, 0.72, rail_z), Vector3(0.12, 1.4, 8.0), Color(0.58, 0.68, 0.78), false, true)
    # Seating, planters and lighting make the plaza feel occupied after dark.
    for seat_z in [94.0, 122.0]:
        _make_box(self, Vector3(82.0, 0.52, seat_z), Vector3(5.0, 0.18, 1.0), Color(0.2, 0.24, 0.3))
        _make_box(self, Vector3(82.0, 0.88, seat_z - 0.38), Vector3(5.0, 0.62, 0.14), Color(0.13, 0.18, 0.24))
    for lamp_x in [84.0, 104.0, 124.0]:
        _make_box(self, Vector3(lamp_x, 3.0, 108.0), Vector3(0.16, 6.0, 0.16), Color(0.18, 0.22, 0.3))
        _make_box(self, Vector3(lamp_x, 6.1, 108.0), Vector3(1.0, 0.14, 1.0), Color(0.14, 0.72, 1.0), false, true)
    _make_label("NEON COMMONS • STREETBALL + SKATE PLAZA", Vector3(104.0, 8.0, 88.0), Color(0.16, 0.88, 1.0))

func _build_event_venues() -> void:
    var clubs: Array[Dictionary] = [
        {"name": "VOLT UNDERGROUND", "position": Vector3(-138.0, 0.0, -112.0), "accent": Color(0.12, 0.82, 1.0)},
        {"name": "SILK DISTRICT SOCIAL", "position": Vector3(-138.0, 0.0, 112.0), "accent": Color(1.0, 0.28, 0.58)}
    ]
    for club in clubs:
        var point: Vector3 = club["position"]
        var accent: Color = club["accent"]
        _make_box(self, point + Vector3(0.0, 4.0, 0.0), Vector3(25.0, 8.0, 19.0), Color(0.025, 0.035, 0.075), false)
        _make_box(self, point + Vector3(0.0, 8.12, 0.0), Vector3(25.5, 0.18, 19.5), accent, false, true)
        _make_box(self, point + Vector3(0.0, 1.8, 9.58), Vector3(8.0, 3.6, 0.18), accent, false, true)
        _make_label(str(club["name"]) + "\nNIGHTLIFE • INTERACT TO ENTER", point + Vector3(0.0, 10.0, 0.0), accent)
        for sign_x in [-8.0, 0.0, 8.0]:
            _make_box(self, point + Vector3(sign_x, 5.8, 9.72), Vector3(3.0, 0.22, 0.12), accent, false, true)
    var stadiums: Array[Dictionary] = [
        {"name": "AFTERGLOW MEGADOME", "position": Vector3(22.0, 0.0, 142.0), "accent": Color(0.12, 0.82, 1.0)},
        {"name": "CROWNLINE FESTIVAL PARK", "position": Vector3(-72.0, 0.0, 142.0), "accent": Color(1.0, 0.48, 0.16)}
    ]
    for venue in stadiums:
        var point: Vector3 = venue["position"]
        var accent: Color = venue["accent"]
        _make_box(self, point + Vector3(0.0, 0.7, 0.0), Vector3(72.0, 1.4, 58.0), Color(0.035, 0.05, 0.075), false)
        _make_box(self, point + Vector3(0.0, 0.78, 0.0), Vector3(38.0, 0.12, 27.0), Color(0.08, 0.19, 0.16), false, true)
        for side in [-1.0, 1.0]:
            for tier in range(4):
                var tier_y := 2.0 + float(tier) * 1.15
                var tier_x := side * (24.0 + float(tier) * 2.0)
                _make_box(self, point + Vector3(tier_x, tier_y, 0.0), Vector3(8.0, 0.7, 48.0), accent.darkened(0.25 + float(tier) * 0.08), false, true)
        for end_z in [-24.0, 24.0]:
            _make_box(self, point + Vector3(0.0, 4.0, end_z), Vector3(46.0, 0.55, 4.0), accent, false, true)
        _make_box(self, point + Vector3(0.0, 9.0, -27.0), Vector3(22.0, 5.0, 0.8), Color(0.015, 0.025, 0.045), false, true)
        _make_label(str(venue["name"]) + "\nLIVE SPORTS • CONCERTS • CITY EVENTS", point + Vector3(0.0, 13.0, -29.0), accent)
        for corner_x in [-32.0, 32.0]:
            for corner_z in [-25.0, 25.0]:
                _make_box(self, point + Vector3(corner_x, 8.0, corner_z), Vector3(0.55, 16.0, 0.55), accent, false, true)

func _build_casino_exterior() -> void:
    var point := Vector3(72.0, 0.0, -142.0)
    var gold := Color(1.0, 0.62, 0.16)
    var violet := Color(0.48, 0.2, 0.95)
    _make_box(self, point + Vector3(0.0, 6.0, 0.0), Vector3(34.0, 12.0, 25.0), Color(0.025, 0.02, 0.055), false)
    _make_box(self, point + Vector3(0.0, 12.15, 0.0), Vector3(35.0, 0.25, 26.0), gold, false, true)
    _make_box(self, point + Vector3(0.0, 4.0, 12.58), Vector3(12.0, 8.0, 0.18), violet, false, true)
    for pillar_x in [-14.0, 14.0]:
        _make_box(self, point + Vector3(pillar_x, 5.0, 12.0), Vector3(1.2, 10.0, 1.2), gold, false, true)
    _make_box(self, point + Vector3(0.0, 9.0, 12.8), Vector3(22.0, 2.2, 0.35), gold, false, true)
    _make_label("THE HOUSE OF NEON\nCASINO • TABLES • SLOTS • LOUNGE", point + Vector3(0.0, 15.0, 0.0), gold)
    for light_x in [-11.0, -5.5, 0.0, 5.5, 11.0]:
        _make_box(self, point + Vector3(light_x, 1.0, 13.0), Vector3(0.35, 2.0, 0.25), violet, false, true)

func _build_strip_club_exterior() -> void:
    var point := Vector3(138.0, 0.0, -18.0)
    var magenta := Color(1.0, 0.12, 0.48)
    var cyan := Color(0.08, 0.86, 1.0)
    _make_box(self, point + Vector3(0.0, 7.0, 0.0), Vector3(48.0, 14.0, 34.0), Color(0.025, 0.018, 0.045), false)
    _make_box(self, point + Vector3(0.0, 14.15, 0.0), Vector3(49.0, 0.3, 35.0), magenta, false, true)
    _make_box(self, point + Vector3(0.0, 5.0, 17.1), Vector3(22.0, 10.0, 0.25), cyan, false, true)
    for x in [-20.0, 20.0]:
        _make_box(self, point + Vector3(x, 6.0, 16.8), Vector3(1.5, 12.0, 1.5), magenta, false, true)
    _make_box(self, point + Vector3(0.0, 11.0, 17.4), Vector3(30.0, 2.4, 0.4), magenta, false, true)
    _make_label("THE VELVET CIRCUIT\n21+ NIGHTLIFE • LIVE SHOWS • VIP LOUNGE", point + Vector3(0.0, 17.0, 0.0), magenta)
    for x in [-16.0, -8.0, 0.0, 8.0, 16.0]:
        _make_box(self, point + Vector3(x, 1.4, 17.5), Vector3(0.45, 2.8, 0.3), cyan, false, true)

func _build_afterglow_hotel_exterior() -> void:
    var point := Vector3(-72.0, 0.0, -142.0)
    var gold := Color(1.0, 0.72, 0.28)
    var cyan := Color(0.08, 0.82, 1.0)
    var shell := _make_box(self, point + Vector3(0.0, 12.0, 0.0), Vector3(54.0, 24.0, 38.0), Color(0.035, 0.055, 0.105), true)
    _make_box(shell, Vector3(0.0, 12.2, 0.0), Vector3(55.0, 0.3, 39.0), gold, false, true)
    _make_box(shell, Vector3(0.0, 2.2, 19.2), Vector3(18.0, 4.4, 0.3), cyan, false, true)
    _make_box(shell, Vector3(-19.0, 12.0, 0.0), Vector3(0.18, 21.0, 0.18), gold, false, true)
    _make_box(shell, Vector3(19.0, 12.0, 0.0), Vector3(0.18, 21.0, 0.18), gold, false, true)
    for floor_index in range(1, 6):
        var y := float(floor_index) * 3.5
        _make_box(shell, Vector3(0.0, y, 19.25), Vector3(42.0, 0.12, 0.12), cyan if floor_index % 2 == 0 else gold, false, true)
    _make_box(self, point + Vector3(0.0, 24.3, 0.0), Vector3(38.0, 0.45, 27.0), gold, false, true)
    _make_box(self, point + Vector3(0.0, 24.55, 0.0), Vector3(22.0, 0.12, 15.0), Color(0.05, 0.35, 0.52), false, true)
    _make_label("AFTERGLOW GRAND HOTEL\nLUXURY • SKY POOL • CITY VIEWS", point + Vector3(0.0, 29.0, 0.0), gold)
    for x in [-23.0, 23.0]:
        _make_box(self, point + Vector3(x, 3.0, 20.0), Vector3(1.2, 6.0, 0.8), gold, false, true)

func _build_mirage_spa_exterior() -> void:
    var point := Vector3(-138.0, 0.0, -18.0)
    var teal := Color(0.12, 0.88, 0.78)
    var violet := Color(0.42, 0.3, 0.92)
    var shell := _make_box(self, point + Vector3(0.0, 5.5, 0.0), Vector3(34.0, 11.0, 23.0), Color(0.025, 0.055, 0.075), true)
    _make_box(shell, Vector3(0.0, 5.7, 11.7), Vector3(28.0, 0.22, 0.2), teal, false, true)
    _make_box(shell, Vector3(0.0, 10.9, 0.0), Vector3(35.0, 0.25, 24.0), violet, false, true)
    for x in [-14.0, 14.0]:
        _make_box(shell, Vector3(x, 3.0, 11.6), Vector3(0.55, 6.0, 0.55), teal, false, true)
    _make_box(shell, Vector3(0.0, 3.0, 11.75), Vector3(10.0, 5.5, 0.18), violet, false, true)
    _make_label("MIRAGE WELLNESS & MASSAGE\nSPA • BODYWORK • RECOVERY", point + Vector3(0.0, 14.0, 0.0), teal)
    _make_box(self, point + Vector3(0.0, 0.08, 18.0), Vector3(25.0, 0.16, 8.0), Color(0.035, 0.09, 0.11), false, true)
    for x in [-10.0, 10.0]:
        _make_box(self, point + Vector3(x, 0.8, 18.0), Vector3(0.55, 1.6, 0.55), teal, false, true)

func _build_residential_and_civic_exteriors() -> void:
    # Three distinct, enterable locations extend the residential and civic map.
    var home := Vector3(145.0, 0.0, 72.0)
    var den := Vector3(-145.0, 0.0, 72.0)
    var jail := Vector3(0.0, 0.0, -154.0)
    var warm := Color(1.0, 0.68, 0.34)
    var red := Color(1.0, 0.16, 0.22)
    var blue := Color(0.12, 0.68, 1.0)
    _make_box(self, home + Vector3(0.0, 4.0, 0.0), Vector3(23.0, 8.0, 19.0), Color(0.12, 0.13, 0.16), true)
    _make_box(self, home + Vector3(0.0, 8.1, 0.0), Vector3(24.0, 0.35, 20.0), warm, false, true)
    _make_box(self, home + Vector3(0.0, 1.45, 9.58), Vector3(4.0, 2.9, 0.18), Color(0.32, 0.2, 0.12), false, true)
    _make_box(self, home + Vector3(-7.0, 3.0, 9.65), Vector3(3.0, 2.2, 0.12), Color(0.08, 0.18, 0.24), false, true)
    _make_box(self, home + Vector3(7.0, 3.0, 9.65), Vector3(3.0, 2.2, 0.12), Color(0.08, 0.18, 0.24), false, true)
    _make_label("AFTERGLOW RESIDENCE\nPRIVATE HOME", home + Vector3(0.0, 10.0, 0.0), warm)
    for x in [-11.0, 11.0]:
        _make_box(self, home + Vector3(x, 1.0, 13.0), Vector3(0.8, 2.0, 0.8), Color(0.12, 0.38, 0.2), false, true)
    _make_box(self, den + Vector3(0.0, 3.5, 0.0), Vector3(25.0, 7.0, 20.0), Color(0.055, 0.045, 0.055), true)
    _make_box(self, den + Vector3(0.0, 7.1, 0.0), Vector3(26.0, 0.25, 21.0), red, false, true)
    _make_box(self, den + Vector3(0.0, 1.4, 10.1), Vector3(4.0, 2.8, 0.18), Color(0.16, 0.07, 0.08), false, true)
    _make_box(self, den + Vector3(-8.0, 2.6, 10.1), Vector3(3.2, 2.0, 0.12), Color(0.09, 0.11, 0.13), false, true)
    _make_label("THE REDLINE SAFE DEN\nGANG HIDEOUT • RESTRICTED", den + Vector3(0.0, 9.0, 0.0), red)
    for x in [-12.0, 12.0]:
        _make_box(self, den + Vector3(x, 1.0, 12.0), Vector3(0.55, 2.0, 0.55), red, false, true)
    _make_box(self, jail + Vector3(0.0, 6.0, 0.0), Vector3(43.0, 12.0, 27.0), Color(0.09, 0.12, 0.16), true)
    _make_box(self, jail + Vector3(0.0, 12.1, 0.0), Vector3(44.0, 0.3, 28.0), blue, false, true)
    _make_box(self, jail + Vector3(0.0, 2.0, 13.6), Vector3(9.0, 4.0, 0.2), blue, false, true)
    for x in [-19.0, 19.0]:
        _make_box(self, jail + Vector3(x, 3.0, 0.0), Vector3(0.5, 6.0, 27.0), blue, false, true)
    _make_label("AFTERGLOW CORRECTIONAL\nDETENTION & BOOKING", jail + Vector3(0.0, 14.0, 0.0), blue)

func _build_eclipse_house_exterior() -> void:
    var center := Vector3(92.0, 0.0, 78.0)
    var crimson := Color(0.95, 0.12, 0.34)
    var gold := Color(1.0, 0.68, 0.28)
    _make_box(self, center + Vector3(0.0, 5.0, 0.0), Vector3(32.0, 10.0, 24.0), Color(0.055, 0.035, 0.065), true)
    _make_box(self, center + Vector3(0.0, 10.1, 0.0), Vector3(34.0, 0.28, 26.0), crimson, false, true)
    _make_box(self, center + Vector3(0.0, 3.8, 12.15), Vector3(25.0, 0.3, 0.25), gold, false, true)
    for x in [-13.0, -8.0, 8.0, 13.0]:
        _make_box(self, center + Vector3(x, 3.0, 12.0), Vector3(0.55, 6.0, 0.55), crimson, false, true)
    _make_box(self, center + Vector3(0.0, 2.0, 12.25), Vector3(6.0, 4.0, 0.2), Color(0.16, 0.06, 0.1), false, true)
    _make_label("ECLIPSE HOUSE\nADULT HOSPITALITY • 21+", center + Vector3(0.0, 13.0, 0.0), gold)
    _make_box(self, center + Vector3(0.0, 0.08, 20.0), Vector3(28.0, 0.16, 10.0), Color(0.035, 0.045, 0.065), false, true)
    for x in [-12.0, 12.0]:
        _make_box(self, center + Vector3(x, 0.75, 20.0), Vector3(0.55, 1.5, 0.55), gold, false, true)

func _build_nightlife_valet_district() -> void:
    # A connected premium arrival experience outside the hotel, casino and club.
    var sites := [
        {"name": "GRAND HOTEL VALET", "center": Vector3(-72.0, 0.0, -112.0), "accent": Color(1.0, 0.72, 0.28)},
        {"name": "HOUSE OF NEON VIP DROP-OFF", "center": Vector3(72.0, 0.0, -112.0), "accent": Color(0.55, 0.28, 1.0)},
        {"name": "VELVET CIRCUIT VIP ARRIVAL", "center": Vector3(138.0, 0.0, 12.0), "accent": Color(1.0, 0.16, 0.52)}
    ]
    for site in sites:
        var center: Vector3 = site["center"]
        var accent: Color = site["accent"]
        _make_box(self, center + Vector3(0.0, 0.08, 0.0), Vector3(30.0, 0.16, 18.0), Color(0.035, 0.055, 0.085), true)
        _make_box(self, center + Vector3(0.0, 4.2, -5.5), Vector3(24.0, 0.35, 5.0), accent, false, true)
        for pillar_x in [-10.5, 10.5]:
            _make_box(self, center + Vector3(pillar_x, 2.0, -5.5), Vector3(0.65, 4.0, 0.65), accent, false, true)
        _make_box(self, center + Vector3(0.0, 0.16, 5.0), Vector3(22.0, 0.12, 0.22), accent, false, true)
        _make_label(str(site["name"]), center + Vector3(0.0, 5.2, -5.5), accent)
        for bollard_x in [-13.0, -7.0, 7.0, 13.0]:
            _make_box(self, center + Vector3(bollard_x, 0.55, 6.0), Vector3(0.42, 1.1, 0.42), accent, true, true)
        for planter_x in [-12.0, 12.0]:
            _make_box(self, center + Vector3(planter_x, 0.4, 10.0), Vector3(4.0, 0.8, 2.0), Color(0.07, 0.16, 0.12), true)
            _make_box(self, center + Vector3(planter_x, 1.2, 10.0), Vector3(2.6, 1.2, 1.2), Color(0.12, 0.42, 0.24), false, true)

func _build_food_stands() -> void:
    # Small independent street vendors distributed across the districts.
    food_stands = [
        {"name": "MAYA'S NOODLE CART", "position": Vector3(-34.0, 0.0, -18.0), "accent": Color(1.0, 0.38, 0.12), "meal": "CHILI NOODLE BOWL", "price": 35, "heal": 15},
        {"name": "NIGHT OWL TACOS", "position": Vector3(34.0, 0.0, -18.0), "accent": Color(0.95, 0.2, 0.42), "meal": "STREET TACO PLATE", "price": 40, "heal": 18},
        {"name": "HARBOR GRILL", "position": Vector3(34.0, 0.0, 52.0), "accent": Color(0.15, 0.82, 0.72), "meal": "GRILLED FISH BOX", "price": 55, "heal": 25},
        {"name": "FOUNDRY SKEWER STOP", "position": Vector3(-34.0, 0.0, 52.0), "accent": Color(1.0, 0.58, 0.16), "meal": "EMBER CHICKEN SKEWERS", "price": 45, "heal": 22},
        {"name": "GREENWAY JUICE BAR", "position": Vector3(-126.0, 0.0, 28.0), "accent": Color(0.28, 0.92, 0.48), "meal": "FRESH ENERGY JUICE", "price": 30, "heal": 12},
        {"name": "FLOODLINE DUMPLINGS", "position": Vector3(126.0, 0.0, -48.0), "accent": Color(0.88, 0.62, 1.0), "meal": "STEAMED DUMPLING BOX", "price": 40, "heal": 18}
    ]
    for stand in food_stands:
        var center: Vector3 = stand["position"]
        var accent: Color = stand["accent"]
        _make_box(self, center + Vector3(0.0, 1.25, 0.0), Vector3(5.8, 2.5, 3.2), Color(0.035, 0.055, 0.085), true)
        _make_box(self, center + Vector3(0.0, 2.62, 0.0), Vector3(6.4, 0.22, 3.8), accent, false, true)
        _make_box(self, center + Vector3(0.0, 1.05, 1.72), Vector3(5.2, 0.22, 0.45), Color(0.28, 0.18, 0.12), false, true)
        for post_x in [-2.7, 2.7]:
            _make_box(self, center + Vector3(post_x, 1.25, 1.45), Vector3(0.14, 2.5, 0.14), accent, false, true)
        _make_box(self, center + Vector3(0.0, 2.0, -1.65), Vector3(4.8, 0.85, 0.12), Color(0.025, 0.08, 0.12), false, true)
        _make_label(str(stand["name"]), center + Vector3(0.0, 4.0, -1.7), accent)
        _make_label(str(stand["meal"]) + " • " + str(stand["price"]) + " CREDITS", center + Vector3(0.0, 3.2, 2.0), Color(1.0, 0.9, 0.68))
        for stool_x in [-3.8, 3.8]:
            _make_box(self, center + Vector3(stool_x, 0.48, 3.1), Vector3(0.8, 0.16, 0.8), Color(0.16, 0.2, 0.27), false, true)
            _make_box(self, center + Vector3(stool_x, 0.23, 3.1), Vector3(0.12, 0.46, 0.12), Color(0.24, 0.28, 0.34), false, true)
    _make_label("AFTERGLOW STREET FOOD • SIX LOCAL VENDORS", Vector3(0.0, 5.0, 2.0), Color(1.0, 0.72, 0.32))

func _buy_nearby_street_food() -> bool:
    if not is_instance_valid(player) or not is_instance_valid(services):
        return false
    for stand in food_stands:
        var center: Vector3 = stand["position"]
        if player.global_position.distance_to(center) <= 6.5:
            var meal_name := str(stand["meal"])
            var cost := int(stand["price"])
            if not bool(services.call("spend_credits", cost, meal_name)):
                return true
            var old_health := float(services.get("health"))
            var max_health := float(services.get("max_health"))
            var restored := minf(float(stand["heal"]), max_health - old_health)
            services.set("health", old_health + restored)
            services.call("add_experience", 5)
            services.call("change_faction_reputation", "City Services", 1)
            _set_status(str(stand["name"]) + " • " + meal_name + " SERVED • HEALTH +" + str(roundi(restored)) + " • +5 XP • -" + str(cost) + " CREDITS.")
            return true
    return false

func _build_transit_network() -> void:
    # CITY LINK connects the starter avenues and all six district gateways.
    transit_stops = [
        {"name": "CENTRAL EXCHANGE", "position": Vector3(-15.0, 0.0, -34.0)},
        {"name": "SOUTH ARCADE", "position": Vector3(15.0, 0.0, 34.0)},
        {"name": "NEON MARKET", "position": Vector3(-58.0, 0.0, -58.0)},
        {"name": "GLASSLINE", "position": Vector3(58.0, 0.0, -58.0)},
        {"name": "FOUNDRY ROW", "position": Vector3(-58.0, 0.0, 58.0)},
        {"name": "HARBOR CIRCUIT", "position": Vector3(58.0, 0.0, 58.0)},
        {"name": "OLD QUARTER", "position": Vector3(0.0, 0.0, -82.0)},
        {"name": "SKYGARDEN", "position": Vector3(0.0, 0.0, 82.0)},
        {"name": "PIXEL PALACE", "position": Vector3(-120.0, 0.0, -90.0)},
        {"name": "AFTERHOURS", "position": Vector3(120.0, 0.0, -90.0)},
        {"name": "TURBO WORKS", "position": Vector3(-120.0, 0.0, 90.0)},
        {"name": "NIGHT MARKET HALL", "position": Vector3(120.0, 0.0, 90.0)},
        {"name": "FUTURE FORMS", "position": Vector3(-90.0, 0.0, 0.0)},
        {"name": "SKYLINE ROOFTOP", "position": Vector3(90.0, 0.0, 0.0)},
        {"name": "FLOODLINE PIER", "position": Vector3(139.0, 0.0, 0.0)},
        {"name": "MOTOR EXCHANGE", "position": Vector3(-124.0, 0.0, -31.0)},
        {"name": "AFTERGLOW MARINA", "position": Vector3(126.0, 0.0, 72.0)},
        {"name": "AZURE CROWN ESTATE", "position": Vector3(190.0, 0.0, -28.0)},
        {"name": "PALM REGALIA MANSION", "position": Vector3(238.0, 0.0, 38.0)},
        {"name": "NEPTUNE PEARL PALACE", "position": Vector3(190.0, 0.0, 112.0)},
        {"name": "WEST GREENWAY", "position": Vector3(-140.0, 0.0, 0.0)},
        {"name": "MIRAGE WELLNESS SPA", "position": Vector3(-138.0, 0.0, -38.0)},
        {"name": "NEON COMMONS", "position": Vector3(104.0, 0.0, 108.0)},
        {"name": "VOLT UNDERGROUND", "position": Vector3(-138.0, 0.0, -100.0)},
        {"name": "SILK DISTRICT", "position": Vector3(-138.0, 0.0, 100.0)},
        {"name": "AFTERGLOW MEGADOME", "position": Vector3(22.0, 0.0, 112.0)},
        {"name": "CROWNLINE FESTIVAL PARK", "position": Vector3(-72.0, 0.0, 112.0)},
        {"name": "HOUSE OF NEON CASINO", "position": Vector3(72.0, 0.0, -112.0)},
        {"name": "VELVET CIRCUIT", "position": Vector3(138.0, 0.0, -18.0)},
        {"name": "AFTERGLOW GRAND HOTEL", "position": Vector3(-72.0, 0.0, -142.0)},
        {"name": "RESIDENTIAL BLOCK", "position": Vector3(145.0, 0.0, 48.0)},
        {"name": "REDLINE SAFE DEN", "position": Vector3(-145.0, 0.0, 48.0)},
        {"name": "CORRECTIONAL FACILITY", "position": Vector3(0.0, 0.0, -128.0)},
        {"name": "ECLIPSE HOUSE", "position": Vector3(92.0, 0.0, 105.0)},
        {"name": "MAYA NOODLE CART", "position": Vector3(-34.0, 0.0, -18.0)},
        {"name": "NIGHT OWL TACOS", "position": Vector3(34.0, 0.0, -18.0)},
        {"name": "HARBOR GRILL", "position": Vector3(34.0, 0.0, 52.0)},
        {"name": "FOUNDRY SKEWER STOP", "position": Vector3(-34.0, 0.0, 52.0)},
        {"name": "GREENWAY JUICE BAR", "position": Vector3(-126.0, 0.0, 28.0)},
        {"name": "FLOODLINE DUMPLINGS", "position": Vector3(126.0, 0.0, -48.0)}
    ]
    for stop in transit_stops:
        var stop_position: Vector3 = stop["position"]
        _make_box(self, stop_position + Vector3(0.0, 0.12, 0.0), Vector3(3.4, 0.22, 3.4), Color(0.025, 0.12, 0.19), false, true)
        _make_box(self, stop_position + Vector3(0.0, 1.35, 0.0), Vector3(0.18, 2.7, 0.18), Color(0.12, 0.2, 0.3))
        _make_box(self, stop_position + Vector3(0.0, 2.75, 0.0), Vector3(1.2, 0.18, 0.18), Color(0.08, 0.82, 1.0), false, true)
        _make_label("CITY LINK\\n" + str(stop["name"]), stop_position + Vector3(0.0, 3.8, 0.0), Color(0.2, 0.9, 1.0))

func _offer_side_contract() -> bool:
    if not is_instance_valid(player) or not is_instance_valid(services):
        return false
    for contact_position in contact_positions:
        if player.global_position.distance_to(contact_position) <= 7.0:
            _set_status(str(services.call("accept_side_contract")))
            return true
    return false

func _use_transit_stop() -> bool:
    if not is_instance_valid(player) or transit_stops.is_empty():
        return false
    var nearest_index := -1
    var nearest_distance := 8.0
    for i in range(transit_stops.size()):
        var stop_position: Vector3 = transit_stops[i]["position"]
        var distance := player.global_position.distance_to(stop_position)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest_index = i
    if nearest_index < 0:
        return false
    if not is_instance_valid(transit_director):
        _set_status("CITY LINK OFFLINE • TRANSIT VEHICLE UNAVAILABLE.")
        return true
    transit_director.call("board_at_stop", nearest_index)
    return true

func _build_transit_director() -> void:
    transit_director = Node3D.new()
    transit_director.name = "TransitDirector"
    transit_director.set_script(load("res://scripts/transit_director.gd"))
    add_child(transit_director)
    transit_director.connect("transit_message", Callable(self, "_set_status"))
    transit_director.call("initialize", self, player, services, transit_stops)

func _build_districts() -> void:
    # Six readable district gateways give the starter city a clear sense of place.
    var districts: Array[Dictionary] = [
        {"name": "NEON MARKET", "position": Vector3(-58.0, 0.0, -58.0), "color": Color(1.0, 0.12, 0.52)},
        {"name": "GLASSLINE FINANCIAL", "position": Vector3(58.0, 0.0, -58.0), "color": Color(0.08, 0.82, 1.0)},
        {"name": "FOUNDRY ROW", "position": Vector3(-58.0, 0.0, 58.0), "color": Color(1.0, 0.58, 0.18)},
        {"name": "HARBOR CIRCUIT", "position": Vector3(58.0, 0.0, 58.0), "color": Color(0.18, 0.92, 0.58)},
        {"name": "OLD QUARTER", "position": Vector3(0.0, 0.0, -82.0), "color": Color(0.72, 0.48, 1.0)},
        {"name": "SKYGARDEN HEIGHTS", "position": Vector3(0.0, 0.0, 82.0), "color": Color(0.88, 0.9, 0.48)}
    ]
    for district in districts:
        var district_position: Vector3 = district["position"]
        var district_color: Color = district["color"]
        _make_box(self, district_position + Vector3(-2.0, 2.4, 0.0), Vector3(0.32, 4.8, 0.32), district_color, false, true)
        _make_box(self, district_position + Vector3(2.0, 2.4, 0.0), Vector3(0.32, 4.8, 0.32), district_color, false, true)
        _make_box(self, district_position + Vector3(0.0, 4.7, 0.0), Vector3(4.3, 0.28, 0.32), district_color, false, true)
        _make_label(str(district["name"]), district_position + Vector3(0.0, 5.8, 0.0), district_color)
        var control_label := Label3D.new()
        control_label.name = "TerritoryStatus_" + str(district["name"]).replace(" ", "")
        control_label.text = "CONTESTED • 0%"
        control_label.position = district_position + Vector3(0.0, 4.45, 0.0)
        control_label.font_size = 15
        control_label.outline_size = 5
        control_label.modulate = Color(1.0, 0.72, 0.24)
        add_child(control_label)
        district_control_labels.append(control_label)
        district_control_names.append({
            "NEON MARKET": "Neon Market", "GLASSLINE FINANCIAL": "Glassline Financial",
            "FOUNDRY ROW": "Foundry Row", "HARBOR CIRCUIT": "Harbor Circuit",
            "OLD QUARTER": "Old Quarter", "SKYGARDEN HEIGHTS": "Skygarden Heights"
        }.get(str(district["name"]), str(district["name"])))

func _build_district_life_spaces() -> void:
    # Each district gateway gets a small, readable public-space identity.
    var spaces: Array[Dictionary] = [
        {"name": "Neon Market", "center": Vector3(-58.0, 0.0, -58.0), "accent": Color(1.0, 0.12, 0.52), "kind": "market"},
        {"name": "Glassline Financial", "center": Vector3(58.0, 0.0, -58.0), "accent": Color(0.08, 0.82, 1.0), "kind": "plaza"},
        {"name": "Foundry Row", "center": Vector3(-58.0, 0.0, 58.0), "accent": Color(1.0, 0.58, 0.18), "kind": "industrial"},
        {"name": "Harbor Circuit", "center": Vector3(58.0, 0.0, 58.0), "accent": Color(0.18, 0.92, 0.58), "kind": "harbor"},
        {"name": "Old Quarter", "center": Vector3(0.0, 0.0, -82.0), "accent": Color(0.72, 0.48, 1.0), "kind": "cultural"},
        {"name": "Skygarden Heights", "center": Vector3(0.0, 0.0, 82.0), "accent": Color(0.88, 0.9, 0.48), "kind": "garden"}
    ]
    for space in spaces:
        var center: Vector3 = space["center"]
        var accent: Color = space["accent"]
        var plaza := Node3D.new()
        plaza.name = str(space["name"]).replace(" ", "") + "PublicSpace"
        plaza.position = center + Vector3(0.0, 0.08, 0.0)
        add_child(plaza)
        _make_box(plaza, center + Vector3(0.0, 0.025, 10.0) - plaza.position, Vector3(18.0, 0.08, 9.0), Color(0.055, 0.075, 0.105), false, true)
        for side in [-1.0, 1.0]:
            _make_box(plaza, Vector3(side * 6.0, 0.42, 10.0), Vector3(3.2, 0.72, 0.72), Color(0.12, 0.16, 0.22), false)
            _make_box(plaza, Vector3(side * 6.0, 0.82, 10.0), Vector3(3.0, 0.08, 0.58), accent, false, true)
            var planter := _make_box(plaza, Vector3(side * 7.0, 0.36, 4.0), Vector3(1.6, 0.7, 1.6), Color(0.08, 0.12, 0.14), false)
            _make_box(planter, Vector3(0.0, 0.62, 0.0), Vector3(1.2, 0.5, 1.2), Color(0.12, 0.42, 0.28), false, true)
        var kiosk := _make_box(plaza, Vector3(0.0, 1.15, 14.0), Vector3(2.8, 2.3, 1.8), Color(0.07, 0.1, 0.16), false)
        _make_box(kiosk, Vector3(0.0, 0.55, -0.94), Vector3(2.35, 0.55, 0.08), accent, false, true)
        _make_label(str(space["name"]).to_upper() + " • " + str(space["kind"]).to_upper(), center + Vector3(0.0, 3.1, 18.0), accent)

func _district_for_position(position: Vector3) -> String:
    var centers: Array[Dictionary] = [
        {"name": "Neon Market", "center": Vector2(-58.0, -58.0)},
        {"name": "Glassline Financial", "center": Vector2(58.0, -58.0)},
        {"name": "Foundry Row", "center": Vector2(-58.0, 58.0)},
        {"name": "Harbor Circuit", "center": Vector2(58.0, 58.0)},
        {"name": "Old Quarter", "center": Vector2(0.0, -82.0)},
        {"name": "Skygarden Heights", "center": Vector2(0.0, 82.0)}
    ]
    var nearest_name := "Neon Market"
    var nearest_distance := INF
    for entry in centers:
        var center: Vector2 = entry["center"]
        var distance := Vector2(position.x, position.z).distance_squared_to(center)
        if distance < nearest_distance:
            nearest_distance = distance
            nearest_name = str(entry["name"])
    return nearest_name

func _update_district_control_signs() -> void:
    if not is_instance_valid(services):
        return
    var influence: Dictionary = services.get("district_influence")
    for i in range(mini(district_control_labels.size(), district_control_names.size())):
        var label := district_control_labels[i]
        if not is_instance_valid(label):
            continue
        var district_name := district_control_names[i]
        var score := int(influence.get(district_name, 0))
        var tier := str(services.call("get_district_control_tier", district_name))
        label.text = tier + " • " + str(score) + "%"
        if tier == "SECURED" or tier == "PLAYER CONTROL":
            label.modulate = Color(0.2, 1.0, 0.58)
        elif tier == "GANG-DOMINATED":
            label.modulate = Color(1.0, 0.18, 0.2)
        elif tier == "COMMUNITY-BACKED":
            label.modulate = Color(0.2, 0.86, 1.0)
        else:
            label.modulate = Color(1.0, 0.72, 0.24)


    # Keep active residents aware of the control state in their own neighborhood.
    for citizen in citizens:
        if not is_instance_valid(citizen):
            continue
        var citizen_district := str(citizen.get("district_name"))
        var citizen_tier := str(services.call("get_district_control_tier", citizen_district))
        if citizen.has_method("update_district_control"):
            citizen.call("update_district_control", citizen_tier)
        var citizen_faction := str(citizen.get("faction"))
        if services.has_method("get_faction_tier") and citizen.has_method("update_faction_standing"):
            citizen.call("update_faction_standing", citizen_faction, str(services.call("get_faction_tier", citizen_faction)))

func _build_city_events() -> void:
    city_event_director = Node.new()
    city_event_director.name = "CityEventDirector"
    city_event_director.set_script(load("res://scripts/city_event_director.gd"))
    add_child(city_event_director)
    city_event_director.connect("event_changed", Callable(self, "_on_city_event_changed"))
    city_event_director.call("initialize", self)

func _on_city_event_changed(message: String) -> void:
    _set_status(message)

func _build_traffic() -> void:
    traffic_director = Node.new()
    traffic_director.name = "TrafficDirector"
    traffic_director.set_script(load("res://scripts/traffic_director.gd"))
    add_child(traffic_director)
    traffic_director.call("initialize", self)

func _build_weather() -> void:
    weather_director = Node.new()
    weather_director.name = "WeatherDirector"
    weather_director.set_script(load("res://scripts/weather_director.gd"))
    add_child(weather_director)
    weather_director.connect("weather_changed", Callable(self, "_on_weather_changed"))
    weather_director.call("initialize", self, city_environment, city_key_light, player)

func _on_weather_changed(message: String) -> void:
    _set_status(message)
    _update_weather_label()
    if is_instance_valid(weather_director):
        var condition := str(weather_director.call("get_weather_id"))
        for vehicle in vehicles:
            if is_instance_valid(vehicle):
                vehicle.call("set_surface_condition", condition)

func _update_weather_label() -> void:
    if weather_label == null or not is_instance_valid(weather_director):
        return
    weather_label.text = "WEATHER // " + str(weather_director.call("get_weather_label"))

func _build_outer_venues() -> void:
    # Six new destinations extend the city beyond the original central business district.
    var venues: Array[Dictionary] = [
        {"name": "PIXEL PALACE ARCADE", "location": "arcade", "position": Vector3(-120.0, 0.0, -112.0), "color": Color(0.95, 0.2, 0.72)},
        {"name": "AFTERHOURS CLUB", "location": "nightclub", "position": Vector3(120.0, 0.0, -112.0), "color": Color(0.68, 0.25, 1.0)},
        {"name": "TURBO WORKS GARAGE", "location": "garage", "position": Vector3(-120.0, 0.0, 112.0), "color": Color(1.0, 0.48, 0.12)},
        {"name": "NIGHT MARKET FOOD HALL", "location": "food_hall", "position": Vector3(120.0, 0.0, 112.0), "color": Color(1.0, 0.22, 0.38)},
        {"name": "FUTURE FORMS GALLERY", "location": "gallery", "position": Vector3(-112.0, 0.0, 0.0), "color": Color(0.12, 0.82, 1.0)},
        {"name": "SKYLINE ROOFTOP LOUNGE", "location": "rooftop", "position": Vector3(112.0, 0.0, 0.0), "color": Color(0.2, 0.95, 0.68)}
    ]
    for venue in venues:
        var point: Vector3 = venue["position"]
        var accent: Color = venue["color"]
        var building := _make_box(self, point + Vector3(0.0, 2.8, 0.0), Vector3(17.0, 5.6, 13.0), Color(0.035, 0.055, 0.09), true)
        _make_box(building, Vector3(0.0, 2.92, 0.0), Vector3(17.3, 0.18, 13.3), accent, false, true)
        _make_box(building, Vector3(0.0, -0.2, 6.58), Vector3(5.0, 2.4, 0.18), accent, false, true)
        _make_box(building, Vector3(-5.6, -0.2, 6.58), Vector3(0.18, 2.4, 0.18), accent, false, true)
        _make_box(building, Vector3(5.6, -0.2, 6.58), Vector3(0.18, 2.4, 0.18), accent, false, true)
        _make_label(str(venue["name"]) + "\nINTERACT TO ENTER", point + Vector3(0.0, 7.2, 0.0), accent)
        var plaza := _make_box(self, point + Vector3(0.0, 0.06, 10.0), Vector3(22.0, 0.12, 7.0), Color(0.05, 0.07, 0.1), false, true)
        for side in [-1.0, 1.0]:
            _make_box(plaza, Vector3(side * 8.0, 0.8, 0.0), Vector3(0.7, 1.6, 0.7), accent, false, true)

func _build_landmarks() -> void:
    _make_box(self, Vector3(-24.0, 2.0, -28.0), Vector3(12.0, 4.0, 9.0), Color(0.09, 0.035, 0.12), false)
    _make_box(self, Vector3(-24.0, 4.1, -28.0), Vector3(12.3, 0.18, 9.3), Color(1.0, 0.08, 0.5), false, true)
    _make_label("THREADS OF TOMORROW\nCLOTHING BOUTIQUE", Vector3(-24.0, 6.0, -28.0), Color(1.0, 0.3, 0.72))
    _make_box(self, Vector3(25.0, 2.0, -28.0), Vector3(12.0, 4.0, 9.0), Color(0.025, 0.075, 0.12), false)
    _make_box(self, Vector3(25.0, 4.1, -28.0), Vector3(12.3, 0.18, 9.3), Color(0.05, 0.82, 1.0), false, true)
    _make_label("NOVA FORGE\nTECH STORE", Vector3(25.0, 6.0, -28.0), Color(0.25, 0.9, 1.0))
    _make_box(self, mission_position + Vector3(0.0, 0.25, 0.0), Vector3(2.4, 0.5, 2.4), Color(0.1, 0.85, 1.0), false, true)
    _make_label("OPENING JOB\nMEET YOUR FIXER", mission_position + Vector3(0.0, 3.0, 0.0), Color(0.2, 0.9, 1.0))
    for i in range(contact_positions.size()):
        var contact_color := Color(1.0, 0.3, 0.55) if i == 0 else Color(0.5, 0.75, 1.0)
        _make_box(self, contact_positions[i] + Vector3(0.0, 0.9, 0.0), Vector3(0.9, 1.8, 0.9), contact_color, false, true)
        _make_label("CITY CONTACT", contact_positions[i] + Vector3(0.0, 2.2, 0.0), contact_color)
    _make_box(self, black_market_position + Vector3(0.0, 1.0, 0.0), Vector3(3.0, 2.0, 3.0), Color(0.12, 0.035, 0.16), false, true)
    _make_label("UNDERGROUND EXCHANGE • BLACK MARKET", black_market_position + Vector3(0.0, 3.0, 0.0), Color(1.0, 0.18, 0.42))
    _make_box(self, clinic_position + Vector3(0.0, 1.0, 0.0), Vector3(5.0, 2.0, 4.0), Color(0.035, 0.13, 0.16), false, true)
    _make_label("AFTERGLOW CLINIC • RECOVERY", clinic_position + Vector3(0.0, 3.0, 0.0), Color(0.2, 1.0, 0.75))
    _make_box(self, safehouse_position + Vector3(0.0, 1.5, 0.0), Vector3(7.0, 3.0, 6.0), Color(0.025, 0.12, 0.13), false)
    _make_box(self, safehouse_position + Vector3(0.0, 3.05, 0.0), Vector3(7.3, 0.12, 6.3), Color(0.12, 0.92, 0.72), false, true)
    _make_label("PLAYER SAFEHOUSE • KEY REQUIRED", safehouse_position + Vector3(0.0, 4.0, 0.0), Color(0.12, 0.98, 0.76))
    _make_box(self, Vector3(0.0, 1.0, 44.0), Vector3(5.0, 2.0, 4.0), Color(0.14, 0.09, 0.035), false, true)
    _make_label("SIX DISCIPLINES DOJO • TRAINING", Vector3(0.0, 3.0, 44.0), Color(1.0, 0.7, 0.2))
    _create_wanted_billboard(Vector3(-69.0, 6.0, -62.5))
    _create_wanted_billboard(Vector3(69.0, 6.0, 62.5))
    _create_wanted_billboard(Vector3(62.5, 6.0, -69.0))

func _create_wanted_billboard(position: Vector3) -> void:
    _make_box(self, position, Vector3(9.0, 5.0, 0.35), Color(0.015, 0.025, 0.055), false, true)
    var screen := Label3D.new()
    screen.text = "AFTERGLOW CITY NETWORK\\nALL DISTRICTS CLEAR"
    screen.position = position + Vector3(0.0, 0.0, -0.24)
    screen.font_size = 30
    screen.modulate = Color(0.15, 0.9, 1.0)
    screen.outline_size = 8
    add_child(screen)
    wanted_billboards.append(screen)

func _on_wanted_changed(level: int, heat: float) -> void:
    for screen in wanted_billboards:
        if not is_instance_valid(screen):
            continue
        if level > 0:
            screen.text = "CITYWIDE ALERT\\nWANTED SUBJECT\\nPLAYER • " + str(level) + " STARS\\nREWARD: $" + str(level * 250)
            screen.modulate = Color(1.0, 0.12, 0.24)
        else:
            screen.text = "AFTERGLOW CITY NETWORK\\nALL DISTRICTS CLEAR"
            screen.modulate = Color(0.15, 0.9, 1.0)

func _make_label(text_value: String, position: Vector3, color: Color) -> void:
    var label := Label3D.new()
    label.text = text_value
    label.position = position
    label.font_size = 24
    label.modulate = color
    label.outline_size = 7
    add_child(label)

func _spawn_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Player"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0.0, 1.1, 12.0)
    player.connect("attack_requested", Callable(self, "_on_player_attack"))
    add_child(player)

func _build_city_services() -> void:
    services = Node.new()
    services.name = "CityServices"
    services.set_script(load("res://scripts/city_services.gd"))
    add_child(services)
    services.call("initialize", self, player)
    services.connect("state_changed", Callable(self, "_set_status"))
    services.connect("wanted_changed", Callable(self, "_on_wanted_changed"))
    if is_instance_valid(traffic_director):
        traffic_director.call("connect_city_services", services)

func _build_interiors() -> void:
    interior_manager = Node.new()
    interior_manager.name = "InteriorManager"
    interior_manager.set_script(load("res://scripts/interior_manager.gd"))
    add_child(interior_manager)
    interior_manager.call("initialize", self, player, services)

func _build_vehicle_showrooms() -> void:
    # Premium auto gallery on the western avenue.
    var auto_center := Vector3(-124.0, 0.0, -52.0)
    var auto_accent := Color(0.08, 0.82, 1.0)
    _make_box(self, auto_center + Vector3(0.0, 4.5, 0.0), Vector3(30.0, 9.0, 23.0), Color(0.018, 0.035, 0.065), false)
    _make_box(self, auto_center + Vector3(0.0, 9.1, 0.0), Vector3(31.0, 0.22, 24.0), auto_accent, false, true)
    _make_box(self, auto_center + Vector3(0.0, 3.5, 11.65), Vector3(23.0, 7.0, 0.18), auto_accent, false, true)
    _make_box(self, auto_center + Vector3(0.0, 0.08, 17.0), Vector3(39.0, 0.16, 12.0), Color(0.07, 0.09, 0.13), true)
    _make_label("AFTERGLOW MOTOR EXCHANGE\nPERFORMANCE • LUXURY • HYPER CARS", auto_center + Vector3(0.0, 12.0, 0.0), auto_accent)
    for display_x in [-8.0, 0.0, 8.0]:
        _make_box(self, auto_center + Vector3(display_x, 0.18, 16.0), Vector3(5.8, 0.12, 8.0), Color(0.12, 0.18, 0.24), false, true)
    # Marina boathouse, long launch pier and a dedicated deep-water test basin.
    var marina := Vector3(126.0, 0.0, 54.0)
    var marine_accent := Color(0.08, 0.9, 0.86)
    _make_box(self, marina + Vector3(0.0, 3.5, 0.0), Vector3(24.0, 7.0, 20.0), Color(0.018, 0.045, 0.075), false)
    _make_box(self, marina + Vector3(0.0, 7.1, 0.0), Vector3(25.0, 0.22, 21.0), marine_accent, false, true)
    _make_box(self, marina + Vector3(0.0, 3.0, 10.1), Vector3(14.0, 6.0, 0.18), marine_accent, false, true)
    _make_label("AFTERGLOW MARINA\nBOATHOUSE • YACHT SALES • SUBMERSIBLE LAB", marina + Vector3(0.0, 10.0, 0.0), marine_accent)
    # Hidden survey-office access is visibly marked beside the marina entrance.
    _make_box(self, Vector3(126.0, 2.1, 65.0), Vector3(4.8, 4.2, 0.35), Color(0.018, 0.055, 0.085), false)
    _make_box(self, Vector3(126.0, 2.0, 64.78), Vector3(2.2, 3.7, 0.18), marine_accent, false, true)
    _make_box(self, Vector3(126.0, 4.35, 64.72), Vector3(5.4, 0.18, 0.3), Color(0.08, 0.16, 0.2), false, true)
    _make_label("SURVEY CONTROL • AUTHORIZED CREW ONLY", Vector3(126.0, 5.0, 66.0), marine_accent)
    _make_box(self, Vector3(154.0, 0.08, 54.0), Vector3(36.0, 0.18, 12.0), Color(0.19, 0.23, 0.29), true)
    for dock_x in [140.0, 150.0, 160.0, 170.0]:
        _make_box(self, Vector3(dock_x, 0.7, 59.0), Vector3(0.35, 1.4, 0.35), marine_accent, false, true)
    _make_box(self, Vector3(220.0, -0.18, 54.0), Vector3(112.0, 0.25, 220.0), Color(0.015, 0.22, 0.34), false, true)
    _make_box(self, Vector3(220.0, -13.0, 54.0), Vector3(112.0, 1.0, 220.0), Color(0.012, 0.035, 0.065), true)
    _make_label("DEEP WATER • SUBMERSIBLE TEST ZONE", Vector3(218.0, 3.0, 42.0), marine_accent)


func _build_deep_current_site() -> void:
    # Submerged navigation landmark inside the existing Floodline test basin.
    # The deck sits below the submersible cruise depth and leaves the charter
    # route open for a full approach and turn-around.
    var station := Vector3(226.0, -10.4, 94.0)
    var accent := Color(0.04, 0.88, 1.0)
    _make_box(self, station, Vector3(26.0, 0.8, 22.0), Color(0.025, 0.075, 0.12), true)
    _make_box(self, station + Vector3(0.0, 0.48, 0.0), Vector3(23.0, 0.12, 19.0), accent, false, true)
    for x_offset in [-10.0, 10.0]:
        for z_offset in [-8.0, 8.0]:
            _make_box(self, station + Vector3(x_offset, -1.2, z_offset), Vector3(1.1, 3.2, 1.1), Color(0.12, 0.2, 0.28), true)
            _make_box(self, station + Vector3(x_offset, 0.6, z_offset), Vector3(1.35, 0.16, 1.35), accent, false, true)
    _make_box(self, station + Vector3(0.0, 0.55, 0.0), Vector3(6.0, 0.18, 6.0), Color(0.12, 0.18, 0.25), false, true)
    _make_box(self, station + Vector3(0.0, 1.6, 0.0), Vector3(4.0, 1.8, 4.0), Color(0.018, 0.045, 0.075), true)
    _make_box(self, station + Vector3(0.0, 2.55, 0.0), Vector3(4.5, 0.12, 4.5), Color(1.0, 0.28, 0.12), false, true)
    for beacon_z in [-20.0, -30.0]:
        var beacon_position := station + Vector3(0.0, 1.0, beacon_z)
        _make_box(self, beacon_position, Vector3(0.55, 2.0, 0.55), Color(0.035, 0.14, 0.2), false)
        _make_box(self, beacon_position + Vector3(0.0, 1.1, 0.0), Vector3(1.4, 0.22, 1.4), accent, false, true)
    _make_label("DEEP CURRENT • MAINTENANCE PLATFORM", station + Vector3(0.0, 3.2, 0.0), accent)
    _make_label("SEALED HATCH • UNMAPPED HARBOR BEACONS", station + Vector3(0.0, 2.8, 11.0), Color(1.0, 0.42, 0.2))
    var beacon_light := OmniLight3D.new()
    beacon_light.position = station + Vector3(0.0, 2.0, -20.0)
    beacon_light.light_color = accent
    beacon_light.light_energy = 1.8
    beacon_light.omni_range = 24.0
    add_child(beacon_light)


func _build_waterfront_mansions() -> void:
    var estates: Array[Dictionary] = [
        {"name": "AZURE CROWN ESTATE", "center": Vector3(190.0, 0.0, -28.0), "accent": Color(0.12, 0.82, 1.0)},
        {"name": "PALM REGALIA MANSION", "center": Vector3(238.0, 0.0, 38.0), "accent": Color(1.0, 0.68, 0.28)},
        {"name": "NEPTUNE PEARL PALACE", "center": Vector3(190.0, 0.0, 112.0), "accent": Color(0.34, 0.92, 0.82)}
    ]
    for estate in estates:
        var center: Vector3 = estate["center"]
        var accent: Color = estate["accent"]
        var bridge_end_x := center.x - 19.5
        var bridge_length := bridge_end_x - 153.0
        if bridge_length > 0.0:
            _make_box(self, Vector3(153.0 + bridge_length * 0.5, 0.22, center.z), Vector3(bridge_length, 0.38, 5.5), Color(0.19, 0.23, 0.29), true)
            for rail_z in [-2.65, 2.65]:
                _make_box(self, Vector3(153.0 + bridge_length * 0.5, 0.78, center.z + rail_z), Vector3(bridge_length, 1.1, 0.16), accent, false, true)
        _make_box(self, center + Vector3(0.0, 0.18, 0.0), Vector3(39.0, 0.7, 32.0), Color(0.11, 0.16, 0.22), true)
        _make_box(self, center + Vector3(0.0, 0.58, 0.0), Vector3(37.0, 0.12, 30.0), accent, false, true)
        for support_x in [-16.0, 16.0]:
            for support_z in [-12.0, 12.0]:
                _make_box(self, center + Vector3(support_x, -4.0, support_z), Vector3(1.25, 8.5, 1.25), Color(0.12, 0.2, 0.27), true)
                _make_box(self, center + Vector3(support_x, -8.2, support_z), Vector3(2.1, 0.5, 2.1), accent, false, true)
        _make_box(self, center + Vector3(0.0, 6.0, -1.0), Vector3(27.0, 11.0, 19.0), Color(0.025, 0.045, 0.075), false)
        _make_box(self, center + Vector3(-11.0, 4.0, 2.0), Vector3(7.0, 7.0, 17.0), Color(0.06, 0.12, 0.17), false)
        _make_box(self, center + Vector3(11.0, 4.0, 2.0), Vector3(7.0, 7.0, 17.0), Color(0.06, 0.12, 0.17), false)
        _make_box(self, center + Vector3(0.0, 11.65, -1.0), Vector3(29.0, 0.3, 21.0), accent, false, true)
        _make_box(self, center + Vector3(0.0, 12.4, -1.0), Vector3(20.0, 0.12, 13.0), Color(0.12, 0.18, 0.24), false, true)
        for window_x in [-9.0, -3.0, 3.0, 9.0]:
            _make_box(self, center + Vector3(window_x, 6.2, 8.62), Vector3(4.4, 6.2, 0.16), accent, false, true)
            _make_box(self, center + Vector3(window_x, 6.2, -10.62), Vector3(4.4, 6.2, 0.16), accent, false, true)
        for pillar_x in [-8.0, 0.0, 8.0]:
            _make_box(self, center + Vector3(pillar_x, 3.4, 10.8), Vector3(0.5, 6.8, 0.5), accent, false, true)
        _make_box(self, center + Vector3(0.0, 0.72, -12.0), Vector3(13.0, 0.12, 5.0), Color(0.02, 0.42, 0.62), false, true)
        _make_box(self, center + Vector3(0.0, 12.62, -1.0), Vector3(8.0, 0.12, 5.0), Color(0.02, 0.48, 0.72), false, true)
        _make_box(self, center + Vector3(0.0, 0.22, 22.0), Vector3(7.0, 0.45, 17.0), Color(0.22, 0.25, 0.3), true)
        for dock_x in [-2.8, 2.8]:
            for dock_z in [16.0, 22.0, 28.0]:
                _make_box(self, center + Vector3(dock_x, 0.9, dock_z), Vector3(0.28, 1.8, 0.28), accent, false, true)
        _make_label(str(estate["name"]) + "\nPRIVATE WATERFRONT RESIDENCE • SKY DECK • YACHT DOCK", center + Vector3(0.0, 16.0, -1.0), accent)
        var lamp := OmniLight3D.new()
        lamp.position = center + Vector3(0.0, 10.0, 0.0)
        lamp.light_color = accent
        lamp.light_energy = 2.0
        lamp.omni_range = 34.0
        add_child(lamp)

func _purchase_nearby_vehicle() -> bool:
    if not is_instance_valid(player) or not is_instance_valid(services):
        return false
    var position := player.global_position
    if position.distance_to(Vector3(-124.0, 0.0, -52.0)) <= 12.0:
        var cost := 1800
        if bool(services.call("spend_credits", cost, "AFTERGLOW MOTOR EXCHANGE • NIGHTHAWK COUPE")):
            _spawn_vehicle(Vector3(-105.0, 0.0, -52.0), "OWNED NIGHTHAWK COUPE", false)
            _set_status("VEHICLE PURCHASED • NIGHTHAWK COUPE • 1,800 CREDITS • YOUR NEW CAR IS ON THE FORECOURT.")
        return true
    if position.distance_to(Vector3(126.0, 0.0, 54.0)) <= 12.0:
        var cost := 4200
        if bool(services.call("spend_credits", cost, "AFTERGLOW MARINA • AQUA-GHOST YACHT")):
            _spawn_vehicle(Vector3(174.0, 0.9, 54.0), "AQUA-GHOST HOVER-SUB YACHT", false, true)
            _set_status("YACHT PURCHASED • AQUA-GHOST HOVER-SUB • DOCKED AT THE OUTER PIER • H TO HOVER • C TO SUBMERGE.")
        return true
    return false

func _build_vehicles() -> void:
    _spawn_vehicle(Vector3(8.0, 0.0, 12.0), "NIGHTRUNNER", false)
    _spawn_vehicle(Vector3(42.0, 3.0, 12.0), "SKYVIPER VTOL", true)
    _spawn_vehicle(Vector3(-42.0, 0.0, 12.0), "AFTERGLOW GT", false)
    _spawn_vehicle(Vector3(-42.0, 0.0, -12.0), "NIGHTHAWK COUPE", false)
    _spawn_vehicle(Vector3(42.0, 5.0, -35.0), "STARFALCON INTERCEPTOR", true)
    _make_label("NIGHTRUNNER • PRESS Q TO DRIVE", Vector3(8.0, 3.0, 12.0), Color(0.1, 0.9, 1.0))
    _make_label("SKYVIPER VTOL • PRESS Q TO PILOT", Vector3(42.0, 5.0, 12.0), Color(0.8, 0.45, 1.0))

func _spawn_vehicle(position: Vector3, vehicle_name: String, aircraft: bool, watercraft: bool = false) -> void:
    var vehicle: CharacterBody3D = VEHICLE_SCRIPT.new()
    vehicle.set("vehicle_name", vehicle_name)
    vehicle.set("is_aircraft", aircraft)
    vehicle.set("is_watercraft", watercraft)
    vehicle.position = position
    if is_instance_valid(weather_director):
        vehicle.call("set_surface_condition", str(weather_director.call("get_weather_id")))
    add_child(vehicle)
    vehicle.connect("vehicle_damaged", Callable(self, "_on_vehicle_damaged"))
    vehicles.append(vehicle)

func _on_vehicle_damaged(vehicle_label: String, health: float, maximum: float) -> void:
    if health <= 0.0:
        _set_status(vehicle_label + " WRECKED • EXIT THE VEHICLE AND REPAIR IT BEFORE DRIVING AGAIN.")
    else:
        _set_status(vehicle_label + " DAMAGE • CONDITION " + str(roundi(health)) + "/" + str(roundi(maximum)))

func _spawn_citizens() -> void:
    var profiles := [
        ["Maya Chen", "Street-food chef", "Optimistic", "Calm", "street art", Color(0.92, 0.42, 0.28)],
        ["Darius Cole", "Nightclub security", "Protective", "Bold", "boxing", Color(0.18, 0.34, 0.72)],
        ["Inez Alvarez", "Paramedic", "Curious", "Nervous", "old movies", Color(0.2, 0.72, 0.56)],
        ["Malik Brooks", "Mechanic", "Funny", "Calm", "custom cars", Color(0.78, 0.56, 0.2)],
        ["Sofia Petrov", "Software engineer", "Cynical", "Calm", "chess", Color(0.48, 0.36, 0.78)],
        ["Jamal Price", "Courier", "Bold", "Hot-headed", "basketball", Color(0.82, 0.28, 0.42)],
        ["Nia Okafor", "Fashion designer", "Ambitious", "Calm", "music", Color(0.86, 0.36, 0.68)],
        ["Elliot Park", "Street musician", "Shy", "Nervous", "synth music", Color(0.22, 0.66, 0.82)],
        ["Rosa Delgado", "Shop owner", "Protective", "Bold", "gardening", Color(0.78, 0.32, 0.22)],
        ["Andre King", "Taxi driver", "Cynical", "Hot-headed", "boxing", Color(0.28, 0.48, 0.82)],
        ["Priya Nair", "Doctor", "Optimistic", "Calm", "science", Color(0.28, 0.72, 0.72)],
        ["Theo Wallace", "Graffiti artist", "Curious", "Bold", "street art", Color(0.72, 0.34, 0.82)],
        ["Keisha Grant", "Investigative reporter", "Ambitious", "Calm", "photography", Color(0.84, 0.62, 0.24)],
        ["Noah Kim", "Drone technician", "Shy", "Nervous", "robotics", Color(0.34, 0.64, 0.9)],
        ["Valentina Cruz", "Club promoter", "Funny", "Bold", "dancing", Color(0.9, 0.32, 0.58)],
        ["Marcus Reed", "Dock worker", "Protective", "Hot-headed", "motorcycles", Color(0.46, 0.52, 0.58)],
        ["Aisha Rahman", "Law student", "Curious", "Calm", "debate", Color(0.28, 0.68, 0.44)],
        ["Felix Morgan", "Street vendor", "Funny", "Calm", "collecting sneakers", Color(0.78, 0.5, 0.28)],
        ["Aiko Tanaka", "Robotics engineer", "Methodical", "Focused", "robotics", Color(0.24, 0.72, 0.82)],
        ["Bodhi Okafor", "Streetball coach", "Competitive", "Energetic", "basketball", Color(0.9, 0.58, 0.2)],
        ["Cleo Dubois", "DJ", "Creative", "Excited", "beat making", Color(0.72, 0.34, 0.88)],
        ["Enzo Moretti", "Motorcycle mechanic", "Practical", "Calm", "motor repair", Color(0.38, 0.48, 0.58)],
        ["Farah Haddad", "Community nurse", "Empathetic", "Focused", "volunteering", Color(0.22, 0.72, 0.56)],
        ["Gianni Costa", "Food-truck owner", "Outgoing", "Easygoing", "cooking", Color(0.92, 0.44, 0.2)],
        ["Hana Nakamura", "Holographic artist", "Curious", "Focused", "holographic art", Color(0.38, 0.62, 0.94)],
        ["Ilya Petrov", "Transit mechanic", "Patient", "Calm", "bicycle restoration", Color(0.5, 0.58, 0.68)],
        ["Juno Mensah", "Spoken-word poet", "Expressive", "Restless", "spoken-word poetry", Color(0.82, 0.38, 0.62)],
        ["Kai Yamamoto", "Skateboarder", "Independent", "Bold", "skateboarding", Color(0.22, 0.78, 0.72)],
        ["Leila Rahman", "Climate researcher", "Optimistic", "Focused", "urban farming", Color(0.34, 0.68, 0.38)],
        ["Marcel Fischer", "Sound engineer", "Creative", "Easygoing", "sound-system building", Color(0.62, 0.44, 0.82)],
        ["Nia Serrano", "Fashion model", "Ambitious", "Confident", "fashion", Color(0.9, 0.42, 0.58)],
        ["Orion Clarke", "Drone photographer", "Observant", "Calm", "drone videography", Color(0.28, 0.62, 0.86)],
        ["Paloma Reyes", "Night-market chef", "Funny", "Outgoing", "street food", Color(0.88, 0.52, 0.24)],
        ["Rafi Singh", "Cybersecurity analyst", "Reserved", "Focused", "technology", Color(0.36, 0.52, 0.78)],
        ["Sloane Bennett", "Indie film editor", "Independent", "Thoughtful", "old movies", Color(0.64, 0.58, 0.42)],
        ["Thiago Silva", "Dance instructor", "Charismatic", "Energetic", "dance", Color(0.78, 0.36, 0.34)],
        ["Vera Kowalski", "Urban gardener", "Patient", "Easygoing", "gardening", Color(0.3, 0.68, 0.42)],
        ["Wes Morrison", "Bike-share mechanic", "Practical", "Focused", "motor repair", Color(0.48, 0.62, 0.72)],
        ["Yasmin Ali", "Podcast host", "Outgoing", "Curious", "comedy", Color(0.84, 0.46, 0.68)],
        ["Zeke Washington", "Street performer", "Bold", "Playful", "beatboxing", Color(0.9, 0.64, 0.22)],
        ["Amina Osei", "Youth mentor", "Protective", "Warm", "volunteering", Color(0.28, 0.66, 0.54)],
        ["Cyrus Novak", "Arcade technician", "Inventive", "Focused", "gaming", Color(0.42, 0.48, 0.88)],
        ["Dahlia Park", "Muralist", "Creative", "Restless", "graffiti lettering", Color(0.9, 0.34, 0.48)],
        ["Hiro Sato", "Courier dispatcher", "Organized", "Calm", "language exchange", Color(0.28, 0.7, 0.78)],
        ["Isla MacLeod", "Museum guide", "Empathetic", "Easygoing", "collecting antiques", Color(0.72, 0.56, 0.36)],
        ["Jamal Okoye", "Boxing trainer", "Disciplined", "Bold", "martial arts", Color(0.24, 0.42, 0.72)],
        ["Kira Van Dijk", "Digital fashion designer", "Ambitious", "Focused", "fashion design", Color(0.68, 0.42, 0.9)],
        ["Luca Bianchi", "Audio hardware engineer", "Inventive", "Focused", "modular synths", Color(0.42, 0.68, 0.82), "Italian and Swiss"],
        ["Sana Qureshi", "Urban planner", "Analytical", "Calm", "public-space design", Color(0.78, 0.46, 0.62), "Pakistani"],
        ["Mateo Ferreira", "Solar electrician", "Practical", "Energetic", "rooftop gardens", Color(0.9, 0.58, 0.26), "Portuguese and Brazilian"],
        ["Greta Lindholm", "Transit operator", "Patient", "Focused", "night photography", Color(0.38, 0.58, 0.78), "Swedish"],
        ["Youssef Benali", "Night-market chef", "Outgoing", "Easygoing", "food history", Color(0.82, 0.48, 0.28), "Moroccan"],
        ["Mei-Ling Zhou", "Robotics teacher", "Curious", "Focused", "maker labs", Color(0.34, 0.72, 0.84), "Chinese"],
        ["Ronan O'Connell", "Firefighter", "Protective", "Bold", "climbing", Color(0.82, 0.34, 0.24), "Irish"],
        ["Anaïs Moreau", "Costume designer", "Creative", "Restless", "experimental textiles", Color(0.74, 0.42, 0.86), "French"],
        ["Kofi Boateng", "Paramedic", "Empathetic", "Calm", "community health", Color(0.28, 0.62, 0.48), "Ghanaian"],
        ["Ines Costa", "Marine biologist", "Observant", "Focused", "ocean technology", Color(0.24, 0.62, 0.82), "Portuguese"],
        ["Nikolai Varga", "Urban bicycle mechanic", "Practical", "Calm", "bike restoration", Color(0.48, 0.58, 0.66), "Hungarian"],
        ["Zara Williams", "Esports commentator", "Charismatic", "Excited", "competitive gaming", Color(0.88, 0.34, 0.58), "Jamaican and British"],
        ["Miriam Gold", "City archivist", "Patient", "Thoughtful", "local history", Color(0.72, 0.62, 0.38), "Central European diaspora"],
        ["Santiago Rojas", "Urban farmer", "Optimistic", "Easygoing", "hydroponics", Color(0.32, 0.7, 0.38), "Colombian"],
        ["Avery Sinclair", "Accessibility engineer", "Thoughtful", "Focused", "adaptive design", Color(0.38, 0.58, 0.82), "Scottish and Canadian"],
        ["Rui Nakamoto", "Streetwear tailor", "Detail-oriented", "Calm", "garment technology", Color(0.68, 0.42, 0.86), "Japanese and Brazilian"],
        ["Samira El-Amin", "Investigative journalist", "Bold", "Restless", "documentary film", Color(0.84, 0.48, 0.26), "Egyptian"],
        ["Pavel Novak", "Drone courier", "Adventurous", "Energetic", "flight systems", Color(0.3, 0.68, 0.78), "Czech"],
        ["Amara Okeke", "Harbor rescue diver", "Fearless", "Focused", "marine rescue", Color(0.12, 0.72, 0.76), "Nigerian"],
        ["Dante Russo", "Custom vehicle builder", "Inventive", "Restless", "electric engines", Color(0.9, 0.32, 0.18), "Italian"],
        ["Yuna Park", "Hologram choreographer", "Creative", "Energetic", "projection dance", Color(0.72, 0.38, 0.94), "Korean"],
        ["Ezekiel Stone", "Private investigator", "Observant", "Calm", "urban mysteries", Color(0.28, 0.42, 0.62), "African American"],
        ["Mila Petrescu", "Skyline architect", "Analytical", "Focused", "parametric design", Color(0.22, 0.72, 0.92), "Romanian"],
        ["Tariq Mensah", "Aerial shuttle pilot", "Adventurous", "Bold", "flight racing", Color(0.94, 0.62, 0.18), "Ghanaian and British"],
        ["Lucía Navarro", "Streetwear photographer", "Curious", "Playful", "portrait photography", Color(0.92, 0.42, 0.56), "Mexican"],
        ["Jin Seo", "Night market tea master", "Patient", "Warm", "tea culture", Color(0.34, 0.68, 0.54), "Korean"],
        ["Nadine Brooks", "Community lawyer", "Protective", "Determined", "public advocacy", Color(0.48, 0.42, 0.82), "Jamaican"],
        ["Rafael Costa", "Yacht engineer", "Practical", "Focused", "submersible design", Color(0.18, 0.62, 0.82), "Brazilian"],
        ["Tessa Morgan", "Stadium event producer", "Outgoing", "Excited", "live production", Color(0.92, 0.28, 0.48), "Welsh"],
        ["Ibrahim Diallo", "Rooftop chef", "Optimistic", "Easygoing", "fusion cooking", Color(0.78, 0.48, 0.24), "Senegalese"],
        ["Suki Watanabe", "Robotics medic", "Methodical", "Focused", "medical robotics", Color(0.28, 0.78, 0.74), "Japanese"],
        ["Caleb Frost", "Underground racer", "Competitive", "Bold", "precision driving", Color(0.42, 0.58, 0.76), "Canadian"],
        ["Priyanka Das", "Festival light designer", "Inventive", "Excited", "kinetic lighting", Color(0.84, 0.42, 0.9), "Indian"],
        ["Mason Rivers", "Greenway park ranger", "Patient", "Calm", "urban ecology", Color(0.26, 0.64, 0.38), "Native American"],
        ["Elena Varga", "Casino floor manager", "Strategic", "Confident", "probability games", Color(0.88, 0.68, 0.28), "Hungarian"],
        ["Theo Baptiste", "Music label founder", "Charismatic", "Playful", "sound design", Color(0.34, 0.52, 0.88), "Haitian"]
    ]
    for i in range(profiles.size()):
        var profile: Array = profiles[i]
        # Spread the full named cast across six walkable city lanes.
        var lane_x := -15.0 + float(i % 6) * 6.0
        var lane_z := -70.0 + float(i / 6) * 15.0
        var home := Vector3(lane_x, 1.0, lane_z)
        var work := Vector3(lane_x, 1.0, clampf(lane_z + 18.0, -85.0, 85.0))
        var social := Vector3(-lane_x, 1.0, clampf(lane_z - 14.0, -85.0, 85.0))
        var citizen := CharacterBody3D.new()
        citizen.set_script(CITIZEN_SCRIPT)
        var heritage := str(profile[6]) if profile.size() > 6 else "Mixed and multi-heritage"
        citizen.call("configure", str(profile[0]), str(profile[1]), str(profile[2]), str(profile[3]), str(profile[4]), profile[5], home, work, social, heritage, _district_for_position(home))
        citizen.position = home
        citizen.name = str(profile[0]).replace(" ", "_")
        add_child(citizen)
        citizens.append(citizen)
    _spawn_procedural_residents(0)
    population_manager = Node.new()
    population_manager.name = "CityPopulation"
    population_manager.set_script(load("res://scripts/population_manager.gd"))
    add_child(population_manager)
    population_manager.call("initialize_population", self, player, citizens)
    _refresh_business_staff_actors()
    _set_status("AFTERGLOW IS ALIVE • 2,000,000-person city population • " + str(citizens.size()) + " nearby active residents.")

func _spawn_procedural_residents(amount: int) -> void:
    # Everyday fictional residents: broad human variety, not copies of real individuals.
    var first_names := ["Amara", "Jordan", "Luis", "Tariq", "Grace", "Elena", "Caleb", "Zuri", "Owen", "Camila", "Rafael", "Mina", "DeShawn", "Lena", "Isaac", "Fatima", "Ethan", "Simone", "Diego", "Harper", "Nikhil", "Tessa", "Gabriel", "Yara", "Miles", "Anika", "Javier", "Brooke", "Samir", "Kiara", "Victor", "June", "Avery", "Imani", "Leo", "Sana"]
    var last_names := ["Bennett", "Rivera", "Patel", "Washington", "Foster", "Nguyen", "Turner", "Ahmed", "Price", "Santos", "Murphy", "Thompson", "Wong", "Campbell", "Hassan", "Brooks", "Diaz", "Morgan", "Reyes", "Parker", "James", "Wilson", "Khan", "Baker", "Robinson", "Lopez", "Edwards", "Clark", "Young", "Mitchell", "Carter", "Bell", "Adams", "Flores", "Ward", "Collins"]
    var jobs := ["Nurse", "Bus driver", "Teacher", "Barista", "Construction worker", "Accountant", "Delivery rider", "Chef", "Electrician", "Hair stylist", "Architect", "Security guard", "College student", "Lawyer", "Firefighter", "Cleaner", "Retail worker", "Social worker", "Photographer", "Personal trainer", "DJ", "Warehouse worker", "Veterinarian", "Plumber", "Entrepreneur", "Software tester", "Artist", "Librarian", "Real-estate agent", "Bartender", "Journalist", "Transit mechanic", "Dental assistant", "Paramedic", "Landscaper", "Community organizer"]
    var traits := ["Optimistic", "Cynical", "Bold", "Shy", "Curious", "Ambitious", "Funny", "Protective", "Patient", "Independent", "Creative", "Practical", "Reserved", "Outgoing"]
    var moods := ["Calm", "Nervous", "Hot-headed", "Easygoing", "Focused", "Restless"]
    var hobbies := ["cooking", "basketball", "live music", "gardening", "gaming", "reading", "photography", "motorcycles", "fashion", "hiking", "dance", "science", "old movies", "street art", "cars", "chess", "fitness", "collecting records", "volunteering", "fishing", "robotics", "comedy"]
    var colors := [Color(0.82, 0.48, 0.34), Color(0.25, 0.55, 0.78), Color(0.72, 0.36, 0.62), Color(0.28, 0.68, 0.48), Color(0.82, 0.68, 0.3), Color(0.48, 0.42, 0.76), Color(0.22, 0.68, 0.72), Color(0.78, 0.38, 0.28)]
    var used_names: Dictionary = {}
    for citizen in citizens:
        used_names[str(citizen.get("citizen_name"))] = true
    for i in range(amount):
        var seed_value := i + 101
        var rng := RandomNumberGenerator.new()
        rng.seed = seed_value
        var full_name := ""
        var attempts := 0
        while attempts < 20:
            full_name = first_names[rng.randi_range(0, first_names.size() - 1)] + " " + last_names[rng.randi_range(0, last_names.size() - 1)]
            if not used_names.has(full_name):
                break
            attempts += 1
        if used_names.has(full_name):
            full_name += " " + str(i + 2)
        used_names[full_name] = true
        var row := i / 9
        var column := i % 9
        var street_x := -92.0 + float(column) * 23.0
        var street_z := -92.0 + float(row) * 23.0
        var home := Vector3(street_x + (9.5 if column % 2 == 0 else -9.5), 1.0, street_z + 9.5)
        var work := Vector3(home.x, 1.0, clampf(home.z - 10.0, -100.0, 100.0))
        var social := Vector3(clampf(home.x + (12.0 if i % 2 == 0 else -12.0), -100.0, 100.0), 1.0, home.z)
        var profile_color: Color = colors[rng.randi_range(0, colors.size() - 1)]
        var citizen := CharacterBody3D.new()
        citizen.set_script(CITIZEN_SCRIPT)
        citizen.call("configure", full_name, jobs[rng.randi_range(0, jobs.size() - 1)], traits[rng.randi_range(0, traits.size() - 1)], moods[rng.randi_range(0, moods.size() - 1)], hobbies[rng.randi_range(0, hobbies.size() - 1)], profile_color, home, work, social, "Mixed and multi-heritage", _district_for_position(home))
        citizen.position = home
        citizen.name = "Resident_" + str(seed_value)
        add_child(citizen)
        citizens.append(citizen)

func _spawn_enemies() -> void:
    _spawn_enemy(Vector3(-14.0, 1.0, -13.0), "STREET ENFORCER", Color(0.9, 0.12, 0.22))
    _spawn_enemy(Vector3(14.0, 1.0, -16.0), "CHROME SERPENT", Color(0.8, 0.2, 0.55))
    _spawn_enemy(Vector3(0.0, 1.0, -36.0), "ROGUE DRONE", Color(0.25, 0.65, 1.0))
    # Three faction capos anchor rival territories. Their crews guard the approach.
    _spawn_enemy(Vector3(-58.0, 1.0, -58.0), "JADE EMPEROR LIU • CHINESE WARLORD", Color(0.78, 0.12, 0.16))
    _spawn_enemy(Vector3(-64.0, 1.0, -58.0), "JADE GUARD BODYGUARD", Color(0.72, 0.42, 0.12))
    _spawn_enemy(Vector3(-52.0, 1.0, -58.0), "JADE GUARD BODYGUARD", Color(0.72, 0.42, 0.12))
    _spawn_enemy(Vector3(58.0, 1.0, 58.0), "NEON JACKAL CAPO", Color(0.16, 0.62, 0.48))
    _spawn_enemy(Vector3(64.0, 1.0, 58.0), "JACKAL ENFORCER", Color(0.12, 0.42, 0.38))
    _spawn_enemy(Vector3(58.0, 1.0, -58.0), "CHROME SAINT CAPO", Color(0.34, 0.28, 0.82))
    _spawn_enemy(Vector3(52.0, 1.0, -58.0), "CHROME SAINT ENFORCER", Color(0.26, 0.2, 0.62))
    _spawn_enemy(Vector3(0.0, 1.0, -82.0), "IRON VEIL CAPO • OLD QUARTER", Color(0.62, 0.68, 0.74))
    _spawn_enemy(Vector3(-6.0, 1.0, -82.0), "IRON VEIL ELITE GUARD", Color(0.42, 0.48, 0.56))
    _spawn_enemy(Vector3(0.0, 1.0, 82.0), "SKYGARDEN ORACLE CAPO", Color(0.12, 0.72, 0.76))
    _spawn_enemy(Vector3(6.0, 1.0, 82.0), "ORACLE SENTINEL", Color(0.08, 0.48, 0.58))
    _spawn_enemy(Vector3(-58.0, 1.0, 58.0), "REDLINE CAPO • FOUNDRY ROW", Color(0.92, 0.34, 0.08))
    _spawn_enemy(Vector3(-64.0, 1.0, 58.0), "REDLINE HEAVY ENFORCER", Color(0.68, 0.2, 0.06))

func _count_active_enemies() -> int:
    var count := 0
    for enemy in enemies:
        if is_instance_valid(enemy):
            count += 1
    return count

func _spawn_gang_wave() -> void:
    gang_wave_number += 1
    var gang_names := ["IRON VEIL ENFORCER", "REDLINE RUNNER", "NULL SYNDICATE SCOUT", "CHROME SERPENT LIEUTENANT"]
    var gang_colors := [Color(0.85, 0.2, 0.18), Color(0.95, 0.42, 0.08), Color(0.3, 0.22, 0.72), Color(0.82, 0.18, 0.55)]
    for i in range(gang_names.size()):
        var spawn_position := Vector3(-24.0 + float(i) * 16.0, 1.0, -42.0 - float(gang_wave_number % 3) * 5.0)
        _spawn_enemy(spawn_position, gang_names[i], gang_colors[i])
    _set_status("DISTRICT EVENT • GANG WAVE " + str(gang_wave_number) + " ENTERED AFTERGLOW.")

func _spawn_enemy(position: Vector3, enemy_name: String, color: Color) -> void:
    var enemy := CharacterBody3D.new()
    enemy.name = enemy_name.replace(" ", "_")
    enemy.position = position
    var is_boss := enemy_name.contains("CAPO") or enemy_name.contains("JADE EMPEROR")
    var is_jade_warlord := enemy_name.contains("JADE EMPEROR")
    var mesh_instance := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.43
    capsule.height = 1.8
    mesh_instance.mesh = capsule
    mesh_instance.position.y = 0.9
    mesh_instance.material_override = _material(color, true)
    enemy.add_child(mesh_instance)
    var collision := CollisionShape3D.new()
    var shape := CapsuleShape3D.new()
    shape.radius = 0.43
    shape.height = 1.8
    collision.shape = shape
    collision.position.y = 0.9
    enemy.add_child(collision)
    var health_bar_root := Node3D.new()
    health_bar_root.name = "HealthBarRoot"
    health_bar_root.position = Vector3(0.0, 2.25 if not is_boss else 2.85, 0.0)
    enemy.add_child(health_bar_root)
    var health_bar_back := MeshInstance3D.new()
    health_bar_back.name = "HealthBarBack"
    var health_back_mesh := BoxMesh.new()
    health_back_mesh.size = Vector3(1.16 if not is_boss else 2.5, 0.14 if is_boss else 0.1, 0.07)
    health_bar_back.mesh = health_back_mesh
    health_bar_back.material_override = _material(Color(0.018, 0.025, 0.04))
    health_bar_root.add_child(health_bar_back)
    var health_fill := MeshInstance3D.new()
    health_fill.name = "HealthFill"
    var health_fill_mesh := BoxMesh.new()
    health_fill_mesh.size = Vector3(1.0 if not is_boss else 2.3, 0.1 if is_boss else 0.075, 0.08)
    health_fill.mesh = health_fill_mesh
    health_fill.position.x = -0.05 if not is_boss else -0.1
    health_fill.material_override = _material(Color(1.0, 0.12, 0.22) if not is_boss else Color(1.0, 0.68, 0.12), true)
    health_bar_root.add_child(health_fill)
    var enemy_max_health := 3 if not is_boss else (90 if is_jade_warlord else 58)
    enemy.set_meta("health", enemy_max_health)
    enemy.set_meta("max_health", enemy_max_health)
    enemy.set_meta("is_boss", is_boss)
    enemy.set_meta("boss_phase", 1)
    enemy.set_meta("boss_special_cooldown", 4.0)
    enemy.set_meta("boss_special_windup", 0.0)
    enemy.set_meta("boss_surge_cooldown", 5.0)
    enemy.set_meta("boss_surge_windup", 0.0)
    enemy.set_meta("display_name", enemy_name)
    enemy.set_meta("base_color", color)
    enemy.set_meta("hit_stun", 0.0)
    enemy.set_meta("attack_windup", 0.0)
    enemy.set_meta("attack_pending", false)
    enemy.set_meta("attack_cooldown", 0.6 + float(enemies.size() % 4) * 0.22)
    enemy.set_meta("gang_slot", enemies.size())
    var gang_role := "ENFORCER"
    if enemy_name.contains("RUNNER"):
        gang_role = "FLANKER"
    elif enemy_name.contains("SCOUT"):
        gang_role = "SKIRMISHER"
    elif enemy_name.contains("LIEUTENANT"):
        gang_role = "COMMANDER"
    if is_boss:
        gang_role = "COMMANDER"
        _build_boss_armor(enemy, is_jade_warlord, color)
    enemy.set_meta("gang_role", gang_role)
    enemy.add_to_group("hostile_enemies")
    if is_boss:
        enemy.add_to_group("boss_enemies")
    add_child(enemy)
    enemies.append(enemy)
    _make_label(("BOSS • " if is_boss else "") + enemy_name, position + Vector3(0.0, 3.0 if is_boss else 2.0, 0.0), Color(1.0, 0.72, 0.22) if is_boss else color)

func _build_boss_armor(enemy: CharacterBody3D, jade_warlord: bool, faction_color: Color) -> void:
    # Procedural layered costume: historical silhouette with visible future-tech hardware.
    var armor := StandardMaterial3D.new()
    armor.albedo_color = Color(0.18, 0.035, 0.045) if jade_warlord else faction_color.darkened(0.48)
    armor.metallic = 0.72
    armor.roughness = 0.3
    var gold := StandardMaterial3D.new()
    gold.albedo_color = Color(0.92, 0.58, 0.16) if jade_warlord else faction_color.lightened(0.35)
    gold.metallic = 0.82
    gold.roughness = 0.24
    var glow := StandardMaterial3D.new()
    glow.albedo_color = Color(0.05, 0.9, 0.82) if jade_warlord else faction_color.lightened(0.45)
    glow.emission_enabled = true
    glow.emission = glow.albedo_color
    glow.emission_energy_multiplier = 2.2
    var chest := MeshInstance3D.new()
    var chest_mesh := BoxMesh.new()
    chest_mesh.size = Vector3(0.9, 0.58, 0.2)
    chest.mesh = chest_mesh
    chest.position = Vector3(0.0, 1.18, -0.34)
    chest.material_override = armor
    enemy.add_child(chest)
    for side in [-1.0, 1.0]:
        var shoulder := MeshInstance3D.new()
        var shoulder_mesh := BoxMesh.new()
        shoulder_mesh.size = Vector3(0.48, 0.3, 0.42)
        shoulder.mesh = shoulder_mesh
        shoulder.position = Vector3(side * 0.53, 1.48, 0.0)
        shoulder.rotation.z = side * -0.16
        shoulder.material_override = gold if jade_warlord else armor
        enemy.add_child(shoulder)
        var tech := MeshInstance3D.new()
        var tech_mesh := BoxMesh.new()
        tech_mesh.size = Vector3(0.08, 0.38, 0.12)
        tech.mesh = tech_mesh
        tech.position = Vector3(side * 0.36, 1.18, -0.46)
        tech.material_override = glow
        enemy.add_child(tech)
    var sash := MeshInstance3D.new()
    var sash_mesh := BoxMesh.new()
    sash_mesh.size = Vector3(0.92, 0.13, 0.24)
    sash.mesh = sash_mesh
    sash.position = Vector3(0.0, 0.82, -0.36)
    sash.material_override = gold
    enemy.add_child(sash)
    var helmet := MeshInstance3D.new()
    var helmet_mesh := SphereMesh.new()
    helmet_mesh.radius = 0.34
    helmet_mesh.height = 0.42
    helmet.mesh = helmet_mesh
    helmet.position = Vector3(0.0, 1.92, 0.0)
    helmet.material_override = armor
    enemy.add_child(helmet)
    if jade_warlord:
        var crest := MeshInstance3D.new()
        var crest_mesh := BoxMesh.new()
        crest_mesh.size = Vector3(0.12, 0.72, 0.13)
        crest.mesh = crest_mesh
        crest.position = Vector3(0.0, 2.28, 0.04)
        crest.material_override = gold
        enemy.add_child(crest)
        var visor := MeshInstance3D.new()
        var visor_mesh := BoxMesh.new()
        visor_mesh.size = Vector3(0.48, 0.075, 0.12)
        visor.mesh = visor_mesh
        visor.position = Vector3(0.0, 1.98, -0.29)
        visor.material_override = glow
        enemy.add_child(visor)
        var back_banner := MeshInstance3D.new()
        var banner_mesh := BoxMesh.new()
        banner_mesh.size = Vector3(0.72, 1.05, 0.06)
        back_banner.mesh = banner_mesh
        back_banner.position = Vector3(0.0, 1.18, 0.38)
        back_banner.material_override = armor
        enemy.add_child(back_banner)
    else:
        var faceplate := MeshInstance3D.new()
        var faceplate_mesh := BoxMesh.new()
        faceplate_mesh.size = Vector3(0.44, 0.16, 0.1)
        faceplate.mesh = faceplate_mesh
        faceplate.position = Vector3(0.0, 1.91, -0.28)
        faceplate.material_override = glow
        enemy.add_child(faceplate)

func _has_nearby_gang_commander(enemy: CharacterBody3D) -> bool:
    if not is_instance_valid(enemy):
        return false
    for support_enemy in enemies:
        if not is_instance_valid(support_enemy) or support_enemy == enemy:
            continue
        if str(support_enemy.get_meta("gang_role", "ENFORCER")) != "COMMANDER":
            continue
        if support_enemy.global_position.distance_squared_to(enemy.global_position) <= 100.0:
            return true
    return false


func _get_boss_signature(enemy: CharacterBody3D) -> Dictionary:
    # Each district capo has a distinct signature attack profile.
    var boss_name := str(enemy.get_meta("display_name", ""))
    if boss_name.contains("JADE EMPEROR"):
        return {"title": "JADE DRAGON PULSE", "radius": 7.5, "damage": 20.0, "windup": 1.0, "cooldown": 8.5, "color": Color(0.05, 0.95, 0.72)}
    if boss_name.contains("NEON JACKAL"):
        return {"title": "REDLINE RUSH", "radius": 4.8, "damage": 15.0, "windup": 0.62, "cooldown": 5.8, "color": Color(1.0, 0.24, 0.04)}
    if boss_name.contains("CHROME SAINT"):
        return {"title": "CHROME EMP DISCHARGE", "radius": 6.0, "damage": 14.0, "windup": 1.15, "cooldown": 8.0, "color": Color(0.25, 0.55, 1.0)}
    if boss_name.contains("SKYGARDEN ORACLE"):
        return {"title": "ORACLE PRISM BURST", "radius": 6.5, "damage": 16.0, "windup": 0.85, "cooldown": 7.2, "color": Color(0.78, 0.25, 1.0)}
    if boss_name.contains("IRON VEIL"):
        return {"title": "IRON VEIL BREAKER", "radius": 5.5, "damage": 18.0, "windup": 0.78, "cooldown": 6.8, "color": Color(1.0, 0.68, 0.12)}
    return {"title": "FOUNDRY OVERDRIVE", "radius": 5.8, "damage": 16.0, "windup": 0.9, "cooldown": 7.0, "color": Color(1.0, 0.12, 0.025)}


func _get_enemy_attack_timing(enemy: CharacterBody3D) -> Vector2:
    # Each combat role has a distinct, readable strike rhythm.
    var role := str(enemy.get_meta("gang_role", "ENFORCER"))
    var timing := Vector2(0.38, 1.65)
    if bool(enemy.get_meta("is_boss", false)) and int(enemy.get_meta("boss_phase", 1)) >= 2:
        timing = Vector2(0.32, 1.35)
    else:
        match role:
            "FLANKER":
                timing = Vector2(0.46, 1.9)
            "SKIRMISHER":
                timing = Vector2(0.58, 2.15)
            "COMMANDER":
                timing = Vector2(0.5, 2.0)
    if role != "COMMANDER" and not bool(enemy.get_meta("is_boss", false)) and _has_nearby_gang_commander(enemy):
        # A nearby commander calls a coordinated push: allies commit sooner,
        # but retain a minimum cooldown so the player can still read and evade.
        timing.x = maxf(0.3, timing.x - 0.04)
        timing.y = maxf(1.2, timing.y - 0.25)
    return timing


func _get_enemy_flank_position(enemy: CharacterBody3D) -> Vector3:
    # Flankers try to get behind the player's current movement line, alternating
    # sides so multiple runners do not all stack on the same approach lane.
    var forward := player.velocity
    forward.y = 0.0
    if forward.length_squared() < 0.12:
        forward = -player.global_basis.z
        forward.y = 0.0
    forward = forward.normalized()
    var side := Vector3(-forward.z, 0.0, forward.x)
    var side_sign := -1.0 if int(enemy.get_meta("gang_slot", 0)) % 2 == 0 else 1.0
    return player.global_position - forward * 2.6 + side * side_sign * 2.4


func _update_enemies(delta: float) -> void:
    if not is_instance_valid(player):
        return
    enemy_attack_timer = maxf(0.0, enemy_attack_timer - delta)
    for enemy in enemies:
        if not is_instance_valid(enemy):
            continue
        var hit_stun := maxf(0.0, float(enemy.get_meta("hit_stun", 0.0)) - delta)
        enemy.set_meta("hit_stun", hit_stun)
        if hit_stun > 0.0:
            enemy.velocity.y -= 18.0 * delta
            enemy.velocity.x = move_toward(enemy.velocity.x, 0.0, delta * 3.0)
            enemy.velocity.z = move_toward(enemy.velocity.z, 0.0, delta * 3.0)
            enemy.move_and_slide()
            continue
        var attack_cooldown := maxf(0.0, float(enemy.get_meta("attack_cooldown", 0.0)) - delta)
        var attack_windup := maxf(0.0, float(enemy.get_meta("attack_windup", 0.0)) - delta)
        enemy.set_meta("attack_cooldown", attack_cooldown)
        enemy.set_meta("attack_windup", attack_windup)
        var offset := player.global_position - enemy.global_position
        var distance := offset.length()
        var target_position := player.global_position
        var gang_role_for_position := str(enemy.get_meta("gang_role", "ENFORCER"))
        if distance < 24.0 and _count_active_enemies() > 1:
            # Gang members fan out into a loose surround instead of clipping into
            # one another while rushing the player.
            var slot := int(enemy.get_meta("gang_slot", 0))
            var active_count := maxi(1, _count_active_enemies())
            var formation_angle := float(slot) * TAU / float(active_count) + float(gang_wave_number) * 0.35
            var formation_radius := 1.25
            if gang_role_for_position == "FLANKER":
                formation_radius = 2.8
                target_position = _get_enemy_flank_position(enemy)
            elif gang_role_for_position == "SKIRMISHER":
                formation_radius = 2.0
            if gang_role_for_position != "FLANKER":
                target_position += Vector3(cos(formation_angle), 0.0, sin(formation_angle)) * formation_radius
        var approach := target_position - enemy.global_position
        approach.y = 0.0
        if distance > 1.8 and distance < 24.0:
            var direction := approach.normalized()
            var gang_role := str(enemy.get_meta("gang_role", "ENFORCER"))
            var move_speed := 2.6
            if bool(enemy.get_meta("is_boss", false)):
                move_speed = 3.15 if int(enemy.get_meta("boss_phase", 1)) == 1 else 4.0
            if gang_role == "FLANKER":
                move_speed = 3.5
            elif gang_role == "SKIRMISHER":
                move_speed = 2.9
                var orbit := Vector3(-direction.z, 0.0, direction.x) * 0.65
                direction = (direction + orbit).normalized()
            elif gang_role == "COMMANDER":
                move_speed = 2.8
            elif _has_nearby_gang_commander(enemy):
                # Nearby lieutenants rally their crew into a faster push.
                move_speed *= 1.2
            enemy.velocity.x = direction.x * move_speed
            enemy.velocity.z = direction.z * move_speed
            enemy.velocity.y -= 18.0 * delta
            enemy.move_and_slide()
            enemy.rotation.y = atan2(-direction.x, -direction.z)
        else:
            enemy.velocity.x = move_toward(enemy.velocity.x, 0.0, delta * 5.0)
            enemy.velocity.z = move_toward(enemy.velocity.z, 0.0, delta * 5.0)
            enemy.velocity.y -= 18.0 * delta
            enemy.move_and_slide()
        if bool(enemy.get_meta("is_boss", false)):
            var boss_health := float(enemy.get_meta("health", 1)) / maxf(1.0, float(enemy.get_meta("max_health", 1)))
            var phase := 2 if boss_health <= 0.5 else 1
            if phase != int(enemy.get_meta("boss_phase", 1)):
                enemy.set_meta("boss_phase", phase)
                enemy.set_meta("attack_cooldown", 0.35)
                _set_status(str(enemy.get_meta("display_name", "CAPO")) + " • PHASE TWO: AGGRESSIVE CYBER-ASSAULT!")
            var surge_cooldown := maxf(0.0, float(enemy.get_meta("boss_surge_cooldown", 0.0)) - delta)
            enemy.set_meta("boss_surge_cooldown", surge_cooldown)
            var surge_windup := float(enemy.get_meta("boss_surge_windup", 0.0))
            if phase >= 2 and surge_windup > 0.0:
                surge_windup = maxf(0.0, surge_windup - delta)
                enemy.set_meta("boss_surge_windup", surge_windup)
                var surge_warning := enemy.get_node_or_null("BossSurgeWarning") as MeshInstance3D
                if surge_warning != null:
                    surge_warning.visible = surge_windup > 0.0
                    surge_warning.scale = Vector3.ONE * (1.0 + 0.05 * sin(float(Time.get_ticks_msec()) * 0.03))
                if surge_windup <= 0.0:
                    var surge_distance := player.global_position.distance_to(enemy.global_position)
                    if surge_distance <= 4.5 and is_instance_valid(services):
                        services.call("apply_damage", 18.0, "CAPO PHASE-TWO SURGE")
                        _set_status(str(enemy.get_meta("display_name", "CAPO")) + " • SURGE STRIKE • COUNTER AFTER THE LUNGE!")
            elif phase >= 2 and surge_cooldown <= 0.0 and distance >= 5.0 and distance <= 12.0:
                enemy.set_meta("boss_surge_windup", 0.72)
                enemy.set_meta("boss_surge_cooldown", 6.5)
                var surge_warning := enemy.get_node_or_null("BossSurgeWarning") as MeshInstance3D
                if surge_warning == null:
                    surge_warning = MeshInstance3D.new()
                    surge_warning.name = "BossSurgeWarning"
                    var surge_mesh := TorusMesh.new()
                    surge_mesh.inner_radius = 1.05
                    surge_mesh.outer_radius = 1.28
                    surge_mesh.rings = 8
                    surge_mesh.ring_segments = 32
                    surge_warning.mesh = surge_mesh
                    surge_warning.position.y = 0.12
                    surge_warning.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                    var surge_material := StandardMaterial3D.new()
                    surge_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
                    surge_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
                    surge_material.albedo_color = Color(0.05, 0.9, 1.0, 0.85)
                    surge_material.emission_enabled = true
                    surge_material.emission = Color(0.02, 0.75, 1.0)
                    surge_material.emission_energy_multiplier = 3.0
                    surge_warning.material_override = surge_material
                    enemy.add_child(surge_warning)
                surge_warning.visible = true
                _set_status(str(enemy.get_meta("display_name", "CAPO")) + " • PHASE-TWO SURGE CHARGING • EVADE THE LUNGE!")
            var special_cooldown := maxf(0.0, float(enemy.get_meta("boss_special_cooldown", 0.0)) - delta)
            enemy.set_meta("boss_special_cooldown", special_cooldown)
            var special_windup := float(enemy.get_meta("boss_special_windup", 0.0))
            if special_windup > 0.0:
                special_windup = maxf(0.0, special_windup - delta)
                enemy.set_meta("boss_special_windup", special_windup)
                var shockwave_warning := enemy.get_node_or_null("BossShockwaveWarning") as MeshInstance3D
                if shockwave_warning != null:
                    var pulse := 1.0 + 0.035 * sin(float(Time.get_ticks_msec()) * 0.025)
                    shockwave_warning.scale = Vector3.ONE * pulse
                    shockwave_warning.visible = special_windup > 0.0
                if special_windup <= 0.0:
                    var blast_distance := player.global_position.distance_to(enemy.global_position)
                    var signature_release := _get_boss_signature(enemy)
                    if blast_distance <= float(signature_release["radius"]) and is_instance_valid(services):
                        var blast_damage := float(signature_release["damage"]) if phase == 1 else float(signature_release["damage"]) + 5.0
                        services.call("apply_damage", blast_damage, str(signature_release["title"]))
                        _set_status(str(enemy.get_meta("display_name", "CAPO")) + " • " + str(signature_release["title"]) + " RELEASED • DODGE THE BLAST!")
            elif special_cooldown <= 0.0 and distance >= 4.0 and distance <= 9.0:
                var signature_charge := _get_boss_signature(enemy)
                enemy.set_meta("boss_special_windup", float(signature_charge["windup"]))
                enemy.set_meta("boss_special_cooldown", float(signature_charge["cooldown"]) if phase == 1 else float(signature_charge["cooldown"]) * 0.78)
                var warning_ring := enemy.get_node_or_null("BossShockwaveWarning") as MeshInstance3D
                if warning_ring == null:
                    warning_ring = MeshInstance3D.new()
                    warning_ring.name = "BossShockwaveWarning"
                    var ring_mesh_created := TorusMesh.new()
                    ring_mesh_created.inner_radius = 5.35
                    ring_mesh_created.outer_radius = 5.8
                    ring_mesh_created.rings = 8
                    ring_mesh_created.ring_segments = 48
                    warning_ring.mesh = ring_mesh_created
                    warning_ring.position.y = 0.09
                    warning_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
                    var ring_material := StandardMaterial3D.new()
                    ring_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
                    ring_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
                    var signature_color: Color = _get_boss_signature(enemy)["color"]
                    ring_material.albedo_color = Color(signature_color.r, signature_color.g, signature_color.b, 0.72)
                    ring_material.emission_enabled = true
                    ring_material.emission = signature_color
                    ring_material.emission_energy_multiplier = 2.8
                    warning_ring.material_override = ring_material
                    enemy.add_child(warning_ring)
                warning_ring.visible = true
                var charge_mesh := enemy.get_node_or_null("MeshInstance3D") as MeshInstance3D
                if charge_mesh != null:
                    var charge_material := charge_mesh.material_override as StandardMaterial3D
                    if charge_material != null:
                        charge_material.emission = Color(1.0, 0.18, 0.04)
                        charge_material.emission_energy_multiplier = 3.2
                var signature_telegraph := _get_boss_signature(enemy)
                var ring_mesh_telegraph := warning_ring.mesh as TorusMesh
                if ring_mesh_telegraph != null:
                    var attack_radius := float(signature_telegraph["radius"])
                    ring_mesh_telegraph.inner_radius = maxf(0.5, attack_radius - 0.45)
                    ring_mesh_telegraph.outer_radius = attack_radius
                _set_status(str(enemy.get_meta("display_name", "CAPO")) + " • " + str(signature_telegraph["title"]) + " CHARGING • DODGE NOW!")
        if bool(enemy.get_meta("attack_pending", false)) and attack_windup <= 0.0:
            enemy.set_meta("attack_pending", false)
            if distance < 2.5 and is_instance_valid(services):
                var strike_damage := 7.0
                var strike_source := "STREET CREW"
                if bool(enemy.get_meta("is_boss", false)):
                    strike_damage = 16.0 if int(enemy.get_meta("boss_phase", 1)) == 1 else 21.0
                    strike_source = "FACTION CAPO"
                    # Bosses pressure a passive guard, rewarding a timed dodge
                    # instead of allowing the player to hold block indefinitely.
                    var player_is_blocking := bool(player.get("blocking"))
                    if player_is_blocking:
                        strike_damage += 5.0 if int(enemy.get_meta("boss_phase", 1)) == 1 else 8.0
                        strike_source = "CAPO GUARD BREAK"
                services.call("apply_damage", strike_damage, strike_source)
                var strike_message := " STREET CREW STRIKE • BLOCK OR DODGE!"
                if bool(enemy.get_meta("is_boss", false)) and bool(player.get("blocking")):
                    strike_message = " BREAKS YOUR GUARD • DODGE THE NEXT ATTACK!"
                _set_status(str(enemy.get_meta("display_name", "STREET CREW")) + strike_message)
            var warning_mesh := enemy.get_node_or_null("MeshInstance3D") as MeshInstance3D
            if warning_mesh != null:
                var warning_material := warning_mesh.material_override as StandardMaterial3D
                if warning_material != null:
                    warning_material.emission = enemy.get_meta("base_color")
                    warning_material.emission_energy_multiplier = 1.4
        elif distance < 2.0 and attack_cooldown <= 0.0 and attack_windup <= 0.0 and enemy_attack_timer <= 0.0:
            # A shared crew cadence prevents every nearby attacker from striking
            # on the same frame. Players get readable dodge/block windows.
            var attack_timing := _get_enemy_attack_timing(enemy)
            enemy.set_meta("attack_windup", attack_timing.x)
            enemy.set_meta("attack_pending", true)
            enemy.set_meta("attack_cooldown", attack_timing.y)
            enemy_attack_timer = maxf(0.58, attack_timing.y * 0.5)
            var warning := enemy.get_node_or_null("MeshInstance3D") as MeshInstance3D
            if warning != null:
                var warning_material := warning.material_override as StandardMaterial3D
                if warning_material != null:
                    warning_material.emission = Color(1.0, 0.22, 0.06)
                    warning_material.emission_energy_multiplier = 2.6
            _set_status(str(enemy.get_meta("display_name", "HOSTILE")) + " IS WINDING UP • DODGE OR BLOCK!")

func _notify_civilians_of_violence() -> void:
    if not is_instance_valid(player):
        return
    var witnesses := get_tree().get_nodes_in_group("city_citizens")
    var closest_witness_distance := 9999.0
    var witness_count := 0
    var strongest_witness_alertness := 0.0
    for node in witnesses:
        var citizen := node as CharacterBody3D
        if citizen == null or not is_instance_valid(citizen):
            continue
        var distance_squared := citizen.global_position.distance_squared_to(player.global_position)
        if distance_squared <= 324.0:
            witness_count += 1
            strongest_witness_alertness = maxf(strongest_witness_alertness, float(citizen.get("district_watchfulness")))
            citizen.call("witness_player_violence", player.global_position)
            closest_witness_distance = minf(closest_witness_distance, sqrt(distance_squared))
    # More witnesses and higher-alert districts create a stronger, but still
    # single, dispatch report. The cooldown prevents one combo spamming calls.
    if closest_witness_distance <= 12.0 and witness_report_cooldown <= 0.0 and is_instance_valid(services):
        var report_severity := _calculate_witness_report_severity(witness_count, strongest_witness_alertness)
        var report_text := "CIVILIAN WITNESSES REPORTED PUBLIC VIOLENCE • " + str(witness_count) + " WITNESS(ES)"
        services.call("report_witnessed_crime", player.global_position, report_severity, report_text)
        witness_report_cooldown = 10.0

func _calculate_witness_report_severity(witness_count: int, district_watchfulness: float) -> float:
    var crowd_pressure := minf(maxi(0, witness_count - 1) * 0.25, 1.0)
    return clampf(1.5 + crowd_pressure + clampf(district_watchfulness, 0.0, 1.0) * 0.4, 1.5, 2.9)

func _on_player_attack() -> void:
    _notify_civilians_of_violence()
    var target: CharacterBody3D = null
    var best_distance := 3.4
    for enemy in enemies:
        if not is_instance_valid(enemy):
            continue
        var distance := player.global_position.distance_to(enemy.global_position)
        if distance < best_distance:
            best_distance = distance
            target = enemy
    if target == null:
        _set_status("PUNCH MISSED. Get closer to an enemy.")
        return
    var equipment_multiplier := float(services.call("get_attack_multiplier")) if is_instance_valid(services) else 1.0
    var combo_multiplier := float(player.get_meta("combo_damage_multiplier", 1.0))
    var damage_multiplier := equipment_multiplier * combo_multiplier
    var damage := maxi(1, roundi(damage_multiplier))
    var health := int(target.get_meta("health", 1)) - damage
    target.set_meta("health", health)
    var target_max_health := maxi(1, int(target.get_meta("max_health", 3)))
    var health_fill := target.get_node_or_null("HealthBarRoot/HealthFill") as MeshInstance3D
    if health_fill != null:
        var health_ratio := clampf(float(health) / float(target_max_health), 0.0, 1.0)
        health_fill.scale.x = health_ratio
        health_fill.position.x = (-0.55 + 0.5 * health_ratio) if target_max_health <= 3 else (-1.15 + 1.05 * health_ratio)
    var knockback := target.global_position - player.global_position
    knockback.y = 0.0
    if knockback.length_squared() > 0.01:
        var combo_step := int(player.get_meta("combo_step", 1))
        var knockback_force := 4.2 + float(maxi(0, combo_step - 1)) * 1.1
        target.velocity = knockback.normalized() * knockback_force + Vector3.UP * (1.15 + float(maxi(0, combo_step - 1)) * 0.18)
    target.set_meta("hit_stun", 0.24)
    var target_mesh := target.get_node_or_null("MeshInstance3D") as MeshInstance3D
    if target_mesh != null:
        var hit_material := target_mesh.material_override as StandardMaterial3D
        if hit_material != null:
            hit_material.albedo_color = Color(1.0, 0.82, 0.72)
            var flash_tween := create_tween()
            flash_tween.tween_property(hit_material, "albedo_color", target.get_meta("base_color", Color.WHITE), 0.2)
    if health <= 0:
        var is_boss_defeat := bool(target.get_meta("is_boss", false))
        var bounty := 75 if not is_boss_defeat else (2500 if str(target.get_meta("display_name", "")).contains("JADE EMPEROR") else 1500)
        credits += bounty
        if is_instance_valid(services):
            services.call("add_credits", bounty, "BOSS BOUNTY" if is_boss_defeat else "BOUNTY")
            services.call("record_enemy_defeat", str(target.get_meta("display_name", "HOSTILE")))
            if is_boss_defeat:
                services.call("record_boss_defeat", str(target.get_meta("display_name", "HOSTILE")))
            services.call("record_crime", 4.0, "PUBLIC ASSAULT")
        _set_status(("FACTION BOSS DEFEATED • " if is_boss_defeat else "ENEMY DEFEATED • ") + "+" + str(bounty) + " CREDITS • BALANCE " + str(credits))
        target.queue_free()
    else:
        if is_instance_valid(services):
            services.call("add_experience", 5)
        if is_instance_valid(services):
            services.call("use_style_move")
        var combo_step := int(player.get_meta("combo_step", 1))
        var combo_label := " • COMBO " + str(combo_step) + "/3" if combo_step > 1 else ""
        _set_status(("BOSS HIT " if bool(target.get_meta("is_boss", false)) else "HIT CONFIRMED") + combo_label + " • " + str(damage) + " DAMAGE • " + str(target.get_meta("display_name", "ENEMY")) + " HEALTH " + str(health) + "/" + str(target_max_health))

func _get_nearby_business_counter(position: Vector3) -> Dictionary:
    var counters := [
        {"name": "Night Market Stall", "position": Vector3(-58.0, 0.0, -58.0)},
        {"name": "Skyline Noodle Bar", "position": Vector3(0.0, 0.0, 82.0)},
        {"name": "Floodline Marina", "position": Vector3(126.0, 0.0, 54.0)}
    ]
    for counter in counters:
        if position.distance_to(counter["position"]) <= 7.0:
            return counter
    return {}


func _cycle_nearby_business_counter_service() -> void:
    if player == null or not is_instance_valid(services):
        return
    var counter := _get_nearby_business_counter(player.global_position)
    if counter.is_empty():
        _set_status("MOVE CLOSER TO A BUSINESS COUNTER TO SELECT AN ORDER.")
        return
    var business_name := str(counter["name"])
    var catalog: Array = services.call("get_business_counter_catalog", business_name)
    if catalog.is_empty():
        return
    var current_id := str(business_counter_selection.get(business_name, catalog[0]["id"]))
    var current_index := 0
    for index in range(catalog.size()):
        if str(catalog[index]["id"]) == current_id:
            current_index = index
            break
    var next_index := posmod(current_index + 1, catalog.size())
    var selected: Dictionary = catalog[next_index]
    business_counter_selection[business_name] = str(selected["id"])
    _set_status(business_name.to_upper() + " • SELECTED: " + str(selected["name"]) + " • " + str(selected["price"]) + " CREDITS • Q/E TO ORDER • R TO CYCLE.")


func _purchase_owned_business_counter(position: Vector3) -> bool:
    if not is_instance_valid(services):
        return false
    var counter := _get_nearby_business_counter(position)
    if counter.is_empty():
        return false
    var business_name := str(counter["name"])
    var catalog: Array = services.call("get_business_counter_catalog", business_name)
    if catalog.is_empty():
        return true
    var service_id := str(business_counter_selection.get(business_name, catalog[0]["id"]))
    var target_vehicle: Node3D = null
    if business_name == "Floodline Marina" and service_id in ["dock_service", "yacht_charter", "submersible_tour"]:
        var nearest_distance := 18.0 if service_id == "dock_service" else 32.0
        for candidate in vehicles:
            if not is_instance_valid(candidate):
                continue
            var distance := position.distance_to(candidate.global_position)
            if distance < nearest_distance and (service_id == "dock_service" or bool(candidate.get("is_watercraft"))):
                nearest_distance = distance
                target_vehicle = candidate
        if target_vehicle == null:
            _set_status("FLOODLINE MARINA • " + ("BRING YOUR VEHICLE WITHIN 18 METERS." if service_id == "dock_service" else "BRING YOUR AQUA-GHOST WATERCRAFT WITHIN 32 METERS."))
            return true
        if service_id == "submersible_tour" and not bool(target_vehicle.get("is_submerged")):
            _set_status("FLOODLINE MARINA • SUBMERGE YOUR AQUA-GHOST BEFORE BOOKING THE DIVE TOUR.")
            return true
    var purchased := bool(services.call("purchase_business_counter_service", business_name, service_id))
    if not purchased:
        return true
    match service_id:
        "street_bowl":
            services.call("heal", 12.0)
            _set_status("NIGHT MARKET • STREET BOWL SERVED • HEALTH RESTORED +12.")
        "market_feast":
            services.call("heal", 25.0)
            _set_status("NIGHT MARKET • FEAST SERVED • HEALTH RESTORED +25.")
        "energy_drink":
            services.call("heal", 8.0)
            _set_status("NIGHT MARKET • ENERGY DRINK SERVED • HEALTH RESTORED +8.")
        "signature_ramen":
            services.call("heal", 30.0)
            _set_status("SKYLINE NOODLE BAR • SIGNATURE RAMEN • HEALTH RESTORED +30.")
        "skyline_omakase":
            services.call("heal", 40.0)
            _set_status("SKYLINE NOODLE BAR • OMAKASE • HEALTH RESTORED +40.")
        "recovery_tea":
            services.call("heal", 10.0)
            _set_status("SKYLINE NOODLE BAR • RECOVERY TEA • HEALTH RESTORED +10.")
        "dock_service":
            target_vehicle.call("repair_vehicle")
            _set_status("FLOODLINE MARINA • " + str(target_vehicle.get("vehicle_name")) + " FULLY REPAIRED.")
        "yacht_charter":
            target_vehicle.set_meta("marina_charter_type", "yacht_charter")
            target_vehicle.set_meta("marina_charter_start", target_vehicle.global_position)
            _set_status("FLOODLINE MARINA • YACHT CHARTER ACTIVE • TRAVEL 85 METERS FOR YOUR 450-CREDIT PAYOUT.")
        "submersible_tour":
            target_vehicle.set_meta("marina_charter_type", "submersible_tour")
            target_vehicle.set_meta("marina_charter_start", target_vehicle.global_position)
            _set_status("FLOODLINE MARINA • SUBMERSIBLE TOUR ACTIVE • COMPLETE AN 85-METER SUBMERGED DIVE FOR 650 CREDITS.")
    return true


func interact() -> void:
    if player == null:
        return
    if is_instance_valid(interior_manager) and bool(interior_manager.call("is_inside")):
        interior_manager.call("interact_inside")
        return
    for vehicle in vehicles:
        if not is_instance_valid(vehicle):
            continue
        if vehicle.occupant == player:
            vehicle.interact_with(player)
            _set_status("EXITED " + vehicle.vehicle_name + ".")
            return
        if player.global_position.distance_to(vehicle.global_position) < 5.0:
            vehicle.interact_with(player)
            if vehicle.occupant == player:
                vehicle.set_meta("trip_start_position", vehicle.global_position)
                vehicle.set_meta("trip_recorded", false)
            _set_status("ENTERED " + vehicle.vehicle_name + ". WASD TO MOVE • SHIFT TO BOOST • Q TO EXIT" + (" • SPACE/CTRL FOR ALTITUDE" if vehicle.is_aircraft else ""))
            return
    var player_position := player.global_position
    if _purchase_nearby_vehicle():
        return
    if _buy_nearby_street_food():
        return
    if _purchase_owned_business_counter(player_position):
        return
    if _use_transit_stop():
        return
    if _offer_side_contract():
        return
    if player_position.distance_to(Vector3(126.0, 0.0, 65.0)) < 9.0:
        interior_manager.call("enter_location", "harbor_control")
        return
    if player_position.distance_to(shop_positions[1]) < 9.0:
        for damaged_vehicle in vehicles:
            if is_instance_valid(damaged_vehicle) and bool(damaged_vehicle.get("wrecked")) and player_position.distance_to(damaged_vehicle.global_position) < 22.0:
                if is_instance_valid(services) and bool(services.call("spend_credits", 100, "TECH STORE VEHICLE REPAIR")):
                    damaged_vehicle.call("repair_vehicle")
                    _set_status("WRECKED VEHICLE REPAIRED • 100 CREDITS • RETURN TO YOUR VEHICLE.")
                return
    var nearest_citizen: CharacterBody3D = null
    var citizen_distance := 3.8
    for citizen in citizens:
        if not is_instance_valid(citizen):
            continue
        var distance_to_citizen := player_position.distance_to(citizen.global_position)
        if distance_to_citizen < citizen_distance:
            citizen_distance = distance_to_citizen
            nearest_citizen = citizen
    if nearest_citizen != null:
        if nearest_citizen.has_meta("business_employer") and is_instance_valid(services):
            var employer := str(nearest_citizen.get_meta("business_employer"))
            var role := str(nearest_citizen.get_meta("business_role", "TEAM MEMBER"))
            var shift := str(nearest_citizen.get_meta("employee_shift", "OFF SHIFT"))
            var morale := int(services.call("get_business_employee_morale", employer))
            var rating := int(services.call("get_business_service_rating", employer))
            var visitors := int(services.get("business_live_visitors").get(employer, 0))
            _set_status(role.to_upper() + " • " + employer.to_upper() + "\nSHIFT: " + shift + " • MORALE: " + str(morale) + "/100 • SERVICE: " + str(rating) + "/100 • WALK-IN VISITORS: " + str(visitors) + "\n" + str(nearest_citizen.call("speak_to_player")))
            return
        if float(nearest_citizen.get("panic_timer")) > 0.0 and bool(nearest_citizen.call("accept_help")):
            if is_instance_valid(services):
                services.call("record_citizen_help")
                services.call("add_credits", 20, "CIVILIAN ASSISTANCE")
            _set_status(str(nearest_citizen.get("citizen_name")) + " • THANKS FOR HELPING ME GET TO SAFETY.")
        else:
            _set_status(str(nearest_citizen.call("speak_to_player")))
        return
    if player_position.distance_to(mission_position) < 7.0:
        _advance_mission()
        return
    for shop_index in range(shop_positions.size()):
        if player_position.distance_to(shop_positions[shop_index]) < 9.0:
            _shop(shop_index)
            return
    var outer_venues: Array[Dictionary] = [
        {"name": "PIXEL PALACE ARCADE", "location": "arcade", "position": Vector3(-120.0, 0.0, -112.0)},
        {"name": "AFTERHOURS CLUB", "location": "nightclub", "position": Vector3(120.0, 0.0, -112.0)},
        {"name": "TURBO WORKS GARAGE", "location": "garage", "position": Vector3(-120.0, 0.0, 112.0)},
        {"name": "NIGHT MARKET FOOD HALL", "location": "food_hall", "position": Vector3(120.0, 0.0, 112.0)},
        {"name": "FUTURE FORMS GALLERY", "location": "gallery", "position": Vector3(-112.0, 0.0, 0.0)},
        {"name": "SKYLINE ROOFTOP LOUNGE", "location": "rooftop", "position": Vector3(112.0, 0.0, 0.0)},
        {"name": "VOLT UNDERGROUND", "location": "volt_club", "position": Vector3(-138.0, 0.0, -112.0)},
        {"name": "SILK DISTRICT SOCIAL", "location": "silk_club", "position": Vector3(-138.0, 0.0, 112.0)},
        {"name": "AFTERGLOW MEGADOME", "location": "megadome", "position": Vector3(22.0, 0.0, 142.0)},
        {"name": "CROWNLINE FESTIVAL PARK", "location": "festival_park", "position": Vector3(-72.0, 0.0, 142.0)},
        {"name": "HOUSE OF NEON CASINO", "location": "casino", "position": Vector3(72.0, 0.0, -142.0)},
        {"name": "THE VELVET CIRCUIT", "location": "velvet_circuit", "position": Vector3(138.0, 0.0, -18.0)},
        {"name": "AFTERGLOW GRAND HOTEL", "location": "grand_hotel", "position": Vector3(-72.0, 0.0, -142.0)},
        {"name": "MIRAGE WELLNESS & MASSAGE", "location": "massage_spa", "position": Vector3(-138.0, 0.0, -18.0)},
        {"name": "AFTERGLOW RESIDENCE", "location": "residence", "position": Vector3(145.0, 0.0, 72.0)},
        {"name": "REDLINE SAFE DEN", "location": "drug_house", "position": Vector3(-145.0, 0.0, 72.0)},
        {"name": "AFTERGLOW CORRECTIONAL", "location": "jail", "position": Vector3(0.0, 0.0, -154.0)},
        {"name": "ECLIPSE HOUSE", "location": "eclipse_house", "position": Vector3(92.0, 0.0, 78.0)},
        {"name": "AZURE CROWN ESTATE", "location": "azure_estate", "position": Vector3(190.0, 0.0, -28.0)},
        {"name": "PALM REGALIA MANSION", "location": "palm_mansion", "position": Vector3(238.0, 0.0, 38.0)},
        {"name": "NEPTUNE PEARL PALACE", "location": "pearl_palace", "position": Vector3(190.0, 0.0, 112.0)}
    ]
    for venue in outer_venues:
        if player_position.distance_to(venue["position"]) < 10.0:
            interior_manager.call("enter_location", str(venue["location"]))
            return
    if player_position.distance_to(safehouse_position) < 8.0:
        interior_manager.call("enter_location", "safehouse")
        return
    if player_position.distance_to(black_market_position) < 7.0:
        interior_manager.call("enter_location", "black_market")
        return
    if player_position.distance_to(clinic_position) < 7.0:
        interior_manager.call("enter_location", "clinic")
        return
    if player_position.distance_to(Vector3(0.0, 0.0, 44.0)) < 7.0:
        interior_manager.call("enter_location", "dojo")
        return
    for contact_position in contact_positions:
        if player_position.distance_to(contact_position) < 5.0:
            if is_instance_valid(services):
                services.call("record_fixer_contact")
                services.call("change_faction_reputation", "Underworld Network", 3)
            _set_status("FIXER: The district is heating up. Clear the street crew and meet me at the blue marker.")
            return
    _set_status("NOTHING TO INTERACT WITH. Follow the blue mission marker or visit a store.")

func _advance_mission() -> void:
    if mission_step == 0:
        mission_step = 1
        _set_status("JOB STARTED: Defeat the three street threats around Afterglow.")
    elif mission_step == 1:
        var remaining := 0
        for enemy in enemies:
            if is_instance_valid(enemy):
                remaining += 1
        if remaining > 0:
            _set_status("JOB IN PROGRESS: " + str(remaining) + " hostiles remain.")
        else:
            mission_step = 2
            credits += 300
            if is_instance_valid(services):
                services.call("add_credits", 300, "OPENING JOB REWARD")
            _set_status("JOB COMPLETE • +300 CREDITS. Return to the fixer for your next lead.")
    else:
        _set_status("FIXER: You earned a name in Afterglow. More story missions are coming.")
    _update_mission_label()

func _shop(shop_index: int) -> void:
    if not is_instance_valid(services) or not is_instance_valid(interior_manager):
        return
    if shop_index == 0:
        interior_manager.call("enter_location", "clothing")
    else:
        interior_manager.call("enter_location", "tech")

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var top_panel := ColorRect.new()
    top_panel.name = "HUDHeaderPanel"
    top_panel.position = Vector2(12.0, 8.0)
    top_panel.size = Vector2(690.0, 202.0)
    top_panel.color = Color(0.012, 0.025, 0.055, 0.78)
    top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud.add_child(top_panel)
    var accent_rule := ColorRect.new()
    accent_rule.position = Vector2(12.0, 8.0)
    accent_rule.size = Vector2(4.0, 202.0)
    accent_rule.color = Color(0.05, 0.78, 1.0, 0.95)
    accent_rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud.add_child(accent_rule)
    var bottom_panel := ColorRect.new()
    bottom_panel.name = "HUDControlsPanel"
    bottom_panel.position = Vector2(14.0, 488.0)
    bottom_panel.size = Vector2(1250.0, 218.0)
    bottom_panel.color = Color(0.012, 0.02, 0.045, 0.28)
    bottom_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud.add_child(bottom_panel)
    var title := Label.new()
    title.text = "NEON UNDERWORLD  //  AFTERGLOW"
    title.position = Vector2(22.0, 16.0)
    title.add_theme_font_size_override("font_size", 24)
    title.add_theme_color_override("font_color", Color(0.2, 0.9, 1.0))
    hud.add_child(title)
    weather_label = Label.new()
    weather_label.position = Vector2(465.0, 22.0)
    weather_label.size = Vector2(215.0, 24.0)
    weather_label.add_theme_font_size_override("font_size", 13)
    weather_label.add_theme_color_override("font_color", Color(0.55, 0.84, 1.0))
    hud.add_child(weather_label)
    _update_weather_label()
    mission_label = Label.new()
    mission_label.position = Vector2(22.0, 52.0)
    mission_label.add_theme_font_size_override("font_size", 17)
    mission_label.add_theme_color_override("font_color", Color(1.0, 0.72, 0.22))
    hud.add_child(mission_label)
    _update_mission_label()
    var stamina_title := Label.new()
    stamina_title.name = "StaminaTitle"
    stamina_title.text = "STAMINA"
    stamina_title.position = Vector2(22.0, 214.0)
    stamina_title.add_theme_font_size_override("font_size", 11)
    stamina_title.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0))
    hud.add_child(stamina_title)
    stamina_bar = ProgressBar.new()
    stamina_bar.name = "StaminaBar"
    stamina_bar.position = Vector2(22.0, 232.0)
    stamina_bar.size = Vector2(190.0, 13.0)
    stamina_bar.min_value = 0.0
    stamina_bar.max_value = 100.0
    stamina_bar.show_percentage = false
    stamina_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
    stamina_fill_style = StyleBoxFlat.new()
    stamina_fill_style.bg_color = Color(0.12, 0.92, 0.72)
    stamina_fill_style.set_corner_radius_all(4)
    var stamina_background := StyleBoxFlat.new()
    stamina_background.bg_color = Color(0.015, 0.035, 0.065, 0.94)
    stamina_background.set_corner_radius_all(4)
    stamina_bar.add_theme_stylebox_override("fill", stamina_fill_style)
    stamina_bar.add_theme_stylebox_override("background", stamina_background)
    hud.add_child(stamina_bar)
    stamina_value_label = Label.new()
    stamina_value_label.name = "StaminaValue"
    stamina_value_label.position = Vector2(220.0, 229.0)
    stamina_value_label.size = Vector2(170.0, 18.0)
    stamina_value_label.add_theme_font_size_override("font_size", 11)
    stamina_value_label.add_theme_color_override("font_color", Color(0.55, 0.9, 1.0))
    stamina_value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    hud.add_child(stamina_value_label)
    _refresh_stamina_hud()
    status_label = Label.new()
    status_label.position = Vector2(22.0, 82.0)
    status_label.size = Vector2(900.0, 70.0)
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_label.add_theme_font_size_override("font_size", 16)
    status_label.add_theme_color_override("font_color", Color(0.9, 0.94, 1.0))
    hud.add_child(status_label)
    service_label = Label.new()
    service_label.position = Vector2(22.0, 132.0)
    service_label.size = Vector2(850.0, 28.0)
    service_label.add_theme_font_size_override("font_size", 15)
    service_label.add_theme_color_override("font_color", Color(0.25, 0.9, 0.72))
    hud.add_child(service_label)
    contract_label = Label.new()
    contract_label.position = Vector2(22.0, 164.0)
    contract_label.size = Vector2(920.0, 44.0)
    contract_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    contract_label.add_theme_font_size_override("font_size", 14)
    contract_label.add_theme_color_override("font_color", Color(0.78, 0.62, 1.0))
    hud.add_child(contract_label)
    _add_touch_button("◀", Vector2(24.0, 570.0), Vector2.LEFT)
    _add_touch_button("▶", Vector2(164.0, 570.0), Vector2.RIGHT)
    _add_touch_button("▲", Vector2(94.0, 500.0), Vector2.UP)
    _add_touch_button("▼", Vector2(94.0, 640.0), Vector2.DOWN)
    _add_hold_action_button("SPRINT", Vector2(230.0, 630.0), Callable(player, "set_touch_sprint"))
    _add_action_button("ATTACK", Vector2(1080.0, 550.0), Callable(player, "attack"))
    _add_action_button("JUMP", Vector2(940.0, 620.0), Callable(player, "jump"))
    _add_action_button("DODGE", Vector2(800.0, 620.0), Callable(player, "dodge"))
    _add_action_button("INTERACT", Vector2(1080.0, 630.0), Callable(self, "interact"))
    _add_block_button("BLOCK", Vector2(940.0, 550.0))
    _add_purchase_button("HOVERBOARD", Vector2(760.0, 480.0), "Hoverboard Core")
    _add_purchase_button("JETPACK", Vector2(900.0, 480.0), "Jetpack Rig")
    _add_purchase_button("EXOSUIT", Vector2(1040.0, 480.0), "Powered Exosuit")
    _add_purchase_button("SABER", Vector2(760.0, 415.0), "Pulse Saber")
    _add_action_button("SELECT ORDER", Vector2(610.0, 415.0), Callable(self, "_cycle_nearby_business_counter_service"))
    _add_action_button("MARKET", Vector2(610.0, 550.0), Callable(self, "_show_district_market_report"))
    _add_action_button("NEXT BUSINESS", Vector2(455.0, 350.0), Callable(self, "_cycle_business"))
    _add_action_button("STAFF BONUS", Vector2(300.0, 415.0), Callable(self, "_run_business_action").bind("bonus"))
    _add_action_button("SECURITY", Vector2(300.0, 480.0), Callable(self, "_run_business_action").bind("security"))
    _add_action_button("BUSINESS", Vector2(455.0, 415.0), Callable(self, "_show_business_management"))
    _add_action_button("HIRE STAFF", Vector2(455.0, 480.0), Callable(self, "_run_business_action").bind("hire"))
    _add_action_button("RELEASE", Vector2(455.0, 545.0), Callable(self, "_run_business_action").bind("release"))
    _add_action_button("TRAIN", Vector2(455.0, 610.0), Callable(self, "_run_business_action").bind("train"))
    _add_action_button("UPGRADE", Vector2(455.0, 675.0), Callable(self, "_run_business_action").bind("upgrade"))
    _add_vehicle_control_button("BOOST", Vector2(760.0, 545.0), "boost")
    _add_vehicle_control_button("LIFT", Vector2(760.0, 610.0), "lift")
    _add_action_button("HOVER", Vector2(610.0, 610.0), Callable(self, "_toggle_vehicle_mode").bind("hover"))
    _add_action_button("DIVE", Vector2(610.0, 660.0), Callable(self, "_toggle_vehicle_mode").bind("submerge"))
    var help_label := Label.new()
    help_label.name = "GameplayHelp"
    help_label.text = "SPRINT  •  Q / E INTERACT  •  M MARKET  •  F6 SAVE  •  F7 LOAD  •  F8 STORY INTEL"
    help_label.position = Vector2(245.0, 680.0)
    help_label.size = Vector2(500.0, 20.0)
    help_label.add_theme_font_size_override("font_size", 11)
    help_label.add_theme_color_override("font_color", Color(0.55, 0.76, 0.9))
    hud.add_child(help_label)


func _set_touch_target_size(button: Button, authored_size: Vector2) -> void:
    # HUD scaling can shrink authored controls below comfortable Android tap size.
    # Compensate in local HUD units so the final on-screen target stays at least 44 px.
    var scale_factor := maxf(0.01, hud.scale.x)
    var minimum_local_size := 44.0 / scale_factor
    button.size = Vector2(
        maxf(authored_size.x, minimum_local_size),
        maxf(authored_size.y, minimum_local_size)
    )


func _style_hud_button(button: Button, accent: Color) -> void:
    var normal := StyleBoxFlat.new()
    normal.bg_color = Color(0.018, 0.045, 0.075, 0.94)
    normal.border_color = accent
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(8)
    normal.content_margin_left = 8.0
    normal.content_margin_right = 8.0
    normal.content_margin_top = 5.0
    normal.content_margin_bottom = 5.0
    var hover := normal.duplicate() as StyleBoxFlat
    hover.bg_color = Color(0.045, 0.11, 0.16, 0.98)
    hover.border_color = accent.lightened(0.22)
    var pressed := normal.duplicate() as StyleBoxFlat
    pressed.bg_color = accent.darkened(0.68)
    button.add_theme_stylebox_override("normal", normal)
    button.add_theme_stylebox_override("hover", hover)
    button.add_theme_stylebox_override("pressed", pressed)
    button.add_theme_color_override("font_color", Color(0.88, 0.96, 1.0))
    button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))
    button.add_theme_color_override("font_pressed_color", Color(1.0, 1.0, 1.0))

func _clear_held_touch_controls() -> void:
    # Release every hold-style mobile input if Android backgrounds the app or
    # the game window loses focus while a finger is still on a control.
    if is_instance_valid(player):
        player.call("set_touch_direction", Vector2.ZERO)
        player.call("set_touch_sprint", false)
        player.call("set_block", false)
    # Clear all vehicles, not just the currently occupied one. A touch
    # release can be lost while switching vehicles or suspending the app.
    for vehicle in vehicles:
        if not is_instance_valid(vehicle):
            continue
        if vehicle.has_method("set_touch_direction"):
            vehicle.call("set_touch_direction", Vector2.ZERO)
        if vehicle.has_method("set_touch_boost"):
            vehicle.call("set_touch_boost", false)
        if vehicle.has_method("set_touch_lift"):
            vehicle.call("set_touch_lift", 0.0)


func _set_touch_direction(direction: Vector2) -> void:
    for vehicle in vehicles:
        if is_instance_valid(vehicle) and vehicle.occupant == player:
            vehicle.call("set_touch_direction", direction)
            return
    if is_instance_valid(player):
        player.call("set_touch_direction", direction)

func _add_touch_button(caption: String, position: Vector2, direction: Vector2) -> void:
    var button := Button.new()
    button.text = caption
    button.position = position
    _set_touch_target_size(button, Vector2(62.0, 62.0))
    _style_hud_button(button, Color(0.04, 0.68, 0.88))
    button.add_theme_font_size_override("font_size", 22)
    hud.add_child(button)
    button.button_down.connect(func(): _set_touch_direction(direction))
    button.button_up.connect(func(): _set_touch_direction(Vector2.ZERO))
    button.tree_exiting.connect(func(): _set_touch_direction(Vector2.ZERO))

func _add_hold_action_button(caption: String, position: Vector2, action: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.position = position
    _set_touch_target_size(button, Vector2(130.0, 48.0))
    _style_hud_button(button, Color(0.16, 0.72, 0.48))
    button.add_theme_font_size_override("font_size", 14)
    hud.add_child(button)
    button.button_down.connect(func(): action.call(true))
    button.button_up.connect(func(): action.call(false))
    button.tree_exiting.connect(func(): action.call(false))

func _add_block_button(caption: String, position: Vector2) -> void:
    var button := Button.new()
    button.text = caption
    button.position = position
    _set_touch_target_size(button, Vector2(130.0, 58.0))
    _style_hud_button(button, Color(0.76, 0.34, 0.18))
    button.add_theme_font_size_override("font_size", 16)
    hud.add_child(button)
    button.button_down.connect(func(): player.call("set_block", true))
    button.button_up.connect(func(): player.call("set_block", false))
    button.tree_exiting.connect(func():
        if is_instance_valid(player):
            player.call("set_block", false)
    )

func _toggle_vehicle_mode(mode: String) -> void:
    for vehicle in vehicles:
        if is_instance_valid(vehicle) and vehicle.occupant == player and bool(vehicle.get("is_watercraft")):
            vehicle.call("toggle_water_mode", mode)
            _set_status("AQUA-GHOST • " + ("HOVER MODE" if mode == "hover" else "SUBMERSIBLE MODE") + " • SPACE/CTRL ADJUST DEPTH.")
            return

func _set_vehicle_control(control: String, pressed: bool) -> void:
    for vehicle in vehicles:
        if is_instance_valid(vehicle) and vehicle.occupant == player:
            if control == "boost":
                vehicle.call("set_touch_boost", pressed)
            elif control == "lift":
                vehicle.call("set_touch_lift", 1.0 if pressed else 0.0)
            return

func _add_vehicle_control_button(caption: String, position: Vector2, control: String) -> void:
    var button := Button.new()
    button.text = caption
    button.position = position
    _set_touch_target_size(button, Vector2(130.0, 48.0))
    _style_hud_button(button, Color(0.22, 0.48, 0.78))
    button.add_theme_font_size_override("font_size", 14)
    hud.add_child(button)
    button.button_down.connect(func(): _set_vehicle_control(control, true))
    button.button_up.connect(func(): _set_vehicle_control(control, false))
    button.tree_exiting.connect(func(): _set_vehicle_control(control, false))

func _add_purchase_button(caption: String, position: Vector2, item_name: String) -> void:
    var button := Button.new()
    button.text = caption
    button.position = position
    _set_touch_target_size(button, Vector2(130.0, 48.0))
    _style_hud_button(button, Color(0.42, 0.24, 0.68))
    button.add_theme_font_size_override("font_size", 13)
    hud.add_child(button)
    button.pressed.connect(func():
        if is_instance_valid(services):
            services.call("purchase", item_name)
    )

func _add_action_button(caption: String, position: Vector2, action: Callable) -> void:
    var button := Button.new()
    button.text = caption
    button.position = position
    _set_touch_target_size(button, Vector2(130.0, 58.0))
    _style_hud_button(button, Color(0.04, 0.62, 0.72))
    button.add_theme_font_size_override("font_size", 16)
    hud.add_child(button)
    button.pressed.connect(action)

func _update_mission_label() -> void:
    if mission_label == null:
        return
    if is_instance_valid(services):
        mission_label.text = str(services.call("get_mission_text")) + " • " + str(services.call("get_status_text"))
        if contract_label != null:
            contract_label.text = str(services.call("get_side_contract_text"))
        return
    if mission_step == 0:
        mission_label.text = "MISSION: FIND THE BLUE MARKER • CREDITS " + str(credits)
    elif mission_step == 1:
        mission_label.text = "MISSION: CLEAR THE STREET CREW • CREDITS " + str(credits)
    else:
        mission_label.text = "MISSION COMPLETE • CREDITS " + str(credits)

func _set_status(message: String) -> void:
    if is_instance_valid(audio_director):
        if message.contains("PURCHASE COMPLETE"):
            audio_director.call("play_purchase")
        elif message.contains("MISSION COMPLETE") or message.contains("CONTRACT COMPLETE"):
            audio_director.call("play_mission_reward")
        elif message.contains("WRECKED") or message.contains("NOT ENOUGH CREDITS") or message.contains("PURCHASE NOT COMPLETED"):
            audio_director.call("play_warning")
        elif message.contains("ENTERED NIGHTRUNNER") or message.contains("ENTERED SKYHAWK"):
            audio_director.call("play_vehicle")
        elif message.contains("ENTERED ") or message.contains("EXITED "):
            audio_director.call("play_ui_confirm")
    if status_label != null:
        status_label.text = message
    if service_label != null and is_instance_valid(services):
        service_label.text = str(services.call("get_status_text"))
    _update_mission_label()


func _save_game() -> void:
    if not is_instance_valid(player):
        return
    var citizen_saves: Array[Dictionary] = []
    for citizen in citizens:
        if is_instance_valid(citizen):
            citizen_saves.append({"name": str(citizen.get("citizen_name")), "relationship": float(citizen.get("relationship")), "memory": citizen.get("memory").duplicate(true), "known_actions": citizen.get("known_player_actions").duplicate(true)})
    var vehicle_saves: Array[Dictionary] = []
    for vehicle in vehicles:
        if is_instance_valid(vehicle):
            vehicle_saves.append({"name": str(vehicle.vehicle_name), "position": [vehicle.global_position.x, vehicle.global_position.y, vehicle.global_position.z], "rotation_y": vehicle.rotation.y})
    var data := {"credits": credits, "mission_step": mission_step, "player_position": [player.global_position.x, player.global_position.y, player.global_position.z], "player_rotation_y": player.rotation.y, "citizens": citizen_saves, "vehicles": vehicle_saves}
    if is_instance_valid(services):
        data["city_services"] = services.call("get_save_data")
    if is_instance_valid(population_manager):
        data["population_manager"] = population_manager.call("get_save_data")
    var result: Dictionary = SAVE_SYSTEM.write_save(data)
    _set_status("GAME SAVED" if bool(result.get("ok", false)) else "SAVE FAILED: " + str(result.get("error", "unknown error")))

func _load_game() -> void:
    var result: Dictionary = SAVE_SYSTEM.read_save()
    if not bool(result.get("ok", false)):
        _set_status("NO VALID SAVE: " + str(result.get("error", "unknown error")))
        return
    var data: Dictionary = result.get("data", {})
    credits = maxi(0, int(data.get("credits", credits)))
    mission_step = clampi(int(data.get("mission_step", mission_step)), 0, 2)
    if is_instance_valid(services) and data.get("city_services", {}) is Dictionary:
        services.call("load_save_data", data.get("city_services", {}))
    if is_instance_valid(population_manager) and data.get("population_manager", {}) is Dictionary:
        population_manager.call("load_save_data", data.get("population_manager", {}))
    var saved_citizens: Array = data.get("citizens", [])
    for saved_citizen in saved_citizens:
        for citizen in citizens:
            if is_instance_valid(citizen) and str(citizen.get("citizen_name")) == str(saved_citizen.get("name", "")):
                citizen.set("relationship", float(saved_citizen.get("relationship", 0.0)))
                citizen.set("memory", saved_citizen.get("memory", []).duplicate(true))
                citizen.set("known_player_actions", saved_citizen.get("known_actions", {}).duplicate(true))
                break
    var saved_vehicles: Array = data.get("vehicles", [])
    for saved_vehicle in saved_vehicles:
        for vehicle in vehicles:
            if is_instance_valid(vehicle) and str(vehicle.vehicle_name) == str(saved_vehicle.get("name", "")):
                var vehicle_position: Array = saved_vehicle.get("position", [])
                if vehicle_position.size() == 3:
                    vehicle.global_position = Vector3(float(vehicle_position[0]), float(vehicle_position[1]), float(vehicle_position[2]))
                    vehicle.rotation.y = float(saved_vehicle.get("rotation_y", vehicle.rotation.y))
                break
    var saved_position: Array = data.get("player_position", [])
    if saved_position.size() == 3 and is_instance_valid(player):
        player.global_position = Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
        player.velocity = Vector3.ZERO
        player.rotation.y = float(data.get("player_rotation_y", player.rotation.y))
    _update_mission_label()
    _set_status("SAVE LOADED • CREDITS " + str(credits))


func _refresh_stamina_hud() -> void:
    if not is_instance_valid(stamina_bar) or not is_instance_valid(player):
        return
    var current_stamina := clampf(float(player.get("stamina")), 0.0, float(player.get("max_stamina")))
    var stamina_capacity := maxf(1.0, float(player.get("max_stamina")))
    stamina_bar.max_value = stamina_capacity
    stamina_bar.value = current_stamina
    var stamina_ratio := current_stamina / stamina_capacity
    stamina_fill_style.bg_color = Color(0.12, 0.92, 0.72) if stamina_ratio > 0.35 else Color(1.0, 0.42, 0.16)
    if is_instance_valid(stamina_value_label):
        var stamina_state := "READY"
        var stamina_state_color := Color(0.55, 0.9, 1.0)
        if bool(player.get("sprint_exhausted")):
            stamina_state = "SPRINT RECOVERY"
            stamina_state_color = Color(1.0, 0.48, 0.22)
        elif stamina_ratio <= 0.2:
            stamina_state = "LOW"
            stamina_state_color = Color(1.0, 0.48, 0.22)
        elif bool(player.get("blocking")):
            stamina_state = "GUARDING"
            stamina_state_color = Color(1.0, 0.68, 0.24)
        elif bool(player.get("is_sprinting")):
            stamina_state = "SPRINTING"
            stamina_state_color = Color(0.35, 0.92, 0.56)
        elif float(player.get("stamina_regen_delay")) > 0.0:
            stamina_state = "RECOVERING"
            stamina_state_color = Color(0.48, 0.78, 1.0)
        stamina_value_label.text = str(roundi(stamina_ratio * 100.0)) + "% • " + stamina_state
        stamina_value_label.modulate = stamina_state_color
