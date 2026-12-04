// DEADBOLT: Noir Remaster - combat VFX init (muzzle cones, barrel heat, melee arcs, enemy aim glints).
// Called once from gfx_init().
// Shot detection: -1 = resync with global.stat_bullets_fired on the next step (it may not exist yet here).
global.gfx_comb_shot_prev = -1;
// Player melee strike edge (oP.state 14, oP.var1 0 -> 1 on the strike frame)
global.gfx_comb_p_st = -1;
global.gfx_comb_p_v1 = 0;
// Barrel heat 0..1: rises per shot, cools over ~2.5 s, emits curling wisps while warm
global.gfx_comb_heat = 0;
global.gfx_comb_wisp_cd = 0;
// Directional muzzle burst (one slot: only the player fires through this path).
// k: 0 = suppressed, 1 = pistol / SMG / rifle, 2 = shotgun / magnum / heavy
global.gfx_comb_mz_t = 0;
global.gfx_comb_mz_tm = 3;
global.gfx_comb_mz_x = 0;
global.gfx_comb_mz_y = 0;
global.gfx_comb_mz_a = 0;
global.gfx_comb_mz_k = 1;
global.gfx_comb_mz_pw = 1;
global.gfx_comb_ring_t = 0;
global.gfx_comb_ring_tm = 8;
// Melee slash arc (one slot). k: 0 = scythe, 1 = hammer / sledgehammer, 2 = knife / sickle / punch / gun bash
global.gfx_comb_sl_t = 0;
global.gfx_comb_sl_tm = 6;
global.gfx_comb_sl_x = 0;
global.gfx_comb_sl_y = 0;
global.gfx_comb_sl_xs = 1;
global.gfx_comb_sl_k = 2;
global.gfx_comb_sl_r = 16;
// Particle pool. k: 0 = spark / ember streak (falls), 1 = scythe shadow ember (drifts up), 2 = barrel heat wisp (curls)
global.gfx_comb_pt_max = 48;
global.gfx_comb_pt_i = 0;
for (var cii = 0; cii < global.gfx_comb_pt_max; cii++)
{
    global.gfx_comb_pt_x[cii] = 0;
    global.gfx_comb_pt_y[cii] = 0;
    global.gfx_comb_pt_vx[cii] = 0;
    global.gfx_comb_pt_vy[cii] = 0;
    global.gfx_comb_pt_t[cii] = 0;
    global.gfx_comb_pt_tm[cii] = 1;
    global.gfx_comb_pt_c[cii] = c_white;
    global.gfx_comb_pt_k[cii] = 0;
}
