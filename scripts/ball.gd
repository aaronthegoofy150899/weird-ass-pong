extends CharacterBody2D

signal scored(side: String)

const start_speed := 320.0

var speed := start_speed
var active := false
var held_by: Node2D = null
var catch_offset := Vector2.ZERO


func reset(direction: int) -> void:
	active = false
	held_by = null
	speed = start_speed

	position = get_viewport_rect().size / 2.0

	var angle := randf_range(-0.4, 0.4)
	velocity = Vector2(direction * cos(angle), sin(angle)) * speed


func start() -> void:
	active = true


func catch(mouth: Node2D) -> bool:
	if not active or held_by != null:
		return false

	active = false
	velocity = Vector2.ZERO
	held_by = mouth

	catch_offset = mouth.to_local(global_position)

	return true

func spit(direction: Vector2, spit_speed: float) -> void:
	if held_by != null:
		global_position = held_by.to_global(catch_offset)

	held_by = null
	active = true

	var angle := deg_to_rad(randf_range(-35.0, 35.0))

	var angled_direction := direction.rotated(angle)

	velocity = angled_direction.normalized() * spit_speed

func _physics_process(delta: float) -> void:
	if held_by != null:
		global_position = held_by.to_global(catch_offset)
		return

	if not active:
		return

	var collision := move_and_collide(velocity * delta)

	if collision:
		velocity = velocity.bounce(collision.get_normal())

	var screen_width := get_viewport_rect().size.x

	if position.x < -20.0:
		active = false
		scored.emit("ai")
	elif position.x > screen_width + 20.0:
		active = false
		scored.emit("player")
