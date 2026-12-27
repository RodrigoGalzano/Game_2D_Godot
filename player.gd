# Cada script .gd é uma classe anexada a um nó da cena.
# Area2D é um nó que detecta sobreposição com outros corpos, sem simular física.
extends Area2D

# Sinal = evento customizado. Outros nós se conectam a ele para serem avisados.
signal hit

# @export expõe a variável no Inspetor, para ajustar sem mexer no código.
@export var speed = 400 # Velocidade em pixels por segundo.
var screen_size # Tamanho da janela do jogo.

# Chamado uma vez, quando o nó (e seus filhos) entra na árvore de cena.
func _ready() -> void:
	screen_size = get_viewport_rect().size
	hide() # Comentado: se ativado, o jogador começa invisível.


# Chamado a cada quadro. delta = segundos desde o quadro anterior.
func _process(delta):
	# Vetor de direção, recalculado do zero a cada quadro.
	var velocity = Vector2.ZERO

	# As ações ("move_right" etc.) são mapeadas para teclas em
	# Projeto > Configurações do Projeto > Mapa de Entrada.
	if Input.is_action_pressed("move_right"):
		velocity.x += 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
	if Input.is_action_pressed("move_down"):
		velocity.y += 1 # Em 2D, o eixo Y cresce para BAIXO.
	if Input.is_action_pressed("move_up"):
		velocity.y -= 1

	if velocity.length() > 0:
		# Normaliza para a diagonal não ser mais rápida que os eixos.
		velocity = velocity.normalized() * speed
		# $Nome é um atalho para get_node("Nome"), aqui um nó filho.
		$AnimatedSprite2D.play()
	else:
		# Para a animação e volta ao quadro 0.
		$AnimatedSprite2D.stop()

	# Multiplicar por delta torna o movimento independente do FPS.
	position += velocity * delta
	# Impede que o centro do jogador saia da tela.
	position = position.clamp(Vector2.ZERO, screen_size)

	# Escolhe a animação. O horizontal tem prioridade na diagonal.
	if velocity.x != 0:
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.flip_v = false
		# Espelha o sprite quando vai para a esquerda.
		$AnimatedSprite2D.flip_h = velocity.x < 0
	elif velocity.y != 0:
		$AnimatedSprite2D.animation = "up"
		# Vira de cabeça para baixo quando desce.
		$AnimatedSprite2D.flip_v = velocity.y > 0


# Tratador do sinal body_entered da Area2D (precisa estar conectado).
# Dispara quando um corpo físico entra na área.
func _on_body_entered(body: Node2D) -> void:
	hide() # O jogador some ao ser atingido.
	hit.emit() # Avisa quem estiver conectado ao sinal.
	# Desativa a colisão para não disparar de novo. set_deferred adia a
	# mudança, pois não se altera a física durante um callback dela.
	$CollisionShape2D.set_deferred("disabled", true)


# Não é do Godot: é um método nosso, para (re)iniciar o jogador.
func start(pos):
	position = pos
	show()
	$CollisionShape2D.disabled = false
