// DEADBOLT: Noir Remaster - airborne pass (oGfxEnvFx Draw_0, depth -9995).
// Flying glass and splinters, hot tungsten sparks, and the dying socket's wire arc.
// Door dust puffs ride the shared gunsmoke pool, which gfx_envfx_draw already draw.
if (!global.gfx_on || !global.gfx_vfx)
    exit;
var vx1 = view_xview[0] - 48;
var vy1 = view_yview[0] - 48;
var vx2 = view_xview[0] + view_wview[0] + 48;
var vy2 = view_yview[0] + view_hview[0] + 48;
var tglass = make_color_rgb(190, 225, 240);
var twood = make_color_rgb(92, 62, 36);
var thot = make_color_rgb(255, 168, 56);
var tarc = make_color_rgb(150, 225, 255);
// 1. Flying glass & wood bodies (normal blend)
for (var ti = 0; ti < global.gfx_dst_p_max; ti++)
{
    if (global.gfx_dst_p_t[ti] == 1 && global.gfx_dst_p_k[ti] != 0)
    {
        var tx = global.gfx_dst_p_x[ti];
        var ty = global.gfx_dst_p_y[ti];
        if (tx > vx1 && tx < vx2 && ty > vy1 && ty < vy2)
        {
            var tl = global.gfx_dst_p_len[ti] * 0.5;
            var ta = global.gfx_dst_p_ang[ti];
            if (global.gfx_dst_p_k[ti] == 1)
            {
                draw_set_colour(tglass);
                draw_set_alpha(0.8);
            }
            else
            {
                draw_set_colour(twood);
                draw_set_alpha(0.95);
            }
            draw_line(tx - lengthdir_x(tl, ta), ty - lengthdir_y(tl, ta), tx + lengthdir_x(tl, ta), ty + lengthdir_y(tl, ta));
        }
    }
}
draw_set_blend_mode(bm_add);
// 2. Spinning glass flashes + hot sparks (white core cooling to orange-gold streak)
for (var tj = 0; tj < global.gfx_dst_p_max; tj++)
{
    if (global.gfx_dst_p_t[tj] == 1)
    {
        var fx = global.gfx_dst_p_x[tj];
        var fy = global.gfx_dst_p_y[tj];
        if (fx > vx1 && fx < vx2 && fy > vy1 && fy < vy2)
        {
            var fk = global.gfx_dst_p_k[tj];
            if (fk == 0)
            {
                var fheat = clamp(global.gfx_dst_p_life[tj] / 40, 0, 1);
                var fvx = global.gfx_dst_p_vx[tj];
                var fvy = global.gfx_dst_p_vy[tj];
                draw_set_alpha(0.35 + (0.5 * fheat));
                draw_line_width_colour(fx, fy, fx - (fvx * 2.2), fy - (fvy * 2.2), 2, thot, thot);
                draw_set_alpha(0.5 + (0.5 * fheat));
                draw_set_colour(merge_colour(thot, c_white, 0.3 + (0.7 * fheat)));
                draw_line(fx, fy, fx - fvx, fy - fvy);
                draw_point(fx, fy);
            }
            else if (fk == 1)
            {
                var fs = sin(degtorad(global.gfx_dst_p_ang[tj] * 3) + global.gfx_dst_p_seed[tj]);
                if (fs > 0.8)
                {
                    draw_set_colour(c_white);
                    draw_set_alpha((fs - 0.8) * 5);
                    draw_point(fx, fy);
                    draw_line(fx - 1, fy, fx + 2, fy);
                }
            }
        }
    }
}
// 3. Dying socket: flickering cyan-white wire arc + halo
for (var tk = 0; tk < global.gfx_dst_arc_max; tk++)
{
    var kt = global.gfx_dst_arc_t[tk];
    if (kt > 0 && random(1) < 0.7)
    {
        var kx = global.gfx_dst_arc_x[tk];
        var ky = global.gfx_dst_arc_y[tk];
        if (kx > vx1 && kx < vx2 && ky > vy1 && ky < vy2)
        {
            var kf = min(1, kt / 12);
            draw_set_alpha(0.25 * kf);
            draw_circle_colour(kx, ky, 11, tarc, c_black, false);
            repeat (2)
            {
                var kpx = kx;
                var kpy = ky;
                for (var ks = 0; ks < 4; ks++)
                {
                    var knx = kpx + random_range(-4, 4);
                    var kny = kpy + random_range(-1, 4);
                    draw_set_alpha(0.4 * kf);
                    draw_line_width_colour(kpx, kpy, knx, kny, 2.5, tarc, tarc);
                    draw_set_alpha(0.95 * kf);
                    draw_line_colour(kpx, kpy, knx, kny, c_white, c_white);
                    kpx = knx;
                    kpy = kny;
                }
            }
        }
    }
}
draw_set_blend_mode(bm_normal);
draw_set_alpha(1);
draw_set_colour(c_white);
