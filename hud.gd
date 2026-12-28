extends CanvasLayer

const CHEIO = preload("res://art/coracao_cheio.svg")
const VAZIO = preload("res://art/coracao_vazio.svg")

# Notifies `Main` node that the button has been pressed
signal start_game


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$MaxScore.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	

func show_message(text):
	$Message.text = text
	$Message.show()
	$MessageTimer.start()
	
func show_game_over():
	show_message("Game Over")
	$MaxScore.show()
	
	# Wait until the MessageTimer has counted down.
	await $MessageTimer.timeout

	$Message.text = "Desvie dos Monstros!"
	$Message.show()
	# Make a one-shot timer and wait for it to finish.
	await get_tree().create_timer(1.0).timeout
	$StartButton.show()
	
func update_score(score):
	$ScoreLabel.text = str(score)


func _on_start_button_pressed() -> void:
	$StartButton.hide()
	$MaxScore.hide()
	start_game.emit()


func _on_message_timer_timeout() -> void:
	$Message.hide()
	
func update_max_score(value):
	$MaxScore.text = "Recorde: " + str(value)
		
func update_lives(lives):
	for i in $Vidas.get_child_count():
		$Vidas.get_child(i).texture = CHEIO if i < lives else VAZIO
