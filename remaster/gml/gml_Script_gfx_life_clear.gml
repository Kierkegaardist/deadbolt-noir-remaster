// DEADBOLT: Noir Remaster - room-start reset (oGfxEnv Create_0).
for (var tpi = 0; tpi < global.gfx_lf_p_max; tpi++)
    global.gfx_lf_p_on[tpi] = 0;
for (var tki = 0; tki < global.gfx_lf_k_max; tki++)
{
    global.gfx_lf_k_id[tki] = noone;
    global.gfx_lf_k_done[tki] = 1;
}
for (var tbi = 0; tbi < global.gfx_lf_b_max; tbi++)
    global.gfx_lf_b_t[tbi] = 0;
global.gfx_lf_p_i = 0;
global.gfx_lf_k_i = 0;
global.gfx_lf_b_i = 0;
