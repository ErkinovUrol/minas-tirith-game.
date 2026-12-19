extends CharacterBody3D

signal defeated

var target: Node3D
var health := 100.0
var speed := 2.0
var attack_timer := 0.0
var attack_range := 2.1

func _ready():
    add_to_group("orcs")
    _make_orc()

func _make_orc():
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.22,0.34,0.16)
    skin.roughness = 0.95
    var body := MeshInstance3D.new()
    var capsule := CapsuleMesh.new()
    capsule.radius = 0.52
    capsule.height = 1.9
    body.mesh = capsule
    body.material_override = skin
    body.position.y = 1.0
    add_child(body)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.35
    head.mesh = head_mesh
    head.material_override = skin
    head.position.y = 2.05
    add_child(head)

    var helmet := MeshInstance3D.new()
    var helmet_mesh := BoxMesh.new()
    helmet_mesh.size = Vector3(0.9,0.35,0.85)
    helmet.mesh = helmet_mesh
    var dark := StandardMaterial3D.new()
    dark.albedo_color = Color(0.18,0.18,0.16)
    dark.metallic = 0.45
    helmet.material_override = dark
    helmet.position.y = 2.28
    add_child(helmet)

    var weapon := MeshInstance3D.new()
    var axe := BoxMesh.new()
    axe.size = Vector3(0.14,1.0,0.14)
    weapon.mesh = axe
    weapon.material_override = dark
    weapon.position = Vector3(0.58,1.0,-0.18)
    add_child(weapon)

func _physics_process(delta):
    if target == null or float(target.get("health")) <= 0.0:
        velocity.x = move_toward(velocity.x,0,4*delta)
        velocity.z = move_toward(velocity.z,0,4*delta)
        return
    attack_timer = maxf(0.0,attack_timer-delta)
    var diff := target.global_position-global_position
    diff.y = 0
    if diff.length() > attack_range:
        var dir := diff.normalized()
        velocity.x = dir.x*speed
        velocity.z = dir.z*speed
        look_at(global_position+dir,Vector3.UP)
    else:
        velocity.x = 0
        velocity.z = 0
        if attack_timer <= 0:
            attack_timer = 1.35
            target.call("take_damage", 7.0)
    if not is_on_floor():
        velocity.y -= 20.0*delta
    move_and_slide()

func take_damage(amount: float):
    health -= amount
    if health <= 0:
        defeated.emit()
        queue_free()
