shader_type canvas_item;

uniform sampler2D eye_mask : filter_nearest, repeat_disable;
uniform bool has_eye_mask = false;
uniform vec4 outline_color : source_color = vec4(0.95, 0.035, 0.09, 1.0);
uniform vec4 eye_dark_color : source_color = vec4(0.34, 0.005, 0.025, 1.0);
uniform vec4 eye_bright_color : source_color = vec4(1.0, 0.12, 0.25, 1.0);
uniform float outline_width_px = 1.0;
uniform float eye_glow_strength = 0.62;

void fragment() {
	vec4 sprite_pixel = texture(TEXTURE, UV);
	vec2 texel = TEXTURE_PIXEL_SIZE;

	float adjacent_sprite_alpha = 0.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			if (x == 0 && y == 0) {
				continue;
			}
			vec2 offset = vec2(float(x), float(y)) * texel * outline_width_px;
			adjacent_sprite_alpha = max(
				adjacent_sprite_alpha,
				texture(TEXTURE, UV + offset).a
			);
		}
	}

	float eye_coverage = 0.0;
	float eye_luminance = 0.0;
	float eye_halo = 0.0;
	if (has_eye_mask) {
		vec4 mask_pixel = texture(eye_mask, UV);
		eye_coverage = mask_pixel.a;
		eye_luminance = dot(mask_pixel.rgb, vec3(0.299, 0.587, 0.114));

		for (int x = -3; x <= 3; x++) {
			for (int y = -3; y <= 3; y++) {
				float distance_in_pixels = length(vec2(float(x), float(y)));
				if (distance_in_pixels < 0.5 || distance_in_pixels > 3.0) {
					continue;
				}
				vec2 offset = vec2(float(x), float(y)) * texel;
				float nearby_eye = texture(eye_mask, UV + offset).a;
				float falloff = 1.0 - (distance_in_pixels / 3.2);
				eye_halo = max(eye_halo, nearby_eye * falloff);
			}
		}
	}

	if (sprite_pixel.a > 0.01) {
		vec3 pixel_color = sprite_pixel.rgb;
		if (eye_coverage > 0.01) {
			pixel_color = mix(eye_dark_color.rgb, eye_bright_color.rgb, clamp(eye_luminance, 0.0, 1.0));
		}
		COLOR = vec4(pixel_color, sprite_pixel.a);
	} else if (eye_halo > 0.01) {
		COLOR = vec4(eye_bright_color.rgb, eye_halo * eye_glow_strength);
	} else if (adjacent_sprite_alpha > 0.01) {
		COLOR = outline_color;
	} else {
		discard;
	}
}
