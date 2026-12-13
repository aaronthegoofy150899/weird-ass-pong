extends CharacterBody2D

enum Controller { PLAYER, AI }

@export var controller: Controller = Controller.PLAYER

@export var player_speed := 500.0
@export var ai_speed := 250.0
@export var ai_error := 50.0
@export var ball_path: NodePath
@export var spit_speed := 700.0

const half_height := 72.0

var ball: CharacterBody2D
var held_ball: CharacterBody2D = null

var target_offset := 0.0
var facing_direction := 1.0
var can_catch := true


func _ready() -> void:
	if not ball_path.is_empty():
		ball = get_node(ball_path) as CharacterBody2D

	if controller == Controller.AI:
		scale.x = -1
		facing_direction = -1.0

	$MouthArea.body_entered.connect(_on_mouth_body_entered)

	_new_target_offset()


func _physics_process(delta: float) -> void:
	if controller == Controller.PLAYER:
		velocity.y = _player_input() * player_speed

		if held_ball != null and Input.is_action_just_pressed("spit"):
			_spit_ball()

	else:
		velocity.y = _ai_velocity(delta)

	velocity.x = 0.0

	move_and_slide()

	var screen_height := get_viewport_rect().size.y
	position.y = clampf(position.y, half_height, screen_height - half_height)

func _player_input() -> float:
	var direction := 0.0

	if Input.is_physical_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"):
		direction -= 1.0

	if Input.is_physical_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"):
		direction += 1.0

	return direction

func _ai_velocity(delta: float) -> float:
	if ball == null:
		return 0.0

	var target_y: float

	if ball.velocity.x > 0.0:
		target_y = ball.position.y + target_offset
	else:
		target_y = get_viewport_rect().size.y / 2.0

	var difference := target_y - position.y

	if absf(difference) < 6.0:
		return 0.0

	return clampf(difference / delta, -ai_speed, ai_speed)

func _on_mouth_body_entered(body: Node2D) -> void:
	if not can_catch or held_ball != null:
		return
	if body.is_in_group("ball") and body.has_method("catch"):
		var caught_ball := body as CharacterBody2D
		if caught_ball.catch(self):
			held_ball = caught_ball
			if controller == Controller.AI:
				_ai_spit()

func _spit_ball() -> void:
	if held_ball == null:
		return

	var ball_to_spit := held_ball
	held_ball = null

	ball_to_spit.spit(
		Vector2(facing_direction, 0.0), spit_speed)

	_new_target_offset()
	_catch_cooldown()

func _ai_spit() -> void:
	await get_tree().create_timer(0.4).timeout

	if held_ball != null:
		_spit_ball()

func _catch_cooldown() -> void:
	can_catch = false
	await get_tree().create_timer(0.2).timeout
	can_catch = true

func _new_target_offset() -> void:
	target_offset = randf_range(-ai_error, ai_error)
