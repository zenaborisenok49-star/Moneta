extends Area3D

signal collected

@export var rotation_speed = 2.5
@export var bob_height = 0.25
@export var bob_speed = 2.0

var _time := 0.0
var _base_y := 0.0

func _ready() -> void:
	_base_y = position.y
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_time += delta
	rotate_y(rotation_speed * delta)
	position.y = _base_y + sin(_time * bob_speed) * bob_height

func _on_body_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		collected.emit()
		queue_free()
