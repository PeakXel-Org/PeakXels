shader_type canvas_item;
render_mode unshaded;

void fragment() {
    vec3 source = COLOR.rgb;
    float warmth = smoothstep(0.005, 0.10, source.r - source.b);
    float value = dot(source, vec3(0.2126, 0.7152, 0.0722));
    vec3 patina = value * vec3(0.64, 0.69, 0.75);
    COLOR.rgb = mix(source * 0.89, patina, warmth);
}
