// shd_distort: draws a grabbed copy of the scene back with refraction. Vertex shader: shd_desat's.
// _u_ds_a: mode, time (s), amplitude (view px), 0.
// _u_ds_b: uv per view px x, y; uv extent of the grab texture u, v (clamp).
// Mode 0, water reflection: a vertically flipped quad; v0.r = depth below the waterline (0..1), v0.a = alpha.
// Mode 1, heat shimmer: a quad; v0.rg = place in the patch (0..1), v0.b = strength, v0.a = alpha.
// Mode 2, lens raindrop: a quad; v0.rg = place in the drop (0..1), v0.b = drop size, v0.a = alpha.
// One texture read, modes mixed by weights: no dynamic branches (D3DX9_43 refuses tex2D inside them: X6077).
uniform float _gm_AlphaRefValue : register(c3);
uniform bool _gm_AlphaTestEnabled : register(c4);
uniform sampler2D _gm_BaseTexture : register(s0);
uniform float4 _gm_FogColour : register(c5);
uniform bool _gm_PS_FogEnabled : register(c6);
uniform float4 _u_ds_a : register(c8);
uniform float4 _u_ds_b : register(c9);
struct PS_INPUT
{
    float4 v0 : TEXCOORD0;
    float2 v1 : TEXCOORD1;
};
struct PS_OUTPUT
{
    float4 gl_Color0 : COLOR0;
};
// a cheap smooth wave, -1..1, period 2 pi
float4 _wv(float4 a)
{
    float4 f = (abs(frac(a * 0.15915494) - 0.5) * 4.0) - 1.0;
    return f * (1.5 - (0.5 * f * f));
}
PS_OUTPUT main(PS_INPUT input)
{
    PS_OUTPUT o;
    float2 uv = input.v1;
    float md = _u_ds_a.x;
    float t = _u_ds_a.y;
    float amp = _u_ds_a.z;
    float w0 = 1.0 - step(0.5, md);
    float w2 = step(1.5, md);
    float w1 = 1.0 - w0 - w2;
    float2 px = uv / _u_ds_b.xy;
    float dep = input.v0.r;
    // the place in the patch (modes 1 and 2), -1..1
    float2 L = (input.v0.rg * 2.0) - 1.0;
    float r = length(L);
    float msk = saturate(1.0 - r);
    msk = msk * msk * (3.0 - (2.0 * msk));
    // five waves in two vector ops (sin would cost ps_2_0 its whole budget)
    float4 wa = _wv(float4((px.y * 0.42) + (t * 2.7), (px.y * 1.13) - (t * 4.1) + (px.x * 0.02), (px.x * 0.07) + (t * 1.9), (px.y * 0.31) + (t * 7.0) + (L.x * 2.0)));
    float wb = _wv(((px.x * 0.23) + (px.y * 0.11) + (t * 5.3)).xxxx).x;
    // 0: water, swaying more the deeper below the line
    float2 o0 = float2(wa.x + (0.5 * wa.y), 0.3 * wa.z) * amp * (0.25 + dep);
    // 1: heat rising (the phase runs down the rows, so the waves climb)
    float2 o1 = float2(wa.w, 0.6 * wb) * amp * input.v0.b * msk;
    // 2: a drop is a small lens: the scene behind it shows flipped
    float2 o2 = -L * sqrt(saturate(1.0 - (r * r))) * amp * input.v0.b;
    float2 off = (o0 * w0) + (o1 * w1) + (o2 * w2);
    float4 s = tex2D(_gm_BaseTexture, clamp(uv + (off * _u_ds_b.xy), float2(0.0, 0.0), _u_ds_b.zw));
    // subtle moisture bead on glass (soft edge, faint specular — never loud soap-bubble rings)
    float rim = saturate(1.0 - (abs(r - 0.82) * 7.0));
    float2 gq = L + float2(0.38, 0.42);
    float gl = exp(-dot(gq, gq) * 34.0);
    float3 c2 = (s.rgb * (0.92 + (0.12 * (1.0 - r)))) + (((rim * 0.025) + (gl * 0.14)) * float3(0.85, 0.92, 1.0));
    float4 c;
    c.rgb = lerp(s.rgb, c2, w2);
    c.a = input.v0.a * ((w0 * (1.0 - (0.65 * dep))) + (w1 * msk) + (w2 * 0.65 * (1.0 - smoothstep(0.65, 1.0, r))));
    o.gl_Color0 = c;
    return o;
}
