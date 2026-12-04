// shd_distort, GLSL (matches distort_f.hlsl). Uniforms: u_ds_a (mode, time s, amplitude px, 0),
// u_ds_b (uv per px x, y, uv extent u, v). Modes: 0 water reflection, 1 heat shimmer, 2 lens raindrop.
#ifdef GL_ES
precision mediump float;
#endif
uniform sampler2D gm_BaseTexture;
uniform vec4 u_ds_a;
uniform vec4 u_ds_b;
varying vec2 v_vTexcoord;
varying vec4 v_vColour;
vec4 ds_wv(vec4 a)
{
    vec4 f = (abs(fract(a * 0.15915494) - 0.5) * 4.0) - 1.0;
    return f * (1.5 - (0.5 * f * f));
}
void main()
{
    vec2 uv = v_vTexcoord;
    float md = u_ds_a.x;
    float t = u_ds_a.y;
    float amp = u_ds_a.z;
    float w0 = 1.0 - step(0.5, md);
    float w2 = step(1.5, md);
    float w1 = 1.0 - w0 - w2;
    vec2 px = uv / u_ds_b.xy;
    float dep = v_vColour.r;
    vec2 L = (v_vColour.rg * 2.0) - 1.0;
    float r = length(L);
    float msk = clamp(1.0 - r, 0.0, 1.0);
    msk = msk * msk * (3.0 - (2.0 * msk));
    vec4 wa = ds_wv(vec4((px.y * 0.42) + (t * 2.7), (px.y * 1.13) - (t * 4.1) + (px.x * 0.02), (px.x * 0.07) + (t * 1.9), (px.y * 0.31) + (t * 7.0) + (L.x * 2.0)));
    float wb = ds_wv(vec4((px.x * 0.23) + (px.y * 0.11) + (t * 5.3))).x;
    vec2 o0 = vec2(wa.x + (0.5 * wa.y), 0.3 * wa.z) * amp * (0.25 + dep);
    vec2 o1 = vec2(wa.w, 0.6 * wb) * amp * v_vColour.b * msk;
    vec2 o2 = -L * sqrt(clamp(1.0 - (r * r), 0.0, 1.0)) * amp * v_vColour.b;
    vec2 off = (o0 * w0) + (o1 * w1) + (o2 * w2);
    vec4 s = texture2D(gm_BaseTexture, clamp(uv + (off * u_ds_b.xy), vec2(0.0, 0.0), u_ds_b.zw));
    float rim = clamp(1.0 - (abs(r - 0.82) * 7.0), 0.0, 1.0);
    vec2 gq = L + vec2(0.38, 0.42);
    float gl = exp(-dot(gq, gq) * 34.0);
    vec3 c2 = (s.rgb * (0.92 + (0.12 * (1.0 - r)))) + (((rim * 0.025) + (gl * 0.14)) * vec3(0.85, 0.92, 1.0));
    gl_FragColor = vec4(mix(s.rgb, c2, w2), v_vColour.a * ((w0 * (1.0 - (0.65 * dep))) + (w1 * msk) + (w2 * 0.65 * (1.0 - smoothstep(0.65, 1.0, r)))));
}
