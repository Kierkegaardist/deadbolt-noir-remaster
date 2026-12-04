// DEADBOLT: Noir Remaster - floor debris (oGfxMid Draw_0, depth 9, behind characters).
// Settled glass shards and wood splinters; glass twinkles under nearby lamps, gunfire flashes and thunder.
if (!global.gfx_on || !global.gfx_vfx)
    exit;
var vx1 = view_xview[0] - 16;
var vy1 = view_yview[0] - 16;
var vx2 = view_xview[0] + view_wview[0] + 16;
var vy2 = view_yview[0] + view_hview[0] + 16;
// lamp list lives on oGfxEnv
var tenv = noone;
var tln = 0;
if (!global.gfx_ext_active && instance_exists(oGfxEnv))
{
    tenv = instance_find(oGfxEnv, 0);
    if (tenv != noone && instance_exists(tenv))
        tln = tenv.lamp_n;
    else
        tenv = noone;
}
var tfr = global.gfx_dst_frame;
var tflash = global.gfx_flash_l;
var tglass = make_color_rgb(170, 205, 222);
var twood = make_color_rgb(84, 56, 32);
// 1. Bodies (normal blend)
for (var ti = 0; ti < global.gfx_dst_p_max; ti++)
{
    if (global.gfx_dst_p_t[ti] == 2)
    {
        var tx = global.gfx_dst_p_x[ti];
        var ty = global.gfx_dst_p_y[ti];
        if (tx > vx1 && tx < vx2 && ty > vy1 && ty < vy2)
        {
            var tl = global.gfx_dst_p_len[ti] * 0.5;
            var ta = global.gfx_dst_p_ang[ti];
            if (global.gfx_dst_p_k[ti] == 1)
            {
                draw_set_colour(tglass);
                draw_set_alpha(0.45);
            }
            else
            {
                draw_set_colour(twood);
                draw_set_alpha(0.85);
            }
            draw_line(tx - lengthdir_x(tl, ta), ty - lengthdir_y(tl, ta), tx + lengthdir_x(tl, ta), ty + lengthdir_y(tl, ta));
        }
    }
}
// 2. Glass glints (additive). Lamp weight is cached per shard and refreshed every 30 frames, staggered.
draw_set_blend_mode(bm_add);
for (var tj = 0; tj < global.gfx_dst_p_max; tj++)
{
    if (global.gfx_dst_p_t[tj] == 2 && global.gfx_dst_p_k[tj] == 1)
    {
        var gx = global.gfx_dst_p_x[tj];
        var gy = global.gfx_dst_p_y[tj];
        if (gx > vx1 && gx < vx2 && gy > vy1 && gy < vy2)
        {
            if (global.gfx_dst_p_lw[tj] < 0 || ((tfr + tj) mod 30) == 0)
            {
                var gw = 0;
                var gc = c_white;
                for (var li = 0; li < tln; li++)
                {
                    var ldx = tenv.lamp_x[li] - gx;
                    var ldy = tenv.lamp_y[li] - gy;
                    if (abs(ldx) < 180 && abs(ldy) < 180)
                    {
                        var lw = tenv.lamp_br[li] * sqr(1 - min(1, sqrt((ldx * ldx) + (ldy * ldy)) / 180));
                        if (lw > gw)
                        {
                            gw = lw;
                            gc = tenv.lamp_col[li];
                        }
                    }
                }
                global.gfx_dst_p_lw[tj] = gw;
                global.gfx_dst_p_lc[tj] = gc;
            }
            var sw = global.gfx_dst_p_lw[tj];
            var sc = global.gfx_dst_p_lc[tj];
            // transient lights: muzzle flashes, bulb pops, explosions
            for (var pj = 0; pj < global.gfx_pl_max; pj++)
            {
                if (global.gfx_pl_t[pj] > 0)
                {
                    var pdx = global.gfx_pl_x[pj] - gx;
                    var pdy = global.gfx_pl_y[pj] - gy;
                    var pr = global.gfx_pl_r[pj] * 2;
                    if (abs(pdx) < pr && abs(pdy) < pr)
                    {
                        var pw = (global.gfx_pl_t[pj] / max(1, global.gfx_pl_tm[pj])) * (1 - min(1, sqrt((pdx * pdx) + (pdy * pdy)) / pr));
                        if (pw > sw)
                        {
                            sw = pw;
                            sc = global.gfx_pl_c[pj];
                        }
                    }
                }
            }
            if ((tflash * 0.6) > sw)
            {
                sw = tflash * 0.6;
                sc = make_color_rgb(185, 220, 255);
            }
            var spulse = power(max(0, sin((current_time / 300) + global.gfx_dst_p_seed[tj])), 8);
            var salpha = sw * (0.15 + (0.85 * spulse));
            if (salpha > 0.04)
            {
                draw_set_colour(merge_colour(sc, c_white, 0.55));
                draw_set_alpha(min(0.9, salpha));
                draw_point(gx, gy);
                if (spulse > 0.5)
                {
                    draw_set_alpha(min(0.55, salpha * 0.55));
                    draw_line(gx - 2, gy, gx + 3, gy);
                    draw_line(gx, gy - 2, gx, gy + 3);
                }
            }
        }
    }
}
draw_set_blend_mode(bm_normal);
draw_set_alpha(1);
draw_set_colour(c_white);
