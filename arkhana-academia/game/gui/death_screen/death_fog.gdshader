shader_type canvas_item;

uniform vec4 tint : source_color = vec4(0.43, 0.61, 0.73, 0.42);
uniform float opacity : hint_range(0.0, 1.0) = 0.5;
uniform float drift = 0.0;

void fragment() {
	vec2 uv = UV;
	float wave_a = sin(uv.x * 9.0 + uv.y * 4.0 + TIME * 0.08 + drift);
	float wave_b = cos(uv.x * 16.0 - uv.y * 6.0 - TIME * 0.05 + drift * 0.7);
	float cloud = smoothstep(-0.15, 0.65, wave_a * 0.62 + wave_b * 0.38);
	float edge = smoothstep(0.0, 0.38, uv.y) * (1.0 - smoothstep(0.72, 1.0, uv.y));
	float alpha = cloud * edge * tint.a * opacity;
	COLOR = vec4(tint.rgb, alpha);
}
