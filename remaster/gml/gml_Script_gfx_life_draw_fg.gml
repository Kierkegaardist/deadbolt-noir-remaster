// DEADBOLT: Noir Remaster - cold breath (oGfxEnvFx Draw_0, depth -9995).
// Soft two-layer puffs that swell and fade; combined core alpha stays under 0.16 so the pixel art reads through.
if (!global.gfx_on || !global.gfx_weather)
    exit;
var vx1 = view_xview[0] - 16;
var vy1 = view_yview[0] - 16;
var vx2 = view_xview[0] + view_wview[0] + 16;
var vy2 = view_yview[0] + view_hview[0] + 16;
for (var ti = 0; ti < global.gfx_lf_b_max; ti++)
{
    var tt = global.gfx_lf_b_t[ti];
    if (tt > 0)
    {
        var tx = global.gfx_lf_b_x[ti];
        var ty = global.gfx_lf_b_y[ti];
        if (tx > vx1 && tx < vx2 && ty > vy1 && ty < vy2)
        {
            var tk = 1 - (tt / global.gfx_lf_b_tm[ti]); // 0 -> 1 over the puff's life
            var tr = global.gfx_lf_b_r[ti] + (5 * sqrt(tk));
            var ta = global.gfx_lf_b_a[ti] * min(1, tk * 6) * (1 - tk) * 0.55;
            if (ta > 0.004)
            {
                draw_set_colour(global.gfx_lf_b_c[ti]);
                draw_set_alpha(ta);
                draw_circle(tx, ty, tr, false);
                draw_circle(tx + 0.5, ty - 0.5, tr * 0.6, false);
            }
        }
    }
}
draw_set_alpha(1);
draw_set_colour(c_white);
