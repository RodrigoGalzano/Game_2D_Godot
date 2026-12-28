# Node é o nó mais básico: não tem posição nem desenho, só coordena.
extends Node

# Molde do monstro. Arraste mob.tscn para este campo no Inspetor.
# PackedScene é como uma classe: serve para criar várias instâncias.
@export var mob_scene: PackedScene
var score # Pontuação da partida atual.
var max_score: int = 0 # Pontuação da mais alta.
var lives = 3


# Executa uma vez, quando a cena é carregada.
func _ready() -> void:
	pass


# Executa a cada quadro. Não é usado aqui e pode ser apagado.
func _process(delta: float) -> void:
	pass


# Fim de jogo: deve ser ligada ao sinal "hit" do Player.
func game_over() -> void:
	lives = lives - 1
	$HUD.update_lives(lives)
	
	if lives == 0: 
		$ScoreTimer.stop()        # Para de contar pontos.
		$MobTimer.stop()          # Para de criar monstros.
		$HUD.show_game_over()     # Mostra a mensagem de fim.
		$Music.stop()
		$Player.hide()
		$DeathSound.play()
		
		if score > max_score:
			max_score = score
		
		$HUD.update_max_score(max_score)
	else:
		$Player.ficar_invencivel()

# Começa uma partida: ligada ao sinal "start_game" do HUD.
func new_game():
	score = 0
	# Remove os monstros que sobraram (todos do grupo "mobs").
	get_tree().call_group("mobs", "queue_free")
	lives = 3
	$HUD.update_lives(lives)
	# Coloca o jogador na posição do marcador StartPosition.
	$Player.start($StartPosition.position)
	$StartTimer.start()       # Pausa inicial antes de começar.
	$Music.play()
	$HUD.update_score(score)
	$HUD.show_message("Prepare-se!")


# Roda toda vez que o MobTimer dispara: cria um monstro.
func _on_mob_timer_timeout() -> void:
	# Cria uma instância a partir do molde (como um Create).
	var mob = mob_scene.instantiate()

	# MobPath é um caminho em volta da tela.
	# MobSpawnLocation é um ponto que anda sobre ele.
	var mob_spawn_location = $MobPath/MobSpawnLocation
	# randf() vai de 0 a 1: sorteia um ponto do caminho.
	mob_spawn_location.progress_ratio = randf()

	mob.position = mob_spawn_location.position

	# Ângulos em radianos: PI / 2 = 90 graus.
	# Gira 90 graus em relação ao caminho, apontando para dentro da tela.
	var direction = mob_spawn_location.rotation + PI / 2

	# Variação aleatória de até 45 graus para cada lado.
	direction += randf_range(-PI / 4, PI / 4)
	mob.rotation = direction

	# Velocidade entre 150 e 250 px/s, apontando para a direita...
	var velocity = Vector2(randf_range(150.0, 250.0), 0.0)
	# ...e então girada para a direção sorteada.
	mob.linear_velocity = velocity.rotated(direction)

	# Só agora o monstro entra no jogo e aparece.
	add_child(mob)


# Dispara a cada intervalo do ScoreTimer: um ponto por vez.
func _on_score_timer_timeout() -> void:
	score += 1
	$HUD.update_score(score)


# Acabou a pausa inicial: liga os outros dois timers.
func _on_start_timer_timeout() -> void:
	$MobTimer.start()
	$ScoreTimer.start()
	
func update_max_score(value):
	$MaxScore.text = "Recorde: " + str(value)
