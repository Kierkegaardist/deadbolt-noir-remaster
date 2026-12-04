// 2D Wall- & Door-Occluded Raycasted Volumetric Light Cone (fast bbox raycast + per-lamp endpoint cache!).
// argument[0] = bulb x, argument[1] = bulb y, argument[2] = center angle (270 = down),
// argument[3] = cone spread degrees, argument[4] = max length, argument[5] = colour, argument[6] = alpha,
// optional argument[7] = fixture/lamp id (enables zero-raycast caching while static & doors unchanged).
var lx = argument[0];
var ly = argument[1];
var tang = argument[2];
var tspr = argument[3];
var tmax = argument[4];
var tcol = argument[5];
var talp = argument[6];
if (talp <= 0.005 || tmax <= 8)
    exit;
var tlid = -1;
if (argument_count > 7)
    tlid = argument[7];

var tr_n = 10;
var tpts = 11; // tr_n + 1
var rx;
var ry;
var rhit;
rx[0] = lx; ry[0] = ly; rhit[0] = 0;

// Check oGfxEnv static raycast cache (invalidates automatically whenever oBDoor/oB count changes or lamp swings!)
var tenv = noone;
var tc_slot = -1;
var tc_hit = 0;
if (tlid >= 0)
{
    with (oGfxEnv)
        tenv = id;
    if (tenv != noone)
    {
        var tdn = instance_number(oBDoor);
        var tbn = instance_number(oB);
        if (tenv.cone_door_n != tdn || tenv.cone_b_n != tbn)
        {
            tenv.cone_n = 0;
            tenv.cone_door_n = tdn;
            tenv.cone_b_n = tbn;
        }
        for (var ci = 0; ci < tenv.cone_n && tc_slot < 0; ci++)
            if (tenv.cone_id[ci] == tlid)
                tc_slot = ci;
        if (tc_slot >= 0)
        {
            if (abs(tenv.cone_x[tc_slot] - lx) < 0.15 && abs(tenv.cone_y[tc_slot] - ly) < 0.15 && abs(tenv.cone_ang[tc_slot] - tang) < 0.15 && abs(tenv.cone_len[tc_slot] - tmax) < 1)
            {
                tc_hit = 1;
                var tb0 = tc_slot * tpts;
                for (var ri = 0; ri < tpts; ri++)
                {
                    rx[ri] = tenv.cone_rx[tb0 + ri];
                    ry[ri] = tenv.cone_ry[tb0 + ri];
                    rhit[ri] = tenv.cone_rh[tb0 + ri];
                }
            }
        }
        else if (tenv.cone_n < 32)
        {
            tc_slot = tenv.cone_n;
            tenv.cone_n++;
            tenv.cone_id[tc_slot] = tlid;
        }
    }
}

if (!tc_hit)
{
    var tstep = tspr / tr_n;
    var ta0 = tang - (tspr * 0.5);
    var rsx = lx + lengthdir_x(6, tang);
    var rsy = ly + lengthdir_y(6, tang);
    for (var i = 0; i <= tr_n; i++)
    {
        var ta = ta0 + (i * tstep);
        var tx2 = lx + lengthdir_x(tmax, ta);
        var ty2 = ly + lengthdir_y(tmax, ta);
        // Fast bbox raycast (402 = pBlockLight rectangular walls/floors/oBDoor; prec=0 is ~8x faster than prec=1!)
        if (collision_line(rsx, rsy, tx2, ty2, 402, 0, 0) != noone)
        {
            var bx = tx2;
            var by = ty2;
            var dx = bx - rsx;
            var dy = by - rsy;
            for (var it = 0; it < 6; it++)
            {
                dx *= 0.5;
                dy *= 0.5;
                if (collision_line(rsx, rsy, bx - dx, by - dy, 402, 0, 0) != noone)
                {
                    bx -= dx;
                    by -= dy;
                }
            }
            rx[i] = bx;
            ry[i] = by;
            rhit[i] = 1;
        }
        else
        {
            rx[i] = tx2;
            ry[i] = ty2;
            rhit[i] = 0;
        }
    }
    if (tenv != noone && tc_slot >= 0)
    {
        tenv.cone_x[tc_slot] = lx;
        tenv.cone_y[tc_slot] = ly;
        tenv.cone_ang[tc_slot] = tang;
        tenv.cone_len[tc_slot] = tmax;
        var tb1 = tc_slot * tpts;
        for (var ri2 = 0; ri2 < tpts; ri2++)
        {
            tenv.cone_rx[tb1 + ri2] = rx[ri2];
            tenv.cone_ry[tb1 + ri2] = ry[ri2];
            tenv.cone_rh[tb1 + ri2] = rhit[ri2];
        }
    }
}

// 1. Wide soft volumetric cone fan (edges fade smoothly to 0 alpha)
draw_primitive_begin(pr_trianglefan);
draw_vertex_colour(lx, ly, tcol, talp);
var inv_m = 1 / (tmax * 1.15);
for (var j = 0; j <= tr_n; j++)
{
    var tedge = sin((j / tr_n) * pi);
    var tdist = point_distance(lx, ly, rx[j], ry[j]);
    var tfall = max(0, 1 - (tdist * inv_m));
    draw_vertex_colour(rx[j], ry[j], tcol, talp * 0.12 * tedge * tfall);
}
draw_primitive_end();
// 2. Tighter bright inner beam core (central rays)
var tc_col = merge_colour(tcol, c_white, 0.45);
draw_primitive_begin(pr_trianglefan);
draw_vertex_colour(lx, ly, tc_col, talp * 0.9);
for (var k = 2; k <= (tr_n - 2); k++)
{
    var tf2 = sin(((k - 2) / max(1, tr_n - 4)) * pi);
    draw_vertex_colour(lerp(lx, rx[k], 0.72), lerp(ly, ry[k], 0.72), tcol, talp * 0.08 * tf2);
}
draw_primitive_end();
// 3. Soft specular bounce sheen right where rays strike floors / surfaces
for (var m = 2; m <= (tr_n - 2); m += 2)
{
    if (rhit[m])
    {
        var tdm = point_distance(lx, ly, rx[m], ry[m]);
        var tba = talp * 0.55 * max(0, 1 - (tdm / (tmax * 1.1)));
        if (tba > 0.01)
        {
            draw_set_alpha(tba);
            draw_circle_colour(rx[m], ry[m], 14, tcol, c_black, false);
        }
    }
}
draw_set_alpha(1);
