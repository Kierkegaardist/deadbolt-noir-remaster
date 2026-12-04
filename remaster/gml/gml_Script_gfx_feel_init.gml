// DEADBOLT: Noir Remaster - feel layer init (vent smoke-form, headshot mist, reticle, HUD backing).
// Call from gfx_init BEFORE gfx_config_load() so the saved hud_remaster value wins over the default.
//
global.gfx_hud_remaster = 1;
// Vent smoke-form wisps. k: 0 = shadow tendril, 1 = pale eye ember.
global.gfx_vent_max = 40;
global.gfx_vent_i = 0;
for (var fvi = 0; fvi < global.gfx_vent_max; fvi++)
{
    global.gfx_vent_x[fvi] = 0;
    global.gfx_vent_y[fvi] = 0;
    global.gfx_vent_vx[fvi] = 0;
    global.gfx_vent_vy[fvi] = 0;
    global.gfx_vent_r[fvi] = 1;
    global.gfx_vent_t[fvi] = 0;
    global.gfx_vent_tm[fvi] = 1;
    global.gfx_vent_k[fvi] = 0;
}
// Last emitter position: the draw pass samples lamp light here once for the tendril rim.
global.gfx_vent_ex = 0;
global.gfx_vent_ey = 0;
// Headshot blood mist. r > 1.5 = soft cloud puff, r <= 1.5 = fine droplet (falls, drawn as a streak).
global.gfx_mist_max = 28;
global.gfx_mist_i = 0;
for (var fmi = 0; fmi < global.gfx_mist_max; fmi++)
{
    global.gfx_mist_x[fmi] = 0;
    global.gfx_mist_y[fmi] = 0;
    global.gfx_mist_vx[fmi] = 0;
    global.gfx_mist_vy[fmi] = 0;
    global.gfx_mist_r[fmi] = 1;
    global.gfx_mist_t[fmi] = 0;
    global.gfx_mist_tm[fmi] = 1;
    global.gfx_mist_c[fmi] = c_maroon;
}
global.gfx_p_prev_state = -1;
global.gfx_hs_prev = 0;
global.gfx_hs_last_id = 0; // newest sEfHeadshot1 oEffect already answered with mist
global.gfx_kill_prev = 0;
global.gfx_kill_pulse = 0;
global.gfx_ret_spread = 0;
global.gfx_ret_lock = 0;
global.gfx_hud_souls_vis = 0;
