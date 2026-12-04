// DEADBOLT: Noir Remaster - foreground living-world pass (oGfxEnvFx Draw_0).
// Tumbling / settled glass shards & wood splinters, electric sparks, crackling arcs from shot-out fixtures,
// and flickering cyan CRT glow with rolling scanline light from TVs / arcade screens.
if (!global.gfx_on || !global.gfx_vfx)
    exit;
var vx1 = view_xview[0] - 48;
var vy1 = view_yview[0] - 48;
var vx2 = view_xview[0] + view_wview[0] + 48;
var vy2 = view_yview[0] + view_hview[0] + 48;
// 1. Glass & wood bodies (normal blend)
for (var ei = 0; ei < global.gfx_deb_max; ei++)
{
    var et = global.gfx_deb_t[ei];
    var ek = global.gfx_deb_k[ei];
    if (et != 0 && ek != 2)
    {
        var ex = global.gfx_deb_x[ei];
        var ey = global.gfx_deb_y[ei];
        if (ex > vx1 && ex < vx2 && ey > vy1 && ey < vy2)
        {
            var el = global.gfx_deb_len[ei];
            var ea = global.gfx_deb_ang[ei];
            if (ek == 0)
            {
                draw_set_colour(make_color_rgb(190, 225, 240));
                draw_set_alpha(0.75 - (0.2 * (et == 2)));
            }
            else
            {
                draw_set_colour(make_color_rgb(92, 62, 36));
                draw_set_alpha(0.95);
            }
            draw_line(ex - lengthdir_x(el * 0.5, ea), ey - lengthdir_y(el * 0.5, ea), ex + lengthdir_x(el * 0.5, ea), ey + lengthdir_y(el * 0.5, ea));
        }
    }
}
draw_set_blend_mode(bm_add);
// 2. Glass specular flashes (tumbling shards catch light as they spin; settled ones twinkle slowly) + sparks
for (var fi = 0; fi < global.gfx_deb_max; fi++)
{
    var ft = global.gfx_deb_t[fi];
    if (ft != 0)
    {
        var fx = global.gfx_deb_x[fi];
        var fy = global.gfx_deb_y[fi];
        if (fx > vx1 && fx < vx2 && fy > vy1 && fy < vy2)
        {
            var fk = global.gfx_deb_k[fi];
            if (fk == 0)
            {
                var fs = sin(degtorad(global.gfx_deb_ang[fi] * 3) + (current_time / 400) + fi);
                if (ft == 2)
                    fs = sin((current_time / 700) + (fi * 1.7));
                if (fs > 0.86)
                {
                    draw_set_colour(c_white);
                    draw_set_alpha((fs - 0.86) * 6);
                    draw_point(fx, fy);
                    draw_line(fx - 1, fy, fx + 2, fy);
                }
            }
            else if (fk == 2)
            {
                draw_set_colour(make_color_rgb(200, 230, 255));
                draw_set_alpha(clamp(global.gfx_deb_life[fi] / 40, 0, 1));
                draw_line(fx, fy, fx - (global.gfx_deb_vx[fi] * 2), fy - (global.gfx_deb_vy[fi] * 2));
            }
        }
    }
}
// 3. Crackling electrical arcs from shot-out light fixtures
for (var ki = 0; ki < global.gfx_prop_spk_n; ki++)
{
    if (global.gfx_prop_spk_t[ki] > 0)
    {
        var kx = global.gfx_prop_spk_x[ki];
        var ky = global.gfx_prop_spk_y[ki];
        if (kx > vx1 && kx < vx2 && ky > vy1 && ky < vy2)
        {
            var kcol = make_color_rgb(160, 210, 255);
            draw_set_alpha(0.3);
            draw_circle_colour(kx, ky, 12, kcol, c_black, false);
            var kpx = kx;
            var kpy = ky;
            for (var kseg = 0; kseg < 4; kseg++)
            {
                var knx = kpx + random_range(-4, 4);
                var kny = kpy + random_range(1, 4);
                draw_set_alpha(0.45);
                draw_line_width_colour(kpx, kpy, knx, kny, 2.5, kcol, kcol);
                draw_set_alpha(0.95);
                draw_line_colour(kpx, kpy, knx, kny, c_white, c_white);
                kpx = knx;
                kpy = kny;
            }
        }
    }
}
// 4. CRT TV / arcade glow with rolling scanline light on nearby walls & faces
var tvcol = make_color_rgb(120, 200, 255);
for (var vi = 0; vi < global.gfx_prop_tv_n; vi++)
{
    var tid = global.gfx_prop_tv_id[vi];
    if (instance_exists(tid))
    {
        var tcx = (tid.bbox_left + tid.bbox_right) / 2;
        var tcy = tid.bbox_top + ((tid.bbox_bottom - tid.bbox_top) * 0.35);
        if (tcx > vx1 && tcx < vx2 && tcy > vy1 && tcy < vy2)
        {
            var thpf = 1;
            if (global.gfx_prop_tv_k[vi] == 0)
                thpf = tid.hp / max(1, tid.hp_max);
            else if (tid.image_index == 0)
                thpf = 0;
            if (thpf > 0)
            {
                var tfl = 0.82 + (0.1 * sin((current_time / 43) + tid)) + (0.08 * sin((current_time / 17) + (tid * 3)));
                if (random(1) < ((0.5 - thpf) * 0.3))
                    tfl *= 0.3; // damaged sets drop out
                draw_set_alpha(0.16 * tfl);
                draw_circle_colour(tcx, tcy, 46, tvcol, c_black, false);
                draw_set_alpha(0.22 * tfl);
                draw_circle_colour(tcx, tcy, 14, merge_colour(tvcol, c_white, 0.4), c_black, false);
                draw_set_colour(tvcol);
                for (var tsl = 0; tsl < 7; tsl++)
                {
                    var tby = tcy - 30 + (((current_time * 0.03) + (tsl * 9)) mod 60);
                    draw_set_alpha(0.05 * tfl * (1 - (abs(tby - tcy) / 30)));
                    draw_rectangle(tcx - 40, tby, tcx + 40, tby + 1, false);
                }
            }
        }
    }
}
draw_set_blend_mode(bm_normal);
draw_set_alpha(1);
draw_set_colour(c_white);
