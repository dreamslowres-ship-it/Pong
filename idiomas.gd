class_name Idiomas
extends Node

const LISTA_IDIOMAS = ["es", "en"]

const TEXTOS = {
	"es": {
		# Menú de Ajustes / Settings
		"MÚSICA": "MÚSICA",
		"SFX": "EFECTOS SFX",
		"SOBRE": "SOBRE ESTE JUEGO",
		"IDIOMA": "IDIOMA",
		"VALOR_IDIOMA": "ESPAÑOL",
		"CREDITOS": "Hecho con [font={0}]♥[/font] y tiempo libre \n\nVersion [font={1}]1.3.0[/font]\n creado por [font={1}]BoxAndInk[/font]\n",
		
		# Menú Principal
		"MENU_IA": "IA",
		"DESC_IA": "Enfrentate a la inteligencia artificial \nen un duelo clásico a 5 puntos",
		"MENU_SETTINGS": "AJUSTES",
		"DESC_SETTINGS": "Personaliza los niveles de volumen \nde la música y efectos de sonido",
		"MENU_SALIR": "SALIR",
		"DESC_SALIR": "Cierra la aplicación de juego",
		
		# Menú de Pausa
		"PAUSA_CONTINUAR": "CONTINUAR",
		"PAUSA_SALIR": "VOLVER"
	},
	"en": {
		# Menú de Ajustes / Settings
		"MÚSICA": "MUSIC",
		"SFX": "SFX EFFECTS",
		"SOBRE": "ABOUT THIS GAME",
		"IDIOMA": "LANGUAGE",
		"VALOR_IDIOMA": "ENGLISH",
		"CREDITOS": "Made with [font={0}]♥[/font] and free time \n\nVersion [font={1}]1.3.0[/font]\n created by [font={1}]BoxAndInk[/font]\n",
		
		# Menú Principal
		"MENU_IA": "AI",
		"DESC_IA": "Play against artificial intelligence \nin a classic 5-point duel",
		"MENU_SETTINGS": "SETTINGS",
		"DESC_SETTINGS": "Customize volume levels \nfor music and sound effects",
		"MENU_SALIR": "EXIT",
		"DESC_SALIR": "Close the game application",
		
		# Menú de Pausa
		"PAUSA_CONTINUAR": "RESUME",
		"PAUSA_SALIR": "HOME"
	}
}

static func t(clave: String, idioma: String) -> String:
	if TEXTOS.has(idioma) and TEXTOS[idioma].has(clave):
		return TEXTOS[idioma][clave]
	return clave

static func cambiar_idioma_ciclo(idioma_actual: String, direccion: int) -> String:
	var indice = LISTA_IDIOMAS.find(idioma_actual)
	if indice == -1:
		indice = 0
	indice = (indice + direccion) % LISTA_IDIOMAS.size()
	if indice < 0:
		indice = LISTA_IDIOMAS.size() - 1
	return LISTA_IDIOMAS[indice]
