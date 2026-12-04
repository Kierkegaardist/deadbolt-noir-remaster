// oGfxPost Draw_73: Runs standalone Noir Remaster water/heat/lens-rain shaders + post-processing
//, plus [F9]/[F8] banners & [F10] Remaster Config on screen.
if (!global.gfx_ext_active)
{
    gfx_gi_draw();
    gfx_shd_water_draw();
    gfx_shd_heat_draw();
    gfx_post_draw();
}
var vx = view_xview[0];
var vy = view_yview[0];
var vw = view_wview[0];
var vh = view_hview[0];
if (menu_open)
    gfx_menu_draw();
if (note_t > 0 && note_msg != "")
{
    draw_set_font(fontSmall);
    draw_set_halign(fa_center);
    draw_set_valign(fa_top);
    var tna = min(1, note_t / 22);
    var tnx = vx + (vw * 0.5);
    var tny = (vy + vh) - 62;
    var tnw = (string_width(note_msg) * 0.5) + 12;
    draw_set_alpha(0.78 * tna);
    draw_set_colour(make_color_rgb(14, 15, 22));
    draw_rectangle(tnx - tnw, tny - 5, tnx + tnw, tny + string_height(note_msg) + 5, false);
    draw_set_colour(make_color_rgb(240, 198, 92));
    draw_rectangle(tnx - tnw, tny - 5, tnx + tnw, tny + string_height(note_msg) + 5, true);
    draw_set_alpha(tna);
    draw_set_colour(c_white);
    draw_text(tnx, tny, note_msg);
    draw_set_halign(fa_left);
    draw_set_alpha(1);
}
