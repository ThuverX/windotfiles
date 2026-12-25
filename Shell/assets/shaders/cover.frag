#version 440
// A picture with round corners whose lower part can melt into what is behind it.
// After a change, build it again: tools/build-shaders.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float radius;       // in pixels
    float melt;         // 0 a whole picture, 1 gone at the bottom
    vec2 size;          // in pixels
};
layout(binding = 1) uniform sampler2D source;

void main() {
    vec2 corner = abs((qt_TexCoord0 - 0.5) * size) - size * 0.5 + radius;
    float outside = length(max(corner, 0.0)) + min(max(corner.x, corner.y), 0.0) - radius;
    float shape = clamp(0.5 - outside, 0.0, 1.0);
    float left = 1.0 - melt * smoothstep(0.55, 1.0, qt_TexCoord0.y);
    fragColor = texture(source, qt_TexCoord0) * shape * left * qt_Opacity;
}
