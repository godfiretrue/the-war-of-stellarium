shader_type canvas_item;
// A single additive white flare at the centre of the mark. The broad term is
// the halo and the tight term is the hot core; intensity is driven from code
// so the pulse can be shorter than the whole flare window.
render_mode blend_add;

uniform float intensity : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 from_centre = UV - vec2(0.5);
	float radius = length(from_centre) * 2.0;
	float glow = exp(-radius * radius * 6.0);
	float core = exp(-radius * radius * 40.0);
	float alpha = (glow * 0.55 + core) * intensity;
	COLOR = vec4(vec3(1.0), alpha);
}
