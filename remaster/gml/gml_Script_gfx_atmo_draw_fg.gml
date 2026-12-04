// DEADBOLT: Noir Remaster - Chapter atmospheres: foreground pass (oGfxEnvFx Draw_0, depth -9995, after gfx_arch_draw_fg(1)).
// Ch1 lamp-tinted manhole/sewer steam; Ch2 club haze pulse under ceiling lamps + glitter motes; Ch3 rolling sea fog
// + cold spray; Astral rising stardust; Apartment fireplace embers, hearth floor bounce & window rain shadows.
// Everything stays faint (alpha <= ~0.14) so gameplay reads first. Vanilla instances are only touched inside with().
var tbio = global.gfx_atmo_biome;
if (!global.gfx_on || !global.gfx_weather || global.gfx_ext_active || tbio < 1)
    exit;
var tk = global.gfx_atmo_k;
if (tk <= 0.01)
    exit;
var vx = view_xview[0];
var vy = view_yview[0];
var vw = view_wview[0];
var vh = view_hview[0];
var tnow = current_time;
var tvol = global.gfx_vol;
var tenv = noone;
with (oGfxEnv)
    tenv = id;
var tln = 0;
if (tenv != noone)
    tln = tenv.lamp_n;
// ---- Ch1: steam plumes from street manholes & sewer grates, picking up the nearest lamp's colour ----
if (tbio == 1)
{
    draw_set_blend_mode(bm_normal);
    var tsteam = make_color_rgb(150, 156, 168);
    for (var so = 0; so < 2; so++)
    {
        var tobj = oManhole;    // sManhole: 15x1, origin (7,1) -> x is the lid centre
        var tox = 0;
        var toy = -1;
        if (so == 1)
        {
            tobj = oSewer;      // sSewer: 15x16, origin (0,16) -> grate centre is (x+7, y-16)
            tox = 7;
            toy = -16;
        }
        with (tobj)
        {
            var tsx = x + tox;
            var tsy = y + toy;
            if (tsx > (vx - 40) && tsx < (vx + vw + 40) && tsy > (vy - 20) && tsy < (vy + vh + 100))
            {
                var tsc = tsteam;
                var tbest = 200;
                for (var li = 0; li < tln; li++)
                {
                    var td = point_distance(tsx, tsy, tenv.lamp_x[li], tenv.lamp_y[li]);
                    if (td < tbest)
                    {
                        tbest = td;
                        tsc = merge_colour(tsteam, tenv.lamp_col[li], 0.55 * (1 - (td / 200)) * tenv.lamp_br[li]);
                    }
                }
                var tsh = abs(frac(sin(id * 0.731) * 9137.1));
                for (var p = 0; p < 5; p++)
                {
                    var tt = frac((tnow / (4200 + (tsh * 1600))) + (p / 5));
                    var tpx = tsx + (sin((tt * 3) + (p * 1.3) + (tsh * 6)) * 4) + (tt * 20 * (tsh - 0.5));
                    var tpy = tsy - 2 - (tt * 64);
                    var tr = 3 + (tt * 15);
                    var ta = sin(tt * pi) * 0.09 * tk;
                    draw_set_alpha(ta * 0.6);
                    draw_circle_colour(tpx, tpy, tr, tsc, tsc, false);
                    draw_circle_colour(tpx, tpy, tr * 0.55, tsc, tsc, false);
                }
            }
        }
    }
}
// ---- Ch2: rhythmic light-bleed under lit ceiling fixtures + faint magenta/cyan glitter ----
else if (tbio == 2)
{
    draw_set_blend_mode(bm_add);
    var tmag = make_color_rgb(255, 70, 190);
    var tcyn = make_color_rgb(70, 220, 255);
    var tbeat = 1 - frac(tnow / 571);              // ~105 bpm, soft attack-decay
    var tpulse = 0.55 + (0.45 * tbeat * tbeat);
    for (var li2 = 0; li2 < tln; li2++)
    {
        var lx = tenv.lamp_x[li2];
        var ly = tenv.lamp_y[li2];
        if (tenv.lamp_kind[li2] != 1 && lx > (vx - 80) && lx < (vx + vw + 80) && ly > (vy - 30) && ly < (vy + vh + 30))
        {
            draw_set_alpha(0.05 * tpulse * tvol * tk * tenv.lamp_br[li2]);
            draw_ellipse_colour(lx - 72, ly - 4, lx + 72, ly + 20, merge_colour(tenv.lamp_col[li2], tmag, 0.5), c_black, false);
        }
    }
    for (var m = 0; m < 18; m++)
    {
        var h1 = abs(frac(sin((m * 12.9898) + 1.3) * 43758.5453));
        var h2 = abs(frac(sin((m * 39.3468) + 2.7) * 24634.6345));
        var h3 = abs(frac(sin((m * 73.156) + 0.4) * 13758.5453));
        var twx = (h1 * vw) + (tnow * 0.004 * (0.4 + h3));
        var twy = (h2 * vh) + (tnow * 0.003 * (0.3 + h1));
        var mx = vx + ((((twx - vx) mod vw) + vw) mod vw);
        var my = vy + ((((twy - vy) mod vh) + vh) mod vh);
        draw_set_alpha((0.06 + (0.06 * max(0, sin((tnow / (260 + (h3 * 300))) + (m * 2.1))))) * tk);
        if ((m mod 2) == 0)
            draw_set_colour(tmag);
        else
            draw_set_colour(tcyn);
        draw_rectangle(mx, my, mx, my, false);
    }
}
// ---- Ch3: rolling harbor sea fog along the waterline (or low viewport) + cold sea spray ----
else if (tbio == 3)
{
    var tfy = vy + (vh * 0.94);
    var tfm = 0.6;                                  // weaker when there's no water to anchor to
    if (global.gfx_atmo_water_y >= 0)
    {
        tfy = global.gfx_atmo_water_y + 6;
        tfm = 1;
    }
    if (tfy > (vy - 20) && (tfy - 80) < (vy + vh))
    {
        draw_set_blend_mode(bm_normal);
        var tfc = merge_colour(make_color_rgb(120, 148, 160), c_white, global.gfx_flash_l * 0.4);
        var tfx0 = (floor(vx / 16) * 16) - 16;
        for (var fl = 0; fl < 3; fl++)
        {
            var tfh = 24 + (fl * 16);
            var tfa = (0.06 - (fl * 0.012)) * tk * tfm;
            var tfo = tnow * (0.006 + (fl * 0.004)) * (1 - (2 * (fl == 1)));   // middle bank drifts the other way
            draw_primitive_begin(pr_trianglestrip);
            for (var fx = tfx0; fx <= (vx + vw + 16); fx += 16)
            {
                var tw = (sin(((fx + tfo) * 0.021) + (fl * 1.7)) * 6) + (sin(((fx - (tfo * 0.6)) * 0.047) + fl) * 3);
                draw_vertex_colour(fx, (tfy - tfh) + tw, tfc, 0);
                draw_vertex_colour(fx, tfy + 10, tfc, tfa);
            }
            draw_primitive_end();
        }
    }
    draw_set_blend_mode(bm_add);
    draw_set_colour(make_color_rgb(205, 225, 235));
    for (var m3 = 0; m3 < 16; m3++)
    {
        var g1 = abs(frac(sin((m3 * 12.9898) + 5.1) * 43758.5453));
        var g2 = abs(frac(sin((m3 * 39.3468) + 6.2) * 24634.6345));
        var twx3 = (g1 * vw) + (tnow * 0.012 * (0.5 + g2));
        var twy3 = (g2 * vh) + (tnow * 0.005 * (0.5 + g1)) + (sin((tnow / 900) + m3) * 4);
        var mx3 = vx + ((((twx3 - vx) mod vw) + vw) mod vw);
        var my3 = vy + ((((twy3 - vy) mod vh) + vh) mod vh);
        draw_set_alpha((0.08 + (0.06 * g2)) * tk);
        draw_rectangle(mx3, my3, mx3, my3, false);
    }
}
// ---- Astral: slow-rising luminous gold/ivory stardust ----
else if (tbio == 4)
{
    draw_set_blend_mode(bm_add);
    var tgold = make_color_rgb(255, 214, 140);
    var tivo = make_color_rgb(255, 246, 225);
    for (var m4 = 0; m4 < 20; m4++)
    {
        var s1 = abs(frac(sin((m4 * 12.9898) + 8.3) * 43758.5453));
        var s2 = abs(frac(sin((m4 * 39.3468) + 9.1) * 24634.6345));
        var s3 = abs(frac(sin((m4 * 73.156) + 3.7) * 13758.5453));
        var twx4 = (s1 * vw) + (sin((tnow / 1400) + (m4 * 1.3)) * 6);
        var twy4 = (s2 * vh) - (tnow * 0.006 * (0.5 + s3));
        var mx4 = vx + ((((twx4 - vx) mod vw) + vw) mod vw);
        var my4 = vy + ((((twy4 - vy) mod vh) + vh) mod vh);
        var tsc4 = merge_colour(tgold, tivo, s1);
        var tsa4 = (0.07 + (0.07 * max(0, sin((tnow / (500 + (s3 * 600))) + (m4 * 2.3))))) * tk;
        draw_set_colour(tsc4);
        draw_set_alpha(tsa4);
        if ((m4 mod 4) == 0)
        {
            draw_rectangle(mx4, my4, mx4 + 1, my4 + 1, false);
            draw_set_alpha(tsa4 * 0.4);
            draw_circle_colour(mx4, my4, 3, tsc4, c_black, false);
        }
        else
            draw_rectangle(mx4, my4, mx4, my4, false);
    }
}
// ---- Apartment: hearth floor bounce, embers, rain shadows rippling down from the window ----
else if (tbio == 5)
{
    draw_set_blend_mode(bm_add);
    var tfl = clamp(global.flame_level, 0, 1.3);
    if (tfl > 0.03)
    {
        with (oFireplace)
        {
            var tbr = 0.86 + (0.09 * sin(tnow / 310)) + (0.05 * sin(tnow / 97));
            var thw = 60 + (55 * tfl);
            var tfx = x - 5;                        // sFireplace: 141 wide, origin (76,160) -> y is the floor line
            draw_set_alpha(0.14 * tfl * tbr * tvol * tk);
            draw_ellipse_colour(tfx - thw, y - 5, tfx + thw, y + 3, make_color_rgb(255, 150, 60), c_black, false);
            draw_set_alpha(0.10 * tfl * tbr * tvol * tk);
            draw_ellipse_colour(tfx - (thw * 0.45), y - 3, tfx + (thw * 0.45), y + 2, make_color_rgb(255, 200, 110), c_black, false);
        }
    }
    var tecold = make_color_rgb(255, 120, 40);
    var tehot = make_color_rgb(255, 220, 140);
    for (var ei = 0; ei < global.gfx_atmo_emb_max; ei++)
    {
        if (global.gfx_atmo_emb_t[ei] > 0)
        {
            var tlf = global.gfx_atmo_emb_t[ei] / max(1, global.gfx_atmo_emb_tm[ei]);
            var ex = global.gfx_atmo_emb_x[ei];
            var ey = global.gfx_atmo_emb_y[ei];
            var tea = tlf * 0.7 * (0.75 + (0.25 * sin((tnow / 45) + ei))) * tk;
            draw_set_colour(merge_colour(tecold, tehot, tlf));
            draw_set_alpha(tea * 0.25);
            draw_rectangle(ex - 1, ey - 1, ex + 1, ey + 1, false);
            draw_set_alpha(tea);
            draw_rectangle(ex, ey, ex, ey, false);
        }
    }
    // Rain running down the glass throws thin moving shadows along the moonlight shaft (gfx_window_shaft: 250 deg, 190 px)
    draw_set_blend_mode(bm_normal);
    var tdx5 = lengthdir_x(1, 250);
    var tdy5 = lengthdir_y(1, 250);
    with (oAptWindows)
    {
        var wx1 = bbox_left + 4;
        var wx2 = bbox_right - 4;
        var wy2 = bbox_bottom - 2;
        if (wx2 > wx1)
        {
            var tmx = (wx1 + wx2) * 0.5;
            var tL = 190;
            if (collision_line_advanced(tmx, wy2, tmx + (tdx5 * 190), wy2 + (tdy5 * 190), 402, 1, 0) != -4)
                tL = point_distance(tmx, wy2, global.collision_x, global.collision_y);
            draw_set_colour(make_color_rgb(14, 20, 34));
            for (var rp = 0; rp < 7; rp++)
            {
                var th = abs(frac(sin((rp * 7.31) + (id * 0.13)) * 43758.5453));
                var tu = ((rp + 0.5) / 7) + ((th - 0.5) * 0.1);
                var tdd = frac((tnow / (1300 + (th * 900))) + th) * tL;
                var trx = lerp(wx1, wx2, tu) + (sin((tnow / 180) + (rp * 2.7)) * 1.2) + (tdx5 * tdd);
                var tryy = wy2 + (tdy5 * tdd);
                draw_set_alpha(0.10 * sin((tdd / max(1, tL)) * pi) * tk);
                draw_line_width(trx, tryy, trx + (tdx5 * 14), tryy + (tdy5 * 14), 2);
            }
        }
    }
}
draw_set_alpha(1);
draw_set_colour(c_white);
draw_set_blend_mode(bm_normal);
