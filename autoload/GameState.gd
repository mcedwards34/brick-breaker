extends Node

enum State { MENU, PLAYING, PAUSED, GAME_OVER, WIN }

signal state_changed(new_state: State)
signal score_changed(new_score: int)
signal lives_changed(new_lives: int)

const STARTING_LIVES := 3

var state: State = State.MENU
var score: int = 0
var lives: int = STARTING_LIVES

func _ready() -> void:
	_register_action("move_left", [KEY_LEFT, KEY_A])
	_register_action("move_right", [KEY_RIGHT, KEY_D])
	_register_action("pause_game", [KEY_ESCAPE, KEY_P])
	_register_action("restart_game", [KEY_R])

func _register_action(action_name: String, keys: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for key in keys:
		var already_bound := false
		for existing_event in InputMap.action_get_events(action_name):
			if existing_event is InputEventKey and existing_event.physical_keycode == key:
				already_bound = true
				break
		if not already_bound:
			var event := InputEventKey.new()
			event.physical_keycode = key
			InputMap.action_add_event(action_name, event)

func set_state(new_state: State) -> void:
	state = new_state
	state_changed.emit(new_state)

func return_to_menu() -> void:
	get_tree().paused = false
	score = 0
	lives = STARTING_LIVES
	set_state(State.MENU)

func start_game() -> void:
	score = 0
	lives = STARTING_LIVES
	score_changed.emit(score)
	lives_changed.emit(lives)
	set_state(State.PLAYING)

func add_score(points: int) -> void:
	score += points
	score_changed.emit(score)

func lose_life() -> void:
	lives -= 1
	lives_changed.emit(lives)
	if lives <= 0:
		set_state(State.GAME_OVER)

func win_game() -> void:
	set_state(State.WIN)

func toggle_pause() -> void:
	if state == State.PLAYING:
		set_state(State.PAUSED)
		get_tree().paused = true
	elif state == State.PAUSED:
		get_tree().paused = false
		set_state(State.PLAYING)
