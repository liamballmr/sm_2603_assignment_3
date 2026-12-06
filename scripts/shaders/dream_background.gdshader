shader_type canvas_item;
render_mode unshaded;

uniform sampler2D sky_a : source_color, filter_nearest, repeat_disable;
uniform sampler2D near_a : source_color, filter_nearest, repeat_disable;
uniform sampler2D sky_b : source_color, filter_nearest, repeat_disable;
uniform sampler2D near_b : source_color, filter_nearest, repeat_disable;
uniform float blend : hint_range(0.0, 1.0) = 0.0;
uniform float play_seconds = 0.0;

vec3 over(vec3 background, vec4 foreground) {
    return mix(background, foreground.rgb, foreground.a);
}

// A small overscan margin allows the hand-cut layers to drift without wrapping a landmark.
vec2 layer_uv(vec2 uv, vec2 image_size, vec2 travel_px, float rate) {
    vec2 offset = round(vec2(sin(play_seconds * rate), sin(play_seconds * rate * 0.73)) * travel_px);
    return (uv * (image_size - 2.0 * travel_px) + travel_px + offset) / image_size;
}

void fragment() {
    vec2 dims = vec2(textureSize(near_a, 0));
    vec2 near_uv = layer_uv(SCREEN_UV, dims, vec2(6.0, 7.0), 0.22);

    vec3 a = texture(sky_a, SCREEN_UV).rgb;
    a = over(a, texture(near_a, near_uv));
    if (blend > 0.0) {
        vec3 b = texture(sky_b, SCREEN_UV).rgb;
        b = over(b, texture(near_b, near_uv));
        a = mix(a, b, blend);
    }
    COLOR = vec4(a, 1.0);
}
