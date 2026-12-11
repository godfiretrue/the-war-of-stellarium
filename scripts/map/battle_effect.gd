extends Node2D
## Short-lived map feedback for one resolved battle.
##
## Pure presentation: the battle result is already final when this node is
## created. It flashes the contested province, shakes a little and floats the
## two loss counts upward, then frees itself. MapView skips it entirely when
## menu animations are off, so the setting covers campaign feedback too.

const DURATION := 0.85
const FLASH_SIZE := Vector2(112, 112)
const SHAKE_PIXELS := 3.0

var _center: Vector2
var _age := 0.0
var _flash: ColorRect
var _label: Label


func setup(center: Vector2, result: Dictionary) -> void:
	_center = center
	position = center
	z_index = 6

	_flash = ColorRect.new()
	_flash.size = FLASH_SIZE
	_flash.position = -FLASH_SIZE * 0.5
	_flash.pivot_offset = FLASH_SIZE * 0.5
	_flash.color = UiStyle.DANGER
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)

	_label = Label.new()
	_label.text = Loc.t("battle_float", [
		int(result.get("attacker_losses", 0)), int(result.get("defender_losses", 0)),
	])
	_label.add_theme_font_size_override("font_size", UiStyle.FONT_BODY)
	_label.add_theme_color_override(
		"font_color", UiStyle.GOLD if bool(result.get("captured", false)) else UiStyle.TEXT
	)
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.position = Vector2(-52, -68)
	add_child(_label)


func _process(delta: float) -> void:
	_age += delta
	var progress := clampf(_age / DURATION, 0.0, 1.0)
	var remaining := 1.0 - progress

	if _flash != null:
		_flash.modulate.a = remaining
		_flash.scale = Vector2.ONE * (1.0 + progress * 0.4)
	if _label != null:
		_label.position.y -= 26.0 * delta
		_label.modulate.a = remaining

	# A damped wobble reads as impact without moving the camera or the map.
	position = _center + Vector2(
		sin(_age * 92.0), cos(_age * 108.0)
	) * SHAKE_PIXELS * remaining
	if _age >= DURATION:
		queue_free()
