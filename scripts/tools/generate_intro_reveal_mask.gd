extends SceneTree
## Derives the studio-intro reveal timing mask from the supplied arm map.
##
## Run from the project folder:
##   godot --headless --path . --script res://scripts/tools/generate_intro_reveal_mask.gd
##
## The arm-ID PNG stores arm id in its red channel (id = red / 18). The JSON
## gives each arm's order and radial extent. For every pixel we store the
## reveal progress at which it should appear: arms are staggered by order and
## grow outwards from r_min to r_max. The white mark itself is never redrawn.

const ARMS_JSON := "res://assets/branding/warp_studio_arms.json"
const ARM_IDS := "res://assets/branding/warp_studio_arm_ids.png"
const OUTPUT := "res://assets/branding/warp_studio_reveal_timing.png"

const ID_DIVISOR := 18.0
const ORDER_STRIDE := 0.62 / 13.0
const ARM_SPAN := 0.38


func _initialize() -> void:
	var json_text := FileAccess.get_file_as_string(ARMS_JSON)
	var data: Variant = JSON.parse_string(json_text)
	if not data is Dictionary:
		_fail("could not parse %s" % ARMS_JSON)
		return

	var size_values: Array = data["image_size"]
	var width := int(size_values[0])
	var height := int(size_values[1])
	var centre_values: Array = data["centre_uv"]
	var centre := Vector2(float(centre_values[0]), float(centre_values[1]))
	var radius_scale := float(data["r_scale_px"])

	var arms := {}
	for entry in data["arms"]:
		arms[int(entry["id"])] = {
			"order": int(entry["order"]),
			"r_min": float(entry["r_min"]),
			"r_max": float(entry["r_max"]),
		}

	var ids := Image.load_from_file(ProjectSettings.globalize_path(ARM_IDS))
	if ids == null or ids.get_width() != width or ids.get_height() != height:
		_fail("arm-ID image is missing or has the wrong size")
		return

	var mask := Image.create(width, height, false, Image.FORMAT_RGBA8)
	for y in height:
		for x in width:
			var id := int(roundf(ids.get_pixel(x, y).r * 255.0 / ID_DIVISOR))
			var threshold := 1.0
			if id == 0:
				# The bright point at the centre is present from the start.
				threshold = 0.0
			elif arms.has(id):
				var arm: Dictionary = arms[id]
				var dx := ((float(x) + 0.5) / float(width) - centre.x) * float(width)
				var dy := ((float(y) + 0.5) / float(height) - centre.y) * float(height)
				var radius := sqrt(dx * dx + dy * dy) / radius_scale
				var r_min := float(arm["r_min"])
				var r_max := float(arm["r_max"])
				var along := clampf((radius - r_min) / maxf(r_max - r_min, 0.0001), 0.0, 1.0)
				threshold = clampf(int(arm["order"]) * ORDER_STRIDE + along * ARM_SPAN, 0.0, 1.0)
			mask.set_pixel(x, y, Color(threshold, 0.0, 0.0, 1.0))

	var output_path := ProjectSettings.globalize_path(OUTPUT)
	if mask.save_png(output_path) != OK:
		_fail("could not write %s" % OUTPUT)
		return

	print("[intro_mask] OK: %dx%d reveal timing from %d arms" % [width, height, arms.size()])
	quit(0)


func _fail(message: String) -> void:
	printerr("[intro_mask] FAIL: %s" % message)
	quit(1)
