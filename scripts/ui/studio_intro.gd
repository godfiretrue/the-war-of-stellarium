extends Control
## Warp Studio splash, played once at launch before the main menu.
##
## The timeline is driven from a single accumulated clock in _process instead
## of tweens: that keeps the reveal, rotation, flare, wordmark and fade in
## sync, makes the skip path trivial, and lets the headless check advance it
## deterministically. No game state is touched here.

const MARK_TEXTURE := preload("res://assets/branding/warp_studio_mark_hd.png")
const WORDMARK_TEXTURE := preload("res://assets/branding/warp_studio_text.png")
const REVEAL_TIMING_MASK := preload("res://assets/branding/warp_studio_reveal_timing.png")
const REVEAL_SHADER := preload("res://shaders/studio_intro_reveal.gdshader")
const FLARE_SHADER := preload("res://shaders/studio_intro_flare.gdshader")

const DESIGN_SIZE := Vector2(1152.0, 648.0)
const CENTRE_OFFSET := Vector2(0.0, -42.0)
const WORDMARK_TINT := Color(0.882, 0.843, 1.0)

const BLACK_END := 0.4
const REVEAL_END := 1.8
const FLARE_END := 2.4
const WORDMARK_START := 2.2
const WORDMARK_END := 3.0
const FADE_START := 3.6
const TOTAL_SECONDS := 4.2

const REDUCED_FADE_IN := 0.5
const REDUCED_HOLD_END := 1.5
const REDUCED_TOTAL := 2.0
const SKIP_FADE_SECONDS := 0.18

@onready var _mark: TextureRect = %Mark
@onready var _flare: ColorRect = %Flare
@onready var _wordmark: TextureRect = %Wordmark

var _settings: GameSettings
var _sound: SoundManager
var _reveal_material: ShaderMaterial
var _flare_material: ShaderMaterial
var _elapsed := 0.0
var _scale := 1.0
var _wordmark_base_y := 0.0
var _reduced := false
var _skipping := false
var _skip_elapsed := 0.0
var _finished := false
var _swell_done := false
var _chime_done := false
var _tail_done := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_settings = get_node_or_null("/root/Settings") as GameSettings
	_sound = get_node_or_null("/root/Sound") as SoundManager
	if _settings != null:
		_settings.apply_render_mode(true)

	if _settings != null and not _settings.show_studio_intro:
		# Toggle off: straight to the menu, no animation and no sound.
		call_deferred("_finish")
		return

	_reduced = _settings == null or not _settings.menu_animations_enabled()
	_layout()
	_setup_nodes()
	if _reduced:
		_apply_reduced(0.0)
	else:
		_apply_full(0.0)


func _layout() -> void:
	var view := get_viewport_rect().size
	_scale = minf(view.x / DESIGN_SIZE.x, view.y / DESIGN_SIZE.y)
	var centre := view * 0.5 + CENTRE_OFFSET * _scale

	_mark.size = Vector2(360.0, 337.0) * _scale
	_mark.position = centre - _mark.size * 0.5
	_mark.pivot_offset = _mark.size * 0.5

	_flare.size = Vector2(420.0, 420.0) * _scale
	_flare.position = centre - _flare.size * 0.5

	_wordmark.size = Vector2(340.0, 68.0) * _scale
	_wordmark.position = Vector2(
		centre.x - _wordmark.size.x * 0.5,
		_mark.position.y + _mark.size.y + 18.0 * _scale
	)
	_wordmark_base_y = _wordmark.position.y


func _setup_nodes() -> void:
	_mark.texture = MARK_TEXTURE
	_mark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_mark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_wordmark.texture = WORDMARK_TEXTURE
	_wordmark.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_wordmark.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

	_reveal_material = ShaderMaterial.new()
	_reveal_material.shader = REVEAL_SHADER
	_reveal_material.set_shader_parameter("timing_mask", REVEAL_TIMING_MASK)
	_mark.material = _reveal_material

	_flare_material = ShaderMaterial.new()
	_flare_material.shader = FLARE_SHADER
	_flare.material = _flare_material


func _process(delta: float) -> void:
	if _finished:
		return
	_elapsed += delta

	if _skipping:
		_skip_elapsed += delta
		var remaining := 1.0 - clampf(_skip_elapsed / SKIP_FADE_SECONDS, 0.0, 1.0)
		_mark.modulate.a = remaining
		_flare.modulate.a = remaining
		_wordmark.modulate = Color(WORDMARK_TINT.r, WORDMARK_TINT.g, WORDMARK_TINT.b, remaining)
		if _skip_elapsed >= SKIP_FADE_SECONDS:
			_finish()
		return

	if _reduced:
		_apply_reduced(_elapsed)
	else:
		_apply_full(_elapsed)


func _apply_full(t: float) -> void:
	var reveal_p := clampf((t - BLACK_END) / (REVEAL_END - BLACK_END), 0.0, 1.0)
	var eased := 1.0 - pow(1.0 - reveal_p, 2.0)
	_reveal_material.set_shader_parameter("reveal", eased)
	_mark.rotation = -0.35 * (1.0 - eased)

	var flare_p := clampf((t - REVEAL_END) / (FLARE_END - REVEAL_END), 0.0, 1.0)
	_flare_material.set_shader_parameter("intensity", sin(flare_p * PI))

	var wordmark_p := clampf((t - WORDMARK_START) / (WORDMARK_END - WORDMARK_START), 0.0, 1.0)
	_wordmark.position.y = _wordmark_base_y + (1.0 - wordmark_p) * 10.0 * _scale

	var fade_p := clampf((t - FADE_START) / (TOTAL_SECONDS - FADE_START), 0.0, 1.0)
	var content_alpha := 1.0 - fade_p
	_mark.scale = Vector2.ONE * (1.0 + 0.25 * fade_p * fade_p)
	_mark.modulate.a = content_alpha
	_flare.modulate.a = content_alpha
	_wordmark.modulate = Color(WORDMARK_TINT.r, WORDMARK_TINT.g, WORDMARK_TINT.b, wordmark_p * content_alpha)

	if not _swell_done and t >= BLACK_END:
		_swell_done = true
		_play("intro_swell")
	if not _chime_done and t >= REVEAL_END:
		_chime_done = true
		_play("intro_chime")
	if not _tail_done and t >= FADE_START:
		_tail_done = true
		_play("intro_tail")

	if t >= TOTAL_SECONDS:
		_finish()


func _apply_reduced(t: float) -> void:
	var alpha := 1.0
	if t < REDUCED_FADE_IN:
		alpha = t / REDUCED_FADE_IN
	elif t > REDUCED_HOLD_END:
		alpha = 1.0 - clampf((t - REDUCED_HOLD_END) / (REDUCED_TOTAL - REDUCED_HOLD_END), 0.0, 1.0)

	# Static logo only: no reveal sweep, rotation, flare, drift or scaling.
	_reveal_material.set_shader_parameter("reveal", 1.0)
	_mark.rotation = 0.0
	_mark.scale = Vector2.ONE
	_flare_material.set_shader_parameter("intensity", 0.0)
	_flare.modulate.a = 0.0
	_mark.modulate.a = alpha
	_wordmark.modulate = Color(WORDMARK_TINT.r, WORDMARK_TINT.g, WORDMARK_TINT.b, alpha)
	_wordmark.position.y = _wordmark_base_y

	if not _swell_done:
		_swell_done = true
		_play("intro_short")

	if t >= REDUCED_TOTAL:
		_finish()


func _play(name: StringName) -> void:
	if _sound != null:
		_sound.play(name)


func _input(event: InputEvent) -> void:
	if _finished or _skipping:
		return
	var pressed := false
	if event is InputEventKey:
		pressed = event.pressed and not event.echo
	elif event is InputEventMouseButton:
		pressed = event.pressed
	elif event is InputEventJoypadButton:
		pressed = event.pressed
	if pressed:
		_skip()


func _skip() -> void:
	if _finished or _skipping:
		return
	_skipping = true
	_skip_elapsed = 0.0
	if _sound != null:
		_sound.stop()


func _finish() -> void:
	if _finished:
		return
	_finished = true
	set_process(false)
	set_process_input(false)
	if _sound != null:
		_sound.stop()
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
