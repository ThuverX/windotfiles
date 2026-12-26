#version 440
// The symbol of the power menu: a disc, a lock, a moon, a door, an arrow going round or a power sign, flowing from
// one into the next. After a change, build it again: tools/build-shaders.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float from;         // which shape, 0 to 5
    float to;
    float at;           // 0 the first, 1 the second
    float turn;         // of the arrow, in radians
    float pixel;        // how large one is
    vec4 ink;
};

float box(vec2 p, vec2 half_, float r) {
    vec2 q = abs(p) - half_ + r;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}
float line(vec2 p, vec2 a, vec2 b, float r) {
    vec2 pa = p - a, ba = b - a;
    return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0)) - r;
}
// A ring, open for `gap` radians on each side of the top
float ring(vec2 p, float radius, float gap, float r) {
    float angle = atan(p.x, -p.y);
    if (abs(angle) < gap) {
        vec2 end = vec2(sin(gap), -cos(gap)) * radius;
        return min(length(p - end), length(p - end * vec2(-1.0, 1.0))) - r;
    }
    return abs(length(p) - radius) - r;
}
float shape(int which, vec2 p) {
    if (which == 1) {
        float body = box(p - vec2(0.0, 0.28), vec2(0.5, 0.38), 0.1);
        float bow = p.y < -0.12 ? abs(length(p - vec2(0.0, -0.12)) - 0.31) - 0.075 : max(abs(abs(p.x) - 0.31) - 0.075, p.y - 0.1);
        return max(min(body, bow), 0.1 - length(p - vec2(0.0, 0.26)));
    }
    if (which == 2)
        return max(length(p) - 0.72, 0.6 - length(p - vec2(0.36, -0.24)));
    if (which == 3) {
        float door = abs(box(p + vec2(0.22, 0.0), vec2(0.42, 0.62), 0.12)) - 0.065;
        door = max(door, -box(p - vec2(0.25, 0.0), vec2(0.2, 0.3), 0.0));
        float arrow = min(line(p, vec2(-0.12, 0.0), vec2(0.74, 0.0), 0.065), min(line(p, vec2(0.74, 0.0), vec2(0.5, -0.24), 0.065), line(p, vec2(0.74, 0.0), vec2(0.5, 0.24), 0.065)));
        return min(door, arrow);
    }
    if (which == 4) {
        vec2 q = mat2(cos(turn), sin(turn), -sin(turn), cos(turn)) * p;
        vec2 end = vec2(sin(0.5), -cos(0.5)) * -0.6 * vec2(1.0, -1.0);
        return min(ring(q, 0.6, 0.5, 0.075), min(line(q, end, end + vec2(-0.02, -0.32), 0.075), line(q, end, end + vec2(-0.32, 0.03), 0.075)));
    }
    if (which == 5)
        return min(ring(p, 0.62, 0.55, 0.075), line(p, vec2(0.0, -0.78), vec2(0.0, -0.1), 0.075));
    return length(p) - 0.5;
}
void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * 3.2;
    float d = mix(shape(int(from + 0.5), p), shape(int(to + 0.5), p), at);
    float solid = clamp(0.5 - d / pixel, 0.0, 1.0);
    float edge = 1.0 - smoothstep(0.7, 1.55, length(p));      // nothing may reach the end of the square
    float glow = 0.34 * exp(-max(d, 0.0) * 3.4) * edge;
    float a = max(solid, glow) * ink.a;
    fragColor = vec4(mix(ink.rgb, vec3(1.0), 0.18 * solid) * a, a) * qt_Opacity;
}
