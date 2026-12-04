// Harbour water (vanilla oWater, Docks missions): a rippling mirror of the live scene above the waterline, a cold
// tint, and raindrop ripple rings. Uses shd_distort mode 0 over a half-res copy of the frame (global.gfx_s_refl).
// Call from oGfxPost Draw_73 before the post pass (the frame is complete there and still in room space).
if (!global.gfx_on || !global.gfx_weather || !global.gfx_shd_distort)
    exit;
if (!instance_exists(oWater))
    exit;
var vx = view_xview[0];
var vy = view_yview[0];
var vw = view_wview[0];
var vh = view_hview[0];
if (vw <= 0 || vh <= 0)
    exit;
var tw0 = instance_find(oWater, 0);
if (tw0 == noone || !instance_exists(tw0))
    exit;
var th = 96 + (8 * sin(degtorad(tw0.f))); // (vanilla oWater Draw's height)
var twy = room_height - th;
var ty0 = max(twy, vy);
var ty1 = min(room_height, vy + vh);
if ((ty1 - ty0) < 2 || (twy - vy) < 8)
    exit;
var aw = surface_get_width(application_surface);
var ah = surface_get_height(application_surface);
var rw = max(1, aw div 2);
var rh = max(1, ah div 2);
if (surface_exists(global.gfx_s_refl))
    if (surface_get_width(global.gfx_s_refl) != rw || surface_get_height(global.gfx_s_refl) != rh)
    {
        surface_free(global.gfx_s_refl);
        global.gfx_s_refl = -1;
    }
if (!surface_exists(global.gfx_s_refl))
    global.gfx_s_refl = surface_create(rw, rh);
if (!surface_exists(global.gfx_s_refl))
    exit;
// half res: the mirror comes out soft, as on real water
surface_set_target(global.gfx_s_refl);
draw_set_blend_mode_ext(bm_one, bm_zero);
draw_surface_ext(application_surface, 0, 0, rw / aw, rh / ah, 0, c_white, 1);
draw_set_blend_mode(bm_normal);
surface_reset_target();
var ttex = surface_get_texture(global.gfx_s_refl);
var tu = texture_get_width(ttex);
var tv = texture_get_height(ttex);
var tt = current_time / 1000;
texture_set_interpolation(true);
draw_set_colour_write_enable(true, true, true, false); // (keep the frame's alpha opaque)
draw_set_alpha(1);
shader_set(shd_distort);
shader_set_uniform_f(global.gfx_shd_ds_a, 0, tt, 2.4, 0);
shader_set_uniform_f(global.gfx_shd_ds_b, tu / vw, tv / vh, tu, tv);
draw_primitive_begin_texture(pr_trianglestrip, ttex);
for (var i = 0; i <= 6; i++)
{
    var ry = ty0 + (((ty1 - ty0) * i) / 6);
    var sy = (2 * twy) - ry; // the row it mirrors
    var rd = clamp((ry - twy) / th, 0, 1);
    var ra = 0.42 * clamp((sy - vy) / 24, 0, 1); // fade where the mirrored row leaves the screen
    var rc = make_colour_rgb(255 * rd, 255, 255); // (red = depth below the line, read by the shader)
    draw_vertex_texture_colour(vx, ry, 0, ((sy - vy) / vh) * tv, rc, ra);
    draw_vertex_texture_colour(vx + vw, ry, tu, ((sy - vy) / vh) * tv, rc, ra);
}
draw_primitive_end();
shader_reset();
// cold harbour tint, and a faint bright line where the water meets the air
draw_set_colour(make_colour_rgb(18, 34, 44));
draw_set_alpha(0.22);
draw_rectangle(vx, ty0, vx + vw, ty1, false);
if (twy >= vy)
{
    draw_set_colour(make_colour_rgb(150, 178, 196));
    draw_set_alpha(0.18);
    draw_line(vx, twy, vx + vw, twy);
}
// raindrop rings, flattened by the low view (heavier in Hard Mode's storm)
var trate = 0.35 + (0.6 * global.hard_mode);
if (random(1) < trate)
{
    var rk = global.gfx_shd_rp_i;
    global.gfx_shd_rp_i = (rk + 1) mod global.gfx_shd_rp_max;
    global.gfx_shd_rp_x[rk] = vx + random(vw);
    global.gfx_shd_rp_y[rk] = 3 + random(th * 0.85);
    global.gfx_shd_rp_t[rk] = 0;
    global.gfx_shd_rp_tm[rk] = irandom_range(24, 40);
}
draw_set_colour(make_colour_rgb(150, 178, 196));
for (var j = 0; j < global.gfx_shd_rp_max; j++)
{
    if (global.gfx_shd_rp_t[j] < global.gfx_shd_rp_tm[j])
    {
        global.gfx_shd_rp_t[j] += 1;
        var rp = global.gfx_shd_rp_t[j] / global.gfx_shd_rp_tm[j];
        var rr = 2 + (14 * rp);
        var rx = global.gfx_shd_rp_x[j];
        var rcy = twy + global.gfx_shd_rp_y[j];
        draw_set_alpha(0.3 * (1 - rp));
        draw_ellipse(rx - rr, rcy - (rr * 0.28), rx + rr, rcy + (rr * 0.28), true);
    }
}
draw_set_alpha(1);
draw_set_colour(c_white);
draw_set_colour_write_enable(true, true, true, true);
texture_set_interpolation(false);
