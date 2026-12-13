shader_type canvas_item;
// World-space fog veil above terrain, water, provinces and rivers.
// A low-resolution mask (one cell per map cell) carries per-province
// intelligence. A 3x3 Gaussian sample and two-octave world-anchored mist give
// the veil soft, textured edges instead of province-shaped black silhouettes.

uniform sampler2D fog_mask : filter_linear, repeat_disable;
uniform vec2 grid_size = vec2(288.0, 162.0);
uniform vec2 world_size = vec2(1152.0, 648.0);
uniform vec4 fog_color : source_color = vec4(0.10, 0.14, 0.22, 1.0);
uniform float pixel_size = 4.0;

float hash21(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 texel = 1.0 / max(grid_size, vec2(1.0));
	vec2 uv = clamp(UV, vec2(0.0), vec2(1.0));
	float m = texture(fog_mask, uv).r * 4.0;
	m += texture(fog_mask, clamp(uv + vec2(texel.x, 0.0), vec2(0.0), vec2(1.0))).r * 2.0;
	m += texture(fog_mask, clamp(uv - vec2(texel.x, 0.0), vec2(0.0), vec2(1.0))).r * 2.0;
	m += texture(fog_mask, clamp(uv + vec2(0.0, texel.y), vec2(0.0), vec2(1.0))).r * 2.0;
	m += texture(fog_mask, clamp(uv - vec2(0.0, texel.y), vec2(0.0), vec2(1.0))).r * 2.0;
	m += texture(fog_mask, clamp(uv + texel, vec2(0.0), vec2(1.0))).r;
	m += texture(fog_mask, clamp(uv - texel, vec2(0.0), vec2(1.0))).r;
	m += texture(fog_mask, clamp(uv + vec2(texel.x, -texel.y), vec2(0.0), vec2(1.0))).r;
	m += texture(fog_mask, clamp(uv + vec2(-texel.x, texel.y), vec2(0.0), vec2(1.0))).r;
	m /= 16.0;
	float veil = smoothstep(0.08, 0.90, m);
	if (veil <= 0.002) {
		COLOR = vec4(0.0);
	} else {
		vec2 cell = floor(uv * world_size / max(pixel_size, 1.0));
		float haze = value_noise(cell / 7.0) * 0.65 + value_noise(cell / 2.6) * 0.35;
		float grain = fract(52.9829189 * fract(dot(cell, vec2(0.06711056, 0.00583715))));
		vec3 col = fog_color.rgb * (0.78 + haze * 0.48);
		col += vec3(0.02, 0.035, 0.055) * grain * haze;
		// A short blue-grey shelf where the veil fades in softens the frontier.
		float edge = veil * (1.0 - veil) * 4.0;
		col += vec3(0.035, 0.055, 0.085) * edge;
		COLOR = vec4(col, veil * (0.92 + 0.08 * haze));
	}
}
