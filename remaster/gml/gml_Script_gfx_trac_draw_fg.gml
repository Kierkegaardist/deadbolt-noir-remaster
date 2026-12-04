// DEADBOLT: Noir Remaster - bullet tracers & ricochet sparks foreground draw (room space, over characters:
// oGfxEnvFx Draw_0 at depth -9995). All additive: black = invisible.
if (!global.gfx_on || !global.gfx_vfx)
    exit;
var td_i, td_f, td_k, td_x1, td_y1, td_x2, td_y2, td_a, td_c, td_g, td_tip, td_gw, td_cw, td_ga, td_ca;
draw_set_blend_mode(bm_add);

// ---------- streak segments: wide dim glow + thin core, tail end darker so each step reads as a dart ----------
for (td_i = 0; td_i < global.gfx_trac_sg_max; td_i++)
{
    if (global.gfx_trac_sg_t[td_i] > 0)
    {
        td_f = global.gfx_trac_sg_t[td_i] / global.gfx_trac_sg_tm[td_i];
        td_k = global.gfx_trac_sg_k[td_i];
        td_x1 = global.gfx_trac_sg_x1[td_i];
        td_y1 = global.gfx_trac_sg_y1[td_i];
        td_x2 = global.gfx_trac_sg_x2[td_i];
        td_y2 = global.gfx_trac_sg_y2[td_i];
        if (td_k == 0)
        {
            // suppressed: faint cool silver-blue vapour thread, no hot tip
            td_g = make_color_rgb(110, 150, 210);
            td_c = make_color_rgb(205, 222, 250);
            td_tip = td_c;
            td_gw = 2;
            td_cw = 1;
            td_ga = 0.14;
            td_ca = 0.32;
        }
        else if (td_k == 1)
        {
            // standard: warm brass-gold
            td_g = make_color_rgb(190, 130, 40);
            td_c = make_color_rgb(255, 214, 130);
            td_tip = make_color_rgb(255, 252, 240);
            td_gw = 3;
            td_cw = 1;
            td_ga = 0.3;
            td_ca = 0.85;
        }
        else if (td_k == 2)
        {
            // heavy / shotgun: fiery amber-orange
            td_g = make_color_rgb(215, 85, 15);
            td_c = make_color_rgb(255, 165, 65);
            td_tip = make_color_rgb(255, 232, 185);
            td_gw = 3.5;
            td_cw = 1.4;
            td_ga = 0.35;
            td_ca = 0.85;
        }
        else
        {
            // incoming: crimson-amber
            td_g = make_color_rgb(185, 35, 22);
            td_c = make_color_rgb(255, 118, 68);
            td_tip = make_color_rgb(255, 212, 170);
            td_gw = 3;
            td_cw = 1;
            td_ga = 0.32;
            td_ca = 0.8;
        }
        draw_set_alpha(td_ga * td_f);
        draw_line_width_colour(td_x1, td_y1, td_x2, td_y2, td_gw, merge_colour(c_black, td_g, 0.25), td_g);
        draw_set_alpha(td_ca * td_f * td_f);
        draw_line_width_colour(td_x1, td_y1, td_x2, td_y2, td_cw, merge_colour(c_black, td_c, 0.3), td_c);
        // white-hot leading tip, only on a live bullet's newest step
        if (td_k != 0 && global.gfx_trac_sg_h[td_i] && global.gfx_trac_sg_t[td_i] == global.gfx_trac_sg_tm[td_i])
        {
            td_a = point_direction(td_x1, td_y1, td_x2, td_y2);
            draw_set_alpha(1);
            draw_line_width_colour(td_x2 - lengthdir_x(7, td_a), td_y2 - lengthdir_y(7, td_a), td_x2, td_y2, 1.5, td_c, td_tip);
            draw_circle_colour(td_x2, td_y2, 1.3, td_tip, td_c, false);
        }
    }
}

// ---------- ricochet sparks: short streaks, white-hot when fresh, cooling to orange-gold ----------
for (td_i = 0; td_i < global.gfx_trac_sp_max; td_i++)
{
    if (global.gfx_trac_spt[td_i] > 0)
    {
        td_f = global.gfx_trac_spt[td_i] / global.gfx_trac_sptm[td_i];
        td_x1 = global.gfx_trac_spx[td_i];
        td_y1 = global.gfx_trac_spy[td_i];
        td_c = merge_colour(make_color_rgb(255, 140, 35), make_color_rgb(255, 246, 220), td_f);
        draw_set_alpha(min(1, td_f * 1.6));
        draw_line_width_colour(td_x1, td_y1, td_x1 - (global.gfx_trac_spvx[td_i] * 1.6), td_y1 - (global.gfx_trac_spvy[td_i] * 1.6), 1, td_c, c_black);
    }
}

// ---------- pinpoint impact flash on the wall (2 frames) ----------
td_c = make_color_rgb(255, 238, 190);
for (td_i = 0; td_i < global.gfx_trac_fl_max; td_i++)
{
    if (global.gfx_trac_fl_t[td_i] > 0)
    {
        td_f = global.gfx_trac_fl_t[td_i] / 2;
        td_x1 = global.gfx_trac_fl_x[td_i];
        td_y1 = global.gfx_trac_fl_y[td_i];
        draw_set_alpha(td_f);
        draw_circle_colour(td_x1, td_y1, 2 + (2 * td_f), td_c, c_black, false);
        draw_line_width_colour(td_x1 - 5, td_y1, td_x1 + 5, td_y1, 1, td_c, td_c);
        draw_line_width_colour(td_x1, td_y1 - 4, td_x1, td_y1 + 4, 1, td_c, td_c);
        draw_circle_colour(td_x1, td_y1, 1, c_white, td_c, false);
    }
}
draw_set_blend_mode(bm_normal);
draw_set_alpha(1);
