#version 440
// One picture opens inside another, like a lens, from `origin`. `at` runs from 0 to 1.
// After a change, build it again: tools/build-shaders.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float at;
    float aspect;
    vec2 origin;
};
layout(binding = 1) uniform sampler2D from;
layout(binding = 2) uniform sampler2D to;

const float RIM = 0.16;      // how wide the bent, lighter edge is

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 square = vec2(aspect, 1.0);          // makes the circle round on a wide screen
    float ease = 1.0 - pow(1.0 - clamp(at, 0.0, 1.0), 3.0);

    vec2 away = (uv - origin) * square;
    float distance = length(away);
    float farthest = length(max(origin, 1.0 - origin) * square);
    float edge = ease * (farthest + RIM);

    float rim = smoothstep(RIM, 0.0, abs(distance - edge + RIM * 0.5)) * (1.0 - at);
    vec2 bend = normalize(away + 1e-5) / square * rim * 0.05;
    float zoom = 1.0 + 0.18 * (1.0 - ease);   // the new one settles as the lens opens

    vec3 before = texture(from, uv - bend * 0.6).rgb;
    vec3 after = texture(to, clamp(origin + (uv - origin) / zoom - bend, 0.0, 1.0)).rgb + rim * 0.10;
    float inside = smoothstep(edge, edge - 0.012, distance);
    fragColor = vec4(mix(before, after, inside), 1.0) * qt_Opacity;
}
