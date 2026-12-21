shader_type canvas_item;

uniform sampler2D material_mask : filter_linear, repeat_disable;
uniform sampler2D neck_mask : filter_linear, repeat_disable;
uniform sampler2D source_texture : filter_linear, repeat_disable;
uniform vec3 skin_color;
uniform vec3 eye_color;
uniform vec3 hair_color;
uniform bool original_skin = true;
uniform bool body = false;
uniform bool refine_hair_edges = false;
uniform vec2 eye_left;
uniform vec2 eye_right;
uniform vec2 image_size = vec2(512.0);
uniform float eye_scale = 1.0;

vec2 warp_eye(vec2 p, vec2 center) {
	vec2 d = (p - center) / vec2(40.0, 37.0);
	float q = dot(d, d);
	if (q >= 1.0) {
		return p;
	}
	float weight = (1.0 - q) * (1.0 - q);
	p.y = clamp(center.y + (p.y - center.y) * (1.0 + (1.0 / eye_scale - 1.0) * weight), 0.0, image_size.y - 2.0);
	return p;
}

vec4 tint_at(vec2 uv) {
	vec4 original = texture(source_texture, uv);
	vec3 mask = texture(material_mask, uv).rgb;
	float collar_correction = 0.0;
	float collar_cutout = 0.0;
	if (body) {
		vec3 neck = texture(neck_mask, uv).rgb;
		mask.r = max(mask.r, neck.r);
		collar_correction = neck.g;
		collar_cutout = neck.b;
	} else {
		// The supplied masks overlap some eye whites and omit warm lower-iris pixels.
		vec2 pixel = uv * image_size - vec2(0.5);
		vec2 left_delta = (pixel - eye_left) / vec2(40.0, 37.0);
		vec2 right_delta = (pixel - eye_right) / vec2(40.0, 37.0);
		float left_distance = dot(left_delta, left_delta);
		float right_distance = dot(right_delta, right_delta);
		vec2 center = left_distance < right_distance ? eye_left : eye_right;
		float distance_to_eye = min(left_distance, right_distance);
		if (refine_hair_edges && mask.r > 0.2 && distance_to_eye > 1.0 && original.r < 0.7) {
			vec2 step_uv = vec2(6.0) / image_size;
			float near_hair = mask.b;
			near_hair = max(near_hair, texture(material_mask, uv + vec2(step_uv.x, 0.0)).b);
			near_hair = max(near_hair, texture(material_mask, uv - vec2(step_uv.x, 0.0)).b);
			near_hair = max(near_hair, texture(material_mask, uv + vec2(0.0, step_uv.y)).b);
			near_hair = max(near_hair, texture(material_mask, uv - vec2(0.0, step_uv.y)).b);
			near_hair = max(near_hair, texture(material_mask, uv + step_uv).b);
			near_hair = max(near_hair, texture(material_mask, uv - step_uv).b);
			near_hair = max(near_hair, texture(material_mask, uv + vec2(step_uv.x, -step_uv.y)).b);
			near_hair = max(near_hair, texture(material_mask, uv + vec2(-step_uv.x, step_uv.y)).b);
			float hair_shadow = smoothstep(0.05, 0.4, near_hair) * (1.0 - smoothstep(0.10, 0.18, original.r - original.g));
			mask.r *= 1.0 - hair_shadow;
			mask.b = max(mask.b, hair_shadow);
		}
		// Isolated blue mask pixels enclosed by facial skin are jaw shadows, not hair.
		if (pixel.y > max(eye_left.y, eye_right.y) + 35.0 && mask.b > 0.0) {
			vec2 dy = vec2(0.0, 6.0 / image_size.y);
			float upper_skin = max(texture(material_mask, uv - dy).r, texture(material_mask, uv - dy * 2.0).r);
			float lower_skin = max(texture(material_mask, uv + dy).r, texture(material_mask, uv + dy * 2.0).r);
			float skin_between = min(upper_skin, lower_skin);
			mask.r = max(mask.r, mask.b * skin_between);
			mask.b *= 1.0 - skin_between;
		}
		if (distance_to_eye < 1.0) {
			float neutral = 1.0 - smoothstep(0.06, 0.14, original.r - original.g);
			float eye_region = 1.0 - smoothstep(0.70, 1.0, distance_to_eye);
			mask.r *= 1.0 - eye_region * neutral;
			if (pixel.y > center.y && pixel.y < center.y + 16.0 && abs(pixel.x - center.x) < 20.0) {
				float above = 0.0;
				for (int i = 1; i <= 8; i++) {
					above = max(above, texture(material_mask, uv - vec2(0.0, float(i) / image_size.y)).g);
				}
				float lum = dot(original.rgb, vec3(0.2126, 0.7152, 0.0722));
				float iris_detail = smoothstep(0.16, 0.25, lum) * (1.0 - smoothstep(0.76, 0.88, lum));
				float iris_neutral = 1.0 - smoothstep(0.13, 0.18, original.r - original.g);
				mask.g = max(mask.g, above * iris_detail * iris_neutral);
			}
		}
	}
	vec3 result = original.rgb;
	if (!original_skin) {
		vec3 ref_skin = vec3(244.0, 190.0, 152.0) / 255.0;
		vec3 tint = clamp(skin_color * original.rgb / ref_skin, 0.0, 1.0);
		result = mix(result, tint, mask.r);
	}
	if (!body) {
		float lum = dot(original.rgb, vec3(0.2126, 0.7152, 0.0722));
		vec3 eye_tint = clamp(eye_color * pow(max(0.02, lum / (86.0 / 255.0)), 0.88), 0.0, 1.0);
		vec3 hair_tint = clamp(hair_color * pow(max(0.02, lum / (81.0 / 255.0)), 0.96), 0.0, 1.0);
		result = mix(result, eye_tint, mask.g);
		result = mix(result, hair_tint, mask.b);
	}
	if (body && collar_correction > 0.0) {
		vec3 trim = texture(source_texture, uv + vec2(0.0, 3.0 / image_size.y)).rgb;
		result = mix(result, trim, collar_correction);
	}
	return vec4(result, original.a * (1.0 - collar_cutout));
}

void fragment() {
	if (body || eye_scale == 1.0) {
		COLOR = tint_at(UV);
	} else {
		vec2 p = UV * image_size - vec2(0.5);
		vec2 left_p = warp_eye(p, eye_left);
		vec2 right_p = warp_eye(p, eye_right);
		p = right_p != p ? right_p : left_p;
		float y = floor(p.y);
		vec2 uv0 = (vec2(p.x, y) + vec2(0.5)) / image_size;
		vec2 uv1 = uv0 + vec2(0.0, 1.0 / image_size.y);
		COLOR = mix(tint_at(uv0), tint_at(uv1), fract(p.y));
	}
}
