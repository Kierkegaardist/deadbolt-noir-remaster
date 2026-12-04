// DEADBOLT: Noir Remaster - bullet tracers & wall ricochet sparks init.
// Called once from gfx_init(). Fixed-size circular pools only (no ds_*).
// Shot detection: -1 = resync with global.stat_bullets_fired on the next step.
global.gfx_trac_shot_prev = -1;
global.gfx_trac_tick = 0;
// Tracked live oBullet1 slots. id: noone = free. x/y: position at its last observed step end, d: direction, sp: px per step,
// k: style 0 = suppressed player, 1 = standard player, 2 = heavy / shotgun player, 3 = enemy (or "neither"), seen: last tick
global.gfx_trac_max = 48;
for (var ti = 0; ti < global.gfx_trac_max; ti++)
{
    global.gfx_trac_id[ti] = noone;
    global.gfx_trac_x[ti] = 0;
    global.gfx_trac_y[ti] = 0;
    global.gfx_trac_d[ti] = 0;
    global.gfx_trac_sp[ti] = 0;
    global.gfx_trac_k[ti] = 1;
    global.gfx_trac_seen[ti] = 0;
}
// Fading streak segments (afterimage ribbons). h = 1: leading segment of a live bullet (white-hot tip on its first frame)
global.gfx_trac_sg_max = 64;
global.gfx_trac_sg_i = 0;
for (ti = 0; ti < global.gfx_trac_sg_max; ti++)
{
    global.gfx_trac_sg_x1[ti] = 0;
    global.gfx_trac_sg_y1[ti] = 0;
    global.gfx_trac_sg_x2[ti] = 0;
    global.gfx_trac_sg_y2[ti] = 0;
    global.gfx_trac_sg_t[ti] = 0;
    global.gfx_trac_sg_tm[ti] = 5;
    global.gfx_trac_sg_k[ti] = 1;
    global.gfx_trac_sg_h[ti] = 0;
}
// Rays to resolve this step (bullet died since last seen, or a player shot died before it was ever seen)
global.gfx_trac_rq_max = 16;
global.gfx_trac_rq_n = 0;
for (ti = 0; ti < global.gfx_trac_rq_max; ti++)
{
    global.gfx_trac_rq_x[ti] = 0;
    global.gfx_trac_rq_y[ti] = 0;
    global.gfx_trac_rq_d[ti] = 0;
    global.gfx_trac_rq_l[ti] = 0;
    global.gfx_trac_rq_k[ti] = 1;
    global.gfx_trac_rq_e[ti] = 0;
}
// Ricochet sparks (gravity + bounce off pB)
global.gfx_trac_sp_max = 48;
global.gfx_trac_sp_i = 0;
for (ti = 0; ti < global.gfx_trac_sp_max; ti++)
{
    global.gfx_trac_spx[ti] = 0;
    global.gfx_trac_spy[ti] = 0;
    global.gfx_trac_spvx[ti] = 0;
    global.gfx_trac_spvy[ti] = 0;
    global.gfx_trac_spt[ti] = 0;
    global.gfx_trac_sptm[ti] = 1;
}
// Pinpoint impact flashes (2 frames)
global.gfx_trac_fl_max = 8;
global.gfx_trac_fl_i = 0;
for (ti = 0; ti < global.gfx_trac_fl_max; ti++)
{
    global.gfx_trac_fl_x[ti] = 0;
    global.gfx_trac_fl_y[ti] = 0;
    global.gfx_trac_fl_t[ti] = 0;
}
