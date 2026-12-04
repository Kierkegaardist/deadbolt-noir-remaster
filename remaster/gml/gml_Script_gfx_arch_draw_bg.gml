// oGfxEnv Draw_0 (depth 900: in front of vanilla bgSkyline1/bgDocks1, behind oB walls & oWallpaper interiors,
// so it only shows through windows and open sky). 3-tier parallax cityscape.
// The silhouettes and lit windows are baked into surfaces covering the view plus 256px each side
// of each tier's parallax space, and only re-baked when the tier has drifted past that margin (or the view / mission
// changed, or the surfaces were lost); the windows' twinkle re-bakes one tier a second. Per frame: 6 surface blits +
// the live beacons, rooftop steam and street headlights. Silhouettes are baked as a white mask, drawn
// tinted (lightning lifts them toward the storm colour) at their tier's alpha; windows baked additively, drawn bm_one.
if (!(room == global.mission_room && global.background_type != 4))
    exit;
var vx = view_xview[0];
var vy = view_yview[0];
var vw = view_wview[0];
var vh = view_hview[0];
var tsd = global.gfx_sky_seed;
var tnow = current_time;
var tfl = global.gfx_flash_l;
var tred = make_color_rgb(255, 38, 28);
var tlit = make_color_rgb(80, 96, 130);
var tm = 256; // margin each side, in a tier's parallax space
var tkey = string(tsd) + "|" + string(global.background_type) + "|" + string(vw) + "|" + string(vh) + "|" + global.current_room_string;
if (global.gfx_sky_key != tkey)
{
    global.gfx_sky_key = tkey;
    for (var tq0 = 0; tq0 < 3; tq0++)
        global.gfx_sky_to[tq0] = -999999;
}
var trs = string_lower(global.current_room_string);
var twc = make_color_rgb(255, 196, 120);
if (global.background_type == 3 || string_pos("lv3_", trs) == 1)
    twc = make_color_rgb(150, 225, 230);
else if (string_pos("lv2_", trs) == 1)
    twc = make_color_rgb(255, 110, 190);
var ttv = make_color_rgb(110, 145, 255);
for (var tier = 0; tier < 3; tier++)
{
    var tf = 0.12 + (tier * 0.16);
    var tcw = 30 + (tier * 14);
    var thm = vh * (0.42 - (tier * 0.1));
    var tvp = clamp((room_height - (vy + vh)) * tf * 0.35, 0, vh * 0.6);
    var tbase = vy + vh + 4 + tvp;
    var tcol = make_color_rgb(26, 30, 44);
    var talp = 0.34;
    if (tier == 1)
    {
        tcol = make_color_rgb(17, 19, 28);
        talp = 0.44;
    }
    else if (tier == 2)
    {
        tcol = make_color_rgb(9, 10, 15);
        talp = 0.55;
    }
    var to = vx * tf;
    var sw = ceil(vw + (2 * tm));
    var sh = ceil((thm * 1.3) + 24);
    var tsil = (abs(to - global.gfx_sky_to[tier]) > (tm - 4) || !surface_exists(global.gfx_sky_s[tier]) || !surface_exists(global.gfx_sky_w[tier]));
    var twin = tsil || ((global.gfx_sky_frame + (tier * 20)) mod 60) == 0; // (the twinkle: windows re-baked once a second)
    if (tsil || twin)
    {
        if (tsil)
        {
            global.gfx_sky_to[tier] = to;
            if (surface_exists(global.gfx_sky_s[tier]) && (surface_get_width(global.gfx_sky_s[tier]) != sw || surface_get_height(global.gfx_sky_s[tier]) != sh))
                surface_free(global.gfx_sky_s[tier]);
            if (surface_exists(global.gfx_sky_w[tier]) && (surface_get_width(global.gfx_sky_w[tier]) != sw || surface_get_height(global.gfx_sky_w[tier]) != sh))
                surface_free(global.gfx_sky_w[tier]);
            if (!surface_exists(global.gfx_sky_s[tier]))
                global.gfx_sky_s[tier] = surface_create(sw, sh);
            if (!surface_exists(global.gfx_sky_w[tier]))
                global.gfx_sky_w[tier] = surface_create(sw, sh);
        }
        var tleft = global.gfx_sky_to[tier] - tm; // the baked strip's left edge, in parallax space
        var tk0 = floor(tleft / tcw) - 1;
        var tk1 = floor((tleft + sw) / tcw) + 1;
        var tnb = 0;
        var tbx;
        tbx[0] = 0;
        var tbw;
        tbw[0] = 0;
        var tbt;
        tbt[0] = 0;
        var tbh;
        tbh[0] = 0;
        var tbk;
        tbk[0] = 0;
        if (tsil)
        {
            global.gfx_sky_bn[tier] = 0;
            global.gfx_sky_sn[tier] = 0;
        }
        var tdraw = tsil && surface_exists(global.gfx_sky_s[tier]);
        if (tdraw)
        {
            surface_set_target(global.gfx_sky_s[tier]);
            draw_clear_alpha(c_black, 0);
            draw_set_blend_mode(bm_normal);
            draw_set_alpha(1);
            draw_primitive_begin(pr_trianglelist);
        }
        for (var k = tk0; k <= tk1; k++)
        {
            var th1 = abs(frac(sin((k * 12.9898) + (tier * 78.233) + tsd) * 43758.5453));
            var th2 = abs(frac(sin((k * 39.3468) + (tier * 11.135) + tsd) * 24634.6345));
            var th3 = abs(frac(sin((k * 73.156) + (tier * 52.235) + tsd) * 13758.5453));
            var bw = tcw * (0.6 + (0.38 * th2));
            var bh = thm * (0.22 + (0.78 * th1 * th1));
            var bx = ((k * tcw) - tleft) + ((tcw - bw) * 0.5 * th3); // (strip-local)
            var bt = sh - bh;
            var tsh = 0;
            if (th3 < 0.22)
                tsh = bh * 0.28;
            if (tdraw)
            {
                draw_vertex_colour(bx, bt, c_white, 1);
                draw_vertex_colour(bx + bw, bt, c_white, 1);
                draw_vertex_colour(bx, sh, c_white, 1);
                draw_vertex_colour(bx + bw, bt, c_white, 1);
                draw_vertex_colour(bx + bw, sh, c_white, 1);
                draw_vertex_colour(bx, sh, c_white, 1);
                if (th3 < 0.22)
                {
                    draw_vertex_colour(bx + (bw * 0.3), bt, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.5), bt - tsh, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.7), bt, c_white, 1);
                }
                else if (th3 < 0.42)
                {
                    draw_vertex_colour(bx + (bw * 0.7), bt - 14, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.82), bt - 14, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.7), bt, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.82), bt - 14, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.82), bt, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.7), bt, c_white, 1);
                }
                else if (th3 < 0.56)
                {
                    draw_vertex_colour(bx + (bw * 0.2), bt - 6, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.8), bt - 6, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.2), bt, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.8), bt - 6, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.8), bt, c_white, 1);
                    draw_vertex_colour(bx + (bw * 0.2), bt, c_white, 1);
                }
            }
            tbx[tnb] = bx;
            tbw[tnb] = bw;
            tbt[tnb] = bt;
            tbh[tnb] = bh;
            tbk[tnb] = k;
            tnb++;
            if (tsil)
            {
                // the live extras, in parallax space: beacons (height above the base) and rooftop steam
                var tq = tier * 64;
                if (tier < 2 && th1 > 0.8 && global.gfx_sky_bn[tier] < 64)
                {
                    global.gfx_sky_bx[tq + global.gfx_sky_bn[tier]] = tleft + bx + (bw * 0.5);
                    global.gfx_sky_by[tq + global.gfx_sky_bn[tier]] = bh + tsh + 2;
                    global.gfx_sky_bn[tier]++;
                }
                var tsk = abs(frac(sin((k * 91.7) + (tier * 3.3) + tsd) * 7919.13));
                if (tier >= 1 && tsk < 0.2 && global.gfx_sky_sn[tier] < 64)
                {
                    global.gfx_sky_sx[tq + global.gfx_sky_sn[tier]] = tleft + bx + (bw * 0.76);
                    global.gfx_sky_sy[tq + global.gfx_sky_sn[tier]] = bh + 2;
                    global.gfx_sky_sk[tq + global.gfx_sky_sn[tier]] = tsk;
                    global.gfx_sky_sn[tier]++;
                }
            }
        }
        if (tdraw)
        {
            draw_primitive_end();
            surface_reset_target();
        }
        // the lit windows (their on / off as of now: re-baked once a second)
        if (surface_exists(global.gfx_sky_w[tier]))
        {
            surface_set_target(global.gfx_sky_w[tier]);
            draw_clear_alpha(c_black, 0);
            draw_set_blend_mode(bm_add);
            var tws = 1 + (tier >= 1);
            var twh = 1 + (tier >= 1) + (tier >= 2);
            var tcx = 4 + tier;
            var tcy = 5 + tier;
            var twa = 0.32 + (tier * 0.14);
            var tqv = 0;
            draw_primitive_begin(pr_trianglelist);
            for (var j = 0; j < tnb; j++)
            {
                var tkk = tbk[j];
                var tnc = max(1, floor((tbw[j] - 4) / tcx));
                var tnr = max(1, floor((tbh[j] - 6) / tcy));
                var tnw = 3 + floor(abs(frac(sin((tkk * 5.71) + tier + tsd) * 9371.31)) * (6 + (tier * 3)));
                for (var w = 0; w < tnw; w++)
                {
                    var tw1 = abs(frac(sin((tkk * 17.13) + (w * 3.77) + (tier * 1.9) + tsd) * 43758.5453));
                    var tw2 = abs(frac(sin((tkk * 7.31) + (w * 13.1) + (tier * 4.3) + tsd) * 24634.6345));
                    var tph = floor((tnow / (2600 + (2400 * tw1))) + (tw2 * 9));
                    var tw3 = abs(frac(sin((tph * 1.37) + (w * 9.13) + (tkk * 2.1)) * 13758.5453));
                    if (tw3 < 0.8)
                    {
                        var wx = tbx[j] + 2 + (floor(tw1 * tnc) * tcx);
                        var wy = tbt[j] + 4 + (floor(tw2 * tnr) * tcy);
                        var wc = twc;
                        var wa = twa * (0.6 + (0.4 * tw3));
                        if (tw2 < 0.08)
                        {
                            wc = ttv;
                            wa *= 0.85; // (a TV's blue: baked at its average brightness)
                        }
                        draw_vertex_colour(wx, wy, wc, wa);
                        draw_vertex_colour(wx + tws, wy, wc, wa);
                        draw_vertex_colour(wx, wy + twh, wc, wa);
                        draw_vertex_colour(wx + tws, wy, wc, wa);
                        draw_vertex_colour(wx + tws, wy + twh, wc, wa);
                        draw_vertex_colour(wx, wy + twh, wc, wa);
                        tqv++;
                        if (tqv >= 150)
                        {
                            draw_primitive_end();
                            draw_primitive_begin(pr_trianglelist);
                            tqv = 0;
                        }
                    }
                }
            }
            draw_primitive_end();
            surface_reset_target();
            draw_set_blend_mode(bm_normal);
        }
    }
    // ---- per frame ----
    var tsx = round(vx + ((global.gfx_sky_to[tier] - tm) - to)); // the strip's left edge on screen (whole pixels: crisp windows)
    var tsy = round(tbase - sh);
    if (surface_exists(global.gfx_sky_s[tier]))
    {
        draw_set_blend_mode(bm_normal);
        draw_surface_ext(global.gfx_sky_s[tier], tsx, tsy, 1, 1, 0, merge_colour(tcol, tlit, tfl * 0.45), talp);
    }
    if (surface_exists(global.gfx_sky_w[tier]))
    {
        draw_set_blend_mode_ext(bm_one, bm_one);
        draw_surface(global.gfx_sky_w[tier], tsx, tsy);
        draw_set_blend_mode(bm_normal);
    }
    var tpx = vx - to; // parallax space -> screen x
    // beacons
    if (tier < 2 && global.gfx_sky_bn[tier] > 0)
    {
        draw_set_blend_mode(bm_add);
        for (var b = 0; b < global.gfx_sky_bn[tier]; b++)
        {
            var tbl = power(max(0, sin((tnow / 450) + (b * 1.7) + tier)), 6);
            var bbx = tpx + global.gfx_sky_bx[(tier * 64) + b];
            if (tbl > 0.02 && bbx > (vx - 8) && bbx < (vx + vw + 8))
            {
                var bby = tbase - global.gfx_sky_by[(tier * 64) + b];
                draw_set_alpha(tbl * 0.45);
                draw_circle_colour(bbx, bby, 5, tred, c_black, 0);
                draw_set_alpha(tbl * 0.9);
                draw_set_colour(tred);
                draw_rectangle(bbx, bby, bbx, bby, false);
            }
        }
        draw_set_alpha(1);
        draw_set_blend_mode(bm_normal);
    }
    // rooftop steam
    if (tier >= 1 && global.gfx_sky_sn[tier] > 0)
    {
        draw_set_colour(make_color_rgb(70, 76, 92));
        for (var s = 0; s < global.gfx_sky_sn[tier]; s++)
        {
            var tvx = tpx + global.gfx_sky_sx[(tier * 64) + s];
            if (tvx > (vx - 40) && tvx < (vx + vw + 10))
            {
                var tvy = tbase - global.gfx_sky_sy[(tier * 64) + s];
                var tskk = global.gfx_sky_sk[(tier * 64) + s];
                for (var p = 0; p < 3; p++)
                {
                    var tt = frac((tnow / (3800 + (tskk * 3000))) + (p / 3));
                    draw_set_alpha((1 - tt) * min(1, tt * 5) * 0.09);
                    draw_circle(tvx + (tt * 12), tvy - (tt * 26), 2 + (tt * 6), 0);
                }
            }
        }
        draw_set_alpha(1);
    }
    // far-street headlights and tail-lights along the near tier's base
    if (tier == 0)
    {
        draw_set_blend_mode(bm_add);
        var tly = tbase - 1;
        var tspan = vw + 60;
        for (var cj = 0; cj < 8; cj++)
        {
            var tch = abs(frac(sin((cj * 51.3) + tsd) * 43758.5453));
            if (abs(frac(sin((cj * 3.1) + floor(tnow / 9000)) * 24634.6345)) < 0.8)
            {
                var tcd = 1 - (2 * (cj mod 2));
                var tcp = frac(((tnow * (0.018 + (tch * 0.03))) / tspan) + tch) * tspan;
                var tcx2 = (vx - 30) + tcp;
                var tcc = make_color_rgb(255, 228, 170);
                if (tcd < 0)
                {
                    tcx2 = (vx + vw + 30) - tcp;
                    tcc = tred;
                }
                draw_set_alpha(0.14);
                draw_line_colour(tcx2 - 4, tly, tcx2 + 4, tly, tcc, tcc);
                draw_set_alpha(0.7);
                draw_set_colour(tcc);
                draw_rectangle(tcx2 - 2, tly, tcx2 - 2, tly, false);
                draw_rectangle(tcx2 + 1, tly, tcx2 + 1, tly, false);
            }
        }
        draw_set_alpha(1);
        draw_set_blend_mode(bm_normal);
    }
}
global.gfx_sky_frame++;
draw_set_alpha(1);
draw_set_colour(c_white);
draw_set_blend_mode(bm_normal);
