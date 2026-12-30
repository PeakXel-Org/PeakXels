shader_type canvas_item;

// TileMapLayer renders separate quadrants. Use one grid across the entire floor.
uniform vec2 floor_origin;
uniform float floor_scale = 1.5;
varying vec2 floor_pixel;

void vertex() {
	floor_pixel = ((MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy - floor_origin) / floor_scale;
}

float grain(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	// Offset the joints by half a tile so borders never cut a stud in half.
	vec2 p = floor(floor_pixel) + 8.5;
	vec2 slab = floor(p / 32.0);
	vec2 edge = mod(p, 32.0);
	vec2 corner = abs(edge - 16.0);
	float bevel = max(corner.x, corner.y);
	vec2 d = 16.0 - corner;
	float diamond = d.x + d.y;
	// Let the stone from the interior atlas show through the blue slate.
	float texture_light = dot(COLOR.rgb, vec3(0.30, 0.55, 0.15));
	float value = 0.68 + 0.27 * grain(slab) + 0.09 * grain(p);
	vec3 rock = vec3(0.18, 0.23, 0.32) * value + (texture_light - 0.2) * 0.30;
	if (bevel > 15.0 || diamond <= 5.0) {
		rock = vec3(0.048, 0.065, 0.107);
	} else if (bevel > 14.0 || diamond == 6.0) {
		rock *= edge.x + edge.y < 32.0 ? 1.28 : 0.68;
	}
	if (diamond <= 4.0) {
		bool brass = mod(floor((p.x + 16.0) / 32.0) + floor((p.y + 16.0) / 32.0), 2.0) == 0.0;
		vec3 metal = brass ? vec3(0.61, 0.46, 0.26) : vec3(0.25, 0.31, 0.39);
		rock = diamond == 4.0 ? metal : vec3(0.09, 0.12, 0.19);
		if (diamond == 1.0) {
			rock = metal * 1.26;
		}
	}
	COLOR.rgb = rock;
}
