extends Control

var folder := ProjectSettings.globalize_path("res://").path_join("../../masks/1920x1080_png").simplify_path()
var files: Array[String] = []
var index := 0
var night := false
var scenes: Array[Texture2D] = []
var picker := OptionButton.new()
var auto := CheckButton.new()
var flip := CheckButton.new()
var gold := CheckButton.new()
var feather := HSlider.new()
var delay := Timer.new()
var testing := OS.get_cmdline_user_args().has("--check")
var passed := 0

func landscape(dark: bool) -> Texture2D:
	var colors := ["#ffc886","#f78e69","#ad4c62","#602e50","#2e203c"] if not dark else ["#284475","#4266a0","#303965","#192346","#0a112a"]
	var svg := '<svg width="1280" height="720" xmlns="http://www.w3.org/2000/svg">'
	svg += '<rect width="1280" height="720" fill="%s"/>' % colors[0]
	var rng := RandomNumberGenerator.new()
	rng.seed = 241 if dark else 15
	if dark:
		for i in 150:
			svg += '<circle cx="%d" cy="%d" r="1.4" fill="white"/>' % [rng.randi_range(0,1280),rng.randi_range(0,405)]
	svg += '<circle cx="%d" cy="211" r="%d" fill="#fff6cf"/>' % [844 if dark else 413, 77 if dark else 119]
	for layer in range(1,5):
		var points := "0,720 "
		for x in range(0,1320,40):
			var y := 249 + 91*layer + int(76*sin(x*0.007+layer*4+int(dark))) + rng.randi_range(-40,40)
			points += "%d,%d " % [x,y]
			if layer >= 3:
				var h := rng.randi_range(50,185)
				points += "%d,%d %d,%d " % [x+20,y-h,x+40,y+16]
		svg += '<polygon points="%s1280,720" fill="%s"/>' % [points,colors[layer]]
	var img := Image.new()
	var result := img.load_svg_from_string(svg + '</svg>')
	if result != OK:
		push_error("Landscape SVG failed")
		get_tree().quit(1)
	return ImageTexture.create_from_image(img)

func _ready() -> void:
	for f in DirAccess.get_files_at(folder):
		if f.ends_with(".png"):
			files.append(f)
			picker.add_item(f.get_basename().replace("_", " ").capitalize())
	if files.is_empty():
		push_error("Extract the entire ZIP first. Missing PNG files at " + folder)
		get_tree().quit(1)
		return
	scenes = [landscape(false), landscape(true)]
	var bar := HBoxContainer.new()
	bar.position = Vector2(24,24)
	bar.add_theme_constant_override("separation",12)
	add_child(bar)
	bar.add_child(picker)
	picker.item_selected.connect(start)
	for caption in ["Replay", "Next"]:
		var button := Button.new()
		button.text = caption
		bar.add_child(button)
		if caption == "Next":
			button.pressed.connect(advance)
		else:
			button.pressed.connect(replay)
	auto.text = "Cycle"
	auto.button_pressed = true
	flip.text = "Reverse"
	gold.text = "Glow"
	gold.button_pressed = true
	feather.min_value = 0.003
	feather.max_value = 0.25
	feather.step = 0.001
	feather.value = 0.035
	feather.custom_minimum_size.x = 150
	var caption := Label.new()
	caption.text = "Feather"
	for control in [auto, flip, gold, caption, feather]:
		bar.add_child(control)
		control.add_theme_color_override("font_color", Color.WHITE)
		control.add_theme_constant_override("outline_size", 6)
		control.add_theme_color_override("font_outline_color", Color.BLACK)
	add_child(delay)
	delay.one_shot = true
	delay.timeout.connect(advance)
	auto.toggled.connect(func(on: bool):
		if on: advance()
		else: delay.stop())
	$TransitionPlayer.finished.connect(done)
	start(0)

func replay() -> void:
	start(index)

func advance() -> void:
	start((index + 1) % files.size())

func start(n: int) -> void:
	delay.stop()
	index = n
	picker.select(n)
	var img := Image.load_from_file(folder.path_join(files[n]))
	if img == null or img.get_size() != Vector2i(1920,1080):
		push_error(files[n])
		get_tree().quit(1)
		return
	img.convert(Image.FORMAT_RGBA8)
	$TransitionPlayer.set_scenes(scenes[int(night)], scenes[int(not night)])
	$TransitionPlayer.edge_glow_color.a = 0.85 if gold.button_pressed else 0.0
	$TransitionPlayer.smoothness = feather.value
	$TransitionPlayer.play(ImageTexture.create_from_image(img), 0.002 if testing else 0.85, flip.button_pressed)

func done() -> void:
	night = not night
	if testing:
		passed += 1
		if passed == files.size():
			print("Completed ", passed, " masks")
			get_tree().quit()
			return
		flip.button_pressed = not flip.button_pressed
	if auto.button_pressed:
		delay.start(0.002 if testing else 0.64)
