
extends Node2D

@onready var ball: CharacterBody2D = $Ball
@onready var player_label: Label = $UI/PlayerScore
@onready var ai_label: Label = $UI/AiScore

var player_score := 0
var ai_score := 0

const win_score := 10

func _ready() -> void:
	randomize()
	ball.scored.connect(_on_scored)
	_serve(1 if randf() < 0.5 else -1)

func _on_scored(side: String) -> void:
	if side == "player":
		player_score += 1
	else:
		ai_score += 1

	player_label.text = str(player_score)
	ai_label.text = str(ai_score)

	if player_score >= win_score:
		print("PLAYER WINS!")
		get_tree().paused = true
		return

	if ai_score >= win_score:
		print("AI WINS!")
		get_tree().paused = true
		return

	_serve(-1 if side == "player" else 1)


func _serve(direction: int) -> void:
	ball.reset(direction)
	await get_tree().create_timer(1.0).timeout
	ball.start()
