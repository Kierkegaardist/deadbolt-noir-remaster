// DEADBOLT: Noir Remaster - room-start reset of decals, debris and living props.
// gfx_decal_clear()  : wipe everything and schedule the room scan (call on room start / oGfxEnv Create).
// gfx_decal_clear(1) : the deferred scan itself (gfx_decal_step calls it once the .nc level has loaded):
//                      finds CRT TVs / arcade screens and sky-exposed pB tops for puddles.
var tscan = 0;
if (argument_count > 0)
    tscan = argument[0];
if (tscan != 1)
{
    for (var di = 0; di < global.gfx_dec_max; di++)
        global.gfx_dec_t[di] = 0;
    for (var bi = 0; bi < global.gfx_bld_max; bi++)
        global.gfx_bld_t[bi] = 0;
    for (var si = 0; si < global.gfx_shl_max; si++)
        global.gfx_shl_t[si] = 0;
    for (var ei = 0; ei < global.gfx_deb_max; ei++)
        global.gfx_deb_t[ei] = 0;
    ds_map_clear(global.gfx_prop_seen);
    global.gfx_prop_glass_f = -1;
    global.gfx_prop_spk_n = 0;
    global.gfx_prop_spk_i = 0;
    global.gfx_prop_tv_n = 0;
    global.gfx_pud_n = 0;
    global.gfx_prop_scan_t = 45;
    exit;
}
// ---- Deferred scan ----
global.gfx_prop_tv_n = 0;
global.gfx_pud_n = 0;
var tvmax = global.gfx_prop_tv_max;
with (oTV1)
{
    if (global.gfx_prop_tv_n < tvmax)
    {
        global.gfx_prop_tv_id[global.gfx_prop_tv_n] = id;
        global.gfx_prop_tv_k[global.gfx_prop_tv_n] = 0;
        global.gfx_prop_tv_n++;
    }
}
with (oTV2)
{
    if (global.gfx_prop_tv_n < tvmax)
    {
        global.gfx_prop_tv_id[global.gfx_prop_tv_n] = id;
        global.gfx_prop_tv_k[global.gfx_prop_tv_n] = 0;
        global.gfx_prop_tv_n++;
    }
}
with (oArcade1)
{
    if (global.gfx_prop_tv_n < tvmax)
    {
        global.gfx_prop_tv_id[global.gfx_prop_tv_n] = id;
        global.gfx_prop_tv_k[global.gfx_prop_tv_n] = 0;
        global.gfx_prop_tv_n++;
    }
}
with (oBarTV1)
{
    if (global.gfx_prop_tv_n < tvmax)
    {
        global.gfx_prop_tv_id[global.gfx_prop_tv_n] = id;
        global.gfx_prop_tv_k[global.gfx_prop_tv_n] = 1;
        global.gfx_prop_tv_n++;
    }
}
// Puddles: sample each solid's top edge every 12px; a sample is sky-exposed when nothing solid sits above it.
// Exposed runs are chopped into irregular puddle strips. Missions only, never in the Astral finale.
if (room != global.mission_room || global.background_type == 4)
    exit;
var pmax = global.gfx_pud_max;
with (pB)
{
    if (global.gfx_pud_n < pmax && object_index != oBDoor && (bbox_right - bbox_left) >= 24 && bbox_top > 8)
    {
        var trun = -1;
        var tsx = bbox_left + 6;
        var tlast = bbox_right - 6;
        while (tsx <= tlast)
        {
            var texp = (collision_line(tsx, bbox_top - 2, tsx, 0, pB, false, true) == noone);
            if (texp && trun < 0)
                trun = tsx;
            var tclose = -1;
            if (!texp && trun >= 0)
                tclose = tsx - 12;
            else if (texp && (tsx + 12) > tlast)
                tclose = tsx;
            if (tclose >= 0)
            {
                // Chop the exposed run [trun, tclose] into puddles with dry gaps
                var tpx = trun + irandom(16);
                while (tpx < (tclose - 12) && global.gfx_pud_n < pmax)
                {
                    var tpw = irandom_range(18, 54);
                    if (random(1) < 0.6)
                    {
                        var tn = global.gfx_pud_n;
                        global.gfx_pud_x1[tn] = tpx;
                        global.gfx_pud_x2[tn] = min(tpx + tpw, tclose);
                        global.gfx_pud_y[tn] = bbox_top;
                        global.gfx_pud_rx[tn] = tpx;
                        global.gfx_pud_rp[tn] = -random(1.5);
                        global.gfx_pud_n++;
                    }
                    tpx += tpw + irandom_range(10, 40);
                }
                trun = -1;
            }
            tsx += 12;
        }
    }
}
