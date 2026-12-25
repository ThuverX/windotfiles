#version 440
// The line of a song: a wave up to `value`, flat after it, with a knob on the place where it is.
// After a change, build it again: tools/build-shaders.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float value;        // 0 to 1
    float wave;         // 0 flat, 1 waving
    float knob;         // 0 small, 1 under the pointer
    float phase;
    vec2 size;          // in pixels
    vec4 ink;
};

const float EDGE = 6.0;      // room for the knob at both ends
const float LENGTH = 0.21;   // of a wave: radians per pixel

float line(float distance, float thick) {
    return clamp(thick * 0.5 + 0.5 - distance, 0.0, 1.0);
}

void main() {
    vec2 p = vec2(qt_TexCoord0.x * size.x, (qt_TexCoord0.y - 0.5) * size.y);
    float now = mix(EDGE, size.x - EDGE, value);

    // The wave dies down towards the knob, so the two meet in the middle.
    float high = 3.0 * wave * smoothstep(0.0, 18.0, now - p.x) * smoothstep(0.0, 14.0, p.x);
    float angle = p.x * LENGTH - phase;
    float slope = high * LENGTH * cos(angle);
    float played = line(abs(p.y - high * sin(angle)) / sqrt(1.0 + slope * slope), 3.0);
    played *= clamp(p.x - 0.5, 0.0, 1.0) * step(p.x, now);

    float rest = line(abs(p.y), 3.0) * smoothstep(now, now + 1.0, p.x) * clamp(size.x - p.x - 0.5, 0.0, 1.0);
    float dot = clamp(mix(3.5, 6.0, knob) + 0.5 - length(p - vec2(now, 0.0)), 0.0, 1.0);

    float alpha = max(max(played, dot), rest * 0.28) * ink.a;
    fragColor = vec4(ink.rgb * alpha, alpha) * qt_Opacity;
}
