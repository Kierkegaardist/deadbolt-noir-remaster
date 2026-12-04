// shd_relief: sprites get relief from their own luminance (used as a height map), lit by the
// strongest nearby light (gfx_shade_light), plus a Blinn highlight on the slopes that face it.
// Vertex shader: shd_desat's (v0 = colour, v1 = texcoord), so build.csx clones it like shd_noir.
// _u_rl_t: texel w, texel h, bump depth, spec strength (0..1).
// _u_rl_l: light dir x, y (screen space, y down), light strength (0..1), 0.
// _u_rl_c: light colour rgb (0..1), 0.
// No dynamic branches around tex2D (D3DX9_43, the runner's compiler, refuses them: X6077); fits ps_2_0.
uniform float _gm_AlphaRefValue : register(c3);
uniform bool _gm_AlphaTestEnabled : register(c4);
uniform sampler2D _gm_BaseTexture : register(s0);
uniform float4 _gm_FogColour : register(c5);
uniform bool _gm_PS_FogEnabled : register(c6);
uniform float4 _u_rl_t : register(c8);
uniform float4 _u_rl_l : register(c9);
uniform float4 _u_rl_c : register(c10);
struct PS_INPUT
{
    float4 v0 : TEXCOORD0;
    float2 v1 : TEXCOORD1;
};
struct PS_OUTPUT
{
    float4 gl_Color0 : COLOR0;
};
// height: luminance times alpha, so a sprite's outline reads as a bevel
float _h(float2 uv)
{
    float4 s = tex2D(_gm_BaseTexture, uv);
    return dot(s.rgb, float3(0.299, 0.587, 0.114)) * s.a;
}
PS_OUTPUT main(PS_INPUT input)
{
    PS_OUTPUT o;
    float2 uv = input.v1;
    float4 tx = tex2D(_gm_BaseTexture, uv);
    float4 c = input.v0 * tx;
    float2 d = _u_rl_t.xy;
    float hx = _h(uv - float2(d.x, 0.0)) - _h(uv + float2(d.x, 0.0));
    float hy = _h(uv - float2(0.0, d.y)) - _h(uv + float2(0.0, d.y));
    float3 N = normalize(float3(hx * _u_rl_t.z, hy * _u_rl_t.z, 1.0));
    float3 L = normalize(float3(_u_rl_l.xy, 0.7));
    float k = _u_rl_l.z;
    // relief: gentle bevel shading keeping crisp pixel art intact
    float sh = clamp(1.0 + ((dot(N, L) - L.z) * 0.65 * k), 0.72, 1.24);
    // highlight: subtle specular sheen on lit slopes
    float3 H = normalize(L + float3(0.0, 0.0, 1.0));
    float sp = max(0.0, pow(saturate(dot(N, H)), 24.0) - pow(H.z, 24.0)) * _u_rl_t.w * k * tx.a;
    c.rgb = (c.rgb * sh) + (sp * 0.85 * _u_rl_c.rgb);
    o.gl_Color0 = c;
    return o;
}
