#version 440
// Draws every pixel of a very small picture as a round dot, like the display of an old hi-fi set.
// After a change, build it again: tools/build-shaders.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float on;           // 0 to 1: how far it has lit up, from the left
    vec2 dots;          // how many across and down
    vec4 ink;
};
layout(binding = 1) uniform sampler2D source;

void main() {
    vec2 place = qt_TexCoord0 * dots;
    vec2 cell = floor(place);
    float lit = smoothstep(0.30, 0.62, texture(source, (cell + 0.5) / dots).a) * step(cell.x / dots.x, on);
    float away = length(place - cell - 0.5);
    float dot = smoothstep(0.47, 0.33, away);
    float glow = smoothstep(0.75, 0.0, away) * 0.18 * lit;
    float alpha = dot * mix(0.07, 1.0, lit) + glow * (1.0 - dot);
    fragColor = vec4(ink.rgb * alpha, alpha) * qt_Opacity;
}
