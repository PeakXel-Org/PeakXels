shader_type canvas_item;
render_mode unshaded;

uniform vec2 wind = vec2(7.0, 2.5);
uniform float opacity : hint_range(0.0, 0.6) = 0.30;
varying vec2 world_position;

void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(41.3, 289.1))) * 4375.5453);
}

float noise_at(vec2 p) {
    vec2 i = floor(p);
    vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x),
               mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
    vec2 p = (world_position - wind * TIME) / vec2(220.0, 154.0);
    float cloud = noise_at(p) * 0.68 + noise_at(p * 2.1 + 7.0) * 0.24
                + noise_at(p * 4.3 - 2.0) * 0.08;
    COLOR = vec4(0.035, 0.055, 0.10, opacity * smoothstep(0.34, 0.68, cloud));
}
