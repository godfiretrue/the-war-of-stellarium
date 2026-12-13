shader_type canvas_item;
// Warp Studio mark reveal driven by the real spiral geometry. COLOR is the
// white-on-alpha mark. The timing mask stores, per pixel, the reveal progress
// at which that pixel should appear: arms are staggered by their order and
// grow outwards from their inner radius to their tip. The tint runs from
// lavender at the core to violet at the rim, with a bright leading edge.

uniform sampler2D timing_mask;
uniform float reveal : hint_range(0.0, 1.0) = 0.0;
uniform vec3 violet : source_color = vec3(0.667, 0.471, 1.0);
uniform vec3 lavender : source_color = vec3(0.882, 0.843, 1.0);

// From warp_studio_arms.json: centre_uv and image_size / r_scale_px.
uniform vec2 centre_uv = vec2(0.472275664, 0.5);
uniform vec2 radius_scale = vec2(1.9138, 1.7926);

void fragment() {
	vec4 tex = COLOR;
	float threshold = texture(timing_mask, UV).r;

	// The arm appears only once the sweep has passed its own threshold.
	float shown = smoothstep(threshold - 0.02, threshold + 0.02, reveal);

	// A short bright band just behind the edge reads as the growing tip.
	float behind = max(0.0, reveal - threshold);
	float leading = exp(-pow(behind / 0.035, 2.0));

	vec2 from_centre = (UV - centre_uv) * radius_scale;
	float radius = length(from_centre);
	vec3 tint = mix(lavender, violet, smoothstep(0.08, 0.42, radius));
	vec3 col = tint + leading * vec3(0.35, 0.28, 0.5);

	COLOR = vec4(col * tex.rgb, tex.a * shown);
}
