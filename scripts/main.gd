extends Node3D

const SURAH_NAMES := ["الإخلاص", "الكوثر", "العصر", "النصر", "المسد", "الفلق", "الناس", "قريش", "الماعون", "القدر"]
const RACE_SECONDS := 180.0
const DESTINATIONS := [
	"ميسان", "العمارة", "الكميت", "علي الغربي", "شيخ سعد", "الكوت",
	"بغداد - الكرادة", "بغداد - المنصور", "بغداد - الأعظمية", "بغداد - الكاظمية",
	"بغداد - مدينة الصدر", "بغداد - الجادرية", "بغداد - الرصافة", "بغداد - الكرخ",
	"بغداد - الدورة", "بغداد - الشعب", "بغداد - اليرموك", "بغداد - زيونة",
	"بغداد - البلديات", "بغداد - الحرية", "بغداد - الغزالية", "بغداد - العامرية",
	"بغداد - السيدية", "بغداد - البياع", "بغداد - بغداد الجديدة"
]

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
var car_wheels: Array[MeshInstance3D] = []
var engine_audio: AudioStreamPlayer
var panel_col: VBoxContainer
var complete_button: Button
var start_button: Button
var retry_button: Button
var next_button: Button
var close_button: Button
var sound_button: Button
var settings_button: Button
var settings_box: VBoxContainer
var volume_db := -18.0
var course_finished := false

func _ready() -> void:
	_load_player_profile()
	_configure_controls()
	_build_environment()
	_build_car()
	_build_engine_audio()
	_build_camera()
	_build_hud()
	_show_stage_card()

func _process(delta: float) -> void:
	_update_camera(delta)
	if engine_audio and sound_on:
		engine_audio.pitch_scale = 0.75 + clampf(absf(speed) / max_speed, 0.0, 1.0) * 0.85
	if race_time > 0.0 and stage_unlocked:
		race_time = maxf(0.0, race_time - delta)
		timer_label.text = "الوقت: %02d:%02d" % [int(race_time) / 60, int(race_time) % 60]
		if race_time <= 0.0:
			_on_time_expired()
	_update_hud()

func _physics_process(delta: float) -> void:
	if car == null:
		return
	if not stage_unlocked:
		speed = move_toward(speed, 0.0, 20.0 * delta)
		car.velocity = Vector3.ZERO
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
	for wheel in car_wheels:
		wheel.rotate_object_local(Vector3.UP, speed * delta / 0.43)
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
	_build_destination_network()
	_build_city_road_network()
	_add_city_landmarks()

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
	if label == "ساحة المدينة" or (size.x >= 5.0 and size.y >= 3.5 and size.z >= 5.0):
		var static_body := StaticBody3D.new()
		static_body.name = label + "Collision"
		static_body.position = pos
		var collision := CollisionShape3D.new()
		var box_shape := BoxShape3D.new()
		box_shape.size = size
		collision.shape = box_shape
		static_body.add_child(collision)
		add_child(static_body)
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

func _build_destination_network() -> void:
	for i in range(DESTINATIONS.size()):
		var z := -118.0 + float(i) * (236.0 / float(DESTINATIONS.size() - 1))
		var side := 1.0 if i % 2 == 0 else -1.0
		_add_road_sign(DESTINATIONS[i], Vector3(side * 13.5, 0.0, z))

func _build_city_road_network() -> void:
	# A connected grid of side streets makes the city explorable beyond the main avenue.
	for x in [-72.0, 72.0]:
		_add_box("شارع طولي فرعي", Vector3(x, 0.03, -18), Vector3(10, 0.12, 260), Color("#30363d"))
		for z in range(-128, 128, 14):
			_add_box("خط الطريق الفرعي", Vector3(x, 0.10, z), Vector3(0.22, 0.025, 5), Color("#e8d7a1"))
	for z in [-100.0, -55.0, -10.0, 35.0, 80.0, 115.0]:
		_add_box("شارع عرضي", Vector3(0, 0.03, z), Vector3(150, 0.12, 10), Color("#30363d"))
		for x in range(-68, 69, 16):
			_add_box("خط شارع عرضي", Vector3(float(x), 0.10, z), Vector3(5.5, 0.025, 0.22), Color("#e8d7a1"))

func _add_road_sign(title: String, pos: Vector3) -> void:
	for x_offset in [-2.7, 2.7]:
		var post := MeshInstance3D.new()
		var post_mesh := CylinderMesh.new()
		post_mesh.top_radius = 0.09
		post_mesh.bottom_radius = 0.12
		post_mesh.height = 4.1
		post.mesh = post_mesh
		post.position = pos + Vector3(x_offset, 2.05, 0.0)
		var post_material := StandardMaterial3D.new()
		post_material.albedo_color = Color("#66727b")
		post.material_override = post_material
		add_child(post)
	_add_box("لوحة إرشادية", pos + Vector3(0, 3.45, 0), Vector3(6.2, 1.55, 0.22), Color("#176b57"))
	var title_3d := Label3D.new()
	title_3d.text = title
	title_3d.font_size = 28
	title_3d.outline_size = 7
	title_3d.modulate = Color("#fff4d2")
	title_3d.position = pos + Vector3(0, 3.33, -0.14)
	title_3d.rotation.y = PI
	add_child(title_3d)

func _add_city_landmarks() -> void:
	_add_box("ساحة أبطال القرآن", Vector3(38, 0.08, 54), Vector3(48, 0.18, 38), Color("#d8c18a"))
	_add_box("مبنى مركز المعرفة", Vector3(38, 3.2, 48), Vector3(20, 6.4, 12), Color("#e8d6b2"))
	_add_box("مدخل مركز المعرفة", Vector3(38, 1.35, 41.8), Vector3(4.2, 2.7, 0.25), Color("#80583c"))
	_add_box("شريط واجهة المركز", Vector3(38, 5.35, 41.7), Vector3(19, 0.35, 0.28), Color("#1b705c"))
	var sign := Label3D.new()
	sign.text = "مركز أبطال القرآن"
	sign.font_size = 38
	sign.outline_size = 8
	sign.modulate = Color("#fff3d5")
	sign.position = Vector3(38, 5.55, 41.48)
	add_child(sign)
	var fountain := MeshInstance3D.new()
	var fountain_mesh := CylinderMesh.new()
	fountain_mesh.top_radius = 3.4
	fountain_mesh.bottom_radius = 3.8
	fountain_mesh.height = 0.55
	fountain.mesh = fountain_mesh
	fountain.position = Vector3(38, 0.45, 66)
	var fountain_material := StandardMaterial3D.new()
	fountain_material.albedo_color = Color("#4aaacb")
	fountain_material.metallic = 0.18
	fountain.material_override = fountain_material
	add_child(fountain)
	_add_box("ممشى الساحة", Vector3(38, 0.16, 58), Vector3(4, 0.12, 30), Color("#f1e1bd"))
	_add_box("رصيف الطريق الأيمن", Vector3(11, 0.14, -18), Vector3(1.0, 0.22, 260), Color("#c8c0a9"))
	_add_box("رصيف الطريق الأيسر", Vector3(-11, 0.14, -18), Vector3(1.0, 0.22, 260), Color("#c8c0a9"))
	for z in [-8, -4, 0, 4, 8]:
		_add_box("ممر عبور المشاة", Vector3(0, 0.14, 38 + float(z)), Vector3(19, 0.035, 0.8), Color("#f6f2e6"))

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
	var car_collision := CollisionShape3D.new()
	var car_shape := BoxShape3D.new()
	car_shape.size = Vector3(1.8, 1.25, 3.45)
	car_collision.shape = car_shape
	car_collision.position = Vector3(0, 0.72, 0)
	car.add_child(car_collision)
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
	_add_car_box(Vector3(0, 0.58, -1.55), Vector3(1.78, 0.24, 0.8), Color("#d9473e"))
	_add_car_box(Vector3(0, 0.58, 1.55), Vector3(1.78, 0.24, 0.72), Color("#a92728"))
	_add_car_box(Vector3(0, 0.7, -2.0), Vector3(1.65, 0.2, 0.12), Color("#363c42"))
	_add_car_box(Vector3(0, 0.73, 1.98), Vector3(1.65, 0.2, 0.12), Color("#363c42"))
	_add_car_box(Vector3(-1.1, 1.0, -0.25), Vector3(0.28, 0.22, 0.62), Color("#c93632"))
	_add_car_box(Vector3(1.1, 1.0, -0.25), Vector3(0.28, 0.22, 0.62), Color("#c93632"))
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
			car_wheels.append(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.19
			hub_mesh.bottom_radius = 0.19
			hub_mesh.height = 0.31
			hub.mesh = hub_mesh
			hub.rotation.z = PI / 2.0
			var hub_material := StandardMaterial3D.new()
			hub_material.albedo_color = Color("#b9c3c9")
			hub_material.metallic = 0.82
			hub.material_override = hub_material
			wheel.add_child(hub)
	var flag_pole := _add_car_flag()
	car.add_child(flag_pole)
	car.position = Vector3(0, 0.0, 0)

func _add_car_detail(_origin: Vector3) -> void:
	_add_car_box(Vector3(0, 0.62, -1.94), Vector3(1.55, 0.22, 0.12), Color("#33383d"))
	_add_car_box(Vector3(-0.68, 0.9, -1.94), Vector3(0.34, 0.2, 0.08), Color("#fff1bd"))
	_add_car_box(Vector3(0.68, 0.9, -1.94), Vector3(0.34, 0.2, 0.08), Color("#fff1bd"))
	_add_car_box(Vector3(-0.72, 0.78, 1.94), Vector3(0.32, 0.18, 0.08), Color("#e33d35"))
	_add_car_box(Vector3(0.72, 0.78, 1.94), Vector3(0.32, 0.18, 0.08), Color("#e33d35"))
	_add_car_box(Vector3(0, 0.55, -1.98), Vector3(0.72, 0.3, 0.07), Color("#22272c"))
	_add_car_box(Vector3(-0.82, 1.05, -0.25), Vector3(0.1, 0.28, 0.55), Color("#202a30"))
	_add_car_box(Vector3(0.82, 1.05, -0.25), Vector3(0.1, 0.28, 0.55), Color("#202a30"))
	_add_car_box(Vector3(-0.84, 0.94, -0.25), Vector3(0.26, 0.08, 0.28), Color("#a9d9e8"))
	_add_car_box(Vector3(0.84, 0.94, -0.25), Vector3(0.26, 0.08, 0.28), Color("#a9d9e8"))
	_add_car_box(Vector3(0, 0.93, -2.03), Vector3(0.9, 0.16, 0.08), Color("#31363b"))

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

func _build_engine_audio() -> void:
	var sample_rate := 22050
	var samples := PackedByteArray()
	for i in range(sample_rate):
		var t := float(i) / float(sample_rate)
		var wave := sin(TAU * 72.0 * t) * 0.55 + sin(TAU * 144.0 * t) * 0.2
		var value := int(clampf(wave * 4200.0, -32767.0, 32767.0))
		samples.append(value & 0xff)
		samples.append((value >> 8) & 0xff)
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = sample_rate
	stream.stereo = false
	stream.data = samples
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = sample_rate
	engine_audio = AudioStreamPlayer.new()
	engine_audio.stream = stream
	engine_audio.volume_db = volume_db
	add_child(engine_audio)
	engine_audio.play()
	engine_audio.stream_paused = not sound_on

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
	var controls := GridContainer.new()
	controls.columns = 2
	controls.add_theme_constant_override("h_separation", 8)
	controls.add_theme_constant_override("v_separation", 8)
	right.add_child(controls)
	for pair in [["▲", "accelerate"], ["◀", "steer_left"], ["▶", "steer_right"], ["▼", "brake"]]:
		var b := Button.new()
		b.text = pair[0]
		b.custom_minimum_size = Vector2(78, 62)
		b.add_theme_font_size_override("font_size", 25)
		b.button_down.connect(_hold_action.bind(pair[1], true))
		b.button_up.connect(_hold_action.bind(pair[1], false))
		controls.add_child(b)
	var left_panel := VBoxContainer.new()
	left_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	left_panel.offset_left = 18
	left_panel.offset_top = -145
	left_panel.offset_right = 230
	left_panel.offset_bottom = -18
	root.add_child(left_panel)
	stage_label = _label("السورة: الإخلاص", 19)
	left_panel.add_child(stage_label)
	speed_label = _label("السرعة: 0", 17)
	left_panel.add_child(speed_label)
	settings_button = Button.new()
	settings_button.text = "⚙ الإعدادات"
	settings_button.pressed.connect(_toggle_settings)
	left_panel.add_child(settings_button)
	settings_box = VBoxContainer.new()
	settings_box.visible = false
	left_panel.add_child(settings_box)
	sound_button = Button.new()
	sound_button.text = "الصوت: تشغيل" if sound_on else "الصوت: إيقاف"
	sound_button.pressed.connect(_toggle_sound)
	settings_box.add_child(sound_button)
	var speed_controls := HBoxContainer.new()
	settings_box.add_child(speed_controls)
	var slower := Button.new()
	slower.text = "سرعة -"
	slower.pressed.connect(_change_max_speed.bind(-3.0))
	speed_controls.add_child(slower)
	var faster := Button.new()
	faster.text = "سرعة +"
	faster.pressed.connect(_change_max_speed.bind(3.0))
	speed_controls.add_child(faster)
	var volume_controls := HBoxContainer.new()
	settings_box.add_child(volume_controls)
	var quieter := Button.new()
	quieter.text = "الصوت -"
	quieter.pressed.connect(_change_volume.bind(-3.0))
	volume_controls.add_child(quieter)
	var louder := Button.new()
	louder.text = "الصوت +"
	louder.pressed.connect(_change_volume.bind(3.0))
	volume_controls.add_child(louder)
	complete_button = Button.new()
	complete_button.text = "أكملت قراءة السورة ✓"
	complete_button.visible = false
	complete_button.pressed.connect(_on_surah_completed)
	left_panel.add_child(complete_button)
	stage_panel = PanelContainer.new()
	stage_panel.set_anchors_preset(Control.PRESET_CENTER)
	stage_panel.custom_minimum_size = Vector2(420, 300)
	stage_panel.position = Vector2(-210, -150)
	root.add_child(stage_panel)
	panel_col = VBoxContainer.new()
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
	start_button = Button.new()
	start_button.text = "ابدأ المغامرة"
	start_button.pressed.connect(_start_stage)
	panel_col.add_child(start_button)
	retry_button = Button.new()
	retry_button.text = "إعادة المحاولة"
	retry_button.visible = false
	retry_button.pressed.connect(_start_stage)
	panel_col.add_child(retry_button)
	next_button = Button.new()
	next_button.text = "السورة التالية"
	next_button.visible = false
	next_button.pressed.connect(_go_next_stage)
	panel_col.add_child(next_button)
	close_button = Button.new()
	close_button.text = "إغلاق"
	close_button.pressed.connect(func(): stage_panel.visible = false)
	panel_col.add_child(close_button)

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
	if pressed and stage_unlocked:
		Input.action_press(action)
	else:
		Input.action_release(action)

func _load_player_profile() -> void:
	var config := ConfigFile.new()
	if config.load("user://player.cfg") != OK:
		return
	player_name = str(config.get_value("player", "name", player_name))
	max_speed = clampf(float(config.get_value("player", "max_speed", max_speed)), 12.0, 32.0)
	volume_db = clampf(float(config.get_value("player", "volume_db", volume_db)), -30.0, -6.0)
	sound_on = bool(config.get_value("player", "sound_on", sound_on))

func _save_player_profile() -> void:
	var config := ConfigFile.new()
	config.set_value("player", "name", player_name)
	config.set_value("player", "max_speed", max_speed)
	config.set_value("player", "volume_db", volume_db)
	config.set_value("player", "sound_on", sound_on)
	config.save("user://player.cfg")

func _show_stage_card() -> void:
	stage_unlocked = false
	complete_button.visible = false
	start_button.visible = true
	start_button.text = "ابدأ المغامرة"
	retry_button.visible = false
	next_button.visible = false
	close_button.visible = false
	stage_panel.visible = true
	message_label.text = "مرحلة %d من 10\nسورة %s" % [current_stage + 1, SURAH_NAMES[current_stage]]

func _start_stage() -> void:
	if course_finished:
		current_stage = 0
		course_finished = false
	player_name = name_edit.text.strip_edges()
	if player_name.is_empty():
		player_name = "بطل القرآن"
	name_edit.text = player_name
	_save_player_profile()
	stage_panel.visible = false
	close_button.visible = false
	start_button.visible = false
	retry_button.visible = false
	next_button.visible = false
	stage_unlocked = true
	complete_button.visible = true
	race_time = RACE_SECONDS
	speed = 0.0
	timer_label.text = "الوقت: 03:00"
	_update_hud()

func _on_time_expired() -> void:
	stage_unlocked = false
	speed = 0.0
	complete_button.visible = false
	start_button.visible = false
	next_button.visible = false
	close_button.visible = false
	retry_button.visible = true
	message_label.text = "انتهى وقت الجولة. حاول مرة ثانية!"
	stage_panel.visible = true
	timer_label.text = "الوقت: 00:00"

func _go_next_stage() -> void:
	if current_stage < SURAH_NAMES.size() - 1:
		current_stage += 1
	_show_stage_card()

func _toggle_settings() -> void:
	settings_box.visible = not settings_box.visible

func _change_volume(amount: float) -> void:
	volume_db = clampf(volume_db + amount, -30.0, -6.0)
	if engine_audio:
		engine_audio.volume_db = volume_db
	_update_hud()
	_save_player_profile()


func _update_hud() -> void:
	if speed_label:
		speed_label.text = "السرعة: %d  | الحد: %d" % [int(absf(speed) * 4.0), int(max_speed * 4.0)]
	if stage_label:
		stage_label.text = "السورة: %s  | المنطقة: %s  | %d/10" % [SURAH_NAMES[current_stage], DESTINATIONS[current_stage % DESTINATIONS.size()], current_stage + 1]

func _show_message(value: String) -> void:
	if message_label:
		message_label.text = value
		close_button.visible = true
		stage_panel.visible = true

func _toggle_sound() -> void:
	sound_on = not sound_on
	if engine_audio:
		engine_audio.stream_paused = not sound_on
	if sound_button:
		sound_button.text = "الصوت: تشغيل" if sound_on else "الصوت: إيقاف"
	_save_player_profile()

func _change_max_speed(amount: float) -> void:
	max_speed = clampf(max_speed + amount, 12.0, 32.0)
	_update_hud()
	_save_player_profile()

func _on_surah_completed() -> void:
	if not stage_unlocked:
		return
	stage_unlocked = false
	speed = 0.0
	complete_button.visible = false
	stage_panel.visible = true
	retry_button.visible = false
	start_button.visible = false
	close_button.visible = false
	if current_stage < SURAH_NAMES.size() - 1:
		message_label.text = "أحسنت يا %s!\nلقد أكملت سورة %s" % [player_name, SURAH_NAMES[current_stage]]
		next_button.visible = true
	else:
		course_finished = true
		message_label.text = "مبارك يا %s!\nأكملت السور العشر" % player_name
		start_button.text = "ابدأ من جديد"
		start_button.visible = true
