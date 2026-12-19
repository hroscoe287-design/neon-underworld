extends Node
class_name CityAudioDirector

## Lightweight synthesized cyberpunk ambience and gameplay cues. No external
## audio assets are required, keeping the prototype self-contained.

const SAMPLE_RATE := 22050
const AMBIENCE_SECONDS := 8.0

var ambience_player: AudioStreamPlayer
var ambience_enabled: bool = true
var engine_player: AudioStreamPlayer
var engine_is_aircraft: bool = false

func _ready() -> void:
    _start_ambience()

func start_ambience() -> void:
    ambience_enabled = true
    _start_ambience()

func stop_ambience() -> void:
    ambience_enabled = false
    if is_instance_valid(ambience_player):
        ambience_player.stop()

func _start_ambience() -> void:
    if not ambience_enabled or is_instance_valid(ambience_player):
        return
    ambience_player = AudioStreamPlayer.new()
    ambience_player.name = "ProceduralCityAmbience"
    ambience_player.stream = _make_ambience()
    ambience_player.volume_db = -25.0
    add_child(ambience_player)
    ambience_player.play()

func set_engine_state(active: bool, speed_ratio: float, aircraft: bool = false) -> void:
    if not active:
        stop_engine()
        return
    if not is_instance_valid(engine_player) or engine_is_aircraft != aircraft:
        stop_engine()
        engine_is_aircraft = aircraft
        engine_player = AudioStreamPlayer.new()
        engine_player.name = "VehicleEngineLoop"
        engine_player.stream = _make_engine_loop(aircraft)
        add_child(engine_player)
        engine_player.play()
    var ratio := clampf(speed_ratio, 0.0, 1.0)
    engine_player.pitch_scale = lerpf(0.78, 1.55 if aircraft else 1.8, ratio)
    engine_player.volume_db = lerpf(-29.0, -12.0, ratio)

func stop_engine() -> void:
    if is_instance_valid(engine_player):
        engine_player.stop()
        engine_player.queue_free()
    engine_player = null

func _make_engine_loop(aircraft: bool) -> AudioStreamWAV:
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = SAMPLE_RATE
    stream.stereo = false
    var frames := SAMPLE_RATE * 2
    var samples := PackedByteArray()
    samples.resize(frames * 2)
    var fundamental := 78.0 if aircraft else 42.0
    for frame in range(frames):
        var time := float(frame) / float(SAMPLE_RATE)
        var pulse := 0.88 + sin(TAU * 2.0 * time) * 0.12
        var wave := sin(TAU * fundamental * time) * 0.42
        wave += sin(TAU * fundamental * 2.0 * time) * 0.22
        wave += sin(TAU * fundamental * 3.0 * time) * 0.10
        var sample := int(clampf(wave * pulse * 10000.0, -32767.0, 32767.0))
        samples.encode_s16(frame * 2, sample)
    stream.data = samples
    stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    stream.loop_begin = 0
    stream.loop_end = frames
    return stream

func _make_ambience() -> AudioStreamWAV:
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = SAMPLE_RATE
    stream.stereo = false
    var frames := int(SAMPLE_RATE * AMBIENCE_SECONDS)
    var samples := PackedByteArray()
    samples.resize(frames * 2)
    for frame in range(frames):
        var time := float(frame) / float(SAMPLE_RATE)
        var slow_breath := 0.72 + sin(TAU * time / AMBIENCE_SECONDS) * 0.12
        var drone := sin(TAU * 55.0 * time) * 0.24
        drone += sin(TAU * 82.5 * time) * 0.14
        drone += sin(TAU * 110.0 * time) * 0.10
        drone += sin(TAU * 165.0 * time) * 0.055
        drone += sin(TAU * 220.0 * time) * 0.025
        var sample := int(clampf(drone * slow_breath * 9000.0, -32767.0, 32767.0))
        samples.encode_s16(frame * 2, sample)
    stream.data = samples
    stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
    stream.loop_begin = 0
    stream.loop_end = frames
    return stream

func play_ui_confirm() -> void:
    _play_tone(620.0, 920.0, 0.12, 0.18)

func play_purchase() -> void:
    _play_tone(440.0, 880.0, 0.24, 0.22)

func play_warning() -> void:
    _play_tone(210.0, 105.0, 0.28, 0.24)

func play_vehicle() -> void:
    _play_tone(95.0, 245.0, 0.32, 0.20)

func play_mission_reward() -> void:
    _play_tone(520.0, 1040.0, 0.38, 0.22)

func _play_tone(start_frequency: float, end_frequency: float, duration: float, amplitude: float) -> void:
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = SAMPLE_RATE
    stream.stereo = false
    var frames := maxi(1, int(float(SAMPLE_RATE) * duration))
    var samples := PackedByteArray()
    samples.resize(frames * 2)
    for frame in range(frames):
        var progress := float(frame) / float(frames)
        var time := float(frame) / float(SAMPLE_RATE)
        var frequency := lerpf(start_frequency, end_frequency, progress)
        var envelope := sin(PI * progress) * (1.0 - progress * 0.35)
        var wave := sin(TAU * frequency * time) * 0.78
        wave += sin(TAU * frequency * 2.0 * time) * 0.16
        var sample := int(clampf(wave * envelope * amplitude * 32767.0, -32767.0, 32767.0))
        samples.encode_s16(frame * 2, sample)
    stream.data = samples
    var player := AudioStreamPlayer.new()
    player.stream = stream
    player.volume_db = -7.0
    add_child(player)
    player.finished.connect(player.queue_free)
    player.play()
