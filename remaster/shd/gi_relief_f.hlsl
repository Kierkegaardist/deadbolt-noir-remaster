// shd_gi_relief: subtle screen-space multi-light micro-relief + pure colored 2D GI bounce.
// s0 (_gm_BaseTexture): copy of frame (gfx_s_gi_src). s1 (_u_lightmap): blurred 1/4-res colored emitter bounce map
// (black = dark room, zero ambient floor -> preserves true noir blacks!).
// _u_params: texel w, texel h, relief strength, GI bounce strength.
// _u_ltex: lightmap texel w, h, spec strength, 0.
uniform float _gm_AlphaRefValue : register(c3);
uniform bool _gm_AlphaTestEnabled : register(c4);
uniform sampler2D _gm_BaseTexture : register(s0);
uniform sampler2D _u_lightmap : register(s1);
uniform float4 _gm_FogColour : register(c5);
uniform bool _gm_PS_FogEnabled : register(c6);
uniform float4 _u_params : register(c8);
uniform float4 _u_ltex : register(c9);
struct PS_INPUT
{
    float4 v0 : TEXCOORD0;
    float2 v1 : TEXCOORD1;
};
struct PS_OUTPUT
{
    float4 gl_Color0 : COLOR0;
};
float _lu(float3 c)
{
    return dot(c, float3(0.299, 0.587, 0.114));
}
PS_OUTPUT main(PS_INPUT input)
{
    PS_OUTPUT o;
    float2 uv = input.v1;
    float4 tx = tex2D(_gm_BaseTexture, uv);
    float3 c = input.v0.rgb * tx.rgb;
    float2 d = _u_params.xy;
    float hl = _lu(tex2D(_gm_BaseTexture, uv - float2(d.x, 0.0)).rgb);
    float hr = _lu(tex2D(_gm_BaseTexture, uv + float2(d.x, 0.0)).rgb);
    float hu = _lu(tex2D(_gm_BaseTexture, uv - float2(0.0, d.y)).rgb);
    float hd = _lu(tex2D(_gm_BaseTexture, uv + float2(0.0, d.y)).rgb);
    float2 e = _u_ltex.xy * 1.5;
    float3 lm = tex2D(_u_lightmap, uv).rgb;
    float ll = _lu(tex2D(_u_lightmap, uv - float2(e.x, 0.0)).rgb);
    float lr = _lu(tex2D(_u_lightmap, uv + float2(e.x, 0.0)).rgb);
    float lt = _lu(tex2D(_u_lightmap, uv - float2(0.0, e.y)).rgb);
    float lb = _lu(tex2D(_u_lightmap, uv + float2(0.0, e.y)).rgb);
    // Subtle micro-relief normal (clamped gently so crisp pixel art stays clean, never plastic-embossed)
    float2 hg = float2(hl - hr, hu - hd);
    float3 N = normalize(float3(hg * _u_params.z, 1.0));
    float2 g = float2(lr - ll, lb - lt);
    float2 gd = g / (length(g) + 0.025);
    float3 L = normalize(float3(gd * 0.8, 0.6));
    float lml = _lu(lm);
    float k = saturate(lml * 1.6);
    float sh = clamp(1.0 + ((dot(N, L) - L.z) * 0.45 * k), 0.86, 1.14);
    float3 H = normalize(L + float3(0.0, 0.0, 1.0));
    float sp = max(0.0, pow(saturate(dot(N, H)), 28.0) - pow(H.z, 28.0));
    sp = sp * saturate(length(hg) * 3.5) * _u_ltex.z * k;
    float3 lc = lm / (max(max(lm.r, lm.g), lm.b) + 0.05);
    float lu = _lu(c);
    // Pure colored indirect bounce proportional to surface albedo `c` (zero milky grey floor on true blacks!)
    float3 gi = lm * _u_params.w * c * (1.0 - (0.7 * lu));
    float3 r = (c * sh) + (sp * 0.65 * lc * (1.0 - (0.6 * lu))) + gi;
    o.gl_Color0 = float4(saturate(r), tx.a);
    return o;
}
