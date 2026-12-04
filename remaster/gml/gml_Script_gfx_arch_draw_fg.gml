// argument0 = pass: 0 = mid-world pass in oGfxMid (depth 9: AO, trim, cables, coat hem cleanly behind characters!),
//                   1 = foreground pass in oGfxEnvFx (depth -9995: foreground depth-of-field edge rain).
var tpass = argument0;
var vx = view_xview[0];
var vy = view_yview[0];
var vw = view_wview[0];
var vh = view_hview[0];
var vx1 = vx - 24;
var vy1 = vy - 24;
var vx2 = vx + vw + 24;
var vy2 = vy + vh + 24;
var tbaked = (global.gfx_arch_room == room);
if (tpass == 0)
{
// 1. SUBTLE INTERIOR JOINT FEATHERING (ultra-soft ~10% shading; no heavy corner/beam/doorway shadow boxes!)
if (tbaked && global.gfx_shade)
{
    draw_set_blend_mode_ext(bm_dest_colour, bm_zero);
    var tdk = make_color_rgb(228, 228, 234);    // subtle 10% ceiling/wall joint feather
    var tdf = make_color_rgb(232, 230, 234);    // subtle 9% floor joint feather
    for (var i = 0; i < global.gfx_ao_n; i++)
    {
        var tk = global.gfx_ao_k[i];
        var a1 = global.gfx_ao_a1[i];
        var a2 = global.gfx_ao_a2[i];
        var tc = global.gfx_ao_c[i];
        if (tk <= 1)
        {
            if (a2 > vx1 && a1 < vx2 && tc > vy1 && tc < vy2)
            {
                if (tk == 0)
                    draw_rectangle_colour(a1, tc, a2, tc + 5, tdk, tdk, c_white, c_white, false);
                else
                    draw_rectangle_colour(a1, tc - 4, a2, tc - 1, c_white, c_white, tdf, tdf, false);
            }
        }
        else if (tk <= 3)
        {
            if (tc > vx1 && tc < vx2 && a2 > vy1 && a1 < vy2)
            {
                if (tk == 2)
                    draw_rectangle_colour(tc - 4, a1, tc - 1, a2, c_white, tdk, tdk, c_white, false);
                else
                    draw_rectangle_colour(tc, a1, tc + 4, a2, tdk, c_white, c_white, tdk, false);
            }
        }
    }
    var tst = make_color_rgb(228, 222, 212);   // faint damp stain
    var tck = make_color_rgb(192, 190, 188);   // faint plaster hairline crack
    for (var t = 0; t < global.gfx_trim_n; t++)
    {
        var tx = global.gfx_trim_x[t];
        var ty = global.gfx_trim_y[t];
        if (tx > vx1 && tx < vx2 && ty > vy1 && ty < vy2)
        {
            var tsk = global.gfx_trim_k[t];
            var ts = global.gfx_trim_s[t];
            if (tsk == 1)
            {
                var tsl = 8 + (frac(ts * 3.7) * 14);
                var tsw = 1 + (frac(ts * 5.3) * 2);
                draw_rectangle_colour(tx - tsw, ty, tx + tsw, ty + (tsl * 0.4), tst, tst, c_white, c_white, false);
            }
            else if (tsk == 2)
            {
                var tpx = tx;
                var tpy = ty + 1;
                for (var q = 0; q < 4; q++)
                {
                    var tnx = tpx + ((frac(ts * (q + 1) * 7.13) - 0.5) * 4);
                    var tny = tpy + 2 + (frac(ts * (q + 3) * 3.71) * 3);
                    draw_line_colour(tpx, tpy, tnx, tny, tck, tck);
                    tpx = tnx;
                    tpy = tny;
                }
            }
        }
    }
    draw_set_blend_mode(bm_normal);
}
// 2. SWAYING CEILING CABLES (dark line + additive glint from the strongest nearby live lamp)
if (tbaked && global.gfx_vfx && global.gfx_cab_n > 0)
{
    var tnn = global.gfx_cab_nodes;
    var tcc = make_color_rgb(16, 16, 20);
    var tenv = noone;
    if (instance_exists(oGfxEnv))
    {
        tenv = instance_find(oGfxEnv, 0);
        if (tenv != noone && !instance_exists(tenv))
            tenv = noone;
    }
    for (var c = 0; c < global.gfx_cab_n; c++)
    {
        var tc0 = c * tnn;
        var tmid = tc0 + floor(tnn / 2);
        var tmx = global.gfx_cab_px[tmid];
        var tmy = global.gfx_cab_py[tmid];
        if (tmx > (vx1 - 120) && tmx < (vx2 + 120) && tmy > vy1 && tmy < vy2)
        {
            draw_set_alpha(0.85);
            for (var k = 0; k < (tnn - 1); k++)
                draw_line_colour(global.gfx_cab_px[tc0 + k], global.gfx_cab_py[tc0 + k], global.gfx_cab_px[tc0 + k + 1], global.gfx_cab_py[tc0 + k + 1], tcc, tcc);
            if (tenv != noone)
            {
                var thw = 0;
                var thc = c_white;
                for (var l = 0; l < tenv.lamp_n; l++)
                {
                    var tld = point_distance(tmx, tmy, tenv.lamp_x[l], tenv.lamp_y[l]);
                    if (tld < 160)
                    {
                        var tlw = tenv.lamp_br[l] * (1 - (tld / 160));
                        if (tlw > thw)
                        {
                            thw = tlw;
                            thc = tenv.lamp_col[l];
                        }
                    }
                }
                if (thw > 0.02)
                {
                    draw_set_blend_mode(bm_add);
                    draw_set_alpha(thw * 0.35 * global.gfx_vol);
                    for (var k2 = 0; k2 < (tnn - 1); k2++)
                        draw_line_colour(global.gfx_cab_px[tc0 + k2], global.gfx_cab_py[tc0 + k2] + 1, global.gfx_cab_px[tc0 + k2 + 1], global.gfx_cab_py[tc0 + k2 + 1] + 1, thc, thc);
                    draw_set_blend_mode(bm_normal);
                }
            }
        }
    }
    draw_set_alpha(1);
}
exit;
}
// 4. FOREGROUND DEPTH-OF-FIELD RAIN: soft out-of-focus streaks in the outer 12% of the frame, outdoors only
// (fades out while the camera centre is inside a wallpapered interior). Heavier in Hard Mode.
if (global.gfx_weather && room == global.mission_room && global.background_type != 4)
{
    global.gfx_rain_chk = (global.gfx_rain_chk + 1) mod 8;
    if (global.gfx_rain_chk == 0)
    {
        var tout = (collision_point(vx + (vw * 0.5), vy + (vh * 0.5), oWallpaper, false, true) == noone);
        global.gfx_rain_out = lerp(global.gfx_rain_out, tout, 0.22);
    }
}
else
    global.gfx_rain_out = 0;
if (global.gfx_rain_out > 0.02)
{
    var tnow = current_time;
    var trn = 10 + (12 * global.hard_mode);
    var tband = vw * 0.12;
    var trh = vh + 80;
    var trc = make_color_rgb(150, 180, 220);
    var tra = global.gfx_rain_out * (1 + global.gfx_flash_l);
    draw_set_blend_mode(bm_add);
    for (var r = 0; r < trn; r++)
    {
        var tr1 = abs(frac(sin(r * 12.9898) * 43758.5453));
        var tr2 = abs(frac(sin(r * 39.3468) * 24634.6345));
        var tr3 = abs(frac(sin(r * 73.156) * 13758.5453));
        var trx = vx + (tr1 * tband);
        if ((r mod 2) == 1)
            trx = (vx + vw) - (tr1 * tband);
        var trl = 18 + (tr3 * 20);
        var trry = (vy - 40) + (frac(((tnow * (0.25 + (tr2 * 0.2))) / trh) + tr3) * trh);
        draw_set_alpha(0.05 * tra);
        draw_line_width_colour(trx, trry, trx - (trl * 0.18), trry + trl, 3, trc, trc);
        draw_set_alpha(0.08 * tra);
        draw_line_colour(trx, trry, trx - (trl * 0.18), trry + trl, trc, trc);
    }
    draw_set_blend_mode(bm_normal);
    draw_set_alpha(1);
}
draw_set_colour(c_white);
