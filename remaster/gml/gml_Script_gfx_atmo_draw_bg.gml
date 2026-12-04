// DEADBOLT: Noir Remaster - Chapter atmospheres: sky pass (oGfxEnv Draw_0, depth 900, after gfx_arch_draw_bg()).
// Shows only through windows & open sky. Ch1 searchlights, near-tier neon accents, amber beacons & a far siren wash;
// Ch2 magenta/cyan club searchlights over a pulsing velvet haze; Ch3 a rotating lighthouse; Astral light pillars.
var tbio = global.gfx_atmo_biome;
if (!global.gfx_on || !global.gfx_weather || global.gfx_ext_active || tbio < 1 || tbio > 4)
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
// Far-horizon drop as the camera climbs (matches gfx_arch_draw_bg far tier: tf 0.12)
var tvp0 = clamp((room_height - (vy + vh)) * 0.12 * 0.35, 0, vh * 0.6);
var tflash = 1 + (global.gfx_flash_l * 0.6);
draw_set_blend_mode(bm_add);
// ---- 1. Light beams (searchlights / pillars): collected, then drawn by one soft two-sided strip loop ----
var tnb = 0;
var tbx;
var tby;
var tba;
var tbl;
var tbw0;
var tbw1;
var tbc;
var tbal;
tbx[0] = 0;
tby[0] = 0;
tba[0] = 90;
tbl[0] = 0;
tbw0[0] = 0;
tbw1[0] = 0;
tbc[0] = c_white;
tbal[0] = 0;
var twrap = vw * 2;
var tpo = vx * 0.12;
if (tbio == 1 || tbio == 2)
{
    var tns = 2;
    var tsw = 22;
    var tsp = 4800;
    if (tbio == 2)
    {
        tns = 3;
        tsw = 28;
        tsp = 3200;
    }
    for (var s = 0; s < tns; s++)
    {
        var tfr = 0.3 + (s * 0.62);
        var tsx = vx + ((((tfr * vw) - tpo) mod twrap) + twrap) mod twrap - (vw * 0.5);
        tbx[tnb] = tsx;
        tby[tnb] = vy + (vh * 0.86) + tvp0;
        tba[tnb] = 90 + (tsw * sin((tnow / (tsp + (s * 700))) + (s * 2.4)));
        tbl[tnb] = vh * 1.15;
        tbw0[tnb] = 2;
        tbw1[tnb] = 30;
        tbc[tnb] = make_color_rgb(185, 200, 230);
        tbal[tnb] = 0.055;
        if (tbio == 2)
        {
            tbc[tnb] = make_color_rgb(255, 70, 190);
            if (s == 1)
                tbc[tnb] = make_color_rgb(70, 220, 255);
            tbal[tnb] = 0.06;
        }
        tnb++;
    }
}
else if (tbio == 4)
{
    // Tall alabaster-gold pillars descending through the clouds, each shimmering on its own clock
    var tpo4 = vx * 0.08;
    for (var s4 = 0; s4 < 4; s4++)
    {
        var tph = abs(frac(sin((s4 * 12.9898) + 4.1) * 43758.5453));
        var tpw = 8 + (14 * tph) + (4 * sin((tnow / 2300) + (s4 * 1.9)));
        tbx[tnb] = vx + (((((0.15 + (s4 * 0.47)) * vw) - tpo4) mod twrap) + twrap) mod twrap - (vw * 0.5);
        tby[tnb] = vy - 8;
        tba[tnb] = 270 + (3 * sin((tnow / 5100) + s4));
        tbl[tnb] = vh * 1.05;
        tbw0[tnb] = tpw * 0.7;
        tbw1[tnb] = tpw * 1.3;
        tbc[tnb] = make_color_rgb(255, 236, 190);
        tbal[tnb] = 0.035 + (0.025 * (0.5 + (0.5 * sin((tnow / 1700) + (s4 * 2.3)))));
        tnb++;
    }
}
for (var bi = 0; bi < tnb; bi++)
{
    var tal = tbal[bi] * tvol * tk * tflash;
    if (tal > 0.003)
    {
        var tdx = lengthdir_x(1, tba[bi]);
        var tdy = lengthdir_y(1, tba[bi]);
        var tc = tbc[bi];
        // Two halves: soft edge (alpha 0) -> bright core; rows fade in from the skyline and out at the far end
        for (var hs = -1; hs <= 1; hs += 2)
        {
            draw_primitive_begin(pr_trianglestrip);
            for (var r = 0; r < 3; r++)
            {
                var tu = 0;
                var tra = 0.25;
                if (r == 1)
                {
                    tu = 0.35;
                    tra = 1;
                }
                else if (r == 2)
                {
                    tu = 1;
                    tra = 0;
                }
                var tcx = tbx[bi] + (tdx * tbl[bi] * tu);
                var tcy = tby[bi] + (tdy * tbl[bi] * tu);
                var thw = lerp(tbw0[bi], tbw1[bi], tu) * hs;
                draw_vertex_colour(tcx - (tdy * thw), tcy + (tdx * thw), tc, 0);
                draw_vertex_colour(tcx, tcy, tc, tal * tra);
            }
            draw_primitive_end();
        }
    }
}
// ---- 2. Ch2 pulsing velvet-magenta horizon haze ----
if (tbio == 2)
{
    var thz = make_color_rgb(130, 24, 96);
    var tha = (0.03 + (0.03 * (0.5 + (0.5 * sin(tnow / 1500))))) * tk;
    draw_primitive_begin(pr_trianglestrip);
    draw_vertex_colour(vx, vy + (vh * 0.5), thz, 0);
    draw_vertex_colour(vx + vw, vy + (vh * 0.5), thz, 0);
    draw_vertex_colour(vx, vy + vh, thz, tha);
    draw_vertex_colour(vx + vw, vy + vh, thz, tha);
    draw_primitive_end();
}
// ---- 3. Ch3 harbor lighthouse: a horizontal beam turning on its axis, glaring briefly when it faces us ----
if (tbio == 3)
{
    var tlx = vx + (vw * 0.07);
    var tly = vy + (vh * 0.62) + tvp0;
    var tth = (tnow / 9000) * 2 * pi;
    var tcs = cos(tth);
    var tsn = sin(tth);
    var tlc = make_color_rgb(255, 236, 190);
    var tla = 0.07 * (0.35 + (0.65 * abs(tcs))) * tvol * tk * tflash;
    var tll = vw * 1.2 * abs(tcs);
    var tld = 0;
    if (tcs < 0)
        tld = 180;
    tld -= 2 * sign(tcs);         // dip a touch toward the sea
    if (tll > 8 && tla > 0.003)
    {
        var tdx3 = lengthdir_x(1, tld);
        var tdy3 = lengthdir_y(1, tld);
        var tw1 = 18 + (14 * (1 - abs(tcs)));
        for (var hs3 = -1; hs3 <= 1; hs3 += 2)
        {
            draw_primitive_begin(pr_trianglestrip);
            draw_vertex_colour(tlx - (tdy3 * 1.5 * hs3), tly + (tdx3 * 1.5 * hs3), tlc, 0);
            draw_vertex_colour(tlx, tly, tlc, tla);
            draw_vertex_colour(tlx + (tdx3 * tll) - (tdy3 * tw1 * hs3), tly + (tdy3 * tll) + (tdx3 * tw1 * hs3), tlc, 0);
            draw_vertex_colour(tlx + (tdx3 * tll), tly + (tdy3 * tll), tlc, 0);
            draw_primitive_end();
        }
    }
    var tgl = power(max(0, tsn), 10) * tk;
    draw_set_alpha(0.16 * tgl * tvol);
    draw_circle_colour(tlx, tly, 10 + (18 * tgl), tlc, c_black, false);
    draw_set_alpha(0.5 * tk);
    draw_set_colour(tlc);
    draw_rectangle(tlx, tly, tlx, tly, false);
}
// ---- 4. Ch1 skyline life: neon bars & amber beacons on the near tier, distant siren wash ----
// Re-derives gfx_arch_draw_bg's near-tier (tier 2) silhouettes from the same hash; keep the two in sync.
if (tbio == 1 && room == global.mission_room)
{
    var tsd = global.gfx_sky_seed;
    var ttf = 0.44;
    var ttcw = 58;
    var tthm = vh * 0.22;
    var ttvp = clamp((room_height - (vy + vh)) * ttf * 0.35, 0, vh * 0.6);
    var ttbase = vy + vh + 4 + ttvp;
    var tto = vx * ttf;
    var tk0 = floor(tto / ttcw) - 1;
    var tk1 = floor((tto + vw) / ttcw) + 1;
    var tnc;
    tnc[0] = make_color_rgb(255, 48, 64);
    tnc[1] = make_color_rgb(255, 90, 170);
    tnc[2] = make_color_rgb(80, 220, 255);
    tnc[3] = make_color_rgb(255, 160, 70);
    var tamb = make_color_rgb(255, 170, 60);
    for (var k = tk0; k <= tk1; k++)
    {
        var th1 = abs(frac(sin((k * 12.9898) + (2 * 78.233) + tsd) * 43758.5453));
        var th2 = abs(frac(sin((k * 39.3468) + (2 * 11.135) + tsd) * 24634.6345));
        var th3 = abs(frac(sin((k * 73.156) + (2 * 52.235) + tsd) * 13758.5453));
        var bw = ttcw * (0.6 + (0.38 * th2));
        var bh = tthm * (0.22 + (0.78 * th1 * th1));
        var bx = (vx + (k * ttcw)) - tto + ((ttcw - bw) * 0.5 * th3);
        var bt = ttbase - bh;
        var th4 = abs(frac(sin((k * 27.41) + tsd) * 31871.77));
        if (th4 < 0.4 && bh > 22)
        {
            var th5 = abs(frac(sin((k * 5.17) + tsd) * 9137.31));
            var tcn = tnc[floor(th5 * 3.99)];
            var tna = 0.45;
            // One in five tubes is failing: stutters out for a beat now and then
            if (th5 > 0.8 && (frac((tnow / 2300) + th4) > 0.82 || sin((tnow / 40) + k) > 0.6))
                tna = 0.08;
            tna *= tk;
            var nx1 = bx + 2;
            var ny1 = bt + 6;
            var nx2 = nx1 + 1;
            var ny2 = ny1 + 8 + floor(th4 * 25);
            if (th4 >= 0.2)
            {
                // horizontal motel bar across the facade
                nx1 = bx + (bw * 0.2);
                nx2 = bx + (bw * 0.75);
                ny1 = bt + 5 + floor(th2 * 6);
                ny2 = ny1;
            }
            else if (th3 > 0.5)
            {
                // vertical blade on the right edge
                nx1 = bx + bw - 3;
                nx2 = nx1 + 1;
            }
            draw_set_colour(tcn);
            draw_set_alpha(tna * 0.18);
            draw_rectangle(nx1 - 3, ny1 - 3, nx2 + 3, ny2 + 3, false);
            draw_set_alpha(tna);
            draw_rectangle(nx1, ny1, nx2, ny2, false);
        }
        if (th1 > 0.88)
        {
            var tbk = power(max(0, sin((tnow / 700) + (k * 2.1))), 8) * tk;
            if (tbk > 0.02)
            {
                draw_set_alpha(tbk * 0.35);
                draw_circle_colour(bx + (bw * 0.5), bt - 2, 4, tamb, c_black, false);
                draw_set_alpha(tbk * 0.8);
                draw_set_colour(tamb);
                draw_rectangle(bx + (bw * 0.5), bt - 2, bx + (bw * 0.5), bt - 2, false);
            }
        }
    }
}
if (tbio == 1 && global.gfx_atmo_siren_t > 0)
{
    var tst = global.gfx_atmo_siren_t / max(1, global.gfx_atmo_siren_tm);
    var tenv = sin(tst * pi) * tk;
    var tscx = vx + (vw * global.gfx_atmo_siren_x);
    var tscy = vy + (vh * 0.8) + tvp0;
    var tsc = make_color_rgb(255, 40, 40);
    if (((tnow div 170) mod 4) >= 2)
        tsc = make_color_rgb(50, 90, 255);
    if (((tnow div 85) mod 4) != 3)
    {
        draw_set_alpha(0.08 * tenv);
        draw_ellipse_colour(tscx - 70, tscy - 16, tscx + 70, tscy + 16, tsc, c_black, false);
        draw_set_alpha(0.12 * tenv);
        draw_ellipse_colour(tscx - 18, tscy - 5, tscx + 18, tscy + 5, tsc, c_black, false);
    }
}
draw_set_alpha(1);
draw_set_colour(c_white);
draw_set_blend_mode(bm_normal);
