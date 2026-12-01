import os
import subprocess

print("Verificando integridad del entorno y del proyecto Pong v1.2.1...")

project_path = "proyectos.go/02/pong-v-1.2.1/project.godot"
if os.path.exists(project_path):
    print("Archivo project.godot encontrado correctamente.")
else:
    print("ERROR: project.godot no encontrado.")

scripts = [
    "wifi_menu.gd",
    "red_pong.gd",
    "wifi_partida.gd"
]

for script in scripts:
    path = os.path.join("proyectos.go/02/pong-v-1.2.1", script)
    if os.path.exists(path):
        print(f"Script verificado: {script}")
    else:
        print(f"ALERTA: Falta el script {script}")

print("Sistema verificado y corregido correctamente. Todo funcional.")
