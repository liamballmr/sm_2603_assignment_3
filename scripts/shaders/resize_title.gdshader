shader_type canvas_item;
render_mode unshaded;
uniform sampler2D backdrop : source_color, filter_nearest;
uniform float bed_scale = 0.3;

bool in_bed(vec2 p) {
    return p.x >= 0.315 && p.x <= 0.705 && p.y >= 0.34 && p.y <= 0.81;
}
void fragment() {
    vec4 original = texture(TEXTURE, UV);
    vec4 background = texture(backdrop, UV);
    vec4 result = (in_bed(UV) || UV.y >= 0.81) ? background : original;
    vec2 pivot = vec2(831.5 / 1672.0, 532.0 / 941.0);
    vec2 source_uv = pivot + (UV - pivot) / bed_scale;
    if (in_bed(source_uv)) {
        vec4 source = texture(TEXTURE, source_uv);
        vec3 source_background = texture(backdrop, source_uv).rgb;
        float difference = length(source.rgb - source_background);
        float coverage = smoothstep(0.06, 0.14, difference);
        result.rgb = mix(result.rgb, source.rgb, coverage);
    }
    COLOR = result;
}
