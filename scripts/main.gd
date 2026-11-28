extends Node3D

const SURAH_NAMES := ["الإخلاص", "الكوثر", "العصر", "النصر", "المسد", "الفلق", "الناس", "قريش", "الماعون", "القدر"]
const RACE_SECONDS := 180.0

var car: CharacterBody3D
var camera: Camera3D
var speed := 0.0
var max_speed := 22.0
var steer := 0.0
var race_time := RACE_SECONDS
var current_stage := 0
var stage_unlocked := false
var player_name := "بطل القرآن"
var sound_on := true
var hud_label: Label
var stage_label: Label
var speed_label: Label
var timer_label: Label
var message_label: Label
var child_label: Label
var closing_label: Label
var stage_panel: PanelContainer
var name_edit: LineEdit
var hold_buttons: Dictionary = {}

func _ready() -> void:
	_configure_controls()
	_build_environment()
	_build_car()
	_build_camera()
	_build_hud()
	_show_stage_card()

func _process(delta: float) -> void:
	_update_camera(delta)
	if race_time > 0.0 and stage_unlocked:
		race_time = maxf(0.0, race_time - delta)
		timer_label.text = "الوقت: %02d:%02d" % [int(race_time) / 60, int(race_time) % 60]
		if race_time <= 0.0:
			_show_message("انتهى وقت الجولة! جرّب مرة ثانية")
	_update_hud()

func _physics_process(delta: float) -> void:
	if car == null:
		return
	var forward := Input.get_action_strength("accelerate")
	var reverse := Input.get_action_strength("brake")
	var left := Input.get_action_strength("steer_left")
	var right := Input.get_action_strength("steer_right")
	speed = move_toward(speed, forward * max_speed - reverse * 8.0, 13.0 * delta)
	if absf(speed) > 0.15:
		car.rotation.y -= (left - right) * delta * clampf(absf(speed) / 8.0, 0.25, 1.3) * signf(speed)
	var direction := -car.global_transform.basis.z
	car.velocity = direction * speed
	car.move_and_slide()
	car.global_position.y = 0.65
	if car.global_position.length() > 230.0:
		car.global_position = Vector3.ZERO
		_show_message("رجعنا إلى ساحة المدينة")

func _configure_controls() -> void:
	for action in ["accelerate", "brake", "steer_left", "steer_right"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	var bindings := {
		"accelerate": [KEY_W, KEY_UP],
		"brake": [KEY_S, KEY_DOWN],
		"steer_left": [KEY_A, KEY_LEFT],
		"steer_right": [KEY_D, KEY_RIGHT]
	}
	for action in bindings:
		for keycode in bindings[action]:
			var event := InputEventKey.new()
			event.physical_keycode = keycode
			InputMap.action_add_event(action, event)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = ProceduralSkyMaterial.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.79, 0.88)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	add_child(sun)
	_add_box("ساحة المدينة", Vector3(0, -0.25, 0), Vector3(500, 0.5, 500), Color(0.28, 0.55, 0.30))
	_add_box("الشارع الرئيسي", Vector3(0, 0.02, -18), Vector3(20, 0.12, 260), Color(0.16, 0.18, 0.21))
	for z in range(-130, 120, 12):
		_add_box("خط الطريق", Vector3(0, 0.10, z), Vector3(0.28, 0.025, 5), Color(0.95, 0.88, 0.58))
	for side in [-1, 1]:
		for i in range(10):
			var z := -110.0 + float(i) * 24.0
			var x := float(side) * (18.0 + float(i % 3) * 5.0)
			var h := 5.0 + float((i * 7) % 9)
			_add_box("مبنى ملون", Vector3(x, h / 2.0, z), Vector3(12, h, 13), [Color("#e7b879"), Color("#d58c75"), Color("#92b9c4"), Color("#d9d0a7")][i % 4])
			for w in range(3):
				_add_box("نافذة", Vector3(x + side * 6.08, 1.8 + float(w) * 1.6, z - 3.0), Vector3(0.08, 0.9, 1.0), Color("#b8e1e8"))
	for i in range(24):
		var z := -115.0 + float(i) * 10.0
		_add_tree(Vector3(-13, 0, z))
		_add_tree(Vector3(13, 0, z))
	_add_box("حديقة الألعاب", Vector3(55, 0.05, -35), Vector3(55, 0.15, 55), Color("#69a85a"))
	_add_box("مسبح ترفيهي", Vector3(-58, 0.12, -55), Vector3(35, 0.25, 28), Color("#38a9d5"))
	_add_box("ساحة التدريب", Vector3(0, 0.05, 70), Vector3(52, 0.15, 40), Color("#d9bd75"))
	_add_gate(Vector3(0, 0, -115))
	_add_box("طريق جانبي", Vector3(58, 0.02, -35), Vector3(90, 0.12, 12), Color("#34383d"))
	_add_box("طريق جانبي", Vector3(-58, 0.02, -55), Vector3(70, 0.12, 12), Color("#34383d"))
	_add_playground(Vector3(55, 0.2, -35))
	_add_street_lamps()

func _add_box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.88
	node.material_override = mat
	add_child(node)
	return node

func _add_playground(center: Vector3) -> void:
	_add_box("منصة الألعاب", center + Vector3(0, 0.2, 0), Vector3(22, 0.35, 18), Color("#e8c66c"))
	_add_box("برج لعبة", center + Vector3(-5, 2.2, -2), Vector3(2, 4, 2), Color("#e56b54"))
	_add_box("جسر لعبة", center + Vector3(0, 3.5, -2), Vector3(9, 0.5, 1.2), Color("#f3d46b"))
	_add_box("منزلق", center + Vector3(5, 1.5, 2), Vector3(1.2, 0.25, 7), Color("#58b8d0"))
	var wheel := MeshInstance3D.new()
	var wheel_mesh := TorusMesh.new()
	wheel_mesh.inner_radius = 3.2
	wheel_mesh.outer_radius = 3.55
	wheel.mesh = wheel_mesh
	wheel.position = center + Vector3(0, 4.3, 7)
	wheel.rotation.x = PI / 2.0
	var wheel_mat := StandardMaterial3D.new()
	wheel_mat.albedo_color = Color("#d85a8b")
	wheel.material_override = wheel_mat
	add_child(wheel)
	for i in range(8):
		var angle := TAU * float(i) / 8.0
		var pod := MeshInstance3D.new()
		var pod_mesh := SphereMesh.new()
		pod_mesh.radius = 0.42
		pod_mesh.height = 0.84
		pod.mesh = pod_mesh
		pod.position = wheel.position + Vector3(cos(angle) * 3.35, sin(angle) * 3.35, 0)
		var pod_mat := StandardMaterial3D.new()
		pod_mat.albedo_color = [Color("#f3b83f"), Color("#54a9d6"), Color("#78b86a"), Color("#e77c62")][i % 4]
		pod.material_override = pod_mat
		add_child(pod)

func _add_street_lamps() -> void:
	for z in range(-105, 105, 30):
		for side in [-1, 1]:
			var x := float(side) * 11.5
			_add_box("عمود إنارة", Vector3(x, 2.7, z), Vector3(0.18, 5.4, 0.18), Color("#48515a"))
			_add_box("مصباح", Vector3(x, 5.45, z), Vector3(1.0, 0.16, 0.35), Color("#f8e9b0"))

func _add_tree(pos: Vector3) -> void:
	var trunk := _add_box("جذع شجرة", pos + Vector3(0, 1.2, 0), Vector3(0.55, 2.4, 0.55), Color("#80552f"))
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 1.7
	sphere.height = 3.4
	crown.mesh = sphere
	crown.position = pos + Vector3(0, 3.2, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#277447")
	crown.material_override = mat
	add_child(crown)

func _add_gate(pos: Vector3) -> void:
	_add_box("بوابة السورة", pos + Vector3(-5, 3, 0), Vector3(1, 6, 1), Color("#e4bd55"))
	_add_box("بوابة السورة", pos + Vector3(5, 3, 0), Vector3(1, 6, 1), Color("#e4bd55"))
	_add_box("قوس البوابة", pos + Vector3(0, 6, 0), Vector3(11, 1, 1), Color("#e4bd55"))

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.name = "PlayerCar"
	add_child(car)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.0, 0.65, 3.8)
	body.mesh = body_mesh
	body.position.y = 0.75
	var red := StandardMaterial3D.new()
	red.albedo_color = Color("#c93632")
	red.metallic = 0.25
	body.material_override = red
	car.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.55, 0.75, 1.8)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.35, -0.25)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("#8dc6d8")
	glass.metallic = 0.35
	cabin.material_override = glass
	car.add_child(cabin)
	_add_car_detail(Vector3(0, 0, 0))
	for x in [-1.05, 1.05]:
		for z in [-1.25, 1.25]:
			var wheel := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.43
			cylinder.bottom_radius = 0.43
			cylinder.height = 0.28
			wheel.mesh = cylinder
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(x, 0.45, z)
			var tire := StandardMaterial3D.new()
			tire.albedo_color = Color("#202124")
			wheel.material_override = tire
			car.add_child(wheel)
	var flag_pole := _add_car_flag()
	car.add_child(flag_pole)
	car.position = Vector3(0, 0.65, 0)

func _add_car_detail(_origin: Vector3) -> void:
	_add_car_box(Vector3(0, 0.62, -1.94), Vector3(1.55, 0.22, 0.12), Color("#33383d"))
	_add_car_box(Vector3(-0.68, 0.9, -1.94), Vector3(0.34, 0.2, 0.08), Color("#fff1bd"))
	_add_car_box(Vector3(0.68, 0.9, -1.94), Vector3(0.34, 0.2, 0.08), Color("#fff1bd"))
	_add_car_box(Vector3(-0.72, 0.78, 1.94), Vector3(0.32, 0.18, 0.08), Color("#e33d35"))
	_add_car_box(Vector3(0.72, 0.78, 1.94), Vector3(0.32, 0.18, 0.08), Color("#e33d35"))
	_add_car_box(Vector3(0, 0.55, -1.98), Vector3(0.72, 0.3, 0.07), Color("#22272c"))

func _add_car_box(pos: Vector3, size: Vector3, color: Color) -> void:
	var detail := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	detail.mesh = mesh
	detail.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	detail.material_override = material
	car.add_child(detail)

func _add_car_flag() -> Node3D:
	var flag_root := Node3D.new()
	flag_root.position = Vector3(0, 1.9, 0.3)
	var pole := MeshInstance3D.new()
	var pole_mesh := CylinderMesh.new()
	pole_mesh.top_radius = 0.035
	pole_mesh.bottom_radius = 0.035
	pole_mesh.height = 1.1
	pole.mesh = pole_mesh
	pole.position.y = 0.5
	flag_root.add_child(pole)
	var flag := MeshInstance3D.new()
	var flag_mesh := BoxMesh.new()
	flag_mesh.size = Vector3(0.95, 0.58, 0.035)
	flag.mesh = flag_mesh
	flag.position = Vector3(0.48, 0.82, 0)
	var flag_mat := StandardMaterial3D.new()
	flag_mat.albedo_color = Color("#ffffff")
	flag.material_override = flag_mat
	flag_root.add_child(flag)
	for y in [-0.18, 0.0, 0.18]:
		var stripe := MeshInstance3D.new()
		var stripe_mesh := BoxMesh.new()
		stripe_mesh.size = Vector3(0.96, 0.19, 0.045)
		stripe.mesh = stripe_mesh
		stripe.position = Vector3(0.48, 0.82 + y, -0.025)
		var stripe_mat := StandardMaterial3D.new()
		stripe_mat.albedo_color = Color("#ce292e") if y > 0 else (Color("#ffffff") if y == 0 else Color("#168044"))
		stripe.material_override = stripe_mat
		flag_root.add_child(stripe)
	return flag_root

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 72
	add_child(camera)
	camera.position = Vector3(0, 5, 9)

func _update_camera(delta: float) -> void:
	if car == null:
		return
	var target := car.global_position + car.global_transform.basis * Vector3(0, 4.3, 8.5)
	camera.global_position = camera.global_position.lerp(target, 1.0 - exp(-4.0 * delta))
	camera.look_at(car.global_position + Vector3(0, 1, 0), Vector3.UP)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 18
	top.offset_top = 14
	top.offset_right = -18
	top.offset_bottom = 66
	root.add_child(top)
	hud_label = _label("أبطال القرآن", 24)
	hud_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(hud_label)
	timer_label = _label("الوقت: 03:00", 20)
	top.add_child(timer_label)
	var right := VBoxContainer.new()
	right.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	right.offset_left = -190
	right.offset_top = -170
	right.offset_right = -20
	right.offset_bottom = -18
	root.add_child(right)
	for pair in [["▲", "accelerate"], ["▼", "brake"], ["◀", "steer_left"], ["▶", "steer_right"]]:
		var b := Button.new()
		b.text = pair[0]
		b.custom_minimum_size = Vector2(72, 48)
		b.button_down.connect(_hold_action.bind(pair[1], true))
		b.button_up.connect(_hold_action.bind(pair[1], false))
		right.add_child(b)
	var left_panel := VBoxContainer.new()
	left_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	left_panel.offset_left = 18
	left_panel.offset_top = -145
	left_panel.offset_right = 230
	left_panel.offset_bottom = -18
	root.add_child(left_panel)
	stage_label = _label("السورة: الكوثر", 19)
	left_panel.add_child(stage_label)
	speed_label = _label("السرعة: 0", 17)
	left_panel.add_child(speed_label)
	var horn := Button.new()
	horn.text = "إعدادات الصوت"
	horn.pressed.connect(_toggle_sound)
	left_panel.add_child(horn)
	stage_panel = PanelContainer.new()
	stage_panel.set_anchors_preset(Control.PRESET_CENTER)
	stage_panel.custom_minimum_size = Vector2(420, 300)
	stage_panel.position = Vector2(-210, -150)
	root.add_child(stage_panel)
	var panel_col := VBoxContainer.new()
	stage_panel.add_child(panel_col)
	message_label = _label("مرحباً بك في أبطال القرآن", 24)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_col.add_child(message_label)
	child_label = _label("👦🏻", 62)
	child_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_col.add_child(child_label)
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "اكتب اسم اللاعب"
	name_edit.text = player_name
	panel_col.add_child(name_edit)
	var info := _label("بطاقة السورة: اقرأ بهدوء، ثم أكّد الإكمال. استكشف المدينة بحرية.", 17)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_col.add_child(info)
	closing_label = _label("صَدَقَ اللهُ العَلِيُّ العَظِيمُ", 20)
	closing_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_col.add_child(closing_label)
	var complete := Button.new()
	complete.text = "أكملت قراءة السورة"
	complete.pressed.connect(_on_surah_completed)
	panel_col.add_child(complete)
	var start := Button.new()
	start.text = "ابدأ المغامرة"
	start.pressed.connect(_start_stage)
	panel_col.add_child(start)
	var close := Button.new()
	close.text = "إغلاق"
	close.pressed.connect(func(): stage_panel.visible = false)
	panel_col.add_child(close)

func _label(value: String, font_size: int) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", Color("#ffffff"))
	l.add_theme_color_override("font_shadow_color", Color("#142b3a"))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	return l

func _hold_action(action: String, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)

func _show_stage_card() -> void:
	stage_panel.visible = true
	message_label.text = "مرحلة %d من 10\nسورة %s" % [current_stage + 1, SURAH_NAMES[current_stage]]
	stage_unlocked = false

func _start_stage() -> void:
	player_name = name_edit.text.strip_edges()
	if player_name.is_empty():
		player_name = "بطل القرآن"
	stage_panel.visible = false
	stage_unlocked = true
	race_time = RACE_SECONDS
	_show_message("يلا يا %s! استكشف المدينة بحرية" % player_name)

func _update_hud() -> void:
	if speed_label:
		speed_label.text = "السرعة: %d" % int(absf(speed) * 4.0)
	if stage_label:
		stage_label.text = "السورة: %s  |  %d/10" % [SURAH_NAMES[current_stage], current_stage + 1]

func _show_message(value: String) -> void:
	if message_label:
		message_label.text = value
		stage_panel.visible = true

func _toggle_sound() -> void:
	sound_on = not sound_on
	_show_message("الصوت: " + ("مفعّل" if sound_on else "متوقف"))

func _on_surah_completed() -> void:
	stage_unlocked = false
	stage_panel.visible = true
	message_label.text = "أحسنت يا بطل القرآن!\nلقد أكملت سورة %s" % SURAH_NAMES[current_stage]
	if current_stage < SURAH_NAMES.size() - 1:
		current_stage += 1
		var next := Button.new()
		next.text = "السورة التالية"
		next.pressed.connect(func():
			next.queue_free()
			_show_stage_card()
		)
		stage_panel.add_child(next)
	else:
		message_label.text = "مبارك! أكملت السور العشر"
