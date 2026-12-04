// DEADBOLT: Noir Remaster - per-frame decal / debris / living-prop update. Run once per frame from oGfxEnv Step_0.
// Watches vanilla instances (no vanilla patches): new oPhysBlood -> blood splatters, resting oPhysCasing -> brass,
// oPhysDebris (bullet hit a wall) -> crater, oExplosion -> scorch, oPhysGlass -> glass burst,
// opening oDoor1/2/4 -> dust + splinters, shot-out oLightfixture1..6 -> crackling sparks.
if (!global.gfx_on)
    exit;
global.gfx_prop_frame++;
var tfr = global.gfx_prop_frame;
var tmap = global.gfx_prop_seen;
// 0. Deferred room scan once the .nc level has finished loading
if (global.gfx_prop_scan_t > 0)
{
    if (!instance_exists(oLoadRoom))
        global.gfx_prop_scan_t--;
    if (global.gfx_prop_scan_t == 0)
        gfx_decal_clear(1);
}
// 1. Blood: drips creep down until they meet a floor; gloss slowly dries
for (var bi = 0; bi < global.gfx_bld_max; bi++)
{
    if (global.gfx_bld_t[bi])
    {
        global.gfx_bld_wet[bi] = max(0.2, global.gfx_bld_wet[bi] - 0.0004);
        if (global.gfx_bld_drip_len[bi] < global.gfx_bld_drip_max[bi])
        {
            global.gfx_bld_drip_len[bi] += 0.03 + (0.03 * global.gfx_bld_wet[bi]);
            if (position_meeting(global.gfx_bld_x[bi] + global.gfx_bld_drip_x[bi], global.gfx_bld_y[bi] + global.gfx_bld_drip_len[bi] + 1, pB))
                global.gfx_bld_drip_max[bi] = global.gfx_bld_drip_len[bi];
        }
    }
}
// 2. Debris: gravity, wall rebound, floor bounce, then settle (glass/wood stay, sparks die)
for (var ei = 0; ei < global.gfx_deb_max; ei++)
{
    if (global.gfx_deb_t[ei] == 1)
    {
        var tdx = global.gfx_deb_x[ei];
        var tdy = global.gfx_deb_y[ei];
        var tvx = global.gfx_deb_vx[ei];
        var tvy = global.gfx_deb_vy[ei] + 0.18;
        if (global.gfx_deb_k[ei] == 2)
            tvy -= 0.08; // sparks float a little
        if (position_meeting(tdx + tvx, tdy, pB))
            tvx = -tvx * 0.4;
        tdx += tvx;
        tdy += tvy;
        global.gfx_deb_ang[ei] += global.gfx_deb_va[ei];
        if (tvy > 0 && position_meeting(tdx, tdy + 1, pB))
        {
            for (var tu = 0; tu < 6 && position_meeting(tdx, tdy, pB); tu++)
                tdy -= 1;
            if (global.gfx_deb_k[ei] == 2)
                global.gfx_deb_t[ei] = 0;
            else if (tvy < 1.2)
            {
                global.gfx_deb_t[ei] = 2;
                tvx = 0;
                tvy = 0;
                global.gfx_deb_va[ei] = 0;
                // lie flat-ish
                global.gfx_deb_ang[ei] = random_range(-12, 12) + (180 * irandom(1));
            }
            else
            {
                tvy = -tvy * 0.35;
                tvx *= 0.6;
                global.gfx_deb_va[ei] *= 0.5;
            }
        }
        global.gfx_deb_x[ei] = tdx;
        global.gfx_deb_y[ei] = tdy;
        global.gfx_deb_vx[ei] = tvx;
        global.gfx_deb_vy[ei] = tvy;
        global.gfx_deb_life[ei]--;
        if (global.gfx_deb_life[ei] <= 0 && global.gfx_deb_t[ei] == 1)
            global.gfx_deb_t[ei] = 0;
    }
}
// 3. Puddle raindrop ripples
if (global.gfx_weather)
{
    for (var qi = 0; qi < global.gfx_pud_n; qi++)
    {
        if (global.gfx_pud_rp[qi] < 0)
            global.gfx_pud_rp[qi] += 1 / 60;
        else
            global.gfx_pud_rp[qi] += 1 / 26;
        if (global.gfx_pud_rp[qi] >= 1)
        {
            global.gfx_pud_rp[qi] = -random(1.2);
            global.gfx_pud_rx[qi] = random_range(global.gfx_pud_x1[qi] + 2, global.gfx_pud_x2[qi] - 2);
        }
    }
}
if (!global.gfx_vfx)
    exit;
// 4. Shot-out fixtures: periodic crackling arc + spark shower + tiny blue-white flash
for (var ki = 0; ki < global.gfx_prop_spk_n; ki++)
{
    if (global.gfx_prop_spk_t[ki] > 0)
        global.gfx_prop_spk_t[ki]--;
    global.gfx_prop_spk_cd[ki]--;
    if (global.gfx_prop_spk_cd[ki] <= 0)
    {
        global.gfx_prop_spk_cd[ki] = irandom_range(45, 220);
        var tkx = global.gfx_prop_spk_x[ki];
        var tky = global.gfx_prop_spk_y[ki];
        if (tkx > (view_xview[0] - 64) && tkx < (view_xview[0] + view_wview[0] + 64) && tky > (view_yview[0] - 64) && tky < (view_yview[0] + view_hview[0] + 64))
        {
            global.gfx_prop_spk_t[ki] = irandom_range(4, 9);
            gfx_decal_stamp(6, tkx, tky, 270, 1);
            var tpl = global.gfx_pl_i;
            global.gfx_pl_i = (tpl + 1) mod global.gfx_pl_max;
            global.gfx_pl_x[tpl] = tkx;
            global.gfx_pl_y[tpl] = tky;
            global.gfx_pl_r[tpl] = 40;
            global.gfx_pl_t[tpl] = 4;
            global.gfx_pl_tm[tpl] = 4;
            global.gfx_pl_c[tpl] = make_color_rgb(150, 200, 255);
        }
    }
}
// 5. Watch vanilla instances (ids are never reused, so the seen-map needs no cleanup within a room)
with (oPhysBlood)
{
    if (!ds_map_exists(tmap, id))
        ds_map_add(tmap, id, tfr);
    else if ((tfr - ds_map_find_value(tmap, id)) == 8 && (id mod 2) == 0)
    {
        // stamp where the droplet is after 8 frames of flight; every other droplet keeps the pool sane
        if (blood_type >= 0 && blood_type != 3)
        {
            var tbc = col;
            if (blood_type == 4)
                tbc = make_color_rgb(72, 66, 60);
            else if (blood_type == 5)
                tbc = make_color_rgb(26, 22, 28);
            gfx_decal_stamp(2, x, y, point_direction(0, 0, phy_speed_x, phy_speed_y), clamp(w / 2.5, 0.5, 1.4), tbc);
        }
    }
}
with (oPhysCasing)
{
    if (!phy_active)
    {
        if (!ds_map_exists(tmap, id))
        {
            ds_map_add(tmap, id, 1);
            gfx_decal_stamp(5, x, y);
        }
    }
}
with (oPhysDebris)
{
    if (!ds_map_exists(tmap, id))
    {
        ds_map_add(tmap, id, 1);
        gfx_decal_stamp(0, x, y);
    }
}
with (oExplosion)
{
    if (!ds_map_exists(tmap, id))
    {
        ds_map_add(tmap, id, 1);
        gfx_decal_stamp(1, x, y, 90, 1);
    }
}
// (Window glass bursts & door-breach splinters/dust are handled by gfx_dest_step in v4 to avoid double bursts.)
// Dead fixtures: occasional lingering short-circuit crackle well after the initial gfx_dest_step bulb burst
with (pFixture)
{
    var tisfx = (object_index == oLightfixture1 || object_index == oLightfixture2 || object_index == oLightfixture3 || object_index == oLightfixture4 || object_index == oLightfixture5 || object_index == oLightfixture6);
    if (tisfx)
    {
        if (dead && !ds_map_exists(tmap, id))
        {
            ds_map_add(tmap, id, 1);
            var tsl = global.gfx_prop_spk_i;
            global.gfx_prop_spk_i = (tsl + 1) mod global.gfx_prop_spk_max;
            global.gfx_prop_spk_n = min(global.gfx_prop_spk_n + 1, global.gfx_prop_spk_max);
            global.gfx_prop_spk_x[tsl] = x;
            global.gfx_prop_spk_y[tsl] = bbox_bottom;
            global.gfx_prop_spk_cd[tsl] = irandom_range(90, 240);
            global.gfx_prop_spk_t[tsl] = 0;
        }
    }
}
