extends Node3D

const STAGES := [
	{"name":"سورة الكوثر", "place":"المدينة الخضراء"},
	{"name":"سورة العصر", "place":"مدينة الألعاب"},
	{"name":"سورة الإخلاص", "place":"الحديقة"},
	{"name":"سورة الفلق", "place":"شارع المطاعم"},
	{"name":"سورة الناس", "place":"المنتزه"},
	{"name":"سورة النصر", "place":"المدينة القديمة"},
	{"name":"سورة المسد", "place":"الجسر"},
	{"name":"سورة قريش", "place":"السوق"},
	{"name":"سورة الفيل", "place":"الساحة"},
	{"name":"سورة الماعون", "place":"مدينة الأبطال"}
]

var car: CharacterBody3D
var stage_index := 0
var race_time := 180.0
var race_running := false
var speed := 0.0
var timer_label: Label
var speed_label: Label
var stage_label: Label
var message_label: Label
var ui_root: Control
var stage_card: PanelContainer

func _ready() -> void:
	_setup_input()
	_build_world()
	_build_car()
	_build_camera()
	_build_ui()
	_show_stage_card()

func _setup_input() -> void:
	_add_key("accelerate", KEY_W)
	_add_key("accelerate", KEY_UP)
	_add_key("brake", KEY_S)
	_add_key("brake", KEY_DOWN)
	_add_key("left", KEY_A)
	_add_key("left", KEY_LEFT)
	_add_key("right", KEY_D)
	_add_key("right", KEY_RIGHT)

func _add_key(action: String, keycode: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action, event)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = pos
	item.material_override = _material(color)
	parent.add_child(item)
	return item

func _build_world() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.88, 0.98)
	env.ambient_light_energy = 0.8
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.2
	add_child(sun)

	_box(self, Vector3(180, 0.2, 180), Vector3(0, -0.2, 0), Color(0.28, 0.57, 0.29))
	_box(self, Vector3(14, 0.12, 170), Vector3(0, -0.04, 0), Color(0.16, 0.17, 0.19))
	_box(self, Vector3(0.18, 0.03, 170), Vector3(-4.2, 0.04, 0), Color(0.96, 0.88, 0.48))
	_box(self, Vector3(0.18, 0.03, 170), Vector3(4.2, 0.04, 0), Color(0.96, 0.88, 0.48))
	for z in range(-75, 80, 10):
		_box(self, Vector3(0.18, 0.035, 4.5), Vector3(0, 0.05, z), Color.WHITE)

	var building_colors := [Color(0.91,0.62,0.37), Color(0.83,0.82,0.68), Color(0.48,0.68,0.78), Color(0.82,0.48,0.42)]
	for i in range(14):
		var z := -72.0 + float(i) * 11.0
		var side := -1.0 if i % 2 == 0 else 1.0
		var h := 5.0 + float(i % 3) * 1.8
		_box(self, Vector3(8, h, 8), Vector3(side * 14.0, h * 0.5, z), building_colors[i % building_colors.size()])
		_box(self, Vector3(1.2, 1.5, 0.15), Vector3(side * 14.0, 2.2, z - 4.08), Color(0.28,0.62,0.82))

	# A small park and amusement-park landmark beside the main road.
	_box(self, Vector3(24, 0.15, 26), Vector3(27, 0.0, -18), Color(0.25,0.62,0.31))
	_box(self, Vector3(2.5, 9, 2.5), Vector3(26, 4.5, -18), Color(0.78,0.72,0.56))
	var wheel := _box(self, Vector3(0.35, 0.35, 14), Vector3(26, 8.8, -18), Color(0.94,0.72,0.22))
	wheel.rotation.z = 1.1
	_box(self, Vector3(13, 4.5, 9), Vector3(-27, 2.25, 12), Color(0.87,0.49,0.27))
	_box(self, Vector3(14, 0.45, 1), Vector3(-27, 4.8, 7.5), Color(0.98,0.82,0.32))
	_box(self, Vector3(5, 0.5, 5), Vector3(22, 0.25, 18), Color(0.2,0.48,0.78))
	_box(self, Vector3(5, 0.5, 5), Vector3(30, 0.25, 18), Color(0.85,0.35,0.43))
	_box(self, Vector3(18, 0.2, 16), Vector3(-28, 0.0, -30), Color(0.22,0.55,0.28))
	_box(self, Vector3(12, 0.2, 10), Vector3(28, 0.0, 42), Color(0.24,0.56,0.29))

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.position = Vector3(0, -0.2, 18)
	add_child(car)
	_box(car, Vector3(2.05, 0.62, 4.1), Vector3(0, 0.55, 0), Color(0.88, 0.9, 0.94))
	_box(car, Vector3(1.55, 0.72, 1.85), Vector3(0, 1.15, -0.25), Color(0.13, 0.22, 0.3))
	_box(car, Vector3(1.7, 0.12, 1.5), Vector3(0, 1.58, -0.25), Color(0.82, 0.12, 0.12))
	# Temporary Iraqi flag stripes; a proper flag decal and Toyota model are planned assets.
	_box(car, Vector3(0.95, 0.035, 0.62), Vector3(0, 1.67, -0.25), Color(0.82, 0.08, 0.08))
	_box(car, Vector3(0.95, 0.035, 0.62), Vector3(0, 1.70, -0.25), Color.WHITE)
	_box(car, Vector3(0.95, 0.035, 0.62), Vector3(0, 1.73, -0.25), Color(0.05, 0.48, 0.2))
	for x in [-1.05, 1.05]:
		for z in [-1.35, 1.35]:
			var wheel_mesh := MeshInstance3D.new()
			var cylinder := CylinderMesh.new()
			cylinder.top_radius = 0.42
			cylinder.bottom_radius = 0.42
			cylinder.height = 0.28
			wheel_mesh.mesh = cylinder
			wheel_mesh.rotation_degrees.z = 90
			wheel_mesh.position = Vector3(x, 0.35, z)
			wheel_mesh.material_override = _material(Color(0.06,0.06,0.07))
			car.add_child(wheel_mesh)
	var logo := Label3D.new()
	logo.text = "أبطال القرآن"
	logo.font_size = 48
	logo.position = Vector3(0, 2.1, 0.3)
	logo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	car.add_child(logo)

func _build_camera() -> void:
	var camera := Camera3D.new()
	camera.position = Vector3(0, 5.2, 9.5)
	camera.rotation_degrees = Vector3(-17, 0, 0)
	camera.current = true
	car.add_child(camera)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "GameUI"
	add_child(layer)
	ui_root = Control.new()
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.layout_direction = Control.LAYOUT_DIRECTION_RTL
	layer.add_child(ui_root)

	var top := HBoxContainer.new()
	top.position = Vector2(20, 18)
	top.size = Vector2(1240, 58)
	ui_root.add_child(top)
	stage_label = Label.new()
	stage_label.add_theme_font_size_override("font_size", 25)
	stage_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(stage_label)
	timer_label = Label.new()
	timer_label.add_theme_font_size_override("font_size", 25)
	top.add_child(timer_label)
	speed_label = Label.new()
	speed_label.add_theme_font_size_override("font_size", 20)
	top.add_child(speed_label)

	var controls := HBoxContainer.new()
	controls.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	controls.position = Vector2(18, -88)
	controls.size = Vector2(520, 70)
	ui_root.add_child(controls)
	_add_touch_button(controls, "◀", "left")
	_add_touch_button(controls, "▲ تسارع", "accelerate")
	_add_touch_button(controls, "▼ فرامل", "brake")
	_add_touch_button(controls, "▶", "right")

	message_label = Label.new()
	message_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	message_label.position = Vector2(-280, -135)
	message_label.size = Vector2(560, 45)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_font_size_override("font_size", 22)
	ui_root.add_child(message_label)

func _add_touch_button(parent: HBoxContainer, caption: String, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(112, 58)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)

func _show_stage_card() -> void:
	if is_instance_valid(stage_card):
		stage_card.queue_free()
	stage_card = PanelContainer.new()
	stage_card.set_anchors_preset(Control.PRESET_CENTER)
	stage_card.position = Vector2(-260, -190)
	stage_card.size = Vector2(520, 380)
	ui_root.add_child(stage_card)

	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 13)
	stage_card.add_child(layout)

	var title := Label.new()
	title.text = "أبطال القرآن"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	layout.add_child(title)

	var surah := Label.new()
	surah.text = "المرحلة %d من 10\n%s" % [stage_index + 1, STAGES[stage_index]["name"]]
	surah.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	surah.add_theme_font_size_override("font_size", 27)
	layout.add_child(surah)

	var place := Label.new()
	place.text = "المغامرة: %s" % STAGES[stage_index]["place"]
	place.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	place.add_theme_font_size_override("font_size", 19)
	layout.add_child(place)

	var instruction := Label.new()
	instruction.text = "اقرأ السورة، ثم قل: صدق الله العلي العظيم"
	instruction.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instruction.add_theme_font_size_override("font_size", 18)
	layout.add_child(instruction)

	var temporary_note := Label.new()
	temporary_note.text = "النموذج الأولي: تأكيد القراءة يدوي مؤقتاً"
	temporary_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	temporary_note.add_theme_font_size_override("font_size", 14)
	layout.add_child(temporary_note)

	var confirm_button := Button.new()
	confirm_button.text = "تمت القراءة – تفعيل الزر الأخضر"
	confirm_button.custom_minimum_size = Vector2(0, 52)
	layout.add_child(confirm_button)

	var race_button := Button.new()
	race_button.text = "ابدأ السباق"
	race_button.disabled = true
	race_button.custom_minimum_size = Vector2(0, 52)
	layout.add_child(race_button)

	confirm_button.pressed.connect(func():
		race_button.disabled = false
		race_button.text = "✓ ابدأ السباق"
		confirm_button.text = "✓ تمت القراءة"
		confirm_button.disabled = true
		message_label.text = "أحسنت! تم تفعيل زر السباق"
	)
	race_button.pressed.connect(func(): _start_race())

func _start_race() -> void:
	if is_instance_valid(stage_card):
		stage_card.queue_free()
	race_time = 180.0
	race_running = true
	message_label.text = "انطلق يا بطل القرآن!"

func _finish_race() -> void:
	race_running = false
	speed = 0.0
	if stage_index == STAGES.size() - 1:
		_show_completion_card()
	else:
		_show_result_card()

func _show_result_card() -> void:
	var card := PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.position = Vector2(-240, -130)
	card.size = Vector2(480, 260)
	ui_root.add_child(card)
	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 18)
	card.add_child(layout)
	var title := Label.new()
	title.text = "أحسنت يا بطل القرآن!"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 29)
	layout.add_child(title)
	var next_button := Button.new()
	next_button.text = "انتقل إلى السورة التالية"
	next_button.custom_minimum_size = Vector2(0, 58)
	layout.add_child(next_button)
	next_button.pressed.connect(func():
		card.queue_free()
		stage_index += 1
		_show_stage_card()
	)

func _show_completion_card() -> void:
	var card := PanelContainer.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.position = Vector2(-240, -130)
	card.size = Vector2(480, 260)
	ui_root.add_child(card)
	var layout := VBoxContainer.new()
	layout.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_theme_constant_override("separation", 18)
	card.add_child(layout)
	var title := Label.new()
	title.text = "ما شاء الله! أكملت أبطال القرآن"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 28)
	layout.add_child(title)
	var restart := Button.new()
	restart.text = "ابدأ رحلة جديدة"
	restart.custom_minimum_size = Vector2(0, 58)
	layout.add_child(restart)
	restart.pressed.connect(func():
		card.queue_free()
		stage_index = 0
		_show_stage_card()
	)

func _process(delta: float) -> void:
	var steer := Input.get_action_strength("right") - Input.get_action_strength("left")
	var throttle := Input.get_action_strength("accelerate") - Input.get_action_strength("brake")
	if race_running:
		speed = move_toward(speed, 19.0 if throttle > 0.0 else (0.0 if throttle < 0.0 else 8.0), delta * 9.0)
		car.rotation.y -= steer * delta * (0.8 + speed * 0.025)
		var forward := -car.global_transform.basis.z
		car.velocity = forward * speed
		car.move_and_slide()
		car.position.x = clampf(car.position.x, -65.0, 65.0)
		car.position.z = clampf(car.position.z, -80.0, 80.0)
		race_time -= delta
		if race_time <= 0.0:
			race_time = 0.0
			_finish_race()
	timer_label.text = "%02d:%02d" % [int(race_time) / 60, int(race_time) % 60]
	speed_label.text = "السرعة: %d" % int(speed * 4.0)
	stage_label.text = "أبطال القرآن | المرحلة %d / 10" % (stage_index + 1)
