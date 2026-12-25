#version 440
// A circle of light that grows from `from` and fades, kept inside round corners.
// After a change, build it again: tools/build-shaders.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float at;           // 0 to 1
    float radius;       // of the corners, in pixels
    vec2 from;          // in pixels
    vec2 size;          // in pixels
    vec4 ink;
};

void main() {
    vec2 p = qt_TexCoord0 * size;
    vec2 corner = abs(p - size * 0.5) - size * 0.5 + radius;
    float outside = length(max(corner, 0.0)) + min(max(corner.x, corner.y), 0.0) - radius;
    float shape = clamp(0.5 - outside, 0.0, 1.0);
    float reach = length(max(from, size - from)) * 1.1 * at;
    float circle = 1.0 - smoothstep(reach - 10.0, reach + 2.0, length(p - from));
    float alpha = 0.22 * (1.0 - at * at) * circle * shape * ink.a;
    fragColor = vec4(ink.rgb * alpha, alpha) * qt_Opacity;
}
