// Free all temporary post-processing surfaces (called on F9 off, resize, room end, destroy).
if (surface_exists(s_half)) surface_free(s_half);
if (surface_exists(q_a)) surface_free(q_a);
if (surface_exists(q_b)) surface_free(q_b);
if (surface_exists(e_a)) surface_free(e_a);
if (surface_exists(e_b)) surface_free(e_b);
if (surface_exists(s_full)) surface_free(s_full);
if (surface_exists(s_streak)) surface_free(s_streak);
if (surface_exists(s_orig)) surface_free(s_orig);
if (surface_exists(s_edge)) surface_free(s_edge);
if (surface_exists(s_noise)) surface_free(s_noise);
s_half = -1; q_a = -1; q_b = -1; e_a = -1; e_b = -1;
s_full = -1; s_streak = -1; s_orig = -1; s_edge = -1; s_noise = -1;
gfx_shd_free();
gfx_gi_free();
for (var ski = 0; ski < 3; ski++)
{
    if (surface_exists(global.gfx_sky_s[ski]))
        surface_free(global.gfx_sky_s[ski]);
    if (surface_exists(global.gfx_sky_w[ski]))
        surface_free(global.gfx_sky_w[ski]);
    global.gfx_sky_s[ski] = -1;
    global.gfx_sky_w[ski] = -1;
}
