shader_type canvas_item;
// Warp Studio mark reveal. COLOR is the white-on-alpha spiral texture; the
// mask grows from the centre with an edge whose angular offset increases with
// radius, so the arms appear to unwind along their own curves. A bright rim
// rides the leading edge; the tint shifts from lavender at the core to violet
// towards the tips.

uniform float reveal : hint_range(0.0, 1.0) = 0.0;
uniform vec3 violet : source_color = vec3(0.667, 0.471, 1.0);
uniform vec3 lavender : source_color = vec3(0.882, 0.843, 1.0);
uniform float arms = 3.0;

void fragment() {
	vec4 tex = COLOR;
	vec2 from_centre = UV - vec2(0.5);
	float radius = length(from_centre);
	float angle = atan(from_centre.y, from_centre.x);

	// The offset grows with radius: the boundary curls instead of expanding as
	// a plain circle and reads as the spiral arms growing outwards.
	float twist = sin(angle * arms + radius * 9.0) * radius * 0.16;
	float edge = reveal * 0.72 + twist;
	float mask = 1.0 - smoothstep(edge - 0.02, edge + 0.02, radius);

	float leading = exp(-pow((radius - edge) / 0.03, 2.0));
	vec3 tint = mix(lavender, violet, smoothstep(0.02, 0.42, radius));
	vec3 col = tint + leading * vec3(0.35, 0.28, 0.5);

	COLOR = vec4(col * tex.rgb, tex.a * mask);
}
