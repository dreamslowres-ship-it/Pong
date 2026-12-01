extends CharacterBody2D

@export var velocidad_inicial: float = 600.0
@export var incremento_velocidad: float = 90.0  
@export var velocidad_maxima: float = 1750.0

var velocidad_actual: float = 0.0
var direccion: Vector2 = Vector2.ZERO
var golpes_seguidos: int = 0 

# Variables para el detector de atascos
var tiempo_ultimo_rebote: float = 0.0
var contador_rebotes_rapidos: int = 0

@onready var sonido_rebote: AudioStreamPlayer = $SonidoRebote

func _ready() -> void:
	resetear_pelota()
	if $Sprite2D:
		$Sprite2D.z_index = 200

func _physics_process(delta: float) -> void:
	velocity = direccion * velocidad_actual
	var collision = move_and_collide(velocity * delta)
	
	if collision:
		var collider = collision.get_collider()
		
		# Si choca contra una paleta
		if collider and ("Jugador" in collider.name or "IA" in collider.name):
			golpes_seguidos += 1 
			
			# 🔥 SOPORTE DE RENDIMIENTO: Verificamos si la paleta tiene el método para animar de forma segura
			if collider.has_method("disparar_animacion_golpe"):
				collider.disparar_animacion_golpe()
			
			# Empujar la pelota un poquito hacia afuera para que no se hunda en la colisión
			global_position += collision.get_normal() * 2.0
			
			var hit_offset = global_position.x - collider.global_position.x
			var ruido = randf_range(-15.0, 15.0) 
			direccion.x = (hit_offset + ruido) * 0.03 
			direccion.y = -direccion.y 
			
			# Cambio de ruta brusco cada X golpes consecutivos
			if golpes_seguidos >= 4:
				golpes_seguidos = 0 
				var giro_brusco = randf_range(deg_to_rad(-25.0), deg_to_rad(25.0))
				direccion = direccion.rotated(giro_brusco)
			
			direccion = direccion.normalized()
			
			# DETECTOR DE ATASCOS LÓGICO
			var ahora: float = Time.get_ticks_msec() / 1000.0
			if ahora - tiempo_ultimo_rebote < 0.15: 
				contador_rebotes_rapidos += 1
			else:
				contador_rebotes_rapidos = 1 
				
			tiempo_ultimo_rebote = ahora
			
			# Si la pelota está atrapada en un bucle, la desplazamos hacia el centro de la arena
			if contador_rebotes_rapidos >= 3:
				contador_rebotes_rapidos = 0
				var centro = Vector2(1170, 540)
				var direccion_al_centro = (centro - global_position).normalized()
				global_position += direccion_al_centro * 15.0 
				
		else:
			# Rebote normal en paredes laterales
			golpes_seguidos = 0 
			direccion = direccion.bounce(collision.get_normal())
		
		# Protección anti-bucles horizontales monótonos
		if abs(direccion.y) < 0.35:
			var fuerza_y = randf_range(0.4, 0.6) 
			direccion.y = fuerza_y if direccion.y > 0 else -fuerza_y
			direccion = direccion.normalized()
		
		reproducir_rebote()
		velocidad_actual = min(velocidad_actual + incremento_velocidad, velocidad_maxima)

func resetear_pelota() -> void:
	global_position = Vector2(1170, 540)
	velocidad_actual = velocidad_inicial
	golpes_seguidos = 0 
	contador_rebotes_rapidos = 0 
	tiempo_ultimo_rebote = 0.0
	
	var angulo_saque = randf_range(deg_to_rad(-45.0), deg_to_rad(45.0))
	var random_y = 1.0 if randf() > 0.5 else -1.0
	direccion = Vector2(sin(angulo_saque), cos(angulo_saque) * random_y).normalized()

func reproducir_rebote() -> void:
	if sonido_rebote and sonido_rebote.stream:
		# 🔥 SOPORTE ANTI-LAG DE AUDIO: Reiniciamos el reproductor para evitar acumulación de canales de audio simultáneos
		if sonido_rebote.playing:
			sonido_rebote.stop()
		sonido_rebote.play()
