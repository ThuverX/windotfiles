#version 440
// A sun over hills and water, for the power menu. After a change, build it again: tools/build-shaders.sh
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float sun;          // its height: 0 on the horizon, 1 at the top
    float night;        // 0 to 1, how many stars there are
    float moon;         // 0 a sun, 1 a crescent
    float time;         // in seconds
    float aspect;
    vec4 high;          // the colour of the sky at the top
    vec4 low;           // and at the horizon
    vec4 disc;
};
const float shore = 0.66;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float hills(float x, float s) {
    return 0.5 * sin(x * 2.1 * s + 1.0 + s) + 0.3 * sin(x * 4.7 * s + 2.0 * s) + 0.12 * sin(x * 11.0 * s);
}
vec3 sky(vec2 p) {
    float h = clamp((shore - p.y) / shore, 0.0, 1.0);
    vec3 c = mix(low.rgb, high.rgb, pow(h, 0.62));
    vec2 to = vec2((p.x - 0.5) * aspect, p.y - (shore - sun * shore * 0.86));
    float d = length(to);
    float round_ = smoothstep(0.0025, -0.0025, d - 0.075);
    float bite = smoothstep(-0.0025, 0.0025, length(to - vec2(0.034, -0.022)) - 0.066);
    c += disc.rgb * (0.42 * exp(-d * 5.0) + 0.3 * exp(-d * 17.0)) * (1.0 - 0.6 * moon);
    c = mix(c, disc.rgb, round_ * mix(1.0, bite, moon));
    vec2 cell = floor(vec2(p.x * aspect, p.y) * 74.0);
    vec2 in_ = fract(vec2(p.x * aspect, p.y) * 74.0) - 0.5;
    float star = step(0.965, hash(cell)) * smoothstep(0.17, 0.0, length(in_ - 0.5 * (hash(cell + 3.0) - 0.5)));
    c += star * night * (0.55 + 0.45 * sin(time * 1.6 + 40.0 * hash(cell + 9.0))) * smoothstep(0.0, 0.35, h) * (1.0 - round_);
    float x = (p.x - 0.5) * aspect;
    float far = shore - 0.075 - 0.045 * hills(x, 1.0), near = shore - 0.02 - 0.03 * hills(x + 4.0, 1.7);
    c = mix(c, mix(low.rgb, high.rgb, 0.55) * 0.62, smoothstep(0.0, 0.002, p.y - far));
    return mix(c, mix(low.rgb, high.rgb, 0.8) * 0.3, smoothstep(0.0, 0.002, p.y - near));
}
void main() {
    vec2 p = qt_TexCoord0;
    vec3 c;
    if (p.y < shore) {
        c = sky(p);
    } else {
        float deep = (p.y - shore) / (1.0 - shore);
        float wave = sin(p.y * 260.0 / (0.35 + deep) + time * 1.7) * 0.5 + sin(p.y * 90.0 + p.x * 22.0 + time * 1.1) * 0.5;
        vec2 up = vec2(p.x + wave * 0.0055 * (0.3 + deep), shore - (p.y - shore) * 1.55 - 0.002);
        c = sky(up) * mix(0.72, 0.3, deep) + 0.02 * wave * low.rgb;
    }
    c += (hash(gl_FragCoord.xy) - 0.5) / 160.0;              // or the sky shows bands
    fragColor = vec4(c, 1.0) * qt_Opacity;
}
