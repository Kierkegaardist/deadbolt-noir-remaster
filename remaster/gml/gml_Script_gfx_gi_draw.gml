// Noir Remaster: subtle screen-space colored 2D GI bounce + multi-light micro-relief (shd_gi_relief).
// Builds a clean 1/4-res colored emitter bounce map purely from live colored lights (no oLighting inversion bugs!),
// with full RGBA writes enabled on GI scratch surfaces and alpha write disabled only when compositing onto application_surface.
if (!global.gfx_on || !global.gfx_gi_on || !global.gfx_shd_gi || room == rm_logo || room == rm_main)
{
    global.gfx_gi_n = 0;
    exit;
}
var vx = view_xview[0];
var vy = view_yview[0];
var vw = view_wview[0];
var vh = view_hview[0];
if (vw <= 0 || vh <= 0)
{
    global.gfx_gi_n = 0;
    exit;
}
var aw = surface_get_width(application_surface);
var ah = surface_get_height(application_surface);
var qw = max(1, aw div 4);
var qh = max(1, ah div 4);
if (surface_exists(global.gfx_s_gi_src))
    if (surface_get_width(global.gfx_s_gi_src) != aw || surface_get_height(global.gfx_s_gi_src) != ah)
        gfx_gi_free();
if (!surface_exists(global.gfx_s_gi)) global.gfx_s_gi = surface_create(qw, qh);
if (!surface_exists(global.gfx_s_gi_b)) global.gfx_s_gi_b = surface_create(qw, qh);
if (!surface_exists(global.gfx_s_gi_src)) global.gfx_s_gi_src = surface_create(aw, ah);
if (!surface_exists(global.gfx_s_gi) || !surface_exists(global.gfx_s_gi_b) || !surface_exists(global.gfx_s_gi_src))
{
    global.gfx_gi_n = 0;
    exit;
}
// 1. Gather live colored light emitters (only read oGfxEnv when external renderer is inactive)
if (!global.gfx_ext_active && instance_exists(oGfxEnv))
{
    var tenv = instance_find(oGfxEnv, 0);
    for (var l = 0; l < tenv.lamp_n; l++)
        gfx_gi_light_add(tenv.lamp_x[l], tenv.lamp_y[l], 145, tenv.lamp_col[l], 0.36 * tenv.lamp_br[l]);
}
else if (!global.gfx_ext_active)
{
    with (oFire) gfx_gi_light_add(x, y, 120, make_colour_rgb(255, 150, 60), 0.42);
    with (oFireplace) gfx_gi_light_add(x, y - 32, 165, make_colour_rgb(255, 140, 55), 0.48);
    with (oSmallCandle1) gfx_gi_light_add(x, y, 70, make_colour_rgb(255, 180, 90), 0.30);
    with (oCandleHang1) gfx_gi_light_add(x, y, 80, make_colour_rgb(255, 180, 90), 0.30);
}
for (var p = 0; p < global.gfx_pl_max; p++)
    if (global.gfx_pl_t[p] > 0)
        gfx_gi_light_add(global.gfx_pl_x[p], global.gfx_pl_y[p], global.gfx_pl_r[p] * 1.8, global.gfx_pl_c[p], 0.55 * (global.gfx_pl_t[p] / max(1, global.gfx_pl_tm[p])));
if (global.gfx_gi_n <= 0)
    exit;
// 2. Render pure colored emitter bounce map into 1/4-res gfx_s_gi (full RGBA writes ON!)
var sx = qw / vw;
var sy = qh / vh;
draw_set_alpha(1);
draw_set_colour_write_enable(true, true, true, true);
texture_set_interpolation(true);
surface_set_target(global.gfx_s_gi);
draw_clear_alpha(c_black, 1);
draw_set_blend_mode(bm_add);
for (var i = 0; i < global.gfx_gi_n; i++)
{
    draw_set_alpha(global.gfx_gi_a[i]);
    draw_circle_colour((global.gfx_gi_x[i] - vx) * sx, (global.gfx_gi_y[i] - vy) * sy, global.gfx_gi_r[i] * sx, global.gfx_gi_c[i], c_black, false);
}
global.gfx_gi_n = 0;
draw_set_alpha(1);
surface_reset_target();
// 3. Two Kawase blur passes for smooth indirect color bleed
var tq = make_colour_rgb(64, 64, 64);
draw_set_blend_mode_ext(bm_one, bm_one);
surface_set_target(global.gfx_s_gi_b);
draw_clear_alpha(c_black, 1);
draw_surface_ext(global.gfx_s_gi, -1.5, -1.5, 1, 1, 0, tq, 1);
draw_surface_ext(global.gfx_s_gi, 1.5, -1.5, 1, 1, 0, tq, 1);
draw_surface_ext(global.gfx_s_gi, -1.5, 1.5, 1, 1, 0, tq, 1);
draw_surface_ext(global.gfx_s_gi, 1.5, 1.5, 1, 1, 0, tq, 1);
surface_reset_target();
surface_set_target(global.gfx_s_gi);
draw_clear_alpha(c_black, 1);
draw_surface_ext(global.gfx_s_gi_b, -2.5, -2.5, 1, 1, 0, tq, 1);
draw_surface_ext(global.gfx_s_gi_b, 2.5, -2.5, 1, 1, 0, tq, 1);
draw_surface_ext(global.gfx_s_gi_b, -2.5, 2.5, 1, 1, 0, tq, 1);
draw_surface_ext(global.gfx_s_gi_b, 2.5, 2.5, 1, 1, 0, tq, 1);
surface_reset_target();
// 4. Composite subtly onto application_surface (keep frame alpha opaque!)
surface_copy(global.gfx_s_gi_src, 0, 0, application_surface);
draw_set_colour_write_enable(true, true, true, false);
draw_set_blend_mode_ext(bm_one, bm_zero);
shader_set(shd_gi_relief);
shader_set_uniform_f(global.gfx_shd_gi_p, 1 / aw, 1 / ah, global.gfx_gi_relief, global.gfx_gi_str);
shader_set_uniform_f(global.gfx_shd_gi_l, 1 / qw, 1 / qh, global.gfx_gi_spec, 0);
texture_set_stage(global.gfx_shd_gi_s, surface_get_texture(global.gfx_s_gi));
texture_set_interpolation_ext(global.gfx_shd_gi_s, true);
texture_set_interpolation(false);
draw_surface_ext(global.gfx_s_gi_src, vx, vy, vw / aw, vh / ah, 0, c_white, 1);
shader_reset();
texture_set_interpolation_ext(global.gfx_shd_gi_s, false);
draw_set_blend_mode(bm_normal);
draw_set_colour_write_enable(true, true, true, true);
draw_set_colour(c_white);
