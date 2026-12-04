// oGfxPost scope: [F10] Interactive Noir Remaster Config Overlay (12 live-tunable rows + live FPS readout).
var vx = view_xview[0];
var vy = view_yview[0];
var vw = view_wview[0];
var pw = 324;
var ph = 336;
var px1 = (vx + vw) - pw - 16;
var py1 = vy + 16;
var tgold = make_color_rgb(245, 205, 95);
draw_set_alpha(0.88);
draw_set_colour(make_color_rgb(15, 16, 24));
draw_rectangle(px1, py1, px1 + pw, py1 + ph, false);
draw_set_alpha(1);
draw_set_colour(tgold);
draw_rectangle(px1, py1, px1 + pw, py1 + ph, true);
draw_rectangle(px1 + 1, py1 + 1, px1 + pw - 1, py1 + 3, false);
draw_set_font(fontSmall);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_colour(tgold);
draw_text(px1 + 12, py1 + 10, "NOIR REMASTER CONFIG");
draw_set_font(fontTiny);
draw_set_halign(fa_right);
draw_set_colour(c_gray);
draw_text(px1 + pw - 12, py1 + 13, string(fps) + " FPS   [F10] CLOSE");
var tlab;
var tval;
tlab[0] = "REMASTER ENGINE";
if (global.gfx_on) tval[0] = "ON"; else tval[0] = "CLASSIC";
tlab[1] = "QUALITY TIER";
tval[1] = global.gfx_qual_name[clamp(global.gfx_qual, 0, 2)];
tlab[2] = "FILM PRESET";
tval[2] = global.gfx_preset_name[global.gfx_preset];
tlab[3] = "BLOOM & STREAKS";
tval[3] = string(round(global.gfx_bloom * 100)) + "%";
tlab[4] = "VOLUMETRIC LIGHTS";
tval[4] = string(round(global.gfx_vol * 100)) + "%";
tlab[5] = "35MM FILM GRAIN";
tval[5] = string(round(global.gfx_grain * 100)) + "%";
tlab[6] = "MULTI-LIGHT GI";
if (global.gfx_gi_on) tval[6] = "ON"; else tval[6] = "OFF";
tlab[7] = "CAST SHADOWS";
if (global.gfx_cshad_on) tval[7] = "ON"; else tval[7] = "OFF";
tlab[8] = "RELIEF & RIM SHADE";
if (global.gfx_shade) tval[8] = "ON"; else tval[8] = "OFF";
tlab[9] = "STORM & ATMOSPHERE";
if (global.gfx_weather) tval[9] = "ON"; else tval[9] = "OFF";
tlab[10] = "COMBAT & DECAL VFX";
if (global.gfx_vfx) tval[10] = "ON"; else tval[10] = "OFF";
tlab[11] = "NOIR AIM RETICLE";
if (global.gfx_hud_remaster) tval[11] = "ON"; else tval[11] = "OFF";
for (var ri = 0; ri < 12; ri++)
{
    var ry = py1 + 36 + (ri * 22);
    var rsel = (menu_sel == ri);
    if (rsel)
    {
        draw_set_alpha(0.32);
        draw_set_colour(tgold);
        draw_rectangle(px1 + 6, ry - 2, px1 + pw - 6, ry + 16, false);
        draw_set_alpha(1);
    }
    draw_set_halign(fa_left);
    draw_set_colour(c_ltgray);
    if (rsel) draw_set_colour(c_white);
    draw_text(px1 + 14, ry + 1, tlab[ri]);
    draw_set_halign(fa_right);
    draw_set_colour(make_color_rgb(135, 210, 245));
    if (rsel) draw_set_colour(tgold);
    draw_text(px1 + pw - 14, ry + 1, "< " + tval[ri] + " >");
}
draw_set_halign(fa_center);
draw_set_colour(c_gray);
draw_text(px1 + (pw * 0.5), py1 + ph - 28, "UP/DOWN select   LEFT/RIGHT tune");
draw_text(px1 + (pw * 0.5), py1 + ph - 15, "[F9] toggle   [F8] split-screen wipe");
draw_set_halign(fa_left);
draw_set_colour(c_white);
draw_set_alpha(1);
