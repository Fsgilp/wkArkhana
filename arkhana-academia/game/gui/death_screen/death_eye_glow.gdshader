shader_type canvas_item;

uniform vec4 glow_color : source_color = vec4(0.48, 0.75, 1.0, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.32;

void fragment() {
	float distance_from_center = length((UV - vec2(0.5)) * vec2(1.0, 1.2));
	float glow = 1.0 - smoothstep(0.04, 0.52, distance_from_center);
	COLOR = vec4(glow_color.rgb, glow * intensity);
}
