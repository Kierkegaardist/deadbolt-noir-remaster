// oGfxEnvFx Draw_0 (depth -9995): Foreground volumetric lighting, dust motes, window shafts,
// apartment hearth & rain glass, harbor water reflections, pooled lit volumetric gunsmoke, and flash pools!
var vx = view_xview[0];
var vy = view_yview[0];
var vw = view_wview[0];
var vh = view_hview[0];
var tvol = global.gfx_vol;
draw_set_blend_mode(bm_add);
// 1. RAYCASTED WALL- & DOOR-OCCLUDED VOLUMETRIC CONES + ILLUMINATED DUST MOTES
if (tvol > 0.02 && instance_exists(oGfxEnv))
{
    var tenv = instance_find(oGfxEnv, 0);
    var tln = tenv.lamp_n;
    for (var i = 0; i < tln; i++)
    {
        var lx = tenv.lamp_sx[i];
        var ly = tenv.lamp_sy[i];
        var lc = tenv.lamp_col[i];
        var lbr = tenv.lamp_br[i];
        var lk = tenv.lamp_kind[i];
        var ldir = tenv.lamp_ang[i];
        var lcone = tenv.lamp_cone[i];
        var lid = tenv.lamp_id[i];
        // Subtle organic electrical hum / candle flicker per fixture ID
        var tflick = 1.0;
        if (lk == 1)
            tflick = 0.88 + (0.12 * sin((current_time / 75) + (lid * 0.7))) + (0.06 * sin((current_time / 37) + lid));
        else if ((lid mod 7) == 0 && sin((current_time / 90) + lid) > 0.94)
            tflick = 0.65;
        if (lk == 1)
        {
            // Warm breathing candle / fire halo + rising embers
            var tr_h = (52 + (18 * lbr)) * tflick;
            draw_set_alpha(0.18 * lbr * tvol * tflick);
            draw_circle_colour(lx, ly, tr_h, lc, c_black, false);
            draw_set_alpha(0.28 * lbr * tvol * tflick);
            draw_circle_colour(lx, ly, tr_h * 0.35, merge_colour(lc, c_white, 0.5), c_black, false);
            // Tiny rising golden fire embers
            for (var em = 0; em < 3; em++)
            {
                var et = ((current_time * 0.018) + (lid * 13) + (em * 19)) mod 36;
                var ex = lx + (sin((et * 0.25) + em + lid) * 10);
                var ey = ly - et;
                var ea = sin((et / 36) * pi) * 0.55 * lbr * tvol;
                draw_set_alpha(ea);
                draw_set_colour(merge_colour(lc, c_white, 0.4));
                draw_rectangle(ex, ey, ex + 1, ey + 1, false);
            }
        }
        else
        {
            // Real-time raycasted door/wall-occluded volumetric cone (cached per static fixture!)
            var tlen = 165 + (55 * (lk == 2));
            gfx_cone_cast(lx, ly, ldir, lcone, tlen, lc, 0.14 * lbr * tvol * tflick, lid);
            // Soft bulb halo
            draw_set_alpha(0.24 * lbr * tvol * tflick);
            draw_circle_colour(lx, ly, 26, merge_colour(lc, c_white, 0.4), c_black, false);
            // Floating dust motes drifting lazily through the illuminated beam
            for (var dm = 0; dm < 5; dm++)
            {
                var dh = ((lid * 31) + (dm * 47)) mod 100;
                var dt = ((current_time * 0.008) + dh) mod 60;
                var dfrac = dt / 60;
                var ddist = 18 + (dfrac * 96);
                var dang = ldir + (sin((current_time / 700) + dh) * (lcone * 0.34));
                var dmx = lx + lengthdir_x(ddist, dang);
                var dmy = ly + lengthdir_y(ddist, dang);
                var dma = sin(dfrac * pi) * 0.42 * lbr * tvol * tflick;
                draw_set_alpha(dma);
                draw_set_colour(merge_colour(lc, c_white, 0.55));
                draw_rectangle(dmx, dmy, dmx + 1, dmy + 1, false);
            }
        }
    }
    // 2. SLANTED MOONLIGHT / NEON WINDOW SHAFTS (clipped to walls & floors!)
    var tw_col = make_color_rgb(115, 165, 235);
    if (room == global.mission_room && string_pos("lv2_", string_lower(global.current_room_string)) == 1)
        tw_col = make_color_rgb(225, 95, 175);
    var tw_alp = 0.085 * tvol;
    with (oWindow3) if (x >= (vx - 120) && x <= (vx + vw + 120) && y >= (vy - 120) && y <= (vy + vh + 120)) gfx_window_shaft(tw_col, tw_alp);
    with (oWindow4) if (x >= (vx - 120) && x <= (vx + vw + 120) && y >= (vy - 120) && y <= (vy + vh + 120)) gfx_window_shaft(tw_col, tw_alp);
    with (oWindow5) if (x >= (vx - 120) && x <= (vx + vw + 120) && y >= (vy - 120) && y <= (vy + vh + 120)) gfx_window_shaft(tw_col, tw_alp);
    with (oWindow6) if (x >= (vx - 120) && x <= (vx + vw + 120) && y >= (vy - 120) && y <= (vy + vh + 120)) gfx_window_shaft(tw_col, tw_alp);
    with (oWindow7) if (x >= (vx - 120) && x <= (vx + vw + 120) && y >= (vy - 120) && y <= (vy + vh + 120)) gfx_window_shaft(tw_col, tw_alp);
    with (oAptWindows) gfx_window_shaft(make_color_rgb(100, 155, 230), 0.10 * tvol);
    // 3. THE APARTMENT HEARTH & RAIN-STREAKED GLASS PASS
    if (room == rm_apt)
    {
        with (oFireplace)
        {
            var tfh = clamp(global.flame_level, 0.15, 1.3);
            var tfp = 0.88 + (0.12 * sin(current_time / 65));
            var tfc = make_color_rgb(255, 140, 48);
            draw_set_alpha(0.24 * tfh * tvol * tfp);
            draw_circle_colour(x, y - 22, 110 * tfh, tfc, c_black, false);
            draw_set_alpha(0.32 * tfh * tvol * tfp);
            draw_circle_colour(x, y - 16, 46 * tfh, make_color_rgb(255, 205, 110), c_black, false);
        }
        // Subtle glowing rain streaks sliding down the apartment window glass
        if (global.gfx_weather)
            with (oAptWindows)
            {
                draw_set_colour(make_color_rgb(145, 195, 250));
                for (var rdi = 0; rdi < 10; rdi++)
                {
                    var rrx = bbox_left + 6 + (((rdi * 37) + 11) mod max(8, (bbox_right - bbox_left) - 12));
                    var rrh = max(12, (bbox_bottom - bbox_top) - 10);
                    var rry = bbox_top + 4 + (((current_time * 0.045) + (rdi * 29)) mod rrh);
                    draw_set_alpha(0.22);
                    draw_line(rrx, rry, rrx - 1, min(bbox_bottom - 2, rry + 6));
                }
            }
    }
    // 4. HARBOR WATER SHIMMER FALLBACK (only when shd_distort water reflection shader isn't active)
    if (global.gfx_weather && !global.gfx_shd_distort && instance_exists(oWater))
    {
        var tw0 = instance_find(oWater, 0);
        if (tw0 != noone && instance_exists(tw0))
        {
            var twy = room_height - (96 + (8 * sin(degtorad(tw0.f))));
            if (twy < (vy + vh) && twy > (vy - 120))
            {
                for (var wi = 0; wi < tln; wi++)
                {
                    var wlx = tenv.lamp_x[wi];
                    var wly = tenv.lamp_y[wi];
                    if (wly < twy && (twy - wly) < 340)
                    {
                        var wdist = 1 - ((twy - wly) / 340);
                        var wcol = tenv.lamp_col[wi];
                        for (var ws = 0; ws < 6; ws++)
                        {
                            var wsy = twy + 4 + (ws * 10);
                            var wsw = (18 - (ws * 2)) + (sin((current_time / 140) + ws + wi) * 5);
                            draw_set_alpha(0.20 * wdist * (1 - (ws / 6)) * tenv.lamp_br[wi]);
                            draw_set_colour(wcol);
                            draw_rectangle(wlx - wsw, wsy, wlx + wsw, wsy + 3, false);
                        }
                    }
                }
            }
        }
    }
}
// 5. TRANSIENT DYNAMIC MUZZLE & IMPACT FLASH POOLS
if (global.gfx_vfx)
{
    for (var gpi = 0; gpi < global.gfx_pl_max; gpi++)
    {
        if (global.gfx_pl_t[gpi] > 0)
        {
            var tpf = global.gfx_pl_t[gpi] / max(1, global.gfx_pl_tm[gpi]);
            var tpr = global.gfx_pl_r[gpi] * (0.75 + (0.35 * (1 - tpf)));
            draw_set_alpha(0.36 * tpf);
            draw_circle_colour(global.gfx_pl_x[gpi], global.gfx_pl_y[gpi], tpr, global.gfx_pl_c[gpi], c_black, false);
            draw_set_alpha(0.55 * tpf * tpf);
            draw_circle_colour(global.gfx_pl_x[gpi], global.gfx_pl_y[gpi], tpr * 0.32, c_white, c_black, false);
        }
    }
}
draw_set_blend_mode(bm_normal);
// 6. POOLED VOLUMETRIC GUNSMOKE (drifts upward and softly catches nearby lamp tint!)
if (global.gfx_vfx)
{
    for (var gsi = 0; gsi < global.gfx_smk_max; gsi++)
    {
        if (global.gfx_smk_t[gsi] > 0)
        {
            var tsf = global.gfx_smk_t[gsi] / max(1, global.gfx_smk_tm[gsi]);
            var tsa = sin(tsf * pi) * 0.22;
            draw_set_alpha(tsa);
            draw_circle_colour(global.gfx_smk_x[gsi], global.gfx_smk_y[gsi], global.gfx_smk_r[gsi], global.gfx_smk_c[gsi], global.gfx_smk_c[gsi], false);
        }
    }
}
draw_set_alpha(1);
draw_set_colour(c_white);
