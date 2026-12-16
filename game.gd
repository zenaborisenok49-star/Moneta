extends Node3D

var score := 0
var total_coins := 0

@onready var score_label: Label = $UI/ScoreLabel
@onready var sun: DirectionalLight3D = $Sun
var fps_label: Label

func _ready() -> void:
	Engine.max_fps = 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	
	sun.rotation_degrees = Vector3(-40, 35, 0)
	sun.light_color = Color(1.0, 0.88, 0.7)
	sun.light_energy = 1.5
	
	fps_label = Label.new()
	fps_label.position = Vector2(20, 60)
	fps_label.add_theme_font_size_override("font_size", 20)
	$UI.add_child(fps_label)
	
	$UI/Hint.text = "WASD — ход | SHIFT — бег | SPACE — прыжок | F11 — экран | 1,2,3 — качество"
	
	_build_world()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F11:
			var mode = DisplayServer.window_get_mode()
			if mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif event.keycode == KEY_1:
			get_viewport().scaling_3d_scale = 0.25
		elif event.keycode == KEY_2:
			get_viewport().scaling_3d_scale = 0.50
		elif event.keycode == KEY_3:
			get_viewport().scaling_3d_scale = 1.00

func _process(_delta: float) -> void:
	var scale_pct = int(get_viewport().scaling_3d_scale * 100)
	fps_label.text = "FPS: %d | Разрешение: %d%%" % [Engine.get_frames_per_second(), scale_pct]

func _build_world() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	
	var box_mat := StandardMaterial3D.new()
	box_mat.albedo_color = Color(0.75, 0.28, 0.28)
	box_mat.roughness = 0.8
	
	var coin_mat := StandardMaterial3D.new()
	coin_mat.albedo_color = Color(1.0, 0.85, 0.2)
	coin_mat.roughness = 0.3
	
	for i in range(14):
		var body := StaticBody3D.new()
		var mesh := MeshInstance3D.new()
		var box_mesh := BoxMesh.new()
		var size := Vector3(rng.randf_range(1.0, 3.0), rng.randf_range(1.0, 4.5), rng.randf_range(1.0, 3.0))
		box_mesh.size = size
		mesh.mesh = box_mesh
		mesh.material_override = box_mat
		body.add_child(mesh)
		
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		body.add_child(col)
		
		body.position = Vector3(rng.randf_range(-22, 22), size.y / 2.0, rng.randf_range(-22, 22))
		add_child(body)
	
	var coin_script := load("res://coin.gd")
	var shared_sphere := SphereMesh.new()
	shared_sphere.radius = 0.35
	shared_sphere.height = 0.7
	shared_sphere.radial_segments = 12
	shared_sphere.rings = 6
	
	for i in range(12):
		var coin := Area3D.new()
		coin.set_script(coin_script)
		
		var mesh := MeshInstance3D.new()
		mesh.mesh = shared_sphere
		mesh.material_override = coin_mat
		coin.add_child(mesh)
		
		var col := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = 0.6
		col.shape = shape
		coin.add_child(col)
		
		coin.position = Vector3(rng.randf_range(-18, 18), 1.6, rng.randf_range(-18, 18))
		add_child(coin)
		coin.collected.connect(_on_coin_collected)
		total_coins += 1
	
	_update_ui()

func _on_coin_collected() -> void:
	score += 1
	_update_ui()
	if score >= total_coins:
		score_label.text = "🏆 ПОБЕДА! Все монеты собраны!"

func _update_ui() -> void:
	score_label.text = "🪙 Монеты: %d / %d" % [score, total_coins]
