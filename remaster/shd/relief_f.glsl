// shd_relief, GLSL (matches relief_f.hlsl). Uniforms: u_rl_t (texel w, texel h, bump, spec),
// u_rl_l (light dir x, y, strength, 0), u_rl_c (light colour rgb, 0).
#ifdef GL_ES
precision mediump float;
#endif
uniform sampler2D gm_BaseTexture;
uniform vec4 u_rl_t;
uniform vec4 u_rl_l;
uniform vec4 u_rl_c;
varying vec2 v_vTexcoord;
varying vec4 v_vColour;
float rl_h(vec2 uv)
{
    vec4 s = texture2D(gm_BaseTexture, uv);
    return dot(s.rgb, vec3(0.299, 0.587, 0.114)) * s.a;
}
void main()
{
    vec2 uv = v_vTexcoord;
    vec4 tx = texture2D(gm_BaseTexture, uv);
    vec4 c = v_vColour * tx;
    vec2 d = u_rl_t.xy;
    float hx = rl_h(uv - vec2(d.x, 0.0)) - rl_h(uv + vec2(d.x, 0.0));
    float hy = rl_h(uv - vec2(0.0, d.y)) - rl_h(uv + vec2(0.0, d.y));
    vec3 N = normalize(vec3(hx * u_rl_t.z, hy * u_rl_t.z, 1.0));
    vec3 L = normalize(vec3(u_rl_l.xy, 0.7));
    float k = u_rl_l.z;
    float sh = clamp(1.0 + ((dot(N, L) - L.z) * 0.65 * k), 0.72, 1.24);
    vec3 H = normalize(L + vec3(0.0, 0.0, 1.0));
    float sp = max(0.0, pow(clamp(dot(N, H), 0.0, 1.0), 24.0) - pow(H.z, 24.0)) * u_rl_t.w * k * tx.a;
    c.rgb = (c.rgb * sh) + (sp * 0.85 * u_rl_c.rgb);
    gl_FragColor = c;
}
