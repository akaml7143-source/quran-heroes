extends Node3D

const SURAH_NAMES := ["الإخلاص", "الكوثر", "العصر", "النصر", "المسد", "الفلق", "الناس", "قريش", "الماعون", "القدر"]
const RACE_SECONDS := 180.0

const CITY_NAMES := [
	"مدينة المنتزهات", "مدينة الحدائق", "مدينة المطاعم", "مدينة الكراج",
	"مدينة الملعب", "مدينة قاعة الملاكمة", "مدينة المكتبة والعلوم",
	"مدينة السوق والرحلات", "مدينة التكافل والخبز", "مدينة النجوم والحديقة الليلية"
]
const SURAH_TEXT := [
	"قُلْ هُوَ اللَّهُ أَحَدٌ\nاللَّهُ الصَّمَدُ\nلَمْ يَلِدْ وَلَمْ يُولَدْ\nوَلَمْ يَكُن لَّهُ كُفُوًا أَحَدٌ",
	"إِنَّا أَعْطَيْنَاكَ الْكَوْثَرَ\nفَصَلِّ لِرَبِّكَ وَانْحَرْ\nإِنَّ شَانِئَكَ هُوَ الْأَبْتَرُ",
	"وَالْعَصْرِ\nإِنَّ الْإِنسَانَ لَفِي خُسْرٍ\nإِلَّا الَّذِينَ آمَنُوا وَعَمِلُوا الصَّالِحَاتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ",
	"إِذَا جَاءَ نَصْرُ اللَّهِ وَالْفَتْحُ\nوَرَأَيْتَ النَّاسَ يَدْخُلُونَ فِي دِينِ اللَّهِ أَفْوَاجًا\nفَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ إِنَّهُ كَانَ تَوَّابًا",
	"تَبَّتْ يَدَا أَبِي لَهَبٍ وَتَبَّ\nمَا أَغْنَىٰ عَنْهُ مَالُهُ وَمَا كَسَبَ\nسَيَصْلَىٰ نَارًا ذَاتَ لَهَبٍ\nوَامْرَأَتُهُ حَمَّالَةَ الْحَطَبِ\nفِي جِيدِهَا حَبْلٌ مِّن مَّسَدٍ",
	"قُلْ أَعُوذُ بِرَبِّ الْفَلَقِ\nمِن شَرِّ مَا خَلَقَ\nوَمِن شَرِّ غَاسِقٍ إِذَا وَقَبَ\nوَمِن شَرِّ النَّفَّاثَاتِ فِي الْعُقَدِ\nوَمِن شَرِّ حَاسِدٍ إِذَا حَسَدَ",
	"قُلْ أَعُوذُ بِرَبِّ النَّاسِ\nمَلِكِ النَّاسِ\nإِلَٰهِ النَّاسِ\nمِن شَرِّ الْوَسْوَاسِ الْخَنَّاسِ\nالَّذِي يُوَسْوِسُ فِي صُدُورِ النَّاسِ\nمِنَ الْجِنَّةِ وَالنَّاسِ",
	"لِإِيلَافِ قُرَيْشٍ\nإِيلَافِهِمْ رِحْلَةَ الشِّتَاءِ وَالصَّيْفِ\nفَلْيَعْبُدُوا رَبَّ هَٰذَا الْبَيْتِ\nالَّذِي أَطْعَمَهُم مِّن جُوعٍ وَآمَنَهُم مِّنْ خَوْفٍ",
	"أَرَأَيْتَ الَّذِي يُكَذِّبُ بِالدِّينِ\nفَذَٰلِكَ الَّذِي يَدُعُّ الْيَتِيمَ\nوَلَا يَحُضُّ عَلَىٰ طَعَامِ الْمِسْكِينِ\nفَوَيْلٌ لِّلْمُصَلِّينَ\nالَّذِينَ هُمْ عَن صَلَاتِهِمْ سَاهُونَ\nالَّذِينَ هُمْ يُرَاءُونَ\nوَيَمْنَعُونَ الْمَاعُونَ",
	"إِنَّا أَنزَلْنَاهُ فِي لَيْلَةِ الْقَدْرِ\nوَمَا أَدْرَاكَ مَا لَيْلَةُ الْقَدْرِ\nلَيْلَةُ الْقَدْرِ خَيْرٌ مِّنْ أَلْفِ شَهْرٍ\nتَنَزَّلُ الْمَلَائِكَةُ وَالرُّوحُ فِيهَا بِإِذْنِ رَبِّهِم مِّن كُلِّ أَمْرٍ\nسَلَامٌ هِيَ حَتَّىٰ مَطْلَعِ الْفَجْرِ"
]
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
var surah_text_label: Label
var child_walkers: Array[Node3D] = []
var child_origins: Array[Vector3] = []
var child_phases: Array[float] = []
var child_rigs: Array[Dictionary] = []
var child_walk_clock := 0.0
var rival_cars: Array[Node3D] = []
var rival_clock := 0.0

func _ready() -> void:
	_load_player_profile()
	_configure_controls()
	_build_environment()
	_build_car()
	_build_rival_cars()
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
	_update_city_children(delta)
	_update_rival_cars(delta)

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
	var sky := Sky.new()
	var sky_material := PanoramaSkyMaterial.new()
	if ResourceLoader.exists("res://assets/materials/daylight_2k.hdr"):
		sky_material.panorama = load("res://assets/materials/daylight_2k.hdr") as Texture2D
	else:
		var fallback_sky := ProceduralSkyMaterial.new()
		sky.sky_material = fallback_sky
	if sky_material.panorama != null:
		sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 180.0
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
	_build_ten_cities()
	_build_race_showcase()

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
	if label == "ساحة المدينة":
		_apply_surface_texture(node, "res://assets/materials/grass_color.jpg", Vector3(90, 90, 1))
	elif label == "الشارع الرئيسي" or label.contains("شارع طولي") or label.contains("شارع عرضي") or label == "طريق جانبي":
		_apply_surface_texture(node, "res://assets/materials/asphalt_color.jpg", Vector3(36, 36, 1))
	elif label.contains("رصيف") or label == "ممشى الساحة":
		_apply_surface_texture(node, "res://assets/materials/concrete_color.jpg", Vector3(18, 18, 1))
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

func _apply_surface_texture(node: MeshInstance3D, texture_path: String, uv_scale: Vector3) -> void:
	if not ResourceLoader.exists(texture_path):
		return
	var texture := load(texture_path) as Texture2D
	if texture == null:
		return
	var material := StandardMaterial3D.new()
	material.albedo_texture = texture
	material.roughness = 0.94
	material.uv1_scale = uv_scale
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	node.material_override = material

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
	_add_city_cylinder(pos + Vector3(0, 1.25, 0), 0.28, 2.5, Color("#795437"))
	for cluster in [
		Vector3(0, 3.05, 0), Vector3(-0.78, 2.75, 0.15),
		Vector3(0.72, 2.82, -0.12), Vector3(0.10, 3.62, 0.08)
	]:
		var canopy := SphereMesh.new()
		canopy.radius = 1.15 if cluster.y < 3.2 else 0.92
		canopy.height = canopy.radius * 1.9
		canopy.radial_segments = 32
		canopy.rings = 20
		var leaf_color := Color("#347b48") if cluster.x < 0.2 else Color("#3e894d")
		var leaf := _add_city_mesh(canopy, pos + cluster, leaf_color)
		leaf.scale = Vector3(1.18, 1.0, 0.98)

func _add_gate(pos: Vector3) -> void:
	_add_box("بوابة السورة", pos + Vector3(-5, 3, 0), Vector3(1, 6, 1), Color("#e4bd55"))
	_add_box("بوابة السورة", pos + Vector3(5, 3, 0), Vector3(1, 6, 1), Color("#e4bd55"))
	_add_box("قوس البوابة", pos + Vector3(0, 6, 0), Vector3(11, 1, 1), Color("#e4bd55"))


func _build_ten_cities() -> void:
	# Every pedestrian plaza is set well inside the blocks, away from the main and side roads.
	var z_positions := [-78.0, -32.0, 13.0, 58.0, 103.0]
	for i in range(10):
		var side := -1.0 if i < 5 else 1.0
		var row := i % 5
		var center := Vector3(side * 43.0, 0.0, z_positions[row])
		_build_city_plaza(i, center)

func _build_city_plaza(index: int, center: Vector3) -> void:
	var platform := CylinderMesh.new()
	platform.top_radius = 11.0
	platform.bottom_radius = 11.0
	platform.height = 0.34
	var paved_platform := _add_city_mesh(platform, center + Vector3(0, 0.18, 0), Color("#d9c99d"))
	_apply_surface_texture(paved_platform, "res://assets/materials/concrete_color.jpg", Vector3(6, 6, 1))
	var inner := CylinderMesh.new()
	inner.top_radius = 8.8
	inner.bottom_radius = 8.8
	inner.height = 0.12
	var inner_ground := _add_city_mesh(inner, center + Vector3(0, 0.42, 0), [Color("#75b95f"), Color("#7dbd68"), Color("#d6b982"), Color("#8db5bd"), Color("#63a86a")][index % 5])
	_apply_surface_texture(inner_ground, "res://assets/materials/grass_color.jpg", Vector3(5, 5, 1))
	# Decorative low bollards mark the pedestrian-only plaza perimeter.
	for n in range(16):
		var a := TAU * float(n) / 16.0
		var post := CylinderMesh.new()
		post.top_radius = 0.12
		post.bottom_radius = 0.18
		post.height = 0.75
		_add_city_mesh(post, center + Vector3(cos(a) * 9.8, 0.78, sin(a) * 9.8), Color("#f1d27b"))
	_add_city_furniture(center)
	_add_city_gate(index, center)
	_add_city_theme(index, center)
	var sign := Label3D.new()
	sign.text = CITY_NAMES[index] + "\\nسورة " + SURAH_NAMES[index]
	sign.font_size = 28
	sign.outline_size = 7
	sign.modulate = Color("#fff8df")
	sign.position = center + Vector3(0, 5.3, -8.2)
	sign.rotation.y = PI
	add_child(sign)
	_add_white_child(center + Vector3(-3.0, 0.0, 1.5), index * 1.7)
	_add_white_child(center + Vector3(3.0, 0.0, -1.8), index * 1.7 + 2.4)

func _add_city_furniture(center: Vector3) -> void:
	# Seating, planters and lights are located around the edge; the centre remains a clear child walking loop.
	for side in [-1.0, 1.0]:
		var bench_center := center + Vector3(side * 6.1, 0.0, 5.3)
		_add_city_box(bench_center + Vector3(0, 0.48, 0), Vector3(2.2, 0.13, 0.72), Color("#93633f"))
		_add_city_box(bench_center + Vector3(0, 0.88, 0.30), Vector3(2.2, 0.68, 0.12), Color("#a4774e"))
		for x_offset in [-0.82, 0.82]:
			_add_city_box(bench_center + Vector3(x_offset, 0.22, -0.18), Vector3(0.13, 0.48, 0.13), Color("#515d61"))
		var planter_center := center + Vector3(side * 7.0, 0.0, -4.8)
		_add_city_cylinder(planter_center + Vector3(0, 0.34, 0), 0.82, 0.62, Color("#b9a78c"))
		for plant_index in range(7):
			var a := TAU * float(plant_index) / 7.0
			_add_city_sphere(planter_center + Vector3(cos(a) * 0.48, 0.9, sin(a) * 0.48), 0.27, [Color("#347e47"), Color("#438d4b"), Color("#528f4d")][plant_index % 3])
	for side in [-1.0, 1.0]:
		for row in [-1.0, 1.0]:
			var lamp_pos := center + Vector3(side * 8.4, 0.0, row * 5.7)
			_add_city_cylinder(lamp_pos + Vector3(0, 1.65, 0), 0.075, 3.3, Color("#48545b"))
			_add_city_sphere(lamp_pos + Vector3(0, 3.38, 0), 0.22, Color("#fff0bd"))

func _add_city_gate(index: int, center: Vector3) -> void:
	var gold := Color("#f1c85b")
	_add_city_box(center + Vector3(-4.2, 2.0, -8.7), Vector3(0.55, 4.0, 0.65), gold)
	_add_city_box(center + Vector3(4.2, 2.0, -8.7), Vector3(0.55, 4.0, 0.65), gold)
	_add_city_box(center + Vector3(0, 4.0, -8.7), Vector3(8.8, 0.55, 0.65), gold)
	var portal := TorusMesh.new()
	portal.inner_radius = 2.0
	portal.outer_radius = 2.25
	var ring := _add_city_mesh(portal, center + Vector3(0, 2.35, -8.2), Color("#52e47b"))
	ring.rotation.x = PI / 2.0

func _add_city_theme(index: int, c: Vector3) -> void:
	match index:
		0: # Amusement park: slide towers and ferris wheel
			_add_city_box(c + Vector3(-5, 1.5, 1), Vector3(2.0, 3.0, 2.0), Color("#ef765b"))
			var slide := _add_city_box(c + Vector3(-2.8, 1.1, 2.5), Vector3(1.0, 0.22, 5.2), Color("#39bde0"))
			slide.rotation.x = -0.28
			var wheel := TorusMesh.new()
			wheel.inner_radius = 2.0
			wheel.outer_radius = 2.25
			var fw := _add_city_mesh(wheel, c + Vector3(4.8, 3.2, 2.0), Color("#ed72a2"))
			fw.rotation.x = PI / 2.0
			_add_city_cylinder(c + Vector3(4.8, 0.4, 2.0), 0.45, 0.8, Color("#f5c34e"))
		1: # Botanical garden and pond
			_add_city_box(c + Vector3(0, 0.55, 3), Vector3(7, 0.18, 3.2), Color("#43b8d8"))
			for p in [Vector3(-5, 0, -3), Vector3(5, 0, -3), Vector3(-5, 0, 5), Vector3(5, 0, 5)]:
				_add_tree(c + p)
				_add_city_sphere(c + p + Vector3(1.2, 0.8, 0), 0.38, Color("#f5a3c3"))
				_add_city_sphere(c + p + Vector3(-1.0, 0.8, 0.4), 0.38, Color("#f6d05a"))
		2: # Cafe tables and restaurant canopies
			for p in [Vector3(-4, 0, -2), Vector3(4, 0, -2), Vector3(-4, 0, 4), Vector3(4, 0, 4)]:
				_add_city_cylinder(c + p + Vector3(0, 1.0, 0), 0.9, 0.18, Color("#f0b34d"))
				_add_city_cylinder(c + p + Vector3(0, 0.48, 0), 0.12, 0.9, Color("#865d45"))
				_add_city_box(c + p + Vector3(0, 2.0, 0), Vector3(2.8, 0.18, 2.2), Color("#e87e69"))
		3: # Colorful toy-car garage and ramp
			for j in range(3):
				_add_city_box(c + Vector3(-5 + j * 5.0, 1.0, -1), Vector3(3.5, 1.5, 2.2), [Color("#ed6958"), Color("#42a9d2"), Color("#f0c34d")][j])
			var ramp := _add_city_box(c + Vector3(0, 0.8, 4), Vector3(8, 0.25, 3), Color("#7a8b99"))
			ramp.rotation.x = -0.16
		4: # Soccer pitch and goals
			_add_city_box(c + Vector3(0, 0.5, 1), Vector3(12, 0.12, 7), Color("#3caa63"))
			for x in [-5.8, 5.8]:
				_add_city_box(c + Vector3(x, 1.1, 1), Vector3(0.18, 2.0, 2.5), Color("#ffffff"))
				_add_city_box(c + Vector3(x, 2.0, 1), Vector3(1.2, 0.18, 2.5), Color("#ffffff"))
			_add_city_sphere(c + Vector3(0, 0.9, 1), 0.42, Color("#ffffff"))
		5: # Boxing ring with safe padded posts
			_add_city_box(c + Vector3(0, 0.7, 1), Vector3(8, 0.5, 6), Color("#4aa8d1"))
			for x in [-3.8, 3.8]:
				for z in [-1.8, 3.8]:
					_add_city_box(c + Vector3(x, 1.8, z), Vector3(0.35, 2.2, 0.35), Color("#f0c95d"))
			for y in [1.3, 1.9, 2.5]:
				_add_city_box(c + Vector3(0, y, -1.8), Vector3(7.6, 0.12, 0.12), Color("#ef6f79"))
				_add_city_box(c + Vector3(0, y, 3.8), Vector3(7.6, 0.12, 0.12), Color("#ef6f79"))
		6: # Children's library and science center
			for j in range(5):
				_add_city_box(c + Vector3(-5 + j * 2.5, 1.8, -2), Vector3(1.8, 3.6, 0.55), [Color("#e76d65"), Color("#e9c34e"), Color("#4da9c9"), Color("#68b875"), Color("#a37ac4")][j])
			_add_city_sphere(c + Vector3(0, 1.3, 4), 1.25, Color("#4da9d2"))
			_add_city_cylinder(c + Vector3(0, 0.45, 4), 1.6, 0.25, Color("#e9c15b"))
		7: # Traditional market stalls and lanterns
			for j in range(3):
				_add_city_box(c + Vector3(-5 + j * 5.0, 1.0, 2), Vector3(3.2, 1.8, 2.6), [Color("#d77b53"), Color("#4c9e83"), Color("#d5a74f")][j])
				_add_city_box(c + Vector3(-5 + j * 5.0, 2.1, 2), Vector3(3.7, 0.22, 3.0), [Color("#e9b84c"), Color("#dc7664"), Color("#66a8c4")][j])
				_add_city_sphere(c + Vector3(-5 + j * 5.0, 3.0, 0.5), 0.35, Color("#ffe49b"))
		8: # Bakery ovens and bread baskets
			_add_city_box(c + Vector3(0, 1.4, -1), Vector3(5.8, 2.6, 2.4), Color("#c98255"))
			_add_city_box(c + Vector3(0, 1.4, 0.3), Vector3(2.4, 1.6, 0.15), Color("#5c3830"))
			for j in range(5):
				_add_city_sphere(c + Vector3(-4 + j * 2.0, 0.72, 4), 0.42, Color("#e7b76a"))
		9: # Night garden and observatory dome
			var dome := SphereMesh.new()
			dome.radius = 2.5
			dome.height = 3.0
			var observatory := _add_city_mesh(dome, c + Vector3(0, 1.4, 1), Color("#4b628f"))
			observatory.scale = Vector3(1.3, 0.9, 1.3)
			for j in range(12):
				var a := TAU * float(j) / 12.0
				_add_city_sphere(c + Vector3(cos(a) * 7.0, 3.2 + float(j % 3) * 0.5, sin(a) * 6.0), 0.18, Color("#fff0a8"))
			for x in [-5, 5]:
				_add_city_box(c + Vector3(x, 1.4, 5), Vector3(0.22, 2.8, 0.22), Color("#e4b85c"))
				_add_city_sphere(c + Vector3(x, 2.9, 5), 0.42, Color("#ffd77c"))

func _add_city_mesh(mesh: PrimitiveMesh, pos: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.78
	node.material_override = material
	add_child(node)
	return node

func _add_city_box(pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return _add_city_mesh(mesh, pos, color)

func _add_city_cylinder(pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	return _add_city_mesh(mesh, pos, color)

func _add_city_sphere(pos: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return _add_city_mesh(mesh, pos, color)

func _add_white_child(pos: Vector3, phase: float) -> void:
	var kid := Node3D.new()
	kid.position = pos
	add_child(kid)
	var shadow := MeshInstance3D.new()
	var shadow_mesh := SphereMesh.new()
	shadow_mesh.radius = 0.58
	shadow_mesh.height = 0.10
	shadow.mesh = shadow_mesh
	shadow.position = Vector3(0, 0.035, 0)
	shadow.scale = Vector3(1.0, 0.18, 0.68)
	var shadow_material := StandardMaterial3D.new()
	shadow_material.albedo_color = Color(0.08, 0.12, 0.10, 0.22)
	shadow_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow.material_override = shadow_material
	kid.add_child(shadow)

	var body := Node3D.new()
	body.name = "AnimatedBody"
	kid.add_child(body)

	var robe_material := StandardMaterial3D.new()
	robe_material.albedo_color = Color("#fffdf7")
	robe_material.roughness = 0.68
	var robe := CylinderMesh.new()
	robe.top_radius = 0.27
	robe.bottom_radius = 0.46
	robe.height = 1.12
	robe.radial_segments = 40
	robe.rings = 8
	_add_rig_part(body, robe, Vector3(0, 0.69, 0), robe_material)

	var upper_body := CapsuleMesh.new()
	upper_body.radius = 0.285
	upper_body.height = 0.72
	_add_rig_part(body, upper_body, Vector3(0, 1.18, 0), robe_material)
	var fold_material := StandardMaterial3D.new()
	fold_material.albedo_color = Color("#eae8df")
	fold_material.roughness = 0.82
	for fold_index in range(8):
		var fold_angle := TAU * float(fold_index) / 8.0
		var fold_mesh := CapsuleMesh.new()
		fold_mesh.radius = 0.012
		fold_mesh.height = 0.72
		var fold := _add_rig_part(body, fold_mesh, Vector3(cos(fold_angle) * 0.34, 0.68, sin(fold_angle) * 0.34), fold_material)
		fold.rotation.y = fold_angle

	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("#d9a27d")
	skin.roughness = 0.74
	var neck := CylinderMesh.new()
	neck.top_radius = 0.10
	neck.bottom_radius = 0.12
	neck.height = 0.20
	_add_rig_part(body, neck, Vector3(0, 1.47, 0), skin)

	var head := SphereMesh.new()
	head.radius = 0.275
	head.height = 0.58
	head.radial_segments = 32
	head.rings = 20
	_add_rig_part(body, head, Vector3(0, 1.72, 0), skin)
	for side in [-1.0, 1.0]:
		var ear := SphereMesh.new()
		ear.radius = 0.075
		ear.height = 0.13
		_add_rig_part(body, ear, Vector3(side * 0.255, 1.72, -0.005), skin)

	var eye_white := StandardMaterial3D.new()
	eye_white.albedo_color = Color("#fffdf9")
	var pupil_mat := StandardMaterial3D.new()
	pupil_mat.albedo_color = Color("#38271f")
	for side in [-1.0, 1.0]:
		var eye := SphereMesh.new()
		eye.radius = 0.060
		eye.height = 0.078
		_add_rig_part(body, eye, Vector3(side * 0.095, 1.76, -0.233), eye_white)
		var pupil := SphereMesh.new()
		pupil.radius = 0.027
		pupil.height = 0.042
		_add_rig_part(body, pupil, Vector3(side * 0.095, 1.755, -0.285), pupil_mat)
		var brow := CapsuleMesh.new()
		brow.radius = 0.014
		brow.height = 0.075
		var brow_node := _add_rig_part(body, brow, Vector3(side * 0.095, 1.845, -0.245), pupil_mat)
		brow_node.rotation.z = side * 0.12

	var nose := SphereMesh.new()
	nose.radius = 0.038
	nose.height = 0.07
	_add_rig_part(body, nose, Vector3(0, 1.67, -0.292), skin)
	var mouth := SphereMesh.new()
	mouth.radius = 0.055
	mouth.height = 0.018
	var mouth_mat := StandardMaterial3D.new()
	mouth_mat.albedo_color = Color("#8f4f45")
	var smile := _add_rig_part(body, mouth, Vector3(0, 1.59, -0.267), mouth_mat)
	smile.scale = Vector3(1.0, 0.28, 0.18)

	var cap_mesh := SphereMesh.new()
	cap_mesh.radius = 0.285
	cap_mesh.height = 0.22
	var cap := _add_rig_part(body, cap_mesh, Vector3(0, 1.97, 0.01), robe_material)
	cap.scale = Vector3(1.0, 0.48, 1.0)
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.27
	hair_mesh.height = 0.20
	var hair_mat := StandardMaterial3D.new()
	hair_mat.albedo_color = Color("#352b27")
	var hair := _add_rig_part(body, hair_mesh, Vector3(0, 1.89, 0.045), hair_mat)
	hair.scale = Vector3(0.98, 0.35, 0.90)

	for button_y in [1.36, 1.22, 1.08, 0.94]:
		var button_mesh := SphereMesh.new()
		button_mesh.radius = 0.022
		button_mesh.height = 0.044
		var button_mat := StandardMaterial3D.new()
		button_mat.albedo_color = Color("#d4c7a5")
		_add_rig_part(body, button_mesh, Vector3(0, button_y, -0.283), button_mat)

	var arms: Array[Node3D] = []
	var legs: Array[Node3D] = []
	for side in [-1.0, 1.0]:
		var arm_pivot := Node3D.new()
		arm_pivot.position = Vector3(side * 0.28, 1.34, 0)
		body.add_child(arm_pivot)
		var sleeve := CapsuleMesh.new()
		sleeve.radius = 0.105
		sleeve.height = 0.58
		_add_rig_part(arm_pivot, sleeve, Vector3(0, -0.25, 0), robe_material)
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.09
		hand_mesh.height = 0.17
		_add_rig_part(arm_pivot, hand_mesh, Vector3(0, -0.62, -0.01), skin)
		arms.append(arm_pivot)

		var leg_pivot := Node3D.new()
		leg_pivot.position = Vector3(side * 0.16, 0.28, 0.02)
		body.add_child(leg_pivot)
		var trouser_leg := CapsuleMesh.new()
		trouser_leg.radius = 0.105
		trouser_leg.height = 0.46
		_add_rig_part(leg_pivot, trouser_leg, Vector3(0, -0.16, 0), robe_material)
		var sandal := CapsuleMesh.new()
		sandal.radius = 0.09
		sandal.height = 0.26
		var sandal_mat := StandardMaterial3D.new()
		sandal_mat.albedo_color = Color("#79573e")
		var sandal_node := _add_rig_part(leg_pivot, sandal, Vector3(0, -0.39, -0.075), sandal_mat)
		sandal_node.scale = Vector3(1.1, 0.55, 1.25)
		legs.append(leg_pivot)

	child_walkers.append(kid)
	child_origins.append(pos)
	child_phases.append(phase)
	child_rigs.append({"body": body, "arms": arms, "legs": legs})

func _add_rig_part(parent: Node3D, mesh: PrimitiveMesh, pos: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = pos
	node.material_override = material
	parent.add_child(node)
	return node

func _update_city_children(delta: float) -> void:
	child_walk_clock += delta
	for i in range(child_walkers.size()):
		var phase := child_phases[i] + child_walk_clock * 0.48
		var gait_phase := child_phases[i] + child_walk_clock * 3.25
		var origin := child_origins[i]
		# The orbit remains a compact, pedestrian-only loop; gait is animated independently for a natural pace.
		child_walkers[i].position = origin + Vector3(sin(phase) * 1.75, 0.0, cos(phase) * 1.10)
		child_walkers[i].rotation.y = atan2(cos(phase), -sin(phase))
		var rig: Dictionary = child_rigs[i]
		var swing := sin(gait_phase)
		var body: Node3D = rig["body"]
		body.position.y = 0.025 + absf(sin(gait_phase * 2.0)) * 0.035
		body.rotation.z = sin(gait_phase) * 0.018
		var arms: Array = rig["arms"]
		var legs: Array = rig["legs"]
		arms[0].rotation.x = swing * 0.48
		arms[1].rotation.x = -swing * 0.48
		legs[0].rotation.x = -swing * 0.34
		legs[1].rotation.x = swing * 0.34

func _kart_piece(parent: Node3D, mesh: PrimitiveMesh, pos: Vector3, size_scale: Vector3, material: Material) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	piece.mesh = mesh
	piece.position = pos
	piece.scale = size_scale
	piece.material_override = material
	parent.add_child(piece)
	return piece

func _make_kart_model(parent: Node3D, paint_color: Color, driver_color: Color, helmet_color: Color) -> Array[MeshInstance3D]:
	var wheels: Array[MeshInstance3D] = []
	var paint := StandardMaterial3D.new()
	paint.albedo_color = paint_color
	paint.roughness = 0.34
	paint.metallic = 0.12
	paint.clearcoat_enabled = true
	paint.clearcoat = 0.48
	var trim := StandardMaterial3D.new()
	trim.albedo_color = Color("#202b38")
	trim.roughness = 0.48
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("#9ce9f4")
	glass.roughness = 0.18
	glass.metallic = 0.2
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color("#171d27")
	rubber.roughness = 0.92
	var chrome := StandardMaterial3D.new()
	chrome.albedo_color = Color("#e7f2f4")
	chrome.metallic = 0.72
	chrome.roughness = 0.22
	var lamp := StandardMaterial3D.new()
	lamp.albedo_color = Color("#fff5bd")
	lamp.emission_enabled = true
	lamp.emission = Color("#ffe7a0")
	lamp.emission_energy_multiplier = 0.65
	var jersey := StandardMaterial3D.new()
	jersey.albedo_color = driver_color
	jersey.roughness = 0.78
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color("#e9b58e")
	skin.roughness = 0.8
	var helmet := StandardMaterial3D.new()
	helmet.albedo_color = helmet_color
	helmet.roughness = 0.28
	helmet.metallic = 0.08
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color("#2b2730")

	# Rounded lower chassis, plump nose, wheel arches and a raised rear wing.
	var chassis := BoxMesh.new()
	chassis.size = Vector3(1.62, 0.34, 3.12)
	_kart_piece(parent, chassis, Vector3(0, 0.48, 0.08), Vector3.ONE, trim)
	var shell := SphereMesh.new()
	shell.radius = 1.0
	shell.height = 1.24
	shell.radial_segments = 32
	shell.rings = 20
	_kart_piece(parent, shell, Vector3(0, 0.69, 0.08), Vector3(1.02, 0.43, 1.72), paint)
	var nose := SphereMesh.new()
	nose.radius = 1.0
	nose.height = 1.1
	_kart_piece(parent, nose, Vector3(0, 0.72, -1.16), Vector3(0.86, 0.32, 0.70), paint)
	for x in [-0.92, 0.92]:
		for z in [-1.05, 1.08]:
			var fender := SphereMesh.new()
			fender.radius = 0.55
			fender.height = 0.65
			_kart_piece(parent, fender, Vector3(x, 0.60, z), Vector3(0.46, 0.62, 1.0), paint)

	var stripe_mat := StandardMaterial3D.new()
	stripe_mat.albedo_color = Color("#fff3d4")
	for x in [-0.22, 0.22]:
		var stripe := BoxMesh.new()
		stripe.size = Vector3(0.11, 0.025, 0.72)
		_kart_piece(parent, stripe, Vector3(x, 0.985, -1.0), Vector3.ONE, stripe_mat)
	var front_bumper := BoxMesh.new()
	front_bumper.size = Vector3(1.78, 0.18, 0.22)
	_kart_piece(parent, front_bumper, Vector3(0, 0.48, -1.79), Vector3.ONE, chrome)
	var rear_bumper := BoxMesh.new()
	rear_bumper.size = Vector3(1.78, 0.16, 0.22)
	_kart_piece(parent, rear_bumper, Vector3(0, 0.48, 1.72), Vector3.ONE, chrome)
	for x in [-0.66, 0.66]:
		var headlight := SphereMesh.new()
		headlight.radius = 0.16
		headlight.height = 0.20
		_kart_piece(parent, headlight, Vector3(x, 0.76, -1.57), Vector3(1.0, 0.72, 0.45), lamp)
		var tail := SphereMesh.new()
		tail.radius = 0.12
		tail.height = 0.16
		var red_lamp := StandardMaterial3D.new()
		red_lamp.albedo_color = Color("#ff4658")
		red_lamp.emission_enabled = true
		red_lamp.emission = Color("#ff293f")
		red_lamp.emission_energy_multiplier = 0.8
		_kart_piece(parent, tail, Vector3(x, 0.72, 1.63), Vector3(1.0, 0.75, 0.4), red_lamp)

	for x in [-1.0, 1.0]:
		for z in [-1.1, 1.12]:
			var tire_mesh := CylinderMesh.new()
			tire_mesh.top_radius = 0.43
			tire_mesh.bottom_radius = 0.43
			tire_mesh.height = 0.30
			var tire := _kart_piece(parent, tire_mesh, Vector3(x, 0.43, z), Vector3.ONE, rubber)
			tire.rotation.z = PI / 2.0
			wheels.append(tire)
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.22
			hub_mesh.bottom_radius = 0.22
			hub_mesh.height = 0.315
			var hub := _kart_piece(parent, hub_mesh, Vector3(x * 1.015, 0.43, z), Vector3.ONE, chrome)
			hub.rotation.z = PI / 2.0
			var hub_cap := SphereMesh.new()
			hub_cap.radius = 0.12
			hub_cap.height = 0.12
			_kart_piece(parent, hub_cap, Vector3(x * 1.03, 0.43, z), Vector3(0.55, 1.0, 1.0), trim)

	# Small cartoon racer seated visibly above the cockpit rim.
	var torso := CapsuleMesh.new()
	torso.radius = 0.30
	torso.height = 0.78
	_kart_piece(parent, torso, Vector3(0, 1.12, 0.24), Vector3(0.88, 0.9, 0.78), jersey)
	var neck := SphereMesh.new()
	neck.radius = 0.13
	neck.height = 0.18
	_kart_piece(parent, neck, Vector3(0, 1.47, 0.18), Vector3.ONE, skin)
	var head := SphereMesh.new()
	head.radius = 0.34
	head.height = 0.65
	head.radial_segments = 32
	head.rings = 20
	_kart_piece(parent, head, Vector3(0, 1.76, 0.16), Vector3(1.0, 1.03, 0.92), skin)
	var helmet_shell := SphereMesh.new()
	helmet_shell.radius = 0.37
	helmet_shell.height = 0.34
	_kart_piece(parent, helmet_shell, Vector3(0, 2.02, 0.18), Vector3(1.08, 0.72, 1.0), helmet)
	var eye_white := StandardMaterial3D.new()
	eye_white.albedo_color = Color("#fffefa")
	for x in [-0.115, 0.115]:
		var eye := SphereMesh.new()
		eye.radius = 0.064
		eye.height = 0.078
		_kart_piece(parent, eye, Vector3(x, 1.80, -0.145), Vector3.ONE, eye_white)
		var pupil := SphereMesh.new()
		pupil.radius = 0.028
		pupil.height = 0.045
		_kart_piece(parent, pupil, Vector3(x, 1.795, -0.195), Vector3.ONE, dark)
	var smile_mesh := SphereMesh.new()
	smile_mesh.radius = 0.055
	smile_mesh.height = 0.025
	_kart_piece(parent, smile_mesh, Vector3(0, 1.66, -0.17), Vector3(1.2, 0.35, 0.25), dark)

	for side in [-1.0, 1.0]:
		var arm := CapsuleMesh.new()
		arm.radius = 0.105
		arm.height = 0.62
		var arm_node := _kart_piece(parent, arm, Vector3(side * 0.34, 1.26, -0.20), Vector3.ONE, jersey)
		arm_node.rotation.x = 1.12
		arm_node.rotation.z = side * -0.28
		var hand := SphereMesh.new()
		hand.radius = 0.095
		hand.height = 0.17
		_kart_piece(parent, hand, Vector3(side * 0.31, 1.22, -0.52), Vector3.ONE, skin)
	var windshield_mesh := BoxMesh.new()
	windshield_mesh.size = Vector3(1.42, 0.42, 0.10)
	var windshield := _kart_piece(parent, windshield_mesh, Vector3(0, 1.36, -0.58), Vector3.ONE, glass)
	windshield.rotation.x = -0.12
	var steering := TorusMesh.new()
	steering.inner_radius = 0.16
	steering.outer_radius = 0.205
	var steering_node := _kart_piece(parent, steering, Vector3(0, 1.28, -0.60), Vector3.ONE, trim)
	steering_node.rotation.x = PI / 2.0

	for x in [-0.48, 0.48]:
		var support := BoxMesh.new()
		support.size = Vector3(0.10, 0.46, 0.12)
		_kart_piece(parent, support, Vector3(x, 1.03, 1.34), Vector3.ONE, chrome)
	var wing := BoxMesh.new()
	wing.size = Vector3(1.62, 0.16, 0.42)
	_kart_piece(parent, wing, Vector3(0, 1.27, 1.36), Vector3.ONE, helmet)
	return wheels

func _build_race_showcase() -> void:
	var curb_colors := [Color("#f7f5eb"), Color("#ed6559")]
	for z in range(-112, 104, 8):
		var band := int(absi(z / 8)) % 2
		for side in [-1.0, 1.0]:
			_add_box("حافة حلبة ملونة", Vector3(side * 9.55, 0.20, float(z)), Vector3(0.62, 0.30, 7.2), curb_colors[band])
			_add_box("حاجز حماية كرتوني", Vector3(side * 10.15, 0.72, float(z)), Vector3(0.42, 1.25, 7.2), [Color("#23a8d8"), Color("#f2b848"), Color("#ef7868")][(band + int(absf(float(z) / 16.0))) % 3])
	for z in [-26.0, -54.0, -82.0]:
		for lane in [-1.0, 1.0]:
			var pad_mesh := BoxMesh.new()
			pad_mesh.size = Vector3(3.6, 0.045, 5.0)
			var pad := MeshInstance3D.new()
			pad.mesh = pad_mesh
			pad.position = Vector3(lane * 3.0, 0.13, z)
			var pad_mat := StandardMaterial3D.new()
			pad_mat.albedo_color = Color("#42e2ee")
			pad_mat.emission_enabled = true
			pad_mat.emission = Color("#27d9f2")
			pad_mat.emission_energy_multiplier = 1.35
			pad_mat.roughness = 0.3
			pad.material_override = pad_mat
			add_child(pad)
	for z in [-96.0, 72.0]:
		for side in [-1.0, 1.0]:
			_add_box("عمود بوابة السباق", Vector3(side * 8.9, 3.5, z), Vector3(0.72, 7.0, 0.85), Color("#22b9dc"))
			_add_city_sphere(Vector3(side * 8.9, 7.25, z), 0.62, Color("#fff0a6"))
		_add_box("عارضة بوابة السباق", Vector3(0, 7.1, z), Vector3(18.5, 0.72, 0.9), Color("#f1b84b"))
		var banner := Label3D.new()
		banner.text = "أَبْطَالُ الْقُرْآن"
		banner.font_size = 48
		banner.outline_size = 10
		banner.modulate = Color("#fff9df")
		banner.position = Vector3(0, 7.4, z - 0.52)
		add_child(banner)
	var loop_ring := TorusMesh.new()
	loop_ring.inner_radius = 5.5
	loop_ring.outer_radius = 5.9
	var ring := _add_city_mesh(loop_ring, Vector3(0, 4.2, -58), Color("#8ff4d1"))
	ring.rotation.x = PI / 2.0
	var ramp := _add_city_box(Vector3(0, 0.27, -108), Vector3(12.0, 0.42, 7.5), Color("#f2a94f"))
	ramp.rotation.x = -0.13
	var ramp_edge := _add_city_box(Vector3(0, 0.49, -108), Vector3(9.0, 0.08, 0.24), Color("#fff1bf"))
	ramp_edge.rotation.x = -0.13
	for side in [-1.0, 1.0]:
		for j in range(5):
			var z := -88.0 + float(j) * 38.0
			_add_city_cylinder(Vector3(side * 13.2, 1.5, z), 0.28, 3.0, Color("#f7d36d"))
			_add_city_sphere(Vector3(side * 13.2, 3.25, z), 0.72, [Color("#43c6cf"), Color("#f28a75"), Color("#a88be8")][j % 3])

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.name = "PlayerCar"
	add_child(car)
	var car_collision := CollisionShape3D.new()
	var car_shape := BoxShape3D.new()
	car_shape.size = Vector3(2.0, 1.35, 3.5)
	car_collision.shape = car_shape
	car_collision.position = Vector3(0, 0.72, 0)
	car.add_child(car_collision)
	car_wheels = _make_kart_model(car, Color("#16b8e7"), Color("#f1c59b"), Color("#ffe05c"))
	car.position = Vector3(0, 0.0, 0.0)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.name = "PlayerCar"
	add_child(car)
	var car_collision := CollisionShape3D.new()
	var car_shape := BoxShape3D.new()
	car_shape.size = Vector3(2.0, 1.35, 3.5)
	car_collision.shape = car_shape
	car_collision.position = Vector3(0, 0.72, 0)
	car.add_child(car_collision)
	car_wheels = _make_kart_model(car, Color("#16b8e7"), Color("#f1c59b"), Color("#ffe05c"))
	car.position = Vector3(0, 0.0, 0.0)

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

func _build_rival_cars() -> void:
	var paint_colors := [Color("#ff765d"), Color("#f6c84e"), Color("#9b79ee")]
	var driver_colors := [Color("#e3a77f"), Color("#9b6748"), Color("#f0c39e")]
	var helmets := [Color("#fff0c2"), Color("#f8f4e8"), Color("#75e1d0")]
	for i in range(3):
		var rival := Node3D.new()
		rival.name = "RivalKart_%d" % (i + 1)
		add_child(rival)
		var wheels := _make_kart_model(rival, paint_colors[i], driver_colors[i], helmets[i])
		rival.set_meta("wheels", wheels)
		rival.set_meta("lane", float(i - 1) * 4.0)
		rival.set_meta("phase", float(i) * 0.34)
		rival_cars.append(rival)

func _update_rival_cars(delta: float) -> void:
	if rival_cars.is_empty():
		return
	rival_clock += delta
	for i in range(rival_cars.size()):
		var rival := rival_cars[i]
		var phase := rival_clock * (0.30 + float(i) * 0.035) + float(rival.get_meta("phase"))
		var lane := float(rival.get_meta("lane"))
		var z := -12.0 - fposmod(phase * 34.0, 142.0)
		rival.position = Vector3(lane, 0.0, z)
		rival.rotation.y = sin(phase * 0.8) * 0.035
		var wheels: Array = rival.get_meta("wheels", [])
		for wheel in wheels:
			(wheel as MeshInstance3D).rotate_object_local(Vector3.UP, delta * (5.0 + float(i)))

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
	stage_panel.custom_minimum_size = Vector2(520, 560)
	stage_panel.position = Vector2(-260, -280)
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
	var info := _label("بطاقة المدينة: اقرأ السورة ثم ادخل إلى عالمها ثلاثي الأبعاد.", 17)
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	panel_col.add_child(info)
	surah_text_label = _label("", 19)
	surah_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	surah_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	surah_text_label.custom_minimum_size = Vector2(470, 170)
	panel_col.add_child(surah_text_label)
	closing_label = _label("صَدَقَ اللهُ العَلِيُّ العَظِيمُ", 20)
	closing_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_col.add_child(closing_label)
	start_button = Button.new()
	start_button.text = "دخول المدينة"
	start_button.pressed.connect(_start_stage)
	var green_style := StyleBoxFlat.new()
	green_style.bg_color = Color("#16a34a")
	green_style.border_color = Color("#b8ffc7")
	green_style.set_border_width_all(2)
	green_style.set_corner_radius_all(16)
	green_style.shadow_color = Color(0.18, 1.0, 0.38, 0.55)
	green_style.shadow_size = 10
	start_button.add_theme_stylebox_override("normal", green_style)
	start_button.add_theme_stylebox_override("hover", green_style)
	start_button.add_theme_stylebox_override("pressed", green_style)
	start_button.add_theme_color_override("font_color", Color("#ffffff"))
	start_button.add_theme_font_size_override("font_size", 22)
	panel_col.add_child(start_button)
	retry_button = Button.new()
	retry_button.text = "إعادة المحاولة"
	retry_button.visible = false
	retry_button.pressed.connect(_start_stage)
	panel_col.add_child(retry_button)
	next_button = Button.new()
	next_button.text = "دخول المدينة التالية"
	next_button.visible = false
	next_button.pressed.connect(_go_next_stage)
	var next_green := StyleBoxFlat.new()
	next_green.bg_color = Color("#15803d")
	next_green.border_color = Color("#c4ffd0")
	next_green.set_border_width_all(2)
	next_green.set_corner_radius_all(16)
	next_green.shadow_color = Color(0.18, 1.0, 0.38, 0.55)
	next_green.shadow_size = 9
	next_button.add_theme_stylebox_override("normal", next_green)
	next_button.add_theme_stylebox_override("hover", next_green)
	next_button.add_theme_stylebox_override("pressed", next_green)
	next_button.add_theme_color_override("font_color", Color("#ffffff"))
	next_button.add_theme_font_size_override("font_size", 18)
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
	start_button.text = "دخول المدينة"
	retry_button.visible = false
	next_button.visible = false
	close_button.visible = false
	stage_panel.visible = true
	message_label.text = "المدينة %d من 10\n%s\nسورة %s" % [current_stage + 1, CITY_NAMES[current_stage], SURAH_NAMES[current_stage]]
	surah_text_label.text = SURAH_TEXT[current_stage] + "\n\nصَدَقَ اللهُ العَلِيُّ العَظِيمُ"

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
		stage_label.text = "%s  | %s  | %d/10" % [SURAH_NAMES[current_stage], CITY_NAMES[current_stage], current_stage + 1]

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
		next_button.text = "✓ صَدَقَ اللهُ العَلِيُّ العَظِيمُ — دخول المدينة التالية"
		next_button.add_theme_color_override("font_color", Color("#d9ffe0"))
		next_button.visible = true
	else:
		course_finished = true
		message_label.text = "مبارك يا %s!\nأكملت السور العشر" % player_name
		start_button.text = "✓ صَدَقَ اللهُ العَلِيُّ العَظِيمُ — أعد المغامرة"
		start_button.visible = true
