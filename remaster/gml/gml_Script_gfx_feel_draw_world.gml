// DEADBOLT: Noir Remaster - feel layer world draw (room space, over characters: oGfxEnvFx Draw_0 at depth -9995).
// Vent smoke-form tendrils + eye embers, and glossy headshot blood mist catching the nearest lamp.
if (!global.gfx_on || !global.gfx_vfx)
    exit;
var fw_i, fw_f, fw_x, fw_y, fw_r, fw_c;
// ---------- vent tendrils (one light sample for the whole swarm) ----------
var fw_any = 0;
for (fw_i = 0; fw_i < global.gfx_vent_max; fw_i++)
{
    if (global.gfx_vent_t[fw_i] > 0)
        fw_any = 1;
}
if (fw_any)
{
    var fw_l = gfx_shade_light(global.gfx_vent_ex, global.gfx_vent_ey);
    var fw_ldx = fw_l[0] * 1.5;
    var fw_ldy = fw_l[1] * 1.5;
    var fw_lc = fw_l[2];
    var fw_ls = clamp(fw_l[3], 0.2, 1);
    var fw_dark = make_color_rgb(14, 12, 20);
    var fw_eye = make_color_rgb(200, 240, 255);
    draw_set_blend_mode(bm_normal);
    for (fw_i = 0; fw_i < global.gfx_vent_max; fw_i++)
    {
        if (global.gfx_vent_t[fw_i] > 0 && global.gfx_vent_k[fw_i] == 0)
        {
            fw_f = global.gfx_vent_t[fw_i] / global.gfx_vent_tm[fw_i];
            fw_x = global.gfx_vent_x[fw_i];
            fw_y = global.gfx_vent_y[fw_i];
            fw_r = global.gfx_vent_r[fw_i];
            // tapered smoke ribbon trailing its own velocity
            draw_set_alpha(0.55 * fw_f);
            draw_line_width_colour(fw_x, fw_y, fw_x - (global.gfx_vent_vx[fw_i] * 6), fw_y - (global.gfx_vent_vy[fw_i] * 6), fw_r, fw_dark, fw_dark);
            draw_circle_colour(fw_x, fw_y, fw_r * 0.6, fw_dark, fw_dark, false);
        }
    }
    draw_set_blend_mode(bm_add);
    for (fw_i = 0; fw_i < global.gfx_vent_max; fw_i++)
    {
        if (global.gfx_vent_t[fw_i] > 0)
        {
            fw_f = global.gfx_vent_t[fw_i] / global.gfx_vent_tm[fw_i];
            fw_x = global.gfx_vent_x[fw_i];
            fw_y = global.gfx_vent_y[fw_i];
            if (global.gfx_vent_k[fw_i] == 0)
            {
                // rim light on the lamp-facing edge
                draw_set_alpha(0.22 * fw_f * fw_ls);
                draw_circle_colour(fw_x + fw_ldx, fw_y + fw_ldy, global.gfx_vent_r[fw_i] * 0.45, fw_lc, c_black, false);
            }
            else
            {
                // pale cyan-white eye ember with a short tail
                draw_set_alpha(0.9 * fw_f);
                draw_line_width_colour(fw_x, fw_y, fw_x - (global.gfx_vent_vx[fw_i] * 3), fw_y - (global.gfx_vent_vy[fw_i] * 3), 1, fw_eye, c_black);
                draw_set_alpha(0.35 * fw_f);
                draw_circle_colour(fw_x, fw_y, 3, fw_eye, c_black, false);
            }
        }
    }
}
// ---------- headshot mist ----------
draw_set_blend_mode(bm_normal);
for (fw_i = 0; fw_i < global.gfx_mist_max; fw_i++)
{
    if (global.gfx_mist_t[fw_i] > 0)
    {
        fw_f = global.gfx_mist_t[fw_i] / global.gfx_mist_tm[fw_i];
        fw_x = global.gfx_mist_x[fw_i];
        fw_y = global.gfx_mist_y[fw_i];
        fw_r = global.gfx_mist_r[fw_i];
        fw_c = global.gfx_mist_c[fw_i];
        if (fw_r > 1.5)
        {
            draw_set_alpha(0.32 * fw_f);
            draw_circle_colour(fw_x, fw_y, fw_r, fw_c, fw_c, false);
            draw_set_alpha(0.22 * fw_f);
            draw_circle_colour(fw_x, fw_y, fw_r * 0.55, merge_colour(fw_c, c_black, 0.35), fw_c, false);
        }
        else
        {
            draw_set_alpha(0.85 * fw_f);
            draw_line_width_colour(fw_x, fw_y, fw_x - global.gfx_mist_vx[fw_i], fw_y - global.gfx_mist_vy[fw_i], 1, fw_c, fw_c);
        }
    }
}
// glossy glint: one lamp sample per live cloud (max 28), additive, off-centre toward the light
draw_set_blend_mode(bm_add);
for (fw_i = 0; fw_i < global.gfx_mist_max; fw_i++)
{
    if (global.gfx_mist_t[fw_i] > 0 && global.gfx_mist_r[fw_i] > 1.5)
    {
        fw_f = global.gfx_mist_t[fw_i] / global.gfx_mist_tm[fw_i];
        fw_x = global.gfx_mist_x[fw_i];
        fw_y = global.gfx_mist_y[fw_i];
        fw_r = global.gfx_mist_r[fw_i];
        var fw_ml = gfx_shade_light(fw_x, fw_y);
        draw_set_alpha(0.3 * fw_f * clamp(fw_ml[3], 0.25, 1));
        draw_circle_colour(fw_x + (fw_ml[0] * fw_r * 0.45), fw_y + (fw_ml[1] * fw_r * 0.45), fw_r * 0.35, merge_colour(fw_ml[2], c_white, 0.4), c_black, false);
    }
}
draw_set_blend_mode(bm_normal);
draw_set_alpha(1);
