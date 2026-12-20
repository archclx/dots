#version 300 es
precision mediump float;

in vec2 v_texcoord;
uniform sampler2D tex;
out vec4 fragColor;

void main() {
    vec4 pixColor = texture(tex, v_texcoord);
    vec3 warm = vec3(
        pixColor.r * 1.02,
        pixColor.g * 0.94,
        pixColor.b * 0.78
    );
    fragColor = vec4(clamp(warm, 0.0, 1.0), pixColor.a);
}
