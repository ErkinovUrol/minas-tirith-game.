extends CharacterBody3D

signal health_changed(value: float)

var camera: Camera3D
var health := 100.0
var walk_speed := 5.2
var run_speed := 8.0
var jump_velocity := 7.0
var gravity := 20.0
var attack_cooldown := 0.0
var mobile_axis := Vector2.ZERO
var sprinting := false
var jump_held := false
var yaw := 0.0
var pitch := -0.18
var look_touch_id := -1
var last_touch := Vector2.ZERO
var sword: MeshInstance3D
var attack_anim := 0.0

func _ready():
    _make_captain()

func setup_camera():
    camera = Camera3D.new()
    camera.position = Vector3(0, 3.2, 6.8)
    camera.rotation.x = -0.22
    camera.current = true
    add_child(camera)

func _make_captain():
    var armor := StandardMaterial3D.new()
    armor.albedo_color = Color(0.70,0.75,0.80)
    armor.metallic = 0.72
    armor.roughness = 0.3

    var body := MeshInstance3D.new()
    var torso := CapsuleMesh.new()
    torso.radius = 0.43
    torso.height = 1.35
    body.mesh = torso
    body.material_override = armor
    body.position.y = 1.15
    add_child(body)

    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.29
    head.mesh = head_mesh
    var skin := StandardMaterial3D.new()
    skin.albedo_color = Color(0.68,0.52,0.39)
    head.material_override = skin
    head.position.y = 2.05
    add_child(head)

    # Gondor-style white surcoat panel and shoulder guards.
    var tabard := MeshInstance3D.new()
    var tabard_mesh := BoxMesh.new()
    tabard_mesh.size = Vector3(0.65,0.95,0.12)
    tabard.mesh = tabard_mesh
    var white := StandardMaterial3D.new()
    white.albedo_color = Color(0.88,0.89,0.86)
    tabard.material_override = white
    tabard.position = Vector3(0,1.15,-0.34)
    add_child(tabard)

    for side in [-1.0,1.0]:
        var shoulder := MeshInstance3D.new()
        var shoulder_mesh := SphereMesh.new()
        shoulder_mesh.radius = 0.32
        shoulder.mesh = shoulder_mesh
        shoulder.material_override = armor
        shoulder.position = Vector3(side*0.48,1.65,0)
        shoulder.scale = Vector3(1.0,0.75,1.0)
        add_child(shoulder)

    var helmet := MeshInstance3D.new()
    var helmet_mesh := SphereMesh.new()
    helmet_mesh.radius = 0.34
    helmet.mesh = helmet_mesh
    var helm_mat := StandardMaterial3D.new()
    helm_mat.albedo_color = Color(0.72,0.76,0.80)
    helm_mat.metallic = 0.8
    helmet.material_override = helm_mat
    helmet.position = Vector3(0,2.15,0)
    helmet.scale = Vector3(1,0.72,1)
    add_child(helmet)

    sword = MeshInstance3D.new()
    var blade := BoxMesh.new()
    blade.size = Vector3(0.10,1.05,0.09)
    sword.mesh = blade
    var steel := StandardMaterial3D.new()
    steel.albedo_color = Color(0.88,0.91,0.96)
    steel.metallic = 0.9
    sword.material_override = steel
    sword.position = Vector3(0.62,1.0,-0.25)
    sword.rotation.z = -0.22
    add_child(sword)

    var shield := MeshInstance3D.new()
    var shield_mesh := BoxMesh.new()
    shield_mesh.size = Vector3(0.72,0.9,0.13)
    shield.mesh = shield_mesh
    var shield_mat := StandardMaterial3D.new()
    shield_mat.albedo_color = Color(0.20,0.27,0.34)
    shield_mat.metallic = 0.6
    shield.material_override = shield_mat
    shield.position = Vector3(-0.62,1.0,-0.15)
    add_child(shield)

func _unhandled_input(event):
    # Drag on the right half of the screen to rotate the camera.
    if event is InputEventScreenTouch:
        if event.pressed and event.position.x > get_viewport().size.x * 0.42:
            look_touch_id = event.index
            last_touch = event.position
        elif not event.pressed and event.index == look_touch_id:
            look_touch_id = -1
    elif event is InputEventScreenDrag and event.index == look_touch_id:
        var delta := event.position - last_touch
        last_touch = event.position
        yaw -= delta.x * 0.006
        pitch = clampf(pitch - delta.y * 0.004, -0.75, 0.15)
    elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
        yaw -= event.relative.x * 0.004
        pitch = clampf(pitch - event.relative.y * 0.004, -0.75, 0.15)

func _physics_process(delta):
    attack_cooldown = maxf(0.0, attack_cooldown-delta)
    attack_anim = maxf(0.0, attack_anim-delta)
    if sword:
        sword.rotation.x = -1.2 if attack_anim > 0.0 else 0.0
        sword.rotation.z = -0.8 if attack_anim > 0.0 else -0.22

    if not is_on_floor():
        velocity.y -= gravity*delta
    elif jump_held or Input.is_action_just_pressed("ui_accept"):
        velocity.y = jump_velocity

    var keys := Input.get_vector("ui_left","ui_right","ui_up","ui_down")
    var input_dir := mobile_axis if mobile_axis.length() > 0.05 else keys
    var basis := Basis(Vector3.UP, yaw)
    var direction := basis * Vector3(input_dir.x,0,input_dir.y)
    if direction.length() > 0.1:
        direction = direction.normalized()
        var desired_speed := run_speed if sprinting else walk_speed
        velocity.x = direction.x * desired_speed
        velocity.z = direction.z * desired_speed
        rotation.y = atan2(-direction.x,-direction.z)
    else:
        velocity.x = move_toward(velocity.x,0,walk_speed*6*delta)
        velocity.z = move_toward(velocity.z,0,walk_speed*6*delta)

    move_and_slide()
    if camera:
        camera.position = Vector3(sin(yaw)*6.8, 3.0 + pitch*1.2, cos(yaw)*6.8)
        camera.look_at(global_position + Vector3(0,1.3,0), Vector3.UP)

    if Input.is_action_just_pressed("ui_select"):
        attack()

func set_mobile_axis(value: Vector2):
    mobile_axis = value

func set_sprint(value: bool):
    sprinting = value

func set_jump(value: bool):
    jump_held = value

func attack():
    if attack_cooldown > 0.0 or health <= 0:
        return
    attack_cooldown = 0.55
    attack_anim = 0.22
    for enemy in get_tree().get_nodes_in_group("orcs"):
        if enemy is Node3D:
            var offset := enemy.global_position - global_position
            var distance := offset.length()
            var facing := -global_transform.basis.z
            if distance < 3.4 and facing.dot(offset.normalized()) > 0.15:
                if enemy.has_method("take_damage"):
                    enemy.take_damage(40)

func take_damage(amount: float):
    health = maxf(0.0, health-amount)
    health_changed.emit(health)
