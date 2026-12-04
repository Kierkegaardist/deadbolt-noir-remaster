varying vec2 v_vTexcoord;
varying vec4 v_vColour;
uniform sampler2D u_lightmap;
uniform vec4 u_params;
uniform vec4 u_ltex;
float _lu(vec3 c)
{
    return dot(c, vec3(0.299, 0.587, 0.114));
}
void main()
{
    vec2 uv = v_vTexcoord;
    vec4 tx = texture2D(gm_BaseTexture, uv);
    vec3 c = v_vColour.rgb * tx.rgb;
    vec2 d = u_params.xy;
    float hl = _lu(texture2D(gm_BaseTexture, uv - vec2(d.x, 0.0)).rgb);
    float hr = _lu(texture2D(gm_BaseTexture, uv + vec2(d.x, 0.0)).rgb);
    float hu = _lu(texture2D(gm_BaseTexture, uv - vec2(0.0, d.y)).rgb);
    float hd = _lu(texture2D(gm_BaseTexture, uv + vec2(0.0, d.y)).rgb);
    vec2 e = u_ltex.xy * 1.5;
    vec3 lm = texture2D(u_lightmap, uv).rgb;
    float ll = _lu(texture2D(u_lightmap, uv - vec2(e.x, 0.0)).rgb);
    float lr = _lu(texture2D(u_lightmap, uv + vec2(e.x, 0.0)).rgb);
    float lt = _lu(texture2D(u_lightmap, uv - vec2(0.0, e.y)).rgb);
    float lb = _lu(texture2D(u_lightmap, uv + vec2(0.0, e.y)).rgb);
    vec2 hg = vec2(hl - hr, hu - hd);
    vec3 N = normalize(vec3(hg * u_params.z, 1.0));
    vec2 g = vec2(lr - ll, lb - lt);
    vec2 gd = g / (length(g) + 0.025);
    vec3 L = normalize(vec3(gd * 0.8, 0.6));
    float lml = _lu(lm);
    float k = clamp(lml * 1.6, 0.0, 1.0);
    float sh = clamp(1.0 + ((dot(N, L) - L.z) * 0.45 * k), 0.86, 1.14);
    vec3 H = normalize(L + vec3(0.0, 0.0, 1.0));
    float sp = max(0.0, pow(clamp(dot(N, H), 0.0, 1.0), 28.0) - pow(H.z, 28.0));
    sp = sp * clamp(length(hg) * 3.5, 0.0, 1.0) * u_ltex.z * k;
    vec3 lc = lm / (max(max(lm.r, lm.g), lm.b) + 0.05);
    float lu = _lu(c);
    vec3 gi = lm * u_params.w * c * (1.0 - (0.7 * lu));
    vec3 r = (c * sh) + (sp * 0.65 * lc * (1.0 - (0.6 * lu))) + gi;
    gl_FragColor = vec4(clamp(r, 0.0, 1.0), tx.a);
}
