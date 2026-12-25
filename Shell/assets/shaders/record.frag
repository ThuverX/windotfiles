#version 440
// A record seen from above: grooves, light that stays where it is while the record turns, and the
// cover as its label.
// After a change, build it again: tools/build-shaders.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float angle;        // in radians
    float pixel;        // the size of one, in texture coordinates
};
layout(binding = 1) uniform sampler2D source;

const float LABEL = 0.17;
const float HOLE = 0.012;

float inside(float radius, float r) {
    return clamp((radius - r) / pixel + 0.5, 0.0, 1.0);
}

void main() {
    vec2 p = qt_TexCoord0 - 0.5;
    float r = length(p);
    float around = atan(p.y, p.x);

    // Grooves catch the light in two opposite wedges.
    float groove = 0.5 + 0.5 * sin(r * 720.0);
    float gap = smoothstep(0.004, 0.0, abs(r - 0.29)) + smoothstep(0.004, 0.0, abs(r - 0.39));
    float light = pow(abs(cos(around + 0.75)), 14.0) + 0.45 * pow(abs(cos(around - 0.55)), 26.0);
    // A little dust and warp, so you can see it turn
    float warp = 0.5 + 0.5 * sin((around - angle) * 3.0 + r * 9.0);
    vec3 color = vec3(0.045) + 0.02 * groove + light * (0.13 + 0.07 * groove + 0.09 * warp) - gap * 0.03;

    float s = sin(-angle), c = cos(-angle);
    vec2 turned = vec2(c * p.x - s * p.y, s * p.x + c * p.y);
    vec4 cover = texture(source, turned / (2.0 * LABEL) + 0.5);
    vec3 label = cover.rgb + (1.0 - cover.a) * mix(vec3(0.62, 0.20, 0.15), vec3(0.80, 0.72, 0.58), step(turned.y, 0.0));
    color = mix(color, vec3(0.02), inside(LABEL + 0.008, r));
    color = mix(color, label, inside(LABEL, r));
    color = mix(color, vec3(0.0), inside(HOLE, r));

    float alpha = inside(0.5 - pixel, r);
    fragColor = vec4(max(color, 0.0) * alpha, alpha) * qt_Opacity;
}
