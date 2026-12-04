// Slanted Moonlight / Neon Window Shaft (called in a window's scope, bm_add active).
// Casts a raycast-clipped angled beam from the window pane onto the room floor below; flashes white on thunder!
// Uses per-window endpoint cache on oGfxEnv (invalidated when oBDoor count changes) + fast bbox raycast (prec=0).
var tcol = argument0;
var talp = argument1;
if (talp <= 0.004)
    exit;
var wx1 = bbox_left + 4;
var wx2 = bbox_right - 4;
var wy1 = bbox_top + 4;
var wy2 = bbox_bottom - 2;
if (wx2 <= wx1 || wy2 <= wy1)
    exit;

var tx1e = 0;
var ty1e = 0;
var tx2e = 0;
var ty2e = 0;
var tenv = noone;
var tw_slot = -1;
var tw_hit = 0;
with (oGfxEnv)
    tenv = id;
if (tenv != noone)
{
    var tdn = instance_number(oBDoor);
    if (tenv.win_door_n != tdn)
    {
        tenv.win_n = 0;
        tenv.win_door_n = tdn;
    }
    for (var wi = 0; wi < tenv.win_n && tw_slot < 0; wi++)
        if (tenv.win_id[wi] == id)
            tw_slot = wi;
    if (tw_slot >= 0)
    {
        tx1e = tenv.win_x1[tw_slot];
        ty1e = tenv.win_y1[tw_slot];
        tx2e = tenv.win_x2[tw_slot];
        ty2e = tenv.win_y2[tw_slot];
        tw_hit = 1;
    }
    else if (tenv.win_n < 64)
    {
        tw_slot = tenv.win_n;
        tenv.win_n++;
        tenv.win_id[tw_slot] = id;
    }
}

if (!tw_hit)
{
    var tang = 250;
    var tmax = 190;
    var ldx = lengthdir_x(tmax, tang);
    var ldy = lengthdir_y(tmax, tang);
    tx1e = wx1 + ldx;
    ty1e = wy2 + ldy;
    if (collision_line(wx1, wy2, tx1e, ty1e, 402, 0, 0) != noone)
    {
        var dx1 = tx1e - wx1;
        var dy1 = ty1e - wy2;
        for (var it1 = 0; it1 < 6; it1++)
        {
            dx1 *= 0.5; dy1 *= 0.5;
            if (collision_line(wx1, wy2, tx1e - dx1, ty1e - dy1, 402, 0, 0) != noone)
            {
                tx1e -= dx1; ty1e -= dy1;
            }
        }
    }
    tx2e = wx2 + ldx;
    ty2e = wy2 + ldy;
    if (collision_line(wx2, wy2, tx2e, ty2e, 402, 0, 0) != noone)
    {
        var dx2 = tx2e - wx2;
        var dy2 = ty2e - wy2;
        for (var it2 = 0; it2 < 6; it2++)
        {
            dx2 *= 0.5; dy2 *= 0.5;
            if (collision_line(wx2, wy2, tx2e - dx2, ty2e - dy2, 402, 0, 0) != noone)
            {
                tx2e -= dx2; ty2e -= dy2;
            }
        }
    }
    if (tenv != noone && tw_slot >= 0)
    {
        tenv.win_x1[tw_slot] = tx1e;
        tenv.win_y1[tw_slot] = ty1e;
        tenv.win_x2[tw_slot] = tx2e;
        tenv.win_y2[tw_slot] = ty2e;
    }
}

var tc_eff = merge_colour(tcol, c_white, clamp(global.gfx_flash_l * 0.8, 0, 0.8));
var ta_eff = talp * (1 + (global.gfx_flash_l * 2.2));
draw_primitive_begin(pr_trianglestrip);
draw_vertex_colour(wx1, wy1, tc_eff, ta_eff * 0.45);
draw_vertex_colour(wx2, wy1, tc_eff, ta_eff * 0.45);
draw_vertex_colour(wx1, wy2, tc_eff, ta_eff);
draw_vertex_colour(wx2, wy2, tc_eff, ta_eff);
draw_vertex_colour(tx1e, ty1e, tc_eff, 0);
draw_vertex_colour(tx2e, ty2e, tc_eff, 0);
draw_primitive_end();
draw_set_alpha(ta_eff * 0.65);
draw_circle_colour((tx1e + tx2e) * 0.5, (ty1e + ty2e) * 0.5, max(12, abs(tx2e - tx1e) * 0.55), tc_eff, c_black, false);
draw_set_alpha(1);
