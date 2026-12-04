// Heat shimmer and lens rain, refracting a copy of the frame (global.gfx_s_grab) through shd_distort:
//  mode 1: rising shimmer over vanilla oFire, the Apartment's oFireplace, and big muzzle flashes (global.gfx_pl_*);
//  mode 2: raindrops on the camera lens while oP stands under open sky in a mission with weather on; indoors the lens
//          dries off (global.gfx_shd_wet eases down, drops fade).
// Call from oGfxPost Draw_73 before the post pass, after gfx_shd_water_draw().
if (!global.gfx_on || !global.gfx_shd_distort)
    exit;
var vx = view_xview[0];
var vy = view_yview[0];
var vw = view_wview[0];
var vh = view_hview[0];
if (vw <= 0 || vh <= 0)
    exit;
// 1. heat patches (centre, size, strength), on screen only
var pn = 0;
var hx, hy, hw, hh, hs;
if (global.gfx_vfx)
{
    var fn = instance_number(oFire);
    for (var i = 0; i < fn; i++)
    {
        var tf = instance_find(oFire, i);
        if (tf != noone && instance_exists(tf) && pn < 16 && tf.flame > 0.05 && tf.x > (vx - 60) && tf.x < (vx + vw + 60) && tf.y > vy && tf.y < (vy + vh + 160))
        {
            var tfh = max(16, tf.flame_height);
            hh[pn] = 40 + (tfh * 0.6) + (50 * tf.flame);
            hw[pn] = max(22, (tf.flame_width * 0.5) + 14);
            hx[pn] = tf.x;
            hy[pn] = (tf.y - (tfh * 0.5)) - (hh[pn] * 0.4);
            hs[pn] = clamp(tf.flame, 0, 1);
            pn++;
        }
    }
    if (room == rm_apt)
    {
        var fpn = instance_number(oFireplace);
        for (var i2 = 0; i2 < fpn; i2++)
        {
            var tfp = instance_find(oFireplace, i2);
            var tfl = clamp(global.flame_level, 0, 1.3);
            if (tfp != noone && instance_exists(tfp) && pn < 16 && tfl > 0.05)
            {
                hh[pn] = 30 + (70 * tfl);
                hw[pn] = 20 + (34 * tfl);
                hx[pn] = tfp.x;
                hy[pn] = (tfp.y - 22) - (hh[pn] * 0.45);
                hs[pn] = 0.8 * tfl;
                pn++;
            }
        }
    }
    // big muzzle flashes (shotguns and up: radius 75+) throw a short burst of hot air
    for (var g = 0; g < global.gfx_pl_max; g++)
    {
        if (pn < 16 && global.gfx_pl_t[g] > 0 && global.gfx_pl_r[g] >= 75)
        {
            hw[pn] = global.gfx_pl_r[g] * 0.45;
            hh[pn] = global.gfx_pl_r[g] * 0.9;
            hx[pn] = global.gfx_pl_x[g];
            hy[pn] = global.gfx_pl_y[g] - (global.gfx_pl_r[g] * 0.2);
            hs[pn] = global.gfx_pl_t[g] / max(1, global.gfx_pl_tm[g]);
            pn++;
        }
    }
}
// 2. lens rain: subtle micro-beads only during active rainstorms (Hard Mode) under open sky
var tsky = 0;
if (global.gfx_weather && (global.hard_mode || global.gfx_ext_active) && room == global.mission_room && global.background_type != 4)
{
    with (oP)
    {
        if (collision_line(x, bbox_top - 4, x, -32, pB, false, true) == noone)
            tsky = 1;
    }
}
global.gfx_shd_wet += (tsky - global.gfx_shd_wet) * 0.02;
if (tsky && random(1) < 0.06)
{
    var dk = global.gfx_shd_dr_i;
    global.gfx_shd_dr_i = (dk + 1) mod global.gfx_shd_dr_max;
    global.gfx_shd_dr_s[dk] = random_range(2.2, 4.8);
    global.gfx_shd_dr_x[dk] = random(vw);
    global.gfx_shd_dr_y[dk] = random(vh * 0.9);
    global.gfx_shd_dr_tm[dk] = irandom_range(90, 210);
    global.gfx_shd_dr_t[dk] = global.gfx_shd_dr_tm[dk];
}
var dn = 0;
for (var d = 0; d < global.gfx_shd_dr_max; d++)
{
    if (global.gfx_shd_dr_t[d] > 0)
    {
        // indoors a drop dries three times as fast; the big ones slide down
        global.gfx_shd_dr_t[d] = max(0, global.gfx_shd_dr_t[d] - (1 + (2 * (1 - tsky))));
        if (global.gfx_shd_dr_s[d] > 8)
            global.gfx_shd_dr_y[d] += 0.25;
        dn++;
    }
}
if (pn == 0 && dn == 0)
    exit;
// 3. copy the frame and draw the patches back through the shader
var aw = surface_get_width(application_surface);
var ah = surface_get_height(application_surface);
if (surface_exists(global.gfx_s_grab))
    if (surface_get_width(global.gfx_s_grab) != aw || surface_get_height(global.gfx_s_grab) != ah)
    {
        surface_free(global.gfx_s_grab);
        global.gfx_s_grab = -1;
    }
if (!surface_exists(global.gfx_s_grab))
    global.gfx_s_grab = surface_create(aw, ah);
if (!surface_exists(global.gfx_s_grab))
    exit;
surface_copy(global.gfx_s_grab, 0, 0, application_surface);
var ttex = surface_get_texture(global.gfx_s_grab);
var tu = texture_get_width(ttex);
var tv = texture_get_height(ttex);
var ku = tu / vw;
var kv = tv / vh;
var tt = current_time / 1000;
texture_set_interpolation(true);
draw_set_colour_write_enable(true, true, true, false); // (keep the frame's alpha opaque)
draw_set_alpha(1);
draw_set_blend_mode(bm_normal);
shader_set(shd_distort);
shader_set_uniform_f(global.gfx_shd_ds_b, ku, kv, tu, tv);
if (pn > 0)
{
    shader_set_uniform_f(global.gfx_shd_ds_a, 1, tt, 2.2, 0);
    draw_primitive_begin_texture(pr_trianglelist, ttex);
    for (var p = 0; p < pn; p++)
    {
        var x0 = hx[p] - hw[p];
        var x1 = hx[p] + hw[p];
        var y0 = hy[p] - (hh[p] * 0.5);
        var y1 = hy[p] + (hh[p] * 0.5);
        var sb = 255 * clamp(hs[p], 0, 1);
        // (red, green = place in the patch; blue = strength)
        var c00 = make_colour_rgb(0, 0, sb);
        var c10 = make_colour_rgb(255, 0, sb);
        var c01 = make_colour_rgb(0, 255, sb);
        var c11 = make_colour_rgb(255, 255, sb);
        draw_vertex_texture_colour(x0, y0, (x0 - vx) * ku, (y0 - vy) * kv, c00, 1);
        draw_vertex_texture_colour(x1, y0, (x1 - vx) * ku, (y0 - vy) * kv, c10, 1);
        draw_vertex_texture_colour(x0, y1, (x0 - vx) * ku, (y1 - vy) * kv, c01, 1);
        draw_vertex_texture_colour(x1, y0, (x1 - vx) * ku, (y0 - vy) * kv, c10, 1);
        draw_vertex_texture_colour(x1, y1, (x1 - vx) * ku, (y1 - vy) * kv, c11, 1);
        draw_vertex_texture_colour(x0, y1, (x0 - vx) * ku, (y1 - vy) * kv, c01, 1);
    }
    draw_primitive_end();
}
if (dn > 0)
{
    shader_set_uniform_f(global.gfx_shd_ds_a, 2, tt, 12, 0);
    draw_primitive_begin_texture(pr_trianglelist, ttex);
    for (var q = 0; q < global.gfx_shd_dr_max; q++)
    {
        if (global.gfx_shd_dr_t[q] > 0)
        {
            var ds = global.gfx_shd_dr_s[q];
            var dx0 = (vx + global.gfx_shd_dr_x[q]) - ds;
            var dx1 = (vx + global.gfx_shd_dr_x[q]) + ds;
            var dy0 = (vy + global.gfx_shd_dr_y[q]) - (ds * 1.15);
            var dy1 = (vy + global.gfx_shd_dr_y[q]) + (ds * 1.15);
            // fade in fast, out slowly, and with the lens's wetness
            var da = min(1, global.gfx_shd_dr_t[q] / 40) * min(1, (global.gfx_shd_dr_tm[q] - global.gfx_shd_dr_t[q]) / 6) * clamp(global.gfx_shd_wet * 1.5, 0, 1);
            var db = 255 * (ds / 12);
            var d00 = make_colour_rgb(0, 0, db);
            var d10 = make_colour_rgb(255, 0, db);
            var d01 = make_colour_rgb(0, 255, db);
            var d11 = make_colour_rgb(255, 255, db);
            draw_vertex_texture_colour(dx0, dy0, (dx0 - vx) * ku, (dy0 - vy) * kv, d00, da);
            draw_vertex_texture_colour(dx1, dy0, (dx1 - vx) * ku, (dy0 - vy) * kv, d10, da);
            draw_vertex_texture_colour(dx0, dy1, (dx0 - vx) * ku, (dy1 - vy) * kv, d01, da);
            draw_vertex_texture_colour(dx1, dy0, (dx1 - vx) * ku, (dy0 - vy) * kv, d10, da);
            draw_vertex_texture_colour(dx1, dy1, (dx1 - vx) * ku, (dy1 - vy) * kv, d11, da);
            draw_vertex_texture_colour(dx0, dy1, (dx0 - vx) * ku, (dy1 - vy) * kv, d01, da);
        }
    }
    draw_primitive_end();
}
shader_reset();
draw_set_colour_write_enable(true, true, true, true);
texture_set_interpolation(false);
