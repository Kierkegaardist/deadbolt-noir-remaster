// DEADBOLT: Noir Remaster - persistent world decal / debris / living-prop pools.
// Call ONCE at game start (from gfx_init). Pure GMS 1.x.
// Ring pools: each stamp takes slot _i and advances it, so the oldest mark is the one overwritten.
// 1. Wall/floor marks: kind 0 bullet crater (chipped plaster), 1 blast scorch
global.gfx_dec_max = 160;
global.gfx_dec_i = 0;
for (var di = 0; di < global.gfx_dec_max; di++)
{
    global.gfx_dec_t[di] = 0; // 1 = alive
    global.gfx_dec_x[di] = 0;
    global.gfx_dec_y[di] = 0;
    global.gfx_dec_k[di] = 0;
    global.gfx_dec_s[di] = 1;
    global.gfx_dec_a[di] = 0; // crack angle seed (degrees)
}
// 2. Glossy blood splatters with slow wall drips
global.gfx_bld_max = 140;
global.gfx_bld_i = 0;
for (var bi = 0; bi < global.gfx_bld_max; bi++)
{
    global.gfx_bld_t[bi] = 0;
    global.gfx_bld_x[bi] = 0;
    global.gfx_bld_y[bi] = 0;
    global.gfx_bld_s[bi] = 2;
    global.gfx_bld_dir[bi] = 0;
    global.gfx_bld_c[bi] = make_color_rgb(108, 11, 11);
    global.gfx_bld_drip_x[bi] = 0; // drip x offset from splat centre
    global.gfx_bld_drip_len[bi] = 0;
    global.gfx_bld_drip_max[bi] = 0; // 0 = no drip
    global.gfx_bld_wet[bi] = 1; // gloss factor, dries to 0.2
    global.gfx_bld_seed[bi] = 0;
}
// 3. Spent brass resting on floors
global.gfx_shl_max = 80;
global.gfx_shl_i = 0;
for (var si = 0; si < global.gfx_shl_max; si++)
{
    global.gfx_shl_t[si] = 0;
    global.gfx_shl_x[si] = 0;
    global.gfx_shl_y[si] = 0;
    global.gfx_shl_seed[si] = 0;
}
// 4. Tumbling debris: k 0 glass shard, 1 wood splinter, 2 electric spark. t 0 dead, 1 flying, 2 settled
global.gfx_deb_max = 96;
global.gfx_deb_i = 0;
for (var ei = 0; ei < global.gfx_deb_max; ei++)
{
    global.gfx_deb_t[ei] = 0;
    global.gfx_deb_k[ei] = 0;
    global.gfx_deb_x[ei] = 0;
    global.gfx_deb_y[ei] = 0;
    global.gfx_deb_vx[ei] = 0;
    global.gfx_deb_vy[ei] = 0;
    global.gfx_deb_ang[ei] = 0;
    global.gfx_deb_va[ei] = 0;
    global.gfx_deb_life[ei] = 0;
    global.gfx_deb_len[ei] = 2;
}
// 5. Rain-slicked exterior puddle strips (filled by the deferred scan in gfx_decal_clear)
global.gfx_pud_max = 48;
global.gfx_pud_n = 0;
for (var qi = 0; qi < global.gfx_pud_max; qi++)
{
    global.gfx_pud_x1[qi] = 0;
    global.gfx_pud_x2[qi] = 0;
    global.gfx_pud_y[qi] = 0;
    global.gfx_pud_rx[qi] = 0; // current ripple centre
    global.gfx_pud_rp[qi] = -1; // ripple phase 0..1, negative = waiting
}
// 6. Living props
global.gfx_prop_seen = ds_map_create(); // instance id -> first-seen frame (blood) or 1 (everything else)
global.gfx_prop_frame = 0;
global.gfx_prop_glass_f = -1; // frame of last glass burst (one burst per frame)
global.gfx_prop_scan_t = 0; // frames until the deferred room scan runs
// Shot-out fixtures that crackle
global.gfx_prop_spk_max = 16;
global.gfx_prop_spk_n = 0; // slots ever used (ring)
global.gfx_prop_spk_i = 0;
for (var ki = 0; ki < global.gfx_prop_spk_max; ki++)
{
    global.gfx_prop_spk_x[ki] = 0;
    global.gfx_prop_spk_y[ki] = 0;
    global.gfx_prop_spk_cd[ki] = 0;
    global.gfx_prop_spk_t[ki] = 0; // arc frames left
}
// CRT TVs / arcade screens: k 0 = pCover (hp), 1 = oBarTV1 (image_index != 0 when on)
global.gfx_prop_tv_max = 24;
global.gfx_prop_tv_n = 0;
for (var vi = 0; vi < global.gfx_prop_tv_max; vi++)
{
    global.gfx_prop_tv_id[vi] = -4;
    global.gfx_prop_tv_k[vi] = 0;
}
