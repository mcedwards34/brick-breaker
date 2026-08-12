extends CanvasLayer

var score_label: Label
var lives_label: Label
var overlay_panel: Panel
var overlay_label: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	layer = 10
	_build_hud()
	GameState.score_changed.connect(_on_score_changed)
	GameState.lives_changed.connect(_on_lives_changed)
	GameState.state_changed.connect(_on_state_changed)
	_on_score_changed(GameState.score)
	_on_lives_changed(GameState.lives)
	_on_state_changed(GameState.state)

func _build_hud() -> void:
	score_label = Label.new()
	score_label.position = Vector2(16, 8)
	score_label.add_theme_font_size_override("font_size", 20)
	add_child(score_label)

	lives_label = Label.new()
	lives_label.position = Vector2(680, 8)
	lives_label.add_theme_font_size_override("font_size", 20)
	add_child(lives_label)

	overlay_panel = Panel.new()
	overlay_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.0, 0.0, 0.0, 0.55)
	overlay_panel.add_theme_stylebox_override("panel", style)
	add_child(overlay_panel)

	overlay_label = Label.new()
	overlay_label.set_anchors_preset(Control.PRESET_CENTER)
	overlay_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	overlay_label.add_theme_font_size_override("font_size", 32)
	overlay_panel.add_child(overlay_label)

func _on_score_changed(new_score: int) -> void:
	score_label.text = "Score: %d" % new_score

func _on_lives_changed(new_lives: int) -> void:
	lives_label.text = "Lives: %d" % new_lives

func _on_state_changed(new_state) -> void:
	match new_state:
		GameState.State.MENU:
			overlay_panel.visible = true
			overlay_label.text = "Brick Breaker\n\nPress Space to Start"
		GameState.State.PLAYING:
			overlay_panel.visible = false
		GameState.State.PAUSED:
			overlay_panel.visible = true
			overlay_label.text = "Paused\n\nPress Esc or P to Resume"
		GameState.State.GAME_OVER:
			overlay_panel.visible = true
			overlay_label.text = "Game Over\n\nPress R to Restart"
		GameState.State.WIN:
			overlay_panel.visible = true
			overlay_label.text = "You Win!\n\nPress R to Restart"
