extends Node3D

var score := 0
var total_coins := 0

@onready var score_label: Label = $UI/ScoreLabel
@onready var sun: DirectionalLight3D = $Sun

func _ready() -> void:
	sun.rotation_degrees = Vector3(-40, 35, 0)
	sun.light_color = Color(1.0, 0.88, 0.7)
	sun.light_energy = 2.0
	_build_world()

func _build_world() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	
	# --- Материалы ---
	var box_mat := StandardMaterial3D.new()
	box_mat.albedo_color = Color(0.75, 0.28, 0.28)
	box_mat.metallic = 0.3
	box_mat.roughness = 0.45
	box_mat.emission_enabled = true
	box_mat.emission = Color(0.15, 0.04, 0.04)
	box_mat.emission_energy_multiplier = 0.6
	
	var coin_mat := StandardMaterial3D.new()
	coin_mat.albedo_color = Color(1.0, 0.85, 0.2)
	coin_mat.metallic = 1.0
	coin_mat.roughness = 0.15
	coin_mat.emission_enabled = true
	coin_mat.emission = Color(1.0, 0.7, 0.1)
	coin_mat.emission_energy_multiplier = 3.5
	
	# --- Ящики-препятствия ---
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
	
	# --- Монеты ---
	var coin_script := load("res://coin.gd")
	for i in range(12):
		var coin := Area3D.new()
		coin.set_script(coin_script)
		
		var mesh := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.35
		sphere.height = 0.7
		sphere.radial_segments = 32
		sphere.rings = 16
		mesh.mesh = sphere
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
