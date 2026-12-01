extends Control

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D

@export var color_rect: ColorRect

@export var fondo_color: Color = Color.BLACK:
	set(value):
		fondo_color = value
		if color_rect:
			color_rect.color = value

func _ready() -> void:
	if color_rect == null:
		print("¡ERROR: Falta asignar el ColorRect en el Inspector!")
		return

	# 1. Configuramos el ColorRect a pantalla completa
	color_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	color_rect.color = fondo_color
	color_rect.color.a = 1.0 

	# 2. Conectamos la señal
	if not anim_sprite.animation_finished.is_connected(_on_animation_finished):
		anim_sprite.animation_finished.connect(_on_animation_finished)

	# 3. Arrancamos la intro
	anim_sprite.visible = true
	anim_sprite.play("intro")

func _on_animation_finished() -> void:
	if anim_sprite.animation == "intro":
		print("¡Intro terminada! Cargando menú y desvaneciendo...")
		
		# Ocultamos el sprite
		anim_sprite.visible = false
		
		# A. Instanciamos el menú detrás
		var menu_escena = load("res://menu_principal.tscn").instantiate()
		get_tree().root.add_child(menu_escena)
		
		# B. TRUCO: Hacemos que el menú aparezca desde 0 opacidad
		# (Si el menú es un Control, podemos hacer esto. Si da error, quita esta línea)
		if menu_escena is CanvasItem:
			menu_escena.modulate.a = 0.0 
		
		# C. Desvanecimiento suave y lento (3 segundos)
		var tween := create_tween().set_parallel(true) # Parallel para animar ambos a la vez
		tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		
		# El fondo negro se desvanece
		tween.tween_property(color_rect, "color:a", 0.0, 3.0)
		
		# El menú aparece al mismo tiempo (esto suaviza MUCHÍSIMO la transición)
		if menu_escena is CanvasItem:
			tween.tween_property(menu_escena, "modulate:a", 1.0, 3.0)
		
		await tween.finished
		
		# D. Borramos la intro
		queue_free()
