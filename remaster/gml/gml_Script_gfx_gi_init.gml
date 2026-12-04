// Noir Remaster: shd_gi_relief (multi-light relief + 2D coloured bounce light, gfx_gi_draw).
// Call ONCE, right after gfx_init(). global.gfx_shd_gi = 1 when the shader compiled and its uniforms and lightmap
// sampler resolved; gfx_gi_draw does nothing otherwise.
global.gfx_gi_on = 1;
global.gfx_shd_gi = 0;
global.gfx_shd_gi_p = -1;
global.gfx_shd_gi_l = -1;
global.gfx_shd_gi_s = -1;
if (shaders_are_supported())
{
    if (shader_is_compiled(shd_gi_relief))
    {
        // the runner may keep or drop the HLSL leading underscore: try both
        global.gfx_shd_gi_p = shader_get_uniform(shd_gi_relief, "u_params");
        if (global.gfx_shd_gi_p < 0) global.gfx_shd_gi_p = shader_get_uniform(shd_gi_relief, "_u_params");
        global.gfx_shd_gi_l = shader_get_uniform(shd_gi_relief, "u_ltex");
        if (global.gfx_shd_gi_l < 0) global.gfx_shd_gi_l = shader_get_uniform(shd_gi_relief, "_u_ltex");
        global.gfx_shd_gi_s = shader_get_sampler_index(shd_gi_relief, "u_lightmap");
        if (global.gfx_shd_gi_s < 0) global.gfx_shd_gi_s = shader_get_sampler_index(shd_gi_relief, "_u_lightmap");
        if (global.gfx_shd_gi_p >= 0 && global.gfx_shd_gi_l >= 0 && global.gfx_shd_gi_s >= 0)
            global.gfx_shd_gi = 1;
    }
}
// tuning (tuning knobs): gentle micro-relief, clean colored GI bounce, subtle edge glint
global.gfx_gi_relief = 0.65;
global.gfx_gi_str = 0.24;
global.gfx_gi_spec = 0.14;
// the lighting surface's ambient (oLighting clears to it); taken out so only real light bounces.
// A mode with its own ambient sets this each frame before gfx_gi_draw.
global.gfx_gi_amb = c_dkgray;
// surfaces (made on first use, freed by gfx_gi_free)
global.gfx_s_gi = -1;
global.gfx_s_gi_b = -1;
global.gfx_s_gi_src = -1;
// per-frame emitter queue (gfx_gi_light_add), drained by gfx_gi_draw
global.gfx_gi_max = 48;
global.gfx_gi_n = 0;
for (var k = 0; k < global.gfx_gi_max; k++)
{
    global.gfx_gi_x[k] = 0;
    global.gfx_gi_y[k] = 0;
    global.gfx_gi_r[k] = 0;
    global.gfx_gi_c[k] = c_black;
    global.gfx_gi_a[k] = 0;
}
