shader_type canvas_item;

uniform sampler2D grass : source_color, repeat_enable, filter_nearest;
varying vec2 world_position;

void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 4375.5453);
}

float patch_noise(vec2 p) {
    vec2 cell = floor(p);
    vec2 f = smoothstep(vec2(0.0), vec2(1.0), fract(p));
    return mix(mix(hash(cell), hash(cell + vec2(1, 0)), f.x),
               mix(hash(cell + vec2(0, 1)), hash(cell + vec2(1, 1)), f.x), f.y);
}

void fragment() {
    // The first four rows of the 256 x 80 trail atlas hold the path tiles.
    if (textureSize(TEXTURE, 0) == ivec2(256, 80) && UV.y < 0.8) {
        vec2 p = floor(world_position);
        float growth = 0.68 * patch_noise(p / vec2(21.0, 32.0))
                     + 0.24 * patch_noise(p / 5.0) + 0.08 * hash(p);
        float cover = smoothstep(0.34, 0.49, growth);
        COLOR.rgb = mix(COLOR.rgb, texture(grass, (p + 0.5) / 16.0).rgb, cover);
    }
}
