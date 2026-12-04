// DEADBOLT: Noir Remaster - blood pools (oGfxMid Draw_0, depth 9, right behind characters and ragdolls).
// Thin floor-hugging pool on the floor line (y = top row of pB) + a wet specular strip lit by the strongest
// base-game lamp, muzzle flashes / bulb pops (gfx_pl ring) or lightning (gfx_flash_l).
if (!global.gfx_on || !global.gfx_vfx || !global.gore_on)
    exit;
var vx1 = view_xview[0] - 32;
var vy1 = view_yview[0] - 16;
var vx2 = view_xview[0] + view_wview[0] + 32;
var vy2 = view_yview[0] + view_hview[0] + 16;
var tfr = global.gfx_lf_frame;
var tlamps = !global.gfx_ext_active;
var tflash = global.gfx_flash_l;
var ti, tx, ty, tw, th;
// 1. Pool bodies (normal blend): lip row above, full row on top of the floor, faint seep into the floor's top edge
for (ti = 0; ti < global.gfx_lf_p_max; ti++)
{
    if (global.gfx_lf_p_on[ti])
    {
        tx = global.gfx_lf_p_x[ti];
        ty = global.gfx_lf_p_y[ti];
        if (tx > vx1 && tx < vx2 && ty > vy1 && ty < vy2)
        {
            th = global.gfx_lf_p_w[ti] * 0.5;
            draw_set_colour(global.gfx_lf_p_c[ti]);
            draw_set_alpha(0.78);
            draw_rectangle(round(tx - th), ty - 1, round(tx + th), ty - 1, false);
            draw_set_alpha(0.6);
            draw_rectangle(round(tx - (th * 0.62)), ty - 2, round(tx + (th * 0.62)), ty - 2, false);
            draw_set_alpha(0.32);
            draw_rectangle(round(tx - th + 1), ty, round(tx + th - 1), ty, false);
        }
    }
}
// 2. Wet specular (additive). Lamp weight cached per pool, refreshed every 30 frames staggered.
draw_set_blend_mode(bm_add);
for (ti = 0; ti < global.gfx_lf_p_max; ti++)
{
    if (global.gfx_lf_p_on[ti])
    {
        tx = global.gfx_lf_p_x[ti];
        ty = global.gfx_lf_p_y[ti];
        if (tx > vx1 && tx < vx2 && ty > vy1 && ty < vy2)
        {
            if (global.gfx_lf_p_lw[ti] < 0 || ((tfr + ti) mod 30) == 0)
            {
                var gw = 0;
                var gc = c_white;
                var gx = tx;
                if (tlamps)
                {
                    with (oGfxEnv)
                    {
                        for (var li = 0; li < lamp_n; li++)
                        {
                            var ldx = lamp_x[li] - tx;
                            var ldy = lamp_y[li] - ty;
                            if (abs(ldx) < 180 && abs(ldy) < 180)
                            {
                                var lw = lamp_br[li] * sqr(1 - min(1, sqrt((ldx * ldx) + (ldy * ldy)) / 180));
                                if (lw > gw)
                                {
                                    gw = lw;
                                    gc = lamp_col[li];
                                    gx = lamp_x[li];
                                }
                            }
                        }
                    }
                }
                global.gfx_lf_p_lw[ti] = gw;
                global.gfx_lf_p_lc[ti] = gc;
                global.gfx_lf_p_lx[ti] = gx;
            }
            var sw = global.gfx_lf_p_lw[ti];
            var sc = global.gfx_lf_p_lc[ti];
            var sx = global.gfx_lf_p_lx[ti];
            for (var pj = 0; pj < global.gfx_pl_max; pj++)
            {
                if (global.gfx_pl_t[pj] > 0)
                {
                    var pdx = global.gfx_pl_x[pj] - tx;
                    var pdy = global.gfx_pl_y[pj] - ty;
                    var pr = global.gfx_pl_r[pj] * 2;
                    if (abs(pdx) < pr && abs(pdy) < pr)
                    {
                        var pw = (global.gfx_pl_t[pj] / max(1, global.gfx_pl_tm[pj])) * (1 - min(1, sqrt((pdx * pdx) + (pdy * pdy)) / pr));
                        if (pw > sw)
                        {
                            sw = pw;
                            sc = global.gfx_pl_c[pj];
                            sx = global.gfx_pl_x[pj];
                        }
                    }
                }
            }
            if ((tflash * 0.6) > sw)
            {
                sw = tflash * 0.6;
                sc = make_color_rgb(185, 220, 255);
                sx = tx;
            }
            var salpha = sw * 0.42 * (0.85 + (0.15 * sin((current_time / 420) + global.gfx_lf_p_seed[ti])));
            if (salpha > 0.03)
            {
                tw = global.gfx_lf_p_w[ti];
                // highlight sits on the pool's top surface, leaning toward the light
                var hx = tx + clamp((sx - tx) * 0.06, -tw * 0.25, tw * 0.25);
                var hh = max(1, tw * 0.18);
                draw_set_colour(merge_colour(sc, c_white, 0.5));
                draw_set_alpha(min(0.6, salpha));
                draw_rectangle(round(hx - hh), ty - 2, round(hx + hh), ty - 2, false);
                draw_set_alpha(min(0.3, salpha * 0.5));
                draw_rectangle(round(hx - (hh * 2)), ty - 1, round(hx + (hh * 2)), ty - 1, false);
            }
        }
    }
}
draw_set_blend_mode(bm_normal);
draw_set_alpha(1);
draw_set_colour(c_white);
