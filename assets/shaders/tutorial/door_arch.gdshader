shader_type canvas_item;

// Keep the moving panels inside the stone arch painted on the facade.
void fragment() {
	vec2 p = (UV - vec2(0.5, 0.5)) * 256.0;
	if (length(vec2(p.x, min(p.y + 31.0, 0.0))) > 67.0 || p.y > 91.0) {
		discard;
	}
	COLOR.rgb *= vec3(1.09, 1.02, 1.21);
}
