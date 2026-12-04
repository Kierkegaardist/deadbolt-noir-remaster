// DEADBOLT: Noir Remaster - glossy corpse blood pools + cold breath vapor.
// Call ONCE from gfx_init(). Pure GMS 1.x, fixed-size circular rings only, no ds_* structures.
global.gfx_lf_frame = 0;
// 1. Floor blood pools (drawn by gfx_life_draw_mid). on 0/1, y = top row of the pB under the corpse.
global.gfx_lf_p_max = 32;
global.gfx_lf_p_i = 0;
for (var tpi = 0; tpi < global.gfx_lf_p_max; tpi++)
{
    global.gfx_lf_p_on[tpi] = 0;
    global.gfx_lf_p_x[tpi] = 0;
    global.gfx_lf_p_y[tpi] = 0;
    global.gfx_lf_p_t[tpi] = 0; // age in frames, grows to 240
    global.gfx_lf_p_w[tpi] = 3; // current width
    global.gfx_lf_p_wm[tpi] = 16; // final width
    global.gfx_lf_p_c[tpi] = c_black;
    global.gfx_lf_p_seed[tpi] = 0;
    global.gfx_lf_p_lw[tpi] = -1; // cached lamp weight (-1 = refresh)
    global.gfx_lf_p_lc[tpi] = c_white; // cached lamp colour
    global.gfx_lf_p_lx[tpi] = 0; // cached lamp x (highlight leans toward it)
}
// 2. Watched ragdoll torsos (oPhysBody / oPhysDogBody): id, frames spent still, pool already made
global.gfx_lf_k_max = 48;
global.gfx_lf_k_i = 0;
for (var tki = 0; tki < global.gfx_lf_k_max; tki++)
{
    global.gfx_lf_k_id[tki] = noone;
    global.gfx_lf_k_st[tki] = 0;
    global.gfx_lf_k_done[tki] = 1;
}
// 3. Breath puffs (drawn by gfx_life_draw_fg). t = frames left, tm = lifetime.
global.gfx_lf_b_max = 36;
global.gfx_lf_b_i = 0;
for (var tbi = 0; tbi < global.gfx_lf_b_max; tbi++)
{
    global.gfx_lf_b_t[tbi] = 0;
    global.gfx_lf_b_tm[tbi] = 1;
    global.gfx_lf_b_x[tbi] = 0;
    global.gfx_lf_b_y[tbi] = 0;
    global.gfx_lf_b_vx[tbi] = 0;
    global.gfx_lf_b_vy[tbi] = 0;
    global.gfx_lf_b_r[tbi] = 1;
    global.gfx_lf_b_a[tbi] = 0.12;
    global.gfx_lf_b_c[tbi] = c_white;
}
