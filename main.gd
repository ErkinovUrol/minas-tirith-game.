extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const ORC_SCRIPT = preload("res://scripts/orc.gd")

var player: Node3D
var health_bar: ProgressBar
var wave_label: Label
var message_label: Label
var wave := 1
var spawned := 0
var defeated := 0
var wave_timer := 0.0
var orc_scene_nodes: Array[Node3D] = []

func _ready():
    _build_world()
    _build_player()
    _build_wave()
    _build_ui()
    Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _build_world():
    var env = WorldEnvironment.new()
    var environment = Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    environment.sky.sky_material = ProceduralSkyMaterial.new()
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.68, 0.72, 0.80)
    environment.ambient_light_energy = 0.7
    env.environment = environment
    add_child(env)

    var sun = DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -32, 0)
    sun.light_energy = 1.3
    sun.shadow_enabled = true
    add_child(sun)

    _box("Courtyard Ground", Vector3(0,-0.6,0), Vector3(110,1,110), Color(0.22,0.25,0.23))

    # Seven defensive terraces. Each ring is broken at the south side for a visible gate.
    for tier in range(7):
        var radius := 35.0 - float(tier) * 4.35
        var height := 1.0 + float(tier) * 1.45
        _cylinder("Terrace %d" % (tier+1), Vector3(0, height * 0.5 - 0.1, 0),
            radius, height, Color(0.69,0.70,0.68))
        _ring_wall(radius, height + 1.5, 1.1, Color(0.82,0.83,0.80), tier)
        _add_towers(radius, height + 2.7, tier)

    # Walkable spiral-like ramps connect terraces on the south-east side.
    for tier in range(6):
        var lower_radius := 35.0 - float(tier) * 4.35
        var y := 1.0 + float(tier) * 1.45
        var ramp := _box("Ramp to level %d" % (tier+2),
            Vector3(lower_radius - 2.3, y + 0.75, 0),
            Vector3(8.0, 0.35, 5.0), Color(0.58,0.59,0.57))
        ramp.rotation.z = deg_to_rad(-10)

    # Wide central avenue leading to the citadel.
    _box("Royal Avenue", Vector3(0, 0.1, -7), Vector3(5.5,0.2,48), Color(0.48,0.49,0.47))

    # Citadel and tower.
    _box("Citadel Keep", Vector3(0, 12.8, -8), Vector3(13, 14, 12), Color(0.78,0.80,0.78))
    _box("White Tower", Vector3(0, 25.2, -8), Vector3(3.4, 12, 3.4), Color(0.93,0.94,0.91))
    _box("Tower Crown", Vector3(0, 31.5, -8), Vector3(4.5,1.1,4.5), Color(0.32,0.36,0.40))

    # Outer gatehouse and doors.
    _box("Gatehouse Left", Vector3(-5.2,4.4,35), Vector3(3.5,9,3), Color(0.75,0.77,0.74))
    _box("Gatehouse Right", Vector3(5.2,4.4,35), Vector3(3.5,9,3), Color(0.75,0.77,0.74))
    _box("Gatehouse Bridge", Vector3(0,8.4,35), Vector3(13,2,3), Color(0.75,0.77,0.74))
    _box("Dark Gate", Vector3(0,2.6,34.8), Vector3(6.5,5.2,0.5), Color(0.12,0.14,0.15))

    # Courtyard paving stones.
    for x in range(-5,6):
        for z in range(-5,6):
            _box("Courtyard Stone", Vector3(x*2.7, 0.02, z*2.7),
                Vector3(2.58,0.08,2.58), Color(0.38,0.40,0.40))

func _ring_wall(radius: float, y: float, thick: float, color: Color, tier: int):
    var segments := 64
    for i in range(segments):
        var a := TAU * float(i) / segments
        var b := TAU * float(i+1) / segments
        var mid := (a+b)*0.5
        # Leave a southern opening for the main avenue on the lowest wall.
        if tier == 0 and sin(mid) > 0.94:
            continue
        var length := TAU*radius/segments + 0.2
        var block := _box("Wall tier %d" % (tier+1),
            Vector3(cos(mid)*radius,y,sin(mid)*radius),
            Vector3(length,3.0,thick),color)
        block.rotation.y = -mid

func _add_towers(radius: float, y: float, tier: int):
    for i in range(8):
        var a := TAU * float(i) / 8.0 + 0.18
        var p := Vector3(cos(a)*radius,y,sin(a)*radius)
        _box("Tier %d watchtower" % (tier+1),p,Vector3(2.5,5.8,2.5),Color(0.75,0.77,0.74))

func _box(n: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
    var m := MeshInstance3D.new()
    m.name = n
    var mesh := BoxMesh.new()
    mesh.size = size
    m.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.9
    m.material_override = mat
    m.position = pos
    add_child(m)
    var body := StaticBody3D.new()
    body.position = pos
    var shape := CollisionShape3D.new()
    var box_shape := BoxShape3D.new()
    box_shape.size = size
    shape.shape = box_shape
    body.add_child(shape)
    add_child(body)
    return m

func _cylinder(n: String, pos: Vector3, radius: float, height: float, color: Color):
    var m := MeshInstance3D.new()
    m.name = n
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    m.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.95
    m.material_override = mat
    m.position = pos
    add_child(m)
    var body := StaticBody3D.new()
    body.position = pos
    var cs := CollisionShape3D.new()
    var shape := CylinderShape3D.new()
    shape.radius = radius
    shape.height = height
    cs.shape = shape
    body.add_child(cs)
    add_child(body)

func _build_player():
    player = CharacterBody3D.new()
    player.name = "Gondor Captain"
    player.set_script(PLAYER_SCRIPT)
    player.position = Vector3(0, 1.2, 12)
    add_child(player)
    player.call("setup_camera")
    player.connect("health_changed", Callable(self, "_on_health_changed"))

func _build_wave():
    var count := 4 + wave * 2
    for i in range(count):
        var orc := CharacterBody3D.new()
        orc.name = "Orc_%d" % i
        orc.set_script(ORC_SCRIPT)
        var side := -1.0 if i % 2 == 0 else 1.0
        orc.position = Vector3(side * (8.0 + float(i % 3)*3.0), 1.0, -22.0 - float(i)*3.0)
        orc.target = player
        orc.defeated.connect(_on_orc_defeated)
        add_child(orc)
        spawned += 1

func _build_ui():
    var layer := CanvasLayer.new()
    add_child(layer)

    var panel := Panel.new()
    panel.position = Vector2(18, 16)
    panel.size = Vector2(330, 112)
    layer.add_child(panel)

    var title := Label.new()
    title.text = "MINAS TIRITH  |  GONDOR KAPITANI"
    title.position = Vector2(12, 8)
    title.add_theme_font_size_override("font_size", 17)
    panel.add_child(title)

    health_bar = ProgressBar.new()
    health_bar.position = Vector2(12, 40)
    health_bar.size = Vector2(300, 20)
    health_bar.max_value = 100
    health_bar.value = 100
    panel.add_child(health_bar)

    wave_label = Label.new()
    wave_label.position = Vector2(12, 69)
    wave_label.text = "Hujum to‘lqini: 1"
    panel.add_child(wave_label)

    message_label = Label.new()
    message_label.position = Vector2(20, 140)
    message_label.text = "Qal'ani himoya qiling!"
    message_label.add_theme_font_size_override("font_size", 18)
    layer.add_child(message_label)

    # Right-side combat controls.
    var attack := Button.new()
    attack.text = "QILICH"
    attack.position = Vector2(1080, 565)
    attack.size = Vector2(165, 115)
    attack.add_theme_font_size_override("font_size", 21)
    layer.add_child(attack)
    attack.button_down.connect(func(): player.call("attack"))

    var jump := Button.new()
    jump.text = "SAKRASH"
    jump.position = Vector2(910, 600)
    jump.size = Vector2(145, 80)
    layer.add_child(jump)
    jump.button_down.connect(func(): player.call("set_jump", true))
    jump.button_up.connect(func(): player.call("set_jump", false))

    var sprint := Button.new()
    sprint.text = "YUGURISH"
    sprint.position = Vector2(755, 620)
    sprint.size = Vector2(135, 60)
    layer.add_child(sprint)
    sprint.button_down.connect(func(): player.call("set_sprint", true))
    sprint.button_up.connect(func(): player.call("set_sprint", false))

    # Directional pad. A virtual stick is implemented in player.gd using these four buttons.
    var up := _make_pad_button(layer, "▲", Vector2(92, 515))
    var left := _make_pad_button(layer, "◀", Vector2(25, 580))
    var down := _make_pad_button(layer, "▼", Vector2(92, 645))
    var right := _make_pad_button(layer, "▶", Vector2(159, 580))
    up.button_down.connect(func(): player.call("set_mobile_axis", Vector2(0,-1)))
    up.button_up.connect(func(): player.call("set_mobile_axis", Vector2.ZERO))
    down.button_down.connect(func(): player.call("set_mobile_axis", Vector2(0,1)))
    down.button_up.connect(func(): player.call("set_mobile_axis", Vector2.ZERO))
    left.button_down.connect(func(): player.call("set_mobile_axis", Vector2(-1,0)))
    left.button_up.connect(func(): player.call("set_mobile_axis", Vector2.ZERO))
    right.button_down.connect(func(): player.call("set_mobile_axis", Vector2(1,0)))
    right.button_up.connect(func(): player.call("set_mobile_axis", Vector2.ZERO))

func _make_pad_button(layer: CanvasLayer, caption: String, pos: Vector2) -> Button:
    var b := Button.new()
    b.text = caption
    b.position = pos
    b.size = Vector2(62,62)
    b.add_theme_font_size_override("font_size",22)
    layer.add_child(b)
    return b

func _on_health_changed(value: float):
    if health_bar:
        health_bar.value = value
    if value <= 0:
        message_label.text = "KAPITAN YIQILDI — QAL'A XAVF OSTIDA!"

func _on_orc_defeated():
    defeated += 1
    if defeated >= spawned:
        wave += 1
        spawned = 0
        defeated = 0
        message_label.text = "Yangi hujum to‘lqini boshlandi!"
        wave_label.text = "Hujum to‘lqini: %d" % wave
        _build_wave()
