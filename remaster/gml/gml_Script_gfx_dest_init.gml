// DEADBOLT: Noir Remaster - kinetic destruction (shot-out bulbs, door breaches, shattered windows).
// Call ONCE from gfx_init(). Pure GMS 1.x, ring pools + tracked id arrays, no ds_* structures.
// 1. Particle ring: k 0 hot spark, 1 glass shard, 2 wood splinter. t 0 dead, 1 flying, 2 settled on a floor.
global.gfx_dst_p_max = 200;
global.gfx_dst_p_i = 0;
for (var tpi = 0; tpi < global.gfx_dst_p_max; tpi++)
{
    global.gfx_dst_p_t[tpi] = 0;
    global.gfx_dst_p_k[tpi] = 0;
    global.gfx_dst_p_x[tpi] = 0;
    global.gfx_dst_p_y[tpi] = 0;
    global.gfx_dst_p_vx[tpi] = 0;
    global.gfx_dst_p_vy[tpi] = 0;
    global.gfx_dst_p_ang[tpi] = 0;
    global.gfx_dst_p_va[tpi] = 0;
    global.gfx_dst_p_life[tpi] = 0;
    global.gfx_dst_p_len[tpi] = 2;
    global.gfx_dst_p_seed[tpi] = 0;
    global.gfx_dst_p_lw[tpi] = 0; // cached lamp glint weight (settled glass)
    global.gfx_dst_p_lc[tpi] = c_white; // cached lamp glint colour
}
// 2. Dying-socket wire arcs (one burst per shot-out bulb)
global.gfx_dst_arc_max = 12;
global.gfx_dst_arc_i = 0;
for (var tai = 0; tai < global.gfx_dst_arc_max; tai++)
{
    global.gfx_dst_arc_x[tai] = 0;
    global.gfx_dst_arc_y[tai] = 0;
    global.gfx_dst_arc_t[tai] = 0;
}
// 3. Tracked vanilla instances (filled by the periodic rescan in gfx_dest_step)
global.gfx_dst_trk_max = 64;
global.gfx_dst_fx_n = 0; // light fixtures: id + last `dead`
global.gfx_dst_dr_n = 0; // oDoor1/2/4: id + last `active`
global.gfx_dst_gl_n = 0; // oGlass panes: id + cached bbox + last hurt_dir/hurt_force
for (var tti = 0; tti < global.gfx_dst_trk_max; tti++)
{
    global.gfx_dst_fx_id[tti] = noone;
    global.gfx_dst_fx_dead[tti] = 0;
    global.gfx_dst_dr_id[tti] = noone;
    global.gfx_dst_dr_act[tti] = 0;
    global.gfx_dst_gl_id[tti] = noone;
    global.gfx_dst_gl_x1[tti] = 0;
    global.gfx_dst_gl_y1[tti] = 0;
    global.gfx_dst_gl_x2[tti] = 0;
    global.gfx_dst_gl_y2[tti] = 0;
    global.gfx_dst_gl_dir[tti] = 0;
    global.gfx_dst_gl_f[tti] = 0;
}
global.gfx_dst_scan_t = 0; // frames until the next rescan
global.gfx_dst_frame = 0;
