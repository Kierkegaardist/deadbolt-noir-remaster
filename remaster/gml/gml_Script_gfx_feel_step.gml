// DEADBOLT: Noir Remaster - feel layer step (once per frame; oGfxEnv Step_0).
// Vanilla facts this relies on (decomp/CodeEntries):
//   oP.state 11 = sinking into a vent (sPTeleportOut, set by use_reactor on a pVent), ends with oP deactivated
//                 and an oPPipe created; oPPipe travels the pipes; oP.state 12 = rising out (sPTeleportIn).
//   oP.recoil grows in fire_bullet / fire_shotgun and decays x0.93 in step_default.
//   oBullet1 Step_0: a headshot spawns oEffect (sprite sEfHeadshot1) at the hit point, image_angle = bullet direction;
//   oBullet1 Destroy_0 then bumps global.stat_bullets_headshot. death_ai bumps global.stat_kills.
// Counters are tracked even when the remaster is off, so switching it on never fires stale bursts.
var fs_hs = global.stat_bullets_headshot;
var fs_kills = global.stat_kills;
var fs_new_hs = (fs_hs > global.gfx_hs_prev);
if (fs_kills > global.gfx_kill_prev && global.gfx_on)
    global.gfx_kill_pulse = 1;
global.gfx_hs_prev = fs_hs;
global.gfx_kill_prev = fs_kills;
global.gfx_kill_pulse = max(0, global.gfx_kill_pulse - (1 / 18));

// ---------- Headshot blood mist ----------
if (fs_new_hs && global.gfx_on)
{
    var fs_last = global.gfx_hs_last_id;
    var fs_top = fs_last;
    with (oEffect)
    {
        if (sprite_index == sEfHeadshot1 && id > fs_last)
        {
            if (id > fs_top)
                fs_top = id;
            // Victim's blood type: nearest enemy, else the fresh phys blood the bullet just sprayed.
            var fs_bt = 1;
            var fs_en = instance_nearest(x, y, pEnemy);
            if (fs_en != noone && instance_exists(fs_en) && point_distance(x, y, fs_en.x, fs_en.bbox_top) < 64)
                fs_bt = fs_en.blood_type;
            else
            {
                var fs_pb = instance_nearest(x, y, oPhysBlood);
                if (fs_pb != noone && instance_exists(fs_pb) && point_distance(x, y, fs_pb.x, fs_pb.y) < 24)
                    fs_bt = fs_pb.blood_type;
            }
            var fs_col = make_color_rgb(150, 16, 20); // glossy arterial crimson
            if (fs_bt == 3)
                fs_col = make_color_rgb(196, 186, 164); // skeletons: bone dust
            else if (fs_bt == 5)
                fs_col = make_color_rgb(34, 26, 32); // black ichor
            gfx_feel_mist_burst(x, y, image_angle, fs_col, 1);
        }
    }
    global.gfx_hs_last_id = fs_top;
}

// ---------- Vent smoke-form ----------
var fs_st = -1;
var fs_px = 0;
var fs_py = 0;
var fs_xs = 1;
var fs_got = 0;
with (oP)
{
    if (!fs_got)
    {
        fs_got = 1;
        fs_st = state;
        fs_px = x;
        fs_py = y;
        fs_xs = image_xscale;
    }
}
if (!fs_got)
{
    with (oPPipe)
    {
        if (!fs_got)
        {
            fs_got = 1;
            fs_st = -2; // travelling the pipes
            fs_px = x + (sprite_width / 2);
            fs_py = y + (sprite_height / 2);
        }
    }
}
var fs_prev = global.gfx_p_prev_state;
global.gfx_p_prev_state = fs_st;
if (global.gfx_on && global.gfx_vfx && (fs_st == 11 || fs_st == 12 || fs_st == -2))
{
    var fs_n = 1;
    var fs_burst = 0;
    if (fs_st != fs_prev)
    {
        fs_burst = 1;
        fs_n = 10;
    }
    if (fs_st == -2)
        fs_n = (current_time div 50) mod 2; // a thin ember trail while unseen in the pipes
    global.gfx_vent_ex = fs_px;
    global.gfx_vent_ey = fs_py - 20;
    var fs_k, fs_a, fs_ox, fs_oy, fs_sp, fs_j;
    repeat (fs_n)
    {
        fs_j = global.gfx_vent_i;
        global.gfx_vent_i = (fs_j + 1) mod global.gfx_vent_max;
        fs_k = 0;
        if (fs_st == -2 || random(1) < 0.18)
            fs_k = 1;
        fs_a = random(360);
        fs_ox = lengthdir_x(random_range(4, 12), fs_a);
        fs_oy = lengthdir_y(random_range(6, 18), fs_a);
        global.gfx_vent_x[fs_j] = fs_px + fs_ox;
        global.gfx_vent_y[fs_j] = (fs_py - 20) + fs_oy;
        if (fs_st == 11)
        {
            // dissolving: pulled inward and down into the vent
            global.gfx_vent_vx[fs_j] = (-fs_ox * 0.05) + random_range(-0.3, 0.3);
            global.gfx_vent_vy[fs_j] = random_range(0.2, 0.9);
        }
        else if (fs_st == 12)
        {
            // emerging: flung outward, rising up the body
            global.gfx_vent_vx[fs_j] = (fs_ox * 0.06) + random_range(-0.3, 0.3);
            global.gfx_vent_vy[fs_j] = random_range(-1.1, -0.3);
        }
        else
        {
            global.gfx_vent_vx[fs_j] = random_range(-0.4, 0.4);
            global.gfx_vent_vy[fs_j] = random_range(-0.4, 0.4);
        }
        if (fs_burst)
        {
            fs_sp = random_range(0.6, 1.6);
            global.gfx_vent_vx[fs_j] += lengthdir_x(fs_sp, fs_a);
            global.gfx_vent_vy[fs_j] += lengthdir_y(fs_sp, fs_a);
        }
        if (fs_k == 1)
        {
            // eyes: start at head height, a pair 3px apart facing the Reaper's direction
            global.gfx_vent_x[fs_j] = fs_px + (2 * fs_xs) + choose(0, 3 * fs_xs);
            global.gfx_vent_y[fs_j] = fs_py - 29;
            if (fs_st == -2)
            {
                global.gfx_vent_x[fs_j] = fs_px + random_range(-3, 3);
                global.gfx_vent_y[fs_j] = fs_py + random_range(-3, 3);
            }
            global.gfx_vent_r[fs_j] = 1;
            global.gfx_vent_t[fs_j] = irandom_range(16, 30);
        }
        else
        {
            global.gfx_vent_r[fs_j] = random_range(2, 4);
            global.gfx_vent_t[fs_j] = irandom_range(24, 44);
        }
        global.gfx_vent_tm[fs_j] = global.gfx_vent_t[fs_j];
        global.gfx_vent_k[fs_j] = fs_k;
    }
    // curling smoke puffs from the shared gunsmoke pool
    if (fs_st != -2 && (fs_burst || (current_time div 50) mod 3 == 0))
        gfx_fx_smoke(fs_px + random_range(-6, 6), fs_py - random_range(4, 30), random_range(-0.3, 0.3), random_range(-0.5, -0.1), random_range(5, 9), irandom_range(30, 50));
}

// ---------- Reticle solver ----------
var fs_rec = 0;
var fs_lock = 0;
var fs_has_p = 0;
with (oP)
{
    if (!fs_has_p)
    {
        fs_has_p = 1;
        fs_rec = recoil;
    }
}
if (fs_has_p)
{
    with (pEnemy)
    {
        if (hp > 0 && visible && mouse_x >= bbox_left - 2 && mouse_x <= bbox_right + 2)
        {
            // head band: vanilla counts y <= bbox_top + 7 as a headshot (bbox_bottom - 7 when flipped); +3 slack
            if ((image_yscale == 1 && mouse_y >= bbox_top - 2 && mouse_y <= bbox_top + 10) || (image_yscale == -1 && mouse_y <= bbox_bottom + 2 && mouse_y >= bbox_bottom - 10))
                fs_lock = 1;
        }
    }
}
global.gfx_ret_spread = lerp(global.gfx_ret_spread, fs_rec, 0.3);
global.gfx_ret_lock = lerp(global.gfx_ret_lock, fs_lock, 0.2);

// ---------- Particle steps ----------
var fs_i, fs_d, fs_v;
for (fs_i = 0; fs_i < global.gfx_vent_max; fs_i++)
{
    if (global.gfx_vent_t[fs_i] > 0)
    {
        global.gfx_vent_t[fs_i]--;
        if (global.gfx_vent_k[fs_i] == 0)
        {
            // swirl: turn the velocity a few degrees a frame, alternating spin per slot
            fs_v = point_distance(0, 0, global.gfx_vent_vx[fs_i], global.gfx_vent_vy[fs_i]) * 0.965;
            fs_d = point_direction(0, 0, global.gfx_vent_vx[fs_i], global.gfx_vent_vy[fs_i]) + (5 - (10 * (fs_i mod 2)));
            global.gfx_vent_vx[fs_i] = lengthdir_x(fs_v, fs_d);
            global.gfx_vent_vy[fs_i] = lengthdir_y(fs_v, fs_d) - 0.015;
            global.gfx_vent_r[fs_i] += 0.06;
        }
        else
        {
            global.gfx_vent_vx[fs_i] *= 0.93;
            global.gfx_vent_vy[fs_i] = (global.gfx_vent_vy[fs_i] * 0.93) - 0.02;
        }
        global.gfx_vent_x[fs_i] += global.gfx_vent_vx[fs_i];
        global.gfx_vent_y[fs_i] += global.gfx_vent_vy[fs_i];
    }
}
for (fs_i = 0; fs_i < global.gfx_mist_max; fs_i++)
{
    if (global.gfx_mist_t[fs_i] > 0)
    {
        global.gfx_mist_t[fs_i]--;
        if (global.gfx_mist_r[fs_i] > 1.5)
        {
            global.gfx_mist_vx[fs_i] *= 0.9;
            global.gfx_mist_vy[fs_i] = (global.gfx_mist_vy[fs_i] * 0.9) + 0.008;
            global.gfx_mist_r[fs_i] += 0.12;
        }
        else
        {
            global.gfx_mist_vx[fs_i] *= 0.97;
            global.gfx_mist_vy[fs_i] += 0.16;
        }
        global.gfx_mist_x[fs_i] += global.gfx_mist_vx[fs_i];
        global.gfx_mist_y[fs_i] += global.gfx_mist_vy[fs_i];
    }
}
