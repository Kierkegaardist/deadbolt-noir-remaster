// DEADBOLT: Noir Remaster - world-space decal pass behind characters (oGfxEnv Draw_0, after gfx_lamps_scan).
// Bullet craters, blast scorches, glossy blood + drips, rain puddles with ripples & lamp streaks, brass glints.
// Specular highlights come from the strongest nearby lamp in oGfxEnv's lamp list (or a thunder flash).
if (!global.gfx_on)
    exit;
var vx1 = view_xview[0] - 32;
var vy1 = view_yview[0] - 32;
var vx2 = view_xview[0] + view_wview[0] + 32;
var vy2 = view_yview[0] + view_hview[0] + 32;
var tenv = noone;
var tln = 0;
if (instance_exists(oGfxEnv))
{
    tenv = instance_find(oGfxEnv, 0);
    tln = tenv.lamp_n;
}
var tflash = global.gfx_flash_l;
var tvfx = global.gfx_vfx;
// ---------------- NORMAL BLEND ----------------
if (tvfx)
{
    // 1. Craters & scorches
    for (var di = 0; di < global.gfx_dec_max; di++)
    {
        if (global.gfx_dec_t[di])
        {
            var cx = global.gfx_dec_x[di];
            var cy = global.gfx_dec_y[di];
            if (cx > vx1 && cx < vx2 && cy > vy1 && cy < vy2)
            {
                var cs = global.gfx_dec_s[di];
                var ca = global.gfx_dec_a[di];
                if (global.gfx_dec_k[di] == 0)
                {
                    // chipped plaster rim, hairline cracks, dark pit
                    draw_set_colour(make_color_rgb(150, 140, 128));
                    draw_set_alpha(0.25);
                    draw_circle(cx - 0.5, cy - 0.5, cs + 1, true);
                    draw_set_colour(make_color_rgb(18, 16, 16));
                    draw_set_alpha(0.5);
                    draw_circle(cx, cy, cs, false);
                    draw_set_alpha(0.35);
                    for (var cr = 0; cr < 3; cr++)
                    {
                        var cang = ca + (cr * 120) + (sin(ca + cr) * 25);
                        var clen = cs * (1.6 + (((round(ca) * 7) + (cr * 13)) mod 10) / 6);
                        draw_line(cx, cy, cx + lengthdir_x(clen, cang), cy + lengthdir_y(clen, cang));
                    }
                    draw_set_colour(c_black);
                    draw_set_alpha(0.8);
                    draw_circle(cx, cy, cs * 0.45, false);
                }
                else
                {
                    // soft soot scorch with upward smudges
                    draw_set_colour(make_color_rgb(10, 9, 9));
                    draw_set_alpha(0.14);
                    draw_circle(cx, cy, cs, false);
                    draw_circle(cx, cy, cs * 0.7, false);
                    draw_circle(cx, cy, cs * 0.4, false);
                    draw_set_alpha(0.12);
                    for (var cr2 = 0; cr2 < 4; cr2++)
                    {
                        var sang = 60 + (cr2 * 20) + (sin(ca + cr2) * 8);
                        draw_line_width(cx, cy, cx + lengthdir_x(cs * 1.5, sang), cy + lengthdir_y(cs * 1.5, sang), 3);
                    }
                }
            }
        }
    }
    // 2. Blood splatters + drips
    for (var bi = 0; bi < global.gfx_bld_max; bi++)
    {
        if (global.gfx_bld_t[bi])
        {
            var bx = global.gfx_bld_x[bi];
            var by = global.gfx_bld_y[bi];
            if (bx > vx1 && bx < vx2 && by > vy1 && by < vy2)
            {
                var bs = global.gfx_bld_s[bi];
                var bdir = global.gfx_bld_dir[bi];
                var bseed = global.gfx_bld_seed[bi];
                draw_set_colour(global.gfx_bld_c[bi]);
                draw_set_alpha(0.85);
                draw_circle(bx, by, bs, false);
                // satellite droplets thrown along the spray direction
                for (var bn = 0; bn < 4; bn++)
                {
                    var bd = bs * (1.2 + (bn * 0.7));
                    var ba = bdir + (((bseed * (bn + 3)) mod 40) - 20);
                    draw_circle(bx + lengthdir_x(bd, ba), by + lengthdir_y(bd, ba), max(0.6, bs * (0.55 - (bn * 0.1))), false);
                }
                var bdl = global.gfx_bld_drip_len[bi];
                if (bdl > 0.5)
                {
                    var bdx = bx + global.gfx_bld_drip_x[bi];
                    draw_line_width(bdx, by, bdx, by + bdl, max(1, bs * 0.35));
                    draw_circle(bdx, by + bdl, (bs * 0.3) + 0.5, false);
                }
            }
        }
    }
}
// 3. Puddle bodies (dark wet strip on the floor top)
if (global.gfx_weather)
{
    draw_set_colour(make_color_rgb(8, 11, 18));
    draw_set_alpha(0.55);
    for (var qi = 0; qi < global.gfx_pud_n; qi++)
    {
        var qy = global.gfx_pud_y[qi];
        if (global.gfx_pud_x2[qi] > vx1 && global.gfx_pud_x1[qi] < vx2 && qy > vy1 && qy < vy2)
            draw_rectangle(global.gfx_pud_x1[qi], qy - 1, global.gfx_pud_x2[qi], qy, false);
    }
}
// ---------------- ADDITIVE BLEND ----------------
draw_set_blend_mode(bm_add);
if (tvfx)
{
    // 4. Wet gloss on blood
    for (var gi = 0; gi < global.gfx_bld_max; gi++)
    {
        if (global.gfx_bld_t[gi])
        {
            var gx = global.gfx_bld_x[gi];
            var gy = global.gfx_bld_y[gi];
            if (gx > vx1 && gx < vx2 && gy > vy1 && gy < vy2)
            {
                var gw = 0;
                var gdx = 0;
                var gdy = -1;
                var gc = c_white;
                for (var li = 0; li < tln; li++)
                {
                    var ldx = tenv.lamp_x[li] - gx;
                    var ldy = tenv.lamp_y[li] - gy;
                    if (abs(ldx) < 200 && abs(ldy) < 200)
                    {
                        var ld = max(1, sqrt((ldx * ldx) + (ldy * ldy)));
                        var lw = tenv.lamp_br[li] * sqr(1 - min(1, ld / 200));
                        if (lw > gw)
                        {
                            gw = lw;
                            gdx = ldx / ld;
                            gdy = ldy / ld;
                            gc = tenv.lamp_col[li];
                        }
                    }
                }
                if ((tflash * 0.6) > gw)
                {
                    gw = tflash * 0.6;
                    gdx = -0.3;
                    gdy = -0.95;
                    gc = make_color_rgb(185, 220, 255);
                }
                var ga = gw * global.gfx_bld_wet[gi];
                if (ga > 0.03)
                {
                    var gs = global.gfx_bld_s[gi];
                    draw_set_colour(merge_colour(gc, c_white, 0.5));
                    draw_set_alpha(min(0.9, ga));
                    draw_circle(gx + (gdx * gs * 0.4), gy + (gdy * gs * 0.4), max(0.7, gs * 0.3), false);
                    var gdl = global.gfx_bld_drip_len[gi];
                    if (gdl > 2)
                    {
                        var gdxx = gx + global.gfx_bld_drip_x[gi] + sign(gdx);
                        draw_set_alpha(min(0.6, ga * 0.6));
                        draw_line(gdxx, gy + 1, gdxx, gy + gdl);
                    }
                }
            }
        }
    }
    // 5. Brass glints (vanilla still draws the casing sprite; this only adds the twinkle)
    for (var si = 0; si < global.gfx_shl_max; si++)
    {
        if (global.gfx_shl_t[si])
        {
            var sx = global.gfx_shl_x[si];
            var sy = global.gfx_shl_y[si];
            if (sx > vx1 && sx < vx2 && sy > vy1 && sy < vy2)
            {
                var sw = 0;
                var sc = c_white;
                for (var li2 = 0; li2 < tln; li2++)
                {
                    var sdx = tenv.lamp_x[li2] - sx;
                    var sdy = tenv.lamp_y[li2] - sy;
                    if (abs(sdx) < 180 && abs(sdy) < 180)
                    {
                        var sww = tenv.lamp_br[li2] * sqr(1 - min(1, sqrt((sdx * sdx) + (sdy * sdy)) / 180));
                        if (sww > sw)
                        {
                            sw = sww;
                            sc = tenv.lamp_col[li2];
                        }
                    }
                }
                sw = max(sw, tflash * 0.5);
                var spulse = power(max(0, sin((current_time / 260) + global.gfx_shl_seed[si])), 6);
                var sa = sw * (0.2 + (0.8 * spulse));
                if (sa > 0.04)
                {
                    draw_set_colour(merge_colour(sc, make_color_rgb(255, 220, 140), 0.5));
                    draw_set_alpha(min(0.9, sa));
                    draw_point(sx, sy);
                    if (spulse > 0.5)
                    {
                        draw_set_alpha(min(0.6, sa * 0.6));
                        draw_line(sx - 2, sy, sx + 3, sy);
                        draw_line(sx, sy - 2, sx, sy + 3);
                    }
                }
            }
        }
    }
}
// 6. Puddle sheen, lamp reflection streaks & raindrop ripples
if (global.gfx_weather)
{
    var qsky = make_color_rgb(70, 92, 125);
    for (var pq = 0; pq < global.gfx_pud_n; pq++)
    {
        var px1 = global.gfx_pud_x1[pq];
        var px2 = global.gfx_pud_x2[pq];
        var py = global.gfx_pud_y[pq];
        if (px2 > vx1 && px1 < vx2 && py > vy1 && py < vy2)
        {
            draw_set_colour(qsky);
            draw_set_alpha(0.18 + (0.5 * tflash));
            draw_line(px1 + 1, py - 1, px2 - 1, py - 1);
            // lamp streaks: lamps above and roughly over the puddle
            for (var lq = 0; lq < tln; lq++)
            {
                var lqx = tenv.lamp_x[lq];
                var lqh = py - tenv.lamp_y[lq];
                if (lqh > 0 && lqh < 300 && lqx > (px1 - 60) && lqx < (px2 + 60))
                {
                    var rx = clamp(lqx, px1 + 3, px2 - 3);
                    var rw = 4 + (6 * (1 - (lqh / 300))) + sin((current_time / 150) + lq);
                    draw_set_colour(tenv.lamp_col[lq]);
                    draw_set_alpha(0.45 * tenv.lamp_br[lq] * (1 - (lqh / 300)));
                    draw_rectangle(max(px1, rx - rw), py - 1, min(px2, rx + rw), py, false);
                    draw_set_alpha(0.12 * tenv.lamp_br[lq] * (1 - (lqh / 300)));
                    draw_rectangle(max(px1, rx - (rw * 0.4)), py - 4, min(px2, rx + (rw * 0.4)), py - 1, false);
                }
            }
            var rp = global.gfx_pud_rp[pq];
            if (rp >= 0)
            {
                var rr = 1 + (rp * 7);
                var rcx = global.gfx_pud_rx[pq];
                draw_set_colour(make_color_rgb(150, 185, 225));
                draw_set_alpha((1 - rp) * 0.5);
                draw_ellipse(rcx - rr, py - 1 - (rr * 0.25), rcx + rr, py - 1 + (rr * 0.25), true);
                if (rp > 0.3)
                {
                    var rr2 = (rp - 0.3) * 7;
                    draw_set_alpha((1 - rp) * 0.35);
                    draw_ellipse(rcx - rr2, py - 1 - (rr2 * 0.25), rcx + rr2, py - 1 + (rr2 * 0.25), true);
                }
            }
        }
    }
}
draw_set_blend_mode(bm_normal);
draw_set_alpha(1);
draw_set_colour(c_white);
