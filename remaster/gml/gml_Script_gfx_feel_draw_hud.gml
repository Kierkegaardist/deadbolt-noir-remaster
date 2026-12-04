// DEADBOLT: Noir Remaster - dynamic stealth-noir aim reticle accent & kill confirmation pulse.
// (Corner HUD boxes removed to keep vanilla DEADBOLT's clean floating minimalist HUD uncluttered.)
if (!global.gfx_on || !global.gfx_hud_remaster)
    exit;
draw_set_blend_mode(bm_normal);
// ---------- reticle accent (missions, mouse aim, a loaded gun) ----------
if (room == global.mission_room && !instance_exists(oCutscene) && !instance_exists(oSniperPlayer) && !global.gamepad_on)
{
    var fh_ok = 0;
    var fh_wc = 4;
    var fh_bul = 0;
    var fh_px = 0;
    var fh_py = 0;
    var fh_pxs = 1;
    var fh_st = 0;
    with (oP)
    {
        if (!fh_ok)
        {
            fh_ok = 1;
            fh_wc = weapon_current;
            fh_bul = bullets;
            fh_px = floor(x);
            fh_py = floor(y);
            fh_pxs = image_xscale;
            fh_st = state;
        }
    }
    if (fh_ok && fh_wc != 4 && fh_bul > 0)
    {
        var fh_mx = floor(mouse_x);
        var fh_my = floor(mouse_y);
        // same cone as vanilla's spread circle, fed the smoothed recoil
        var fh_rad = tan(degtorad((global.weapon[fh_wc, 0] + global.gfx_ret_spread) / 2)) * point_distance(mouse_x, mouse_y, fh_px + (4 * fh_pxs), fh_py - 10);
        var fh_lk = clamp((global.gfx_ret_lock - 0.35) / 0.4, 0, 1);
        var fh_in = fh_rad + 2 - fh_lk;
        var fh_out = fh_rad + 6 - fh_lk;
        var fh_ra = 0.3;
        if (fh_st == 8)
            fh_ra = 0.75;
        var fh_col = merge_colour(make_color_rgb(220, 224, 232), make_color_rgb(255, 196, 84), fh_lk);
        draw_set_alpha(fh_ra);
        draw_line_colour(fh_mx - fh_in, fh_my, fh_mx - fh_out, fh_my, fh_col, fh_col);
        draw_line_colour(fh_mx + fh_in, fh_my, fh_mx + fh_out, fh_my, fh_col, fh_col);
        draw_line_colour(fh_mx, fh_my - fh_in, fh_mx, fh_my - fh_out, fh_col, fh_col);
        draw_line_colour(fh_mx, fh_my + fh_in, fh_mx, fh_my + fh_out, fh_col, fh_col);
        if (global.gfx_kill_pulse > 0)
        {
            draw_set_alpha(0.5 * global.gfx_kill_pulse);
            draw_set_colour(make_color_rgb(190, 30, 36));
            draw_circle(fh_mx, fh_my, fh_out + 2 + (10 * (1 - global.gfx_kill_pulse)), true);
        }
    }
}
draw_set_alpha(1);
draw_set_colour(c_white);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
