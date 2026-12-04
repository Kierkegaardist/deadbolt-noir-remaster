// DEADBOLT: Noir Remaster - Standalone Post-Processing Pass (called from oGfxPost Draw_73).
// Runs in application-surface space across rm_main, rm_apt, global.mission_room, rm_stats, etc.
// Includes: Dual-scale Kawase bloom, horizontal anamorphic lens streaks, Sin City shd_noir preset,
// gunshot chromatic split & lens pulse, split-tone contrast + shadow lift, vignette, 35mm grain,
// and [F8] Live Split-Screen Before/After Wipe.
if (!global.gfx_on)
    exit;
if (room == rm_logo)
    exit;
var vx = view_xview[0];
var vy = view_yview[0];
var vw = view_wview[0];
var vh = view_hview[0];
if (vw <= 0 || vh <= 0)
    exit;
var aw = surface_get_width(application_surface);
var ah = surface_get_height(application_surface);
if (aw != post_aw || ah != post_ah)
{
    event_user(0);
    post_aw = aw;
    post_ah = ah;
}
var hw = max(1, aw div 2);
var hh = max(1, ah div 2);
var qw = max(1, aw div 4);
var qh = max(1, ah div 4);
var ew = max(1, aw div 8);
var eh = max(1, ah div 8);
draw_set_alpha(1);
draw_set_colour_write_enable(true, true, true, true);
draw_set_blend_mode(bm_normal);
texture_set_interpolation(true);
if (!surface_exists(s_half)) s_half = surface_create(hw, hh);
if (!surface_exists(q_a)) q_a = surface_create(qw, qh);
if (!surface_exists(q_b)) q_b = surface_create(qw, qh);
if (!surface_exists(e_a)) e_a = surface_create(ew, eh);
if (!surface_exists(e_b)) e_b = surface_create(ew, eh);
if (!surface_exists(s_full)) s_full = surface_create(aw, ah);
if (!surface_exists(s_streak)) s_streak = surface_create(qw, qh);
if (global.gfx_split && !surface_exists(s_orig)) s_orig = surface_create(aw, ah);
if (!surface_exists(s_edge))
{
    s_edge = surface_create(256, 144);
    if (surface_exists(s_edge))
    {
        surface_set_target(s_edge);
        draw_clear(c_white);
        var trx = 128 * sqrt(2);
        var tey = 72 * sqrt(2);
        for (var ri = 0; ri < 32; ri++)
        {
            var tr0 = (ri / 32) * 1.05;
            var tr1 = ((ri + 1) / 32) * 1.05;
            var tf0 = sqr(clamp((tr0 - 0.35) / 0.65, 0, 1));
            var tf1 = sqr(clamp((tr1 - 0.35) / 0.65, 0, 1));
            var tc0 = make_colour_rgb(255 * tf0, 255 * tf0, 255 * tf0);
            var tc1 = make_colour_rgb(255 * tf1, 255 * tf1, 255 * tf1);
            draw_primitive_begin(pr_trianglestrip);
            for (var j = 0; j <= 48; j++)
            {
                var ta = (j / 48) * 2 * pi;
                draw_vertex_colour(128 + (cos(ta) * trx * tr0), 72 - (sin(ta) * tey * tr0), tc0, 1);
                draw_vertex_colour(128 + (cos(ta) * trx * tr1), 72 - (sin(ta) * tey * tr1), tc1, 1);
            }
            draw_primitive_end();
        }
        surface_reset_target();
    }
}
if (!surface_exists(s_noise))
{
    s_noise = surface_create(128, 128);
    if (surface_exists(s_noise))
    {
        surface_set_target(s_noise);
        draw_clear(c_black);
        for (var nx = 0; nx < 128; nx++)
            for (var ny = 0; ny < 128; ny++)
            {
                var tn = 255 * sqr(random(1));
                draw_point_colour(nx, ny, make_colour_rgb(tn, tn, tn));
            }
        surface_reset_target();
    }
}
var tok = surface_exists(s_half) && surface_exists(q_a) && surface_exists(q_b) && surface_exists(e_a) && surface_exists(e_b) && surface_exists(s_full) && surface_exists(s_edge) && surface_exists(s_noise) && surface_exists(s_streak);
if (tok)
{
    var tsx = vw / aw;
    var tsy = vh / ah;
    // Capture untouched frame for [F8] Live Split-Screen comparison
    if (global.gfx_split && surface_exists(s_orig))
        surface_copy(s_orig, 0, 0, application_surface);
    // 1. BRIGHT PASS (box-filtered to 1/4, half-desat, d^6 highlight isolation)
    var tb_gain = global.gfx_bloom;
    if (tb_gain > 0.02)
    {
        draw_set_blend_mode_ext(bm_one, bm_zero);
        surface_set_target(s_half);
        draw_surface_ext(application_surface, 0, 0, hw / aw, hh / ah, 0, c_white, 1);
        surface_reset_target();
        surface_set_target(q_a);
        draw_surface_ext(s_half, 0, 0, qw / hw, qh / hh, 0, c_white, 1);
        surface_reset_target();
        surface_set_target(q_b);
        shader_set(shd_desat);
        draw_surface(q_a, 0, 0);
        shader_reset();
        surface_reset_target();
        surface_set_target(q_a);
        draw_surface(q_b, 0, 0);
        draw_set_blend_mode_ext(bm_dest_colour, bm_zero);
        draw_surface(q_b, 0, 0);
        surface_reset_target();
        surface_set_target(q_b);
        draw_set_blend_mode_ext(bm_one, bm_zero);
        draw_surface(q_a, 0, 0);
        draw_set_blend_mode_ext(bm_dest_colour, bm_zero);
        draw_surface(q_a, 0, 0);
        draw_surface(q_a, 0, 0);
        surface_reset_target();
        // 2. DUAL-SCALE KAWASE BLUR (1/4 tight bloom + 1/8 wide atmospheric haze)
        var tq = make_colour_rgb(64, 64, 64);
        draw_set_blend_mode_ext(bm_one, bm_one);
        surface_set_target(q_a);
        draw_clear(c_black);
        draw_surface_ext(q_b, -1.5, -1.5, 1, 1, 0, tq, 1);
        draw_surface_ext(q_b, 1.5, -1.5, 1, 1, 0, tq, 1);
        draw_surface_ext(q_b, -1.5, 1.5, 1, 1, 0, tq, 1);
        draw_surface_ext(q_b, 1.5, 1.5, 1, 1, 0, tq, 1);
        surface_reset_target();
        surface_set_target(q_b);
        draw_clear(c_black);
        draw_surface_ext(q_a, -2.5, -2.5, 1, 1, 0, tq, 1);
        draw_surface_ext(q_a, 2.5, -2.5, 1, 1, 0, tq, 1);
        draw_surface_ext(q_a, -2.5, 2.5, 1, 1, 0, tq, 1);
        draw_surface_ext(q_a, 2.5, 2.5, 1, 1, 0, tq, 1);
        surface_reset_target();
        if (global.gfx_qual > 0)
        {
            draw_set_blend_mode_ext(bm_one, bm_zero);
            surface_set_target(e_a);
            draw_surface_ext(q_b, 0, 0, ew / qw, eh / qh, 0, c_white, 1);
            surface_reset_target();
            draw_set_blend_mode_ext(bm_one, bm_one);
            surface_set_target(e_b);
            draw_clear(c_black);
            draw_surface_ext(e_a, -1.5, -1.5, 1, 1, 0, tq, 1);
            draw_surface_ext(e_a, 1.5, -1.5, 1, 1, 0, tq, 1);
            draw_surface_ext(e_a, -1.5, 1.5, 1, 1, 0, tq, 1);
            draw_surface_ext(e_a, 1.5, 1.5, 1, 1, 0, tq, 1);
            surface_reset_target();
            surface_set_target(e_a);
            draw_clear(c_black);
            draw_surface_ext(e_b, -2.5, -2.5, 1, 1, 0, tq, 1);
            draw_surface_ext(e_b, 2.5, -2.5, 1, 1, 0, tq, 1);
            draw_surface_ext(e_b, -2.5, 2.5, 1, 1, 0, tq, 1);
            draw_surface_ext(e_b, 2.5, 2.5, 1, 1, 0, tq, 1);
            surface_reset_target();
            // 2b. HORIZONTAL ANAMORPHIC LENS STREAK
            var tsn = make_colour_rgb(128, 128, 128);
            var tsf = make_colour_rgb(64, 64, 64);
            surface_set_target(q_a);
            draw_clear(c_black);
            draw_surface_ext(q_b, -2, 0, 1, 1, 0, tsn, 1);
            draw_surface_ext(q_b, 2, 0, 1, 1, 0, tsn, 1);
            draw_surface_ext(q_b, -6, 0, 1, 1, 0, tsf, 1);
            draw_surface_ext(q_b, 6, 0, 1, 1, 0, tsf, 1);
            surface_reset_target();
            surface_set_target(s_streak);
            draw_clear(c_black);
            draw_surface_ext(q_a, -12, 0, 1, 1, 0, tsn, 1);
            draw_surface_ext(q_a, 12, 0, 1, 1, 0, tsn, 1);
            draw_surface_ext(q_a, -24, 0, 1, 1, 0, tsf, 1);
            draw_surface_ext(q_a, 24, 0, 1, 1, 0, tsf, 1);
            surface_reset_target();
        }
    }
    draw_set_colour_write_enable(true, true, true, false);
    texture_set_interpolation(false);
    // 3. CHROMATIC SPLIT on gunshots / explosions / lightning
    var tcd = round(max(global.gfx_kick * 1.8, (global.gfx_flash_l - 0.5) * 2.5));
    if (menu_open) tcd = 0;
    if (tcd >= 1)
    {
        surface_copy(s_full, 0, 0, application_surface);
        draw_set_blend_mode_ext(bm_one, bm_zero);
        draw_set_colour_write_enable(true, false, false, false);
        draw_surface_ext(s_full, vx + (tcd * tsx), vy, tsx, tsy, 0, c_white, 1);
        draw_set_colour_write_enable(false, false, true, false);
        draw_surface_ext(s_full, vx - (tcd * tsx), vy, tsx, tsy, 0, c_white, 1);
        draw_set_colour_write_enable(true, true, true, false);
    }
    // 4. SIN CITY NOIR (preset 2): shd_noir selective-red monochrome
    if (g_noir > 0.02)
    {
        var tnk = round(255 * clamp(g_noir, 0, 1));
        var tni = 255 - tnk;
        surface_copy(s_full, 0, 0, application_surface);
        draw_set_alpha(1);
        draw_set_blend_mode_ext(bm_zero, bm_src_colour);
        draw_set_colour(make_colour_rgb(tni, tni, tni));
        draw_rectangle(vx - 1, vy - 1, vx + vw + 1, vy + vh + 1, false);
        draw_set_blend_mode_ext(bm_one, bm_one);
        if (shader_is_compiled(shd_noir))
        {
            shader_set(shd_noir);
            draw_surface_ext(s_full, vx, vy, tsx, tsy, 0, make_colour_rgb(tnk, tnk, tnk), 1);
            shader_reset();
        }
        draw_set_blend_mode(bm_normal);
    }
    // 5. SPLIT-TONE CONTRAST + TINT
    var tk = clamp(g_k, 0, 0.55);
    var tkg = round(255 * (1 - tk));
    var tkc = round(255 * tk);
    draw_set_colour_write_enable(true, true, true, true);
    surface_set_target(s_full);
    draw_clear(make_colour_rgb(tkg, tkg, tkg));
    draw_set_blend_mode_ext(bm_one, bm_one);
    draw_surface_ext(application_surface, 0, 0, 1, 1, 0, make_colour_rgb(tkc, tkc, tkc), 1);
    surface_reset_target();
    draw_set_colour_write_enable(true, true, true, false);
    draw_set_blend_mode_ext(bm_dest_colour, bm_zero);
    draw_surface_ext(s_full, vx, vy, tsx, tsy, 0, make_colour_rgb(255 * clamp(g_tr, 0, 1), 255 * clamp(g_tg, 0, 1), 255 * clamp(g_tb, 0, 1)), 1);
    // 6. SHADOW LIFT
    draw_set_blend_mode(bm_add);
    draw_set_colour(make_colour_rgb(255 * clamp(g_lr, 0, 0.2), 255 * clamp(g_lg, 0, 0.2), 255 * clamp(g_lb, 0, 0.2)));
    draw_rectangle(vx - 1, vy - 1, vx + vw + 1, vy + vh + 1, false);
    // 7. BLOOM + WIDE HAZE + ANAMORPHIC STREAKS
    if (tb_gain > 0.02)
    {
        texture_set_interpolation(true);
        draw_set_blend_mode_ext(bm_one, bm_one);
        var tbm = tb_gain;
        if (menu_open) tbm *= 0.45;
        var tg1 = clamp((g_b1 + (global.gfx_flash_l * 0.45)) * tbm, 0, 1);
        var tg2 = clamp((g_b2 + (global.gfx_flash_l * 0.28)) * tbm, 0, 1);
        var tbr = clamp(g_br, 0, 1);
        var tbg = clamp(g_bg, 0, 1);
        var tbb = clamp(g_bb, 0, 1);
        draw_surface_ext(q_b, vx, vy, vw / qw, vh / qh, 0, make_colour_rgb(255 * tg1 * tbr, 255 * tg1 * tbg, 255 * tg1 * tbb), 1);
        var tsa = clamp(g_st * tbm * (1 + global.gfx_flash_l), 0, 1);
        if (global.gfx_qual > 0) // (LOW skips the wide bloom and the streak)
            draw_surface_ext(e_a, vx, vy, vw / ew, vh / eh, 0, make_colour_rgb(255 * tg2 * tbr, 255 * tg2 * tbg, 255 * tg2 * tbb), 1);
        if (tsa > 0.01 && global.gfx_qual > 0)
            draw_surface_ext(s_streak, vx, vy, vw / qw, vh / qh, 0, make_colour_rgb(255 * tsa * clamp(g_sr, 0, 1), 255 * tsa * clamp(g_sg, 0, 1), 255 * tsa * clamp(g_sb, 0, 1)), 1);
    }
    // 8. VIGNETTE
    draw_set_blend_mode_ext(bm_zero, bm_inv_src_colour);
    var tv = round(255 * clamp(g_vig, 0, 0.85));
    draw_surface_ext(s_edge, vx, vy, vw / 256, vh / 144, 0, make_colour_rgb(tv, tv, tv), 1);
    // 9. 35MM FILM GRAIN (scaled by global.gfx_grain)
    var tgr_s = clamp(round(18 * global.gfx_grain * (1 + (0.4 * (global.gfx_preset == 3)))), 0, 42);
    if (tgr_s > 0)
    {
        texture_set_interpolation(false);
        texture_set_repeat(true);
        var tgr = make_colour_rgb(tgr_s, tgr_s, tgr_s);
        var tu = irandom(127) / 128;
        var tvv = irandom(127) / 128;
        var tuw = aw / 128;
        var tvh = ah / 128;
        draw_primitive_begin_texture(pr_trianglestrip, surface_get_texture(s_noise));
        draw_vertex_texture_colour(vx, vy, tu, tvv, tgr, 1);
        draw_vertex_texture_colour(vx + vw, vy, tu + tuw, tvv, tgr, 1);
        draw_vertex_texture_colour(vx, vy + vh, tu, tvv + tvh, tgr, 1);
        draw_vertex_texture_colour(vx + vw, vy + vh, tu + tuw, tvv + tvh, tgr, 1);
        draw_primitive_end();
        texture_set_repeat(false);
    }
    // 10. [F8] LIVE SPLIT-SCREEN BEFORE / AFTER WIPE
    if (global.gfx_split && surface_exists(s_orig))
    {
        var tsp_px = clamp(round(aw * global.gfx_split_x), 1, aw - 1);
        var tsp_wx = vx + (vw * global.gfx_split_x);
        draw_set_blend_mode(bm_normal);
        draw_set_colour_write_enable(true, true, true, false);
        draw_surface_part_ext(s_orig, 0, 0, tsp_px, ah, vx, vy, tsx, tsy, c_white, 1);
        draw_set_colour(make_color_rgb(245, 205, 95));
        draw_line(tsp_wx, vy, tsp_wx, vy + vh);
        draw_set_font(fontTiny);
        draw_set_valign(fa_top);
        draw_set_halign(fa_right);
        draw_set_colour(c_black);
        draw_text(tsp_wx - 7, vy + 15, "CLASSIC");
        draw_set_colour(c_ltgray);
        draw_text(tsp_wx - 8, vy + 14, "CLASSIC");
        draw_set_halign(fa_left);
        draw_set_colour(c_black);
        draw_text(tsp_wx + 9, vy + 15, "NOIR REMASTER");
        draw_set_colour(make_color_rgb(255, 215, 100));
        draw_text(tsp_wx + 8, vy + 14, "NOIR REMASTER");
    }
}
draw_set_blend_mode(bm_normal);
draw_set_colour_write_enable(true, true, true, true);
texture_set_interpolation(false);
draw_set_colour(c_white);
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
