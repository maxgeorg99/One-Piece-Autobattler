extends CanvasLayer

# Fade overlay
var fade_rect: ColorRect
var tween: Tween

# Transition timing
const FADE_DURATION = 0.5  # seconds for fade in/out

# Transition states
enum TransitionState { IDLE, FADING_OUT, CHANGING_SCENE, FADING_IN }
var current_state = TransitionState.IDLE

func _ready():
	# Create full-screen black ColorRect for fade effect
	fade_rect = ColorRect.new()
	fade_rect.color = Color.BLACK
	fade_rect.modulate.a = 0.0  # Start transparent

	# Set to full screen
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(fade_rect)

func fade_out() -> void:
	"""Fade to black"""
	if tween and tween.is_valid():
		tween.kill()

	tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)

	# Enable mouse blocking during fade
	fade_rect.mouse_filter = Control.MOUSE_FILTER_STOP

	tween.tween_property(fade_rect, "modulate:a", 1.0, FADE_DURATION)
	await tween.finished

func fade_in() -> void:
	"""Fade from black to transparent"""
	if tween and tween.is_valid():
		tween.kill()

	tween = create_tween()
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)

	tween.tween_property(fade_rect, "modulate:a", 0.0, FADE_DURATION)
	await tween.finished

	# Disable mouse blocking when transparent
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE

func transition_to_scene(scene_path: String) -> void:
	"""Orchestrates fade out → scene change → fade in"""
	if current_state != TransitionState.IDLE:
		return  # Prevent overlapping transitions

	current_state = TransitionState.FADING_OUT

	# Fade out
	await fade_out()

	current_state = TransitionState.CHANGING_SCENE

	# Change scene
	get_tree().call_deferred("change_scene_to_file", scene_path)

	# Wait for scene to load
	await get_tree().create_timer(0.2).timeout

	current_state = TransitionState.FADING_IN

	# Fade in
	await fade_in()

	current_state = TransitionState.IDLE
