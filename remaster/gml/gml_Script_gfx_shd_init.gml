// Noir Remaster shader pipeline: shd_relief / shd_distort handles, surfaces and effect pools.
// Call ONCE, right after gfx_init(). Every effect checks global.gfx_shd_relief / global.gfx_shd_distort (1 = the
// shader compiled at load and its uniforms resolved) and does nothing otherwise.
global.gfx_shd_relief = 0;
global.gfx_shd_distort = 0;
global.gfx_shd_rl_t = -1;
global.gfx_shd_rl_l = -1;
global.gfx_shd_rl_c = -1;
global.gfx_shd_ds_a = -1;
global.gfx_shd_ds_b = -1;
if (shaders_are_supported())
{
    if (shader_is_compiled(shd_relief))
    {
        // the runner may keep or drop the HLSL leading underscore: try both
        global.gfx_shd_rl_t = shader_get_uniform(shd_relief, "u_rl_t");
        if (global.gfx_shd_rl_t < 0) global.gfx_shd_rl_t = shader_get_uniform(shd_relief, "_u_rl_t");
        global.gfx_shd_rl_l = shader_get_uniform(shd_relief, "u_rl_l");
        if (global.gfx_shd_rl_l < 0) global.gfx_shd_rl_l = shader_get_uniform(shd_relief, "_u_rl_l");
        global.gfx_shd_rl_c = shader_get_uniform(shd_relief, "u_rl_c");
        if (global.gfx_shd_rl_c < 0) global.gfx_shd_rl_c = shader_get_uniform(shd_relief, "_u_rl_c");
        if (global.gfx_shd_rl_t >= 0 && global.gfx_shd_rl_l >= 0 && global.gfx_shd_rl_c >= 0)
            global.gfx_shd_relief = 1;
    }
    if (shader_is_compiled(shd_distort))
    {
        global.gfx_shd_ds_a = shader_get_uniform(shd_distort, "u_ds_a");
        if (global.gfx_shd_ds_a < 0) global.gfx_shd_ds_a = shader_get_uniform(shd_distort, "_u_ds_a");
        global.gfx_shd_ds_b = shader_get_uniform(shd_distort, "u_ds_b");
        if (global.gfx_shd_ds_b < 0) global.gfx_shd_ds_b = shader_get_uniform(shd_distort, "_u_ds_b");
        if (global.gfx_shd_ds_a >= 0 && global.gfx_shd_ds_b >= 0)
            global.gfx_shd_distort = 1;
    }
}
// surfaces (made on first use, freed by gfx_shd_free)
global.gfx_s_refl = -1;
global.gfx_s_grab = -1;
// raindrop ripple rings on the harbour water
global.gfx_shd_rp_max = 14;
global.gfx_shd_rp_i = 0;
for (var k = 0; k < global.gfx_shd_rp_max; k++)
{
    global.gfx_shd_rp_x[k] = 0;
    global.gfx_shd_rp_y[k] = 0;
    global.gfx_shd_rp_t[k] = 0;
    global.gfx_shd_rp_tm[k] = 0;
}
// raindrops on the camera lens (view-locked), and how wet the lens is (0..1)
global.gfx_shd_wet = 0;
global.gfx_shd_dr_max = 16;
global.gfx_shd_dr_i = 0;
for (var k2 = 0; k2 < global.gfx_shd_dr_max; k2++)
{
    global.gfx_shd_dr_x[k2] = 0;
    global.gfx_shd_dr_y[k2] = 0;
    global.gfx_shd_dr_s[k2] = 0;
    global.gfx_shd_dr_t[k2] = 0;
    global.gfx_shd_dr_tm[k2] = 1;
}
