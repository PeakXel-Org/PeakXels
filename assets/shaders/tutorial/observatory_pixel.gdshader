shader_type canvas_item;

// Keep the wide shot quiet and bring out masonry edges at gameplay zoom.
void fragment() {
	vec2 dx = vec2(TEXTURE_PIXEL_SIZE.x, 0.0);
	vec2 dy = vec2(0.0, TEXTURE_PIXEL_SIZE.y);
	vec3 neighbors = texture(TEXTURE, UV + dx).rgb + texture(TEXTURE, UV - dx).rgb
		+ texture(TEXTURE, UV + dy).rgb + texture(TEXTURE, UV - dy).rgb;
	vec3 sharp = clamp(COLOR.rgb + (COLOR.rgb - neighbors * 0.25) * 1.65, 0.0, 1.0);
	vec3 weights = vec3(0.299, 0.587, 0.114);
	float light = dot(sharp, weights);
	float shade = floor(light * 12.0 + 0.5) / 12.0;
	vec3 ink = mix(vec3(0.028, 0.023, 0.05), sharp * shade / max(light, 0.001), step(0.06, light));
	float zoom = TEXTURE_PIXEL_SIZE.x / max(fwidth(UV.x), 0.000001);
	COLOR.rgb = mix(COLOR.rgb, ink, smoothstep(0.7, 2.0, zoom) * 0.82);
}
