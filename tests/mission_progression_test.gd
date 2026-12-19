extends SceneTree

func _initialize() -> void:
    _test_district_mission_counts_only_unique_visits()
    _test_early_exploration_is_credited()
    _test_district_plazas_match_population_regions()
    _test_vehicle_and_police_system_hooks_exist()
    _test_vehicle_visual_feedback()
    _test_procedural_city_audio()
    _test_player_commercial_movement_and_camera()
    _test_combat_animation_and_hud_visual_polish()
    _test_enemy_combat_feedback_and_telegraphs()
    _test_three_hit_combo_chain()
    _test_guard_reduces_incoming_damage()
    _test_enemy_health_bar_and_neon_rendering()
    _test_dodge_evade_and_mobile_control()
    _test_citizen_procedural_animation_exists()
    _test_streamed_resident_memory_persistence()
    _test_streamed_resident_full_state_persistence()
    _test_crowd_lifelike_movement_hooks()
    _test_obstacle_aware_pedestrian_routing()
    _test_city_link_transit_network()
    _test_extended_campaign_and_dispatch_systems()
    _test_civilian_assistance_loop()
    _test_recurring_city_events()
    _test_animated_city_event_beacons()
    _test_city_event_rewards()
    _test_pedestrian_aware_traffic()
    _test_traffic_following_uses_each_vehicle_index()
    _test_extended_campaign_progression()
    _test_extended_campaign_chapters()
    _test_earlier_civic_progress_is_credited()
    _test_faction_perk_economy()
    _test_vehicle_mission_requires_driving()
    _test_police_drone_search_memory()
    _test_coordinated_police_and_drone_scanning()
    _test_police_units_share_last_known_position()
    _test_gang_surround_movement()
    _test_gang_attack_cadence_is_staggered()
    _test_gang_members_use_distinct_combat_roles()
    _test_gang_commanders_rally_nearby_allies()
    _test_persistent_district_territory_control()
    _test_live_district_control_signage()
    _test_district_control_changes_pedestrian_behavior()
    _test_city_link_tram_journey()
    _test_repeatable_side_contracts()
    _test_advanced_combat_side_contracts()
    _test_enemy_defeats_change_rival_faction_reputation()
    _test_side_contract_hud()
    _test_additional_named_residents()
    _test_expanded_fashion_archetypes()
    _test_ambient_pedestrian_activities()
    _test_pedestrian_social_behavior()
    _test_hip_hop_futurist_npc_style()
    _test_npc_voice_profiles_and_dialogue()
    _test_npc_activity_aware_dialogue()
    _test_resident_memory_deduplication_and_recall()
    _test_expanded_npc_visuals_and_crowd_capacity()
    _test_adaptive_mobile_crowd_budget()
    _test_expanded_ambient_npc_activities()
    _test_citizens_visit_civic_destinations()
    _test_dynamic_day_night_cycle()
    _test_civilian_fear_response()
    _test_civilians_witness_player_combat()
    _test_civilian_witnesses_remember_player_violence()
    _test_civilian_relationship_status_and_dialogue()
    _test_resident_friendship_bonds()
    _test_friend_group_event_gathering()
    _test_city_event_attendees_form_social_bonds()
    _test_close_friends_share_routine_routes()
    _test_nightlife_district_activities()
    _test_friends_react_to_danger_together()
    _test_signalized_traffic()
    _test_resident_schedule_matches_city_day()
    _test_store_catalog_selection()
    _test_store_quote_affordability_and_discount()
    _test_interior_stock_browsing_and_terminal()
    _test_witness_police_reporting()
    _test_denser_ambient_traffic()
    _test_vehicle_crash_damage_and_repair()
    _test_vehicle_repair_credit_transaction()
    _test_dynamic_weather_cycle()
    _test_weather_changes_citizen_behavior()
    _test_weather_hud_indicator()
    _test_police_dispatch_clock_is_declared_once()
    _test_clinic_treatment_credit_transaction()
    _test_interior_staff_and_customer_population()
    _test_interior_role_specific_welcome_dialogue()
    _test_business_contact_first_meeting_rewards_once()
    _test_business_service_side_contract_progress()
    _test_business_contact_save_persistence()
    _test_interior_customer_activity_cycle()
    _test_interior_customer_facing_animation()
    print("MISSION PROGRESSION TESTS PASSED")
    quit()


func _test_player_commercial_movement_and_camera() -> void:
    var player_source := FileAccess.get_file_as_string("res://scripts/player.gd")
    assert(player_source.contains("SpringArm3D.new()"), "The third-person camera needs collision-aware camera shortening.")
    assert(player_source.contains("ground_acceleration"), "Player movement should accelerate instead of snapping instantly to full speed.")
    assert(player_source.contains("ground_braking"), "Player movement should decelerate smoothly when input is released.")
    assert(player_source.contains("air_control"), "Air steering should be weaker than grounded steering.")
    assert(player_source.contains("jump_buffer_timer"), "Jump input should be buffered for responsive platforming.")
    assert(player_source.contains("coyote_timer"), "Jumping should allow a short grace window after leaving an edge.")


func _test_combat_animation_and_hud_visual_polish() -> void:
    var player_source := FileAccess.get_file_as_string("res://scripts/player.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(player_source.contains("RightCombatArm"), "Player combat should have a visible arm rig.")
    assert(player_source.contains("attack_animation_timer"), "Punches should animate with a timed follow-through.")
    assert(player_source.contains("CombatGlove"), "The combat rig should include a readable glove silhouette.")
    assert(world_source.contains("HUDHeaderPanel"), "The HUD should have a structured dark header panel.")
    assert(world_source.contains("HUDControlsPanel"), "Touch controls should sit over a legible control backing.")
    assert(world_source.contains("func _style_hud_button"), "Interactive HUD buttons should share a consistent visual style.")
    assert(world_source.contains("set_corner_radius_all(8)"), "HUD buttons should use softened commercial UI corners.")


func _test_enemy_combat_feedback_and_telegraphs() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains('enemy.set_meta("hit_stun", 0.24)'), "Enemies should briefly react to confirmed hits.")
    assert(world_source.contains("var knockback_force := 4.2 + float(maxi(0, combo_step - 1)) * 1.1"), "Combo finishers should push enemies farther back.")
    assert(world_source.contains("Vector3.UP * (1.15 + float(maxi(0, combo_step - 1)) * 0.18)"), "Combo finishers should add a slightly stronger vertical launch.")
    assert(world_source.contains('enemy.set_meta("attack_windup", 0.38)'), "Hostile attacks should have a readable wind-up.")
    assert(world_source.contains('enemy.set_meta("attack_pending", true)'), "Telegraphed attacks should resolve from a pending strike state.")
    assert(world_source.contains("STREET CREW STRIKE"), "The combat loop should communicate when a telegraphed strike lands.")
    assert(world_source.contains("flash_tween.tween_property"), "Confirmed hits should have a brief visual flash.")


func _test_three_hit_combo_chain() -> void:
    var player_script: GDScript = load("res://scripts/player.gd")
    var fighter: CharacterBody3D = player_script.new()
    get_root().add_child(fighter)
    fighter.call("attack")
    assert(int(fighter.get_meta("combo_step", 0)) == 1, "A fresh attack should start combo step one.")
    assert(is_equal_approx(float(fighter.get_meta("combo_damage_multiplier", 0.0)), 1.0), "The opening strike should use base damage.")
    fighter.set("attack_cooldown", 0.0)
    fighter.call("attack")
    assert(int(fighter.get_meta("combo_step", 0)) == 2, "A follow-up inside the combo window should advance to step two.")
    assert(is_equal_approx(float(fighter.get_meta("combo_damage_multiplier", 0.0)), 1.25), "The second strike should deal 25 percent bonus damage.")
    fighter.set("attack_cooldown", 0.0)
    fighter.call("attack")
    assert(int(fighter.get_meta("combo_step", 0)) == 3, "The third consecutive strike should reach the finisher.")
    assert(is_equal_approx(float(fighter.get_meta("combo_damage_multiplier", 0.0)), 1.6), "The finisher should deal 60 percent bonus damage.")
    assert(is_equal_approx(float(fighter.get("attack_animation_duration")), 0.29), "The finisher arm animation should use its extended swing duration.")
    assert(float(fighter.get("combo_window_timer")) > 0.0, "A successful combo should leave a short continuation window.")
    fighter.queue_free()


func _test_guard_reduces_incoming_damage() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var player_script: GDScript = load("res://scripts/player.gd")
    var services: Node = service_script.new()
    var player := CharacterBody3D.new()
    player.set_script(player_script)
    player.set("blocking", true)
    services.set("player", player)
    services.set("health", 100.0)
    services.call("apply_damage", 20.0, "TEST ATTACK")
    assert(is_equal_approx(float(services.get("health")), 93.0), "Holding guard should reduce a 20-point hit to 7 damage.")
    player.set("blocking", false)
    services.call("apply_damage", 20.0, "TEST ATTACK")
    assert(is_equal_approx(float(services.get("health")), 73.0), "Unguarded hits should retain their full damage.")
    player.free()
    services.free()


func _test_enemy_health_bar_and_neon_rendering() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains("HealthBarRoot"), "Hostile characters should display a health bar.")
    assert(world_source.contains('get_node_or_null("HealthBarRoot/HealthFill")'), "Damage should update the visible enemy health fill.")
    assert(world_source.contains("health_fill.scale.x = health_ratio"), "Enemy health bars should shrink proportionally to remaining health.")
    assert(world_source.contains("city_environment.glow_enabled = true"), "Neon signage should use restrained scene glow.")
    assert(world_source.contains('city_key_light.shadow_enabled = not OS.has_feature("mobile")'), "Desktop shadows should be enabled while mobile rendering protects frame time.")


func _test_dodge_evade_and_mobile_control() -> void:
    var player_source := FileAccess.get_file_as_string("res://scripts/player.gd")
    var service_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(player_source.contains("func dodge()"), "The player should have a dedicated dodge action.")
    assert(player_source.contains("dodge_cooldown = 0.9"), "Dodging should have a cooldown to prevent unlimited evasion.")
    assert(player_source.contains("dodge_timer = 0.28"), "Dodging should have a short, bounded evade window.")
    assert(service_source.contains('player.call("is_dodging")'), "Incoming hits should respect the dodge window.")
    assert(world_source.contains('Callable(player, "dodge")'), "The mobile HUD should expose the dodge action.")

func _test_district_mission_counts_only_unique_visits() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("mission_index", 10)
    services.call("record_district_visit", "Neon Market")
    services.call("record_district_visit", "Neon Market")
    assert(int(services.get("mission_progress")) == 1, "A repeated district must not count twice.")
    services.call("record_district_visit", "Glassline Financial")
    assert(int(services.get("mission_progress")) == 2, "Two unique districts should produce 2/3 progress.")
    services.call("record_district_visit", "Foundry Row")
    assert(int(services.get("mission_index")) == 11, "Three unique districts should complete the campaign.")
    services.free()

func _test_early_exploration_is_credited() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("mission_index", 9)
    var discovered: Array[String] = ["Neon Market", "Glassline Financial", "Foundry Row"]
    services.set("discovered_districts", discovered)
    services.call("_complete_mission")
    assert(int(services.get("mission_index")) == 11, "Previously mapped districts should auto-complete the final exploration mission.")
    services.free()

func _test_district_plazas_match_population_regions() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    var population_source := FileAccess.get_file_as_string("res://scripts/population_manager.gd")
    var plaza_centers: Array[String] = [
        "Vector3(-58.0, 0.0, -58.0)",
        "Vector3(58.0, 0.0, -58.0)",
        "Vector3(-58.0, 0.0, 58.0)",
        "Vector3(58.0, 0.0, 58.0)",
        "Vector3(0.0, 0.0, -82.0)",
        "Vector3(0.0, 0.0, 82.0)"
    ]
    for center in plaza_centers:
        assert(world_source.contains(center), "World district gateway/discovery is missing plaza " + center)
        assert(population_source.contains(center), "Resident district assignment is missing plaza " + center)
    assert(not world_source.contains("Vector3(-46.0, 0.0, -46.0)"), "District gateways must not remain inside building footprints.")

func _test_vehicle_and_police_system_hooks_exist() -> void:
    var vehicle_source := FileAccess.get_file_as_string("res://scripts/vehicle.gd")
    var services_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    assert(vehicle_source.contains("@export var acceleration"), "Driveable vehicles need tunable acceleration.")
    assert(vehicle_source.contains("@export var braking_force"), "Driveable vehicles need tunable braking.")
    assert(vehicle_source.contains("rolling_drag"), "Vehicles need coasting drag.")
    assert(vehicle_source.contains("bank_target"), "Aircraft should bank while steering.")
    assert(services_source.contains("last_known_player_position"), "Police must retain the last known player position.")
    assert(services_source.contains("search_radius"), "Police must search after losing sight of the player.")

func _test_vehicle_visual_feedback() -> void:
    var vehicle_script: GDScript = load("res://scripts/vehicle.gd")
    var vehicle_source := FileAccess.get_file_as_string("res://scripts/vehicle.gd")
    assert(vehicle_source.contains("var lift_authority := clampf(speed_ratio / 0.35, 0.0, 1.0)"), "Aircraft lift should require forward airspeed for takeoff.")
    assert(vehicle_source.contains("var aerodynamic_lift := _gravity * lift_authority"), "Aircraft should generate wing lift from forward airspeed and lose lift as it slows.")
    assert(vehicle_source.contains("var lift_target := lift * 10.0 * lift_authority + aerodynamic_lift - _gravity"), "Aircraft vertical motion should balance pilot lift, wing lift and gravity.")
    assert(vehicle_source.contains("if impact_vertical_speed <= -7.5 and crash_damage_cooldown <= 0.0:"), "Hard aircraft landings should trigger impact damage.")
    assert(vehicle_source.contains("var landing_damage := clampf((absf(impact_vertical_speed) - 6.0) * 2.4, 4.0, 35.0)"), "Landing damage should scale with touchdown speed and remain capped.")
    var car: CharacterBody3D = vehicle_script.new()
    car.set("is_aircraft", false)
    car.call("_build_vehicle")
    var wheels: Array = car.get("_wheels")
    assert(wheels.size() == 4, "Cars should build four animated wheels.")
    car.set("current_speed", 12.0)
    car.set("vehicle_health", 40.0)
    car.call("_animate_vehicle_visuals", 0.1, 0.5)
    assert(absf(float(wheels[0].rotation.x)) > 0.001, "Car wheels should visibly rotate while moving.")
    assert(absf(float(wheels[0].rotation.y)) > 0.001, "Front wheels should visibly turn with steering input.")
    var body_mesh := car.get_child(0) as MeshInstance3D
    var body_material := body_mesh.material_override as StandardMaterial3D
    assert(body_material.emission_energy_multiplier > 1.2, "Vehicle damage should intensify its visual warning glow.")
    car.free()
    var aircraft: CharacterBody3D = vehicle_script.new()
    aircraft.set("is_aircraft", true)
    aircraft.call("_build_vehicle")
    var thrusters: Array = aircraft.get("_thruster_materials")
    assert(thrusters.size() == 2, "Aircraft should build two engine thruster effects.")
    aircraft.set("current_speed", 20.0)
    aircraft.call("_animate_vehicle_visuals", 0.1)
    assert(float(thrusters[0].emission_energy_multiplier) > 0.75, "Aircraft engine glow should respond to throttle speed.")
    aircraft.free()

func _test_procedural_city_audio() -> void:
    var audio_source := FileAccess.get_file_as_string("res://scripts/audio_director.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(audio_source.contains("AudioStreamWAV.LOOP_FORWARD"), "City ambience should loop continuously.")
    assert(audio_source.contains("func play_purchase()"), "Purchases should have a dedicated confirmation sound.")
    assert(audio_source.contains("func play_warning()"), "Failed purchases and wrecks should have an audible warning cue.")
    assert(world_source.contains("func _build_audio() -> void:"), "The world should initialize its audio director.")
    assert(world_source.contains('audio_director.call("play_purchase")'), "Successful shop purchases should trigger audio feedback.")
    var audio_script: GDScript = load("res://scripts/audio_director.gd")
    var director: Node = audio_script.new()
    var ambience: AudioStreamWAV = director.call("_make_ambience")
    assert(ambience.data.size() == 22050 * 8 * 2, "The generated city ambience should contain eight seconds of 16-bit mono audio.")
    assert(ambience.loop_end == 22050 * 8, "The ambience loop should cover the complete generated buffer.")
    var cue: AudioStreamWAV = director.call("_make_tone", 440.0, 880.0, 0.2, 0.2)
    assert(cue.data.size() > 0, "Gameplay sound cues should generate valid audio samples.")
    director.free()


func _test_citizen_procedural_animation_exists() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    assert(citizen_source.contains("func _animate_citizen"), "Citizens need a procedural animation update.")
    assert(citizen_source.contains("_left_leg.rotation.x"), "Citizen walk cycles must animate leg movement.")
    assert(citizen_source.contains("_right_arm.rotation.x"), "Citizen walk cycles must animate opposing arm movement.")

func _test_streamed_resident_memory_persistence() -> void:
    var population_source := FileAccess.get_file_as_string("res://scripts/population_manager.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(population_source.contains("func _capture_resident_record"), "Streamed residents must save their personal memory before despawning.")
    assert(population_source.contains("func _restore_resident_record"), "Streamed residents must recover their personal memory when they return.")
    assert(population_source.contains("func get_save_data"), "Population manager must expose persistent save data.")
    assert(population_source.contains("func load_save_data"), "Population manager must restore persistent save data.")
    assert(world_source.contains('data["population_manager"] = population_manager.call("get_save_data")'), "World saves must include streamed resident records.")
    assert(world_source.contains('population_manager.call("load_save_data"'), "World loads must restore streamed resident records.")

func _test_crowd_lifelike_movement_hooks() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    var population_source := FileAccess.get_file_as_string("res://scripts/population_manager.gd")
    assert(citizen_source.contains("func _get_crowd_avoidance"), "Pedestrians need local crowd avoidance.")
    assert(citizen_source.contains("lerp_angle(rotation.y"), "Pedestrians should turn smoothly toward their direction of travel.")
    assert(citizen_source.contains("_movement_blend"), "Walk cycles should blend naturally when starting and stopping.")
    assert(citizen_source.contains("_idle_clock"), "Pedestrians need subtle idle movement while waiting.")
    assert(citizen_source.contains("HeadLookPivot"), "Residents need an independently animated head pivot.")
    assert(citizen_source.contains("target_head_yaw"), "Residents should make subtle head scans while idle.")
    assert(citizen_source.contains("district_watchfulness * 0.2"), "Street tension should influence resident scanning intensity.")
    assert(population_source.contains("const MAX_STREAMED_RESIDENTS: int = 96"), "Crowd streaming should support a denser nearby city population.")

func _test_ambient_pedestrian_activities() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    assert(citizen_source.contains("func _choose_ambient_activity"), "Pedestrians need varied ambient activities.")
    assert(citizen_source.contains("\"phone\""), "Some pedestrians should check personal devices.")
    assert(citizen_source.contains("\"stretch\""), "Idle pedestrians should sometimes stretch.")
    assert(citizen_source.contains("\"work_gesture\""), "Service workers should have work-specific gestures.")
    assert(citizen_source.contains("_phone_prop.visible = _activity_name == \"phone\""), "Phone prop should only appear during phone activity.")

func _test_pedestrian_social_behavior() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    assert(citizen_source.contains("func _find_social_partner"), "Pedestrians should identify nearby idle neighbors.")
    assert(citizen_source.contains("_activity_name = \"chat\""), "Pedestrians should sometimes stop and talk in pairs.")
    assert(citizen_source.contains("_right_arm.rotation.x = sin(_idle_clock * 2.2)"), "Conversation should include natural hand gestures.")
    assert(citizen_source.contains("walk_speed *= 1.28"), "Runners and couriers should move faster than ordinary pedestrians.")

func _test_vehicle_crash_damage_and_repair() -> void:
    var vehicle_source := FileAccess.get_file_as_string("res://scripts/vehicle.gd")
    assert(vehicle_source.contains("var vehicle_health: float = 100.0"), "Vehicles need a health pool.")
    assert(vehicle_source.contains("vehicle_damaged.emit"), "Vehicle impacts must report damage to the game.")
    assert(vehicle_source.contains("wrecked = true"), "A vehicle must become undriveable when destroyed.")
    assert(vehicle_source.contains("func repair_vehicle"), "Destroyed vehicles need a recovery/repair path.")

func _test_vehicle_repair_credit_transaction() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("credits", 150)
    assert(bool(services.call("spend_credits", 100, "TEST REPAIR")), "A repair should succeed when the player can afford it.")
    assert(int(services.get("credits")) == 50, "Repair payment must deduct the exact cost.")
    assert(not bool(services.call("spend_credits", 100, "TEST REPAIR")), "A repair must fail when funds are insufficient.")
    assert(int(services.get("credits")) == 50, "A failed repair must not change the balance.")
    services.free()

func _test_hip_hop_futurist_npc_style() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    assert(citizen_source.contains("Neo-Hip-Hop"), "NPC style library needs original hip-hop fashion archetypes.")
    assert(citizen_source.contains("if _rng.randf() < 0.36"), "Hip-hop and future streetwear should appear throughout the population.")
    assert(citizen_source.contains("func _build_hiphop_futurist_details"), "Futuristic streetwear needs distinct procedural clothing details.")
    assert(citizen_source.contains("OversizedHoodie"), "Some residents should wear oversized streetwear silhouettes.")
    assert(citizen_source.contains("CustomEmblem"), "Luxury street looks should use original fictional insignia.")
    assert(citizen_source.contains('choices.append("dance")'), "Music and nightlife residents should sometimes dance.")
    assert(citizen_source.contains('_activity_name == "fit_check"'), "Fashion-forward residents should show off their outfits.")
    assert(citizen_source.contains("LeftCustomSneaker"), "Residents should have varied custom sneaker designs.")

func _test_npc_voice_profiles_and_dialogue() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    assert(citizen_source.contains("var speech_profile: String"), "Citizens need individual speech profiles.")
    assert(citizen_source.contains("func _choose_speech_profile"), "Speech profiles must be assigned per resident.")
    assert(citizen_source.contains("func _voice_opening"), "NPCs need varied conversational openings.")
    assert(citizen_source.contains("func _voice_flavor"), "NPC dialogue needs distinct slang and cadence.")
    assert(citizen_source.contains("func update_district_control(tier: String)"), "Residents must receive live neighborhood control updates.")
    assert(citizen_source.contains("func _district_control_dialogue()"), "Residents must comment on the current neighborhood situation.")
    assert(citizen_source.contains("district_line"), "Spoken dialogue must include local territory context.")
    assert(citizen_source.contains("speech_profile = profiles[voice_rng.randi_range"), "Voice style must be generated independently per resident.")
    assert(citizen_source.contains("return citizen_name + \": \" + _voice_flavor"), "Player conversations must use each NPC's voice profile.")

func _test_npc_activity_aware_dialogue() -> void:
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var citizen: CharacterBody3D = citizen_script.new()
    citizen.set("speech_profile", "Modern City Casual")
    citizen.set("personality", "Creative")
    citizen.set("_activity_name", "dance")
    var activity_line := str(citizen.call("_current_context_line"))
    assert(activity_line.contains("sound on this block"), "Dancing residents should mention the local music scene.")
    citizen.set("weather_condition", "STORM")
    assert(str(citizen.call("_current_context_line")).contains("electric storm"), "Residents should acknowledge severe weather in conversation.")
    citizen.set("panic_timer", 2.0)
    assert(str(citizen.call("_current_context_line")).contains("shaken up"), "Residents should acknowledge nearby danger while frightened.")
    citizen.free()

func _test_resident_memory_deduplication_and_recall() -> void:
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var citizen: CharacterBody3D = citizen_script.new()
    citizen.call("remember_event", "you helped me")
    citizen.call("remember_event", "we met at the market")
    citizen.call("remember_event", "you helped me")
    var memories: Array = citizen.get("memory")
    assert(memories.size() == 2, "Repeating an event should refresh it instead of duplicating the memory.")
    assert(str(memories[1]) == "you helped me", "A repeated event should become the most recent memory.")
    var summary := str(citizen.call("_recent_memory_summary"))
    assert(summary.contains("we met at the market") and summary.contains("you helped me"), "Dialogue should recall the two most recent distinct events.")
    for index in range(10):
        citizen.call("remember_event", "unique event " + str(index))
    assert(citizen.get("memory").size() == 8, "Resident memory should remain bounded to eight recent events.")
    citizen.free()

func _test_expanded_npc_visuals_and_crowd_capacity() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    var population_source := FileAccess.get_file_as_string("res://scripts/population_manager.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(citizen_source.contains("Neo-Soul Stylist"), "NPC style library needs more original fashion identities.")
    assert(citizen_source.contains("CurlyHairMass"), "NPCs need additional curly hair silhouettes.")
    assert(citizen_source.contains("SideBraid"), "NPCs need braid silhouettes.")
    assert(citizen_source.contains("AfroSilhouette"), "NPCs need additional hair shape diversity.")
    assert(population_source.contains("MAX_STREAMED_RESIDENTS: int = 96"), "Nearby city crowd capacity should increase.")
    assert(world_source.contains("environment.fog_enabled = true"), "City environment needs atmospheric depth.")
    assert(world_source.contains("var neon_fill := OmniLight3D.new()"), "City needs additional ambient neon illumination.")
    assert(world_source.contains("func _build_streetscape"), "City needs street furniture and public-space details.")
    assert(world_source.contains("AFTERGLOW TRANSIT"), "City needs transit shelters.")
    assert(world_source.contains("CITY LINK"), "City needs interactive-looking wayfinding landmarks.")
    assert(world_source.contains("func _build_rooftop_silhouette"), "City skyline needs rooftop detail.")
    assert(world_source.contains("citizen.call(\"update_district_control\", citizen_tier)"), "The world must synchronize live territory state with residents.")
    assert(world_source.contains("var roof_position := Vector3(float(grid.x) * 23.0, height, float(grid.y) * 23.0)"), "Rooftop details must align to procedural building heights.")

func _test_expanded_ambient_npc_activities() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    assert(citizen_source.contains('choices.append("listen_music")'), "Music fans need a listening activity.")
    assert(citizen_source.contains('choices.append("take_photo")'), "Creative residents need a photography activity.")
    assert(citizen_source.contains('choices.append("exercise")'), "Fitness-minded residents need exercise activity.")
    assert(citizen_source.contains('choices.append("street_perform")'), "Street performers need a performance activity.")
    assert(citizen_source.contains('elif _activity_name == "listen_music"'), "Music listening needs its own idle animation.")
    assert(citizen_source.contains('elif _activity_name == "take_photo"'), "Taking photos needs its own pose.")
    assert(citizen_source.contains('elif _activity_name == "exercise"'), "Exercise needs a movement animation.")
    assert(citizen_source.contains('elif _activity_name == "street_perform"'), "Street performances need a distinct animation.")
    assert(citizen_source.contains('choices.append("read")'), "Students and knowledge workers need reading downtime.")
    assert(citizen_source.contains('choices.append("eat")'), "Food workers need eating downtime.")
    assert(citizen_source.contains('elif _activity_name == "read"'), "Reading needs a distinct pose.")
    assert(citizen_source.contains('elif _activity_name == "eat"'), "Eating needs a distinct pose.")

func _test_denser_ambient_traffic() -> void:
    var traffic_source := FileAccess.get_file_as_string("res://scripts/traffic_director.gd")
    assert(traffic_source.contains("for i in range(8):"), "City traffic needs additional cross-avenue vehicles.")
    assert(traffic_source.contains("Extra cross-avenue traffic"), "Additional traffic should use a separate road stream.")
    assert(traffic_source.contains("for i in range(8):"), "Ambient air traffic should populate the skyline with multiple shuttles.")
    assert(traffic_source.contains("var altitude := 22.0 + float(i % 4) * 5.0"), "Air traffic should use varied flight levels.")

func _test_citizens_visit_civic_destinations() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(citizen_source.contains("func _get_civic_destination"), "Citizens need a public destination routine.")
    assert(world_source.contains("Aiko Tanaka") and world_source.contains("Zeke Washington"), "The city needs a wider named resident cast.")
    assert(world_source.contains("Jamal Okoye") and world_source.contains("Kira Van Dijk"), "The expanded cast needs distinct new occupations and identities.")
    assert(world_source.contains("var lane_x := -15.0") and world_source.contains("var lane_z := -70.0"), "The expanded named cast must remain inside the playable city footprint.")
    assert(citizen_source.contains("record_clip") and citizen_source.contains("inspect_gear"), "Citizens need contextual ambient activities.")
    assert(citizen_source.contains("wave_greet") and citizen_source.contains("practice_move"), "Citizens need greeting and practice animations.")
    assert(citizen_source.contains('Vector3(-38.0, 1.0, 44.0)'), "Healthcare workers should visit the city clinic.")
    assert(citizen_source.contains('Vector3(0.0, 1.0, 44.0)'), "Fitness residents should visit the dojo.")
    assert(citizen_source.contains('Vector3(25.0, 1.0, -28.0)'), "Technology workers should visit the tech store.")
    assert(citizen_source.contains('Vector3(-15.0, 1.0, -34.0)'), "Transit workers should visit public transport.")
    assert(citizen_source.contains("phase == 2 and abs(citizen_name.hash()) % 4 != 0"), "Residents should include civic trips in their daily cycle.")

func _test_dynamic_day_night_cycle() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains("func _process(delta: float) -> void:"), "World needs a live environment update.")
    assert(world_source.contains("city_clock = fposmod(city_clock + delta * 0.0035, TAU)"), "The city needs a continuous day/night clock.")
    assert(world_source.contains("city_environment.ambient_light_energy = lerpf"), "Ambient lighting should change with daylight.")
    assert(world_source.contains("city_sky_material.sky_top_color ="), "Sky colors should transition over the day.")
    assert(world_source.contains("city_key_light.light_energy ="), "Directional sunlight should track the time of day.")

func _test_civilian_fear_response() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(citizen_source.contains('add_to_group("city_citizens")'), "All streamed and named residents should be discoverable by threat scans.")
    assert(citizen_source.contains("func react_to_danger(threat_position: Vector3) -> void:"), "Citizens need a civilian danger response.")
    assert(citizen_source.contains("panic_timer = 5.5"), "Bystanders should flee for a finite panic window.")
    assert(citizen_source.contains("Witnessed violence nearby"), "Residents should remember nearby violence.")
    assert(world_source.contains("func _update_civilian_threats(delta: float) -> void:"), "The world should scan for nearby civilian threats.")
    assert(world_source.contains("citizen.call(\"react_to_danger\", enemy.global_position)"), "Hostile NPCs should trigger nearby civilian flight.")

func _test_civilians_witness_player_combat() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains("func _notify_civilians_of_violence() -> void:"), "The world needs a civilian witness response to player violence.")
    assert(world_source.contains("_notify_civilians_of_violence()\n    var target"), "Player attacks should alert nearby witnesses.")
    assert(world_source.contains('distance_squared_to(player.global_position) <= 324.0'), "Witness response should be limited to nearby residents.")
    assert(world_source.contains('citizen.call("react_to_danger", player.global_position)'), "Witnesses should flee and remember violence.")

func _test_civilian_witnesses_remember_player_violence() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(citizen_source.contains("func witness_player_violence(threat_position: Vector3) -> void:"), "Civilian witnesses need a dedicated crime-memory response.")
    assert(citizen_source.contains('remember_event("I saw you start a fight nearby")'), "Witnesses should retain a specific memory of player violence.")
    assert(citizen_source.contains('known_player_actions["threaten"]'), "Witnessed violence should affect how a resident tracks player behavior.")
    assert(world_source.contains('citizen.call("witness_player_violence", player.global_position)'), "The combat witness system should notify residents through their memory response.")
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var witness := CharacterBody3D.new()
    witness.set_script(citizen_script)
    witness.call("witness_player_violence", Vector3(-5.0, 0.0, 0.0))
    assert(witness.get("memory").has("I saw you start a fight nearby"), "A witness should store the actual incident in resident memory.")
    assert(int(witness.get("known_player_actions").get("threaten", 0)) == 1, "A witness should count the player's violent action.")
    assert(float(witness.get("relationship")) < 0.0, "Witnessing player violence should reduce trust.")
    assert(float(witness.get("panic_timer")) > 0.0, "A witness should enter a panic response.")
    witness.free()

func _test_civilian_relationship_status_and_dialogue() -> void:
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var citizen: CharacterBody3D = citizen_script.new()
    citizen.set("citizen_name", "Test Resident")
    citizen.set("relationship", 0.0)
    assert(str(citizen.call("get_relationship_status")) == "NEUTRAL", "New residents should begin neutral.")
    citizen.call("react_to_player_action", "help")
    assert(str(citizen.call("get_relationship_status")) == "FRIENDLY", "Helping a resident should move their relationship into friendly standing.")
    var friendly_dialogue: String = citizen.call("speak_to_player")
    assert(friendly_dialogue.contains("treats people right") or friendly_dialogue.contains("Good to see you again"), "Positive relationships should influence the resident's greeting.")
    citizen.call("react_to_player_action", "threaten")
    citizen.call("react_to_player_action", "threaten")
    assert(str(citizen.call("get_relationship_status")) == "DISTRUSTFUL" or str(citizen.call("get_relationship_status")) == "HOSTILE", "Repeated threats should move the resident into distrust or hostility.")
    var hostile_dialogue: String = citizen.call("speak_to_player")
    assert(hostile_dialogue.contains("trust") or hostile_dialogue.contains("remember"), "Negative relationships should change the resident's response.")
    citizen.free()


func _test_resident_friendship_bonds() -> void:
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var first: CharacterBody3D = citizen_script.new()
    var second: CharacterBody3D = citizen_script.new()
    first.set("citizen_name", "Ari Test")
    second.set("citizen_name", "Mika Test")
    first.call("record_social_interaction", second)
    first.call("record_social_interaction", second)
    first.call("record_social_interaction", second)
    assert(float(first.call("get_social_bond", "Mika Test")) >= 0.23, "Repeated social interactions should build a friendship bond.")
    assert(str(first.call("get_social_status", "Mika Test")) == "FRIEND", "A growing bond should be recognized as a friendship.")
    first.call("record_social_interaction", second)
    first.call("record_social_interaction", second)
    first.call("record_social_interaction", second)
    first.call("record_social_interaction", second)
    first.call("record_social_interaction", second)
    first.call("record_social_interaction", second)
    assert(str(first.call("get_social_status", "Mika Test")) == "CLOSE FRIEND", "Sustained social contact should build a close friendship.")
    first.free()
    second.free()


func _test_city_event_attendees_form_social_bonds() -> void:
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var root := Node3D.new()
    get_root().add_child(root)
    var first: CharacterBody3D = citizen_script.new()
    var second: CharacterBody3D = citizen_script.new()
    first.set("citizen_name", "Event Resident A")
    second.set("citizen_name", "Event Resident B")
    root.add_child(first)
    root.add_child(second)
    first.global_position = Vector3.ZERO
    second.global_position = Vector3(2.0, 0.0, 0.0)
    first.set("event_timer", 20.0)
    second.set("event_timer", 20.0)
    first.set_meta("attending_city_event", "AFTERGLOW BLOCK PARTY")
    second.set_meta("attending_city_event", "AFTERGLOW BLOCK PARTY")
    first.call("_update_event_socializing")
    assert(is_equal_approx(float(first.call("get_social_bond", "Event Resident B")), 0.08), "Nearby attendees should form a reciprocal social bond.")
    assert(is_equal_approx(float(second.call("get_social_bond", "Event Resident A")), 0.08), "Both attendees should remember the new connection.")
    assert(str(first.get("_activity_name")) == "chat" and str(second.get("_activity_name")) == "chat", "Stationary event attendees should visibly enter a mutual conversation.")
    assert(first.get("_social_partner") == second and second.get("_social_partner") == first, "Both attendees should face the same conversation partner.")
    first.call("_update_event_socializing")
    second.call("_update_event_socializing")
    assert(is_equal_approx(float(first.call("get_social_bond", "Event Resident B")), 0.08), "Repeated physics frames from either attendee must not farm the same event introduction.")
    second.set_meta("attending_city_event", "HARBOR SOUNDCLASH")
    first.call("_update_event_socializing")
    assert(is_equal_approx(float(first.call("get_social_bond", "Event Resident B")), 0.08), "Residents at different events must not socialize together.")
    root.free()


func _test_close_friends_share_routine_routes() -> void:
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var first: CharacterBody3D = citizen_script.new()
    var second: CharacterBody3D = citizen_script.new()
    first.set("citizen_name", "Route Friend A")
    second.set("citizen_name", "Route Friend B")
    first.position = Vector3.ZERO
    second.position = Vector3(3.0, 0.0, 0.0)
    first.set("_last_routine_phase", 1)
    second.set("_last_routine_phase", 1)
    first.set("social_bonds", {"Route Friend B": 0.8})
    second.set("destination", Vector3(20.0, 0.0, 10.0))
    var shared_route: Vector3 = first.call("_get_friend_route_destination", Vector3(100.0, 0.0, 100.0))
    assert(shared_route.distance_to(second.get("destination")) < 2.1, "Close friends on the same routine phase should travel toward a shared destination.")
    second.set("_last_routine_phase", 2)
    var separate_route: Vector3 = first.call("_get_friend_route_destination", Vector3(100.0, 0.0, 100.0))
    assert(separate_route == Vector3(100.0, 0.0, 100.0), "Residents on different routine phases should keep independent destinations.")
    first.free()
    second.free()


func _test_friends_react_to_danger_together() -> void:
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var crowd := Node3D.new()
    root.add_child(crowd)
    var friend: CharacterBody3D = citizen_script.new()
    var bystander: CharacterBody3D = citizen_script.new()
    friend.set("citizen_name", "Friend In Danger")
    bystander.set("citizen_name", "Nearby Friend")
    friend.position = Vector3.ZERO
    bystander.position = Vector3(4.0, 0.0, 0.0)
    friend.set("social_bonds", {"Nearby Friend": 0.5})
    bystander.set("social_bonds", {"Friend In Danger": 0.5})
    crowd.add_child(friend)
    crowd.add_child(bystander)
    friend.call("react_to_danger", Vector3(-2.0, 0.0, 0.0))
    assert(float(friend.get("panic_timer")) > 0.0, "The threatened resident should flee.")
    assert(float(bystander.get("panic_timer")) > 0.0, "A nearby friend should react to danger affecting a friend.")
    var stranger: CharacterBody3D = citizen_script.new()
    stranger.set("citizen_name", "Unrelated Stranger")
    stranger.position = Vector3(5.0, 0.0, 0.0)
    crowd.add_child(stranger)
    stranger.call("react_to_friend_danger", friend, Vector3.ZERO)
    assert(float(stranger.get("panic_timer")) == 0.0, "Unconnected bystanders should not receive the friendship-specific reaction.")
    crowd.queue_free()


func _test_nightlife_district_activities() -> void:
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var citizen: CharacterBody3D = citizen_script.new()
    citizen.set("district_name", "Neon Night Market")
    assert(bool(citizen.call("_is_nightlife_district")), "Night markets should be recognized as nightlife districts.")
    citizen.set("district_name", "Harbor Industrial")
    assert(not bool(citizen.call("_is_nightlife_district")), "Ordinary industrial districts should not be treated as nightlife zones.")
    citizen.free()


func _test_friend_group_event_gathering() -> void:
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var first: CharacterBody3D = citizen_script.new()
    var second: CharacterBody3D = citizen_script.new()
    first.set("citizen_name", "Event Friend A")
    second.set("citizen_name", "Event Friend B")
    first.position = Vector3(4.0, 0.0, 4.0)
    second.position = Vector3(5.0, 0.0, 4.0)
    first.set_meta("attending_city_event", "Night Market")
    second.set_meta("attending_city_event", "Night Market")
    first.set("social_bonds", {"Event Friend B": 0.4})
    var gathering: Vector3 = first.call("_get_friend_gathering_position", Vector3.ZERO, "Night Market")
    assert(gathering.distance_to(second.position) < 2.1, "Friends attending the same event should gather near one another.")
    var unrelated: Vector3 = first.call("_get_friend_gathering_position", Vector3.ZERO, "Rooftop Concert")
    assert(unrelated == Vector3.ZERO, "Residents should not follow friends to a different event.")
    first.free()
    second.free()


func _test_signalized_traffic() -> void:
    var traffic_source := FileAccess.get_file_as_string("res://scripts/traffic_director.gd")
    assert(traffic_source.contains("const SIGNAL_PHASE_SECONDS := 9.0"), "Traffic signals need timed phases.")
    assert(traffic_source.contains("func _build_traffic_signals() -> void:"), "The city needs visible traffic signals.")
    assert(traffic_source.contains("func _is_vehicle_stopped_by_signal"), "Road traffic should obey signal phases.")
    assert(traffic_source.contains("if not horizontal_green:\n        return false"), "Vertical traffic should move freely on its green phase.")
    assert(traffic_source.contains("vehicle.position.z < -7.0 and vehicle.position.z > -18.0"), "Vertical traffic should only stop near the intersection.")
    assert(traffic_source.contains("entry.current_speed = move_toward"), "Vehicles should brake and accelerate smoothly at red lights.")
    assert(traffic_source.contains("bool(entry.aircraft)"), "Aircraft should remain independent of road signals.")
    assert(traffic_source.contains('"wheels": wheels'), "Road traffic should include visible wheel meshes.")
    assert(traffic_source.contains("wheel.rotation.x +="), "Traffic wheels should rotate with vehicle speed.")
    assert(traffic_source.contains('"brake_lamps": brake_lamps'), "Vehicles should include rear brake lamps.")
    assert(traffic_source.contains("emission_energy_multiplier = 2.4 if is_braking"), "Brake lamps should brighten when traffic slows.")

func _test_resident_schedule_matches_city_day() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(citizen_source.contains("routine_clock + schedule_offset, 1800.0"), "Resident routines should share the city's 30-minute day.")
    assert(citizen_source.contains("/ 600.0"), "Resident routines should transition through three eight-to-ten-minute day phases.")
    assert(world_source.contains("delta * 0.0035"), "The world day cycle should remain synchronized to the resident schedule.")

func _test_expanded_clothing_store_and_equipment_visuals() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var player_script: GDScript = load("res://scripts/player.gd")
    var services: Node = service_script.new()
    var clothing_items: Array[String] = ["Neon Runner Outfit", "Harbor Deck Jacket", "Solar Nomad Wrap", "Chrome Minimal Suit", "Nightlife Circuit Set", "Foundry Utility Rig"]
    for item_name in clothing_items:
        var item: Dictionary = services.call("get_shop_item", item_name)
        assert(not item.is_empty(), "Every clothing-store selection must exist in the shared shop catalog: " + item_name)
        assert(str(item.get("type", "")) == "clothing", "Every fashion selection must be categorized as clothing.")
    var player := CharacterBody3D.new()
    player.set_script(player_script)
    get_root().add_child(player)
    player.set_meta("outfit_item", "Harbor Deck Jacket")
    player.call("_sync_equipment_visuals")
    assert(player.get_node_or_null("OutfitVisual") != null, "Purchasing a supported outfit must create its visible jacket.")
    assert(player.get_node_or_null("OutfitTrim") != null, "Purchased outfits must include their accent trim.")
    player.set_meta("outfit_item", "Chrome Minimal Suit")
    player.call("_sync_equipment_visuals")
    assert(player.get_node_or_null("OutfitVisual") != null, "Changing outfits must rebuild the visible equipment.")
    assert(player.get_node_or_null("OutfitTrim") != null, "Changing outfits must rebuild the outfit trim.")
    var trim_count := 0
    for child in player.get_children():
        if child.name == "OutfitTrim":
            trim_count += 1
    assert(trim_count == 1, "Changing outfits repeatedly in one frame must not leave duplicate trim nodes.")
    player.set_meta("outfit_item", "Nightlife Circuit Set")
    player.call("_sync_equipment_visuals")
    trim_count = 0
    for child in player.get_children():
        if child.name == "OutfitTrim":
            trim_count += 1
    assert(trim_count == 1, "Rapid outfit changes must always keep exactly one trim node.")
    player.free()
    services.free()

func _test_store_catalog_selection() -> void:
    var interior_source := FileAccess.get_file_as_string("res://scripts/interior_manager.gd")
    assert(interior_source.contains('"tech": ["Hoverboard Core", "Jetpack Rig", "Flying Boots"'), "Tech store should expose multiple mobility upgrades.")
    assert(interior_source.contains('"Gundam-Class Frame"'), "Tech store should offer the powered frame.")
    assert(interior_source.contains('"black_market": ["Black Market Access", "Robotic K9 Companion", "Cyberdeck", "Safehouse Key"]'), "The black market should expose a browsable catalog instead of a fixed three-item purchase chain.")
    assert(interior_source.contains("func _interact_with_store_counter(location: String) -> void:"), "Stores need a catalog selection interaction.")
    assert(interior_source.contains("INTERACT AGAIN TO BUY"), "Store selection should require a clear purchase confirmation.")
    assert(interior_source.contains('services.call("purchase", item_name)'), "Confirmed store selection should use the shared credit and inventory transaction.")
    var services_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    assert(services_source.contains("func get_shop_item(item_name: String) -> Dictionary:"), "Storefronts should retrieve catalog details through a public service API.")
    assert(interior_source.contains("func _build_location_dressing"), "Interiors should have a dedicated dressing pass.")
    assert(interior_source.contains("ClothingRack_") and interior_source.contains("Garment_"), "The clothing store should display merchandise.")
    assert(interior_source.contains("TechTerminal_") and interior_source.contains("MedicalBed_"), "Tech and clinic interiors should have distinct fixtures.")
    assert(interior_source.contains("SupplyCrate_") and interior_source.contains("TrainingMat_"), "The black market and dojo should have location-specific props.")
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var interior_script: GDScript = load("res://scripts/interior_manager.gd")
    var services: Node = service_script.new()
    var manager: Node = interior_script.new()
    services.set("inventory", {"clothing": ["Neon Runner Outfit"]})
    manager.set("services", services)
    manager.call("_interact_with_store_counter", "clothing")
    manager.call("_interact_with_store_counter", "clothing")
    var selections: Dictionary = manager.get("shop_selection_index")
    assert(int(selections.get("clothing", 0)) == 1, "An owned item must not trap the player; the clothing catalog should advance after a failed purchase attempt.")
    services.set("credits", 5000)
    services.set("inventory", {"property": ["Black Market Access"], "companion": ["Robotic K9 Companion"], "technology": ["Cyberdeck"]})
    selections["black_market"] = 2
    manager.set("shop_selection_index", selections)
    manager.call("_interact_with_store_counter", "black_market")
    manager.call("_interact_with_store_counter", "black_market")
    selections = manager.get("shop_selection_index")
    assert(int(selections.get("black_market", 0)) == 3, "An owned black-market item must advance to the next selection instead of trapping the player.")
    manager.free()
    services.free()

func _test_store_quote_affordability_and_discount() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("credits", 0)
    var unaffordable: Dictionary = services.call("get_shop_item", "Neon Runner Outfit")
    assert(not bool(unaffordable.get("affordable", true)), "Store quotes should identify items the player cannot afford.")
    assert(not bool(unaffordable.get("can_purchase", true)), "Unaffordable items should not be marked purchasable.")
    assert(str(unaffordable.get("purchase_status", "")).begins_with("NEED "), "The quote should show the remaining credit shortfall.")
    services.set("credits", 5000)
    services.set("faction_reputation", {"Nightlife Circuit": 25})
    var discounted: Dictionary = services.call("get_shop_item", "Neon Runner Outfit")
    assert(int(discounted.get("discount_percent", 0)) == 10, "Nightlife Circuit reputation should expose the clothing discount before purchase.")
    assert(bool(discounted.get("can_purchase", false)), "A funded player should be able to purchase an unowned item.")
    services.set("inventory", {"clothing": ["Neon Runner Outfit"]})
    var owned: Dictionary = services.call("get_shop_item", "Neon Runner Outfit")
    assert(bool(owned.get("owned", false)), "Store quotes should recognize owned inventory.")
    assert(not bool(owned.get("can_purchase", true)), "Owned items should not be offered as purchasable.")
    services.free()

func _test_interior_stock_browsing_and_terminal() -> void:
    var interior_script: GDScript = load("res://scripts/interior_manager.gd")
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var manager: Node = interior_script.new()
    var services: Node = service_script.new()
    var root := Node3D.new()
    get_root().add_child(root)
    manager.set("world_root", root)
    manager.set("services", services)
    manager.set("room_positions", {"clothing": Vector3(420.0, 0.0, 420.0)})
    manager.set("active_location", "clothing")
    manager.call("_build_room", "clothing")
    var labels: Dictionary = manager.get("shop_display_labels")
    assert(labels.has("clothing"), "A shop should have a visible stock terminal above its counter.")
    var stock_label: Label3D = labels["clothing"]
    assert(stock_label.text.contains("NEON RUNNER OUTFIT"), "The stock terminal should show the currently selected item.")
    manager.set("pending_shop_purchase", {"clothing": true})
    assert(bool(manager.call("browse_shop_item", 1)), "Players should be able to browse the next stock item.")
    assert(int(manager.get("shop_selection_index").get("clothing", 0)) == 1, "Browsing should advance the selected catalog item.")
    assert(not bool(manager.get("pending_shop_purchase").get("clothing", true)), "Browsing should cancel the previous item's pending purchase confirmation.")
    assert(stock_label.text.contains("HARBOR DECK JACKET"), "The visible stock terminal should refresh when the selected item changes.")
    assert(bool(manager.call("browse_shop_item", -1)), "Players should be able to browse backward through stock.")
    assert(int(manager.get("shop_selection_index").get("clothing", 0)) == 0, "Backward browsing should wrap correctly to the previous item.")
    manager.free()
    services.free()
    root.free()


func _test_witness_police_reporting() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    var services_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    assert(world_source.contains("var witness_report_cooldown: float = 0.0"), "Witness reports need a cooldown.")
    assert(world_source.contains('services.call("report_witnessed_crime", player.global_position, 1.5, "CIVILIAN WITNESS REPORTED PUBLIC VIOLENCE")'), "Nearby witnesses should report the incident location to dispatch.")
    assert(world_source.contains("witness_report_cooldown = 10.0"), "Witness reports should not spam wanted heat during one attack combo.")
    assert(world_source.contains("closest_witness_distance <= 12.0"), "Only nearby witnesses should make a report.")
    assert(services_source.contains("func report_witnessed_crime(report_position: Vector3"), "Dispatch should accept a witness-reported incident location.")
    assert(services_source.contains('officer.set_meta("last_known_player_position", last_witness_report_position if has_witness_report else player.global_position)'), "Patrol units should search the reported location if the suspect has moved.")
    assert(services_source.contains("var dispatch_origin := last_witness_report_position if has_witness_report else player.global_position"), "Patrol units should stage near the reported scene rather than teleporting directly beside a fleeing player.")
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    var reported_position := Vector3(17.0, 0.0, -23.0)
    services.call("report_witnessed_crime", reported_position, 1.5, "WITNESS TEST")
    assert(bool(services.get("has_witness_report")), "A witness statement should activate a dispatch location.")
    assert(services.get("last_witness_report_position").distance_to(reported_position) < 0.001, "Dispatch should retain the reported location.")
    assert(float(services.get("wanted_heat")) > 0.0, "A verified witness report should create wanted heat.")
    services.free()

func _test_obstacle_aware_pedestrian_routing() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    assert(citizen_source.contains("func _get_obstacle_avoidance"), "Pedestrians need obstacle-aware route steering.")
    assert(citizen_source.contains("PhysicsRayQueryParameters3D.create"), "Pedestrians should probe walkable space before moving.")
    assert(citizen_source.contains("_path_probe_timer = 0.32"), "Obstacle probes should be throttled for crowd performance.")
    assert(citizen_source.contains("direction += _path_steering"), "Pedestrian movement should use its obstacle avoidance result.")

func _test_city_link_transit_network() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains("func _build_transit_network() -> void:"), "The city needs a built public transit network.")
    assert(world_source.contains("func _use_transit_stop() -> bool:"), "Players need a usable transit interaction.")
    assert(world_source.contains('"name": "NEON MARKET"') and world_source.contains('"name": "SKYGARDEN"'), "Transit should connect the city districts.")
    assert(world_source.contains('services.call("spend_credits", 15, "CITY LINK TRANSIT")'), "Transit should charge the shared credits balance.")
    assert(world_source.contains("player.global_position = destination_position + Vector3(0.0, 1.0, 0.0)"), "Transit should move the player to the next station.")
    assert(world_source.contains("if _use_transit_stop():"), "The main interaction control should activate nearby transit.")

func _test_extended_campaign_and_dispatch_systems() -> void:
    var services_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(services_source.contains('"title": "Ride the Grid"') and services_source.contains('"title": "Take the Wheel"'), "Campaign should continue into transit and vehicle gameplay.")
    assert(services_source.contains("func record_transit_use() -> void:"), "Transit should advance campaign progress.")
    assert(services_source.contains("func record_vehicle_use() -> void:"), "Vehicle use should advance campaign progress.")
    assert(services_source.contains("func _spawn_dispatch_drone() -> void:"), "High wanted levels should deploy visible aerial surveillance.")
    assert(services_source.contains("AIR SURVEILLANCE AUTHORIZED"), "Dispatch should escalate to aerial surveillance.")
    assert(services_source.contains('"transit_rides": transit_rides') and services_source.contains('"vehicle_entries": vehicle_entries'), "Travel milestones must persist in saves.")
    assert(world_source.contains('services.call("record_transit_use")'), "CITY LINK journeys should be recorded.")
    assert(world_source.contains("func _update_vehicle_trips() -> void:"), "Vehicle campaign progress should require driving, not just entering.")
    assert(world_source.contains("distance_travelled >= 20.0"), "Vehicle progress should require a real travel distance.")

func _test_civilian_assistance_loop() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    var services_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    assert(citizen_source.contains("func accept_help() -> bool:"), "A frightened civilian should be able to accept player assistance.")
    assert(citizen_source.contains('remember_event("you helped me get somewhere safe after the street incident")'), "Citizens should remember being rescued.")
    assert(world_source.contains('nearest_citizen.call("accept_help")'), "Player interaction should rescue nearby frightened civilians.")
    assert(world_source.contains('services.call("record_citizen_help")'), "Civilian assistance should advance progression.")
    assert(services_source.contains('"objective": "help"'), "The campaign should include a community-assistance objective.")
    assert(services_source.contains('"citizens_helped": citizens_helped'), "Civilian assistance progress should persist.")

func _test_recurring_city_events() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    var event_source := FileAccess.get_file_as_string("res://scripts/city_event_director.gd")
    assert(world_source.contains("func _build_city_events() -> void:"), "The world should initialize its live event director.")
    assert(citizen_source.contains("func attend_city_event("), "Citizens should be able to attend public events.")
    assert(citizen_source.contains("event_timer"), "Event attendance should temporarily override normal routines.")
    assert(event_source.contains("func _activate_next_event() -> void:"), "Public events should rotate through a schedule.")
    assert(event_source.contains("get_nodes_in_group(\"city_citizens\")"), "Both named and streamed citizens should receive event invitations.")
    assert(event_source.contains("CITY EVENT LIVE"), "The city should announce active public events.")

func _test_city_event_rewards() -> void:
    var event_source := FileAccess.get_file_as_string("res://scripts/city_event_director.gd")
    var services_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    assert(event_source.contains("func _check_player_event_participation() -> void:"), "Players should be rewarded for attending a live event.")
    assert(event_source.contains("var player_presence_timer: float = 0.0"), "Each live event should track sustained player attendance.")
    assert(event_source.contains("func _check_player_event_participation(delta: float) -> void:"), "Event participation should accumulate real frame time.")
    assert(event_source.contains("if player_presence_timer < 8.0:"), "A player must stay at the event for eight seconds before earning participation rewards.")
    assert(event_source.contains("player_presence_timer = 0.0"), "Leaving the event area should reset the attendance timer.")
    assert(event_source.contains('services.call("record_city_event_visit")'), "Event attendance should count toward campaign progression.")
    assert(event_source.contains('services.call("add_credits", 75, "CITY EVENT PARTICIPATION")'), "Live events should award credits.")
    assert(services_source.contains('"objective": "event"'), "The campaign should include a recurring event objective.")
    assert(services_source.contains('"events_attended": events_attended'), "Event attendance progress should persist in saves.")
    assert(services_source.contains("if events_attended % 3 == 0:"), "Every third attended event should trigger a community regular milestone.")
    assert(services_source.contains('add_credits(150, "COMMUNITY REGULAR MILESTONE")'), "The three-event milestone should award a 150-credit bonus.")
    assert(services_source.contains("add_experience(35)"), "The three-event milestone should award bonus experience.")

func _test_pedestrian_aware_traffic() -> void:
    var traffic_source := FileAccess.get_file_as_string("res://scripts/traffic_director.gd")
    assert(traffic_source.contains("func _pedestrian_blocks_lane("), "Road traffic should yield to pedestrians.")
    assert(traffic_source.contains("func _vehicle_following_speed("), "Cars should maintain distance from slower traffic.")
    assert(traffic_source.contains('get_nodes_in_group("city_citizens")'), "Traffic should use the live pedestrian population.")
    assert(traffic_source.contains("pedestrian_scan_clock >= 0.28"), "Pedestrian sensing should be throttled for performance.")
    assert(traffic_source.contains("for vehicle_index in range(traffic.size())"), "Each traffic car must evaluate its own index when checking following distance.")
    assert(traffic_source.contains("_vehicle_following_speed(vehicle_index, vehicle, direction, target_speed)"), "Following-distance checks must exclude the correct car, not a stale loop index.")

func _test_traffic_following_uses_each_vehicle_index() -> void:
    var director_script: GDScript = load("res://scripts/traffic_director.gd")
    var director: Node = director_script.new()
    var following_car := Node3D.new()
    var leading_car := Node3D.new()
    following_car.position = Vector3.ZERO
    leading_car.position = Vector3(5.0, 0.0, 0.0)
    director.set("traffic", [
        {"node": following_car, "direction": Vector3.RIGHT, "aircraft": false},
        {"node": leading_car, "direction": Vector3.RIGHT, "aircraft": false}
    ])
    var following_speed := float(director.call("_vehicle_following_speed", 0, following_car, Vector3.RIGHT, 10.0))
    var leading_speed := float(director.call("_vehicle_following_speed", 1, leading_car, Vector3.RIGHT, 10.0))
    assert(following_speed < 10.0, "A following car must slow for the vehicle ahead.")
    assert(is_equal_approx(leading_speed, 10.0), "A leading car must not treat the vehicle behind it as an obstacle.")
    following_car.free()
    leading_car.free()
    director.free()

func _test_extended_campaign_chapters() -> void:
    var services_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    assert(services_source.contains('"title": "Harbor After Dark"'), "The campaign should continue into the Harbor network.")
    assert(services_source.contains('"title": "Neighborhood Watch"'), "The campaign should include further community missions.")
    assert(services_source.contains('"title": "Six Districts, One City"'), "The campaign should revisit exploration with new stakes.")
    assert(services_source.contains('"title": "Afterglow\'s Last Word"'), "The campaign should build toward a district conflict finale.")

func _test_extended_campaign_progression() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("mission_index", 15)
    services.call("record_citizen_help")
    services.call("record_citizen_help")
    services.call("record_citizen_help")
    assert(int(services.get("mission_index")) == 16, "Three civilian assists should complete Neighborhood Anchor.")
    services.set("mission_index", 16)
    services.call("record_city_event_visit")
    services.call("record_city_event_visit")
    assert(int(services.get("mission_index")) == 17, "Two live event visits should complete Local Legend.")
    var save_data: Dictionary = services.call("get_save_data")
    assert(int(save_data.get("citizens_helped", 0)) == 3, "Civilian rescue progress should be saved.")
    assert(int(save_data.get("events_attended", 0)) == 2, "Event attendance progress should be saved.")
    services.free()

func _test_additional_named_residents() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains("Luca Bianchi") and world_source.contains("Samira El-Amin"), "The expanded named cast should include new distinct residents.")
    assert(world_source.contains('"Italian and Swiss"') and world_source.contains('"Egyptian"'), "Named residents should preserve distinct fictional cultural backgrounds.")
    assert(world_source.contains('var lane_z := -70.0 + float(i / 6) * 15.0'), "The larger named cast should remain distributed within the playable city.")

func _test_expanded_fashion_archetypes() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    assert(citizen_source.contains('"Modular Techwear"'), "The city needs more original futuristic streetwear silhouettes.")
    assert(citizen_source.contains('"Bioluminescent Streetwear"'), "NPC style variety should include luminous fashion.")
    assert(citizen_source.contains('"Adaptive Performance"'), "NPC fashion should include adaptive and functional designs.")

func _test_earlier_civic_progress_is_credited() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("citizens_helped", 3)
    services.set("events_attended", 2)
    services.set("mission_index", 14)
    services.call("_complete_mission")
    assert(int(services.get("mission_index")) == 17, "Previously completed rescue and event milestones should count when those chapters unlock.")
    services.free()

func _test_faction_perk_economy() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    assert(int(services.call("get_item_price", "Cyberdeck")) == 750, "Unaligned players should pay the catalog price.")
    services.call("change_faction_reputation", "Tech Collective", 25)
    assert(int(services.call("get_item_price", "Cyberdeck")) == 660, "Tech Collective standing should unlock a 12 percent technology discount.")
    var item: Dictionary = services.call("get_shop_item", "Cyberdeck")
    assert(int(item.get("price", 0)) == 660 and int(item.get("base_price", 0)) == 750, "Shop previews should show discounted and base prices.")
    services.call("change_faction_reputation", "Underworld Network", 60)
    assert(str(services.call("get_faction_tier", "Underworld Network")) == "ALLIED", "High faction standing should form an alliance.")
    services.free()

func _test_vehicle_mission_requires_driving() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains('vehicle.set_meta("trip_start_position", vehicle.global_position)'), "Vehicle entry should establish a trip start point.")
    assert(world_source.contains('vehicle.set_meta("trip_recorded", true)'), "A vehicle trip should only count once.")
    assert(world_source.contains('services.call("record_vehicle_use")'), "Completed driving should advance the campaign.")

func _test_police_drone_search_memory() -> void:
    var services_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    assert(services_source.contains("dispatch_last_known_position"), "Surveillance drones should retain the last player sighting.")
    assert(services_source.contains("drone.global_position.distance_to(player.global_position) < 90.0"), "Drones should update sightings only within scan range.")
    assert(services_source.contains("for drone in dispatch_drones"), "Active drones should keep wanted heat from decaying while tracking.")

func _test_repeatable_side_contracts() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    var initial_credits := int(services.get("credits"))
    var accepted := str(services.call("accept_side_contract"))
    assert(accepted.contains("STREET CLEAN-UP"), "The first city contact should offer a combat side contract.")
    services.call("record_combat_victory")
    services.call("record_combat_victory")
    assert(not services.get("active_contract").is_empty(), "The contract should remain active before its target.")
    services.call("record_combat_victory")
    assert(services.get("active_contract").is_empty(), "Three wins should complete the combat contract.")
    assert(int(services.get("credits")) >= initial_credits + 320, "Completing a side contract should award its credits.")
    var save_data: Dictionary = services.call("get_save_data")
    assert(save_data.has("contract_rotation") and save_data.has("active_contract"), "Side contract state should persist in saves.")
    services.free()

func _test_advanced_combat_side_contracts() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("contract_rotation", 8)
    var initial_credits := int(services.get("credits"))
    assert(str(services.call("accept_side_contract")).contains("CREW BREAKER"), "The ninth contract rotation should offer the five-enemy Crew Breaker contract.")
    for _i in range(4):
        services.call("record_combat_victory")
    assert(not services.get("active_contract").is_empty(), "Crew Breaker should remain active before five victories.")
    services.call("record_combat_victory")
    assert(services.get("active_contract").is_empty(), "Five combat victories should complete Crew Breaker.")
    assert(int(services.get("credits")) == initial_credits + 600, "Crew Breaker should award 600 credits.")
    assert(str(services.call("accept_side_contract")).contains("DISTRICT PEACEKEEPER"), "The next rotation should offer District Peacekeeper.")
    for _i in range(8):
        services.call("record_combat_victory")
    assert(services.get("active_contract").is_empty(), "Eight combat victories should complete District Peacekeeper.")
    assert(int(services.get("credits")) == initial_credits + 1550, "Both advanced combat contracts should pay their full rewards.")
    services.free()


func _test_enemy_defeats_change_rival_faction_reputation() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.call("record_enemy_defeat", "REDLINE RUNNER")
    assert(int(services.get("faction_reputation").get("Afterglow Crew", 0)) == 2, "Defeating a rival should improve Afterglow Crew standing.")
    assert(int(services.get("faction_reputation").get("Redline", 0)) == -2, "Defeating a Redline member should reduce Redline standing.")
    services.call("record_enemy_defeat", "NULL SYNDICATE SCOUT")
    assert(int(services.get("faction_reputation").get("Null Syndicate", 0)) == -2, "Defeating a Null Syndicate member should affect that faction independently.")
    assert(int(services.get("experience")) == 60, "Faction-aware defeats should preserve the normal combat experience reward.")
    services.free()


func _test_side_contract_hud() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains("var contract_label: Label"), "The HUD should have a persistent side-contract display.")
    assert(world_source.contains('services.call("get_side_contract_text")'), "The HUD should display active contract progress.")
    assert(world_source.contains("contract_label.position"), "The side-contract display should have a dedicated screen position.")


func _test_coordinated_police_and_drone_scanning() -> void:
    var services_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    assert(services_source.contains('"formation_slot"'), "Patrol officers need distinct squad formation slots.")
    assert(services_source.contains("formation_angle"), "Patrol officers should spread around the suspect.")
    assert(services_source.contains("var containment_radius := minf(3.8, 1.55 + float(wanted_level - 1) * 0.45)"), "Police containment should widen as wanted heat rises.")
    assert(services_source.contains("* containment_radius"), "Patrol flank positions should use the wanted-level containment radius.")
    assert(services_source.contains('var strike_range := 2.2 if not is_dog else 2.7'), "Robotic K9 units should have a distinct close-range strike reach.")
    assert(services_source.contains('damage = 6.0 + float(wanted_level) * 2.0'), "Robotic K9 strikes should scale differently from android officer strikes.")
    assert(services_source.contains('attack_source = "ROBOTIC K9"'), "K9 damage should be identified separately in the combat feedback.")
    assert(services_source.contains('"scan_progress"'), "Surveillance drones need a timed scan-lock state.")
    assert(services_source.contains("SURVEILLANCE LOCK"), "A completed drone scan should announce a confirmed lock.")
    assert(services_source.contains('player.set_meta("surveillance_marked", surveillance_active)'), "Drone lock state must be relayed to patrol AI.")
    assert(services_source.contains('player.get_meta("surveillance_marked", false)'), "Marked suspects should trigger faster coordinated patrol pursuit.")


func _test_police_units_share_last_known_position() -> void:
    var service_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    assert(service_source.contains("dispatch_last_known_position = target_position"), "A patrol unit that reacquires the suspect should broadcast the new location.")
    assert(service_source.contains("target_position = dispatch_last_known_position"), "Patrol units that lose sight should investigate the shared radio position.")
    assert(service_source.contains("if not has_witness_report:"), "A first dispatch without a witness report should initialize the radio position from the current suspect location.")
    assert(service_source.contains("Lost-sight behavior: move to the shared last sighting"), "The search sweep should be centered on the coordinated last-known location.")


func _test_gang_surround_movement() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains('"gang_slot"'), "Gang members need stable formation slots.")
    assert(world_source.contains("var formation_angle := float(slot) * TAU / float(active_count)"), "Gang members should spread around the player.")
    assert(world_source.contains("target_position += Vector3(cos(formation_angle)"), "Gang movement should use distinct surround positions.")


func _test_gang_attack_cadence_is_staggered() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains("var enemy_attack_timer: float = 0.0"), "Gang attack coordination needs a shared cadence timer.")
    assert(world_source.contains("and enemy_attack_timer <= 0.0:"), "Only one nearby gang member should begin a wind-up per cadence window.")
    assert(world_source.contains("enemy_attack_timer = 0.82"), "Crew attacks should be staggered to create readable defensive windows.")
    assert(world_source.contains("enemy.set_meta(\"attack_windup\", 0.38)"), "Staggered attacks must retain their visible wind-up.")


func _test_gang_members_use_distinct_combat_roles() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains('gang_role = "FLANKER"'), "Redline runners should be assigned the flanker role.")
    assert(world_source.contains('gang_role = "SKIRMISHER"'), "Null Syndicate scouts should be assigned the skirmisher role.")
    assert(world_source.contains('gang_role = "COMMANDER"'), "Chrome Serpent lieutenants should be assigned the commander role.")
    assert(world_source.contains("formation_radius = 2.8"), "Flankers should use a wider approach arc.")
    assert(world_source.contains("var orbit := Vector3(-direction.z, 0.0, direction.x) * 0.65"), "Skirmishers should use a lateral movement component.")
    assert(world_source.contains("move_speed = 3.5"), "Flankers should close distance faster than standard enforcers.")


func _test_gang_commanders_rally_nearby_allies() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains("func _has_nearby_gang_commander(enemy: CharacterBody3D) -> bool:"), "Gang AI should detect nearby commanders.")
    assert(world_source.contains("distance_squared_to(enemy.global_position) <= 100.0"), "Commander support should be limited to a 10-meter radius.")
    assert(world_source.contains("elif _has_nearby_gang_commander(enemy):"), "Only allies without a special movement role should receive the standard rally bonus.")
    assert(world_source.contains("move_speed *= 1.2"), "A nearby commander should increase allied movement speed by 20 percent.")


func _test_persistent_district_territory_control() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.call("record_district_activity", "Foundry Row", "combat")
    services.call("record_district_activity", "Foundry Row", "combat")
    services.call("record_district_activity", "Foundry Row", "help")
    assert(int(services.get("district_influence").get("Foundry Row", 0)) == 22, "Combat and civilian support should build local territory influence.")
    assert(int(services.get("faction_reputation").get("Afterglow Crew", 0)) == 2, "Street combat should affect the local crew's reputation.")
    assert(int(services.get("faction_reputation").get("City Services", 0)) == 2, "Helping residents should improve civic reputation.")
    assert(str(services.call("get_district_control_tier", "Foundry Row")) == "LOCAL INFLUENCE", "District influence should resolve to a readable control tier.")
    services.call("record_district_activity", "Harbor Circuit", "crime")
    assert(int(services.get("faction_reputation").get("Underworld Network", 0)) == 2, "Public crime should attract underworld recognition.")
    assert(int(services.get("faction_reputation").get("City Services", 0)) == 0, "Public crime should damage civic standing.")
    assert(str(services.call("get_district_control_tier", "Harbor Circuit")) == "GANG-DOMINATED", "Public crime should shift local territory toward gang control.")
    var saved: Dictionary = services.call("get_save_data")
    assert(saved.has("district_influence"), "District territory influence must persist in saves.")
    var restored: Node = service_script.new()
    restored.call("load_save_data", saved)
    assert(int(restored.get("district_influence").get("Foundry Row", 0)) == 22, "District influence must restore exactly from saves.")
    services.free()
    restored.free()


func _test_district_control_changes_pedestrian_behavior() -> void:
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var citizen: CharacterBody3D = citizen_script.new()
    citizen.call("update_district_control", "GANG-DOMINATED")
    assert(is_equal_approx(float(citizen.get("district_social_chance")), 0.22), "Gang-controlled blocks should make residents less socially confident.")
    assert(is_equal_approx(float(citizen.get("district_watchfulness")), 1.0), "Gang-controlled blocks should make residents more watchful.")
    citizen.call("update_district_control", "COMMUNITY-BACKED")
    assert(is_equal_approx(float(citizen.get("district_social_chance")), 0.76), "Community-backed blocks should encourage neighbor interaction.")
    citizen.call("update_district_control", "SECURED")
    assert(is_equal_approx(float(citizen.get("district_social_chance")), 0.82), "Secured blocks should support more relaxed social behavior.")
    citizen.free()


func _test_live_district_control_signage() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains("var district_control_labels: Array[Label3D]"), "District gateways need visible territory status labels.")
    assert(world_source.contains("func _update_district_control_signs()"), "Territory signs must refresh from live control data.")
    assert(world_source.contains('services.call("get_district_control_tier", district_name)'), "District signs must show the current territory tier.")
    assert(world_source.contains("territory_sign_refresh_clock >= 2.0"), "Territory signage should refresh on a throttled timer.")


func _test_city_link_tram_journey() -> void:
    var transit_script: GDScript = load("res://scripts/transit_director.gd")
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var root := Node3D.new()
    get_root().add_child(root)
    var player := CharacterBody3D.new()
    root.add_child(player)
    var services: Node = service_script.new()
    root.add_child(services)
    var director: Node3D = transit_script.new()
    root.add_child(director)
    var route: Array[Dictionary] = [
        {"name": "CENTRAL EXCHANGE", "position": Vector3.ZERO},
        {"name": "SOUTH ARCADE", "position": Vector3(10.0, 0.0, 0.0)}
    ]
    director.call("initialize", root, player, services, route)
    assert(bool(director.call("board_at_stop", 0)), "A nearby station should allow the player to board CITY LINK.")
    assert(bool(director.get("travelling")), "Boarding should start a moving transit journey.")
    assert(not player.visible, "The player should be hidden inside the tram during the ride.")
    assert(int(services.get("credits")) == 485, "Boarding should charge the 15-credit fare exactly once.")
    director.call("_process", 1.0)
    assert(not bool(director.get("travelling")), "The tram should finish the journey after travelling the route distance.")
    assert(player.visible, "The player should be restored at the destination station.")
    assert(player.global_position.distance_to(Vector3(10.0, 1.0, 0.0)) < 0.1, "The player should arrive at the selected next station.")
    assert(int(services.get("transit_rides")) == 1, "A completed ride should count toward transit mission progress.")
    root.queue_free()


func _test_dynamic_weather_cycle() -> void:
    var weather_source := FileAccess.get_file_as_string("res://scripts/weather_director.gd")
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(weather_source.contains("WEATHER_STATES"), "The city should rotate through multiple weather conditions.")
    assert(weather_source.contains("GPUParticles3D.new()"), "Rain should use a single scalable GPU particle emitter.")
    assert(weather_source.contains("ELECTRIC STORM"), "Storm weather should be represented.")
    assert(weather_source.contains("StormLightningFlash"), "Storms should include lightning ambience.")
    assert(weather_source.contains("420 if OS.has_feature(\"mobile\") else 1100"), "Rain particle counts should scale for mobile.")
    assert(world_source.contains("func _build_weather()"), "The world should initialize the weather director.")
    assert(world_source.contains("weather_director.call(\"initialize\""), "Weather should receive the live world environment and player.")


func _test_streamed_resident_full_state_persistence() -> void:
    var population_script: GDScript = load("res://scripts/population_manager.gd")
    var citizen_script: GDScript = load("res://scripts/city_citizen.gd")
    var population: Node = population_script.new()
    var original := CharacterBody3D.new()
    original.set_script(citizen_script)
    original.position = Vector3(14.0, 1.0, -22.0)
    original.rotation.y = 1.25
    original.set("destination", Vector3(30.0, 1.0, -8.0))
    original.set("home_position", Vector3(4.0, 1.0, -40.0))
    original.set("work_position", Vector3(24.0, 1.0, 12.0))
    original.set("social_position", Vector3(-12.0, 1.0, 8.0))
    original.set("relationship", 42.0)
    original.set("memory", ["helped me", "met at the market"])
    original.set("known_player_actions", {"help": 2, "threaten": 1, "talk": 3})
    original.set("routine_clock", 744.5)
    original.set("schedule_offset", 123.0)
    original.set("_last_routine_phase", 1)
    original.set("pause_timer", 2.25)
    original.set("walk_speed", 2.1)
    original.set("temperament", "Focused")
    original.set("_activity_name", "phone")
    original.set("_activity_timer", 4.0)
    population.call("_capture_resident_record", 4242, original)
    var restored := CharacterBody3D.new()
    restored.set_script(citizen_script)
    population.call("_restore_resident_record", 4242, restored)
    assert(restored.position.distance_to(Vector3(14.0, 1.0, -22.0)) < 0.001, "Residents should resume at their saved position.")
    assert(is_equal_approx(restored.rotation.y, 1.25), "Residents should retain their facing direction.")
    assert(restored.get("destination").distance_to(Vector3(30.0, 1.0, -8.0)) < 0.001, "Residents should retain their current route.")
    assert(restored.get("home_position").distance_to(Vector3(4.0, 1.0, -40.0)) < 0.001, "Residents should retain their home.")
    assert(restored.get("work_position").distance_to(Vector3(24.0, 1.0, 12.0)) < 0.001, "Residents should retain their workplace.")
    assert(restored.get("social_position").distance_to(Vector3(-12.0, 1.0, 8.0)) < 0.001, "Residents should retain their social destination.")
    assert(is_equal_approx(float(restored.get("relationship")), 42.0), "Relationships should survive streaming.")
    assert(restored.get("memory").size() == 2, "Resident memories should survive streaming.")
    assert(int(restored.get("known_player_actions").get("talk", 0)) == 3, "Known player actions should survive streaming.")
    assert(is_equal_approx(float(restored.get("routine_clock")), 744.5), "Daily schedule time should survive streaming.")
    assert(is_equal_approx(float(restored.get("schedule_offset")), 123.0), "Personal schedule offsets should survive streaming.")
    assert(int(restored.get("_last_routine_phase")) == 1, "Residents should retain their schedule phase.")
    assert(is_equal_approx(float(restored.get("pause_timer")), 2.25), "Current pauses should survive streaming.")
    assert(is_equal_approx(float(restored.get("walk_speed")), 2.1), "Movement speed should survive streaming.")
    assert(str(restored.get("temperament")) == "Focused", "Temperament should survive streaming.")
    assert(str(restored.get("_activity_name")) == "phone", "Current ambient activity should survive streaming.")
    assert(is_equal_approx(float(restored.get("_activity_timer")), 4.0), "Activity timing should survive streaming.")
    original.free()
    restored.free()
    population.free()


func _test_weather_changes_citizen_behavior() -> void:
    var citizen_source := FileAccess.get_file_as_string("res://scripts/city_citizen.gd")
    var weather_source := FileAccess.get_file_as_string("res://scripts/weather_director.gd")
    assert(citizen_source.contains("func react_to_weather(weather_id: String)"), "Residents should react to city weather transitions.")
    assert(citizen_source.contains("func _get_weather_shelter_destination()"), "Residents should seek their nearest personal shelter during rain.")
    assert(citizen_source.contains('if weather_condition == "RAIN" or weather_condition == "STORM":'), "Residents should keep seeking shelter when an event ends during bad weather.")
    assert(citizen_source.contains("PersonalRainUmbrella"), "Some residents should visibly carry personal umbrellas.")
    assert(citizen_source.contains('weather_id == "STORM"'), "Storms should trigger a stronger shelter response.")
    assert(weather_source.contains("func _sync_citizen_weather()"), "Newly streamed residents should receive the active weather state.")
    assert(weather_source.contains('citizen.call("react_to_weather", state_id)'), "The weather director should notify nearby residents.")


func _test_weather_hud_indicator() -> void:
    var world_source := FileAccess.get_file_as_string("res://scripts/world.gd")
    assert(world_source.contains("var weather_label: Label"), "The HUD should keep a persistent weather indicator.")
    assert(world_source.contains('weather_label.text = "WEATHER // "'), "The HUD should display the active city weather.")
    assert(world_source.contains("func _update_weather_label()"), "The weather label should refresh through a dedicated update path.")
    assert(world_source.contains("_update_weather_label()"), "Weather transitions should refresh the visible HUD indicator.")


func _test_police_dispatch_clock_is_declared_once() -> void:
    var services_source := FileAccess.get_file_as_string("res://scripts/city_services.gd")
    var declaration_count := 0
    for line in services_source.split("\n"):
        if line.strip_edges() == "var dispatch_clock: float = 0.0":
            declaration_count += 1
    assert(declaration_count == 1, "Police dispatch timing must have exactly one authoritative clock.")


func _test_adaptive_mobile_crowd_budget() -> void:
    var population_source := FileAccess.get_file_as_string("res://scripts/population_manager.gd")
    assert(population_source.contains("const DESKTOP_RESIDENT_BUDGET: int = 96"), "Desktop should retain the larger active crowd.")
    assert(population_source.contains("const MOBILE_RESIDENT_BUDGET: int = 42"), "Mobile should use a safer active crowd budget.")
    assert(population_source.contains('OS.has_feature("mobile")'), "Crowd budgets should adapt to the runtime platform.")
    assert(population_source.contains("func _get_stream_radius() -> float:"), "Mobile should stream a smaller nearby radius.")
    assert(population_source.contains("func _get_despawn_radius() -> float:"), "Mobile should release distant actors sooner.")
    var population_script: GDScript = load("res://scripts/population_manager.gd")
    var population: Node = population_script.new()
    assert(int(population.call("_get_stream_limit")) >= 42, "The active crowd budget should remain within supported platform limits.")
    assert(float(population.call("_get_stream_radius")) > 0.0, "The resident streaming radius should be valid.")
    assert(float(population.call("_get_despawn_radius")) > float(population.call("_get_stream_radius")), "Despawn radius should include hysteresis to prevent crowd popping.")
    population.free()


func _test_animated_city_event_beacons() -> void:
    var event_source := FileAccess.get_file_as_string("res://scripts/city_event_director.gd")
    assert(event_source.contains("func _animate_event_beacons() -> void:"), "City event beacons should animate instead of remaining static props.")
    assert(event_source.contains("beacon.position.y = 0.16 + sin(phase) * 0.12"), "Event beacons should have subtle vertical motion.")
    assert(event_source.contains("platform.scale = Vector3(pulse, 1.0, pulse)"), "Event beacons should have a pulsing neon platform.")
    assert(event_source.contains("beacon.rotation.y += 0.22 * get_process_delta_time()"), "Event beacons should rotate smoothly over time.")

func _test_clinic_treatment_credit_transaction() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("credits", 100)
    services.set("health", 30.0)
    assert(bool(services.call("purchase_medical_treatment")), "An injured player with enough credits should receive clinic treatment.")
    assert(int(services.get("credits")) == 60, "Clinic treatment should charge exactly 40 credits.")
    assert(is_equal_approx(float(services.get("health")), 95.0), "Clinic treatment should restore up to 65 health.")
    assert(not bool(services.call("purchase_medical_treatment")), "A player at full health should not buy unnecessary treatment.")
    assert(int(services.get("credits")) == 60, "A no-treatment visit must not charge credits.")
    services.set("health", 10.0)
    services.set("credits", 20)
    assert(not bool(services.call("purchase_medical_treatment")), "An injured player without enough credits should not receive paid treatment.")
    assert(int(services.get("credits")) == 20, "Failed treatment must not change the credit balance.")
    assert(is_equal_approx(float(services.get("health")), 10.0), "Failed treatment must not change health.")
    services.free()


func _test_interior_staff_and_customer_population() -> void:
    var interior_script: GDScript = load("res://scripts/interior_manager.gd")
    var manager: Node = interior_script.new()
    var root := Node3D.new()
    get_root().add_child(root)
    manager.set("world_root", root)
    manager.set("room_positions", {
        "clothing": Vector3(420.0, 0.0, 420.0),
        "tech": Vector3(454.0, 0.0, 420.0),
        "clinic": Vector3(488.0, 0.0, 420.0),
        "black_market": Vector3(522.0, 0.0, 420.0),
        "dojo": Vector3(556.0, 0.0, 420.0)
    })
    for location in ["clothing", "tech", "clinic", "black_market", "dojo"]:
        manager.call("_build_room", location)
    var people: Array = manager.get("interior_people")
    assert(people.size() == 15, "Each of the five business interiors should have three staff or customer characters.")
    for person in people:
        assert(person is Node3D, "Interior workers and customers must be scene actors.")
        assert(person.get_node_or_null("Torso") != null, "Interior people need visible body geometry.")
        assert(person.get_node_or_null("Head") != null, "Interior people need visible head geometry.")
        assert(person.get_node_or_null("RoleLabel") != null, "Interior people should show their distinct job or visitor role.")
        assert(person.get_node_or_null("ArmLeft") != null and person.get_node_or_null("LegRight") != null, "Interior actors need visible limbs for gait animation.")
    var first_person: Node3D = people[0]
    var base_y := float(first_person.get_meta("base_y"))
    var shopper: Node3D = people[1]
    assert(float(shopper.get_meta("wander_radius")) > 0.0, "Customers should have a small ambient movement radius.")
    manager.call("_process", 0.5)
    assert(absf(first_person.position.y - base_y) <= 0.03, "Interior people should use subtle idle motion rather than remaining perfectly static.")
    manager.free()
    root.free()


func _test_interior_role_specific_welcome_dialogue() -> void:
    var interior_script: GDScript = load("res://scripts/interior_manager.gd")
    var manager: Node = interior_script.new()
    var locations := ["clothing", "tech", "clinic", "black_market", "dojo"]
    var greetings: Array[String] = []
    for location in locations:
        var greeting := str(manager.call("_get_location_welcome", location))
        assert(not greeting.is_empty(), "Every interior should greet visitors.")
        greetings.append(greeting)
    for index in range(greetings.size()):
        for other_index in range(index + 1, greetings.size()):
            assert(greetings[index] != greetings[other_index], "Each business should have its own role-specific welcome dialogue.")
    assert(greetings[0].contains("STYLE CONSULTANT"), "The clothing store should be greeted by its style consultant.")
    assert(greetings[2].contains("MEDIC"), "The clinic should be greeted by medical staff.")
    assert(greetings[4].contains("INSTRUCTOR"), "The dojo should be greeted by its instructor.")
    manager.free()


func _test_business_contact_first_meeting_rewards_once() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("credits", 100)
    var starting_xp := int(services.get("experience"))
    assert(bool(services.call("meet_business_contact", "clothing")), "A first meeting with a business contact should succeed.")
    assert(int(services.get("credits")) == 130, "A first contact should grant the one-time 30-credit introduction reward.")
    assert(int(services.get("experience")) == starting_xp + 20, "A first contact should grant 20 experience.")
    assert(not bool(services.call("meet_business_contact", "clothing")), "Meeting the same contact again should not grant repeat rewards.")
    assert(int(services.get("credits")) == 130, "Repeated contact must not duplicate credits.")
    assert(int(services.get("experience")) == starting_xp + 20, "Repeated contact must not duplicate experience.")
    assert(bool(services.call("meet_business_contact", "tech")), "Different businesses should have independent contacts.")
    assert(services.get("business_contacts_met").size() == 2, "Met contacts should be tracked separately by business.")
    services.free()


func _test_business_service_side_contract_progress() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.set("credits", 1000)
    services.set("active_contract", {"title": "LOCAL BUSINESS RUN", "objective": "business", "target": 2, "reward": 360})
    services.set("contract_progress", 0)
    assert(bool(services.call("purchase", "Neon Runner Outfit")), "A valid shop purchase should complete a business service.")
    assert(int(services.get("contract_progress")) == 1, "A successful purchase should advance the business contract.")
    assert(not bool(services.call("purchase", "Neon Runner Outfit")), "An already-owned item should not count as another business service.")
    assert(int(services.get("contract_progress")) == 1, "A failed purchase must not advance the business contract.")
    services.call("train_style", "Kung Fu")
    assert(services.get("active_contract").is_empty(), "A second valid business service should complete the contract.")
    assert(int(services.get("credits")) == 1240, "The completed business contract should award its 360-credit reward after the purchase cost.")
    services.free()


func _test_interior_customer_activity_cycle() -> void:
    var interior_script: GDScript = load("res://scripts/interior_manager.gd")
    var manager: Node = interior_script.new()
    var root := Node3D.new()
    get_root().add_child(root)
    manager.set("world_root", root)
    manager.set("room_positions", {"clothing": Vector3(420.0, 0.0, 420.0)})
    manager.call("_build_room", "clothing")
    var people: Array = manager.get("interior_people")
    var shopper: Node3D = people[1]
    var services_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = services_script.new()
    var starting_credits := int(services.get("credits"))
    var starting_inventory: Dictionary = services.get("inventory").duplicate(true)
    manager.call("_update_customer_activity", shopper, 4.5)
    assert(str(shopper.get_meta("customer_state")) == "QUEUING", "A browsing customer should move into the queue state.")
    assert(str(shopper.get_node("RoleLabel").text) == "QUEUING", "The visible customer role label should reflect the queue state.")
    var queue_target: Vector3 = shopper.get_meta("customer_target")
    assert(queue_target.z < -2.0, "Queued customers should physically approach the service counter.")
    manager.call("_update_customer_activity", shopper, 2.5)
    assert(str(shopper.get_meta("customer_state")) == "BEING SERVED", "Queued customers should progress to service.")
    var service_target: Vector3 = shopper.get_meta("customer_target")
    assert(service_target.z < queue_target.z, "Customers being served should move closer to the counter than the queue position.")
    manager.call("_update_customer_activity", shopper, 3.1)
    assert(str(shopper.get_meta("customer_state")) == "LEAVING", "Served customers should progress to leaving.")
    var exit_target: Vector3 = shopper.get_meta("customer_target")
    assert(exit_target.z > 5.0, "Customers who finish service should walk toward the business exit.")
    manager.call("_update_customer_activity", shopper, 2.1)
    assert(str(shopper.get_meta("customer_state")) == "BROWSING", "Customers should loop back to browsing for another visit.")
    assert(int(shopper.get_meta("customer_state_transitions")) >= 4, "Customer activity should record completed state transitions.")
    assert(int(services.get("credits")) == starting_credits, "Ambient customer activity must not spend player credits.")
    assert(services.get("inventory") == starting_inventory, "Ambient customer activity must not alter player inventory.")
    services.free()
    manager.free()
    root.free()


func _test_interior_customer_facing_animation() -> void:
    var interior_source := FileAccess.get_file_as_string("res://scripts/interior_manager.gd")
    assert(interior_source.contains("person.rotation.y = lerp_angle"), "Interior customers should turn toward the counter or their next destination.")
    assert(interior_source.contains("movement_blend = clampf"), "Customer gait should respond to actual movement speed.")
    assert(interior_source.contains("lerpf(0.025, 0.16, movement_blend)"), "Interior walking animation should blend into a subtle idle pose.")

func _test_business_contact_save_persistence() -> void:
    var service_script: GDScript = load("res://scripts/city_services.gd")
    var services: Node = service_script.new()
    services.call("meet_business_contact", "clothing")
    var save_data: Dictionary = services.call("get_save_data")
    var restored: Node = service_script.new()
    restored.call("load_save_data", save_data)
    assert(restored.get("business_contacts_met").has("clothing"), "Met business contacts should persist across save/load.")
    assert(int(restored.get("business_contact_visits").get("clothing", 0)) == 1, "The first contact visit should persist.")
    assert(not bool(restored.call("meet_business_contact", "clothing")), "A restored contact should not pay the first-meeting reward again.")
    assert(int(restored.get("business_contact_visits").get("clothing", 0)) == 2, "A repeat visit should increase familiarity.")
    var second_save: Dictionary = restored.call("get_save_data")
    var twice_restored: Node = service_script.new()
    twice_restored.call("load_save_data", second_save)
    assert(int(twice_restored.get("business_contact_visits").get("clothing", 0)) == 2, "Repeat contact history should survive another save/load.")
    twice_restored.free()
    services.free()
    restored.free()
