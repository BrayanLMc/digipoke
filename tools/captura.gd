extends SceneTree
## Saca capturas de pantalla de una escena (para revisarla sin abrir el juego).
## Uso: godot --path . --script tools/captura.gd -- res://scenes/x.tscn build/capturas nombre
## Si la escena tiene un método "preparar_captura(i)" que devuelve el nombre de la vista,
## se toma una captura por cada vista hasta que devuelva "".

func _init() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var ruta_escena: String = args[0] if args.size() > 0 else "res://scenes/boot.tscn"
	var carpeta: String = args[1] if args.size() > 1 else "build/capturas"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://" + carpeta))
	var paquete: PackedScene = load(ruta_escena)
	if paquete == null:
		push_error("No se pudo cargar " + ruta_escena)
		quit(1)
		return
	var escena: Node = paquete.instantiate()
	root.add_child(escena)
	for i in 6:
		await process_frame
	await create_timer(1.0).timeout
	if escena.has_method("preparar_captura"):
		var i: int = 0
		while true:
			var nombre: String = str(escena.call("preparar_captura", i))
			if nombre == "":
				break
			for k in 8:
				await process_frame
			await create_timer(0.4).timeout
			_guardar(carpeta, nombre)
			i += 1
	else:
		_guardar(carpeta, "captura")
	quit(0)

func _guardar(carpeta: String, nombre: String) -> void:
	var img: Image = root.get_texture().get_image()
	var ruta: String = ProjectSettings.globalize_path("res://%s/%s.png" % [carpeta, nombre])
	var err: int = img.save_png(ruta)
	print("Captura ", nombre, " -> ", ruta, " (", img.get_width(), "x", img.get_height(), ") err=", err)
